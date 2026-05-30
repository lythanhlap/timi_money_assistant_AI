const chatbotService = require('../services/chatbot.service');
const { successResponse, errorResponse } = require('../utils/response');

const sendMessage = async (req, res) => {
  try {
    const result = await chatbotService.sendMessage(req.user.id, req.body);

    return successResponse(
      res,
      'Chatbot trả lời thành công',
      result,
      200
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
    console.error('Chatbot controller sendMessage error:', error);
  }
};

const getMessages = async (req, res) => {
  try {
    const result = await chatbotService.getMessages(req.user.id, req.query);

    return successResponse(
      res,
      'Lấy lịch sử chatbot thành công',
      result,
      200
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
    console.error('Chatbot controller getMessage error:', error);
  }
};

const clearMessages = async (req, res) => {
  try {
    const result = await chatbotService.clearMessages(req.user.id);

    return successResponse(
      res,
      'Xóa lịch sử chatbot thành công',
      result,
      200
    );
  } catch (error) {
    return errorResponse(res, error.message, error.statusCode || 500);
  }
};

module.exports = {
  sendMessage,
  getMessages,
  clearMessages,
};