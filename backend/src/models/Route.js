
const mongoose = require("mongoose");

const stopSchema = new mongoose.Schema(
  {
    seq: {
      type: Number,
      required: true
    },
    name: {
      type: String,
      required: true,
      trim: true
    },
    lat: {
      type: Number,
      required: true
    },
    lng: {
      type: Number,
      required: true
    },
    segmentFare: {
      type: Number,
      required: true,
      min: 0
    }
  },
  { _id: false }
);

const routeSchema = new mongoose.Schema(
  {
    code: {
      type: String,
      required: true,
      trim: true
    },
    name: {
      type: String,
      required: true,
      trim: true
    },
    operatorName: {
      type: String,
      required: true,
      trim: true
    },
    operator: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true
    },
    fare: {
      type: Number,
      required: true,
      min: 0
    },
    status: {
      type: String,
      enum: ["active", "inactive"],
      default: "active"
    },
    etaMinutes: {
      type: Number,
      default: 0
    },
    boardedSeats: {
      type: Number,
      default: 0,
      min: 0
    },
    totalSeats: {
      type: Number,
      required: true,
      min: 1
    },
    stops: {
      type: [stopSchema],
      validate: {
        validator: function (stops) {
          return stops.length >= 2;
        },
        message: "A route must have at least two stops"
      }
    }
  },
  { timestamps: true }
);

routeSchema.index(
  { code: 1, operator: 1 },
  { unique: true }
);

module.exports = mongoose.model("Route", routeSchema);
