const Category = require("../models/category.model");
const db = require("../config/db");
const VALID_TYPES = ["income", "expense"];

const getAll = async (userId) => {
  return await Category.findAllByUser(userId);
};

const getById = async (userId, categoryId) => {
  const category = await Category.findByIdForUser(categoryId, userId);

  if (!category) {
    const error = new Error("Không tìm thấy danh mục");
    error.statusCode = 404;
    throw error;
  }

  return category;
};

const create = async (userId, { name, type, icon, color }) => {
  if (!name || !type) {
    const error = new Error(
      "Vui lòng nhập đầy đủ tên danh mục và loại danh mục",
    );
    error.statusCode = 400;
    throw error;
  }

  if (!VALID_TYPES.includes(type)) {
    const error = new Error("Loại danh mục không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  return await Category.create(userId, {
    name: name.trim(),
    type,
    icon,
    color,
  });
};

const update = async (userId, categoryId, { name, type, icon, color }) => {
  const category = await Category.findOwnedById(categoryId, userId);

  if (!category) {
    const error = new Error(
      "Danh mục không tồn tại hoặc bạn không có quyền chỉnh sửa",
    );
    error.statusCode = 404;
    throw error;
  }

  if (!name || !type) {
    const error = new Error(
      "Vui lòng nhập đầy đủ tên danh mục và loại danh mục",
    );
    error.statusCode = 400;
    throw error;
  }

  if (!VALID_TYPES.includes(type)) {
    const error = new Error("Loại danh mục không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  return await Category.update(categoryId, userId, {
    name: name.trim(),
    type,
    icon,
    color,
  });
};

const remove = async (userId, categoryId) => {
  const category = await Category.findOwnedById(categoryId, userId);

  if (!category) {
    const error = new Error(
      "Danh mục không tồn tại hoặc bạn không có quyền xóa",
    );
    error.statusCode = 404;
    throw error;
  }

  const transactionCountResult = await db("transactions")
    .where({
      user_id: userId,
      category_id: Number(categoryId),
    })
    .count({ count: "*" })
    .first();

  const budgetCountResult = await db("budgets")
    .where({
      user_id: userId,
      category_id: Number(categoryId),
    })
    .count({ count: "*" })
    .first();

  const transactionCount = Number(transactionCountResult?.count || 0);
  const budgetCount = Number(budgetCountResult?.count || 0);

  if (transactionCount > 0 || budgetCount > 0) {
    const error = new Error(
      "Không thể xóa danh mục này vì đang có giao dịch hoặc ngân sách liên quan",
    );
    error.statusCode = 409;
    throw error;
  }

  await Category.remove(categoryId, userId);

  return {
    id: Number(categoryId),
  };
};

const seedDefaultCategories = async (userId) => {
  const defaultCategories = [
    {
      name: "Ăn uống",
      type: "expense",
      icon: "restaurant",
      color: "#FF6B6B",
      user_id: userId,
    },
    {
      name: "Di chuyển",
      type: "expense",
      icon: "directions_car",
      color: "#4D96FF",
      user_id: userId,
    },
    {
      name: "Hóa đơn",
      type: "expense",
      icon: "receipt_long",
      color: "#ab1fd6ff",
      user_id: userId,
    },
    {
      name: "Lương",
      type: "income",
      icon: "payments",
      color: "#2ecc71",
      user_id: userId,
    },
    {
      name: "Thưởng",
      type: "income",
      icon: "card_giftcard",
      color: "#f1c40f",
      user_id: userId,
    },
  ];

  for (const cat of defaultCategories) {
    await create(userId, cat);
  }
};

module.exports = {
  getAll,
  getById,
  create,
  update,
  remove,
  seedDefaultCategories,
};
