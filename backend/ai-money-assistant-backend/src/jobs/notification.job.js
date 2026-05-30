const cron = require("node-cron");
const db = require("../config/db");

const CronModel = require("../models/cron.model");
const NotificationLog = require("../models/notification-log.model");
const BudgetService = require("../services/budget.service");
const NotificationService = require("../services/notification.service");
const AiService = require("../services/ai.service");

const formatVnd = (value) => {
  return `${Number(value || 0).toLocaleString("vi-VN")}đ`;
};

const getNow = () => new Date();

const getToday = () => {
  return getNow().toISOString().slice(0, 10);
};

const getCurrentMonthYear = () => {
  const now = getNow();

  return {
    month: now.getMonth() + 1,
    year: now.getFullYear(),
  };
};

const isLastDayOfMonth = () => {
  const now = getNow();
  const tomorrow = new Date(now);
  tomorrow.setDate(now.getDate() + 1);

  return tomorrow.getDate() === 1;
};

const hasTransactionToday = async (userId) => {
  const row = await db("transactions")
    .where("user_id", userId)
    .whereRaw("DATE(transaction_date) = ?", [getToday()])
    .first();

  return !!row;
};

const getTodayExpenseSummary = async (userId) => {
  const today = getToday();

  const rows = await db("transactions as t")
    .leftJoin("categories as c", "t.category_id", "c.id")
    .where("t.user_id", userId)
    .where("t.type", "expense")
    .whereRaw("DATE(t.transaction_date) = ?", [today])
    .select("c.name as category_name")
    .sum("t.amount as total_amount")
    .count("t.id as transaction_count")
    .groupBy("c.name");

  const total = rows.reduce((sum, item) => {
    return sum + Number(item.total_amount || 0);
  }, 0);

  return {
    date: today,
    total,
    items: rows,
  };
};

const getCurrentMonthExpenseSummary = async (userId) => {
  const { month, year } = getCurrentMonthYear();

  const rows = await db("transactions as t")
    .leftJoin("categories as c", "t.category_id", "c.id")
    .where("t.user_id", userId)
    .where("t.type", "expense")
    .whereRaw("MONTH(t.transaction_date) = ?", [month])
    .whereRaw("YEAR(t.transaction_date) = ?", [year])
    .select("c.name as category_name")
    .sum("t.amount as total_amount")
    .count("t.id as transaction_count")
    .groupBy("c.name");

  const total = rows.reduce((sum, item) => {
    return sum + Number(item.total_amount || 0);
  }, 0);

  return {
    month,
    year,
    total,
    items: rows,
  };
};

const getAiContent = async (prompt) => {
  if (AiService.analyzeText) {
    return await AiService.analyzeText(prompt);
  }

  if (AiService.ask) {
    return await AiService.ask(prompt);
  }

  if (AiService.chat) {
    return await AiService.chat(prompt);
  }

  return null;
};

const buildDailyAiPrompt = (summary) => {
  const lines = summary.items.map((item) => {
    return `- ${item.category_name || "Không rõ"}: ${formatVnd(item.total_amount)} (${item.transaction_count} giao dịch)`;
  });

  return `
Bạn là trợ lý tài chính cá nhân.
Hãy phân tích chi tiêu hôm nay của người dùng bằng tiếng Việt, ngắn gọn trong 2-3 câu.
Đưa ra 1 lời khuyên thực tế.

Ngày: ${summary.date}
Tổng chi: ${formatVnd(summary.total)}
Chi tiết:
${lines.join("\n")}
`;
};

const buildMonthEndAiPrompt = (summary) => {
  const lines = summary.items.map((item) => {
    return `- ${item.category_name || "Không rõ"}: ${formatVnd(item.total_amount)} (${item.transaction_count} giao dịch)`;
  });

  return `
Bạn là trợ lý tài chính cá nhân.
Hãy viết tổng quan chi tiêu cuối tháng bằng tiếng Việt, ngắn gọn trong 3-4 câu.
Nêu danh mục chi nhiều nhất và 1 lời khuyên cho tháng sau.

Tháng: ${summary.month}/${summary.year}
Tổng chi: ${formatVnd(summary.total)}
Chi tiết:
${lines.join("\n")}
`;
};

const sendBudgetNotificationsForUser = async (user) => {
  const { month, year } = getCurrentMonthYear();

  const warnings = await BudgetService.getWarnings(user.id);

  const currentMonthWarnings = warnings.filter((item) => {
    const itemMonth = Number(item.month);
    const itemYear = Number(item.year);

    return itemMonth === month && itemYear === year;
  });

  for (const item of currentMonthWarnings) {
    const status = item.status;
    const isExceeded = status === "exceeded";

    if (status !== "warning" && status !== "exceeded") continue;

    const type = isExceeded ? "budget_exceeded" : "budget_warning";
    const refType = "budget";
    const refId = Number(item.id);

    const usedPercentage = Number(item.used_percentage || 0);

    const latestLog = await NotificationLog.findLatest({
      userId: user.id,
      type,
      refType,
      refId,
    });

    const lastValue = Number(latestLog?.snapshot_value || 0);

    const shouldSend =
      !latestLog ||
      usedPercentage >= lastValue + 5 ||
      (isExceeded && latestLog.type !== "budget_exceeded");

    if (!shouldSend) continue;

    const categoryName =
      item.category_name || item.name || item.category?.name || "danh mục";

    if (isExceeded) {
      await NotificationService.sendBudgetExceeded(user.id, {
        title: `Vượt ngân sách ${categoryName}`,
        content: `Bạn đã chi ${formatVnd(item.spent_amount)}, vượt ngân sách ${formatVnd(item.amount_limit)} trong tháng ${month}/${year}.`,
      });
    } else {
      await NotificationService.sendBudgetWarning(user.id, {
        title: `Gần chạm ngân sách ${categoryName}`,
        content: `Bạn đã dùng ${Number(item.used_percentage || 0).toFixed(0)}% ngân sách ${categoryName} trong tháng ${month}/${year}.`,
      });
    }

    await NotificationLog.create({
      userId: user.id,
      type,
      refType,
      refId,
      snapshotValue: usedPercentage,
    });

    console.log(`[CRON] Sent ${type} to user ${user.id}, budget ${refId}`);
  }
};

const sendReminderForUser = async (user) => {
  const alreadySent = await NotificationLog.hasSentToday({
    userId: user.id,
    type: "reminder",
    refType: "daily",
    refId: 0,
  });

  if (alreadySent) return;

  const hasTransaction = await hasTransactionToday(user.id);
  if (hasTransaction) return;

  await NotificationService.sendReminder(user.id, {
    title: "Nhắc nhở ghi chi tiêu",
    content:
      "Đã 20:00 rồi, hôm nay bạn chưa ghi giao dịch nào. Đừng quên cập nhật chi tiêu nhé.",
  });

  await NotificationLog.create({
    userId: user.id,
    type: "reminder",
    refType: "daily",
    refId: 0,
  });

  console.log(`[CRON] Sent daily reminder to user ${user.id}`);
};

const sendDailyAiAnalysisForUser = async (user) => {
  const alreadySent = await NotificationLog.hasSentToday({
    userId: user.id,
    type: "daily_ai_summary",
    refType: "daily",
    refId: 0,
  });

  if (alreadySent) return;

  const summary = await getTodayExpenseSummary(user.id);

  if (summary.total <= 0) return;

  const aiContent =
    (await getAiContent(buildDailyAiPrompt(summary))) ||
    `Hôm nay bạn đã chi ${formatVnd(summary.total)}. Hãy kiểm tra các khoản chi để giữ ngân sách ổn định nhé.`;

  await NotificationService.sendReminder(user.id, {
    title: "Phân tích chi tiêu hôm nay",
    content: String(aiContent).slice(0, 240),
  });

  await NotificationLog.create({
    userId: user.id,
    type: "daily_ai_summary",
    refType: "daily",
    refId: 0,
  });

  console.log(`[CRON] Sent daily AI summary to user ${user.id}`);
};

const sendMonthEndOverviewForUser = async (user) => {
  const { month, year } = getCurrentMonthYear();

  const alreadySent = await NotificationLog.hasSentToday({
    userId: user.id,
    type: "month_end_summary",
    refType: "month",
    refId: Number(`${year}${String(month).padStart(2, "0")}`),
  });

  if (alreadySent) return;

  const summary = await getCurrentMonthExpenseSummary(user.id);

  if (summary.total <= 0) return;

  const aiContent =
    (await getAiContent(buildMonthEndAiPrompt(summary))) ||
    `Tháng ${month}/${year}, bạn đã chi ${formatVnd(summary.total)}. Hãy xem lại các danh mục chi nhiều để tối ưu tháng sau.`;

  await NotificationService.sendReminder(user.id, {
    title: `Tổng quan chi tiêu tháng ${month}/${year}`,
    content: String(aiContent).slice(0, 240),
  });

  await NotificationLog.create({
    userId: user.id,
    type: "month_end_summary",
    refType: "month",
    refId: Number(`${year}${String(month).padStart(2, "0")}`),
  });

  console.log(`[CRON] Sent month-end summary to user ${user.id}`);
};

const checkBudgetNotifications = async () => {
  console.log("[CRON] Checking current-month budget notifications...");

  const users = await CronModel.getAllUsers();

  for (const user of users) {
    try {
      await sendBudgetNotificationsForUser(user);
    } catch (error) {
      console.error(
        `[CRON] Budget notification failed for user ${user.id}:`,
        error.message,
      );
    }
  }
};

const checkDailyReminders = async () => {
  console.log("[CRON] Checking 20:00 daily reminders...");

  const users = await CronModel.getAllUsers();

  for (const user of users) {
    try {
      await sendReminderForUser(user);
    } catch (error) {
      console.error(
        `[CRON] Reminder failed for user ${user.id}:`,
        error.message,
      );
    }
  }
};

const checkDailyAiSummaries = async () => {
  console.log("[CRON] Checking daily AI summaries...");

  const users = await CronModel.getAllUsers();

  for (const user of users) {
    try {
      await sendDailyAiAnalysisForUser(user);
    } catch (error) {
      console.error(
        `[CRON] Daily AI summary failed for user ${user.id}:`,
        error.message,
      );
    }
  }
};

const checkMonthEndSummaries = async () => {
  if (!isLastDayOfMonth()) {
    console.log("[CRON] Not last day of month, skipping month-end summaries");
    return;
  }

  console.log("[CRON] Checking month-end summaries...");

  const users = await CronModel.getAllUsers();

  for (const user of users) {
    try {
      await sendMonthEndOverviewForUser(user);
    } catch (error) {
      console.error(
        `[CRON] Month-end summary failed for user ${user.id}:`,
        error.message,
      );
    }
  }
};

const runAllNotificationChecks = async () => {
  await checkBudgetNotifications();
  await checkDailyReminders();
  await checkDailyAiSummaries();
  await checkMonthEndSummaries();
};

const startNotificationJobs = () => {
  cron.schedule("0 9,19 * * *", checkBudgetNotifications, {
    timezone: "Asia/Ho_Chi_Minh",
  });

  cron.schedule("0 20 * * *", checkDailyReminders, {
    timezone: "Asia/Ho_Chi_Minh",
  });

  cron.schedule("30 20 * * *", checkDailyAiSummaries, {
    timezone: "Asia/Ho_Chi_Minh",
  });

  cron.schedule("0 21 28-31 * *", checkMonthEndSummaries, {
    timezone: "Asia/Ho_Chi_Minh",
  });

  cron.schedule("30 19 * * 0", checkBudgetNotifications, {
    timezone: "Asia/Ho_Chi_Minh",
  });

  console.log("[CRON] Notification jobs started");
};

if (require.main === module) {
  startNotificationJobs();
}

module.exports = {
  startNotificationJobs,
  runAllNotificationChecks,
  checkBudgetNotifications,
  checkDailyReminders,
  checkDailyAiSummaries,
  checkMonthEndSummaries,
};
