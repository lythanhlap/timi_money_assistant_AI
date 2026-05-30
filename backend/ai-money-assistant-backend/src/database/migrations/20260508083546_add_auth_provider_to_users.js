/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = async function (knex) {
  await knex.schema.alterTable("users", function (table) {
    table
      .string("auth_provider")
      .notNullable()
      .defaultTo("local");
  });

  await knex("users")
    .whereNull("password")
    .update({
      auth_provider: "google",
    });
};

exports.down = async function (knex) {
  await knex.schema.alterTable("users", function (table) {
    table.dropColumn("auth_provider");
  });
};