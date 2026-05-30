require("dotenv").config();

const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const morgan = require("morgan");

const db = require("./config/db");
const apiRoutes = require("./routes");
const errorMiddleware = require("./middlewares/error.middleware");



const app = express();

// Security + logging + body parser
app.use(helmet());
app.use(cors());
app.use(morgan("dev"));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static('src/uploads'));


// Health check
app.get("/", async (req, res, next) => {
  try {
    const result = await db.raw("SELECT 1 AS ok");
    res.status(200).json({
      success: true,
      message: "AI Money Assistant API is running",
      data: {
        app: "ok",
        db: result[0][0],
      },
    });
  } catch (error) {
    next(error);
  }
});

// Mount API routes
app.use("/api", apiRoutes);

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: "API endpoint not found",
  });
});

app.use((err, req, res, next) => {
  console.error(err.stack); 
  res.status(500).send('Something broke!');
  next(err);
});

// Global error handler
app.use(errorMiddleware);

module.exports = app;
