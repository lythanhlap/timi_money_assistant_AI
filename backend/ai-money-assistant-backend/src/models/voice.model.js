const db = require("../config/db");

const baseSelect = () => {
  return db("voice_inputs")
    .leftJoin("transactions", "voice_inputs.transaction_id", "transactions.id")
    .select(
      "voice_inputs.id",
      "voice_inputs.user_id",
      "voice_inputs.transaction_id",
      "voice_inputs.audio_url",
      "voice_inputs.transcript",
      "voice_inputs.ai_result",
      "voice_inputs.created_at",
      "transactions.title as transaction_title",
      "transactions.amount as transaction_amount",
      "transactions.type as transaction_type",
      "transactions.transaction_date",
    );
};

const findAllByUser = async (userId) => {
  return await baseSelect()
    .where("voice_inputs.user_id", userId)
    .orderBy("voice_inputs.created_at", "desc");
};

const findById = async (id, userId) => {
  return await baseSelect()
    .where("voice_inputs.id", id)
    .andWhere("voice_inputs.user_id", userId)
    .first();
};

const create = async (userId, data) => {
  const payload = {
    user_id: userId,
    transaction_id: null,
    audio_url: data.audio_url || null,
    transcript: data.transcript || null,
    ai_result: data.ai_result || null,
    created_at: db.fn.now(),
  };

  const [id] = await db("voice_inputs").insert(payload);
  return await findById(id, userId);
};

const attachTransaction = async (id, userId, transactionId) => {
  await db("voice_inputs")
    .where({
      id,
      user_id: userId,
    })
    .update({
      transaction_id: transactionId,
    });

  return await findById(id, userId);
};

module.exports = {
  findAllByUser,
  findById,
  create,
  attachTransaction,
};
