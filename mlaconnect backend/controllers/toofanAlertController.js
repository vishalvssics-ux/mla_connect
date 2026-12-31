const ToofanAlert = require('../models/ToofanAlert');

// @desc    Submit a confidential Toofan anti-drug alert
// @route   POST /api/toofan-alerts
const createToofanAlert = async (req, res, next) => {
  try {
    const {
      activityType,
      locality,
      timeObserved,
      observation,
      isAnonymous = true,
    } = req.body;

    if (!activityType || !locality || !timeObserved || !observation) {
      return res.status(400).json({
        success: false,
        message: 'activityType, locality, timeObserved, and observation are required',
      });
    }

    const anonymousFlag =
      typeof isAnonymous === 'string' ? isAnonymous.toLowerCase() === 'true' : Boolean(isAnonymous);

    const media = req.file
      ? {
          filename: req.file.originalname,
          url: `/uploads/toofan/${req.file.filename}`,
        }
      : undefined;

    const alert = await ToofanAlert.create({
      activityType,
      locality: locality.trim(),
      timeObserved: timeObserved.trim(),
      observation: observation.trim(),
      media,
      isAnonymous: anonymousFlag,
      reporter: !anonymousFlag && req.user ? req.user._id : null,
    });

    res.status(201).json({
      success: true,
      message: `Confidential ${activityType.toLowerCase()} alert sent ${
        anonymousFlag ? 'anonymously' : 'with profile details'
      }`,
      alert: {
        id: alert._id,
        alertId: alert.alertId,
        activityType: alert.activityType,
        locality: alert.locality,
        isAnonymous: alert.isAnonymous,
        status: alert.status,
        createdAt: alert.createdAt,
      },
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get Toofan alerts (own non-anonymous alerts for citizens, all for MLA/admin)
// @route   GET /api/toofan-alerts
const getToofanAlerts = async (req, res, next) => {
  try {
    const filter =
      req.query.all === 'true' ||
      req.user.role === 'admin' ||
      req.user.role === 'mla'
        ? {}
        : { reporter: req.user._id };

    const alerts = await ToofanAlert.find(filter)
      .populate('reporter', 'fullName citizenId mobile ward')
      .sort({ createdAt: -1 });

    res.json({
      success: true,
      count: alerts.length,
      alerts,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update Toofan alert status
// @route   PATCH /api/toofan-alerts/:id/status
const updateToofanAlertStatus = async (req, res, next) => {
  try {
    const { status } = req.body;
    const alert = await ToofanAlert.findByIdAndUpdate(
      req.params.id,
      { status },
      { new: true, runValidators: true }
    );

    if (!alert) {
      return res.status(404).json({ success: false, message: 'Toofan alert not found' });
    }

    res.json({
      success: true,
      message: 'Toofan alert status updated',
      alert,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createToofanAlert,
  getToofanAlerts,
  updateToofanAlertStatus,
};
