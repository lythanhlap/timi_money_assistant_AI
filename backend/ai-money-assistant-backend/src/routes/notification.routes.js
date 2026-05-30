const express = require('express');
const router = express.Router();

const controller = require('../controllers/notification.controller');
const authMiddleware = require('../middlewares/auth.middleware');
const { validateRequest } = require('../middlewares/validate.middleware');
const {
  notificationIdValidator,
  sendNotificationValidator,
} = require('../validators/notification.validator');


router.get('/', authMiddleware, controller.getAll);
router.get('/:id', authMiddleware, controller.getById);
router.patch('/:id/read', authMiddleware, controller.markAsRead);

router.post('/reminder', authMiddleware, controller.sendReminder);
router.post('/budget-warning', authMiddleware, controller.sendBudgetWarning);
router.post('/budget-exceeded', authMiddleware, controller.sendBudgetExceeded);

// Route test/manual gửi notification
// router.post('/send-test', authMiddleware, controller.sendTest);

module.exports = router;