# Hospitaly Backend API (`be-rumahsakit-swift`)

Hospital patient and management REST API for **RS Permata Sehat (Hospitaly)** built with **Swift Vapor 4**, **Fluent ORM**, and **MySQL 8.0**, supporting **patient**, **doctor**, and **admin** roles.

> **Status:** Active Demo / Portfolio Backend (not audited for clinical production; TLS/domain, secrets manager, and automated DB backups are pending).

## Key Features

| Area | Status | Notes |
| --- | :---: | --- |
| Authentication | Done | Email/password JWT (24h HS256), Sign in with Apple (`POST /api/auth/apple`), registration, logout, and password change (`POST /api/auth/forgot-password` pending SMTP) |
| RBAC | Done | `patient`, `doctor`, and `admin` route scoping |
| Doctor Directory | Done | Paginated `GET /api/doctors/directory`, specialty/availability filters, favorites, weekly schedules, and 30-min availability slots |
| Appointments | Done | Booking (`Idempotency-Key`, `409` on conflict), rescheduling, approval/rejection, completion, and admin-reviewed cancellation requests |
| Notifications & Care Plan | Done | In-app appointment notifications, notification preferences, and daily medication dose tracking |
| Records, Lab & Documents | Done | Medical records, published lab results/PDFs, patient document uploads (PDF/JPEG/PNG up to 5 MiB) with history and deletion |
| Health Tracker & Messaging | Done | Blood pressure, heart rate, and weight logs; inbox search, paged threads, send, and read status |
| Admin & Analytics | Done | Dashboard metrics, doctor CRUD (with upload and `409` relational delete protection), and system alerts |
| AI Sidecar Routing | Done | Nginx routes `/api/ai/*` (`60s` proxy timeout) to `hospitaly-ai` with Bearer JWT passthrough |

## Getting Started (Local)

### Prerequisites
- Swift 6.1+ (or 5.9+ toolchain matching `Package.swift`)
- Docker Desktop (for MySQL 8.0)

### Run Locally
1. Start database:
   ```bash
   docker compose up -d db
   ```
2. Run migrations:
   ```bash
   swift run rumahsakit migrate --yes
   ```
   *(Existing Docker Compose stack: `docker compose run --rm app-1 migrate --env production --yes`)*
3. Optional demo doctor seed (`26` doctors, `14` specialties, `82` schedules, idempotent):
   ```bash
   mysql -h 127.0.0.1 -P 3306 -u root -p rumahsakit < deploy/azure/seed-demo-doctors.sql
   ```
4. Start server:
   ```bash
   swift run
   ```
   The API listens on `http://localhost:8080` (or `:8081` behind Docker Compose / Nginx).

## API Contract & Verification

- Full endpoint reference and iOS contract: [iOS Patient App Contract](API_SPEC.md#ios-patient-app-contract)
- HTTP contract tests: [Tests/hurl/README.md](Tests/hurl/README.md)
- Load & failover benchmarks (`k6`):
  - `Tests/k6-api-and-ai.js` (read-only API + AI health/auth-gate benchmark; `BASE_URL` env var)
  - `Tests/k6-hybrid-failover.js` (3-node hybrid failover test; `BASE_URL` env var)

## Deployment & Observability Architecture (Demo)

- **Multi-Arch CI/CD:** `.github/workflows/deploy.yml` builds native `linux/amd64` (`ubuntu-latest`) and `linux/arm64` (`ubuntu-24.04-arm`) GHCR images, merges the manifest, and rolls out VM1 & VM2 over SSH.
- **3-Node Hybrid HA:** `app-1` (primary Azure VM) + `app-2` (secondary Azure VM) + `app-3` (optional local Mac `arm64` Docker backup node via `deploy/azure/docker-compose.local-backup.yml` and SSH reverse tunnel).
- **Persistent Uploads:** Per-VM Docker named volume `uploads_data:/app/Public/uploads` (not yet shared cross-VM object storage).
- **Monitoring:** `deploy/azure/prometheus.yml` scrapes 6 IP-free Blackbox targets (`nginx-gateway`, `vm1-primary`, `vm2-secondary`, `mac-local-backup`, `ai-ops-sidecar`, `nginx-ai-route`) visualized in Grafana.

Never commit `.env`, `.pem` files, JWT secrets, or raw demo VPS IPs.

## Tech Stack

- **Language & Framework:** Swift 6.1, Vapor 4, Fluent ORM
- **Database:** MySQL 8.0
- **Auth:** JWT (HS256), Sign in with Apple (`vapor/jwt`)
- **Infra:** Docker Compose, Nginx, GitHub Actions (multi-arch GHCR), Prometheus, Blackbox Exporter, Grafana, `k6`, Hurl
