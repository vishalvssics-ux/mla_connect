const mongoose = require('mongoose');

const schemeApplicationSchema = new mongoose.Schema(
  {
    applicationId: {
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
    scheme: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Scheme',
      required: true,
      index: true,
    },
    status: {
      type: String,
      enum: ['Draft', 'Submitted', 'Under Review', 'Approved', 'Rejected'],
      default: 'Submitted',
    },
    documents: [
      {
        label: String,
        filename: String,
        url: String,
      },
    ],
    remarks: {
      type: String,
      default: '',
      trim: true,
    },
  },
  { timestamps: true }
);

schemeApplicationSchema.pre('save', function (next) {
  if (!this.applicationId) {
    const num = Math.floor(10000 + Math.random() * 90000);
    this.applicationId = `APP-${num}`;
  }
  next();
});

module.exports = mongoose.model('SchemeApplication', schemeApplicationSchema);
