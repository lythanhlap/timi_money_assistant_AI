const { body, param } = require("express-validator");

const budgetIdValidator = [
  param("id").isInt({ min: 1 }).withMessage("ID ngân sách không hợp lệ"),
];

const createBudgetValidator = [
  body("category_id")
    .notEmpty()
    .withMessage("category_id không được để trống")
    .isInt({ min: 1 })
    .withMessage("category_id không hợp lệ"),

  body("amount_limit")
    .notEmpty()
    .withMessage("Hạn mức ngân sách không được để trống")
    .isFloat({ gt: 0 })
    .withMessage("Hạn mức ngân sách phải lớn hơn 0"),

  body("start_date")
    .notEmpty()
    .withMessage("Ngày bắt đầu không được để trống")
    .isISO8601()
    .withMessage("Ngày bắt đầu không hợp lệ"),

  body("end_date")
    .notEmpty()
    .withMessage("Ngày kết thúc không được để trống")
    .isISO8601()
    .withMessage("Ngày kết thúc không hợp lệ"),
];

const updateBudgetValidator = [...budgetIdValidator, ...createBudgetValidator];

module.exports = {
  budgetIdValidator,
  createBudgetValidator,
  updateBudgetValidator,
};
