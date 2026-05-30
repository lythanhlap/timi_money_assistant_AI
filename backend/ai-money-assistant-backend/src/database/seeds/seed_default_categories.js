/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.seed = async function (knex) {
  await knex("categories").whereNull("user_id").del();

  await knex("categories").insert([
    {
      user_id: null,
      name: "Lương",
      type: "income",
      icon: "wallet",
      color: "#1A936F",
      created_at: knex.fn.now(),
    },
    {
      user_id: null,
      name: "Ăn uống",
      type: "expense",
      icon: "restaurant",
      color: "#FF6B6B",
      created_at: knex.fn.now(),
    },
    {
      user_id: null,
      name: "Di chuyển",
      type: "expense",
      icon: "directions_car",
      color: "#4ECDC4",
      created_at: knex.fn.now(),
    },
    {
      user_id: null,
      name: "Mua sắm",
      type: "expense",
      icon: "shopping_bag",
      color: "#FFA94D",
      created_at: knex.fn.now(),
    },
  ]);
};
