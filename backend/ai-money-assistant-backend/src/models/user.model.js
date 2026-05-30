const db = require("../config/db");

const findByEmail = async (email) => {
  return await db("users").where({ email }).first();
};

const findById = async (id) => {
  return await db("users")
    .select(
      "id",
      "full_name",
      "email",
      "phone",
      "avatar",
      "created_at",
      "updated_at",
      "auth_provider",
    )
    .where({ id })
    .first();
};

const findByIdWithPassword = async (id) => {
  return await db("users")
    .select(
      "id",
      "full_name",
      "email",
      "password",
      "phone",
      "avatar",
      "created_at",
      "updated_at",
      "auth_provider",
    )
    .where({ id })
    .first();
};

const create = async (data) => {
  const payload = {
    full_name: data.full_name,
    email: data.email,
    password: data.password,
    phone: data.phone || null,
    avatar: data.avatar || null,
    created_at: db.fn.now(),
    updated_at: null,
    auth_provider: "local",
  };

  const [id] = await db("users").insert(payload);
  return id;
};

const updateProfile = async (id, data) => {
  const payload = {
    full_name: data.full_name,
    phone: data.phone || null,
    updated_at: db.fn.now()
  };

  await db('users')
    .where({ id })
    .update(payload);

  return await findById(id);
};

const updateAvatar = async (id, avatar) => {
  await db('users')
    .where({ id })
    .update({
      avatar,
      updated_at: db.fn.now()
    });

  return await findById(id);
};

const updatePassword = async (id, password) => {
  return await db("users").where({ id }).update({
    password,
    updated_at: db.fn.now(),
  });
};

const createGoogleUser = async (data) => {
  const payload = {
    full_name: data.full_name,
    email: data.email,
    password: null,
    phone: null,
    avatar: data.avatar || null,
    created_at: db.fn.now(),
    updated_at: null,
    auth_provider: "google",
  };

  const [id] = await db("users").insert(payload);
  return id;
};

module.exports = {
  findByEmail,
  findById,
  create,
  updatePassword,
  findByIdWithPassword,
  updateAvatar,
  updateProfile,
  createGoogleUser,
};
