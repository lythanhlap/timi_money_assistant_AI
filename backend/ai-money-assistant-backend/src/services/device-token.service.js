const DeviceToken = require('../models/device-token.model');

const VALID_PLATFORMS = ['android', 'ios'];

const create = async (userId, data) => {
  const { fcm_token, device_name, platform } = data;

  if (!fcm_token || !platform) {
    const error = new Error('Vui lòng nhập đầy đủ fcm_token và platform');
    error.statusCode = 400;
    throw error;
  }

  if (!VALID_PLATFORMS.includes(platform)) {
    const error = new Error('Platform không hợp lệ');
    error.statusCode = 400;
    throw error;
  }

  const existing = await DeviceToken.findByToken(fcm_token);

  if (existing) {
    // if (Number(existing.user_id) === Number(userId)) {
    //   return await DeviceToken.update(existing.id. userId, {fcm_token, device_name, platform, })
    // }

    // const error = new Error('FCM token đã thuộc về tài khoản khác. Vui lòng đăng xuất tài khoản cũ trước.');
    // error.statusCode = 409;
    // throw error;
    return await DeviceToken.updateOwnerByToken(fcm_token, userId, {
      device_name,
      platform,
    });
  }

  return await DeviceToken.create(userId, {
    fcm_token,
    device_name,
    platform
  });
};

const update = async (userId, id, data) => {
  const { fcm_token, device_name, platform } = data;

  if (!fcm_token || !platform) {
    const error = new Error('Vui lòng nhập đầy đủ fcm_token và platform');
    error.statusCode = 400;
    throw error;
  }

  if (!VALID_PLATFORMS.includes(platform)) {
    const error = new Error('Platform không hợp lệ');
    error.statusCode = 400;
    throw error;
  }

  const existing = await DeviceToken.findById(id, userId);

  if (!existing) {
    const error = new Error('Không tìm thấy token thiết bị');
    error.statusCode = 404;
    throw error;
  }

  const duplicated = await DeviceToken.findByToken(fcm_token);
  if (duplicated && Number(duplicated.id) !== Number(id)) {
    const error = new Error('FCM token đã tồn tại');
    error.statusCode = 409;
    throw error;
  }

  return await DeviceToken.update(id, userId, {
    fcm_token,
    device_name,
    platform
  });
};

const remove = async (userId, id) => {
  const existing = await DeviceToken.findById(id, userId);

  if (!existing) {
    const error = new Error('Không tìm thấy token thiết bị');
    error.statusCode = 404;
    throw error;
  }

  await DeviceToken.remove(id, userId);

  return { id: Number(id) };
};

const removeByFcmToken = async (userId, fcmToken) => {
  const existing = await DeviceToken.findByToken(fcmToken);

  if (!existing || Number(existing.user_id) !== Number(userId)) {
    return { deleted: false };
  }

  await DeviceToken.removeByToken(fcmToken);

  return { deleted: true };
};


module.exports = {
  create,
  update,
  remove,
  removeByFcmToken,
};