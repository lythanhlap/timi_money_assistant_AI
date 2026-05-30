const express = require("express");
const router = express.Router();

const voiceController = require("../controllers/voice.controller");
const authMiddleware = require("../middlewares/auth.middleware");
const { uploadAudio } = require("../middlewares/upload.middleware");

router.post("/parse", authMiddleware, uploadAudio.single("audio"), voiceController.parseVoice);

router.post("/create-transaction", authMiddleware, voiceController.createTransactionFromVoice );

router.get("/", authMiddleware, voiceController.getAll);
router.get("/:id", authMiddleware, voiceController.getById);

module.exports = router;
