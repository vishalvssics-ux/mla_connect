const express = require('express');
const router = express.Router();
const {
  getEmergencyContacts,
  createEmergencyContact,
} = require('../controllers/emergencyContactController');
const { protect } = require('../middleware/authMiddleware');

router.get('/', getEmergencyContacts);
router.post('/', protect, createEmergencyContact);

module.exports = router;
