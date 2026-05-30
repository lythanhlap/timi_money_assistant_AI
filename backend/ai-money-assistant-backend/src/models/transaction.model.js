const db = require("../config/db");

const applyFilters = (query, userId, filters = {}) => {
  query.where("transactions.user_id", userId);

  if (filters.type) {
    query.andWhere("transactions.type", filters.type);
  }

  if (filters.category_id) {
    query.andWhere("transactions.category_id", Number(filters.category_id));
  }

  if (filters.from_date) {
    query.andWhere("transactions.transaction_date", ">=", filters.from_date);
  }

  if (filters.to_date) {
    query.andWhere("transactions.transaction_date", "<=", filters.to_date);
  }

  return query;
};

const baseSelect = () => {
  return db("transactions")
    .leftJoin("categories", "transactions.category_id", "categories.id")
    .leftJoin("receipt_scans", "receipt_scans.transaction_id", "transactions.id")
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
      "receipt_scans.image_url as receipt_image_url",
    );
};

const findAllByUser = async (userId, filters = {}) => {
  const query = baseSelect();

  applyFilters(query, userId, filters);

  return await query.orderBy("transactions.transaction_date", "desc");
};

const findById = async (id, userId) => {
  return await baseSelect()
    .where("transactions.id", id)
    .andWhere("transactions.user_id", userId)
    .first();
};

const create = async (userId, data) => {
  const payload = {
    user_id: userId,
    category_id: data.category_id || null,
    type: data.type,
    amount: data.amount,
    title: data.title,
    note: data.note || null,
    transaction_date: data.transaction_date,
    input_method: data.input_method,
    created_at: db.fn.now(),
    updated_at: null,
  };

  const [id] = await db("transactions").insert(payload);
  return await findById(id, userId);
};

const update = async (id, userId, data) => {
  await db("transactions")
    .where({
      id,
      user_id: userId,
    })
    .update({
      category_id: data.category_id || null,
      type: data.type,
      amount: data.amount,
      title: data.title,
      note: data.note || null,
      transaction_date: data.transaction_date,
      input_method: data.input_method,
      updated_at: db.fn.now(),
    });

  return await findById(id, userId);
};

const remove = async (id, userId) => {
  return await db("transactions")
    .where({
      id,
      user_id: userId,
    })
    .del();
};

// change category
const updateCategory = async (id, userId, categoryId) => {
  await db("transactions")
    .where({ id, user_id: userId })
    .update({
      category_id: categoryId,
      updated_at: db.fn.now(),
    });

  return await findById(id, userId);
};

module.exports = {
  findAllByUser,
  findById,
  create,
  update,
  remove,
  updateCategory
};
