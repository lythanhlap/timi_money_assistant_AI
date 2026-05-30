const db = require("../config/db");

const findAllByUser = async (userId) => {
  return await db("categories")
    .select("id", "user_id", "name", "type", "icon", "color", "created_at")
    .where(function () {
      this.where("user_id", userId);
    })
    .orderBy([
      { column: "user_id", order: "asc" },
      { column: "created_at", order: "desc" },
    ]);
};

const findByIdForUser = async (id, userId) => {
  return await db("categories")
    .select("id", "user_id", "name", "type", "icon", "color", "created_at")
    .where("id", id)
    .andWhere(function () {
      this.where("user_id", userId).orWhereNull("user_id");
    })
    .first();
};

const findOwnedById = async (id, userId) => {
  return await db("categories")
    .select("id", "user_id", "name", "type", "icon", "color", "created_at")
    .where({
      id,
      user_id: userId,
    })
    .first();
};

const create = async (userId, data) => {
  const payload = {
    user_id: userId,
    name: data.name,
    type: data.type,
    icon: data.icon,
    color: data.color ,
    created_at: db.fn.now(),
  };

  const [id] = await db("categories").insert(payload);
  return await findOwnedById(id, userId);
};

const update = async (id, userId, data) => {
  await db("categories")
    .where({
      id,
      user_id: userId,
    })
    .update({
      name: data.name,
      type: data.type,
      icon: data.icon || null,
      color: data.color || null,
    });

  return await findOwnedById(id, userId);
};

const remove = async (id, userId) => {
  return await db("categories")
    .where({
      id,
      user_id: userId,
    })
    .del();
};

module.exports = {
  findAllByUser,
  findByIdForUser,
  findOwnedById,
  create,
  update,
  remove,
};
