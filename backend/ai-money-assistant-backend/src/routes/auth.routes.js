const express = require('express');
const router = express.Router();

const authController = require('../controllers/auth.controller');
const authMiddleware = require('../middlewares/auth.middleware');
const { validateRequest } = require('../middlewares/validate.middleware');
const { registerValidator, loginValidator } = require('../validators/auth.validator');


router.post('/register', registerValidator, validateRequest, authController.register);
router.post('/login', validateRequest, authController.login);
router.post('/google', authController.googleLogin);
router.get('/me', authMiddleware, authController.me);

module.exports = router;