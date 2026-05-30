/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function (knex) {
  return knex.schema.createTable("transactions", function (table) {
    table.increments("id").primary();

    table.integer("user_id").unsigned().notNullable();
    table.integer("category_id").unsigned().nullable();

    table.enum("type", ["income", "expense"]).notNullable();
    table.decimal("amount", 15, 2).notNullable();
    table.string("title", 255).notNullable();
    table.text("note").nullable();
    table.dateTime("transaction_date").notNullable();

    // Lưu thông tin nguồn gốc dữ liệu (AI hay Thủ công)
    table
      .enum("input_method", ["manual", "receipt", "voice"])
      .notNullable()
      .defaultTo("manual");

    table.dateTime("created_at").notNullable().defaultTo(knex.fn.now());
    table.dateTime("updated_at").nullable();

    // Ràng buộc khóa ngoại
    table
      .foreign("user_id")
      .references("id")
      .inTable("users")
      .onDelete("CASCADE");
    table
      .foreign("category_id")
      .references("id")
      .inTable("categories")
      .onDelete("SET NULL");

    // Thêm Index để truy vấn lịch sử nhanh hơn
    table.index(["user_id", "transaction_date"]);
  });
};

exports.down = function (knex) {
  return knex.schema.dropTableIfExists("transactions");
};
