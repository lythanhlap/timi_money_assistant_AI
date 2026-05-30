const transactionService = require("../services/transaction.service");
const { successResponse, errorResponse } = require("../utils/response");

const getAll = async (req, res) => {
  try {
    const transactions = await transactionService.getAll(
      req.user.id,
      req.query,
    );

    return successResponse(
      res,
      "Lấy danh sách giao dịch thành công",
      transactions,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getById = async (req, res) => {
  try {
    const transaction = await transactionService.getById(
      req.user.id,
      req.params.id,
    );

    return successResponse(
      res,
      "Lấy chi tiết giao dịch thành công",
      transaction,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const create = async (req, res) => {
  try {
    const transaction = await transactionService.create(req.user.id, req.body);

    return successResponse(res, "Tạo giao dịch thành công", transaction, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const update = async (req, res) => {
  try {
    const transaction = await transactionService.update(
      req.user.id,
      req.params.id,
      req.body,
    );

    return successResponse(
      res,
      "Cập nhật giao dịch thành công",
      transaction,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const remove = async (req, res) => {
  try {
    const result = await transactionService.remove(req.user.id, req.params.id);

    return successResponse(res, "Xóa giao dịch thành công", result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const updateCategory = async (req, res) => {
  try {
    const {category_id} = req.body;
    const transaction = await transactionService.updateCategory(
      req.user.id,
      req.params.id,
      category_id
    );

    return successResponse(res, "Cập nhật danh mục thành công", transaction, 200)
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500)
  }
};

module.exports = {
  getAll,
  getById,
  create,
  update,
  remove,
  updateCategory,
};
