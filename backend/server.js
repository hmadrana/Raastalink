
require("node:dns").setServers(["8.8.8.8", "8.8.4.4"]);

const express = require("express");
const cors = require("cors");
const http = require("http");
const { Server } = require("socket.io");

require("dotenv").config();

const connectDB = require("./src/config/db");

const authRoutes = require("./src/routes/authRoutes");
const routeRoutes = require("./src/routes/routeRoutes");
const busRoutes = require("./src/routes/busRoutes");
const tripRoutes = require("./src/routes/tripRoutes");
const telemetryRoutes = require("./src/routes/telemetryRoutes");

const app = express();
const server = http.createServer(app);

// Express Middleware
app.use(cors({ origin: "*" }));
app.use(express.json());

// Socket.IO Setup
const io = new Server(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
});

// Socket.IO Connection
io.on("connection", (socket) => {
  console.log("Socket connected:", socket.id);

  socket.on("driver:location_update", (data) => {
    console.log("Driver location received:", data);

    io.emit("bus:live_location", data);
  });

  socket.on("disconnect", () => {
    console.log("Socket disconnected:", socket.id);
  });
});

// Welcome Route
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "Welcome to RaastaLink Backend"
  });
});

// Health Check
app.get("/api/health", (req, res) => {
  res.status(200).json({
    success: true,
    message: "RaastaLink API is running"
  });
});

// API Routes
app.use("/api/auth", authRoutes);
app.use("/api/routes", routeRoutes);
app.use("/api/buses", busRoutes);
app.use("/api/trips", tripRoutes);
app.use("/api/telemetry", telemetryRoutes);

// Server Start
const PORT = process.env.PORT || 5000;

const startServer = async () => {
  try {
    await connectDB();

    server.listen(PORT, "0.0.0.0", () => {
      console.log(`RaastaLink server running on port ${PORT}`);
    });
  } catch (error) {
    console.error("Server startup failed:", error.message);
    process.exit(1);
  }
};

startServer();
