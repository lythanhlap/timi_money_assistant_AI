const db = require("../config/db");
const ChatbotMessage = require("../models/chatbot-message.model");

const API_KEY = process.env.API_KEY;
const BASE_URL = process.env.BASE_URL;
const MODEL = process.env.MODEL || "google/gemini-2.0-flash-001";

const formatVnd = (value) => {
  return `${Number(value || 0).toLocaleString("vi-VN")}đ`;
};

const callAi = async (messages) => {
  if (!API_KEY || !BASE_URL || !MODEL) {
    throw new Error("Thiếu API_KEY, BASE_URL hoặc MODEL trong .env");
  }

  const response = await fetch(
    `${BASE_URL.replace(/\/$/, "")}/chat/completions`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${API_KEY}`,
      },
      //max_tokens
      body: JSON.stringify({
        model: MODEL,
        temperature: 0.45,
        max_tokens: 5000,
        messages,
      }),
    },
  );

  if (!response.ok) {
    const text = await response.text();
    throw new Error(`Gọi AI thất bại: ${response.status} - ${text}`);
  }

  const data = await response.json();
  return data?.choices?.[0]?.message?.content || "";
};

const getCurrentMonthRange = () => {
  const now = new Date();
  const year = now.getFullYear();
  const month = now.getMonth();

  const from = new Date(year, month, 1);
  const to = new Date(year, month + 1, 0, 23, 59, 59);

  return {
    fromDate: from.toISOString().slice(0, 10),
    toDate: to.toISOString().slice(0, 10),
  };
};

//b#
const getMonthlyIncomeHistory = async (userId, monthsBack = 6) => {
  const rows = await db("transactions")
    .where("user_id", userId)
    .where("type", "income")
    .select(
      db.raw("YEAR(transaction_date) as year"),
      db.raw("MONTH(transaction_date) as month"),
    )
    .sum("amount as total_income")
    .count("id as transaction_count")
    .groupByRaw("YEAR(transaction_date), MONTH(transaction_date)")
    .orderByRaw("YEAR(transaction_date) DESC, MONTH(transaction_date) DESC")
    .limit(monthsBack);

  return rows.reverse().map((item) => ({
    year: Number(item.year),
    month: Number(item.month),
    total_income: Number(item.total_income || 0),
    transaction_count: Number(item.transaction_count || 0),
  }));
};

//a#
const getMonthlyExpenseHistory = async (userId, monthsBack = 6) => {
  const rows = await db("transactions")
    .where("user_id", userId)
    .where("type", "expense")
    .select(
      db.raw("YEAR(transaction_date) as year"),
      db.raw("MONTH(transaction_date) as month"),
    )
    .sum("amount as total_expense")
    .count("id as transaction_count")
    .groupByRaw("YEAR(transaction_date), MONTH(transaction_date)")
    .orderByRaw("YEAR(transaction_date) DESC, MONTH(transaction_date) DESC")
    .limit(monthsBack);

  return rows.reverse().map((item) => ({
    year: Number(item.year),
    month: Number(item.month),
    total_expense: Number(item.total_expense || 0),
    transaction_count: Number(item.transaction_count || 0),
  }));
};

const getFinanceContext = async (userId) => {
  const { fromDate, toDate } = getCurrentMonthRange();

  const summaryRow = await db("transactions")
    .where("user_id", userId)
    .whereBetween("transaction_date", [fromDate, toDate])
    .select(
      db.raw(
        "SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END) as total_income",
      ),
      db.raw(
        "SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END) as total_expense",
      ),
      db.raw("COUNT(id) as transaction_count"),
    )
    .first();

  const categoryRows = await db("transactions as t")
    .leftJoin("categories as c", "t.category_id", "c.id")
    .where("t.user_id", userId)
    .where("t.type", "expense")
    .whereBetween("t.transaction_date", [fromDate, toDate])
    .select("c.name as category_name")
    .sum("t.amount as total_amount")
    .count("t.id as transaction_count")
    .groupBy("c.name")
    .orderBy("total_amount", "desc")
    .limit(5);

  const recentTransactions = await db("transactions as t")
    .leftJoin("categories as c", "t.category_id", "c.id")
    .where("t.user_id", userId)
    .select(
      "t.id",
      "t.title",
      "t.type",
      "t.amount",
      "t.note",
      "t.transaction_date",
      "c.name as category_name",
    )
    .orderBy("t.transaction_date", "desc")
    .limit(10);

  const budgets = await db("budgets as b")
    .leftJoin("categories as c", "b.category_id", "c.id")
    .where("b.user_id", userId)
    .select(
      "b.id",
      "b.amount_limit",
      "b.start_date",
      "b.end_date",
      "c.name as category_name",
    )
    .orderBy("b.created_at", "desc")
    .limit(10);

  const totalIncome = Number(summaryRow?.total_income || 0);
  const totalExpense = Number(summaryRow?.total_expense || 0);

  //a#
  let monthlyHistory = [];

  try {
    monthlyHistory = await getMonthlyExpenseHistory(userId, 6);
  } catch (error) {
    console.error("Monthly history error:", error.message);
  }

  //b#
  let incomeHistory = [];

  try {
    incomeHistory = await getMonthlyIncomeHistory(userId, 6);
  } catch (error) {
    console.error("Income history error:", error.message);
  }

  return {
    period: {
      from_date: fromDate,
      to_date: toDate,
    },
    summary: {
      total_income: totalIncome,
      total_expense: totalExpense,
      balance: totalIncome - totalExpense,
      transaction_count: Number(summaryRow?.transaction_count || 0),
    },
    top_expense_categories: categoryRows.map((item) => ({
      category_name: item.category_name || "Không rõ",
      total_amount: Number(item.total_amount || 0),
      transaction_count: Number(item.transaction_count || 0),
    })),
    recent_transactions: recentTransactions.map((item) => ({
      ...item,
      amount: Number(item.amount || 0),
    })),
    budgets: budgets.map((item) => ({
      ...item,
      amount_limit: Number(item.amount_limit || 0),
    })),
    // monthly_history: await getMonthlyExpenseHistory(userId, 6),
    //a#
    monthly_history: monthlyHistory,
    monthly_income_history: incomeHistory,
  };
};

const shouldShowCards = (message) => {
  const text = String(message || "").toLowerCase();

  const keywords = [
    "tháng này",
    "chi tiêu",
    "chi nhiều",
    "danh mục",
    "giao dịch",
    "ngân sách",
    "vượt",
    "cảnh báo",
    "báo cáo",
    "tổng quan",
    "thu nhập",
    "số dư",
    "tiết kiệm",
  ];

  return keywords.some((key) => text.includes(key));
};

//a
const isCompareQuestion = (message) => {
  const text = String(message || "").toLowerCase();

  return (
    text.includes("so sánh") ||
    text.includes("tháng trước") ||
    text.includes("tháng này với tháng trước")
  );
};

const buildChatbotCards = (financeContext, message) => {
  if (!shouldShowCards(message)) return [];

  const text = String(message || "").toLowerCase();
  const cards = [];

  if (
    text.includes("tháng") ||
    text.includes("tổng quan") ||
    text.includes("chi tiêu") ||
    text.includes("số dư")
  ) {
    cards.push({
      type: "monthly_summary",
      title: "Tổng quan tháng này",
      value: formatVnd(financeContext.summary.total_expense),
      subtitle: `Thu ${formatVnd(financeContext.summary.total_income)} · ${financeContext.summary.transaction_count} giao dịch`,
      amount: financeContext.summary.total_expense,
      action: {
        type: "open_transactions",
        label: "Xem giao dịch",
        params: {
          from_date: financeContext.period.from_date,
          to_date: financeContext.period.to_date,
        },
      },
    });
  }

  if (financeContext.top_expense_categories.length > 0) {
    const top = financeContext.top_expense_categories[0];

    cards.push({
      type: "top_category",
      title: "Chi nhiều nhất",
      value: top.category_name,
      subtitle: `${formatVnd(top.total_amount)} · ${top.transaction_count} giao dịch`,
      amount: top.total_amount,
      action: {
        type: "open_transactions",
        label: "Xem chi tiết",
        params: {
          type: "expense",
          category_name: top.category_name,
          from_date: financeContext.period.from_date,
          to_date: financeContext.period.to_date,
        },
      },
    });
  }

  if (text.includes("ngân sách") && financeContext.budgets.length > 0) {
    const budget = financeContext.budgets[0];

    cards.push({
      type: "budget",
      title: "Ngân sách",
      value: budget.category_name || "Ngân sách",
      subtitle: `Giới hạn ${formatVnd(budget.amount_limit)}`,
      amount: budget.amount_limit,
      action: {
        type: "open_budgets",
        label: "Xem ngân sách",
        params: {
          budget_id: budget.id,
        },
      },
    });
  }

  if (
    isCompareQuestion(message) &&
    financeContext.monthly_history &&
    financeContext.monthly_history.length >= 2
  ) {
    const current =
      financeContext.monthly_history[financeContext.monthly_history.length - 1];

    const previous =
      financeContext.monthly_history[financeContext.monthly_history.length - 2];

    const diff = current.total_expense - previous.total_expense;

    cards.unshift({
      type: "month_compare",
      title: "So sánh tháng",
      value:
        diff >= 0
          ? `Tăng ${formatVnd(diff)}`
          : `Giảm ${formatVnd(Math.abs(diff))}`,
      subtitle: `Tháng ${previous.month}: ${formatVnd(previous.total_expense)} · Tháng ${current.month}: ${formatVnd(current.total_expense)}`,
      amount: diff,
      action: {
        type: "open_transactions",
        label: "Xem giao dịch",
        params: {
          type: "expense",
          from_date: financeContext.period.from_date,
          to_date: financeContext.period.to_date,
        },
      },
    });
  }

  return cards.slice(0, 3);
};

const buildSuggestions = (message) => {
  const text = String(message || "").toLowerCase();

  if (text.includes("ngân sách")) {
    return [
      "Ngân sách nào đang nguy hiểm?",
      "Tôi đã vượt ngân sách nào?",
      "Gợi ý điều chỉnh ngân sách",
    ];
  }

  if (
    text.includes("chi") ||
    text.includes("tháng") ||
    text.includes("giao dịch")
  ) {
    return [
      "Tôi nên giảm chi tiêu ở đâu?",
      "Liệt kê chi phí lớn nhất tháng này",
      "Danh mục nào chi nhiều nhất?",
    ];
  }

  if (text.includes("cảm ơn") || text.includes("cam on")) {
    return ["Tháng này tôi chi tiêu thế nào?", "Ngân sách nào đang nguy hiểm?"];
  }

  return [
    "Tháng này tôi chi tiêu thế nào?",
    "Danh mục nào chi nhiều nhất?",
    "Tôi nên tiết kiệm khoản nào?",
  ];
};

// const buildMessages = ({ userMessage, history, financeContext }) => {
//   return [
//     {
//       role: "system",
//       content: `
// Bạn là chatbot tài chính cá nhân trong app quản lý chi tiêu.
// Luôn giao tiếp tự nhiên, thân thiện bằng tiếng Việt.
// Trả lời ngắn gọn, thực tế, dễ hiểu.
// Dựa trên dữ liệu tài chính được cung cấp, không bịa số liệu.
// Không dùng markdown: không dùng **, *, #, bảng markdown.
// Nếu người dùng chỉ chào hỏi/cảm ơn, hãy trả lời như trợ lý thân thiện, không phân tích dài.
// Nếu người dùng hỏi về chi tiêu, ngân sách, giao dịch, số dư, hãy phân tích dựa trên dữ liệu.
// Nếu người dùng muốn tạo giao dịch, hướng dẫn nhập dạng: "ăn trưa 50k", "lương 10 triệu".
// Nếu người dùng hỏi so sánh tháng trước hoặc các tháng, hãy dùng monthly_history để so sánh.
//       `.trim(),
//     },
//     {
//       role: "user",
//       content: `Dữ liệu tài chính hiện tại của user:\n${JSON.stringify(financeContext)}`,
//     },
//     ...history,
//     {
//       role: "user",
//       content: userMessage,
//     },
//   ];
// };
const isGreetingOnly = (message) => {
  const text = String(message || "")
    .trim()
    .toLowerCase();

  return [
    "hi",
    "hello",
    "hey",
    "chào",
    "xin chào",
    "alo",
    "cảm ơn",
    "cam on",
    "thanks",
    "thank you",
  ].includes(text);
};

const shouldUseFinanceContext = (message) => {
  if (isGreetingOnly(message)) return false;

  const text = String(message || "").toLowerCase();

  return [
    "chi",
    "chi tiêu",
    "thu",
    "thu nhập",
    "giao dịch",
    "ngân sách",
    "tiết kiệm",
    "số dư",
    "tháng",
    "hôm nay",
    "tuần",
    "danh mục",
    "báo cáo",
    "so sánh",
    "vượt",
  ].some((key) => text.includes(key));
};

const buildLightFinanceContext = (financeContext) => {
  return {
    period: financeContext.period,
    summary: financeContext.summary,
    top_expense_categories:
      financeContext.top_expense_categories?.slice(0, 3) || [],
    budgets:
      financeContext.budgets?.slice(0, 3).map((item) => ({
        category_name: item.category_name,
        amount_limit: item.amount_limit,
        start_date: item.start_date,
        end_date: item.end_date,
      })) || [],
    monthly_history: financeContext.monthly_history?.slice(-6) || [],
    monthly_income_history: financeContext.monthly_income_history?.slice(-6) || [],
  };
};

const buildMessages = ({ userMessage, history, financeContext }) => {
  const needFinanceContext = shouldUseFinanceContext(userMessage);

  const safeHistory = Array.isArray(history)
    ? history
        .filter((item) => item?.role && item?.content)
        .slice(-6)
        .map((item) => ({
          role: item.role,
          content: String(item.content).slice(0, 500),
        }))
    : [];

  const messages = [
    {
      role: "system",
      content: `
Bạn là chatbot tài chính cá nhân trong app quản lý chi tiêu.
Luôn trả lời, tự nhiên, thân thiện, ngắn gọn.
Tự phát hiện ngôn ngữ người dùng đang dùng.
Nếu người dùng hỏi bằng tiếng Việt thì trả lời tiếng Việt.
Nếu người dùng hỏi bằng tiếng Anh thì trả lời tiếng Anh.
Không dùng markdown: không dùng **, *, #, bảng markdown.
Nếu người dùng chỉ chào hỏi/cảm ơn, trả lời xã giao ngắn, không phân tích tài chính.
Nếu không có dữ liệu tài chính trong prompt, không bịa số liệu.
Nếu có dữ liệu tài chính, hãy phân tích dựa trên dữ liệu đó.
Nếu người dùng muốn tạo giao dịch, hướng dẫn nhập dạng: "ăn trưa 50k", "lương 10 triệu".
Nếu người dùng hỏi thu nhập theo tháng, hãy dùng monthly_income_history để trả lời.
      `.trim(),
    },
  ];

  if (needFinanceContext) {
    messages.push({
      role: "user",
      content: `Dữ liệu tài chính hiện tại:\n${JSON.stringify(
        buildLightFinanceContext(financeContext),
      )}`,
    });
  }

  messages.push(...safeHistory);

  messages.push({
    role: "user",
    content: String(userMessage).slice(0, 500),
  });

  return messages;
};

const sendMessage = async (userId, payload) => {
  const message = String(payload.message || "").trim();

  if (!message) {
    const error = new Error("message là bắt buộc");
    error.statusCode = 400;
    throw error;
  }

  const userMessage = await ChatbotMessage.create(userId, {
    role: "user",
    content: message,
    metadata: {
      source: payload.source || "chatbot",
    },
  });

  const [history, financeContext] = await Promise.all([
    ChatbotMessage.getRecentForAi(userId, 12),
    getFinanceContext(userId),
  ]);

  let answer;

  try {
    answer = await callAi(
      buildMessages({
        userMessage: message,
        history,
        financeContext,
      }),
    );
  } catch (error) {
    console.error("Chatbot error:", error.message);
    answer = "Mình chưa thể kết nối AI lúc này. Bạn có thể thử lại sau nhé.";
  }

  const assistantMessage = await ChatbotMessage.create(userId, {
    role: "assistant",
    content: answer,
    metadata: {
      model: MODEL,
      cards: buildChatbotCards(financeContext, message),
      suggestions: buildSuggestions(message),
    },
  });

  return {
    user_message: userMessage,
    assistant_message: assistantMessage,
  };
};

const getMessages = async (userId, query = {}) => {
  const limit = Math.min(Number(query.limit || 50), 100);
  return await ChatbotMessage.findByUser(userId, limit);
};

const clearMessages = async (userId) => {
  await ChatbotMessage.removeAllByUser(userId);
  return { deleted: true };
};

module.exports = {
  sendMessage,
  getMessages,
  clearMessages,
};
