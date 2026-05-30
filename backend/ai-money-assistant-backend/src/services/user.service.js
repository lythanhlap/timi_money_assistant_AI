const User = require("../models/user.model");
const { comparePassword, hashPassword } = require("../utils/hash");
const { uploadToCloudinary } = require("./cloudinary.service");
const buildProfileUser = (user) => ({
  id: user.id,
  full_name: user.full_name,
  email: user.email,
  phone: user.phone,
  avatar: user.avatar,
  created_at: user.created_at,
  updated_at: user.updated_at,
  is_google_account: user.auth_provider === "google",
});

const getProfile = async (userId) => {
  const user = await User.findById(userId);

  if (!user) {
    const error = new Error("Người dùng không tồn tại");
    error.statusCode = 404;
    throw error;
  }

  // return user;
  return buildProfileUser(user);
};

const updateProfile = async (userId, { full_name, phone }) => {
  if (!full_name) {
    const error = new Error("Họ tên không được để trống");
    error.statusCode = 400;
    throw error;
  }

  const user = await User.findById(userId);
  if (!user) {
    const error = new Error("Người dùng không tồn tại");
    error.statusCode = 404;
    throw error;
  }

  return await User.updateProfile(userId, {
    full_name,
    phone,
  });
};

const updateAvatar = async (userId, file) => {
  if (!file) {
    const error = new Error("Vui lòng chọn ảnh đại diện");
    error.statusCode = 400;
    throw error;
  }

  const user = await User.findById(userId);
  if (!user) {
    const error = new Error("Người dùng không tồn tại");
    error.statusCode = 404;
    throw error;
  }

  const avatarUrl = await uploadToCloudinary(file.buffer);

  return await User.updateAvatar(userId, avatarUrl);
};

const changePassword = async (userId, { old_password, new_password }) => {
  if (!old_password || !new_password) {
    const error = new Error("Vui lòng nhập đầy đủ mật khẩu cũ và mật khẩu mới");
    error.statusCode = 400;
    throw error;
  }

  if (new_password.length < 6) {
    const error = new Error("Mật khẩu mới phải có ít nhất 6 ký tự");
    error.statusCode = 400;
    throw error;
  }

  const user = await User.findByIdWithPassword(userId);
  if (!user) {
    const error = new Error("Người dùng không tồn tại");
    error.statusCode = 404;
    throw error;
  }

  if (!user.password) {
    const error = new Error(
      "Tài khoản này đăng nhập bằng Google nên không thể đổi mật khẩu",
    );
    error.statusCode = 400;
    throw error;
  }

  const isMatch = await comparePassword(old_password, user.password);
  if (!isMatch) {
    const error = new Error("Mật khẩu cũ không đúng");
    error.statusCode = 400;
    throw error;
  }

  const hashedPassword = await hashPassword(new_password);
  await User.updatePassword(userId, hashedPassword);

  return {
    id: user.id,
    email: user.email,
  };
};

module.exports = {
  getProfile,
  updateProfile,
  updateAvatar,
  changePassword,
};
