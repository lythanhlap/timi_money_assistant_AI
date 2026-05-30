const express = require("express");
const router = express.Router();

const aiController = require("../controllers/ai.controller");
const authMiddleware = require("../middlewares/auth.middleware");

router.post("/analyze-transaction", authMiddleware, aiController.analyzeTransaction);
router.get("/suggestions", authMiddleware, aiController.getAll);
router.get("/suggestions/:id", authMiddleware, aiController.getById);
router.post("/suggestions/generate", authMiddleware, aiController.generate);

module.exports = router;