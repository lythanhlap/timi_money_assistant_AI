const db = require("../config/db");

const getMonthSummary = async (userId, year, month) => {
  const rows = await db("transactions")
    .where("user_id", userId)
    .andWhereRaw("YEAR(transaction_date) = ?", [year])
    .andWhereRaw("MONTH(transaction_date) = ?", [month])
    .select("type")
    .sum({ total_amount: "amount" })
    .groupBy("type");

  let totalIncome = 0;
  let totalExpense = 0;

  for (const row of rows) {
    if (row.type === "income") totalIncome = Number(row.total_amount || 0);
    if (row.type === "expense") totalExpense = Number(row.total_amount || 0);
  }

  return {
    total_income: totalIncome,
    total_expense: totalExpense,
    balance: Number((totalIncome - totalExpense).toFixed(2)),
  };
};

const getRecentTransactions = async (userId, limit = 5) => {
  return await db("transactions")
    .leftJoin("categories", "transactions.category_id", "categories.id")
    .where("transactions.user_id", userId)
    .select(
      "transactions.id",
      "transactions.user_id",
      "transactions.category_id",
      "transactions.type",
      "transactions.amount",
      "transactions.title",
      "transactions.note",
      "transactions.transaction_date",
      "transactions.input_method",
      "transactions.created_at",
      "transactions.updated_at",
      "categories.name as category_name",
      "categories.icon as category_icon",
      "categories.color as category_color",
    )
    .orderBy("transactions.transaction_date", "desc")
    .limit(limit);
};

const getBudgetsInMonth = async (userId, fromDate, toDate) => {
  return await db("budgets")
    .join("categories", "budgets.category_id", "categories.id")
    .where("budgets.user_id", userId)
    .andWhere("budgets.start_date", "<=", toDate)
    .andWhere("budgets.end_date", ">=", fromDate)
    .select(
      "budgets.id",
      "budgets.user_id",
      "budgets.category_id",
      "budgets.amount_limit",
      "budgets.start_date",
      "budgets.end_date",
      "budgets.created_at",
      "budgets.updated_at",
      "categories.name as category_name",
      "categories.type as category_type",
      "categories.icon as category_icon",
      "categories.color as category_color",
    )
    .orderBy("budgets.created_at", "desc");
};

const getSpentAmountForBudget = async (
  userId,
  categoryId,
  startDate,
  endDate,
) => {
  const result = await db("transactions")
    .where("user_id", userId)
    .andWhere("category_id", categoryId)
    .andWhere("type", "expense")
    .andWhereRaw("DATE(transaction_date) >= ?", [startDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [endDate])
    .sum({ total_spent: "amount" })
    .first();

  return Number(result?.total_spent || 0);
};

const getTopExpenseCategories = async (userId, year, month, limit = 5) => {
  return await db("transactions")
    .leftJoin("categories", "transactions.category_id", "categories.id")
    .where("transactions.user_id", userId)
    .andWhere("transactions.type", "expense")
    .andWhereRaw("YEAR(transaction_date) = ?", [year])
    .andWhereRaw("MONTH(transaction_date) = ?", [month])
    .select(
      "transactions.category_id",
      "categories.name as category_name",
      "categories.icon as category_icon",
      "categories.color as category_color",
    )
    .sum({ total_amount: "transactions.amount" })
    .groupBy(
      "transactions.category_id",
      "categories.name",
      "categories.icon",
      "categories.color",
    )
    .orderBy("total_amount", "desc")
    .limit(limit);
};

module.exports = {
  getMonthSummary,
  getRecentTransactions,
  getBudgetsInMonth,
  getSpentAmountForBudget,
  getTopExpenseCategories,
};
