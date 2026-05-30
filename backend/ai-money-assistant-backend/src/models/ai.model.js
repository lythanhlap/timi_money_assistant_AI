const db = require("../config/db");

const findAllByUser = async (userId) => {
  return await db("ai_suggestions")
    .where("user_id", userId)
    .orderBy("created_at", "desc");
};

const findByIdAndUser = async (id, userId) => {
  return await db("ai_suggestions")
    .where({
      id,
      user_id: userId,
    })
    .first();
};

const createMany = async (userId, suggestions) => {
  if (!suggestions || suggestions.length === 0) return [];

  const payload = suggestions.map((item) => ({
    user_id: userId,
    title: item.title,
    content: item.content,
    suggestion_type: item.suggestion_type || "general",
    raw_data: item.raw_data ? JSON.stringify(item.raw_data) : null,
    is_read: false,
    is_actioned: false,
    created_at: db.fn.now(),
    updated_at: db.fn.now(),
  }));

  return await db("ai_suggestions").insert(payload);
};

const markAsRead = async (id, userId) => {
  return await db("ai_suggestions")
    .where({
      id,
      user_id: userId,
    })
    .update({
      is_read: true,
      updated_at: db.fn.now(),
    });
};

const deleteOldByUser = async (userId) => {
  return await db("ai_suggestions").where("user_id", userId).del();
};

module.exports = {
  findAllByUser,
  findByIdAndUser,
  createMany,
  markAsRead,
  deleteOldByUser,
};
