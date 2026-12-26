const EmergencyContact = require('../models/EmergencyContact');

// @desc    Get all emergency helplines & SOS contact
// @route   GET /api/emergency-contacts
const getEmergencyContacts = async (req, res, next) => {
  try {
    const contacts = await EmergencyContact.find().sort({ isSos: -1, priorityOrder: 1 });
    res.json({
      success: true,
      count: contacts.length,
      sos: contacts.find((c) => c.isSos) || null,
      helplines: contacts.filter((c) => !c.isSos),
      contacts,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Add a new emergency helpline
// @route   POST /api/emergency-contacts
const createEmergencyContact = async (req, res, next) => {
  try {
    const contact = await EmergencyContact.create(req.body);
    res.status(201).json({
      success: true,
      message: 'Emergency contact created',
      contact,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getEmergencyContacts,
  createEmergencyContact,
};
