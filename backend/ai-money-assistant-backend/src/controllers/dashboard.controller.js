const dashboardService = require("../services/dashboard.service");
const { successResponse, errorResponse } = require("../utils/response");

const getDashboard = async (req, res) => {
  try {
    const result = await dashboardService.getDashboard(req.user.id, req.query);

    return successResponse(
      res,
      "Lấy dữ liệu dashboard thành công",
      result,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  getDashboard,
};
