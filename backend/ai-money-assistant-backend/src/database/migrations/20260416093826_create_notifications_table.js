/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.createTable('notifications', (table) => {
    table.increments('id').primary();

    table.integer('user_id').unsigned().notNullable()
      .references('id').inTable('users')
      .onDelete('CASCADE'); // Tự động xóa thông báo nếu user bị xóa

    table.string('title', 255).notNullable();


    table.text('content').notNullable();


    table.enum('type', ['reminder', 'budget_warning', 'budget_exceeded']).notNullable();

    table.boolean('is_read').defaultTo(false);

    table.datetime('sent_at').notNullable().defaultTo(knex.fn.now());
    table.timestamp('created_at').notNullable().defaultTo(knex.fn.now());
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.dropTableIfExists('notifications');
};