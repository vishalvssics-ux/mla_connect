const express = require('express');
const router = express.Router();
const {
  getSchemes,
  getScholarships,
  getSchemeById,
  createScheme,
  deleteScheme,
  applyForScheme,
  toggleSaveScheme,
  getMyApplications,
} = require('../controllers/schemeController');
const { protect, optionalAuth } = require('../middleware/authMiddleware');
const { upload } = require('../middleware/uploadMiddleware');

router.get('/', optionalAuth, getSchemes);
router.get('/scholarships', optionalAuth, getScholarships);
router.get('/applications/me', protect, getMyApplications);
router.get('/:id', optionalAuth, getSchemeById);
router.post('/', protect, createScheme);
router.delete('/:id', protect, deleteScheme);
router.post('/:id/apply', protect, upload.array('documents', 5), applyForScheme);
router.post('/:id/save', protect, toggleSaveScheme);

module.exports = router;
