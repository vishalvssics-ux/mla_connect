require('dotenv').config();
const path = require('path');
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');

const connectDB = require('./config/db');
const { notFound, errorHandler } = require('./middleware/errorMiddleware');

const authRoutes = require('./routes/authRoutes');
const userRoutes = require('./routes/userRoutes');
const complaintRoutes = require('./routes/complaintRoutes');
const announcementRoutes = require('./routes/announcementRoutes');
const eventRoutes = require('./routes/eventRoutes');
const schemeRoutes = require('./routes/schemeRoutes');
const mlaRoutes = require('./routes/mlaRoutes');
const toofanAlertRoutes = require('./routes/toofanAlertRoutes');
const emergencyContactRoutes = require('./routes/emergencyContactRoutes');
const notificationRoutes = require('./routes/notificationRoutes');

const app = express();

// Core Middleware
app.use(helmet({ crossOriginResourcePolicy: false }));
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

if (process.env.NODE_ENV !== 'test') {
  app.use(morgan('dev'));
}

// Static uploads folder (complaint photos, voice clips, documents, toofan media)
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Main Root & Health Endpoints
app.get('/', (req, res) => {
  res.json({
    success: true,
    service: 'NagarSeva / MLA Connect Backend API',
    version: '1.0.0',
    status: 'running',
    endpoints: {
      health: '/api/health',
      auth: '/api/auth',
      users: '/api/users',
      complaints: '/api/complaints',
      announcements: '/api/announcements',
      events: '/api/events',
      schemes: '/api/schemes',
      mla: '/api/mla',
      toofanAlerts: '/api/toofan-alerts',
      emergencyContacts: '/api/emergency-contacts',
      notifications: '/api/notifications',
    },
  });
});

app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    status: 'ok',
    timestamp: new Date().toISOString(),
  });
});

// Mount API Routes
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/complaints', complaintRoutes);
app.use('/api/announcements', announcementRoutes);
app.use('/api/events', eventRoutes);
app.use('/api/schemes', schemeRoutes);
app.use('/api/mla', mlaRoutes);
app.use('/api/toofan-alerts', toofanAlertRoutes);
app.use('/api/emergency-contacts', emergencyContactRoutes);
app.use('/api/notifications', notificationRoutes);

// Error Handling Middleware
app.use(notFound);
app.use(errorHandler);

const PORT = process.env.PORT || 5000;

const startServer = async () => {
  await connectDB();
  app.listen(PORT, () => {
    console.log(`MLA Connect backend server running on http://localhost:${PORT}`);
  });
};

if (require.main === module) {
  startServer();
}

module.exports = app;
