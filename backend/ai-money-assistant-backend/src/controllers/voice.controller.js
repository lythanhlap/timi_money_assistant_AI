const voiceService = require('../services/voice.service');
const { successResponse, errorResponse } = require('../utils/response');

const parseVoice = async (req, res) => {
  try {
    const result = await voiceService.parseVoice(req.user.id, {
      file: req.file,
      transcript: req.body.transcript
    });

    return successResponse(
      res,
      'Phân tích giọng nói thành công',
      result,
      201
    );
  } catch (error) {
    return errorResponse(
      res,
      error.message,
      error.statusCode || 500
    );
  }
};

const getAll = async (req, res) => {
  try {
    const result = await voiceService.getAll(req.user.id);

    return successResponse(
      res,
      'Lấy danh sách dữ liệu giọng nói thành công',
      result,
      200
    );
  } catch (error) {
    return errorResponse(
      res,
      error.message,
      error.statusCode || 500
    );
  }
};

const getById = async (req, res) => {
  try {
    const result = await voiceService.getById(req.user.id, req.params.id);

    return successResponse(
      res,
      'Lấy chi tiết dữ liệu giọng nói thành công',
      result,
      200
    );
  } catch (error) {
    return errorResponse(
      res,
      error.message,
      error.statusCode || 500
    );
  }
};

const createTransactionFromVoice = async (req, res) => {
  try {
    const result = await voiceService.createTransactionFromVoice(req.user.id, req.body);

    return successResponse(
      res,
      'Tạo giao dịch từ giọng nói thành công',
      result,
      201
    );
  } catch (error) {
    return errorResponse(
      res,
      error.message,
      error.statusCode || 500
    );
  }
};

module.exports = {
  parseVoice,
  getAll,
  getById,
  createTransactionFromVoice
};