const mongoose = require('mongoose');

const emergencyContactSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Helpline title is required'],
      trim: true,
    },
    subtitle: {
      type: String,
      required: true,
      trim: true,
    },
    phoneNumber: {
      type: String,
      required: [true, 'Phone number is required'],
      trim: true,
    },
    icon: {
      type: String,
      default: 'call',
      trim: true,
    },
    isSos: {
      type: Boolean,
      default: false,
    },
    ward: {
      type: String,
      default: 'Ward 12',
      trim: true,
    },
    priorityOrder: {
      type: Number,
      default: 10,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('EmergencyContact', emergencyContactSchema);
