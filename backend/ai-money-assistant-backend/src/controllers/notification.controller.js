const notificationService = require('../services/notification.service');
const { successResponse, errorResponse } = require('../utils/response');

const getAll = async (req, res) => {
  try {
    const result = await notificationService.getAll(req.user.id);
    return successResponse(res, 'Lấy danh sách thông báo thành công', result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getById = async (req, res) => {
  try {
    const result = await notificationService.getById(req.user.id, req.params.id);
    return successResponse(res, 'Lấy chi tiết thông báo thành công', result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const markAsRead = async (req, res) => {
  try {
    const result = await notificationService.markAsRead(req.user.id, req.params.id);
    return successResponse(res, 'Đánh dấu đã đọc thành công', result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const sendReminder = async (req, res) => {
  try {
    const result = await notificationService.sendReminder(req.user.id, req.body);
    return successResponse(res, 'Gửi nhắc nhở ghi chi tiêu thành công', result, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const sendBudgetWarning = async (req, res) => {
  try {
    const result = await notificationService.sendBudgetWarning(req.user.id, req.body);
    return successResponse(res, 'Gửi cảnh báo sắp vượt ngân sách thành công', result, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const sendBudgetExceeded = async (req, res) => {
  try {
    const result = await notificationService.sendBudgetExceeded(req.user.id, req.body);
    return successResponse(res, 'Gửi cảnh báo vượt ngân sách thành công', result, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  getAll,
  getById,
  markAsRead,
  sendReminder,
  sendBudgetWarning,
  sendBudgetExceeded
};