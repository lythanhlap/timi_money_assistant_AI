const express = require("express");
const router = express.Router();

const transactionController = require("../controllers/transaction.controller");
const authMiddleware = require("../middlewares/auth.middleware");
const { validateRequest } = require('../middlewares/validate.middleware');
const {
  transactionIdValidator,
  createTransactionValidator,
  updateTransactionValidator,
  listTransactionValidator
} = require('../validators/transaction.validator');


router.get("/", authMiddleware, listTransactionValidator, validateRequest, transactionController.getAll);
router.get("/:id", authMiddleware, transactionIdValidator, validateRequest, transactionController.getById);
router.post("/", authMiddleware, createTransactionValidator, validateRequest, transactionController.create);
router.put("/:id", authMiddleware, updateTransactionValidator, validateRequest, transactionController.update);
router.delete("/:id", authMiddleware, transactionIdValidator, validateRequest, transactionController.remove);
router.patch("/:id/category", authMiddleware, transactionController.updateCategory);



module.exports = router;
