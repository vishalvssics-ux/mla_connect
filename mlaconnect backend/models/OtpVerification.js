const mongoose = require('mongoose');

const otpVerificationSchema = new mongoose.Schema(
  {
    contact: {
      type: String,
      required: true,
      trim: true,
      index: true,
    },
    channel: {
      type: String,
      enum: ['sms', 'email'],
      required: true,
    },
    purpose: {
      type: String,
      enum: ['login', 'verify_contact', 'password_reset'],
      default: 'login',
    },
    code: {
      type: String,
      required: true,
    },
    expiresAt: {
      type: Date,
      required: true,
      index: { expires: 0 },
    },
    used: {
      type: Boolean,
      default: false,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('OtpVerification', otpVerificationSchema);
