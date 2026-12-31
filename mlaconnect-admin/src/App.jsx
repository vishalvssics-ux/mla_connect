import React, { useEffect, useState } from 'react';
import { adminApi, getApiBase, getToken, setApiBase, setToken } from './api.js';

const TABS = [
  { id: 'complaints', label: 'Complaints' },
  { id: 'toofan', label: 'Toofan Alerts' },
  { id: 'announcements', label: 'Announcements' },
  { id: 'events', label: 'Events' },
  { id: 'schemes', label: 'Govt Schemes' },
  { id: 'scholarships', label: 'Scholarships' },
  { id: 'programmes', label: 'MLA Programmes' },
];

export default function App() {
  const [token, setAuthToken] = useState(getToken());
  const [apiUrl, setApiUrl] = useState(getApiBase());
  const [isRegisterMode, setIsRegisterMode] = useState(false);
  const [fullName, setFullName] = useState('');
  const [mobile, setMobile] = useState('');
  const [ward, setWard] = useState('Ward 12');
  const [identifier, setIdentifier] = useState('');
  const [password, setPassword] = useState('');
  const [authError, setAuthError] = useState('');
  const [authLoading, setAuthLoading] = useState(false);

  const [activeTab, setActiveTab] = useState('complaints');
  const [complaintFilter, setComplaintFilter] = useState('All');
  const [statusEdits, setStatusEdits] = useState({});
  const [toofanStatusEdits, setToofanStatusEdits] = useState({});
  const [toofanAlerts, setToofanAlerts] = useState([]);
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(false);
  const [statusMsg, setStatusMsg] = useState({ type: '', text: '' });

  // Forms
  const [annForm, setAnnForm] = useState({
    title: '',
    category: 'Utilities',
    badgeLabel: '',
    description: '',
    issuedBy: 'Municipal Office',
    isPriority: false,
  });

  const [eventForm, setEventForm] = useState({
    title: '',
    category: 'Townhall',
    badgeLabel: '',
    eventDate: '2026-12-31',
    startTime: '10:30 AM',
    endTime: '1:00 PM',
    venue: '',
    note: '',
    description: '',
  });

  const [schemeForm, setSchemeForm] = useState({
    title: '',
    category: 'Housing',
    badgeLabel: '',
    benefitAmount: '',
    department: '',
    deadline: '',
    description: '',
  });

  const [scholForm, setScholForm] = useState({
    title: '',
    category: 'College',
    badgeLabel: '',
    benefitAmount: '',
    department: 'Education & Youth Welfare',
    deadline: '',
    description: '',
  });

  const [progForm, setProgForm] = useState({
    title: '',
    category: 'Outreach',
    badgeLabel: '',
    topRightMeta: '',
    leftFooterText: '',
    actionType: 'register',
    description: '',
  });

  async function loadTabData(tab) {
    setLoading(true);
    setStatusMsg({ type: '', text: '' });
    try {
      let res;
      if (tab === 'announcements') {
        res = await adminApi.getAnnouncements();
        setItems(res.announcements || []);
      } else if (tab === 'events') {
        res = await adminApi.getEvents();
        setItems(res.events || []);
      } else if (tab === 'schemes') {
        res = await adminApi.getSchemes();
        setItems(res.schemes || []);
      } else if (tab === 'scholarships') {
        res = await adminApi.getScholarships();
        setItems(res.schemes || res.scholarships || []);
      } else if (tab === 'programmes') {
        res = await adminApi.getProgrammes();
        setItems(res.programmes || []);
      } else if (tab === 'complaints') {
        res = await adminApi.getComplaints();
        const list = res.complaints || [];
        setItems(list);
        const initial = {};
        list.forEach((c) => {
          initial[c._id] = c.status || 'Open';
        });
        setStatusEdits(initial);
      } else if (tab === 'toofan') {
        res = await adminApi.getToofanAlerts();
        const list = res.alerts || [];
        setToofanAlerts(list);
        setItems(list);
        const initial = {};
        list.forEach((a) => {
          initial[a._id] = a.status || 'Received';
        });
        setToofanStatusEdits(initial);
      }
    } catch (err) {
      setStatusMsg({ type: 'err', text: err.message });
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    if (!token) return;
    loadTabData(activeTab);

    let cancelled = false;
    async function pollToofan() {
      try {
        const res = await adminApi.getToofanAlerts();
        if (!cancelled) {
          const list = res.alerts || [];
          setToofanAlerts(list);
          if (activeTab === 'toofan') {
            setItems(list);
          }
        }
      } catch (_) {}
    }

    pollToofan();
    const timer = setInterval(pollToofan, 10000);
    return () => {
      cancelled = true;
      clearInterval(timer);
    };
  }, [token, activeTab]);

  async function handleLogin(e) {
    e.preventDefault();
    setAuthError('');
    setAuthLoading(true);
    try {
      setApiBase(apiUrl);
      const res = isRegisterMode
        ? await adminApi.register({
            fullName: fullName.trim(),
            mobile: mobile.trim(),
            email: identifier.trim(),
            ward: ward.trim(),
            password,
          })
        : await adminApi.login(identifier.trim(), password);
      if (res.token) {
        setToken(res.token);
        setAuthToken(res.token);
      }
    } catch (err) {
      setAuthError(err.message);
    } finally {
      setAuthLoading(false);
    }
  }

  function handleLogout() {
    setToken('');
    setAuthToken('');
    setItems([]);
  }

  async function handleCreate(e) {
    e.preventDefault();
    setStatusMsg({ type: '', text: '' });
    try {
      if (activeTab === 'announcements') {
        await adminApi.createAnnouncement({
          ...annForm,
          badgeLabel: annForm.badgeLabel || annForm.category,
        });
        setAnnForm({
          title: '',
          category: 'Utilities',
          badgeLabel: '',
          description: '',
          issuedBy: 'Municipal Office',
          isPriority: false,
        });
      } else if (activeTab === 'events') {
        await adminApi.createEvent({
          ...eventForm,
          badgeLabel: eventForm.badgeLabel || eventForm.category,
        });
        setEventForm({
          title: '',
          category: 'Townhall',
          badgeLabel: '',
          eventDate: '2026-12-31',
          startTime: '10:30 AM',
          endTime: '1:00 PM',
          venue: '',
          note: '',
          description: '',
        });
      } else if (activeTab === 'schemes') {
        await adminApi.createScheme({
          ...schemeForm,
          badgeLabel: schemeForm.badgeLabel || schemeForm.category,
        });
        setSchemeForm({
          title: '',
          category: 'Housing',
          badgeLabel: '',
          benefitAmount: '',
          department: '',
          deadline: '',
          description: '',
        });
      } else if (activeTab === 'scholarships') {
        await adminApi.createScholarship({
          ...scholForm,
          badgeLabel: scholForm.badgeLabel || scholForm.category,
        });
        setScholForm({
          title: '',
          category: 'College',
          badgeLabel: '',
          benefitAmount: '',
          department: 'Education & Youth Welfare',
          deadline: '',
          description: '',
        });
      } else if (activeTab === 'programmes') {
        await adminApi.createProgramme({
          ...progForm,
          badgeLabel: progForm.badgeLabel || progForm.category,
        });
        setProgForm({
          title: '',
          category: 'Outreach',
          badgeLabel: '',
          topRightMeta: '',
          leftFooterText: '',
          actionType: 'register',
          description: '',
        });
      }
      await loadTabData(activeTab);
      setStatusMsg({
        type: 'ok',
        text: 'Published! Citizens can now see it in the mobile app.',
      });
    } catch (err) {
      setStatusMsg({ type: 'err', text: err.message });
    }
  }

  async function handleToofanStatusChange(alertItem) {
    setStatusMsg({ type: '', text: '' });
    const nextStatus = toofanStatusEdits[alertItem._id] || alertItem.status;
    try {
      await adminApi.updateToofanAlertStatus(alertItem._id, nextStatus);
      await loadTabData('toofan');
      setStatusMsg({
        type: 'ok',
        text: `${alertItem.alertId} updated to ${nextStatus}.`,
      });
    } catch (err) {
      setStatusMsg({ type: 'err', text: err.message });
    }
  }

  async function handleComplaintStatusChange(complaint) {
    setStatusMsg({ type: '', text: '' });
    const nextStatus = statusEdits[complaint._id] || complaint.status;
    try {
      await adminApi.updateComplaintStatus(complaint._id, {
        status: nextStatus,
        stepTitle: `Status updated to ${nextStatus}`,
        stepSubtitle: `Admin updated ticket ${complaint.ticketId} to ${nextStatus}.`,
      });
      await loadTabData('complaints');
      setStatusMsg({
        type: 'ok',
        text: `${complaint.ticketId} updated to ${nextStatus}.`,
      });
    } catch (err) {
      setStatusMsg({ type: 'err', text: err.message });
    }
  }

  async function handleDelete(id) {
    setStatusMsg({ type: '', text: '' });
    try {
      if (activeTab === 'announcements') await adminApi.deleteAnnouncement(id);
      if (activeTab === 'events') await adminApi.deleteEvent(id);
      if (activeTab === 'schemes') await adminApi.deleteScheme(id);
      if (activeTab === 'scholarships') await adminApi.deleteScholarship(id);
      if (activeTab === 'programmes') await adminApi.deleteProgramme(id);
      await loadTabData(activeTab);
      setStatusMsg({ type: 'ok', text: 'Item deleted.' });
    } catch (err) {
      setStatusMsg({ type: 'err', text: err.message });
    }
  }

  if (!token) {
    return (
      <div className="auth-shell">
        <form className="auth-card" onSubmit={handleLogin}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 10 }}>
            <img
              src="/mla_connect_logo.png"
              alt="MLA Connect Logo"
              style={{ width: 44, height: 44, objectFit: 'contain' }}
            />
            <h1 className="brand-title" style={{ margin: 0 }}>
              <span className="brand-blue">MLA </span>
              <span className="brand-green">Connect</span> Admin
            </h1>
          </div>
          <p style={{ color: '#6b7280', marginTop: 0, marginBottom: 20 }}>
            Sign in to publish announcements, events, schemes, scholarships, and
            MLA programmes.
          </p>

          {authError && <div className="alert alert-err">{authError}</div>}

          <div className="field">
            <label>Backend API URL</label>
            <input
              value={apiUrl}
              onChange={(e) => setApiUrl(e.target.value)}
              required
            />
          </div>
          {isRegisterMode && (
            <>
              <div className="field">
                <label>Full Name</label>
                <input
                  value={fullName}
                  onChange={(e) => setFullName(e.target.value)}
                  placeholder="Enter admin name"
                  required
                />
              </div>
              <div className="field">
                <label>Mobile Number</label>
                <input
                  value={mobile}
                  onChange={(e) => setMobile(e.target.value)}
                  placeholder="Enter mobile number"
                  required
                />
              </div>
              <div className="field">
                <label>Ward</label>
                <input
                  value={ward}
                  onChange={(e) => setWard(e.target.value)}
                  placeholder="e.g. Ward 12"
                  required
                />
              </div>
            </>
          )}
          <div className="field">
            <label>{isRegisterMode ? 'Email' : 'Email or Mobile'}</label>
            <input
              value={identifier}
              onChange={(e) => setIdentifier(e.target.value)}
              placeholder={
                isRegisterMode
                  ? 'Enter email address'
                  : 'Enter your registered email or mobile'
              }
              required
            />
          </div>
          <div className="field">
            <label>Password</label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder={
                isRegisterMode ? 'Min 8 characters' : 'Enter password'
              }
              required
            />
          </div>
          <button className="btn btn-primary" disabled={authLoading}>
            {authLoading
              ? 'Please wait...'
              : isRegisterMode
                ? 'Create Admin Account'
                : 'Sign In to Admin Panel'}
          </button>
          <div style={{ marginTop: 14, textAlign: 'center' }}>
            <button
              type="button"
              onClick={() => {
                setAuthError('');
                setIsRegisterMode(!isRegisterMode);
              }}
              style={{
                background: 'none',
                border: 'none',
                color: '#0a4da2',
                fontWeight: 700,
                cursor: 'pointer',
                fontSize: 13.5,
              }}
            >
              {isRegisterMode
                ? 'Already have an account? Sign In'
                : 'Need an admin account? Create one here'}
            </button>
          </div>
        </form>
      </div>
    );
  }

  return (
    <div className="layout">
      <aside className="sidebar">
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: 10,
            padding: '6px 8px 14px',
          }}
        >
          <img
            src="/mla_connect_logo.png"
            alt="MLA Connect Logo"
            style={{ width: 34, height: 34, objectFit: 'contain' }}
          />
          <h2 className="brand-title" style={{ margin: 0, fontSize: 20 }}>
            <span className="brand-blue">MLA </span>
            <span className="brand-green">Connect</span>
          </h2>
        </div>
        {TABS.map((t) => {
          const pendingToofan =
            t.id === 'toofan'
              ? toofanAlerts.filter((a) => a.status === 'Received').length
              : 0;
          return (
            <button
              key={t.id}
              className={`nav-btn ${activeTab === t.id ? 'active' : ''}`}
              onClick={() => setActiveTab(t.id)}
            >
              <span>{t.label}</span>
              {pendingToofan > 0 && (
                <span
                  style={{
                    background: '#dc2626',
                    color: '#fff',
                    borderRadius: 999,
                    padding: '2px 8px',
                    fontSize: 11.5,
                    fontWeight: 700,
                  }}
                >
                  {pendingToofan}
                </span>
              )}
            </button>
          );
        })}
        <div style={{ marginTop: 'auto', paddingTop: 16 }}>
          <button
            className="btn btn-danger"
            style={{ width: '100%' }}
            onClick={handleLogout}
          >
            Sign Out
          </button>
        </div>
      </aside>

      <main className="main-content">
        {toofanAlerts.some((a) => a.status === 'Received') && (
          <div
            style={{
              background: '#fef2f2',
              border: '1px solid #fecaca',
              borderRadius: 12,
              padding: '12px 16px',
              marginBottom: 16,
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              gap: 12,
              flexWrap: 'wrap',
            }}
          >
            <div style={{ color: '#991b1b', fontSize: 14, fontWeight: 700 }}>
              🚨 Toofan Alert Notification:{' '}
              {toofanAlerts.filter((a) => a.status === 'Received').length} new
              confidential alert(s) — Latest:{' '}
              {toofanAlerts.find((a) => a.status === 'Received')?.activityType}{' '}
              at {toofanAlerts.find((a) => a.status === 'Received')?.locality}
            </div>
            {activeTab !== 'toofan' && (
              <button
                type="button"
                className="btn"
                onClick={() => setActiveTab('toofan')}
                style={{
                  background: '#dc2626',
                  color: '#fff',
                  padding: '6px 12px',
                  fontSize: 13,
                }}
              >
                View Alerts
              </button>
            )}
          </div>
        )}

        <h1 style={{ marginTop: 0, fontSize: 22 }}>
          Manage {TABS.find((t) => t.id === activeTab)?.label}
        </h1>

        {statusMsg.text && (
          <div
            className={`alert ${
              statusMsg.type === 'ok' ? 'alert-ok' : 'alert-err'
            }`}
          >
            {statusMsg.text}
          </div>
        )}

        {activeTab === 'toofan' ? (
          <div className="card">
            <h3 style={{ marginTop: 0 }}>
              Toofan Confidential Alerts ({toofanAlerts.length})
            </h3>
            {loading ? (
              <p>Loading alerts...</p>
            ) : toofanAlerts.length === 0 ? (
              <p style={{ color: '#6b7280' }}>No Toofan alerts reported yet.</p>
            ) : (
              <div className="item-list">
                {toofanAlerts.map((a) => {
                  const mediaUrl = a.media?.url
                    ? a.media.url.startsWith('http')
                      ? a.media.url
                      : `${getApiBase()}${a.media.url}`
                    : null;
                  return (
                    <div className="item-card" key={a._id}>
                      <div style={{ flex: 1 }}>
                        <div
                          style={{
                            display: 'flex',
                            gap: 8,
                            alignItems: 'center',
                            flexWrap: 'wrap',
                            marginBottom: 6,
                          }}
                        >
                          <span className="pill" style={{ marginBottom: 0 }}>
                            {a.alertId}
                          </span>
                          <span
                            className="pill"
                            style={{
                              marginBottom: 0,
                              background:
                                a.status === 'Received' ? '#fee2e2' : '#dcfce7',
                              color:
                                a.status === 'Received' ? '#dc2626' : '#15803d',
                            }}
                          >
                            {a.status}
                          </span>
                          <span style={{ fontSize: 12.5, color: '#6b7280' }}>
                            {a.isAnonymous
                              ? 'Anonymous Report'
                              : `Reporter: ${a.reporter?.fullName || 'Citizen'} (${a.reporter?.mobile || ''})`}
                          </span>
                        </div>
                        <div style={{ fontWeight: 700, fontSize: 15 }}>
                          {a.activityType} — {a.locality}
                        </div>
                        <div
                          style={{
                            color: '#4b5563',
                            fontSize: 13.5,
                            marginTop: 4,
                          }}
                        >
                          {a.observation}
                        </div>
                        <div
                          style={{
                            color: '#6b7280',
                            fontSize: 12.5,
                            marginTop: 6,
                          }}
                        >
                          Time observed: {a.timeObserved}
                        </div>
                        {mediaUrl && (
                          <div style={{ marginTop: 10 }}>
                            <a href={mediaUrl} target="_blank" rel="noreferrer">
                              <img
                                src={mediaUrl}
                                alt={a.media?.filename || 'Toofan alert media'}
                                style={{
                                  width: 84,
                                  height: 84,
                                  objectFit: 'cover',
                                  borderRadius: 10,
                                  border: '1px solid #e4e8ef',
                                }}
                              />
                            </a>
                          </div>
                        )}
                      </div>
                      <div
                        style={{
                          display: 'flex',
                          flexDirection: 'column',
                          gap: 8,
                          minWidth: 165,
                        }}
                      >
                        <select
                          value={toofanStatusEdits[a._id] || a.status}
                          onChange={(e) =>
                            setToofanStatusEdits({
                              ...toofanStatusEdits,
                              [a._id]: e.target.value,
                            })
                          }
                          style={{
                            padding: '8px 10px',
                            borderRadius: 8,
                            border: '1px solid #d1d5db',
                            fontSize: 13.5,
                          }}
                        >
                          <option value="Received">Received</option>
                          <option value="Forwarded to Task Desk">
                            Forwarded to Task Desk
                          </option>
                          <option value="Under Investigation">
                            Under Investigation
                          </option>
                          <option value="Action Taken">Action Taken</option>
                        </select>
                        <button
                          type="button"
                          className="btn btn-primary"
                          style={{ padding: '8px 12px', fontSize: 13 }}
                          onClick={() => handleToofanStatusChange(a)}
                        >
                          Update Status
                        </button>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        ) : activeTab === 'complaints' ? (
          <div className="card">
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                flexWrap: 'wrap',
                gap: 12,
                marginBottom: 16,
              }}
            >
              <h3 style={{ margin: 0 }}>
                Citizen Complaints ({items.length})
              </h3>
              <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
                {['All', 'Open', 'In Progress', 'Resolved'].map((f) => (
                  <button
                    key={f}
                    type="button"
                    className="btn"
                    onClick={() => setComplaintFilter(f)}
                    style={{
                      background:
                        complaintFilter === f ? '#0a4da2' : '#f3f4f6',
                      color: complaintFilter === f ? '#fff' : '#374151',
                      padding: '6px 12px',
                      fontSize: 13,
                    }}
                  >
                    {f}
                  </button>
                ))}
              </div>
            </div>

            {loading ? (
              <p>Loading complaints...</p>
            ) : (
              <div className="item-list">
                {items
                  .filter(
                    (c) =>
                      complaintFilter === 'All' || c.status === complaintFilter
                  )
                  .map((c) => (
                    <div className="item-card" key={c._id}>
                      <div style={{ flex: 1 }}>
                        <div
                          style={{
                            display: 'flex',
                            gap: 8,
                            alignItems: 'center',
                            flexWrap: 'wrap',
                            marginBottom: 6,
                          }}
                        >
                          <span className="pill" style={{ marginBottom: 0 }}>
                            {c.ticketId}
                          </span>
                          <span
                            className="pill"
                            style={{
                              marginBottom: 0,
                              background:
                                c.status === 'Resolved'
                                  ? '#dcfce7'
                                  : c.status === 'In Progress'
                                    ? '#ede9fe'
                                    : '#fef3c7',
                              color:
                                c.status === 'Resolved'
                                  ? '#15803d'
                                  : c.status === 'In Progress'
                                    ? '#6d28d9'
                                    : '#b45309',
                            }}
                          >
                            {c.status}
                          </span>
                          <span style={{ fontSize: 12.5, color: '#6b7280' }}>
                            {c.category} • {c.type === 'voice' ? 'Voice' : 'Text'} • Priority: {c.priority}
                          </span>
                        </div>
                        <div style={{ fontWeight: 700, fontSize: 15 }}>
                          {c.title}
                        </div>
                        <div
                          style={{
                            color: '#4b5563',
                            fontSize: 13.5,
                            marginTop: 4,
                          }}
                        >
                          {c.description}
                        </div>
                        <div
                          style={{
                            color: '#6b7280',
                            fontSize: 12.5,
                            marginTop: 6,
                          }}
                        >
                          Location: {c.location}
                          {c.user?.fullName
                            ? ` • Citizen: ${c.user.fullName} (${c.user.mobile || ''})`
                            : ''}
                        </div>
                        {Array.isArray(c.photos) && c.photos.length > 0 && (
                          <div
                            style={{
                              display: 'flex',
                              gap: 8,
                              flexWrap: 'wrap',
                              marginTop: 10,
                            }}
                          >
                            {c.photos.map((photo, idx) => {
                              const imgUrl = photo.url?.startsWith('http')
                                ? photo.url
                                : `${getApiBase()}${photo.url || ''}`;
                              return (
                                <a
                                  key={photo._id || idx}
                                  href={imgUrl}
                                  target="_blank"
                                  rel="noreferrer"
                                  title={photo.filename || 'Complaint photo'}
                                >
                                  <img
                                    src={imgUrl}
                                    alt={photo.filename || 'Complaint photo'}
                                    style={{
                                      width: 76,
                                      height: 76,
                                      objectFit: 'cover',
                                      borderRadius: 10,
                                      border: '1px solid #e4e8ef',
                                      display: 'block',
                                    }}
                                  />
                                </a>
                              );
                            })}
                          </div>
                        )}
                      </div>

                      <div
                        style={{
                          display: 'flex',
                          flexDirection: 'column',
                          gap: 8,
                          minWidth: 165,
                        }}
                      >
                        <select
                          value={statusEdits[c._id] || c.status}
                          onChange={(e) =>
                            setStatusEdits({
                              ...statusEdits,
                              [c._id]: e.target.value,
                            })
                          }
                          style={{
                            padding: '8px 10px',
                            borderRadius: 8,
                            border: '1px solid #d1d5db',
                            fontSize: 13.5,
                          }}
                        >
                          <option value="Open">Open</option>
                          <option value="In Progress">In Progress</option>
                          <option value="Resolved">Resolved</option>
                        </select>
                        <button
                          type="button"
                          className="btn btn-primary"
                          style={{ padding: '8px 12px', fontSize: 13 }}
                          onClick={() => handleComplaintStatusChange(c)}
                        >
                          Update Status
                        </button>
                      </div>
                    </div>
                  ))}
              </div>
            )}
          </div>
        ) : (
        <div className="grid-two">
          <form className="card" onSubmit={handleCreate}>
            <h3 style={{ marginTop: 0 }}>Add New</h3>

            {activeTab === 'announcements' && (
              <>
                <div className="field">
                  <label>Title</label>
                  <input
                    value={annForm.title}
                    onChange={(e) =>
                      setAnnForm({ ...annForm, title: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Category</label>
                  <select
                    value={annForm.category}
                    onChange={(e) =>
                      setAnnForm({ ...annForm, category: e.target.value })
                    }
                  >
                    <option value="Utilities">Utilities</option>
                    <option value="Traffic">Traffic</option>
                    <option value="Health">Health</option>
                    <option value="General">General</option>
                  </select>
                </div>
                <div className="field">
                  <label>Issued By</label>
                  <input
                    value={annForm.issuedBy}
                    onChange={(e) =>
                      setAnnForm({ ...annForm, issuedBy: e.target.value })
                    }
                  />
                </div>
                <div className="field">
                  <label>Description</label>
                  <textarea
                    rows={3}
                    value={annForm.description}
                    onChange={(e) =>
                      setAnnForm({ ...annForm, description: e.target.value })
                    }
                    required
                  />
                </div>
              </>
            )}

            {activeTab === 'events' && (
              <>
                <div className="field">
                  <label>Event Title</label>
                  <input
                    value={eventForm.title}
                    onChange={(e) =>
                      setEventForm({ ...eventForm, title: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Category</label>
                  <select
                    value={eventForm.category}
                    onChange={(e) =>
                      setEventForm({ ...eventForm, category: e.target.value })
                    }
                  >
                    <option value="Townhall">Townhall</option>
                    <option value="Health">Health</option>
                    <option value="Community">Community</option>
                  </select>
                </div>
                <div className="field">
                  <label>Date (YYYY-MM-DD)</label>
                  <input
                    type="date"
                    value={eventForm.eventDate}
                    onChange={(e) =>
                      setEventForm({ ...eventForm, eventDate: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Start Time</label>
                  <input
                    value={eventForm.startTime}
                    onChange={(e) =>
                      setEventForm({ ...eventForm, startTime: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Venue</label>
                  <input
                    value={eventForm.venue}
                    onChange={(e) =>
                      setEventForm({ ...eventForm, venue: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Note</label>
                  <input
                    value={eventForm.note}
                    onChange={(e) =>
                      setEventForm({ ...eventForm, note: e.target.value })
                    }
                  />
                </div>
              </>
            )}

            {activeTab === 'schemes' && (
              <>
                <div className="field">
                  <label>Scheme Title</label>
                  <input
                    value={schemeForm.title}
                    onChange={(e) =>
                      setSchemeForm({ ...schemeForm, title: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Category</label>
                  <select
                    value={schemeForm.category}
                    onChange={(e) =>
                      setSchemeForm({ ...schemeForm, category: e.target.value })
                    }
                  >
                    <option value="Housing">Housing</option>
                    <option value="Health">Health</option>
                    <option value="Livelihood">Livelihood</option>
                    <option value="Senior">Senior</option>
                  </select>
                </div>
                <div className="field">
                  <label>Department</label>
                  <input
                    value={schemeForm.department}
                    onChange={(e) =>
                      setSchemeForm({
                        ...schemeForm,
                        department: e.target.value,
                      })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Benefit Amount</label>
                  <input
                    value={schemeForm.benefitAmount}
                    onChange={(e) =>
                      setSchemeForm({
                        ...schemeForm,
                        benefitAmount: e.target.value,
                      })
                    }
                  />
                </div>
                <div className="field">
                  <label>Description</label>
                  <textarea
                    rows={3}
                    value={schemeForm.description}
                    onChange={(e) =>
                      setSchemeForm({
                        ...schemeForm,
                        description: e.target.value,
                      })
                    }
                    required
                  />
                </div>
              </>
            )}

            {activeTab === 'scholarships' && (
              <>
                <div className="field">
                  <label>Scholarship Title</label>
                  <input
                    value={scholForm.title}
                    onChange={(e) =>
                      setScholForm({ ...scholForm, title: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Category</label>
                  <select
                    value={scholForm.category}
                    onChange={(e) =>
                      setScholForm({ ...scholForm, category: e.target.value })
                    }
                  >
                    <option value="College">College</option>
                    <option value="School">School</option>
                    <option value="Skill & ITI">Skill &amp; ITI</option>
                  </select>
                </div>
                <div className="field">
                  <label>Grant Amount</label>
                  <input
                    value={scholForm.benefitAmount}
                    onChange={(e) =>
                      setScholForm({
                        ...scholForm,
                        benefitAmount: e.target.value,
                      })
                    }
                    placeholder="e.g. ₹25,000 / yr"
                    required
                  />
                </div>
                <div className="field">
                  <label>Deadline</label>
                  <input
                    value={scholForm.deadline}
                    onChange={(e) =>
                      setScholForm({ ...scholForm, deadline: e.target.value })
                    }
                    placeholder="e.g. Deadline: Dec 31"
                  />
                </div>
                <div className="field">
                  <label>Description</label>
                  <textarea
                    rows={3}
                    value={scholForm.description}
                    onChange={(e) =>
                      setScholForm({
                        ...scholForm,
                        description: e.target.value,
                      })
                    }
                    required
                  />
                </div>
              </>
            )}

            {activeTab === 'programmes' && (
              <>
                <div className="field">
                  <label>Programme Title</label>
                  <input
                    value={progForm.title}
                    onChange={(e) =>
                      setProgForm({ ...progForm, title: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="field">
                  <label>Category</label>
                  <select
                    value={progForm.category}
                    onChange={(e) =>
                      setProgForm({ ...progForm, category: e.target.value })
                    }
                  >
                    <option value="Outreach">Outreach</option>
                    <option value="Development">Development</option>
                    <option value="Youth">Youth</option>
                  </select>
                </div>
                <div className="field">
                  <label>Schedule / Allocation Meta</label>
                  <input
                    value={progForm.topRightMeta}
                    onChange={(e) =>
                      setProgForm({ ...progForm, topRightMeta: e.target.value })
                    }
                    placeholder="e.g. Dec 16 • 10:00 AM"
                  />
                </div>
                <div className="field">
                  <label>Location / Progress Footer</label>
                  <input
                    value={progForm.leftFooterText}
                    onChange={(e) =>
                      setProgForm({
                        ...progForm,
                        leftFooterText: e.target.value,
                      })
                    }
                    placeholder="e.g. Constituency Office"
                  />
                </div>
                <div className="field">
                  <label>Action Type</label>
                  <select
                    value={progForm.actionType}
                    onChange={(e) =>
                      setProgForm({ ...progForm, actionType: e.target.value })
                    }
                  >
                    <option value="register">Register</option>
                    <option value="bookSlot">Book Slot</option>
                    <option value="progressOnly">Progress Only</option>
                  </select>
                </div>
                <div className="field">
                  <label>Description</label>
                  <textarea
                    rows={3}
                    value={progForm.description}
                    onChange={(e) =>
                      setProgForm({ ...progForm, description: e.target.value })
                    }
                    required
                  />
                </div>
              </>
            )}

            <button className="btn btn-primary" type="submit">
              Publish
            </button>
          </form>

          <div className="card">
            <h3 style={{ marginTop: 0 }}>
              Published List ({items.length})
            </h3>
            {loading ? (
              <p>Loading...</p>
            ) : items.length === 0 ? (
              <p style={{ color: '#6b7280' }}>No items published yet.</p>
            ) : (
              <div className="item-list">
                {items.map((item) => (
                  <div className="item-card" key={item._id}>
                    <div>
                      <span className="pill">
                        {item.badgeLabel || item.category || 'Item'}
                      </span>
                      <div style={{ fontWeight: 700, fontSize: 15 }}>
                        {item.title}
                      </div>
                      <div
                        style={{
                          color: '#6b7280',
                          fontSize: 13,
                          marginTop: 4,
                        }}
                      >
                        {item.description}
                      </div>
                    </div>
                    <button
                      className="btn btn-danger"
                      onClick={() => handleDelete(item._id)}
                    >
                      Delete
                    </button>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
        )}
      </main>
    </div>
  );
}
