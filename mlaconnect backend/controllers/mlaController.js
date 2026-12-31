const MlaOffice = require('../models/MlaOffice');
const MlaMessage = require('../models/MlaMessage');
const MlaProgramme = require('../models/MlaProgramme');

// @desc    Get MLA constituency office details
// @route   GET /api/mla/office
const getMlaOffice = async (req, res, next) => {
  try {
    let office = await MlaOffice.findOne();
    if (!office) {
      office = await MlaOffice.create({
        mlaName: 'Vikramaditya Deshpande',
        initials: 'VD',
        constituency: 'Central Constituency',
        ward: 'Ward 12',
        deskTitle: 'Public Grievance & Development Desk',
        helpline: '+91 20 2553 8410',
        email: 'mla.central@nagarseva.gov.in',
        address: 'Constituency Bhavan, 14 MG Road, Shivaji Nagar, Pune 411005',
        visitingHours: 'Mon – Sat • 10:00 AM – 2:00 PM & 4:00 PM – 6:30 PM',
        nextJanDarbar: 'Dec 16, 10:00 AM',
      });
    }

    res.json({
      success: true,
      office,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Send message / appointment request to MLA office
// @route   POST /api/mla/messages
const sendMlaMessage = async (req, res, next) => {
  try {
    const { topic = 'Appointment', subject, message, preferredVisitDate } = req.body;

    if (!subject || !message) {
      return res.status(400).json({
        success: false,
        message: 'Subject and message are required',
      });
    }

    const record = await MlaMessage.create({
      user: req.user._id,
      topic,
      subject: subject.trim(),
      message: message.trim(),
      preferredVisitDate: preferredVisitDate ? new Date(preferredVisitDate) : undefined,
    });

    res.status(201).json({
      success: true,
      message: `${topic} request sent to MLA office`,
      mlaMessage: record,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get logged-in citizen's MLA messages
// @route   GET /api/mla/messages
const getMyMlaMessages = async (req, res, next) => {
  try {
    const messages = await MlaMessage.find({ user: req.user._id }).sort({ createdAt: -1 });
    res.json({
      success: true,
      count: messages.length,
      messages,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get MLA programmes with optional category filter
// @route   GET /api/mla/programmes
const getMlaProgrammes = async (req, res, next) => {
  try {
    const { category } = req.query;
    const filter = {};

    if (category && category !== 'All') {
      filter.category = category;
    }

    const programmes = await MlaProgramme.find(filter).sort({ createdAt: -1 });
    const userId = req.user ? String(req.user._id) : null;

    const formatted = programmes.map((p) => {
      const obj = p.toObject();
      obj.participantCount = p.participants.length;
      obj.isParticipating = userId ? p.participants.some((id) => String(id) === userId) : false;
      return obj;
    });

    res.json({
      success: true,
      count: formatted.length,
      programmes: formatted,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Create a new MLA programme
// @route   POST /api/mla/programmes
const createMlaProgramme = async (req, res, next) => {
  try {
    const programme = await MlaProgramme.create(req.body);
    res.status(201).json({
      success: true,
      message: 'MLA programme created successfully',
      programme,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Toggle slot booking / registration for an MLA programme
// @route   POST /api/mla/programmes/:id/participate
const toggleProgrammeParticipation = async (req, res, next) => {
  try {
    const programme = await MlaProgramme.findById(req.params.id);
    if (!programme) {
      return res.status(404).json({ success: false, message: 'Programme not found' });
    }

    if (programme.actionType === 'progressOnly') {
      return res.status(400).json({
        success: false,
        message: 'This development work is progress-tracking only',
      });
    }

    const userId = String(req.user._id);
    const exists = programme.participants.some((id) => String(id) === userId);

    if (exists) {
      programme.participants = programme.participants.filter((id) => String(id) !== userId);
    } else {
      programme.participants.push(req.user._id);
    }

    await programme.save();

    const actionWord = programme.actionType === 'bookSlot' ? 'Slot booking' : 'Registration';
    res.json({
      success: true,
      isParticipating: !exists,
      participantCount: programme.participants.length,
      message: !exists
        ? `${actionWord} confirmed for ${programme.title}`
        : `${actionWord} cancelled for ${programme.title}`,
    });
  } catch (error) {
    next(error);
  }
};

const deleteMlaProgramme = async (req, res, next) => {
  try {
    const programme = await MlaProgramme.findByIdAndDelete(req.params.id);
    if (!programme) {
      return res.status(404).json({ success: false, message: 'Programme not found' });
    }
    res.json({ success: true, message: 'Programme deleted successfully' });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getMlaOffice,
  sendMlaMessage,
  getMyMlaMessages,
  getMlaProgrammes,
  createMlaProgramme,
  deleteMlaProgramme,
  toggleProgrammeParticipation,
};
