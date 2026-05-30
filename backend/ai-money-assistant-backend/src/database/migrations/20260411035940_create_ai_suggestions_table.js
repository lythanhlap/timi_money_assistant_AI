/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function (knex) {
  return knex.schema.createTable('ai_suggestions', function (table) {
    table.increments('id').primary();

    table.integer('user_id').unsigned().notNullable();
    table.string('title', 255).notNullable();
    table.text('content').notNullable();
    table.string('suggestion_type', 50).notNullable();
    table.dateTime('created_at').notNullable().defaultTo(knex.fn.now());

    //lưu dữ liệu JSON gốc từ AI (ví dụ: phần trăm tăng trưởng, số tiền gợi ý cắt giảm)
    table.json('raw_data').nullable();
    //Trạng thái: User đã đọc chưa? Đã thực hiện theo gợi ý chưa?
    table.boolean('is_read').defaultTo(false);
    table.boolean('is_actioned').defaultTo(false);

    //cap nhat trang thai da doc
    table.timestamp('updated_at').defaultTo(knex.fn.now());

    table
      .foreign('user_id')
      .references('id')
      .inTable('users')
      .onDelete('CASCADE');
  });
};

exports.down = function (knex) {
  return knex.schema.dropTableIfExists('ai_suggestions');
};
