const aiService = require("../services/ai.service");
const { successResponse, errorResponse } = require("../utils/response");

const getAll = async (req, res) => {
  try {
    const result = await aiService.getAll(req.user.id);

    return successResponse(
      res,
      "Lấy danh sách gợi ý AI thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getById = async (req, res) => {
  try {
    const result = await aiService.getById(req.params.id, req.user.id);

    return successResponse(
      res,
      "Lấy chi tiết gợi ý AI thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const generate = async (req, res) => {
  try {
    const result = await aiService.generate(req.user.id);

    return successResponse(res, "Tạo gợi ý AI thành công", result, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const analyzeTransaction = async (req, res) => {
  try {
    const result = await aiService.analyzeTransaction(req.user.id, req.body);

    return successResponse(res, "Phân tích giao dịch thành công", result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  getAll,
  getById,
  generate,
  analyzeTransaction,
};
