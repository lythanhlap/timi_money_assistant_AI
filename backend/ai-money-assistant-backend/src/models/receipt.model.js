const db = require('../config/db');

const baseSelect = () => {
  return db('receipt_scans')
    .leftJoin('transactions', 'receipt_scans.transaction_id', 'transactions.id')
    .select(
      'receipt_scans.id',
      'receipt_scans.user_id',
      'receipt_scans.transaction_id',
      'receipt_scans.image_url',
      'receipt_scans.extracted_text',
      'receipt_scans.ai_result',
      'receipt_scans.created_at',
      'transactions.title as transaction_title',
      'transactions.amount as transaction_amount',
      'transactions.type as transaction_type',
      'transactions.transaction_date'
    );
};

const findAllByUser = async (userId) => {
  return await baseSelect()
    .where('receipt_scans.user_id', userId)
    .orderBy('receipt_scans.created_at', 'desc');
};

const findById = async (id, userId) => {
  return await baseSelect()
    .where('receipt_scans.id', id)
    .andWhere('receipt_scans.user_id', userId)
    .first();
};

const create = async (userId, data) => {
  const payload = {
    user_id: userId,
    transaction_id: null,
    image_url: data.image_url,
    extracted_text: data.extracted_text || null,
    ai_result: data.ai_result || null,
    created_at: db.fn.now()
  };

  const [id] = await db('receipt_scans').insert(payload);
  return await findById(id, userId);
};

const attachTransaction = async (id, userId, transactionId) => {
  await db('receipt_scans')
    .where({
      id,
      user_id: userId
    })
    .update({
      transaction_id: transactionId
    });

  return await findById(id, userId);
};

module.exports = {
  findAllByUser,
  findById,
  create,
  attachTransaction
};