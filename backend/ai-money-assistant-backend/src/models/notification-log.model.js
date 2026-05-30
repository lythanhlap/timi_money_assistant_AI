const db = require('../config/db');

const getToday = () => {
  return new Date().toISOString().slice(0, 10);
};

const hasSentToday = async ({
  userId,
  type,
  refType,
  refId
}) => {
  const row = await db('notification_logs')
    .where({
      user_id: userId,
      type,
      ref_type: refType,
      ref_id: refId,
      sent_date: getToday()
    })
    .first();

  return !!row;
};

const create = async ({
  userId,
  type,
  refType,
  refId,
  snapshotValue = null,
}) => {
  try {
    await db('notification_logs').insert({
      user_id: userId,
      type,
      ref_type: refType,
      ref_id: refId,
      snapshot_value: snapshotValue,
      sent_date: getToday(),
      created_at: db.fn.now()
    });
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') return;
    throw error;
  }
};

const findLatest = async ({
  userId,
  type,
  refType,
  refId
}) => {
  return await db('notification_logs')
    .where({
      user_id: userId,
      type,
      ref_type: refType,
      ref_id: refId
    })
    .orderBy('created_at', 'desc')
    .first();
};

module.exports = {
  hasSentToday,
  create,
  findLatest,
};