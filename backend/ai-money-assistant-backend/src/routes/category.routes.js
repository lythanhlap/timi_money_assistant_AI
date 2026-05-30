const express = require("express");
const router = express.Router();

const categoryController = require("../controllers/category.controller");
const authMiddleware = require("../middlewares/auth.middleware");
const { validateRequest } = require('../middlewares/validate.middleware');
const {
  categoryIdValidator,
  createCategoryValidator,
  updateCategoryValidator,
} = require('../validators/category.validator');


router.get("/", authMiddleware, validateRequest, categoryController.getAll);
router.get("/:id", authMiddleware, categoryIdValidator, validateRequest, categoryController.getById);
router.post("/", authMiddleware, validateRequest, categoryController.create);
router.put("/:id", authMiddleware, updateCategoryValidator, validateRequest, categoryController.update);
router.delete("/:id", authMiddleware, categoryIdValidator, validateRequest, categoryController.remove);

module.exports = router;
