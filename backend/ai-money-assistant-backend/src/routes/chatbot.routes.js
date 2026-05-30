const express = require('express');
const router = express.Router();

const chatbotController = require('../controllers/chatbot.controller');
const authMiddleware = require('../middlewares/auth.middleware');

router.get('/messages', authMiddleware, chatbotController.getMessages);
router.post('/messages', authMiddleware, chatbotController.sendMessage);
router.delete('/messages', authMiddleware, chatbotController.clearMessages);

module.exports = router;