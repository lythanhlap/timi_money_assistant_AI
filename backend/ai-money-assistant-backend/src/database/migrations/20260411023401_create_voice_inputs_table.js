/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */

exports.up = function (knex) {
  return knex.schema.createTable('voice_inputs', function (table) {
    table.increments('id').primary();

    table.integer('user_id').unsigned().notNullable();
    table.integer('transaction_id').unsigned().nullable();

    // 1. trường status để quản lý tiến trình xử lý AI
    table.enum('status', ['pending', 'processing', 'completed', 'failed']).defaultTo('pending');

    table.string('audio_url', 255).nullable();
    table.text('transcript').nullable();
    
    // table.json (v5.7+) 
    // để sau này backend Node.js truy xuất dữ liệu AI nhanh hơn
    table.text('ai_result').nullable(); 

    table.timestamps(true, true); 

    table
      .foreign('user_id')
      .references('id')
      .inTable('users')
      .onDelete('CASCADE');

    table
      .foreign('transaction_id')
      .references('id')
      .inTable('transactions')
      .onDelete('SET NULL');
  });
};

exports.down = function (knex) {
  return knex.schema.dropTableIfExists('voice_inputs');
};