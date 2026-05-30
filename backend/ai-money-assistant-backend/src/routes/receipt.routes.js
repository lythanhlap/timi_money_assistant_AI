const express = require("express");
const router = express.Router();

const receiptController = require("../controllers/receipt.controller");
const authMiddleware = require("../middlewares/auth.middleware");
const { uploadReceipt } = require("../middlewares/upload.middleware");

router.post(
  "/scan",
  authMiddleware,
  uploadReceipt.single("receipt"),
  receiptController.scanReceipt,
);

//Quét có phân tách (scan-split)
router.post(
  "/scan-split",
  authMiddleware,
  uploadReceipt.single("receipt"),
  receiptController.scanReceiptSplit,
);

router.post(
  "/create-transaction",
  authMiddleware,
  receiptController.createTransactionFromReceipt,
);


router.get("/", authMiddleware, receiptController.getAll);
router.get("/:id", authMiddleware, receiptController.getById);
router.post("/split-transactions", authMiddleware, receiptController.createSplitTransactions);


module.exports = router;
