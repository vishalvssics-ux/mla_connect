require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('./config/db');

const User = require('./models/User');
const Complaint = require('./models/Complaint');
const Announcement = require('./models/Announcement');
const Event = require('./models/Event');
const Scheme = require('./models/Scheme');
const MlaOffice = require('./models/MlaOffice');
const MlaProgramme = require('./models/MlaProgramme');
const EmergencyContact = require('./models/EmergencyContact');
const Notification = require('./models/Notification');

const seedDatabase = async () => {
  try {
    await connectDB();

    await Promise.all([
      User.deleteMany({}),
      Complaint.deleteMany({}),
      Announcement.deleteMany({}),
      Event.deleteMany({}),
      Scheme.deleteMany({}),
      MlaOffice.deleteMany({}),
      MlaProgramme.deleteMany({}),
      EmergencyContact.deleteMany({}),
      Notification.deleteMany({}),
    ]);

    const demoUser = await User.create({
      citizenId: 'NS-20491',
      fullName: 'Ananya Deshmukh',
      mobile: '+91 98201 44120',
      email: 'ananya@ward12.in',
      password: 'Password123',
      ward: 'Ward 12 — Shivaji Nagar',
      mobileVerified: true,
      emailVerified: true,
      passkeyEnabled: true,
      twoFactorSmsEnabled: true,
      civicPin: '1234',
    });

    await Complaint.insertMany([
      {
        ticketId: '#GRV-4821',
        user: demoUser._id,
        type: 'text',
        category: 'Streetlights',
        title: 'Streetlight outage near MG Road',
        description:
          'Three LED streetlight poles have been unlit since Monday evening, creating low visibility near the pedestrian crossing outside Central Market.',
        location: 'MG Road, opposite Central Market Gate, Ward 12',
        ward: 'Ward 12 — Shivaji Nagar',
        priority: 'High',
        status: 'In Progress',
        photos: [{ filename: 'mg-road-pole-01.jpg', url: '/uploads/complaints/mg-road-pole-01.jpg' }],
        assignedOfficer: {
          name: 'Rajesh Kulkarni',
          designation: 'Junior Engineer (Electrical)',
          department: 'Ward Electrical Team',
        },
        timeline: [
          {
            title: 'Complaint registered',
            subtitle: 'Dec 07, 6:45 PM • Ticket #GRV-4821 issued',
            state: 'completed',
          },
          {
            title: 'Assigned to Ward Electrical Team',
            subtitle: 'Dec 08, 9:15 AM • Routed to Rajesh Kulkarni',
            state: 'completed',
          },
          {
            title: 'Field inspection & relay check',
            subtitle:
              'Dec 09, 2:30 PM • Faulty feeder relay identified; replacement scheduled tonight.',
            state: 'active',
          },
          {
            title: 'Resolution & citizen confirmation',
            subtitle: 'Pending',
            state: 'pending',
          },
        ],
      },
      {
        ticketId: '#GRV-4815',
        user: demoUser._id,
        type: 'text',
        category: 'Road and Transportation',
        title: 'Pothole repair near Shivaji Park',
        description: 'Deep waterlogged pothole at the school crossing causing slow traffic.',
        location: 'Shivaji Park School Crossing, Ward 12',
        ward: 'Ward 12 — Shivaji Nagar',
        priority: 'Medium',
        status: 'Open',
        assignedOfficer: {
          name: 'Awaiting inspection',
          designation: 'Ward Roads Inspector',
          department: 'Public Works Dept',
        },
        timeline: [
          {
            title: 'Complaint registered',
            subtitle: 'Dec 08 • Ticket #GRV-4815 issued',
            state: 'completed',
          },
          {
            title: 'Awaiting inspection',
            subtitle: 'Queued for field visit',
            state: 'active',
          },
        ],
      },
      {
        ticketId: '#GRV-4790',
        user: demoUser._id,
        type: 'text',
        category: 'Drainage',
        title: 'Storm drain cleaning — Gandhi Chowk',
        description: 'Silt cleared and drain cover replaced along the east footpath.',
        location: 'Gandhi Chowk East Footpath, Ward 12',
        ward: 'Ward 12 — Shivaji Nagar',
        priority: 'Medium',
        status: 'Resolved',
        assignedOfficer: {
          name: 'Sanitation Team',
          designation: 'Sanitation Inspector',
          department: 'Sanitation Dept',
        },
        timeline: [
          {
            title: 'Complaint registered',
            subtitle: 'Dec 03 • Ticket #GRV-4790 issued',
            state: 'completed',
          },
          {
            title: 'Resolved by Sanitation Dept',
            subtitle: 'Dec 06 • Silt cleared and cover replaced',
            state: 'completed',
          },
        ],
      },
      {
        ticketId: '#GRV-4762',
        user: demoUser._id,
        type: 'text',
        category: 'Waste Management',
        title: 'Irregular waste collection — Lane 4',
        description: 'Morning collection van route restored to 7:30 AM daily schedule.',
        location: 'Lane 4, Shivaji Nagar, Ward 12',
        ward: 'Ward 12 — Shivaji Nagar',
        priority: 'Low',
        status: 'Resolved',
        assignedOfficer: {
          name: 'SWM Supervisor',
          designation: 'Route Coordinator',
          department: 'Solid Waste Mgmt',
        },
        timeline: [
          {
            title: 'Complaint registered',
            subtitle: 'Nov 30 • Ticket #GRV-4762 issued',
            state: 'completed',
          },
          {
            title: 'Resolved by Solid Waste Mgmt',
            subtitle: 'Dec 02 • Daily 7:30 AM schedule restored',
            state: 'completed',
          },
        ],
      },
    ]);

    await Announcement.insertMany([
      {
        badgeLabel: 'Priority • Utilities',
        title: 'Water supply maintenance — Ward 12',
        description:
          'Pipeline pressure testing scheduled Thursday, 6:00 AM – 10:00 AM across Shivaji Nagar. Please store drinking water in advance.',
        issuedBy: 'Issued by Municipal Water Works',
        category: 'Utilities',
        isPriority: true,
      },
      {
        badgeLabel: 'Traffic & Roads',
        title: 'Night traffic diversion on MG Road',
        description:
          'Metro pillar inspection between 11:00 PM and 5:00 AM tonight. Vehicles will be routed via Station Road bypass.',
        issuedBy: 'Issued by City Traffic Engineering',
        category: 'Traffic',
      },
      {
        badgeLabel: 'Public Health',
        title: 'Door-to-door dengue awareness drive',
        description:
          'Sanitation and health teams will inspect overhead tanks in Shivaji Nagar and Gandhi Chowk this Saturday from 8:00 AM.',
        issuedBy: 'Issued by Ward Health Office',
        category: 'Health',
      },
      {
        badgeLabel: 'Revenue & Tax',
        title: 'Property tax early-bird rebate',
        description:
          'Pay FY 2026–27 municipal property tax online before December 31 to receive an automatic 5% early-payment rebate.',
        issuedBy: 'Issued by Municipal Revenue Dept',
        category: 'Revenue & Tax',
      },
    ]);

    await Event.insertMany([
      {
        title: 'Ward 12 Jan Sunwai',
        description:
          'Quarterly public grievance hearing covering street lighting repairs, drain desilting, and neighborhood park upkeep.',
        badgeLabel: 'Townhall',
        category: 'Townhall',
        eventDate: new Date('2026-12-14T10:30:00Z'),
        startTime: '10:30 AM',
        endTime: '1:00 PM',
        venue: 'Civic Hall, Shivaji Nagar, Ward 12',
        chairedBy: 'Meera Joshi (Ward Officer) & Municipal Engineers',
        entryNote: 'Free entry for all Ward 12 residents',
        note: 'Open to all Ward 12 residents',
        timeSlots: [
          { range: '10:30 AM – 11:30 AM', time: '10:30', period: 'AM', activity: 'Open citizen Q&A with ward engineers' },
          { range: '11:30 AM – 12:30 PM', time: '11:30', period: 'AM', activity: 'Ward infrastructure budget review' },
          { range: '12:30 PM – 1:00 PM', time: '12:30', period: 'PM', activity: 'On-the-spot grievance helpdesk' },
        ],
      },
      {
        title: 'MLA Jan Darbar & Grievance Desk',
        description: 'Direct citizen interaction for ward infrastructure, ration card, and civic utility issues.',
        badgeLabel: 'Townhall',
        category: 'Townhall',
        eventDate: new Date('2026-12-16T10:00:00Z'),
        startTime: '10:00 AM',
        endTime: '1:00 PM',
        venue: 'Constituency Office, Shivaji Nagar',
        note: 'Direct MLA constituency desk',
        timeSlots: [
          { range: '10:00 AM – 11:30 AM', time: '10:00', period: 'AM', activity: 'Civic utility petitions' },
          { range: '11:30 AM – 1:00 PM', time: '11:30', period: 'AM', activity: 'Ration & welfare desk' },
        ],
      },
      {
        title: 'Senior Citizen Health Camp',
        description: 'Free preventive health checkups including blood pressure, blood sugar, eye, and dental screening.',
        badgeLabel: 'Health Camp',
        category: 'Health',
        eventDate: new Date('2026-12-18T08:30:00Z'),
        startTime: '8:30 AM',
        endTime: '12:30 PM',
        venue: 'Primary Health Center, Gandhi Chowk',
        note: 'Free BP & eye screening',
        timeSlots: [
          { range: '8:30 AM – 10:30 AM', time: '8:30', period: 'AM', activity: 'BP & blood sugar check' },
          { range: '10:30 AM – 12:30 PM', time: '10:30', period: 'AM', activity: 'Eye & dental screening' },
        ],
      },
      {
        title: 'Lake View Park Clean-up Drive',
        description: 'Community volunteer drive to clean Lake View Park and shoreline.',
        badgeLabel: 'Community',
        category: 'Community',
        eventDate: new Date('2026-12-21T07:00:00Z'),
        startTime: '7:00 AM',
        endTime: '10:00 AM',
        venue: 'Lake View Colony, Gate 2',
        note: 'Gloves & kits provided',
        timeSlots: [
          { range: '7:00 AM – 8:30 AM', time: '7:00', period: 'AM', activity: 'Volunteer kit & briefing' },
          { range: '8:30 AM – 10:00 AM', time: '8:30', period: 'AM', activity: 'Park & shoreline cleanup' },
        ],
      },
      {
        title: 'Constituency Skill & Job Fair',
        description: 'Free career counselling and on-spot interviews with 25 local employers for graduates.',
        badgeLabel: 'Community',
        category: 'Community',
        eventDate: new Date('2026-12-22T09:30:00Z'),
        startTime: '9:30 AM',
        endTime: '3:00 PM',
        venue: 'Municipal Sports Complex',
        note: 'Bring printed resumes & ID',
        timeSlots: [
          { range: '9:30 AM – 11:30 AM', time: '9:30', period: 'AM', activity: 'Career counselling & resumes' },
          { range: '11:30 AM – 3:00 PM', time: '11:30', period: 'AM', activity: 'Employer walk-in interviews' },
        ],
      },
    ]);

    await Scheme.insertMany([
      {
        kind: 'scheme',
        badgeLabel: 'Housing',
        status: 'Open',
        title: 'PM Awas Urban Housing Grant',
        description: 'Interest subsidy and construction support up to ₹2.5L for eligible urban households.',
        department: 'Municipal Housing Cell',
        category: 'Housing',
        benefitAmount: 'Up to ₹2.5L',
        benefitDetails: 'Direct housing subsidy & reduced interest rate',
        applicationWindow: 'Open Year-Round',
        eligibilityCriteria: [
          'Resident within municipal limits.',
          'Household should not own a pucca house in India.',
        ],
        requiredDocuments: [
          { label: 'Citizen ID', icon: 'badge' },
          { label: 'Income cert', icon: 'receipt_long' },
          { label: 'Bank passbook', icon: 'account_balance' },
        ],
      },
      {
        kind: 'scheme',
        badgeLabel: 'Health',
        status: 'Open',
        title: 'Ayushman Civic Health Cover',
        description: 'Cashless hospitalisation coverage up to ₹5L per family annually at empanelled hospitals.',
        department: 'Ward Health Office',
        category: 'Health',
        benefitAmount: '₹5L / year',
        benefitDetails: 'Cashless secondary & tertiary hospitalisation cover',
        applicationWindow: 'Open Year-Round',
        eligibilityCriteria: ['Eligible urban households registered in municipal database.'],
        requiredDocuments: [
          { label: 'Citizen ID', icon: 'badge' },
          { label: 'Ration card', icon: 'description' },
        ],
      },
      {
        kind: 'scheme',
        badgeLabel: 'Livelihood',
        status: 'Open',
        title: 'PM SVANidhi Vendor Credit',
        description: 'Collateral-free working capital micro-loans starting at ₹10,000 for street vendors.',
        department: 'Urban Livelihood Mission',
        category: 'Livelihood',
        benefitAmount: '₹10,000+',
        benefitDetails: 'Collateral-free working capital micro-loan with interest subsidy',
        applicationWindow: 'Open Year-Round',
      },
      {
        kind: 'scheme',
        badgeLabel: 'Senior',
        status: 'Open',
        title: 'Senior Citizen Pension Support',
        description: 'Monthly direct-benefit financial assistance for eligible residents aged 60 and above.',
        department: 'Social Welfare Dept',
        category: 'Senior',
        benefitAmount: 'Monthly DBT',
        benefitDetails: 'Direct monthly pension to bank account',
        applicationWindow: 'Open Year-Round',
      },
      {
        kind: 'scholarship',
        badgeLabel: 'College',
        status: 'Open',
        title: 'Youth Merit Scholarship',
        description: 'For undergraduate students in Ward 12 with 80%+ marks in Class 12 board exams.',
        department: 'Municipal Education & Youth Welfare',
        category: 'College',
        benefitAmount: '₹25,000 / yr',
        benefitDetails: '₹25,000 annual direct bank transfer (DBT)',
        applicationWindow: 'Nov 15 – Dec 31, 2026',
        deadline: 'Deadline: Dec 31',
        eligibilityCriteria: [
          'Resident within municipal ward limits for at least 2 years.',
          'Minimum 80% aggregate in Class 12 board examination.',
          'Family annual income under ₹4,50,000.',
        ],
        requiredDocuments: [
          { label: 'Citizen ID', icon: 'badge' },
          { label: 'Marksheet', icon: 'description' },
          { label: 'Income cert', icon: 'receipt_long' },
          { label: 'Bank passbook', icon: 'account_balance' },
        ],
      },
      {
        kind: 'scholarship',
        badgeLabel: 'School',
        status: 'Open',
        title: 'Municipal Girls Education Grant',
        description: 'Annual tuition and textbook allowance for Classes 9–12 in municipal or aided schools.',
        department: 'Municipal Education & Youth Welfare',
        category: 'School',
        benefitAmount: '₹12,000 / yr',
        benefitDetails: 'Annual tuition and textbook allowance',
        applicationWindow: 'Dec 01, 2026 – Jan 15, 2027',
        deadline: 'Deadline: Jan 15',
      },
      {
        kind: 'scholarship',
        badgeLabel: 'Skill & ITI',
        status: 'Open',
        title: 'Digital Skill & ITI Stipend',
        description: 'Monthly training stipend for youth enrolled in certified vocational and IT programs.',
        department: 'Urban Skill Development Mission',
        category: 'Skill & ITI',
        benefitAmount: '₹1,500 / mo',
        benefitDetails: 'Monthly training stipend during certified course duration',
        applicationWindow: 'Dec 01, 2026 – Jan 20, 2027',
        deadline: 'Deadline: Jan 20',
      },
    ]);

    await MlaOffice.create({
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

    await MlaProgramme.insertMany([
      {
        badgeLabel: 'Outreach',
        topRightMeta: 'Dec 16 • 10:00 AM',
        title: 'MLA Jan Darbar & Grievance Desk',
        description:
          'Direct citizen interaction for ward infrastructure, ration card, and civic utility issues.',
        leftFooterText: 'Constituency Office, Shivaji Nagar',
        category: 'Outreach',
        actionType: 'bookSlot',
      },
      {
        badgeLabel: 'MLALAD Work',
        topRightMeta: '₹45L Allocated',
        title: 'Solar Streetlight Drive — Ward 12',
        description:
          'Installing 120 solar LED poles across internal lanes in Shivaji Nagar and Gandhi Chowk.',
        leftFooterText: '78 of 120 poles installed',
        category: 'Development',
        actionType: 'progressOnly',
        rightStatusText: 'In Progress',
      },
      {
        badgeLabel: 'Youth',
        topRightMeta: 'Dec 22 • 9:30 AM',
        title: 'Constituency Skill & Job Fair',
        description:
          'Free career counselling and on-spot interviews with 25 local employers for graduates.',
        leftFooterText: 'Municipal Sports Complex',
        category: 'Youth',
        actionType: 'register',
      },
    ]);

    await EmergencyContact.insertMany([
      {
        title: 'Unified Emergency Helpline',
        subtitle: '112 • Police, Fire & Medical 24x7',
        phoneNumber: '112',
        icon: 'emergency',
        isSos: true,
        priorityOrder: 1,
      },
      {
        title: 'Police Control Room',
        subtitle: '100 • 24x7',
        phoneNumber: '100',
        icon: 'security',
        priorityOrder: 2,
      },
      {
        title: 'Fire & Rescue',
        subtitle: '101 • 24x7',
        phoneNumber: '101',
        icon: 'local_fire_department',
        priorityOrder: 3,
      },
      {
        title: 'Ambulance & Medical',
        subtitle: '108 • 24x7',
        phoneNumber: '108',
        icon: 'medical_services',
        priorityOrder: 4,
      },
      {
        title: 'Water & Drain Control',
        subtitle: '1916 • Municipal',
        phoneNumber: '1916',
        icon: 'water_drop',
        priorityOrder: 5,
      },
      {
        title: 'Ward 12 Disaster Desk',
        subtitle: '020-2550-1100',
        phoneNumber: '020-2550-1100',
        icon: 'support_agent',
        priorityOrder: 6,
      },
      {
        title: 'Anti-Drug Helpline (Toofan)',
        subtitle: '1933 • Confidential',
        phoneNumber: '1933',
        icon: 'shield',
        priorityOrder: 7,
      },
    ]);

    await Notification.insertMany([
      {
        user: demoUser._id,
        tag: '#GRV-4821',
        title: 'Field inspection completed',
        body: 'Rajesh Kulkarni identified a faulty feeder relay on MG Road; replacement scheduled tonight.',
        icon: 'person_add',
        isComplaint: true,
        isUnread: true,
        relatedId: '#GRV-4821',
      },
      {
        user: null,
        tag: 'Ward 12 Notice',
        title: 'Water supply maintenance',
        body: 'Scheduled pressure testing Thursday, 6:00 AM – 10:00 AM in Shivaji Nagar.',
        icon: 'water_drop',
        isComplaint: false,
        isUnread: true,
      },
      {
        user: null,
        tag: 'Event Reminder',
        title: 'Ward 12 Jan Sunwai',
        body: 'Public hearing starts Sunday, Dec 14 at 10:30 AM at Civic Hall.',
        icon: 'calendar_today',
        isComplaint: false,
        isUnread: true,
      },
      {
        user: demoUser._id,
        tag: '#GRV-4790',
        title: 'Complaint marked Resolved',
        body: 'Sanitation Dept closed your storm drain cleaning request at Gandhi Chowk.',
        icon: 'check_circle',
        isComplaint: true,
        isUnread: false,
        relatedId: '#GRV-4790',
      },
    ]);

    console.log('Seed completed successfully! Demo login: ananya@ward12.in / Password123');
    await mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('Seed failed:', error);
    process.exit(1);
  }
};

seedDatabase();
