const receiptService = require("../services/receipt.service");
const { successResponse, errorResponse } = require("../utils/response");

const scanReceipt = async (req, res) => {
  try {
    const result = await receiptService.scanReceipt(req.user.id, req.file);

    return successResponse(res, "Quét hóa đơn thành công", result, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getAll = async (req, res) => {
  try {
    const result = await receiptService.getAll(req.user.id);

    return successResponse(
      res,
      "Lấy danh sách bản quét hóa đơn thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getById = async (req, res) => {
  try {
    const result = await receiptService.getById(req.user.id, req.params.id);

    return successResponse(
      res,
      "Lấy chi tiết bản quét hóa đơn thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const createTransactionFromReceipt = async (req, res) => {
  try {
    const result = await receiptService.createTransactionFromReceipt(
      req.user.id,
      req.body,
    );

    return successResponse(
      res,
      "Tạo giao dịch từ hóa đơn thành công",
      result,
      201,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const createSplitTransactions = async (req, res) => {
  try {
    const result = await receiptService.createSplitTransactions(req.user.id, req.body);
    return successResponse(res, "Đã tách giao dịch thành công", result, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const scanReceiptSplit = async (req, res) => {
  try {
    const result = await receiptService.scanReceiptSplit(req.user.id, req.file);
    return successResponse(res, "Quét và phân tách hóa đơn thành công", result, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  scanReceipt,
  getAll,
  getById,
  createTransactionFromReceipt,
  createSplitTransactions,
  scanReceiptSplit
};
