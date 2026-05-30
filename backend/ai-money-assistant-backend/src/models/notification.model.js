const db = require("../config/db");

const findAllByUser = async (userId) => {
  return await db("notifications")
    .where("user_id", userId)
    .orderBy("created_at", "desc");
};

const findById = async (id, userId) => {
  return await db("notifications")
    .where({
      id,
      user_id: userId,
    })
    .first();
};

const create = async (userId, data) => {
  const payload = {
    user_id: userId,
    title: data.title,
    content: data.content,
    type: data.type,
    is_read: false,
    sent_at: db.fn.now(),
    created_at: db.fn.now(),
  };

  const [id] = await db("notifications").insert(payload);
  return await findById(id, userId);
};

const markAsRead = async (id, userId) => {
  await db("notifications")
    .where({
      id,
      user_id: userId,
    })
    .update({
      is_read: true,
    });

  return await findById(id, userId);
};

module.exports = {
  findAllByUser,
  findById,
  create,
  markAsRead,
};
