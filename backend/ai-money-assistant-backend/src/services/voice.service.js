const path = require("path");
const Voice = require("../models/voice.model");
const Transaction = require("../models/transaction.model");
const Category = require("../models/category.model");
const axios = require("axios");

// const speechToTextStub = async (filePath) => {
//   return "Hôm nay tôi ăn trưa hết 50000 đồng";
// };

// const parseVoiceStub = async (transcript) => {
//   return {
//     amount: 50000,
//     suggested_type: "expense",
//     suggested_category_name: "Ăn uống",
//     suggested_title: transcript || "Giao dịch từ giọng nói",
//     note: "Tạo tự động từ voice input",
//     transaction_date: "2026-04-10 12:00:00",
//   };
// };

const getPublicAudioUrl = (filename) => {
  return `/uploads/audios/${filename}`;
};

// Hàm dùng AI trích xuất thông tin giao dịch từ văn bản giọng nói
const parseVoiceAI = async (transcript) => {
  try {
    const now = new Date();
    const vnTime = now.toLocaleString("sv-SE", {
      timeZone: "Asia/Ho_Chi_Minh",
    });
    const response = await axios.post(
      `${process.env.BASE_URL}/chat/completions`,
      {
        model: process.env.MODEL || "google/gemini-2.0-flash-001",
        messages: [
          {
            role: "user",
            content: `Phân tích câu nói sau đây về chi tiêu: "${transcript}". 

            Hãy hiểu các đơn vị tiền Việt Nam, bao gồm cả cách nói lóng:
            - "k", "ca", "cành" = 1.000đ. Ví dụ: 50k, 50 ca, 50 cành = 50.000đ.
            - "xị" = 10.000đ. Ví dụ: 5 xị = 50.000đ.
            - "lít", "lốp", "sọi" = 100.000đ. Ví dụ: 2 lít = 200.000đ.
            - "củ", "chai", "cá", "m" = 1.000.000đ. Ví dụ: 3 củ = 3.000.000đ.
            - "tỏi" = 1.000.000.000đ. Ví dụ: 1 tỏi = 1.000.000.000đ.
            - "jack" = 5.000.000đ. Ví dụ: 1 jack = 5.000.000đ.
            - "viruss" = 500.000đ. Ví dụ: 1 viruss = 500.000đ.
            - "chu thanh huyền" = 50.000đ. Ví dụ: 1 chu thanh huyền = 50.000đ.

            Hãy trích xuất thông tin và trả về DUY NHẤT 1 object JSON với cấu trúc:
            {
              "amount": số tiền (number),
              "suggested_type": "expense" hoặc "income",
              "suggested_category_name": "tên danh mục phù hợp",
              "suggested_title": "tiêu đề ngắn gọn",
              "note": "ghi chú thêm cho chi tiết",
              "transaction_date": "YYYY-MM-DD HH:mm:ss (mặc định lấy thời gian hiện tại: ${vnTime})"
            }
            Ví dụ:
            - "ăn tối 5 xị" => amount = 50000
            - "mua áo 2 lít" => amount = 200000
            - "trả tiền nhà 3 củ" => amount = 3000000
            - "mua điện thoại 1 jack" => amount = 5000000
            - "ăn sáng 1 chu thanh huyền" => amount = 50000
            - "đi chơi hết 1 viruss" => amount = 500000

            Chỉ trả JSON, không thêm văn bản khác. `,
          },
        ],
      },
      {
        headers: {
          Authorization: `Bearer ${process.env.API_KEY}`,
          "Content-Type": "application/json",
          "HTTP-Referer": "http://localhost:3001",
        },
      },
    );

    const content = response.data.choices[0].message.content;
    const jsonMatch = content.match(/\{[\s\S]*\}/); // Chỉ lấy phần JSON

    if (!jsonMatch) throw new Error("AI không thể phân tích văn bản này.");
    return JSON.parse(jsonMatch[0]);
  } catch (error) {
    console.error(
      "OpenRouter Voice Error:",
      error.response?.data || error.message,
    );
    throw new Error("Lỗi khi phân tích dữ liệu giọng nói từ AI");
  }
};

const parseVoice = async (userId, { file, transcript }) => {
  let finalTranscript = transcript || null;
  let audioUrl = null;

  if (!file && !finalTranscript) {
    const error = new Error("Vui lòng cung cấp văn bản giọng nói");
    error.statusCode = 400;
    throw error;
  }

  if (file) {
    audioUrl = getPublicAudioUrl(path.basename(file.path));
    // không gọi STT Stub nữa vì Flutter đã gửi transcript
    // finalTranscript = await speechToTextStub(file.path);
  }

  if (!finalTranscript || !String(finalTranscript).trim()) {
    const error = new Error("Không thể phân tích giọng nói thành văn bản");
    error.statusCode = 400;
    throw error;
  }

  // const aiResult = await parseVoiceStub(finalTranscript);
  const aiResult = await parseVoiceAI(finalTranscript);

  const voiceInput = await Voice.create(userId, {
    audio_url: audioUrl,
    transcript: finalTranscript,
    ai_result: JSON.stringify(aiResult),
  });

  return {
    ...voiceInput,
    ai_result: aiResult,
  };
};

const getAll = async (userId) => {
  const voiceInputs = await Voice.findAllByUser(userId);

  return voiceInputs.map((item) => ({
    ...item,
    ai_result: item.ai_result ? JSON.parse(item.ai_result) : null,
    transaction_amount: item.transaction_amount
      ? Number(item.transaction_amount)
      : null,
  }));
};

const getById = async (userId, voiceId) => {
  const voiceInput = await Voice.findById(voiceId, userId);

  if (!voiceInput) {
    const error = new Error("Không tìm thấy dữ liệu giọng nói");
    error.statusCode = 404;
    throw error;
  }

  return {
    ...voiceInput,
    ai_result: voiceInput.ai_result ? JSON.parse(voiceInput.ai_result) : null,
    transaction_amount: voiceInput.transaction_amount
      ? Number(voiceInput.transaction_amount)
      : null,
  };
};

const createTransactionFromVoice = async (userId, data) => {
  const {
    voice_input_id,
    category_id,
    type,
    amount,
    title,
    note,
    transaction_date,
  } = data;

  if (!voice_input_id || !type || !amount || !title || !transaction_date) {
    const error = new Error(
      "Vui lòng nhập đầy đủ voice_input_id, type, amount, title, transaction_date",
    );
    error.statusCode = 400;
    throw error;
  }

  const voiceInput = await Voice.findById(voice_input_id, userId);

  if (!voiceInput) {
    const error = new Error("Không tìm thấy dữ liệu giọng nói");
    error.statusCode = 404;
    throw error;
  }

  if (voiceInput.transaction_id) {
    const error = new Error(
      "Dữ liệu giọng nói này đã được tạo thành giao dịch",
    );
    error.statusCode = 409;
    throw error;
  }

  if (!["income", "expense"].includes(type)) {
    const error = new Error("Loại giao dịch không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (Number(amount) <= 0) {
    const error = new Error("Số tiền phải lớn hơn 0");
    error.statusCode = 400;
    throw error;
  }

  if (isNaN(new Date(transaction_date).getTime())) {
    const error = new Error("Ngày giao dịch không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (category_id) {
    const category = await Category.findByIdForUser(category_id, userId);

    if (!category) {
      const error = new Error("Danh mục không tồn tại");
      error.statusCode = 404;
      throw error;
    }

    if (category.type !== type) {
      const error = new Error("Loại danh mục không khớp với loại giao dịch");
      error.statusCode = 400;
      throw error;
    }
  }

  const transaction = await Transaction.create(userId, {
    category_id: category_id ? Number(category_id) : null,
    type,
    amount: Number(amount),
    title: String(title).trim(),
    note: note || null,
    transaction_date,
    input_method: "voice",
  });

  const updatedVoice = await Voice.attachTransaction(
    voice_input_id,
    userId,
    transaction.id,
  );

  return {
    voice_input: {
      ...updatedVoice,
      ai_result: updatedVoice.ai_result
        ? JSON.parse(updatedVoice.ai_result)
        : null,
    },
    transaction: {
      ...transaction,
      amount: Number(transaction.amount || 0),
    },
  };
};

module.exports = {
  parseVoice,
  getAll,
  getById,
  createTransactionFromVoice,
};
