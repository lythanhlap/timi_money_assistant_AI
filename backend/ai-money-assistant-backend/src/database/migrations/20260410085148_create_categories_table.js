/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function (knex) {
  return knex.schema.createTable('categories', function (table) {
    table.increments('id').primary();
    table.integer('user_id').unsigned().nullable();

    table.string('name', 100).notNullable();
    table.enu('type', ['income', 'expense']).notNullable();
    table.string('icon', 100).nullable();
    table.string('color', 20).nullable();
    table.dateTime('created_at').notNullable().defaultTo(knex.fn.now());

    table
      .foreign('user_id')
      .references('id')
      .inTable('users')
      .onDelete('CASCADE');
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.dropTableIfExists('categories');
};
