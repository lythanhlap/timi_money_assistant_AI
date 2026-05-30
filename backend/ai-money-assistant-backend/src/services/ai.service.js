const { token } = require("morgan");
const db = require("../config/db");
const AI = require("../models/ai.model");

const API_KEY = process.env.API_KEY;
const BASE_URL = process.env.BASE_URL;
const MODEL = process.env.MODEL;

const getCurrentMonthRange = () => {
  const now = new Date();
  const from = new Date(now.getFullYear(), now.getMonth(), 1);
  const to = new Date(now.getFullYear(), now.getMonth() + 1, 0);

  return {
    fromDate: from.toISOString().split("T")[0],
    toDate: to.toISOString().split("T")[0],
  };
};

const getPreviousMonthRange = () => {
  const now = new Date();
  const from = new Date(now.getFullYear(), now.getMonth() - 1, 1);
  const to = new Date(now.getFullYear(), now.getMonth(), 0);

  return {
    fromDate: from.toISOString().split("T")[0],
    toDate: to.toISOString().split("T")[0],
  };
};

const getExpenseByCategory = async (userId, fromDate, toDate) => {
  return await db("transactions")
    .leftJoin("categories", "transactions.category_id", "categories.id")
    .where("transactions.user_id", userId)
    .andWhere("transactions.type", "expense")
    .andWhereRaw("DATE(transaction_date) >= ?", [fromDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [toDate])
    .select("transactions.category_id", "categories.name as category_name")
    .sum({ total_amount: "transactions.amount" })
    .groupBy("transactions.category_id", "categories.name")
    .orderBy("total_amount", "desc");
};

const getBudgets = async (userId) => {
  return await db("budgets")
    .join("categories", "budgets.category_id", "categories.id")
    .where("budgets.user_id", userId)
    .select(
      "budgets.id",
      "budgets.category_id",
      "budgets.amount_limit",
      "budgets.start_date",
      "budgets.end_date",
      "categories.name as category_name",
    );
};

const getSpentAmount = async (userId, categoryId, startDate, endDate) => {
  const result = await db("transactions")
    .where("user_id", userId)
    .andWhere("category_id", categoryId)
    .andWhere("type", "expense")
    .andWhereRaw("DATE(transaction_date) >= ?", [startDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [endDate])
    .sum({ total: "amount" })
    .first();

  return Number(result?.total || 0);
};

const getTotalExpense = async (userId, fromDate, toDate) => {
  const result = await db("transactions")
    .where("user_id", userId)
    .andWhere("type", "expense")
    .andWhereRaw("DATE(transaction_date) >= ?", [fromDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [toDate])
    .sum({ total: "amount" })
    .first();

  return Number(result?.total || 0);
};

const getRecentTransactions = async (userId, limit = 50) => {
  return await db("transactions")
    .leftJoin("categories", "transactions.category_id", "categories.id")
    .where("transactions.user_id", userId)
    .select(
      "transactions.id",
      "transactions.amount",
      "transactions.type",
      "transactions.note",
      "transactions.transaction_date",
      "transactions.category_id",
      "categories.name as category_name",
    )
    .orderBy("transactions.transaction_date", "desc")
    .limit(limit);
};

const normalizeAiSuggestions = (items) => {
  if (!Array.isArray(items)) return [];

  return items
    .filter((item) => item && item.title && item.content)
    .map((item) => ({
      title: String(item.title).trim(),
      content: String(item.content).trim(),
      suggestion_type: item.suggestion_type || "general",
      raw_data: item.raw_data || null,
    }));
};

const safeJsonParse = (text) => {
  try {
    return JSON.parse(text);
  } catch (_) {
    return null;
  }
};

const extractJsonFromText = (text) => {
  if (!text) return null;

  const clean = text.trim();

  const direct = safeJsonParse(clean);
  if (direct) return direct;

  const fenced = clean.match(/```json\s*([\s\S]*?)\s*```/i);
  if (fenced?.[1]) {
    const parsed = safeJsonParse(fenced[1]);
    if (parsed) return parsed;
  }

  const firstBracket = clean.indexOf("[");
  const lastBracket = clean.lastIndexOf("]");
  if (firstBracket !== -1 && lastBracket !== -1 && lastBracket > firstBracket) {
    const parsed = safeJsonParse(clean.slice(firstBracket, lastBracket + 1));
    if (parsed) return parsed;
  }

  const firstBrace = clean.indexOf("{");
  const lastBrace = clean.lastIndexOf("}");
  if (firstBrace !== -1 && lastBrace !== -1 && lastBrace > firstBrace) {
    const parsed = safeJsonParse(clean.slice(firstBrace, lastBrace + 1));
    if (parsed) return parsed;
  }

  return null;
};

const callAi = async (messages) => {
  if (!API_KEY || !BASE_URL || !MODEL) {
    throw new Error("Thiếu API_KEY, BASE_URL hoặc MODEL trong file .env");
  }

  const url = `${BASE_URL.replace(/\/$/, "")}/chat/completions`;

  const response = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${API_KEY}`,
    },
    //max_tokens 
    body: JSON.stringify({
      model: MODEL,
      temperature: 0.4,
      max_tokens: 5000,
      messages,
      response_format: { type: "json_object" },
    }),
  });

  if (!response.ok) {
    const errorText = await response.text();
    throw new Error(`Gọi AI thất bại: ${response.status} - ${errorText}`);
  }

  const data = await response.json();
  return data?.choices?.[0]?.message?.content || "";
};

const buildPromptForSuggestions = ({
  currentExpenses,
  previousTotalExpense,
  currentTotalExpense,
  budgets,
  recentTransactions,
}) => {
  return [
    {
      role: "system",
      content: `
Bạn là trợ lý tài chính cá nhân.
Hãy tạo các gợi ý tài chính ngắn gọn, hữu ích, dễ đọc cho mobile app.

Yêu cầu:
- Trả về JSON object hợp lệ.
- Format:
{
  "suggestions": [
    {
      "title": "string",
      "content": "string",
      "suggestion_type": "spending|budget_warning|budget_exceeded|saving_opportunity|trend|general",
      "raw_data": {}
    }
  ]
}
- Chỉ trả JSON, không thêm giải thích ngoài JSON.
- Viết bằng tiếng Việt.
- Mỗi gợi ý cụ thể, có số liệu nếu có thể.
- Tối đa 5 gợi ý.
      `.trim(),
    },
    {
      role: "user",
      content: JSON.stringify({
        currentExpenses,
        previousTotalExpense,
        currentTotalExpense,
        budgets,
        recentTransactions,
      }),
    },
  ];
};

const buildPromptForTransactionAnalysis = (payload) => {
  return [
    {
      role: "system",
      content: `
Bạn là AI phân tích giao dịch tài chính cá nhân.
Hãy đọc dữ liệu giao dịch và trả về JSON object hợp lệ theo format:

{
  "title": "string",
  "content": "string",
  "suggestion_type": "spending|budget_warning|budget_exceeded|saving_opportunity|trend|general",
  "raw_data": {}
}

Yêu cầu:
- Viết bằng tiếng Việt.
- Nội dung ngắn gọn, rõ ràng, phù hợp hiển thị trên app.
- Chỉ trả JSON.
      `.trim(),
    },
    {
      role: "user",
      content: JSON.stringify(payload),
    },
  ];
};

/**
 * Rule-based fallback
 */
const generateRuleBasedSuggestions = async (userId) => {
  const { fromDate, toDate } = getCurrentMonthRange();
  const suggestions = [];

  const expenses = await getExpenseByCategory(userId, fromDate, toDate);

  if (expenses.length > 0) {
    const top = expenses[0];
    const topAmount = Number(top.total_amount || 0);

    if (topAmount > 1000000) {
      suggestions.push({
        title: `Chi tiêu cao ở ${top.category_name || "danh mục không xác định"}`,
        content: `Bạn đã chi ${topAmount.toLocaleString("vi-VN")}đ cho ${top.category_name || "danh mục này"}. Hãy cân nhắc giảm chi tiêu trong danh mục này.`,
        suggestion_type: "spending",
        raw_data: {
          category_name: top.category_name,
          total_amount: topAmount,
        },
      });
    }
  }

  const budgets = await getBudgets(userId);

  for (const budget of budgets) {
    const spent = await getSpentAmount(
      userId,
      budget.category_id,
      budget.start_date,
      budget.end_date,
    );

    const limit = Number(budget.amount_limit || 0);

    if (!limit) continue;

    if (spent > limit) {
      suggestions.push({
        title: `Vượt ngân sách ${budget.category_name}`,
        content: `Bạn đã chi ${spent.toLocaleString("vi-VN")}đ, vượt ngân sách ${budget.category_name} (${limit.toLocaleString("vi-VN")}đ).`,
        suggestion_type: "budget_exceeded",
        raw_data: {
          category_name: budget.category_name,
          spent,
          limit,
          exceeded: spent - limit,
        },
      });
    } else if (spent >= limit * 0.8) {
      suggestions.push({
        title: `Gần chạm ngân sách ${budget.category_name}`,
        content: `Bạn đã dùng ${Math.round((spent / limit) * 100)}% ngân sách ${budget.category_name}.`,
        suggestion_type: "budget_warning",
        raw_data: {
          category_name: budget.category_name,
          spent,
          limit,
          percent: Math.round((spent / limit) * 100),
        },
      });
    }
  }

  if (suggestions.length === 0) {
    suggestions.push({
      title: "Tài chính ổn định",
      content: "Chi tiêu của bạn đang ở mức hợp lý. Hãy tiếp tục duy trì.",
      suggestion_type: "general",
      raw_data: {},
    });
  }

  return suggestions.slice(0, 5);
};

const generateSuggestions = async (userId) => {
  const { fromDate, toDate } = getCurrentMonthRange();
  const prev = getPreviousMonthRange();

  const [
    currentExpenses,
    budgets,
    recentTransactions,
    currentTotalExpense,
    previousTotalExpense,
  ] = await Promise.all([
    getExpenseByCategory(userId, fromDate, toDate),
    getBudgets(userId),
    getRecentTransactions(userId, 30),
    getTotalExpense(userId, fromDate, toDate),
    getTotalExpense(userId, prev.fromDate, prev.toDate),
  ]);

  try {
    const aiText = await callAi(
      buildPromptForSuggestions({
        currentExpenses,
        previousTotalExpense,
        currentTotalExpense,
        budgets,
        recentTransactions,
      }),
    );

    const parsed = extractJsonFromText(aiText);
    const suggestions = normalizeAiSuggestions(parsed?.suggestions);

    if (suggestions.length > 0) return suggestions;

    return await generateRuleBasedSuggestions(userId);
  } catch (error) {
    return await generateRuleBasedSuggestions(userId);
  }
};

const getAll = async (userId) => {
  return await AI.findAllByUser(userId);
};

const getById = async (id, userId) => {
  const item = await AI.findByIdAndUser(id, userId);

  if (!item) {
    const err = new Error("Không tìm thấy gợi ý AI");
    err.statusCode = 404;
    throw err;
  }

  await AI.markAsRead(id, userId);

  return await AI.findByIdAndUser(id, userId);
};

const generate = async (userId) => {
  await AI.deleteOldByUser(userId);

  const suggestions = await generateSuggestions(userId);

  await AI.createMany(userId, suggestions);

  return await AI.findAllByUser(userId);
};

const analyzeTransaction = async (userId, payload) => {
  const transaction = {
    amount: Number(payload.amount || 0),
    type: payload.type || "expense",
    note: payload.note || "",
    category_name: payload.category_name || "",
    transaction_date: payload.transaction_date || new Date().toISOString(),
  };

  if (!transaction.amount) {
    const err = new Error("amount là bắt buộc");
    err.statusCode = 400;
    throw err;
  }

  try {
    const aiText = await callAi(buildPromptForTransactionAnalysis(transaction));
    const parsed = extractJsonFromText(aiText);

    if (parsed?.title && parsed?.content) {
      return {
        title: parsed.title,
        content: parsed.content,
        suggestion_type: parsed.suggestion_type || "general",
        raw_data: parsed.raw_data || transaction,
      };
    }
  } catch (error) {
    // fallback phía dưới
  }

  if (transaction.type === "expense" && transaction.amount >= 500000) {
    return {
      title: "Khoản chi đáng chú ý",
      content: `Bạn vừa chi ${transaction.amount.toLocaleString("vi-VN")}đ${transaction.category_name ? ` cho ${transaction.category_name}` : ""}. Hãy kiểm tra xem khoản này có nằm trong kế hoạch chi tiêu không.`,
      suggestion_type: "spending",
      raw_data: transaction,
    };
  }

  return {
    title: "Giao dịch đã được ghi nhận",
    content:
      "Giao dịch này chưa có dấu hiệu bất thường, nhưng bạn vẫn nên theo dõi để giữ ngân sách ổn định.",
    suggestion_type: "general",
    raw_data: transaction,
  };
};

module.exports = {
  getAll,
  getById,
  generate,
  analyzeTransaction,
};
