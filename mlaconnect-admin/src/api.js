const DEFAULT_API = import.meta.env.VITE_API_URL || 'http://localhost:5000';

export function getApiBase() {
  return localStorage.getItem('mlaconnect_api_base') || DEFAULT_API;
}

export function setApiBase(url) {
  localStorage.setItem('mlaconnect_api_base', url.replace(/\/$/, ''));
}

export function getToken() {
  return localStorage.getItem('mlaconnect_admin_token') || '';
}

export function setToken(token) {
  if (token) {
    localStorage.setItem('mlaconnect_admin_token', token);
  } else {
    localStorage.removeItem('mlaconnect_admin_token');
  }
}

async function request(path, options = {}) {
  const token = getToken();
  const headers = {
    'Content-Type': 'application/json',
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
    ...(options.headers || {}),
  };

  const res = await fetch(`${getApiBase()}${path}`, {
    ...options,
    headers,
  });

  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error(data.message || `Request failed (${res.status})`);
  }
  return data;
}

export const adminApi = {
  login: (identifier, password) =>
    request('/api/auth/login', {
      method: 'POST',
      body: JSON.stringify({ identifier, password, platform: 'web' }),
    }),
  register: (payload) =>
    request('/api/auth/register', {
      method: 'POST',
      body: JSON.stringify({ ...payload, acceptedTerms: true, platform: 'web' }),
    }),

  // Announcements
  getAnnouncements: () => request('/api/announcements'),
  createAnnouncement: (payload) =>
    request('/api/announcements', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  deleteAnnouncement: (id) =>
    request(`/api/announcements/${id}`, { method: 'DELETE' }),

  // Events
  getEvents: () => request('/api/events'),
  createEvent: (payload) =>
    request('/api/events', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  deleteEvent: (id) => request(`/api/events/${id}`, { method: 'DELETE' }),

  // Govt Schemes
  getSchemes: () => request('/api/schemes?kind=scheme'),
  createScheme: (payload) =>
    request('/api/schemes', {
      method: 'POST',
      body: JSON.stringify({ ...payload, kind: 'scheme' }),
    }),
  deleteScheme: (id) => request(`/api/schemes/${id}`, { method: 'DELETE' }),

  // Scholarships
  getScholarships: () => request('/api/schemes/scholarships'),
  createScholarship: (payload) =>
    request('/api/schemes', {
      method: 'POST',
      body: JSON.stringify({ ...payload, kind: 'scholarship' }),
    }),
  deleteScholarship: (id) =>
    request(`/api/schemes/${id}`, { method: 'DELETE' }),

  // MLA Programmes
  getProgrammes: () => request('/api/mla/programmes'),
  createProgramme: (payload) =>
    request('/api/mla/programmes', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  deleteProgramme: (id) =>
    request(`/api/mla/programmes/${id}`, { method: 'DELETE' }),

  // Complaints
  getComplaints: () => request('/api/complaints'),
  updateComplaintStatus: (id, payload) =>
    request(`/api/complaints/${id}/status`, {
      method: 'PATCH',
      body: JSON.stringify(payload),
    }),

  // Toofan Alerts
  getToofanAlerts: () => request('/api/toofan-alerts?all=true'),
  updateToofanAlertStatus: (id, status) =>
    request(`/api/toofan-alerts/${id}/status`, {
      method: 'PATCH',
      body: JSON.stringify({ status }),
    }),
};
