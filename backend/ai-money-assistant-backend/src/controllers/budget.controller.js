const budgetService = require("../services/budget.service");
const { successResponse, errorResponse } = require("../utils/response");

const getAll = async (req, res) => {
  try {
    const budgets = await budgetService.getAll(req.user.id);

    return successResponse(
      res,
      "Lấy danh sách ngân sách thành công",
      budgets,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getById = async (req, res) => {
  try {
    const budget = await budgetService.getById(req.user.id, req.params.id);

    return successResponse(
      res,
      "Lấy chi tiết ngân sách thành công",
      budget,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const create = async (req, res) => {
  try {
    const budget = await budgetService.create(req.user.id, req.body);

    return successResponse(res, "Tạo ngân sách thành công", budget, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const update = async (req, res) => {
  try {
    const budget = await budgetService.update(
      req.user.id,
      req.params.id,
      req.body,
    );

    return successResponse(res, "Cập nhật ngân sách thành công", budget, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const remove = async (req, res) => {
  try {
    const result = await budgetService.remove(req.user.id, req.params.id);

    return successResponse(res, "Xóa ngân sách thành công", result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getProgress = async (req, res) => {
  try {
    const result = await budgetService.getProgress(req.user.id, req.params.id);

    return successResponse(
      res,
      "Lấy tiến độ ngân sách thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getWarnings = async (req, res) => {
  try {
    const result = await budgetService.getWarnings(req.user.id);

    return successResponse(
      res,
      "Lấy danh sách cảnh báo ngân sách thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getOverview = async (req, res) => {
  try {
    const result = await budgetService.getOverview(req.user.id, req.query);

    return successResponse(
      res,
      "Lấy tổng quan hạn mức ngân sách thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};


module.exports = {
  getAll,
  getById,
  create,
  update,
  remove,
  getProgress,
  getWarnings,
  getOverview,
};
