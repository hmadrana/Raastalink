
const Route = require("../models/Route");

// @desc    Create a new route
// @route   POST /api/routes
// @access  Operator / Admin
const createRoute = async (req, res) => {
  try {
    const {
      code,
      name,
      fare,
      status,
      etaMinutes,
      boardedSeats,
      totalSeats,
      stops
    } = req.body;

    if (
      !code ||
      !name ||
      fare === undefined ||
      totalSeats === undefined ||
      !Array.isArray(stops) ||
      stops.length < 2
    ) {
      return res.status(400).json({
        success: false,
        message: "Please provide all required route details and at least two stops"
      });
    }

    const existingRoute = await Route.findOne({
      code: code.trim(),
      operator: req.user._id
    });

    if (existingRoute) {
      return res.status(409).json({
        success: false,
        message: "You have already created a route with this code"
      });
    }

    const route = await Route.create({
      code,
      name,
      operatorName: req.user.name,
      operator: req.user._id,
      fare,
      status,
      etaMinutes,
      boardedSeats,
      totalSeats,
      stops
    });

    return res.status(201).json({
      success: true,
      message: "Route created successfully",
      route: {
        id: route._id,
        code: route.code,
        name: route.name,
        operatorName: route.operatorName,
        fare: route.fare,
        status: route.status,
        etaMinutes: route.etaMinutes,
        boardedSeats: route.boardedSeats,
        totalSeats: route.totalSeats,
        stops: route.stops
      }
    });
  } catch (error) {
    console.error("Create Route Error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Failed to create route"
    });
  }
};

// @desc    Get all routes
// @route   GET /api/routes
// @access  Public
const getRoutes = async (req, res) => {
  try {
    const routes = await Route.find().sort({ createdAt: -1 });

    const formattedRoutes = routes.map((route) => ({
      id: route._id,
      code: route.code,
      name: route.name,
      operatorName: route.operatorName,
      fare: route.fare,
      status: route.status,
      etaMinutes: route.etaMinutes,
      boardedSeats: route.boardedSeats,
      totalSeats: route.totalSeats,
      stops: route.stops
    }));

    return res.status(200).json({
      success: true,
      count: formattedRoutes.length,
      routes: formattedRoutes
    });
  } catch (error) {
    console.error("Get Routes Error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Failed to fetch routes"
    });
  }
};

module.exports = {
  createRoute,
  getRoutes
};
