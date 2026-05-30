const db = require("../config/db");

const baseSelect = () => {
  return db("budgets")
    .join("categories", "budgets.category_id", "categories.id")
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
    );
};

const findAllByUser = async (userId) => {
  return await baseSelect()
    .where("budgets.user_id", userId)
    .orderBy("budgets.created_at", "desc");
};

const findById = async (id, userId) => {
  return await baseSelect()
    .where("budgets.id", id)
    .andWhere("budgets.user_id", userId)
    .first();
};

const findOverlap = async (
  userId,
  categoryId,
  startDate,
  endDate,
  excludeId = null,
) => {
  const query = db("budgets")
    .where("user_id", userId)
    .andWhere("category_id", categoryId)
    .andWhere(function () {
      this.whereBetween("start_date", [startDate, endDate])
        .orWhereBetween("end_date", [startDate, endDate])
        .orWhere(function () {
          this.where("start_date", "<=", startDate).andWhere(
            "end_date",
            ">=",
            endDate,
          );
        });
    });

  if (excludeId) {
    query.andWhereNot("id", excludeId);
  }

  return await query.first();
};

const create = async (userId, data) => {
  const payload = {
    user_id: userId,
    category_id: data.category_id,
    amount_limit: data.amount_limit,
    start_date: data.start_date,
    end_date: data.end_date,
    created_at: db.fn.now(),
    updated_at: null,
  };

  const [id] = await db("budgets").insert(payload);
  return await findById(id, userId);
};

const update = async (id, userId, data) => {
  await db("budgets")
    .where({
      id,
      user_id: userId,
    })
    .update({
      category_id: data.category_id,
      amount_limit: data.amount_limit,
      start_date: data.start_date,
      end_date: data.end_date,
      updated_at: db.fn.now(),
    });

  return await findById(id, userId);
};

const remove = async (id, userId) => {
  return await db("budgets")
    .where({
      id,
      user_id: userId,
    })
    .del();
};

const getSpentAmount = async (userId, categoryId, startDate, endDate) => {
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

const findByDateRange = async (userId, fromDate, toDate) => {
  return await baseSelect()
    .where("budgets.user_id", userId)
    .andWhere(function () {
      this.whereBetween("budgets.start_date", [fromDate, toDate])
        .orWhereBetween("budgets.end_date", [fromDate, toDate])
        .orWhere(function () {
          this.where("budgets.start_date", "<=", fromDate).andWhere(
            "budgets.end_date",
            ">=",
            toDate,
          );
        });
    })
    .orderBy("budgets.start_date", "desc");
};

// Endpoint này sẽ trả về tổng quan hạn mức theo đúng khoảng thời gian Reports đang chọn.
const getSpentAmountInRange = async (userId, categoryId, fromDate, toDate) => {
  const result = await db("transactions")
    .where("user_id", userId)
    .andWhere("category_id", categoryId)
    .andWhere("type", "expense")
    .andWhereRaw("DATE(transaction_date) >= ?", [fromDate])
    .andWhereRaw("DATE(transaction_date) <= ?", [toDate])
    .sum({ total_spent: "amount" })
    .first();

  return Number(result?.total_spent || 0);
};

module.exports = {
  findAllByUser,
  findById,
  findOverlap,
  create,
  update,
  remove,
  getSpentAmount,
  findByDateRange,
  getSpentAmountInRange,
};
