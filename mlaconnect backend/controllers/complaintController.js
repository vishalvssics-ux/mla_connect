const mongoose = require('mongoose');
const Complaint = require('../models/Complaint');
const Notification = require('../models/Notification');

// @desc    Register a new text or voice complaint
// @route   POST /api/complaints
const createComplaint = async (req, res, next) => {
  try {
    const {
      type = 'text',
      category,
      title,
      description,
      location,
      ward,
      priority = 'Medium',
      language = 'English',
      durationSeconds = 0,
      transcript = '',
    } = req.body;

    const complaintTitle =
      title ||
      (type === 'voice' ? `Voice Complaint (${category || 'Ward Issue'})` : '');
    const complaintDescription =
      description || (type === 'voice' ? transcript || 'Recorded voice grievance' : '');
    const complaintLocation = location || req.user.ward || 'Ward 12 — Shivaji Nagar';

    if (!complaintTitle || !complaintDescription) {
      return res.status(400).json({
        success: false,
        message: 'Title and description (or voice transcript) are required',
      });
    }

    const photos = [];
    if (req.files && req.files.photos) {
      for (const file of req.files.photos.slice(0, 5)) {
        photos.push({
          filename: file.originalname,
          url: `/uploads/complaints/${file.filename}`,
        });
      }
    }

    let audioUrl = '';
    if (req.files && req.files.audio && req.files.audio[0]) {
      audioUrl = `/uploads/voice/${req.files.audio[0].filename}`;
    }

    const complaint = new Complaint({
      user: req.user._id,
      type,
      category: category || 'Other',
      title: complaintTitle,
      description: complaintDescription,
      location: complaintLocation,
      ward: ward || req.user.ward || 'Ward 12 — Shivaji Nagar',
      priority,
      status: 'Open',
      photos,
      voiceRecording:
        type === 'voice'
          ? {
              audioUrl,
              durationSeconds: Number(durationSeconds) || 0,
              language,
              transcript: transcript || complaintDescription,
            }
          : undefined,
    });

    await complaint.save();

    complaint.timeline = [
      {
        title: 'Complaint registered',
        subtitle: `Ticket ${complaint.ticketId} issued`,
        state: 'completed',
      },
      {
        title: 'Ward inspection & assignment',
        subtitle: 'Awaiting ward officer assignment',
        state: 'active',
      },
      {
        title: 'Resolution & citizen confirmation',
        subtitle: 'Pending',
        state: 'pending',
      },
    ];
    await complaint.save();

    await Notification.create({
      user: req.user._id,
      tag: complaint.ticketId,
      title: 'Complaint registered',
      body: `Your grievance "${complaint.title}" has been logged with ticket ${complaint.ticketId}.`,
      icon: 'assignment',
      isComplaint: true,
      relatedId: complaint.ticketId,
      ward: complaint.ward,
    });

    res.status(201).json({
      success: true,
      message: `Complaint registered successfully: ${complaint.ticketId}`,
      complaint,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get complaints with optional status, category, and search filters
// @route   GET /api/complaints
const getComplaints = async (req, res, next) => {
  try {
    const { status, category, search, mine } = req.query;
    const filter = {};

    if (mine === 'true' && req.user) {
      filter.user = req.user._id;
    }

    if (status && status !== 'All') {
      filter.status = status;
    }

    if (category && category !== 'All') {
      filter.category = category;
    }

    if (search && search.trim()) {
      const regex = new RegExp(search.trim(), 'i');
      filter.$or = [
        { ticketId: regex },
        { title: regex },
        { description: regex },
        { location: regex },
        { 'assignedOfficer.department': regex },
      ];
    }

    const complaints = await Complaint.find(filter)
      .populate('user', 'fullName citizenId ward mobile')
      .sort({ createdAt: -1 });

    res.json({
      success: true,
      count: complaints.length,
      complaints,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get single complaint by MongoDB ID or ticketId
// @route   GET /api/complaints/:id
const getComplaintById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const query = mongoose.Types.ObjectId.isValid(id)
      ? { _id: id }
      : { ticketId: id.startsWith('#') ? id : `#${id}` };

    const complaint = await Complaint.findOne(query).populate(
      'user',
      'fullName citizenId ward mobile email'
    );

    if (!complaint) {
      return res.status(404).json({ success: false, message: 'Complaint not found' });
    }

    res.json({
      success: true,
      complaint,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Add a citizen follow-up note to complaint timeline
// @route   POST /api/complaints/:id/follow-up
const addFollowUpNote = async (req, res, next) => {
  try {
    const { note } = req.body;
    if (!note || !note.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Follow-up note text is required',
      });
    }

    const complaint = await Complaint.findById(req.params.id);
    if (!complaint) {
      return res.status(404).json({ success: false, message: 'Complaint not found' });
    }

    const pendingIndex = complaint.timeline.findIndex((s) => s.state === 'pending');
    const step = {
      title: 'Citizen follow-up note added',
      subtitle: `"${note.trim()}"`,
      state: 'completed',
      createdAt: new Date(),
    };

    if (pendingIndex !== -1) {
      complaint.timeline.splice(pendingIndex, 0, step);
    } else {
      complaint.timeline.push(step);
    }

    await complaint.save();

    res.json({
      success: true,
      message: 'Follow-up note added to complaint timeline',
      complaint,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Escalate complaint to Ward Officer
// @route   PATCH /api/complaints/:id/escalate
const escalateComplaint = async (req, res, next) => {
  try {
    const complaint = await Complaint.findById(req.params.id);
    if (!complaint) {
      return res.status(404).json({ success: false, message: 'Complaint not found' });
    }

    if (complaint.escalated) {
      return res.status(400).json({
        success: false,
        message: 'Complaint has already been escalated',
      });
    }

    complaint.escalated = true;
    complaint.escalatedAt = new Date();
    complaint.escalatedTo = req.body.escalatedTo || 'Ward Officer';

    complaint.timeline.push({
      title: `Escalated to ${complaint.escalatedTo}`,
      subtitle: 'Citizen requested priority escalation',
      state: 'active',
      createdAt: new Date(),
    });

    await complaint.save();

    await Notification.create({
      user: complaint.user,
      tag: complaint.ticketId,
      title: 'Complaint escalated',
      body: `Ticket ${complaint.ticketId} has been escalated to ${complaint.escalatedTo}.`,
      icon: 'priority_high',
      isComplaint: true,
      relatedId: complaint.ticketId,
      ward: complaint.ward,
    });

    res.json({
      success: true,
      message: `Ticket ${complaint.ticketId} escalated to ${complaint.escalatedTo}`,
      complaint,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update complaint status or officer assignment
// @route   PATCH /api/complaints/:id/status
const updateComplaintStatus = async (req, res, next) => {
  try {
    const { status, assignedOfficer, stepTitle, stepSubtitle } = req.body;
    const complaint = await Complaint.findById(req.params.id);

    if (!complaint) {
      return res.status(404).json({ success: false, message: 'Complaint not found' });
    }

    if (status) complaint.status = status;
    if (assignedOfficer) {
      complaint.assignedOfficer = {
        ...complaint.assignedOfficer.toObject(),
        ...assignedOfficer,
      };
    }

    if (stepTitle) {
      complaint.timeline.push({
        title: stepTitle,
        subtitle: stepSubtitle || '',
        state: status === 'Resolved' ? 'completed' : 'active',
        createdAt: new Date(),
      });
    }

    await complaint.save();

    await Notification.create({
      user: complaint.user,
      tag: complaint.ticketId,
      title: `Complaint status: ${complaint.status}`,
      body: stepSubtitle || `Ticket ${complaint.ticketId} updated to ${complaint.status}.`,
      icon: status === 'Resolved' ? 'check_circle' : 'update',
      isComplaint: true,
      relatedId: complaint.ticketId,
      ward: complaint.ward,
    });

    res.json({
      success: true,
      message: 'Complaint updated successfully',
      complaint,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createComplaint,
  getComplaints,
  getComplaintById,
  addFollowUpNote,
  escalateComplaint,
  updateComplaintStatus,
};
