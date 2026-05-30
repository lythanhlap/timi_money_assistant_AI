const deviceTokenService = require('../services/device-token.service');
const { successResponse, errorResponse } = require('../utils/response');

const create = async (req, res) => {
  try {
    const result = await deviceTokenService.create(req.user.id, req.body);
    return successResponse(res, 'Lưu FCM token thành công', result, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const update = async (req, res) => {
  try {
    const result = await deviceTokenService.update(req.user.id, req.params.id, req.body);
    return successResponse(res, 'Cập nhật FCM token thành công', result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const remove = async (req, res) => {
  try {
    const result = await deviceTokenService.remove(req.user.id, req.params.id);
    return successResponse(res, 'Xóa FCM token thành công', result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const removeCurrent = async (req, res) => {
  try {
    const result = await deviceTokenService.removeByFcmToken(
      req.user.id,
      req.body.fcm_token,
    );

    return successResponse(res, 'Xóa FCM token hiện tại thành công', result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  create,
  update,
  remove,
  removeCurrent,
};