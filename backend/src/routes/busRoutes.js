
const express = require("express");

const router = express.Router();

const {
  createBus,
  getBuses
} = require("../controllers/busController");

const {
  protect,
  authorize
} = require("../middleware/authMiddleware");

// Public: Get all buses
router.get("/", getBuses);

// Operator/Admin: Create a bus
router.post(
  "/",
  protect,
  authorize("operator", "admin"),
  createBus
);

module.exports = router;
