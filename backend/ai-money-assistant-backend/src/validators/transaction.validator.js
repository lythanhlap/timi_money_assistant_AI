const { body, param, query } = require('express-validator');

const transactionIdValidator = [
  param('id')
    .isInt({ min: 1 })
    .withMessage('ID giao dịch không hợp lệ')
];

const createTransactionValidator = [
  body('category_id')
    .optional({ nullable: true })
    .isInt({ min: 1 })
    .withMessage('category_id không hợp lệ'),

  body('type')
    .notEmpty()
    .withMessage('Loại giao dịch không được để trống')
    .isIn(['income', 'expense'])
    .withMessage('Loại giao dịch phải là income hoặc expense'),

  body('amount')
    .notEmpty()
    .withMessage('Số tiền không được để trống')
    .isFloat({ gt: 0 })
    .withMessage('Số tiền phải lớn hơn 0'),

  body('title')
    .notEmpty()
    .withMessage('Nội dung giao dịch không được để trống')
    .isLength({ min: 1, max: 255 })
    .withMessage('Nội dung giao dịch tối đa 255 ký tự'),

  body('note')
    .optional({ nullable: true, checkFalsy: true })
    .isString()
    .withMessage('Ghi chú phải là chuỗi'),

  body('transaction_date')
    .notEmpty()
    .withMessage('Ngày giao dịch không được để trống')
    .isISO8601()
    .withMessage('Ngày giao dịch không đúng định dạng'),

  body('input_method')
    .notEmpty()
    .withMessage('Phương thức nhập không được để trống')
    .isIn(['manual', 'receipt', 'voice'])
    .withMessage('Phương thức nhập không hợp lệ')
];

const updateTransactionValidator = [
  ...transactionIdValidator,
  ...createTransactionValidator
];

const listTransactionValidator = [
  query('type')
    .optional()
    .isIn(['income', 'expense'])
    .withMessage('Bộ lọc type không hợp lệ'),

  query('category_id')
    .optional()
    .isInt({ min: 1 })
    .withMessage('category_id không hợp lệ'),

  query('from_date')
    .optional()
    .isISO8601()
    .withMessage('from_date không hợp lệ'),

  query('to_date')
    .optional()
    .isISO8601()
    .withMessage('to_date không hợp lệ')
];

module.exports = {
  transactionIdValidator,
  createTransactionValidator,
  updateTransactionValidator,
  listTransactionValidator
};