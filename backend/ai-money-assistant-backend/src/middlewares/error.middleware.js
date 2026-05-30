const multer = require("multer");
const { stack } = require("../routes/ai.routes");

module.exports = (error, req, res, next) => {
  console.error("Global Error:", {
    message: error.message,
    stack: error.stack,
    statusCode: error.statusCode
  });

  if (error instanceof multer.MulterError) {
    if (error.code === 'LIMIT_FILE_SIZE') {
      return res.status(400).json({
        success: false,
        message: 'File upload vượt quá dung lượng cho phép'
      });
    }

    return res.status(400).json({
      success: false,
      message: error.message || 'Lỗi upload file'
    });
  }

  if (error.code === 'ER_DUP_ENTRY') {
    return res.status(409).json({
      success: false,
      message: 'Dữ liệu bị trùng'
    });
  }

  return res.status(error.statusCode || 500).json({
    success: false,
    message: error.message || "Internal server error",
  });
};
