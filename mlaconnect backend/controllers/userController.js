const User = require('../models/User');
const Complaint = require('../models/Complaint');
const Announcement = require('../models/Announcement');
const Event = require('../models/Event');
const Scheme = require('../models/Scheme');
const SchemeApplication = require('../models/SchemeApplication');
const Notification = require('../models/Notification');

// @desc    Get logged-in citizen profile + stats
// @route   GET /api/users/profile
const getProfile = async (req, res, next) => {
  try {
    const userId = req.user._id;

    const [totalComplaints, resolvedComplaints, schemeApplicationsCount] = await Promise.all([
      Complaint.countDocuments({ user: userId }),
      Complaint.countDocuments({ user: userId, status: 'Resolved' }),
      SchemeApplication.countDocuments({ user: userId }),
    ]);

    res.json({
      success: true,
      user: req.user,
      stats: {
        complaints: totalComplaints,
        resolved: resolvedComplaints,
        schemes: schemeApplicationsCount,
      },
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update citizen profile, ward, and security toggles
// @route   PUT /api/users/profile
const updateProfile = async (req, res, next) => {
  try {
    const allowedFields = [
      'fullName',
      'mobile',
      'email',
      'ward',
      'language',
      'passkeyEnabled',
      'twoFactorSmsEnabled',
    ];

    const updates = {};
    for (const field of allowedFields) {
      if (req.body[field] !== undefined) {
        updates[field] =
          typeof req.body[field] === 'string' ? req.body[field].trim() : req.body[field];
      }
    }

    if (updates.email) {
      updates.email = updates.email.toLowerCase();
    }

    const updatedUser = await User.findByIdAndUpdate(req.user._id, updates, {
      new: true,
      runValidators: true,
    }).select('-password -civicPin');

    res.json({
      success: true,
      message: 'Profile changes saved successfully',
      user: updatedUser,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update password for logged-in user
// @route   PUT /api/users/password
const updatePassword = async (req, res, next) => {
  try {
    const { currentPassword, newPassword } = req.body;

    if (!currentPassword || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Both currentPassword and newPassword are required',
      });
    }

    if (newPassword.length < 8) {
      return res.status(400).json({
        success: false,
        message: 'New password must be at least 8 characters',
      });
    }

    const user = await User.findById(req.user._id).select('+password');
    const isMatch = await user.matchPassword(currentPassword);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Current password is incorrect',
      });
    }

    user.password = newPassword;
    await user.save();

    res.json({
      success: true,
      message: 'Password updated successfully',
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get aggregated Home Dashboard payload
// @route   GET /api/users/dashboard
const getDashboardSummary = async (req, res, next) => {
  try {
    const userId = req.user ? req.user._id : null;

    const complaintFilter = userId ? { user: userId } : {};

    const [
      activeComplaintsCount,
      inProgressCount,
      openSchemesCount,
      openScholarshipsCount,
      unreadNotificationsCount,
      latestAnnouncements,
      recentComplaints,
      upcomingEvents,
      featuredScholarships,
    ] = await Promise.all([
      Complaint.countDocuments({ ...complaintFilter, status: { $in: ['Open', 'In Progress'] } }),
      Complaint.countDocuments({ ...complaintFilter, status: 'In Progress' }),
      Scheme.countDocuments({ status: 'Open' }),
      Scheme.countDocuments({ kind: 'scholarship', status: 'Open' }),
      Notification.countDocuments({
        ...(userId ? { $or: [{ user: userId }, { user: null }] } : { user: null }),
        isUnread: true,
      }),
      Announcement.find({ isActive: true }).sort({ isPriority: -1, createdAt: -1 }).limit(3),
      Complaint.find(complaintFilter).sort({ createdAt: -1 }).limit(3),
      Event.find().sort({ eventDate: 1 }).limit(2),
      Scheme.find({ kind: 'scholarship', status: 'Open' }).sort({ createdAt: -1 }).limit(2),
    ]);

    res.json({
      success: true,
      user: req.user || null,
      stats: {
        activeComplaints: activeComplaintsCount,
        inProgressComplaints: inProgressCount,
        openSchemes: openSchemesCount,
        openScholarships: openScholarshipsCount,
        unreadNotifications: unreadNotificationsCount,
      },
      announcements: latestAnnouncements,
      recentComplaints,
      upcomingEvents,
      featuredScholarships,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getProfile,
  updateProfile,
  updatePassword,
  getDashboardSummary,
};
