const express = require('express');
const router = express.Router();
const {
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
} = require('../controllers/authController');
const { protect, optionalAuth } = require('../middleware/authMiddleware');

router.post('/register', register);
router.post('/login', login);
router.post('/otp/send', sendOtp);
router.post('/otp/verify', verifyOtp);
router.post('/forgot-password/reset', resetPassword);
router.post('/passkey/verify', optionalAuth, verifyPasskey);

router.post('/pin/set', protect, setCivicPin);
router.post('/pin/verify', protect, verifyCivicPin);

router.get('/sessions', protect, getSessions);
router.delete('/sessions/others/all', protect, signOutOtherDevices);
router.delete('/sessions/:sessionId', protect, revokeSession);
router.post('/logout', protect, logout);

module.exports = router;
