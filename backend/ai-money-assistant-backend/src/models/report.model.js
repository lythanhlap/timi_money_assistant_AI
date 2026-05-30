const db = require("../config/db");

const getOverview = async (userId, fromDate, toDate) => {
  const rows = await db("transactions")
    .where("user_id", userId)
    .andWhereRaw("DATE(transaction_date) >= ?", [fromDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [toDate])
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

const getDailyReport = async (userId, fromDate, toDate) => {
  return await db("transactions")
    .where("user_id", userId)
    .andWhereRaw("DATE(transaction_date) >= ?", [fromDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [toDate])
    .select(db.raw("DATE(transaction_date) as date"), "type")
    .sum({ total_amount: "amount" })
    .groupByRaw("DATE(transaction_date), type")
    .orderBy("date", "asc");
};

const getWeeklyReport = async (userId, fromDate, toDate) => {
  return await db("transactions")
    .where("user_id", userId)
    .andWhereRaw("DATE(transaction_date) >= ?", [fromDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [toDate])
    .select(
      db.raw("YEAR(transaction_date) as year"),
      db.raw("WEEK(transaction_date, 1) as week"),
      "type",
    )
    .sum({ total_amount: "amount" })
    .groupByRaw("YEAR(transaction_date), WEEK(transaction_date, 1), type")
    .orderBy([
      { column: "year", order: "asc" },
      { column: "week", order: "asc" },
    ]);
};

const getMonthlyReport = async (userId, year) => {
  return await db("transactions")
    .where("user_id", userId)
    .andWhereRaw("YEAR(transaction_date) = ?", [year])
    .select(db.raw("MONTH(transaction_date) as month"), "type")
    .sum({ total_amount: "amount" })
    .groupByRaw("MONTH(transaction_date), type")
    .orderBy("month", "asc");
};

const getByCategoryReport = async (
  userId,
  fromDate,
  toDate,
  type = "expense",
) => {
  return await db("transactions")
    .leftJoin("categories", "transactions.category_id", "categories.id")
    .where("transactions.user_id", userId)
    .andWhere("transactions.type", type)
    .andWhereRaw("DATE(transactions.transaction_date) >= ?", [fromDate])
    .andWhereRaw("DATE(transactions.transaction_date) <= ?", [toDate])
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
    .orderBy("total_amount", "desc");
};

const getCashFlowReport = async (userId, fromDate, toDate) => {
  return await db("transactions")
    .where("user_id", userId)
    .andWhereRaw("DATE(transaction_date) >= ?", [fromDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [toDate])
    .select(db.raw("DATE(transaction_date) as date"))
    .sum({
      total_income: db.raw(`CASE WHEN type = 'income' THEN amount ELSE 0 END`),
    })
    .sum({
      total_expense: db.raw(
        `CASE WHEN type = 'expense' THEN amount ELSE 0 END`,
      ),
    })
    .groupByRaw("DATE(transaction_date)")
    .orderBy("date", "asc");
};

module.exports = {
  getOverview,
  getDailyReport,
  getWeeklyReport,
  getMonthlyReport,
  getByCategoryReport,
  getCashFlowReport,
};
