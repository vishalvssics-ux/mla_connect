const mongoose = require('mongoose');

const announcementSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Announcement title is required'],
      trim: true,
    },
    description: {
      type: String,
      required: [true, 'Announcement description is required'],
      trim: true,
    },
    badgeLabel: {
      type: String,
      default: 'General',
      trim: true,
    },
    category: {
      type: String,
      enum: ['Utilities', 'Traffic', 'Health', 'Revenue & Tax', 'General'],
      default: 'General',
      index: true,
    },
    issuedBy: {
      type: String,
      default: 'Issued by Municipal Ward Office',
      trim: true,
    },
    ward: {
      type: String,
      default: 'Ward 12',
      trim: true,
    },
    isPriority: {
      type: Boolean,
      default: false,
    },
    isActive: {
      type: Boolean,
      default: true,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Announcement', announcementSchema);
