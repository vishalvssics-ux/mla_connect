const mongoose = require('mongoose');

const sessionSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    deviceName: {
      type: String,
      default: 'Mobile Device',
      trim: true,
    },
    platform: {
      type: String,
      enum: ['android', 'ios', 'web', 'windows', 'macos', 'unknown'],
      default: 'android',
    },
    location: {
      type: String,
      default: 'Ward 12',
      trim: true,
    },
    ipAddress: {
      type: String,
      default: '',
    },
    authMethod: {
      type: String,
      enum: ['password', 'otp', 'passkey', 'pin'],
      default: 'password',
    },
    isActive: {
      type: Boolean,
      default: true,
    },
    lastActiveAt: {
      type: Date,
      default: Date.now,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Session', sessionSchema);
