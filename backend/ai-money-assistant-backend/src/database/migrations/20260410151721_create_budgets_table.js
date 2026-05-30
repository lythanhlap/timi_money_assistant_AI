/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function (knex) {
  return knex.schema.createTable("budgets", function (table) {
    table.increments("id").primary();
    table.integer("user_id").unsigned().notNullable();
    table.integer("category_id").unsigned().notNullable();
    table.decimal("amount_limit", 15, 2).notNullable();
    // time for budgets
    table.date("start_date").notNullable();
    table.date("end_date").notNullable();
    // Warning threshold (By default, the AI ​​will alert you when the consumption exceeds 80%)
    table.integer("alert_threshold").defaultTo(80);
    table.dateTime("created_at").notNullable().defaultTo(knex.fn.now());
    table.dateTime("updated_at").nullable();
    // foreign key
    table
      .foreign("user_id")
      .references("id")
      .inTable("users")
      .onDelete("CASCADE");
    table
      .foreign("category_id")
      .references("id")
      .inTable("categories")
      .onDelete("CASCADE");
    // Index helps AI query and calculate budgets faster.
    table.index(["user_id", "category_id", "start_date", "end_date"]);
  });
};

exports.down = function (knex) {
  return knex.schema.dropTableIfExists("budgets");
};
