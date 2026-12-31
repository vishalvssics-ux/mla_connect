const express = require('express');
const router = express.Router();
const {
  getMlaOffice,
  sendMlaMessage,
  getMyMlaMessages,
  getMlaProgrammes,
  createMlaProgramme,
  deleteMlaProgramme,
  toggleProgrammeParticipation,
} = require('../controllers/mlaController');
const { protect, optionalAuth } = require('../middleware/authMiddleware');

router.get('/office', getMlaOffice);
router.get('/messages', protect, getMyMlaMessages);
router.post('/messages', protect, sendMlaMessage);
router.get('/programmes', optionalAuth, getMlaProgrammes);
router.post('/programmes', protect, createMlaProgramme);
router.delete('/programmes/:id', protect, deleteMlaProgramme);
router.post('/programmes/:id/participate', protect, toggleProgrammeParticipation);

module.exports = router;
