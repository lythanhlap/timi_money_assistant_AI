const { body, param } = require("express-validator");

const notificationIdValidator = [
  param("id").isInt({ min: 1 }).withMessage("ID thông báo không hợp lệ"),
];

const sendNotificationValidator = [
  body("title")
    .optional()
    .isLength({ min: 1, max: 255 })
    .withMessage("Tiêu đề thông báo không hợp lệ"),

  body("content")
    .optional()
    .isLength({ min: 1 })
    .withMessage("Nội dung thông báo không hợp lệ"),
];

module.exports = {
  notificationIdValidator,
  sendNotificationValidator,
};
