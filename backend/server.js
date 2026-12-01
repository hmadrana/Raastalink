require("node:dns").setServers(["8.8.8.8", "8.8.4.4"]);

const express = require("express");
const cors = require("cors");
require("dotenv").config();

const connectDB = require("./src/config/db");

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "Welcome to RaastaLink Backend"
  });
});

app.get("/api/health", (req, res) => {
  res.status(200).json({
    success: true,
    message: "RaastaLink API is running"
  });
});

const PORT = process.env.PORT || 5000;

const startServer = async () => {
  await connectDB();

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`RaastaLink server running on port ${PORT}`);
  });
};

startServer();

