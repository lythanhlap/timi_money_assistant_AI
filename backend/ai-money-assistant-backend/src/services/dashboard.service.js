const Dashboard = require("../models/dashboard.model");

const getDashboard = async (userId, query = {}) => {
  const now = new Date();

  const year = Number(query.year || now.getFullYear());
  const month = Number(query.month || now.getMonth() + 1);

  if (!year || year < 2000 || year > 3000) {
    const error = new Error("Năm không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (!month || month < 1 || month > 12) {
    const error = new Error("Tháng không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  const pad2 = (value) => String(value).padStart(2, "0");

  const fromDate = `${year}-${pad2(month)}-01`;
  const toDate = new Date(year, month, 0).toISOString().split("T")[0];

  const summary = await Dashboard.getMonthSummary(userId, year, month);
  const recentTransactions = await Dashboard.getRecentTransactions(userId, 5);
  const budgets = await Dashboard.getBudgetsInMonth(userId, fromDate, toDate);
  const topExpenseCategories = await Dashboard.getTopExpenseCategories(
    userId,
    year,
    month,
    5,
  );

  const budgetWarnings = [];

  for (const budget of budgets) {
    const spentAmount = await Dashboard.getSpentAmountForBudget(
      userId,
      budget.category_id,
      budget.start_date,
      budget.end_date,
    );

    const amountLimit = Number(budget.amount_limit);
    const usedPercentage =
      amountLimit > 0
        ? Number(((spentAmount / amountLimit) * 100).toFixed(2))
        : 0;

    let status = "safe";
    if (spentAmount > amountLimit) {
      status = "exceeded";
    } else if (spentAmount >= amountLimit * 0.8) {
      status = "warning";
    }

    if (status === "warning" || status === "exceeded") {
      budgetWarnings.push({
        ...budget,
        amount_limit: amountLimit,
        spent_amount: spentAmount,
        remaining_amount: Number((amountLimit - spentAmount).toFixed(2)),
        used_percentage: usedPercentage,
        status,
      });
    }
  }

  budgetWarnings.sort((a, b) => b.used_percentage - a.used_percentage);

  return {
    month,
    year,
    summary,
    recent_transactions: recentTransactions.map((item) => ({
      ...item,
      amount: Number(item.amount || 0),
    })),
    budget_warnings: budgetWarnings,
    top_expense_categories: topExpenseCategories.map((item) => ({
      category_id: item.category_id,
      category_name: item.category_name,
      category_icon: item.category_icon,
      category_color: item.category_color,
      total_amount: Number(item.total_amount || 0),
    })),
    ai_suggestions: [],
  };
};

module.exports = {
  getDashboard,
};
