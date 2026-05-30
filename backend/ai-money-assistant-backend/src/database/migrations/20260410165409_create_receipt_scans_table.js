/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function (knex) {
  return knex.schema.createTable("receipt_scans", function (table) {
    table.increments("id").primary();

    table.integer("user_id").unsigned().notNullable();
    table.integer("transaction_id").unsigned().nullable();

    table.string("image_url", 255).notNullable();
    table.text("extracted_text").nullable();
    table.text("ai_result").nullable();
    table.dateTime("created_at").notNullable().defaultTo(knex.fn.now());

    table
      .foreign("user_id")
      .references("id")
      .inTable("users")
      .onDelete("CASCADE");

    table
      .foreign("transaction_id")
      .references("id")
      .inTable("transactions")
      .onDelete("SET NULL");
  });
};

exports.down = function (knex) {
  return knex.schema.dropTableIfExists("receipt_scans");
};
