const knex = require("knex");
const knexConfig = require("../knexfile");

const environment = process.env.NODE_ENV || "development";
const db = knex(knexConfig[environment]);

async function runMigrations() {
  console.log(`Running migrations for ${environment} environment...`);
  console.log(
    `📡 Database: ${process.env.DB_HOST}:${process.env.DB_PORT}/${process.env.DB_NAME}`,
  );

  try {
    // Test connection
    await db.raw("SELECT 1");
    console.log("Database connection successful");

    // Run migrations
    const [batch, migrations] = await db.migrate.latest();
    console.log(`Migrations completed! Batch: ${batch}`);
    console.log(`Migrations run: ${migrations.join(", ")}`);

    process.exit(0);
  } catch (error) {
    console.error("Migration failed:", error.message);
    console.error(error);
    process.exit(1);
  }
}

runMigrations();
