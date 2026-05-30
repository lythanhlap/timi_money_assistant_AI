const express = require("express");
const router = express.Router();

const budgetController = require("../controllers/budget.controller");
const authMiddleware = require("../middlewares/auth.middleware");
const { validateRequest } = require("../middlewares/validate.middleware");
const {
  budgetIdValidator,
  createBudgetValidator,
  updateBudgetValidator,
} = require("../validators/budget.validator");

router.get("/", authMiddleware, validateRequest, budgetController.getAll);
router.get("/warnings", authMiddleware, budgetController.getWarnings);
router.get("/overview", authMiddleware, budgetController.getOverview);
router.get("/:id/progress", authMiddleware, budgetController.getProgress);
router.get("/:id", authMiddleware, budgetController.getById);
router.post("/", authMiddleware, createBudgetValidator, validateRequest, budgetController.create);
router.put("/:id", authMiddleware, updateBudgetValidator, validateRequest, budgetController.update);
router.delete("/:id", authMiddleware, budgetIdValidator, budgetController.remove);

module.exports = router;
