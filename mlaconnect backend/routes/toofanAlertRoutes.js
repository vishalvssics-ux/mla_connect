const express = require('express');
const router = express.Router();
const {
  createToofanAlert,
  getToofanAlerts,
  updateToofanAlertStatus,
} = require('../controllers/toofanAlertController');
const { protect, optionalAuth } = require('../middleware/authMiddleware');
const { upload } = require('../middleware/uploadMiddleware');

router.post('/', optionalAuth, upload.single('media'), createToofanAlert);
router.get('/', protect, getToofanAlerts);
router.patch('/:id/status', protect, updateToofanAlertStatus);

module.exports = router;
