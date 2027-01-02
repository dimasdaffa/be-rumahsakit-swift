---

# 📚 Complete API Specification - RS Permata Sehat

> **Hospital Management System - Digital Control Schedule** · Last Updated: **January 2, 2027** (Active Demo / Portfolio Backend)

---

## Project Status Overview

| Metric | Status | Notes |
| --- | --- | --- |
| **Core REST API** | Active Demo | Patient, Doctor, and Admin endpoints live behind Nginx |
| **AI Patient Ops Sidecar** | Live | `/api/ai/*` routed by Nginx to `hospitaly-ai` (`60s` timeout) |
| **Password Recovery** | Pending | `POST /api/auth/forgot-password` requires SMTP/email integration |

---

## ✅ Implementation Progress (Updated)

### 1. Authentication

| Endpoint | Status | Access |
| --- | --- | --- |
| `POST /api/auth/register` | ✅ **Done** | Public |
| `POST /api/auth/login` | ✅ **Done** | Public |
| `POST /api/auth/apple` | ✅ **Done** | Public (Apple identity token + SHA-256 nonce) |
| `POST /api/auth/change-password` | ✅ **Done** | Auth User |
| `POST /api/auth/logout` | ✅ **Done** | Auth User |
| `POST /api/auth/forgot-password` | ⏳ Pending | Public (Needs Email Server) |

### 2. User Management

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/users/me` | ✅ **Done** | Auth User (includes `supportsPasswordChange`) |
| `PUT /api/users/me` | ✅ **Done** | Auth User |
| `GET /api/users/me/notification-settings` | ✅ **Done** | Auth User |
| `PUT /api/users/me/notification-settings` | ✅ **Done** | Auth User |
| `GET /api/users` | ✅ **Done** | Admin |
| `POST /api/users` | ✅ **Done** | Admin |
| `DELETE /api/users/:id` | ✅ **Done** | Admin |
| `GET /api/users/patients` | ✅ **Done** | Doctor/Admin |
| `GET /api/users/patients/:id` | ✅ **Done** | Doctor/Admin |

### 3. Appointments

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/appointments` | ✅ **Done** | All (Scoped) |
| `GET /api/appointments/today` | ✅ **Done** | Auth User (Scoped) |
| `POST /api/appointments` | ✅ **Done** | All (`Idempotency-Key` supported, `409` on slot conflict) |
| `GET /api/appointments/:id` | ✅ **Done** | Owner/Admin |
| `PATCH /api/appointments/:id` | ✅ **Done** | Patient reschedule (returns `pending`) |
| `POST /api/appointments/:id/cancellation-requests` | ✅ **Done** | Patient (`cancellation_requested`) |
| `PUT /api/appointments/:id/cancellation-requests` | ✅ **Done** | Admin (`{approved}`) |
| `DELETE /api/appointments/:id` | ✅ **Done** | Owner/Admin (immediate delete) |
| `PUT /api/appointments/:id/approve` | ✅ **Done** | Admin |
| `PUT /api/appointments/:id/reject` | ✅ **Done** | Admin |
| `PUT /api/appointments/:id/complete` | ✅ **Done** | Doctor |

### 4. Doctors

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/doctors/directory` | ✅ **Done** | Auth User (Pagination & filters) |
| `GET /api/doctors` | ✅ **Done** | Auth User (Safe DTO) |
| `GET /api/doctors/:id` | ✅ **Done** | Auth User |
| `GET /api/doctors/:id/availability` | ✅ **Done** | Auth User (`from`, `to`, max 31 days) |
| `PUT /api/doctors/:id/favorite` | ✅ **Done** | Patient (`204`) |
| `DELETE /api/doctors/:id/favorite` | ✅ **Done** | Patient (`204`) |
| `GET /api/doctors/me` | ✅ **Done** | Doctor |
| `PUT /api/doctors/me` | ✅ **Done** | Doctor |
| `GET /api/doctors/:id/admin` | ✅ **Done** | Admin (profile and editable contact details) |
| `POST /api/doctors` | ✅ **Done** | Admin |
| `PUT /api/doctors/:id` | ✅ **Done** | Admin |
| `DELETE /api/doctors/:id` | ✅ **Done** | Admin (profile only). Returns `409` when appointments, schedules, or clinical notes still reference the doctor. |

### 5. Medical Records

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/medical-records` | ✅ **Done** | Doctor/Patient (Scoped) |
| `GET /api/medical-records/patient/:id` | ✅ **Done** | Doctor/Admin |
| `POST /api/medical-records` | ✅ **Done** | Doctor |
| `GET /api/medical-records/:id` | ✅ **Done** | Owner/Doctor |
| `PUT /api/medical-records/:id` | ✅ **Done** | Doctor (Owner)/Admin |
| `DELETE /api/medical-records/:id` | ✅ **Done** | Admin |

### 6. Clinical Notes (Internal)

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/clinical-notes` | ✅ **Done** | Doctor (Own)/Admin |
| `POST /api/clinical-notes` | ✅ **Done** | Doctor |
| `GET /api/clinical-notes/:id` | ✅ **Done** | Doctor |
| `PUT /api/clinical-notes/:id` | ✅ **Done** | Doctor (Own)/Admin |
| `DELETE /api/clinical-notes/:id` | ✅ **Done** | Admin |

### 7. Schedules

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/schedules` | ✅ **Done** | Auth User |
| `POST /api/schedules` | ✅ **Done** | Doctor |
| `PUT /api/schedules/:id` | ✅ **Done** | Doctor |
| `DELETE /api/schedules/:id` | ✅ **Done** | Doctor |

### 8. Health Updates (Tracker)

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/health-updates` | ✅ **Done** | Patient/Doctor |
| `POST /api/health-updates` | ✅ **Done** | Patient |
| `DELETE /api/health-updates/:id` | ✅ **Done** | Owner/Admin |

### 9. Messaging

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/messages` | ✅ **Done** | Auth User (`peerId`, `limit`, `page`) |
| `GET /api/messages/conversations` | ✅ **Done** | Auth User (Inbox & search `q`) |
| `POST /api/messages` | ✅ **Done** | Auth User |
| `PUT /api/messages/:id/read` | ✅ **Done** | Recipient |
| `DELETE /api/messages/:id` | ✅ **Done** | Sender/Admin |

### 10. Analytics

| Endpoint | Status | Access |
| --- | --- | --- |
| `GET /api/analytics/dashboard` | ✅ **Done** | Admin |
| `GET /api/analytics/appointments` | ✅ **Done** | Admin |
| `GET /api/analytics/doctors` | ✅ **Done** | Admin |
| `GET /api/analytics/health` | ✅ **Done** | Admin |

### 11. System & Files

| Endpoint | Status | Access |
| --- | --- | --- |
| `POST /api/upload` | ✅ **Done** | Auth User |
| `GET /api/documents` / `history` / `:id/download` | ✅ **Done** | Patient/Staff (multipart upload, update, delete) |
| `GET /api/lab-results` / `:id` / `:id/pdf` | ✅ **Done** | Patient/Staff |
| `GET /api/notifications` & `PUT /api/notifications/:id/read` | ✅ **Done** | Patient |
| `GET /api/care-plan` & `PUT /api/care-plan/:recordId/:medicationId/taken` | ✅ **Done** | Patient |
| `GET /api/help-center` | ✅ **Done** | Auth User |
| `GET /api/system-alerts` | ✅ **Done** | Admin |
| `POST /api/system-alerts/:id/resolve` | ✅ **Done** | Admin |
| `GET /api/ai/health` & `POST /api/ai/triage` | ✅ **Live (Sidecar)** | Routed by Nginx to `hospitaly-ai` (Bearer JWT passthrough) |

---

## 📋 Remaining Tasks Checklist

### 🔴 Critical (Must Have)

> **Status:** 🎉 **100% COMPLETE**

### 🟠 High Priority

> **Status:** 🎉 **100% COMPLETE**

### 🟡 Medium Priority

> **Status:** 🎉 **100% COMPLETE**

### 🟢 Low Priority (Optional)

* [ ] `POST /api/auth/forgot-password` (Pending: Requires SMTP/Email Service integration)

---
## iOS Patient App Contract

This section mirrors the Vapor and Nginx-routed endpoints consumed by the Hospitaly iOS app. All endpoints below require `Authorization: Bearer <token>`, except `POST /api/auth/login`, `POST /api/auth/register`, `POST /api/auth/apple`, and health checks. Clinic dates use `YYYY-MM-DD` and local times use `HH:mm` in `Asia/Jakarta`. JSON timestamps use ISO 8601. `practice.fee` is stored in whole units of `practice.currency` (for example, `125000` for IDR).

| Screen / Flow | Contract |
| --- | --- |
| Auth & Sign in with Apple | `POST /api/auth/login` (email/password) and `POST /api/auth/apple` (identity token, SHA-256 nonce, optional name) return a 24h JWT. `GET /api/users/me` includes `supportsPasswordChange` so Apple-only accounts hide password change. |
| Doctor Search List | `GET /api/doctors?q=&specialty=&favorites=true`. Returns `userId`, `avatarURL`, `reviewCount`, `totalPatients`, `practice`, `isFavorite`, and `nextAvailable` within 14 days. `PUT`/`DELETE /api/doctors/:id/favorite` return `204`. |
| Our Specialists (iOS) | `GET /api/doctors/directory?page=1&limit=10&q=&specialty=&favorites=true&available=true`. Defaults: page `1`, limit `10` (bounds: page `1–10,000`, limit `1–100`). Returns `{doctors,total,specialties}` with directory-wide specialty options. Ordered by name then ID. |
| Doctor Details | `GET /api/doctors/:id` returns profile. `GET /api/schedules?doctorId=…` returns weekly hours. `GET /api/doctors/:id/availability?from=…&to=…` accepts up to 31 inclusive days and returns `{date,time,endTime,available}` per 30-min slot. |
| Booking & Confirmation | `POST /api/appointments` with `{doctorId,date,time,reason,complaints?}`. Returns `endTime`, `referenceNumber`, doctor, and `pending` status. Optional `Idempotency-Key` header prevents duplicate bookings on retry. Occupied slots return `409`. |
| Manage Appointment & Home | `GET /api/appointments?status=…`, `GET /api/appointments/:id`, and `PATCH /api/appointments/:id` with `{date,time}` (resets status to `pending`). Upcoming/History tabs use `date`, `time`, and `status`. |
| Cancel Appointment | `POST /api/appointments/:id/cancellation-requests` with `{reason,note?}` sets `cancellation_requested`. Admin reviews via `PUT` with `{approved}` (`cancelled` releases slot; decline restores prior status). `DELETE /api/appointments/:id` performs immediate deletion. |
| Notifications & Settings | `GET /api/notifications?unread=true`, `PUT /api/notifications/:id/read`, `GET`/`PUT /api/users/me/notification-settings` (`{appointmentUpdates}`). |
| Medical Records & Diagnosis | `GET /api/medical-records?q=&type=diagnosis|vaccination`. `GET /api/medical-records/:id` includes appointment, doctor, severity, symptoms, and structured medications. `GET /api/medical-records/:id/documents` lists clinical attachments. |
| Lab Results | `GET /api/lab-results`, `GET /api/lab-results/:id`, `GET /api/lab-results/:id/pdf` (requires JWT when linked to a clinical PDF). |
| Documents & BPJS | `GET /api/documents`, `GET /api/documents/history`, `POST /api/documents` (multipart `name`, `category`, `file`, `cardNumber?`), `PUT /api/documents/:id` (JSON metadata or multipart replacement), `DELETE /api/documents/:id` (`204`), `GET /api/documents/:id/download`. Patient uploads accept PDF/JPEG/PNG up to 5 MiB. |
| Health Tracker | `GET /api/health-updates?from=&to=&metric=&limit=&page=`, `GET /api/health-updates/:id`, `POST /api/health-updates` (`date`, `measuredAt?`, `bloodPressure`, `heartRate`, or `weight`). |
| Today’s Care Plan | `GET /api/care-plan?date=…`, `PUT /api/care-plan/:recordId/:medicationId/taken` with `{date,time}`. |
| Messages | `GET /api/messages/conversations?q=…`, `GET /api/messages?peerId=…&limit=…&page=…`, `POST /api/messages` (`{receiverId,content}` where `receiverId` is `Doctor.userId`), `PUT /api/messages/:id/read`. |
| Profile | `GET`/`PUT /api/users/me` (`avatarURL`, `patientNumber` prefixed with `PS-`), `GET /api/help-center`. |
| Care Assistant (AI Sidecar) | `GET /api/ai/health` and `POST /api/ai/triage` (routed by Nginx to `hospitaly-ai` with `60s` timeout and Bearer JWT passthrough). Request: `{message, conversation_id?, history?}`. Response includes `triage_level`, hydrated `recommended_doctors`, `citations`, optional verified `booking_draft` (`Cash at Hospital` + `idempotency_key`), and optional verified `cancellation_draft`. Confirmed writes execute directly from iOS against Vapor (`POST /api/appointments` and `POST /api/appointments/:id/cancellation-requests`). |

For existing databases, run `swift run rumahsakit migrate --yes` once before starting updated replicas. Under Docker Compose, run `docker compose run --rm app-1 migrate --env production --yes` after MySQL is healthy.
