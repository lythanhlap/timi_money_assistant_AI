/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = async function (knex) {
  await knex.schema.alterTable("users", function (table) {
    table.string("password", 255).nullable().alter();
  });
};

exports.down = async function (knex) {
  await knex.schema.alterTable("users", function (table) {
    table.string("password", 255).notNullable().alter();
  });
};
