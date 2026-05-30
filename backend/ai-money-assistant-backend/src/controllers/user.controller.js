const userService = require("../services/user.service");
const { successResponse, errorResponse } = require("../utils/response");

const getProfile = async (req, res) => {
  try {
    const user = await userService.getProfile(req.user.id);

    return successResponse(res, "Lấy thông tin hồ sơ thành công", user, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const updateProfile = async (req, res) => {
  try {
    const user = await userService.updateProfile(req.user.id, req.body);

    return successResponse(res, "Cập nhật hồ sơ thành công", user, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const updateAvatar = async (req, res) => {
  try {
    const user = await userService.updateAvatar(req.user.id, req.file);

    return successResponse(res, "Cập nhật avatar thành công", user, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const changePassword = async (req, res) => {
  try {
    const result = await userService.changePassword(req.user.id, req.body);

    return successResponse(res, "Đổi mật khẩu thành công", result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  getProfile,
  updateProfile,
  updateAvatar,
  changePassword,
};
