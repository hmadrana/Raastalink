
const express = require("express");

const {
  registerUser,
  loginUser
} = require("../controllers/authController");

const {
  protect,
  authorize
} = require("../middleware/authMiddleware");

const router = express.Router();

// Public Authentication Routes
router.post("/register", registerUser);
router.post("/login", loginUser);

// Profile Route - All authenticated users
router.get("/me", protect, (req, res) => {
  res.status(200).json({
    success: true,
    user: {
      id: req.user._id,
      name: req.user.name,
      email: req.user.email,
      phone: req.user.phone,
      role: req.user.role
    }
  });
});

// Driver Only Route
router.get("/driver-test", protect, authorize("driver"), (req, res) => {
  res.status(200).json({
    success: true,
    message: "Driver access granted",
    user: {
      id: req.user._id,
      name: req.user.name,
      role: req.user.role
    }
  });
});

// Operator Only Route
router.get("/operator-test", protect, authorize("operator"), (req, res) => {
  res.status(200).json({
    success: true,
    message: "Operator access granted",
    user: {
      id: req.user._id,
      name: req.user.name,
      role: req.user.role
    }
  });
});

// Admin Only Route
router.get("/admin-test", protect, authorize("admin"), (req, res) => {
  res.status(200).json({
    success: true,
    message: "Admin access granted",
    user: {
      id: req.user._id,
      name: req.user.name,
      role: req.user.role
    }
  });
});

module.exports = router;
