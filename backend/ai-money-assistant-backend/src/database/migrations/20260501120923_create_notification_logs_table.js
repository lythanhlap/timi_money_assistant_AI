/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = async function (knex) {
  await knex.schema.createTable('notification_logs', (table) => {
    table.increments('id').primary();

    table.integer('user_id').notNullable();
    table.string('type', 50).notNullable(); // reminder, warning, exceeded

    table.string('ref_type', 50).notNullable(); // budget
    table.integer('ref_id').notNullable(); // id budget

    table.date('sent_date').notNullable();

    table.timestamp('created_at').defaultTo(knex.fn.now());

    //chống spam 
    table.unique(
      ['user_id', 'type', 'ref_type', 'ref_id', 'sent_date'],
      'unique_notification_log'
    );
  });
};

exports.down = async function (knex) {
  await knex.schema.dropTableIfExists('notification_logs');
};
