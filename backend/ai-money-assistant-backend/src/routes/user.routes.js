const express = require('express');
const router = express.Router();

const userController = require('../controllers/user.controller');
const authMiddleware = require('../middlewares/auth.middleware');
const { validateRequest } = require('../middlewares/validate.middleware');
const { uploadReceipt } = require('../middlewares/upload.middleware');
const {
  updateProfileValidator,
  updateAvatarValidator,
  changePasswordValidator,
} = require('../validators/user.validator');


router.get('/profile', authMiddleware, validateRequest, userController.getProfile);
router.put('/profile', authMiddleware, updateProfileValidator, validateRequest, userController.updateProfile);
router.put('/avatar', authMiddleware, uploadReceipt.single('avatar'), userController.updateAvatar);
router.put('/change-password', authMiddleware, changePasswordValidator, validateRequest, userController.changePassword);

module.exports = router;