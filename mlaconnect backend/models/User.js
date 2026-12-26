const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema(
  {
    citizenId: {
      type: String,
      unique: true,
      index: true,
    },
    fullName: {
      type: String,
      required: [true, 'Full name is required'],
      trim: true,
    },
    mobile: {
      type: String,
      required: [true, 'Mobile number is required'],
      unique: true,
      trim: true,
    },
    email: {
      type: String,
      required: [true, 'Email address is required'],
      unique: true,
      lowercase: true,
      trim: true,
    },
    password: {
      type: String,
      required: [true, 'Password is required'],
      minlength: [8, 'Password must be at least 8 characters'],
      select: false,
    },
    ward: {
      type: String,
      required: [true, 'Ward or locality is required'],
      trim: true,
    },
    role: {
      type: String,
      enum: ['citizen', 'officer', 'mla', 'admin'],
      default: 'citizen',
    },
    language: {
      type: String,
      enum: ['English', 'Hindi', 'Malayalam', 'Marathi'],
      default: 'English',
    },
    isVerified: {
      type: Boolean,
      default: true,
    },
    mobileVerified: {
      type: Boolean,
      default: false,
    },
    emailVerified: {
      type: Boolean,
      default: false,
    },
    passkeyEnabled: {
      type: Boolean,
      default: true,
    },
    twoFactorSmsEnabled: {
      type: Boolean,
      default: true,
    },
    civicPin: {
      type: String,
      select: false,
    },
    acceptedTerms: {
      type: Boolean,
      default: true,
    },
  },
  { timestamps: true }
);

userSchema.pre('save', async function (next) {
  if (!this.citizenId) {
    const randomNum = Math.floor(10000 + Math.random() * 90000);
    this.citizenId = `NS-${randomNum}`;
  }

  if (this.isModified('password') && this.password) {
    const salt = await bcrypt.genSalt(10);
    this.password = await bcrypt.hash(this.password, salt);
  }

  if (this.isModified('civicPin') && this.civicPin) {
    const salt = await bcrypt.genSalt(10);
    this.civicPin = await bcrypt.hash(this.civicPin, salt);
  }

  next();
});

userSchema.methods.matchPassword = async function (enteredPassword) {
  return bcrypt.compare(enteredPassword, this.password);
};

userSchema.methods.matchCivicPin = async function (enteredPin) {
  if (!this.civicPin) return false;
  return bcrypt.compare(enteredPin, this.civicPin);
};

module.exports = mongoose.model('User', userSchema);
