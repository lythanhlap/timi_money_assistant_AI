const express = require('express');
const router = express.Router();

const controller = require('../controllers/device-token.controller');
const authMiddleware = require('../middlewares/auth.middleware');

router.post('/', authMiddleware, controller.create);
router.put('/:id', authMiddleware, controller.update);
router.delete('/:id', authMiddleware, controller.remove);
router.post('/logout', authMiddleware, controller.removeCurrent);

module.exports = router;