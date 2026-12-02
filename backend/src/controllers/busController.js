
const Bus = require("../models/Bus");

// @desc    Create a new bus
// @route   POST /api/buses
// @access  Operator / Admin
const createBus = async (req, res) => {
  try {
    const {
      busNumber,
      registrationNumber,
      capacity,
      busType,
      status
    } = req.body;

    if (!busNumber || !registrationNumber || capacity === undefined) {
      return res.status(400).json({
        success: false,
        message: "Please provide bus number, registration number and capacity"
      });
    }

    const existingBus = await Bus.findOne({
      $or: [
        { busNumber: busNumber.trim() },
        { registrationNumber: registrationNumber.trim() }
      ]
    });

    if (existingBus) {
      return res.status(409).json({
        success: false,
        message: "Bus number or registration number already exists"
      });
    }

    const bus = await Bus.create({
      busNumber,
      registrationNumber,
      capacity,
      busType,
      status,
      operator: req.user._id,
      operatorName: req.user.name
    });

    return res.status(201).json({
      success: true,
      message: "Bus created successfully",
      bus: {
        id: bus._id,
        busNumber: bus.busNumber,
        registrationNumber: bus.registrationNumber,
        capacity: bus.capacity,
        busType: bus.busType,
        status: bus.status,
        operatorName: bus.operatorName
      }
    });
  } catch (error) {
    console.error("Create Bus Error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Failed to create bus"
    });
  }
};

// @desc    Get all buses
// @route   GET /api/buses
// @access  Public
const getBuses = async (req, res) => {
  try {
    const buses = await Bus.find().sort({ createdAt: -1 });

    const formattedBuses = buses.map((bus) => ({
      id: bus._id,
      busNumber: bus.busNumber,
      registrationNumber: bus.registrationNumber,
      capacity: bus.capacity,
      busType: bus.busType,
      status: bus.status,
      operatorName: bus.operatorName
    }));

    return res.status(200).json({
      success: true,
      count: formattedBuses.length,
      buses: formattedBuses
    });
  } catch (error) {
    console.error("Get Buses Error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Failed to fetch buses"
    });
  }
};

module.exports = {
  createBus,
  getBuses
};
