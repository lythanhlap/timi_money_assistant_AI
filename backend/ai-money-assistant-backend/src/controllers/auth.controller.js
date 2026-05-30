const authService = require("../services/auth.service");
const categoryService = require("../services/category.service")
const { successResponse, errorResponse } = require("../utils/response");
const asyncHandler = require('../utils/async-handler');


const register = async (req, res, next) => {
  try {
    const user = await authService.register(req.body);
    // Sau khi có userId mới gọi seed
    await categoryService.seedDefaultCategories(user.id);
    return successResponse(res, "Đăng ký tài khoản thành công", user, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const login = async (req, res, next) => {
  try {
    const result = await authService.login(req.body);

    return successResponse(res, "Đăng nhập thành công", result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

// const me = async (req, res, next) => {
//   try {
//     const user = await authService.getMe(req.user.id);

//     return successResponse(
//       res,
//       "Lấy thông tin người dùng thành công",
//       user,
//       200,
//     );
//   } catch (error) {
//     return errorResponse(res, error.message, error.statusCode || 500);
//   }
// };
const me = asyncHandler(async (req, res) => {
  const user = await authService.getMe(req.user.id);
  return successResponse(res, 'Lấy thông tin người dùng thành công', user, 200);
});

const googleLogin = async (req, res) => {
  try {
    const result = await authService.loginWithGoogle(req.body);

    if (result.is_new_user) {
      await categoryService.seedDefaultCategories(result.user.id);
    }

    return successResponse(res, "Đăng nhập Google thành công", result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  register,
  login,
  me,
  googleLogin,
};
