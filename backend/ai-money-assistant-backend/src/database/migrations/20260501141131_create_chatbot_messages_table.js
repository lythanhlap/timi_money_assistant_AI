/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = async function (knex) {
  await knex.schema.createTable('chatbot_messages', (table) => {
    table.increments('id').primary();

    table.integer('user_id').notNullable().index();
    table.enum('role', ['user', 'assistant']).notNullable();

    table.text('content').notNullable();
    table.json('metadata').nullable();

    table.timestamp('created_at').defaultTo(knex.fn.now());

    table.index(['user_id', 'created_at']);
  });
};

exports.down = async function (knex) {
  await knex.schema.dropTableIfExists('chatbot_messages');
};