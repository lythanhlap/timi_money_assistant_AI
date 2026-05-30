const { body } = require("express-validator");

const registerValidator = [
  body("full_name")
    .notEmpty()
    .withMessage("Họ tên không được để trống")
    .isLength({ min: 2, max: 100 })
    .withMessage("Họ tên phải từ 2 đến 100 ký tự"),

  body("email")
    .notEmpty()
    .withMessage("Email không được để trống")
    .isEmail()
    .withMessage("Email không đúng định dạng")
    .normalizeEmail(),

  body("password")
    .notEmpty()
    .withMessage("Mật khẩu không được để trống")
    .isLength({ min: 6 })
    .withMessage("Mật khẩu phải có ít nhất 6 ký tự"),

  body("phone")
    .optional()
    .isLength({ min: 8, max: 20 })
    .withMessage("Số điện thoại không hợp lệ"),
];

const loginValidator = [
  body("email")
    .notEmpty()
    .withMessage("Email không được để trống")
    .isEmail()
    .withMessage("Email không đúng định dạng")
    .normalizeEmail(),

  body("password").notEmpty().withMessage("Mật khẩu không được để trống"),
];

module.exports = {
  registerValidator,
  loginValidator,
};
