const mongoose = require('mongoose');

const schemeSchema = new mongoose.Schema(
  {
    kind: {
      type: String,
      enum: ['scheme', 'scholarship'],
      default: 'scheme',
      index: true,
    },
    title: {
      type: String,
      required: [true, 'Title is required'],
      trim: true,
    },
    description: {
      type: String,
      required: [true, 'Description is required'],
      trim: true,
    },
    badgeLabel: {
      type: String,
      required: true,
      trim: true,
    },
    category: {
      type: String,
      enum: ['Housing', 'Health', 'Livelihood', 'Senior', 'College', 'School', 'Skill & ITI'],
      required: true,
      index: true,
    },
    status: {
      type: String,
      enum: ['Open', 'Closed'],
      default: 'Open',
    },
    department: {
      type: String,
      required: true,
      trim: true,
    },
    benefitAmount: {
      type: String,
      default: '',
      trim: true,
    },
    benefitDetails: {
      type: String,
      default: '',
      trim: true,
    },
    applicationWindow: {
      type: String,
      default: '',
      trim: true,
    },
    deadline: {
      type: String,
      default: '',
      trim: true,
    },
    eligibilityCriteria: [
      {
        type: String,
        trim: true,
      },
    ],
    requiredDocuments: [
      {
        label: { type: String, required: true },
        icon: { type: String, default: 'description' },
      },
    ],
    savedBy: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
      },
    ],
  },
  { timestamps: true }
);

module.exports = mongoose.model('Scheme', schemeSchema);
