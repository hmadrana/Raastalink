
const express = require("express");

const router = express.Router();

const {
  syncTelemetry
} = require("../controllers/telemetryController");

const {
  protect,
  authorize
} = require("../middleware/authMiddleware");

// Driver: Sync GPS telemetry
router.post(
  "/sync",
  protect,
  authorize("driver"),
  syncTelemetry
);

module.exports = router;
