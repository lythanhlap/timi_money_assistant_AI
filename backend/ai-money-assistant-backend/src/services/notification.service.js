const Notification = require('../models/notification.model');
const DeviceToken = require('../models/device-token.model');
const { initFirebase } = require('../config/firebase');

const VALID_TYPES = ['reminder', 'budget_warning', 'budget_exceeded'];

const INVALID_TOKEN_CODES = new Set([
  'messaging/invalid-registration-token',
  'messaging/registration-token-not-registered'
]);

const getAll = async (userId) => {
  return await Notification.findAllByUser(userId);
};

const getById = async (userId, id) => {
  const notification = await Notification.findById(id, userId);

  if (!notification) {
    const error = new Error('Không tìm thấy thông báo');
    error.statusCode = 404;
    throw error;
  }

  return notification;
};

const markAsRead = async (userId, id) => {
  const notification = await Notification.findById(id, userId);

  if (!notification) {
    const error = new Error('Không tìm thấy thông báo');
    error.statusCode = 404;
    throw error;
  }

  return await Notification.markAsRead(id, userId);
};

const cleanupInvalidTokens = async (tokens, responses) => {
  const tokensToRemove = [];

  responses.forEach((resp, index) => {
    if (!resp.success) {
      const code = resp.error?.code;
      if (INVALID_TOKEN_CODES.has(code)) {
        tokensToRemove.push(tokens[index]);
      }
    }
  });

  for (const token of tokensToRemove) {
    await DeviceToken.removeByToken(token);
  }

  return tokensToRemove;
};

const sendMulticastNotification = async (tokens, payload) => {
  const messaging = initFirebase();

  if (!messaging) {
    return {
      success_count: 0,
      failure_count: 0,
      removed_invalid_tokens: []
    };
  }

  const response = await messaging.sendEachForMulticast({
    tokens: tokens.slice(0, 500),
    notification: {
      title: payload.title,
      body: payload.content
    },
    data: {
      type: payload.type,
      click_action: 'FLUTTER_NOTIFICATION_CLICK'
    },
    android: {
      priority: 'high',
      notification: {
        channelId: 'money_assistant_default'
      }
    },
    apns: {
      payload: {
        aps: {
          sound: 'default'
        }
      }
    }
  });

  const removedInvalidTokens = await cleanupInvalidTokens(
    tokens.slice(0, 500),
    response.responses
  );

  return {
    success_count: response.successCount,
    failure_count: response.failureCount,
    removed_invalid_tokens: removedInvalidTokens
  };
};

const sendToUser = async (userId, { title, content, type }) => {
  if (!title || !content || !type) {
    const error = new Error('Vui lòng nhập đầy đủ title, content, type');
    error.statusCode = 400;
    throw error;
  }

  if (!VALID_TYPES.includes(type)) {
    const error = new Error('Loại thông báo không hợp lệ');
    error.statusCode = 400;
    throw error;
  }

  const savedNotification = await Notification.create(userId, {
    title,
    content,
    type
  });

  const tokenRecords = await DeviceToken.getAllTokensByUser(userId);
  const tokens = tokenRecords
    .map((item) => item.fcm_token)
    .filter(Boolean);

  let delivery = {
    success_count: 0,
    failure_count: 0,
    removed_invalid_tokens: []
  };

  if (tokens.length > 0) {
    delivery = await sendMulticastNotification(tokens, {
      title,
      content,
      type
    });
  }

  return {
    notification: savedNotification,
    delivery
  };
};

const sendReminder = async (userId, data = {}) => {
  return await sendToUser(userId, {
    title: data.title || 'Nhắc nhở ghi chi tiêu',
    content: data.content || 'Đừng quên ghi lại các khoản chi tiêu hôm nay nhé.',
    type: 'reminder'
  });
};

const sendBudgetWarning = async (userId, data = {}) => {
  return await sendToUser(userId, {
    title: data.title || 'Cảnh báo ngân sách',
    content: data.content || 'Bạn đang gần chạm ngưỡng ngân sách. Hãy kiểm soát chi tiêu.',
    type: 'budget_warning'
  });
};

const sendBudgetExceeded = async (userId, data = {}) => {
  return await sendToUser(userId, {
    title: data.title || 'Vượt ngân sách',
    content: data.content || 'Bạn đã vượt quá ngân sách đã đặt. Hãy xem lại kế hoạch chi tiêu.',
    type: 'budget_exceeded'
  });
};

module.exports = {
  getAll,
  getById,
  markAsRead,
  sendReminder,
  sendBudgetWarning,
  sendBudgetExceeded
};