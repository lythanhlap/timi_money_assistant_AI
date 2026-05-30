const Transaction = require("../models/transaction.model");
const Category = require("../models/category.model");

const VALID_TYPES = ["income", "expense"];
const VALID_INPUT_METHODS = ["manual", "receipt", "voice"];

const validateTransactionData = async (userId, data) => {
  const { category_id, type, amount, title, transaction_date, input_method } =
    data;

  if (!type || !amount || !title || !transaction_date || !input_method) {
    const error = new Error(
      "Vui lòng nhập đầy đủ type, amount, title, transaction_date, input_method",
    );
    error.statusCode = 400;
    throw error;
  }

  if (!VALID_TYPES.includes(type)) {
    const error = new Error("Loại giao dịch không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (!VALID_INPUT_METHODS.includes(input_method)) {
    const error = new Error("Phương thức nhập giao dịch không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (Number(amount) <= 0) {
    const error = new Error("Số tiền phải lớn hơn 0");
    error.statusCode = 400;
    throw error;
  }

  if (!String(title).trim()) {
    const error = new Error("Nội dung giao dịch không được để trống");
    error.statusCode = 400;
    throw error;
  }

  if (isNaN(new Date(transaction_date).getTime())) {
    const error = new Error("Ngày giao dịch không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (category_id) {
    const category = await Category.findByIdForUser(category_id, userId);

    if (!category) {
      const error = new Error("Danh mục không tồn tại");
      error.statusCode = 404;
      throw error;
    }

    if (category.type !== type) {
      const error = new Error("Loại danh mục không khớp với loại giao dịch");
      error.statusCode = 400;
      throw error;
    }
  }
};

const getAll = async (userId, filters = {}) => {
  if (filters.type && !VALID_TYPES.includes(filters.type)) {
    const error = new Error("Bộ lọc type không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  return await Transaction.findAllByUser(userId, filters);
};

const getById = async (userId, transactionId) => {
  const transaction = await Transaction.findById(transactionId, userId);

  if (!transaction) {
    const error = new Error("Không tìm thấy giao dịch");
    error.statusCode = 404;
    throw error;
  }

  return transaction;
};

const create = async (userId, data) => {
  await validateTransactionData(userId, data);

  return await Transaction.create(userId, {
    category_id: data.category_id ? Number(data.category_id) : null,
    type: data.type,
    amount: Number(data.amount),
    title: data.title.trim(),
    note: data.note || null,
    transaction_date: data.transaction_date,
    input_method: data.input_method,
  });
};

const update = async (userId, transactionId, data) => {
  const existingTransaction = await Transaction.findById(transactionId, userId);

  if (!existingTransaction) {
    const error = new Error(
      "Giao dịch không tồn tại hoặc bạn không có quyền chỉnh sửa",
    );
    error.statusCode = 404;
    throw error;
  }

  await validateTransactionData(userId, data);

  return await Transaction.update(transactionId, userId, {
    category_id: data.category_id ? Number(data.category_id) : null,
    type: data.type,
    amount: Number(data.amount),
    title: data.title.trim(),
    note: data.note || null,
    transaction_date: data.transaction_date,
    input_method: data.input_method,
  });
};

const remove = async (userId, transactionId) => {
  const existingTransaction = await Transaction.findById(transactionId, userId);

  if (!existingTransaction) {
    const error = new Error(
      "Giao dịch không tồn tại hoặc bạn không có quyền xóa",
    );
    error.statusCode = 404;
    throw error;
  }

  await Transaction.remove(transactionId, userId);

  return {
    id: Number(transactionId),
  };
};

const updateCategory = async (userId, transactionId, categoryId) => {
  //Kiểm tra giao dịch tồn tại
  const transaction = await Transaction.findById(transactionId, userId);
  if (!transaction) {
    const error = new Error("Giao dịch không tồn tại");
    error.statusCode = 404;
    throw error;
  }

  //Nếu gán category (không phải null)
  if (categoryId) {
    const category = await Category.findByIdForUser(categoryId, userId);
    if (!category) {
      const error = new Error("Danh mục không tồn tại");
      error.statusCode = 404;
      throw error;
    }

    // Kiểm tra loại danh mục có khớp với loại giao dịch hiện tại không
    if (category.type !== transaction.type) {
      const error = new Error("Loại danh mục không khớp với loại giao dịch");
      error.statusCode = 400;
      throw error;
    }
  }

  return await Transaction.updateCategory(transactionId, userId, categoryId);
};


module.exports = {
  getAll,
  getById,
  create,
  update,
  remove,
  updateCategory
};
