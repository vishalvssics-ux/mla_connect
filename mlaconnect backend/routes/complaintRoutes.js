const express = require('express');
const router = express.Router();
const {
  createComplaint,
  getComplaints,
  getComplaintById,
  addFollowUpNote,
  escalateComplaint,
  updateComplaintStatus,
} = require('../controllers/complaintController');
const { protect, optionalAuth } = require('../middleware/authMiddleware');
const { upload } = require('../middleware/uploadMiddleware');

const complaintUpload = upload.fields([
  { name: 'photos', maxCount: 5 },
  { name: 'audio', maxCount: 1 },
]);

router.get('/', optionalAuth, getComplaints);
router.post('/', protect, complaintUpload, createComplaint);
router.get('/:id', optionalAuth, getComplaintById);
router.post('/:id/follow-up', protect, addFollowUpNote);
router.patch('/:id/escalate', protect, escalateComplaint);
router.patch('/:id/status', protect, updateComplaintStatus);

module.exports = router;
