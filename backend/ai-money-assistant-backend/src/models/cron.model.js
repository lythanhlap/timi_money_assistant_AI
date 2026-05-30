const db = require('../config/db');

const getAllUsers = async () => {
  return await db('users').select('id', 'email', 'full_name');
};

module.exports = {
  getAllUsers
};