const reportService = require("../services/report.service");
const { successResponse, errorResponse } = require("../utils/response");

const getOverview = async (req, res) => {
  try {
    const result = await reportService.getOverview(req.user.id, req.query);

    return successResponse(
      res,
      "Lấy báo cáo tổng quan thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getDailyReport = async (req, res) => {
  try {
    const result = await reportService.getDailyReport(req.user.id, req.query);

    return successResponse(
      res,
      "Lấy báo cáo theo ngày thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getWeeklyReport = async (req, res) => {
  try {
    const result = await reportService.getWeeklyReport(req.user.id, req.query);

    return successResponse(
      res,
      "Lấy báo cáo theo tuần thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getMonthlyReport = async (req, res) => {
  try {
    const result = await reportService.getMonthlyReport(req.user.id, req.query);

    return successResponse(
      res,
      "Lấy báo cáo theo tháng thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getByCategoryReport = async (req, res) => {
  try {
    const result = await reportService.getByCategoryReport(
      req.user.id,
      req.query,
    );

    return successResponse(
      res,
      "Lấy báo cáo theo danh mục thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getCashFlowReport = async (req, res) => {
  try {
    const result = await reportService.getCashFlowReport(
      req.user.id,
      req.query,
    );

    return successResponse(
      res,
      "Lấy báo cáo cash flow thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  getOverview,
  getDailyReport,
  getWeeklyReport,
  getMonthlyReport,
  getByCategoryReport,
  getCashFlowReport,
};
