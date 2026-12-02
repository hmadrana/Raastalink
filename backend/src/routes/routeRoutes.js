
const express = require("express");

const router = express.Router();

const {
  createRoute,
  getRoutes
} = require("../controllers/routeController");

const {
  protect,
  authorize
} = require("../middleware/authMiddleware");

// Public: Get all routes
router.get("/", getRoutes);

// Operator/Admin: Create a route
router.post(
  "/",
  protect,
  authorize("operator", "admin"),
  createRoute
);

module.exports = router;
