const express = require("express");
const router = express.Router();

const authRoutes = require("./auth.routes");
const userRoutes = require("./user.routes");
const categoryRoutes = require("./category.routes");
const transactionRoutes = require("./transaction.routes");
const budgetRoutes = require("./budget.routes");
const reportRoutes = require("./report.routes")
const dashboardRoutes = require('./dashboard.routes')
const receiptRoutes = require("./receipt.routes")
const voiceRoutes = require('./voice.routes')
const aiRoutes = require("./ai.routes")
const deviceTokenRoutes = require('./device-token.routes')
const notificationRoutes = require('./notification.routes')
const chatbotRoutes = require('./chatbot.routes')

router.use("/auth", authRoutes);
router.use("/users", userRoutes);
router.use("/categories", categoryRoutes);
router.use("/transactions", transactionRoutes);
router.use("/budgets", budgetRoutes);
router.use("/reports", reportRoutes)
router.use("/dashboard", dashboardRoutes)
router.use("/receipts", receiptRoutes)
router.use("/voice", voiceRoutes)
router.use("/ai", aiRoutes)
router.use("/device-tokens", deviceTokenRoutes)
router.use('/notifications', notificationRoutes)
router.use("/chatbot", chatbotRoutes)

module.exports = router;
