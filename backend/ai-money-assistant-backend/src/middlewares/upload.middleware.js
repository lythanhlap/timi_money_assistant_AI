const multer = require("multer");
const path = require("path");
const fs = require("fs");

const receiptDir = path.join(__dirname, "..", "uploads", "receipts");
const audioDir = path.join(__dirname, '..', 'uploads', 'audios');


if (!fs.existsSync(receiptDir)) {
  fs.mkdirSync(receiptDir, { recursive: true });
}

// audio exists ?
if(!fs.existsSync(audioDir)){
  fs.mkdirSync(audioDir, {recursive: true});
}


// const storage = multer.diskStorage({
//   destination: (req, file, cb) => {
//     if (file.fieldname === 'receipt') {
//       return cb(null, receiptDir);
//     }

//     if (file.fieldname === 'audio') {
//       return cb(null, audioDir);
//     }

//     cb(new Error('Trường file upload không hợp lệ'));
//   },
//   filename: (req, file, cb) => {
//     const ext = path.extname(file.originalname);

//     if (file.fieldname === 'receipt') {
//       return cb(null, `receipt_${Date.now()}${ext}`);
//     }

//     if (file.fieldname === 'audio') {
//       return cb(null, `audio_${Date.now()}${ext}`);
//     }

//     cb(new Error('Không thể tạo tên file'));
//   }
// });

const storage = multer.memoryStorage();

const fileFilter = (req, file, cb) => {
  const allowedTypes = /jpg|jpeg|png|webp/;
  const ext = allowedTypes.test(path.extname(file.originalname).toLowerCase());
  const mime = allowedTypes.test(file.mimetype.split("/").pop());

  if (ext && mime) {
    return cb(null, true);
  }

  cb(new Error("Chỉ cho phép upload ảnh định dạng jpg, jpeg, png, webp"));
};

// Fontend sẽ chuyển đổi ảnh từ HEIC xang JPG sau đó mới gửi đến server 
const imageFileFilter = (req, file, cb) => {
  const allowedExt = ['.jpg', '.jpeg', '.png', '.webp'];
  const ext = path.extname(file.originalname).toLowerCase();

  if (!allowedExt.includes(ext)) {
    return cb(new Error('Chỉ cho phép upload ảnh định dạng jpg, jpeg, png, webp'));
  }

  cb(null, true);
};

const audioFileFilter = (req, file, cb) => {
  const allowedExt = ['.mp3', '.wav', '.m4a', '.ogg', '.webm'];
  const ext = path.extname(file.originalname).toLowerCase();

  if (!allowedExt.includes(ext)) {
    return cb(new Error('Chỉ cho phép upload audio định dạng mp3, wav, m4a, ogg, webm'));
  }

  cb(null, true);
};

const uploadReceipt = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: 5 * 1024 * 1024,
  },
});

const uploadAudio = multer({
  storage,
  fileFilter: (req, file, cb) => {
    if (file.fieldname === 'audio') {
      return audioFileFilter(req, file, cb);
    }
    cb(new Error('File upload không hợp lệ'));
  },
  limits: {
    fileSize: 10 * 1024 * 1024
  }
});

module.exports = {
  uploadReceipt,
  uploadAudio,
};
