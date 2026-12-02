
const express = require("express");

const router = express.Router();

const {
  startTrip,
  endTrip
} = require("../controllers/tripController");

const {
  protect,
  authorize
} = require("../middleware/authMiddleware");

// Driver: Start a trip
router.post(
  "/start",
  protect,
  authorize("driver"),
  startTrip
);

// Driver/Admin: End a trip
router.post(
  "/end",
  protect,
  authorize("driver", "admin"),
  endTrip
);

module.exports = router;
