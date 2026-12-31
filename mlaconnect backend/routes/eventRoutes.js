const express = require('express');
const router = express.Router();
const {
  getEvents,
  getEventCalendar,
  getEventById,
  createEvent,
  deleteEvent,
  toggleRsvp,
  toggleReminder,
} = require('../controllers/eventController');
const { protect, optionalAuth } = require('../middleware/authMiddleware');

router.get('/', optionalAuth, getEvents);
router.get('/calendar', optionalAuth, getEventCalendar);
router.get('/:id', optionalAuth, getEventById);
router.post('/', protect, createEvent);
router.delete('/:id', protect, deleteEvent);
router.post('/:id/rsvp', protect, toggleRsvp);
router.post('/:id/reminder', protect, toggleReminder);

module.exports = router;
