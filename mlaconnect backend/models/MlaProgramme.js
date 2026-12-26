const mongoose = require('mongoose');

const mlaProgrammeSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Programme title is required'],
      trim: true,
    },
    description: {
      type: String,
      required: [true, 'Programme description is required'],
      trim: true,
    },
    badgeLabel: {
      type: String,
      required: true,
      trim: true,
    },
    topRightMeta: {
      type: String,
      default: '',
      trim: true,
    },
    category: {
      type: String,
      enum: ['Outreach', 'Development', 'Youth'],
      required: true,
      index: true,
    },
    actionType: {
      type: String,
      enum: ['bookSlot', 'progressOnly', 'register'],
      default: 'register',
    },
    leftFooterText: {
      type: String,
      default: '',
      trim: true,
    },
    rightStatusText: {
      type: String,
      default: '',
      trim: true,
    },
    participants: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
      },
    ],
  },
  { timestamps: true }
);

module.exports = mongoose.model('MlaProgramme', mlaProgrammeSchema);
