const express = require('express');
const router = express.Router();

const reportController = require('../controllers/report.controller');
const authMiddleware = require('../middlewares/auth.middleware');

router.get('/overview', authMiddleware, reportController.getOverview);
router.get('/daily', authMiddleware, reportController.getDailyReport);
router.get('/weekly', authMiddleware, reportController.getWeeklyReport);
router.get('/monthly', authMiddleware, reportController.getMonthlyReport);
router.get('/by-category', authMiddleware, reportController.getByCategoryReport);
router.get('/cash-flow', authMiddleware, reportController.getCashFlowReport);

module.exports = router;