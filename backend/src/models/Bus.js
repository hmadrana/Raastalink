
const mongoose = require("mongoose");

const busSchema = new mongoose.Schema(
  {
    busNumber: {
      type: String,
      required: true,
      unique: true,
      trim: true
    },
    registrationNumber: {
      type: String,
      required: true,
      unique: true,
      trim: true
    },
    capacity: {
      type: Number,
      required: true,
      min: 1
    },
    busType: {
      type: String,
      enum: ["standard", "ac", "non-ac", "electric"],
      default: "standard"
    },
    status: {
      type: String,
      enum: ["active", "inactive", "maintenance"],
      default: "active"
    },
    operator: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true
    },
    operatorName: {
      type: String,
      required: true,
      trim: true
    }
  },
  { timestamps: true }
);

module.exports = mongoose.model("Bus", busSchema);
