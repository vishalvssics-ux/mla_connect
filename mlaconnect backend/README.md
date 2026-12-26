# MLA Connect / NagarSeva Backend

Node.js, Express, and MongoDB (Mongoose) REST API backend for the `mla_connect-main` Flutter frontend.

## Quick Start

1. Install dependencies:
   ```bash
   npm install
   ```
2. Configure `.env` (update `MONGODB_URI` if using MongoDB Atlas or a custom local port):
   ```env
   PORT=5000
   MONGODB_URI=mongodb://127.0.0.1:27017/mlaconnect
   JWT_SECRET=mlaconnect_dev_jwt_secret_key_2026
   ```
3. (Optional) Seed sample data matching the Flutter UI:
   ```bash
   npm run seed
   ```
   Demo citizen account: `ananya@ward12.in` / `Password123` (Civic PIN: `1234`)
4. Start the server:
   ```bash
   npm start
   # or for development auto-reload:
   npm run dev
   ```

## API Overview

| Module | Base Path | Key Endpoints |
|---|---|---|
| Health | `/` & `/api/health` | `GET /`, `GET /api/health` |
| Auth & Security | `/api/auth` | `POST /register`, `POST /login`, `POST /otp/send`, `POST /otp/verify`, `POST /forgot-password/reset`, `POST /passkey/verify`, `POST /pin/set`, `POST /pin/verify`, `GET /sessions`, `DELETE /sessions/:sessionId`, `DELETE /sessions/others/all`, `POST /logout` |
| User & Dashboard | `/api/users` | `GET /profile`, `PUT /profile`, `PUT /password`, `GET /dashboard` |
| Complaints | `/api/complaints` | `GET /`, `POST /` (multipart `photos` + `audio`), `GET /:id`, `POST /:id/follow-up`, `PATCH /:id/escalate`, `PATCH /:id/status` |
| Announcements | `/api/announcements` | `GET /`, `GET /:id`, `POST /`, `PATCH /:id`, `DELETE /:id` |
| Events & Calendar | `/api/events` | `GET /`, `GET /calendar`, `GET /:id`, `POST /`, `POST /:id/rsvp`, `POST /:id/reminder` |
| Schemes & Scholarships | `/api/schemes` | `GET /`, `GET /scholarships`, `GET /applications/me`, `GET /:id`, `POST /`, `POST /:id/apply`, `POST /:id/save` |
| MLA Office & Programmes | `/api/mla` | `GET /office`, `GET /messages`, `POST /messages`, `GET /programmes`, `POST /programmes`, `POST /programmes/:id/participate` |
| Toofan Anti-Drug Alerts | `/api/toofan-alerts` | `POST /` (optional `media` upload, anonymous supported), `GET /`, `PATCH /:id/status` |
| Emergency Contacts | `/api/emergency-contacts` | `GET /`, `POST /` |
| Notifications | `/api/notifications` | `GET /`, `PATCH /:id/read`, `PATCH /read-all`, `POST /` |
