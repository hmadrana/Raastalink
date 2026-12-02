
const Telemetry = require("../models/Telemetry");
const Trip = require("../models/Trip");

// @desc    Sync driver GPS location
// @route   POST /api/telemetry/sync
// @access  Driver
const syncTelemetry = async (req, res) => {
  try {
    const {
      tripId,
      lat,
      lng,
      speed,
      heading,
      recordedAt
    } = req.body;

    if (
      !tripId ||
      typeof lat !== "number" ||
      typeof lng !== "number" ||
      lat < -90 ||
      lat > 90 ||
      lng < -180 ||
      lng > 180
    ) {
      return res.status(400).json({
        success: false,
        message: "Valid trip ID, latitude and longitude are required"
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
        message: "Telemetry can only be synced for ongoing trips"
      });
    }

    if (
      req.user.role === "driver" &&
      !trip.driver.equals(req.user._id)
    ) {
      return res.status(403).json({
        success: false,
        message: "You can only sync location for your own trip"
      });
    }

    if (
      speed !== undefined &&
      (typeof speed !== "number" || speed < 0)
    ) {
      return res.status(400).json({
        success: false,
        message: "Speed must be a non-negative number"
      });
    }

    if (
      heading !== undefined &&
      (typeof heading !== "number" || heading < 0 || heading > 360)
    ) {
      return res.status(400).json({
        success: false,
        message: "Heading must be between 0 and 360"
      });
    }

    const telemetry = await Telemetry.create({
      trip: trip._id,
      bus: trip.bus,
      driver: trip.driver,
      lat,
      lng,
      speed,
      heading,
      recordedAt: recordedAt ? new Date(recordedAt) : new Date()
    });

    return res.status(201).json({
      success: true,
      message: "Telemetry synced successfully",
      telemetry
    });
  } catch (error) {
    console.error("Telemetry Sync Error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Failed to sync telemetry"
    });
  }
};

module.exports = {
  syncTelemetry
};
