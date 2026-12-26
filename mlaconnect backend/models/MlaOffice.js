const mongoose = require('mongoose');

const mlaOfficeSchema = new mongoose.Schema(
  {
    mlaName: {
      type: String,
      required: true,
      trim: true,
    },
    initials: {
      type: String,
      default: 'VD',
      trim: true,
    },
    constituency: {
      type: String,
      required: true,
      trim: true,
    },
    ward: {
      type: String,
      default: 'Ward 12',
      trim: true,
    },
    deskTitle: {
      type: String,
      default: 'Public Grievance & Development Desk',
      trim: true,
    },
    helpline: {
      type: String,
      required: true,
      trim: true,
    },
    email: {
      type: String,
      required: true,
      trim: true,
    },
    address: {
      type: String,
      required: true,
      trim: true,
    },
    visitingHours: {
      type: String,
      required: true,
      trim: true,
    },
    nextJanDarbar: {
      type: String,
      default: '',
      trim: true,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('MlaOffice', mlaOfficeSchema);
