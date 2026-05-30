const User = require("../models/user.model");
const { hashPassword, comparePassword } = require("../utils/hash");
const { signToken } = require("../utils/jwt");
const { OAuth2Client } = require("google-auth-library");
const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

const buildAuthUser = (user) => ({
  id: user.id,
  full_name: user.full_name,
  email: user.email,
  phone: user.phone,
  avatar: user.avatar,
  is_google_account: user.auth_provider === "google",
});

const register = async ({ full_name, email, password, phone }) => {
  if (!full_name || !email || !password) {
    const error = new Error("Vui lòng nhập đầy đủ họ tên, email và mật khẩu");
    error.statusCode = 400;
    throw error;
  }

  const existingUser = await User.findByEmail(email);
  if (existingUser) {
    const error = new Error("Email đã tồn tại");
    error.statusCode = 409;
    throw error;
  }

  const hashedPassword = await hashPassword(password);

  const userId = await User.create({
    full_name,
    email,
    password: hashedPassword,
    phone,
  });

  const user = await User.findById(userId);

  return user;
};

const login = async ({ email, password }) => {
  if (!email || !password) {
    const error = new Error("Vui lòng nhập email và mật khẩu");
    error.statusCode = 400;
    throw error;
  }

  const user = await User.findByEmail(email);
  if (!user) {
    const error = new Error("Email hoặc mật khẩu không đúng");
    error.statusCode = 401;
    throw error;
  }

  if (!user.password) {
  const error = new Error("Tài khoản này đăng nhập bằng Google");
  error.statusCode = 400;
  throw error;
  }

  const isMatch = await comparePassword(password, user.password);
  if (!isMatch) {
    const error = new Error("Email hoặc mật khẩu không đúng");
    error.statusCode = 401;
    throw error;
  }

  const token = signToken({
    id: user.id,
    email: user.email,
  });

  return {
    token,
    // user: {
    //   id: user.id,
    //   full_name: user.full_name,
    //   email: user.email,
    //   phone: user.phone,
    //   avatar: user.avatar,
    // },
    user: buildAuthUser(user),
  };
};

const getMe = async (userId) => {
  const user = await User.findById(userId);

  if (!user) {
    const error = new Error("Người dùng không tồn tại");
    error.statusCode = 404;
    throw error;
  }

  // return user;
  return buildAuthUser(user);
};

const loginWithGoogle = async ({ id_token }) => {
  if (!id_token) {
    const error = new Error("Vui lòng cung cấp Google id_token");
    error.statusCode = 400;
    throw error;
  }

  const ticket = await googleClient.verifyIdToken({
    idToken: id_token,
    audience: process.env.GOOGLE_CLIENT_ID,
  });

  const payload = ticket.getPayload();

  const email = payload.email;
  const full_name = payload.name || email;
  const avatar = payload.picture || null;

  if (!email) {
    const error = new Error("Không lấy được email từ Google");
    error.statusCode = 400;
    throw error;
  }

  let user = await User.findByEmail(email);

  let isNewUser = false;

  if (!user) {
    const userId = await User.createGoogleUser({
      full_name,
      email,
      avatar,
    });

    user = await User.findById(userId);
    isNewUser = true;
  }

  const token = signToken({
    id: user.id,
    email: user.email,
  });

  return {
    token,
    is_new_user: isNewUser,
    // user: {
    //   id: user.id,
    //   full_name: user.full_name,
    //   email: user.email,
    //   phone: user.phone,
    //   avatar: user.avatar,
    // },
    user: buildAuthUser(user),
  };
};

module.exports = {
  register,
  login,
  getMe,
  loginWithGoogle,
};
