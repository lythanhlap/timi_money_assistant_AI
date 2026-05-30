/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function (knex) {
  return knex.schema.createTable("device_tokens", function (table) {
    table.increments("id").primary();

    table.integer("user_id").unsigned().notNullable();
    table.string("fcm_token", 255).notNullable().unique();
    table.string("device_name", 100).nullable();
    table.enu("platform", ["android", "ios"]).notNullable();

    table.dateTime("created_at").notNullable().defaultTo(knex.fn.now());
    table.dateTime("updated_at").nullable();

    table
      .foreign("user_id")
      .references("id")
      .inTable("users")
      .onDelete("CASCADE");
  });
};

exports.down = function (knex) {
  return knex.schema.dropTableIfExists("device_tokens");
};
