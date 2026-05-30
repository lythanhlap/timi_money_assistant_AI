const { body } = require("express-validator");

const updateProfileValidator = [
  body("full_name")
    .notEmpty()
    .withMessage("Họ tên không được để trống")
    .isLength({ min: 2, max: 100 })
    .withMessage("Họ tên phải từ 2 đến 100 ký tự"),

  body("phone")
    .optional()
    .isLength({ min: 8, max: 20 })
    .withMessage("Số điện thoại không hợp lệ"),
];

const updateAvatarValidator = [
  body("avatar")
    .notEmpty()
    .withMessage("Avatar không được để trống")
    .isURL()
    .withMessage("Avatar phải là URL hợp lệ"),
];

const changePasswordValidator = [
  body("old_password")
    .notEmpty()
    .withMessage("Mật khẩu cũ không được để trống"),

  body("new_password")
    .notEmpty()
    .withMessage("Mật khẩu mới không được để trống")
    .isLength({ min: 6 })
    .withMessage("Mật khẩu mới phải có ít nhất 6 ký tự"),
];

module.exports = {
  updateProfileValidator,
  updateAvatarValidator,
  changePasswordValidator,
};
