const mongoose = require('mongoose');

const timelineStepSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: true,
      trim: true,
    },
    subtitle: {
      type: String,
      default: '',
      trim: true,
    },
    state: {
      type: String,
      enum: ['completed', 'active', 'pending'],
      default: 'completed',
    },
    createdAt: {
      type: Date,
      default: Date.now,
    },
  },
  { _id: true }
);

const complaintSchema = new mongoose.Schema(
  {
    ticketId: {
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
    type: {
      type: String,
      enum: ['text', 'voice'],
      default: 'text',
    },
    category: {
      type: String,
      enum: [
        'Road and Transportation',
        'Streetlights',
        'Water Supply',
        'Waste Management',
        'Drainage',
        'Electricity',
        'Public Safety',
        'Other',
      ],
      default: 'Other',
    },
    title: {
      type: String,
      required: [true, 'Complaint title is required'],
      trim: true,
    },
    description: {
      type: String,
      required: [true, 'Complaint description is required'],
      maxlength: 2000,
      trim: true,
    },
    location: {
      type: String,
      required: [true, 'Complaint location is required'],
      trim: true,
    },
    ward: {
      type: String,
      default: 'Ward 12 — Shivaji Nagar',
      trim: true,
    },
    priority: {
      type: String,
      enum: ['Low', 'Medium', 'High', 'Emergency'],
      default: 'Medium',
    },
    status: {
      type: String,
      enum: ['Open', 'In Progress', 'Resolved'],
      default: 'Open',
      index: true,
    },
    photos: [
      {
        filename: String,
        url: String,
      },
    ],
    voiceRecording: {
      audioUrl: { type: String, default: '' },
      durationSeconds: { type: Number, default: 0 },
      language: {
        type: String,
        enum: ['English', 'Hindi', 'Malayalam'],
        default: 'English',
      },
      transcript: { type: String, default: '' },
    },
    assignedOfficer: {
      name: { type: String, default: 'Awaiting Assignment' },
      designation: { type: String, default: '' },
      department: { type: String, default: 'Ward Grievance Cell' },
    },
    escalated: {
      type: Boolean,
      default: false,
    },
    escalatedAt: {
      type: Date,
    },
    escalatedTo: {
      type: String,
      default: '',
    },
    timeline: [timelineStepSchema],
  },
  { timestamps: true }
);

complaintSchema.pre('save', async function (next) {
  if (!this.ticketId) {
    const num = Math.floor(4822 + Math.random() * 5000);
    this.ticketId = `#GRV-${num}`;
  }
  next();
});

module.exports = mongoose.model('Complaint', complaintSchema);
