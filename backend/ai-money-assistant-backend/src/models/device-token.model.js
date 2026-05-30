const db = require('../config/db');

const findAllByUser = async (userId) => {
  return await db('device_tokens')
    .where('user_id', userId)
    .orderBy('created_at', 'desc');
};

const findById = async (id, userId) => {
  return await db('device_tokens')
    .where({
      id,
      user_id: userId
    })
    .first();
};

const findByToken = async (fcmToken) => {
  return await db('device_tokens')
    .where('fcm_token', fcmToken)
    .first();
};

const create = async (userId, data) => {
  const payload = {
    user_id: userId,
    fcm_token: data.fcm_token,
    device_name: data.device_name || null,
    platform: data.platform,
    created_at: db.fn.now(),
    updated_at: null
  };

  const [id] = await db('device_tokens').insert(payload);
  return await findById(id, userId);
};

const update = async (id, userId, data) => {
  await db('device_tokens')
    .where({
      id,
      user_id: userId
    })
    .update({
      fcm_token: data.fcm_token,
      device_name: data.device_name || null,
      platform: data.platform,
      updated_at: db.fn.now()
    });

  return await findById(id, userId);
};

const remove = async (id, userId) => {
  return await db('device_tokens')
    .where({
      id,
      user_id: userId
    })
    .del();
};

const removeByToken = async (fcmToken) => {
  return await db('device_tokens')
    .where('fcm_token', fcmToken)
    .del();
};

const getAllTokensByUser = async (userId) => {
  return await db('device_tokens')
    .where('user_id', userId)
    .select('id', 'fcm_token', 'device_name', 'platform');
};

const updateOwnerByToken = async (fcmToken, userId, data) => {
  await db('device_tokens')
    .where('fcm_token', fcmToken)
    .update({
      user_id: userId,
      device_name: data.device_name || null,
      platform: data.platform,
      updated_at: db.fn.now()
    });

  return await findByToken(fcmToken);
};

module.exports = {
  findAllByUser,
  findById,
  findByToken,
  create,
  update,
  remove,
  removeByToken,
  getAllTokensByUser,
  updateOwnerByToken,
};