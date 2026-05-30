const path = require("path");
const Receipt = require("../models/receipt.model");
const Transaction = require("../models/transaction.model");
const Category = require("../models/category.model");
const axios = require("axios");
const fs = require("fs");
const { uploadToCloudinary } = require("./cloudinary.service");

// now
// const parseReceiptStub = async (filePath) => {
//   // Stub to run test, real change with OCR / Gemini thật.
//   return {
//     extracted_text: "Hoa don mua hang - Tong tien 50000 - Ngay 2026-04-10",
//     ai_result: {
//       merchant_name: "Cua hang mau",
//       total_amount: 50000,
//       transaction_date: "2026-04-10 12:00:00",
//       suggested_type: "expense",
//       suggested_category_name: "Ăn uống",
//       suggested_title: "Chi tiêu từ hóa đơn",
//       note: "Tạo tự động từ receipt scan",
//     },
//   };
// };

// Hàm helper: lấy categories của user và format thành string cho prompt
const buildCategoryContext = async (userId) => {
  const categories = await Category.findAllByUser(userId);

  if (!categories || categories.length === 0) return { list: "", map: {} };

  const categoryMap = {}; // id -> object, dùng để lookup sau
  categories.forEach((c) => {
    categoryMap[c.id] = c;
  });

  const list = categories
    .map((c) => `- id: ${c.id}, name: "${c.name}", type: "${c.type}"`)
    .join("\n");

  return { list, map: categoryMap };
};
/**
 * Hàm phân tích hóa đơn qua Gemini (OpenRouter)
 */
const parseReceiptAI = async (fileBuffer, categoryList = "") => {
  try {
    // Kiểm tra file tồn tại
    // if (!fs.existsSync(filePath)) {
    //   throw new Error("File hóa đơn không tồn tại trên server");
    // }
    // Chuyển file ảnh sang Base64
    // const imageBase64 = fs.readFileSync(filePath, { encoding: "base64" });
    // chuyển buffer trực tiếp sang Base64 mà không cần lưu file
    const imageBase64 = fileBuffer.toString("base64");

    const categoryInstruction = categoryList
      ? `Danh sách danh mục hợp lệ của người dùng:
      ${categoryList}

      Quy tắc chọn danh mục:
      - Chỉ chọn "suggested_category_id" từ danh sách trên nếu TÊN DANH MỤC THỰC SỰ PHÙ HỢP với mặt hàng.
      - Nếu KHÔNG CÓ danh mục nào phù hợp → bắt buộc trả về "suggested_category_id": null.
      - TUYỆT ĐỐI không chọn đại một danh mục không liên quan.
      - Phần note phải note có nghĩ tổng quan của hóa đơn ấy tuyệt đối không cắt chữ từ hóa đơn mà không rõ nghĩa.

      Ví dụ: mặt hàng là "trang sức, vàng bạc" mà danh sách chỉ có "Ăn uống" → trả null.`
      : `Người dùng chưa có danh mục. Trả về "suggested_category_id": null.`;

    const response = await axios.post(
      `${process.env.BASE_URL}/chat/completions`,
      {
        model: process.env.MODEL,
        messages: [
          {
            role: "user",
            content: [
              {
                type: "text",
                // text: "Hãy phân tích ảnh hóa đơn này và trả về JSON với các trường: merchant_name, total_amount (số), transaction_date (YYYY-MM-DD HH:mm:ss), suggested_type (luôn là 'expense'), suggested_category_name, suggested_title, note. Chỉ trả về JSON, không kèm văn bản khác.",
                text: `Hãy phân tích ảnh hóa đơn này và trả về JSON với các trường: merchant_name, total_amount (số), transaction_date (YYYY-MM-DD HH:mm:ss), suggested_type (luôn là 'expense'), suggested_category_id (số nguyên), suggested_category_name, suggested_title, note.${categoryInstruction}\nChỉ trả về JSON, không kèm văn bản khác.`,
              },
              {
                type: "image_url",
                image_url: {
                  url: `data:image/jpeg;base64,${imageBase64}`,
                  // url: imageUrl
                },
              },
            ],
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
    // Làm sạch chuỗi JSON nếu AI trả về Markdown (```json ... ```)
    const cleanJson = content.replace(/```json|```/g, "").trim();
    const aiResult = JSON.parse(cleanJson);

    return {
      extracted_text: `Hóa đơn tại ${aiResult.merchant_name}`,
      ai_result: aiResult,
    };
  } catch (error) {
    console.error("OpenRouter Error:", error.response?.data || error.message);
    throw new Error("Không thể phân tích hóa đơn bằng AI");
  }
};

// Hàm phân tích hóa đơn qua Gemini (OpenRouter)
// Hỗ trợ tự động phân tách đa danh mục
const parseReceiptAI2 = async (fileBuffer, categoryList = "") => {
  try {
    // if (!fs.existsSync(filePath)) {
    //   throw new Error(`Không tìm thấy file tại đường dẫn: ${filePath}`);
    // }

    // //Đọc file và chuyển sang Base64
    // const imageBase64 = fs.readFileSync(filePath, { encoding: "base64" });

    const imageBase64 = fileBuffer.toString("base64");

    const categoryInstruction = categoryList
      ? `\nDanh sách danh mục hợp lệ:\n${categoryList}\nMỗi item trong split_items PHẢI có "suggested_category_id" là id số nguyên từ danh sách trên.`
      : `\nMỗi item dùng "suggested_category_name" tự do.`;

    //Gửi yêu cầu tới OpenRouter
    const response = await axios.post(
      `${process.env.BASE_URL}/chat/completions`,
      {
        model: process.env.MODEL || "google/gemini-2.0-flash-lite",
        messages: [
          {
            role: "user",
            content: [
              {
                type: "text",
                text: `Phân tích ảnh hóa đơn này. 
                Nhiệm vụ: 
                - Nhận diện tên cửa hàng và tổng tiền.
                - Nếu hóa đơn có nhiều loại mặt hàng thuộc các danh mục khác nhau (ví dụ: vừa có thực phẩm, vừa có đồ gia dụng/quần áo), hãy phân tách chúng thành các nhóm giao dịch riêng biệt dựa trên tên mặt hàng.
                
                Trả về duy nhất 1 JSON object theo cấu trúc:
                {
                  "merchant_name": "Tên cửa hàng",
                  "total_amount": 500000,
                  "split_items": [
                    {
                      "amount": 300000,
                      "suggested_type": "expense",
                      "suggested_category_id": <id từ danh sách>,
                      "suggested_category_name": "Tên danh mục phù hợp (ví dụ: Mua sắm/Quần áo)",
                      "suggested_title": "Mua hàng tại [Tên cửa hàng]",
                      "note": "Mô tả ngắn các mặt hàng trong nhóm này"
                    },
                    {
                      "amount": 200000,
                      "suggested_type": "expense",
                      "suggested_category_id": <id từ danh sách>,
                      "suggested_category_name": "Tên danh mục phù hợp (ví dụ: Ăn uống)",
                      "suggested_title": "Ăn uống tại [Tên cửa hàng]",
                      "note": "Mô tả ngắn các mặt hàng trong nhóm này"
                    }
                  ]
                }${categoryInstruction}`,
              },
              {
                type: "image_url",
                image_url: {
                  url: `data:image/jpeg;base64,${imageBase64}`,
                  // url: imageUrl
                },
              },
            ],
          },
        ],
      },
      {
        headers: {
          Authorization: `Bearer ${process.env.API_KEY}`,
          "Content-Type": "application/json",
          "HTTP-Referer": "http://localhost:3001",
        },
        timeout: 45000,
      },
    );
    const content = response.data.choices[0].message.content;

    const jsonMatch = content.match(/\{[\s\S]*\}/);
    if (!jsonMatch) {
      throw new Error("AI không trả về dữ liệu cấu trúc JSON hợp lệ");
    }

    const aiResult = JSON.parse(jsonMatch[0]);

    // Trả về kết quả đã bóc tách
    return {
      extracted_text: `Hóa đơn từ ${aiResult.merchant_name || "không xác định"}`,
      ai_result: aiResult, // chứa mảng split_items
    };
  } catch (error) {
    console.error("--- LỖI PHÂN TÍCH AI ---");
    if (error.response) {
      console.error(
        "OpenRouter Error:",
        JSON.stringify(error.response.data, null, 2),
      );
    } else {
      console.error("System Error:", error.message);
    }

    throw new Error(
      error.response?.data?.error?.message || "Lỗi hệ thống khi quét hóa đơn",
    );
  }
};

const createSplitTransactions = async (userId, data) => {
  const { receipt_scan_id, transactions } = data;

  if (!receipt_scan_id || !transactions || !Array.isArray(transactions)) {
    throw new Error(
      "Dữ liệu không hợp lệ. Cần có receipt_scan_id và danh sách transactions.",
    );
  }

  const receipt = await Receipt.findById(receipt_scan_id, userId);
  if (!receipt) throw new Error("Không tìm thấy bản quét hóa đơn");
  if (receipt.transaction_id)
    throw new Error("Hóa đơn này đã được tạo giao dịch trước đó");

  const createdTransactions = [];
  // Sử dụng vòng lặp để tạo từng giao dịch
  for (const item of transactions) {
    const newTransaction = await Transaction.create(userId, {
      category_id: item.category_id || null,
      type: item.type || "expense",
      amount: Number(item.amount),
      title: item.title,
      note: item.note || "Tách từ hóa đơn",
      transaction_date: item.transaction_date || new Date(),
      input_method: "receipt",
    });
    createdTransactions.push(newTransaction);
  }

  // Đánh dấu hóa đơn đã xử lý
  await Receipt.attachTransaction(
    receipt_scan_id,
    userId,
    createdTransactions[0].id,
  );

  return {
    message: `Đã tạo thành công ${createdTransactions.length} giao dịch`,
    transactions: createdTransactions,
  };
};

const getPublicImageUrl = (filename) => {
  return `/uploads/receipts/${filename}`;
};

// const scanReceipt = async (userId, file) => {
//   if (!file) {
//     const error = new Error("Vui lòng upload ảnh hóa đơn");
//     error.statusCode = 400;
//     throw error;
//   }

//   // const parsed = await parseReceiptStub(file.path);
//   const parsed = await parseReceiptAI(file.path);

//   const receipt = await Receipt.create(userId, {
//     image_url: getPublicImageUrl(path.basename(file.path)),
//     extracted_text: parsed.extracted_text,
//     ai_result: JSON.stringify(parsed.ai_result),
//   });

//   return {
//     ...receipt,
//     ai_result: parsed.ai_result,
//   };
// };

const scanReceipt = async (userId, file) => {
  if (!file) {
    throw new Error("Vui lòng upload ảnh hóa đơn");
  }

  const { list: categoryList } = await buildCategoryContext(userId); //

  const imageUrl = await uploadToCloudinary(file.buffer);
  // phan tich qua url anh tren cloundinary
  const parsed = await parseReceiptAI(file.buffer, categoryList);

  const receipt = await Receipt.create(userId, {
    image_url: imageUrl, // Lưu link https://...
    extracted_text: parsed.extracted_text,
    ai_result: JSON.stringify(parsed.ai_result),
  });

  return {
    ...receipt,
    ai_result: parsed.ai_result,
  };
};

/**
 * API mới: Quét và hỗ trợ bóc tách đa danh mục
 */
// qua local file
// const scanReceiptSplit = async (userId, file) => {
//   if (!file) {
//     const error = new Error("Vui lòng upload ảnh hóa đơn");
//     error.statusCode = 400;
//     throw error;
//   }
//   const parsed = await parseReceiptAI2(file.path);

//   const receipt = await Receipt.create(userId, {
//     image_url: getPublicImageUrl(path.basename(file.path)),
//     extracted_text: parsed.extracted_text,
//     ai_result: JSON.stringify(parsed.ai_result),
//   });

//   return {
//     ...receipt,
//     ai_result: parsed.ai_result,
//   };
// };

// anh qua url
const scanReceiptSplit = async (userId, file) => {
  if (!file) throw new Error("Vui lòng upload ảnh hóa đơn");
  const { list: categoryList } = await buildCategoryContext(userId); // them
  const imageUrl = await uploadToCloudinary(file.buffer);

  const parsed = await parseReceiptAI2(file.buffer, categoryList); // Truyền URL

  const receipt = await Receipt.create(userId, {
    image_url: imageUrl,
    extracted_text: parsed.extracted_text,
    ai_result: JSON.stringify(parsed.ai_result),
  });

  return { ...receipt, ai_result: parsed.ai_result };
};

const getAll = async (userId) => {
  const receipts = await Receipt.findAllByUser(userId);

  return receipts.map((item) => ({
    ...item,
    ai_result: item.ai_result ? JSON.parse(item.ai_result) : null,
    transaction_amount: item.transaction_amount
      ? Number(item.transaction_amount)
      : null,
  }));
};

const getById = async (userId, receiptId) => {
  const receipt = await Receipt.findById(receiptId, userId);

  if (!receipt) {
    const error = new Error("Không tìm thấy bản quét hóa đơn");
    error.statusCode = 404;
    throw error;
  }

  return {
    ...receipt,
    ai_result: receipt.ai_result ? JSON.parse(receipt.ai_result) : null,
    transaction_amount: receipt.transaction_amount
      ? Number(receipt.transaction_amount)
      : null,
  };
};

const createTransactionFromReceipt = async (userId, data) => {
  const {
    receipt_scan_id,
    category_id,
    type,
    amount,
    title,
    note,
    transaction_date,
  } = data;

  if (!receipt_scan_id || !type || !amount || !title || !transaction_date) {
    const error = new Error(
      "Vui lòng nhập đầy đủ receipt_scan_id, type, amount, title, transaction_date",
    );
    error.statusCode = 400;
    throw error;
  }

  const receipt = await Receipt.findById(receipt_scan_id, userId);

  if (!receipt) {
    const error = new Error("Không tìm thấy bản quét hóa đơn");
    error.statusCode = 404;
    throw error;
  }

  if (receipt.transaction_id) {
    const error = new Error("Bản quét này đã được tạo thành giao dịch");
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
    input_method: "receipt",
  });

  const updatedReceipt = await Receipt.attachTransaction(
    receipt_scan_id,
    userId,
    transaction.id,
  );

  return {
    receipt: {
      ...updatedReceipt,
      ai_result: updatedReceipt.ai_result
        ? JSON.parse(updatedReceipt.ai_result)
        : null,
    },
    transaction: {
      ...transaction,
      amount: Number(transaction.amount || 0),
    },
  };
};

module.exports = {
  scanReceipt,
  getAll,
  getById,
  createTransactionFromReceipt,
  createSplitTransactions,
  scanReceiptSplit,
};
