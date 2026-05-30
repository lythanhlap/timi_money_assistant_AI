const categoryService = require("../services/category.service");
const { successResponse, errorResponse } = require("../utils/response");

const getAll = async (req, res) => {
  try {
    const categories = await categoryService.getAll(req.user.id);

    return successResponse(
      res,
      "Lấy danh sách danh mục thành công",
      categories,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const getById = async (req, res) => {
  try {
    const category = await categoryService.getById(req.user.id, req.params.id);

    return successResponse(
      res,
      "Lấy chi tiết danh mục thành công",
      category,
      200,
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const create = async (req, res) => {
  try {
    const category = await categoryService.create(req.user.id, req.body);

    return successResponse(res, "Tạo danh mục thành công", category, 201);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const update = async (req, res) => {
  try {
    const category = await categoryService.update(
      req.user.id,
      req.params.id,
      req.body,
    );

    return successResponse(res, "Cập nhật danh mục thành công", category, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

const remove = async (req, res) => {
  try {
    const result = await categoryService.remove(req.user.id, req.params.id);

    return successResponse(res, "Xóa danh mục thành công", result, 200);
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  getAll,
  getById,
  create,
  update,
  remove,
};
