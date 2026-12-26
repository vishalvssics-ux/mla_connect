const mongoose = require('mongoose');

const timeSlotSchema = new mongoose.Schema(
  {
    range: { type: String, required: true },
    time: { type: String, default: '' },
    period: { type: String, default: '' },
    activity: { type: String, required: true },
  },
  { _id: false }
);

const eventSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Event title is required'],
      trim: true,
    },
    description: {
      type: String,
      default: '',
      trim: true,
    },
    badgeLabel: {
      type: String,
      default: 'Community',
      trim: true,
    },
    category: {
      type: String,
      enum: ['Townhall', 'Health', 'Community'],
      default: 'Community',
      index: true,
    },
    eventDate: {
      type: Date,
      required: [true, 'Event date is required'],
      index: true,
    },
    startTime: {
      type: String,
      required: true,
      trim: true,
    },
    endTime: {
      type: String,
      default: '',
      trim: true,
    },
    venue: {
      type: String,
      required: [true, 'Event venue is required'],
      trim: true,
    },
    ward: {
      type: String,
      default: 'Ward 12',
      trim: true,
    },
    chairedBy: {
      type: String,
      default: 'Ward Officer & Municipal Engineers',
      trim: true,
    },
    entryNote: {
      type: String,
      default: 'Free entry for all ward residents',
      trim: true,
    },
    note: {
      type: String,
      default: 'Open to all Ward 12 residents',
      trim: true,
    },
    timeSlots: [timeSlotSchema],
    rsvps: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
      },
    ],
    reminders: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
      },
    ],
  },
  { timestamps: true }
);

module.exports = mongoose.model('Event', eventSchema);
