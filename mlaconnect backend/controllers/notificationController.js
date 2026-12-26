const Notification = require('../models/Notification');

// @desc    Get notifications for user + broadcast ward notices
// @route   GET /api/notifications
const getNotifications = async (req, res, next) => {
  try {
    const { filter = 'all' } = req.query;
    const query = req.user
      ? { $or: [{ user: req.user._id }, { user: null }] }
      : { user: null };

    if (filter === 'unread') {
      query.isUnread = true;
    } else if (filter === 'complaints') {
      query.isComplaint = true;
    }

    const notifications = await Notification.find(query).sort({ createdAt: -1 });
    const unreadCount = notifications.filter((n) => n.isUnread).length;

    res.json({
      success: true,
      count: notifications.length,
      unreadCount,
      notifications,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Mark a single notification as read
// @route   PATCH /api/notifications/:id/read
const markAsRead = async (req, res, next) => {
  try {
    const notification = await Notification.findByIdAndUpdate(
      req.params.id,
      { isUnread: false },
      { new: true }
    );

    if (!notification) {
      return res.status(404).json({ success: false, message: 'Notification not found' });
    }

    res.json({
      success: true,
      message: 'Notification marked as read',
      notification,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Mark all notifications as read
// @route   PATCH /api/notifications/read-all
const markAllAsRead = async (req, res, next) => {
  try {
    const query = req.user
      ? { $or: [{ user: req.user._id }, { user: null }], isUnread: true }
      : { user: null, isUnread: true };

    const result = await Notification.updateMany(query, { isUnread: false });

    res.json({
      success: true,
      message: 'All notifications marked as read',
      updatedCount: result.modifiedCount,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Create a notification
// @route   POST /api/notifications
const createNotification = async (req, res, next) => {
  try {
    const notification = await Notification.create(req.body);
    res.status(201).json({
      success: true,
      notification,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getNotifications,
  markAsRead,
  markAllAsRead,
  createNotification,
};
