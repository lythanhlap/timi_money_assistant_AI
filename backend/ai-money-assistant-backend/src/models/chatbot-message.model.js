const db = require('../config/db');

const create = async (userId, data) => {
  const payload = {
    user_id: userId,
    role: data.role,
    content: data.content,
    metadata: data.metadata ? JSON.stringify(data.metadata) : null,
    created_at: db.fn.now(),
  };

  const [id] = await db('chatbot_messages').insert(payload);

  return await findById(userId, id);
};

const findById = async (userId, id) => {
  const item = await db('chatbot_messages')
    .where({
      id,
      user_id: userId,
    })
    .first();

  if (!item) return null;

  return normalize(item);
};

const findByUser = async (userId, limit = 50) => {
  const rows = await db('chatbot_messages')
    .where({ user_id: userId })
    .orderBy('created_at', 'desc')
    .limit(limit);

  return rows.reverse().map(normalize);
};

const getRecentForAi = async (userId, limit = 10) => {
  const rows = await db('chatbot_messages')
    .where({ user_id: userId })
    .orderBy('created_at', 'desc')
    .limit(limit);

  return rows.reverse().map((item) => ({
    role: item.role,
    content: item.content,
  }));
};

const removeAllByUser = async (userId) => {
  return await db('chatbot_messages')
    .where({ user_id: userId })
    .del();
};

const normalize = (item) => {
  let metadata = null;

  try {
    metadata =
      typeof item.metadata === 'string'
        ? JSON.parse(item.metadata)
        : item.metadata;
  } catch (_) {
    metadata = null;
  }

  return {
    ...item,
    metadata,
  };
};

module.exports = {
  create,
  findById,
  findByUser,
  getRecentForAi,
  removeAllByUser,
};