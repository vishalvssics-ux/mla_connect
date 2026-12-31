const Scheme = require('../models/Scheme');
const SchemeApplication = require('../models/SchemeApplication');

// @desc    Get welfare schemes and/or scholarships with search and category filters
// @route   GET /api/schemes
const getSchemes = async (req, res, next) => {
  try {
    const { kind, category, search, status } = req.query;
    const filter = {};

    if (kind && ['scheme', 'scholarship'].includes(kind)) {
      filter.kind = kind;
    }

    if (category && category !== 'All') {
      filter.category = category;
    }

    if (status && status !== 'All') {
      filter.status = status;
    }

    if (search && search.trim()) {
      const regex = new RegExp(search.trim(), 'i');
      filter.$or = [
        { title: regex },
        { description: regex },
        { department: regex },
        { badgeLabel: regex },
        { benefitAmount: regex },
      ];
    }

    const schemes = await Scheme.find(filter).sort({ createdAt: -1 });
    const userId = req.user ? String(req.user._id) : null;

    const formatted = schemes.map((s) => {
      const obj = s.toObject();
      obj.isSaved = userId ? s.savedBy.some((id) => String(id) === userId) : false;
      return obj;
    });

    res.json({
      success: true,
      count: formatted.length,
      schemes: formatted,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get scholarships only
// @route   GET /api/schemes/scholarships
const getScholarships = async (req, res, next) => {
  req.query.kind = 'scholarship';
  return getSchemes(req, res, next);
};

// @desc    Get single scheme or scholarship details
// @route   GET /api/schemes/:id
const getSchemeById = async (req, res, next) => {
  try {
    const scheme = await Scheme.findById(req.params.id);
    if (!scheme) {
      return res.status(404).json({ success: false, message: 'Scheme not found' });
    }

    const userId = req.user ? String(req.user._id) : null;
    const obj = scheme.toObject();
    obj.isSaved = userId ? scheme.savedBy.some((id) => String(id) === userId) : false;

    if (userId) {
      const existingApp = await SchemeApplication.findOne({
        user: req.user._id,
        scheme: scheme._id,
      });
      obj.hasApplied = Boolean(existingApp);
      obj.applicationStatus = existingApp ? existingApp.status : null;
    }

    res.json({ success: true, scheme: obj });
  } catch (error) {
    next(error);
  }
};

// @desc    Create a new scheme or scholarship
// @route   POST /api/schemes
const createScheme = async (req, res, next) => {
  try {
    const scheme = await Scheme.create(req.body);
    res.status(201).json({
      success: true,
      message: 'Scheme created successfully',
      scheme,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Apply for a scheme or scholarship
// @route   POST /api/schemes/:id/apply
const applyForScheme = async (req, res, next) => {
  try {
    const scheme = await Scheme.findById(req.params.id);
    if (!scheme) {
      return res.status(404).json({ success: false, message: 'Scheme not found' });
    }

    const existing = await SchemeApplication.findOne({
      user: req.user._id,
      scheme: scheme._id,
    });

    if (existing) {
      return res.status(409).json({
        success: false,
        message: `You have already applied for ${scheme.title}`,
        application: existing,
      });
    }

    const documents = [];
    if (req.files && Array.isArray(req.files)) {
      for (const file of req.files) {
        documents.push({
          label: file.originalname,
          filename: file.filename,
          url: `/uploads/documents/${file.filename}`,
        });
      }
    }

    const application = await SchemeApplication.create({
      user: req.user._id,
      scheme: scheme._id,
      documents,
      remarks: req.body.remarks || '',
      status: 'Submitted',
    });

    res.status(201).json({
      success: true,
      message: `Application submitted for ${scheme.title}`,
      application,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Save / unsave a scheme or scholarship for later
// @route   POST /api/schemes/:id/save
const toggleSaveScheme = async (req, res, next) => {
  try {
    const scheme = await Scheme.findById(req.params.id);
    if (!scheme) {
      return res.status(404).json({ success: false, message: 'Scheme not found' });
    }

    const userId = String(req.user._id);
    const exists = scheme.savedBy.some((id) => String(id) === userId);

    if (exists) {
      scheme.savedBy = scheme.savedBy.filter((id) => String(id) !== userId);
    } else {
      scheme.savedBy.push(req.user._id);
    }

    await scheme.save();

    res.json({
      success: true,
      isSaved: !exists,
      message: !exists
        ? `Saved ${scheme.title} for later`
        : `Removed ${scheme.title} from saved list`,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get logged-in citizen's scheme & scholarship applications
// @route   GET /api/schemes/applications/me
const getMyApplications = async (req, res, next) => {
  try {
    const applications = await SchemeApplication.find({ user: req.user._id })
      .populate('scheme')
      .sort({ createdAt: -1 });

    res.json({
      success: true,
      count: applications.length,
      applications,
    });
  } catch (error) {
    next(error);
  }
};

const deleteScheme = async (req, res, next) => {
  try {
    const scheme = await Scheme.findByIdAndDelete(req.params.id);
    if (!scheme) {
      return res.status(404).json({ success: false, message: 'Scheme not found' });
    }
    res.json({ success: true, message: 'Scheme deleted successfully' });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getSchemes,
  getScholarships,
  getSchemeById,
  createScheme,
  deleteScheme,
  applyForScheme,
  toggleSaveScheme,
  getMyApplications,
};
