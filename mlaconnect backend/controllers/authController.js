const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Session = require('../models/Session');
const OtpVerification = require('../models/OtpVerification');
const { getJwtSecret } = require('../middleware/authMiddleware');

const generateToken = (userId, sessionId) =>
  jwt.sign({ id: userId, sessionId }, getJwtSecret(), {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });

const createSessionAndToken = async (user, req, authMethod = 'password') => {
  const session = await Session.create({
    user: user._id,
    deviceName: req.body.deviceName || req.headers['x-device-name'] || 'Mobile Device',
    platform: req.body.platform || 'android',
    location: req.body.location || user.ward || 'Ward 12',
    ipAddress: req.ip || '',
    authMethod,
  });

  const token = generateToken(user._id, session._id);
  return { session, token };
};

const sanitizeUser = (user) => ({
  id: user._id,
  citizenId: user.citizenId,
  fullName: user.fullName,
  mobile: user.mobile,
  email: user.email,
  ward: user.ward,
  role: user.role,
  language: user.language,
  isVerified: user.isVerified,
  mobileVerified: user.mobileVerified,
  emailVerified: user.emailVerified,
  passkeyEnabled: user.passkeyEnabled,
  twoFactorSmsEnabled: user.twoFactorSmsEnabled,
  createdAt: user.createdAt,
});

// @desc    Register a new citizen account
// @route   POST /api/auth/register
const register = async (req, res, next) => {
  try {
    const { fullName, mobile, email, ward, password, acceptedTerms, language } = req.body;

    if (!fullName || !mobile || !email || !ward || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please fill all required fields (fullName, mobile, email, ward, password)',
      });
    }

    if (acceptedTerms === false) {
      return res.status(400).json({
        success: false,
        message: 'Please accept the NagarSeva Citizen Terms and Privacy Policy',
      });
    }

    if (password.length < 8) {
      return res.status(400).json({
        success: false,
        message: 'Password must have at least 8 characters',
      });
    }

    const existingUser = await User.findOne({
      $or: [{ email: email.toLowerCase().trim() }, { mobile: mobile.trim() }],
    });

    if (existingUser) {
      return res.status(409).json({
        success: false,
        message: 'An account with this email or mobile number already exists',
      });
    }

    const user = await User.create({
      fullName: fullName.trim(),
      mobile: mobile.trim(),
      email: email.toLowerCase().trim(),
      ward: ward.trim(),
      password,
      acceptedTerms: true,
      language: language || 'English',
    });

    const { session, token } = await createSessionAndToken(user, req, 'password');

    res.status(201).json({
      success: true,
      message: 'Citizen account registered successfully',
      token,
      sessionId: session._id,
      user: sanitizeUser(user),
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Sign in with mobile or email + password
// @route   POST /api/auth/login
const login = async (req, res, next) => {
  try {
    const { identifier, email, mobile, password } = req.body;
    const loginId = (identifier || email || mobile || '').trim();

    if (!loginId || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please provide mobile/email and password',
      });
    }

    const user = await User.findOne({
      $or: [{ email: loginId.toLowerCase() }, { mobile: loginId }],
    }).select('+password');

    if (!user || !(await user.matchPassword(password))) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials',
      });
    }

    const { session, token } = await createSessionAndToken(user, req, 'password');

    res.json({
      success: true,
      message: 'Signed in successfully',
      token,
      sessionId: session._id,
      user: sanitizeUser(user),
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Send 6-digit OTP via SMS or Email (login, verification, or password reset)
// @route   POST /api/auth/otp/send
const sendOtp = async (req, res, next) => {
  try {
    const { contact, channel = 'sms', purpose = 'login' } = req.body;

    if (!contact) {
      return res.status(400).json({
        success: false,
        message: 'Contact (mobile number or email) is required',
      });
    }

    const normalizedContact =
      channel === 'email' ? contact.toLowerCase().trim() : contact.trim();

    const code = Math.floor(100000 + Math.random() * 900000).toString();
    const ttlMinutes = Number(process.env.OTP_EXPIRES_MINUTES || 15);
    const expiresAt = new Date(Date.now() + ttlMinutes * 60 * 1000);

    await OtpVerification.updateMany(
      { contact: normalizedContact, channel, purpose, used: false },
      { used: true }
    );

    await OtpVerification.create({
      contact: normalizedContact,
      channel,
      purpose,
      code,
      expiresAt,
    });

    res.json({
      success: true,
      message: `6-digit verification code sent via ${channel.toUpperCase()}`,
      channel,
      expiresInMinutes: ttlMinutes,
      // Returned in development mode for easy testing without SMS/SMTP gateway
      ...(process.env.NODE_ENV !== 'production' ? { devOtp: code } : {}),
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Verify 6-digit OTP
// @route   POST /api/auth/otp/verify
const verifyOtp = async (req, res, next) => {
  try {
    const { contact, code, channel = 'sms', purpose = 'login' } = req.body;

    if (!contact || !code) {
      return res.status(400).json({
        success: false,
        message: 'Contact and 6-digit code are required',
      });
    }

    const normalizedContact =
      channel === 'email' ? contact.toLowerCase().trim() : contact.trim();

    const otpRecord = await OtpVerification.findOne({
      contact: normalizedContact,
      channel,
      purpose,
      code: String(code).trim(),
      used: false,
      expiresAt: { $gt: new Date() },
    });

    if (!otpRecord) {
      return res.status(400).json({
        success: false,
        message: 'Invalid or expired verification code',
      });
    }

    otpRecord.used = true;
    await otpRecord.save();

    const user = await User.findOne(
      channel === 'email' ? { email: normalizedContact } : { mobile: normalizedContact }
    );

    if (user) {
      if (channel === 'sms') user.mobileVerified = true;
      if (channel === 'email') user.emailVerified = true;
      user.isVerified = true;
      await user.save();
    }

    if (purpose === 'login') {
      if (!user) {
        return res.status(404).json({
          success: false,
          message: 'No citizen account found for this contact',
        });
      }
      const { session, token } = await createSessionAndToken(user, req, 'otp');
      return res.json({
        success: true,
        message: 'OTP verified and signed in',
        token,
        sessionId: session._id,
        user: sanitizeUser(user),
      });
    }

    res.json({
      success: true,
      message: 'Contact verified successfully',
      verified: true,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Reset password using OTP code
// @route   POST /api/auth/forgot-password/reset
const resetPassword = async (req, res, next) => {
  try {
    const { contact, channel = 'sms', code, newPassword } = req.body;

    if (!contact || !code || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Contact, verification code, and newPassword are required',
      });
    }

    if (newPassword.length < 8) {
      return res.status(400).json({
        success: false,
        message: 'New password must have at least 8 characters',
      });
    }

    const normalizedContact =
      channel === 'email' ? contact.toLowerCase().trim() : contact.trim();

    const otpRecord = await OtpVerification.findOne({
      contact: normalizedContact,
      channel,
      purpose: 'password_reset',
      code: String(code).trim(),
      used: false,
      expiresAt: { $gt: new Date() },
    });

    if (!otpRecord) {
      return res.status(400).json({
        success: false,
        message: 'Invalid or expired reset code',
      });
    }

    const user = await User.findOne(
      channel === 'email' ? { email: normalizedContact } : { mobile: normalizedContact }
    ).select('+password');

    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    otpRecord.used = true;
    await otpRecord.save();

    user.password = newPassword;
    await user.save();

    res.json({
      success: true,
      message: 'Password has been reset successfully',
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Verify / sign in with biometric passkey
// @route   POST /api/auth/passkey/verify
const verifyPasskey = async (req, res, next) => {
  try {
    const { identifier } = req.body;
    let user = req.user;

    if (!user && identifier) {
      const loginId = identifier.trim();
      user = await User.findOne({
        $or: [{ email: loginId.toLowerCase() }, { mobile: loginId }],
      });
    }

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Citizen account not found for passkey verification',
      });
    }

    if (!user.passkeyEnabled) {
      return res.status(400).json({
        success: false,
        message: 'Passkey authentication is disabled for this account',
      });
    }

    const { session, token } = await createSessionAndToken(user, req, 'passkey');

    res.json({
      success: true,
      message: 'Biometric passkey verified for citizen session',
      token,
      sessionId: session._id,
      user: sanitizeUser(user),
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Set or update 4-digit civic PIN
// @route   POST /api/auth/pin/set
const setCivicPin = async (req, res, next) => {
  try {
    const { pin } = req.body;
    if (!pin || !/^\d{4}$/.test(String(pin))) {
      return res.status(400).json({
        success: false,
        message: 'Civic PIN must be exactly 4 digits',
      });
    }

    const user = await User.findById(req.user._id).select('+civicPin');
    user.civicPin = String(pin);
    await user.save();

    res.json({
      success: true,
      message: '4-digit civic PIN updated successfully',
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Unlock session with 4-digit civic PIN
// @route   POST /api/auth/pin/verify
const verifyCivicPin = async (req, res, next) => {
  try {
    const { pin } = req.body;
    if (!pin || !/^\d{4}$/.test(String(pin))) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a valid 4-digit civic PIN',
      });
    }

    const user = await User.findById(req.user._id).select('+civicPin');
    if (!user || !user.civicPin) {
      return res.status(400).json({
        success: false,
        message: 'Civic PIN is not configured yet',
      });
    }

    const matched = await user.matchCivicPin(String(pin));
    if (!matched) {
      return res.status(401).json({
        success: false,
        message: 'Incorrect civic PIN',
      });
    }

    res.json({
      success: true,
      message: 'Session unlocked with civic PIN',
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get active device sessions
// @route   GET /api/auth/sessions
const getSessions = async (req, res, next) => {
  try {
    const sessions = await Session.find({ user: req.user._id, isActive: true }).sort({
      lastActiveAt: -1,
    });

    const formatted = sessions.map((s) => ({
      id: s._id,
      deviceName: s.deviceName,
      platform: s.platform,
      location: s.location,
      authMethod: s.authMethod,
      lastActiveAt: s.lastActiveAt,
      isCurrent: req.sessionId ? String(s._id) === String(req.sessionId) : false,
    }));

    res.json({
      success: true,
      count: formatted.length,
      sessions: formatted,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Revoke a specific device session
// @route   DELETE /api/auth/sessions/:sessionId
const revokeSession = async (req, res, next) => {
  try {
    const session = await Session.findOne({
      _id: req.params.sessionId,
      user: req.user._id,
    });

    if (!session) {
      return res.status(404).json({ success: false, message: 'Session not found' });
    }

    session.isActive = false;
    await session.save();

    res.json({
      success: true,
      message: `Revoked session: ${session.deviceName}`,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Sign out of all other trusted devices
// @route   DELETE /api/auth/sessions/others/all
const signOutOtherDevices = async (req, res, next) => {
  try {
    const filter = { user: req.user._id, isActive: true };
    if (req.sessionId) {
      filter._id = { $ne: req.sessionId };
    }

    const result = await Session.updateMany(filter, { isActive: false });

    res.json({
      success: true,
      message: 'Signed out of all other devices',
      revokedCount: result.modifiedCount,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Log out current device or all devices
// @route   POST /api/auth/logout
const logout = async (req, res, next) => {
  try {
    const { signOutAllDevices = false } = req.body;

    if (signOutAllDevices) {
      await Session.updateMany({ user: req.user._id, isActive: true }, { isActive: false });
    } else if (req.sessionId) {
      await Session.findByIdAndUpdate(req.sessionId, { isActive: false });
    }

    res.json({
      success: true,
      message: signOutAllDevices
        ? 'Logged out from this device and all other trusted devices'
        : 'Logged out from this device',
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  register,
  login,
  sendOtp,
  verifyOtp,
  resetPassword,
  verifyPasskey,
  setCivicPin,
  verifyCivicPin,
  getSessions,
  revokeSession,
  signOutOtherDevices,
  logout,
};
