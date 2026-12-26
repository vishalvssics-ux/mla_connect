const mongoose = require('mongoose');

const toofanAlertSchema = new mongoose.Schema(
  {
    alertId: {
      type: String,
      unique: true,
      index: true,
    },
    activityType: {
      type: String,
      enum: [
        'Drug dealing',
        'Suspicious gathering',
        'Supply / storage',
        'Near school / park',
      ],
      required: [true, 'Activity type is required'],
    },
    locality: {
      type: String,
      required: [true, 'Locality or exact spot is required'],
      trim: true,
    },
    timeObserved: {
      type: String,
      required: [true, 'Time observed is required'],
      trim: true,
    },
    observation: {
      type: String,
      required: [true, 'Observation details are required'],
      trim: true,
    },
    media: {
      filename: { type: String, default: '' },
      url: { type: String, default: '' },
    },
    isAnonymous: {
      type: Boolean,
      default: true,
    },
    reporter: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null,
    },
    status: {
      type: String,
      enum: ['Received', 'Forwarded to Task Desk', 'Under Investigation', 'Action Taken'],
      default: 'Received',
    },
  },
  { timestamps: true }
);

toofanAlertSchema.pre('save', function (next) {
  if (!this.alertId) {
    const num = Math.floor(1000 + Math.random() * 9000);
    this.alertId = `#TFN-${num}`;
  }
  if (this.isAnonymous) {
    this.reporter = null;
  }
  next();
});

module.exports = mongoose.model('ToofanAlert', toofanAlertSchema);
