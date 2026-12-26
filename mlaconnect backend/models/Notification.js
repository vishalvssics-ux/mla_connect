const mongoose = require('mongoose');

const notificationSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null,
      index: true,
    },
    tag: {
      type: String,
      required: true,
      trim: true,
    },
    title: {
      type: String,
      required: [true, 'Notification title is required'],
      trim: true,
    },
    body: {
      type: String,
      required: [true, 'Notification body is required'],
      trim: true,
    },
    icon: {
      type: String,
      default: 'notifications',
      trim: true,
    },
    isComplaint: {
      type: Boolean,
      default: false,
    },
    isUnread: {
      type: Boolean,
      default: true,
    },
    relatedId: {
      type: String,
      default: '',
    },
    ward: {
      type: String,
      default: 'Ward 12',
      trim: true,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Notification', notificationSchema);
