const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Session = require('../models/Session');

const getJwtSecret = () => process.env.JWT_SECRET || 'mlaconnect_dev_jwt_secret_key_2026';

const extractToken = (req) => {
  const authHeader = req.headers.authorization;
  if (authHeader && authHeader.startsWith('Bearer ')) {
    return authHeader.split(' ')[1];
  }
  return null;
};

const protect = async (req, res, next) => {
  try {
    const token = extractToken(req);
    if (!token) {
      return res.status(401).json({ success: false, message: 'Not authorized, token missing' });
    }

    const decoded = jwt.verify(token, getJwtSecret());

    if (decoded.sessionId) {
      const session = await Session.findOne({ _id: decoded.sessionId, isActive: true });
      if (!session) {
        return res.status(401).json({ success: false, message: 'Session has been revoked or expired' });
      }
      session.lastActiveAt = new Date();
      await session.save();
      req.sessionId = session._id;
    }

    const user = await User.findById(decoded.id).select('-password -civicPin');
    if (!user) {
      return res.status(401).json({ success: false, message: 'User not found' });
    }

    req.user = user;
    next();
  } catch (error) {
    return res.status(401).json({ success: false, message: 'Not authorized, invalid token' });
  }
};

const optionalAuth = async (req, res, next) => {
  try {
    const token = extractToken(req);
    if (!token) return next();

    const decoded = jwt.verify(token, getJwtSecret());
    const user = await User.findById(decoded.id).select('-password -civicPin');
    if (user) {
      req.user = user;
      req.sessionId = decoded.sessionId;
    }
  } catch (_) {
    // Ignore invalid optional tokens
  }
  next();
};

const authorizeRoles = (...roles) => (req, res, next) => {
  if (!req.user || !roles.includes(req.user.role)) {
    return res.status(403).json({
      success: false,
      message: 'Forbidden: insufficient permissions',
    });
  }
  next();
};

module.exports = {
  protect,
  optionalAuth,
  authorizeRoles,
  getJwtSecret,
};
