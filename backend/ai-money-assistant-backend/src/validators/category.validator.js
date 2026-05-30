const { body, param } = require("express-validator");

const categoryIdValidator = [
  param("id").isInt({ min: 1 }).withMessage("ID danh mục không hợp lệ"),
];

const createCategoryValidator = [
  body("name")
    .notEmpty()
    .withMessage("Tên danh mục không được để trống")
    .isLength({ min: 1, max: 100 })
    .withMessage("Tên danh mục tối đa 100 ký tự"),

  body("type")
    .notEmpty()
    .withMessage("Loại danh mục không được để trống")
    .isIn(["income", "expense"])
    .withMessage("Loại danh mục phải là income hoặc expense"),

  body("icon").optional().isString().withMessage("Icon phải là chuỗi"),

  body("color").optional().isString().withMessage("Color phải là chuỗi"),
];

const updateCategoryValidator = [
  ...categoryIdValidator,
  ...createCategoryValidator,
];

module.exports = {
  categoryIdValidator,
  createCategoryValidator,
  updateCategoryValidator,
};
