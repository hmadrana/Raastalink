
const Trip = require("../models/Trip");
const Bus = require("../models/Bus");
const Route = require("../models/Route");

// @desc    Start a trip
// @route   POST /api/trips/start
// @access  Driver
const startTrip = async (req, res) => {
  try {
    const { busId, routeId, lat, lng } = req.body;

    if (!busId || !routeId) {
      return res.status(400).json({
        success: false,
        message: "Bus ID and Route ID are required"
      });
    }

    const bus = await Bus.findById(busId);
    const route = await Route.findById(routeId);

    if (!bus || !route) {
      return res.status(404).json({
        success: false,
        message: "Bus or route not found"
      });
    }

    if (!bus.operator.equals(route.operator)) {
      return res.status(400).json({
        success: false,
        message: "Bus and route must belong to the same operator"
      });
    }

    const activeTrip = await Trip.findOne({
      bus: busId,
      status: "ongoing"
    });

    if (activeTrip) {
      return res.status(409).json({
        success: false,
        message: "This bus already has an ongoing trip"
      });
    }

    const trip = await Trip.create({
      bus: busId,
      route: routeId,
      driver: req.user._id,
      operator: bus.operator,
      status: "ongoing",
      startTime: new Date(),
      startLocation:
        lat !== undefined && lng !== undefined
          ? { lat, lng }
          : undefined
    });

    return res.status(201).json({
      success: true,
      message: "Trip started successfully",
      trip
    });
  } catch (error) {
    console.error("Start Trip Error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Failed to start trip"
    });
  }
};

// @desc    End a trip
// @route   POST /api/trips/end
// @access  Driver
const endTrip = async (req, res) => {
  try {
    const { tripId, lat, lng } = req.body;

    if (!tripId) {
      return res.status(400).json({
        success: false,
        message: "Trip ID is required"
      });
    }

    const trip = await Trip.findById(tripId);

    if (!trip) {
      return res.status(404).json({
        success: false,
        message: "Trip not found"
      });
    }

    if (trip.status !== "ongoing") {
      return res.status(400).json({
        success: false,
        message: "Only ongoing trips can be ended"
      });
    }

    if (
      req.user.role === "driver" &&
      !trip.driver.equals(req.user._id)
    ) {
      return res.status(403).json({
        success: false,
        message: "You can only end your own trips"
      });
    }

    trip.status = "completed";
    trip.endTime = new Date();

    if (lat !== undefined && lng !== undefined) {
      trip.endLocation = { lat, lng };
    }

    await trip.save();

    return res.status(200).json({
      success: true,
      message: "Trip ended successfully",
      trip
    });
  } catch (error) {
    console.error("End Trip Error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Failed to end trip"
    });
  }
};

module.exports = {
  startTrip,
  endTrip
};
