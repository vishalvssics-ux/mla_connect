const mongoose = require('mongoose');

const mlaMessageSchema = new mongoose.Schema(
  {
    referenceId: {
      type: String,
      unique: true,
      index: true,
    },
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    topic: {
      type: String,
      enum: ['Appointment', 'Development work', 'Urgent escalation'],
      default: 'Appointment',
    },
    subject: {
      type: String,
      required: [true, 'Subject is required'],
      trim: true,
    },
    message: {
      type: String,
      required: [true, 'Message is required'],
      trim: true,
    },
    preferredVisitDate: {
      type: Date,
    },
    status: {
      type: String,
      enum: ['Pending', 'Reviewed', 'Scheduled', 'Resolved'],
      default: 'Pending',
    },
  },
  { timestamps: true }
);

mlaMessageSchema.pre('save', function (next) {
  if (!this.referenceId) {
    const num = Math.floor(1000 + Math.random() * 9000);
    this.referenceId = `MLA-${num}`;
  }
  next();
});

module.exports = mongoose.model('MlaMessage', mlaMessageSchema);
