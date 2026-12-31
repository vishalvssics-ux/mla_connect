const Event = require('../models/Event');

// @desc    Get upcoming events with optional category or date filters
// @route   GET /api/events
const getEvents = async (req, res, next) => {
  try {
    const { category, month, year } = req.query;
    const filter = {};

    if (category && category !== 'All') {
      filter.category = category;
    }

    if (month && year) {
      const m = Number(month) - 1;
      const y = Number(year);
      filter.eventDate = {
        $gte: new Date(y, m, 1),
        $lt: new Date(y, m + 1, 1),
      };
    }

    const events = await Event.find(filter).sort({ eventDate: 1 });
    const userId = req.user ? String(req.user._id) : null;

    const formatted = events.map((evt) => {
      const obj = evt.toObject();
      obj.rsvpCount = evt.rsvps.length;
      obj.isRsvped = userId ? evt.rsvps.some((id) => String(id) === userId) : false;
      obj.isReminded = userId ? evt.reminders.some((id) => String(id) === userId) : false;
      return obj;
    });

    res.json({
      success: true,
      count: formatted.length,
      events: formatted,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get calendar view of events grouped by day of month
// @route   GET /api/events/calendar
const getEventCalendar = async (req, res, next) => {
  try {
    const year = Number(req.query.year) || 2026;
    const month = Number(req.query.month) || 12;

    const events = await Event.find({
      eventDate: {
        $gte: new Date(year, month - 1, 1),
        $lt: new Date(year, month, 1),
      },
    }).sort({ eventDate: 1 });

    const highlightedDays = [];
    const eventsByDay = {};

    for (const evt of events) {
      const day = evt.eventDate.getUTCDate();
      if (!highlightedDays.includes(day)) highlightedDays.push(day);
      if (!eventsByDay[day]) eventsByDay[day] = [];
      eventsByDay[day].push(evt);
    }

    res.json({
      success: true,
      year,
      month,
      highlightedDays,
      eventsByDay,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get single event details
// @route   GET /api/events/:id
const getEventById = async (req, res, next) => {
  try {
    const event = await Event.findById(req.params.id);
    if (!event) {
      return res.status(404).json({ success: false, message: 'Event not found' });
    }

    const userId = req.user ? String(req.user._id) : null;
    const obj = event.toObject();
    obj.rsvpCount = event.rsvps.length;
    obj.isRsvped = userId ? event.rsvps.some((id) => String(id) === userId) : false;
    obj.isReminded = userId ? event.reminders.some((id) => String(id) === userId) : false;

    res.json({ success: true, event: obj });
  } catch (error) {
    next(error);
  }
};

// @desc    Create a new civic event
// @route   POST /api/events
const createEvent = async (req, res, next) => {
  try {
    const event = await Event.create(req.body);
    res.status(201).json({
      success: true,
      message: 'Civic event created successfully',
      event,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Toggle RSVP for an event
// @route   POST /api/events/:id/rsvp
const toggleRsvp = async (req, res, next) => {
  try {
    const event = await Event.findById(req.params.id);
    if (!event) {
      return res.status(404).json({ success: false, message: 'Event not found' });
    }

    const userId = String(req.user._id);
    const exists = event.rsvps.some((id) => String(id) === userId);

    if (exists) {
      event.rsvps = event.rsvps.filter((id) => String(id) !== userId);
    } else {
      event.rsvps.push(req.user._id);
    }

    await event.save();

    res.json({
      success: true,
      isRsvped: !exists,
      rsvpCount: event.rsvps.length,
      message: !exists
        ? `RSVP confirmed for ${event.title}`
        : `RSVP cancelled for ${event.title}`,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Toggle reminder for an event
// @route   POST /api/events/:id/reminder
const toggleReminder = async (req, res, next) => {
  try {
    const event = await Event.findById(req.params.id);
    if (!event) {
      return res.status(404).json({ success: false, message: 'Event not found' });
    }

    const userId = String(req.user._id);
    const exists = event.reminders.some((id) => String(id) === userId);

    if (exists) {
      event.reminders = event.reminders.filter((id) => String(id) !== userId);
    } else {
      event.reminders.push(req.user._id);
    }

    await event.save();

    res.json({
      success: true,
      isReminded: !exists,
      message: !exists
        ? `Reminder set for ${event.title}`
        : `Reminder cleared for ${event.title}`,
    });
  } catch (error) {
    next(error);
  }
};

const deleteEvent = async (req, res, next) => {
  try {
    const event = await Event.findByIdAndDelete(req.params.id);
    if (!event) {
      return res.status(404).json({ success: false, message: 'Event not found' });
    }
    res.json({ success: true, message: 'Event deleted successfully' });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getEvents,
  getEventCalendar,
  getEventById,
  createEvent,
  deleteEvent,
  toggleRsvp,
  toggleReminder,
};
