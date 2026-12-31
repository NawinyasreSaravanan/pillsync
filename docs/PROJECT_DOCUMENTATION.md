# PillSync — Project Documentation & Completion Matrix

**Title:** PillSync: Intelligent Medicine Reminder and Medication Tracking Platform

---

## 1. Architecture Overview

PillSync follows a modular full-stack architecture with strict Role-Based Access Control (RBAC):

- **Frontend Web Client:** HTML5 + Tailwind CSS v4 + Vanilla JavaScript (`index.html`, `src/index.css`, `src/main.js`, `src/js/views/*`). Supports Light/Dark mode, responsive sticky sidebar navigation, interactive SVG trend/area charts with tooltips, monthly adherence calendar, and slide-over medicine/user inspectors.
- **API & Gateway Layer:** Express proxy (`server.ts`) + Python Flask REST API (`backend/app.py`) with HS256 JWT authentication, role enforcement (`patient`, `caregiver`, `admin`), sliding-window auth rate limiting, security headers (`X-Content-Type-Options`, `Referrer-Policy`), and audit logging.
- **Database Layer:** SQLAlchemy ORM (`backend/models.py`) supporting:
  - **MySQL 8.x** (`database/mysql_schema.sql`)
  - **PostgreSQL 15+** (`database/postgresql_schema.sql`)
  - **SQLite** (development/testing fallback)
- **OCR Service:** Dual-mode pipeline (`backend/ocr_service.py` using Tesseract OCR CLI + Pillow preprocessing, with client-side `tesseract.js` fallback in `src/js/views/ocrView.js`).
- **AI Refill Prediction & Expiry Engine:** Adherence-adjusted consumption model (`backend/refill_engine.py` + standalone Java 17 implementation in `java/RefillPredictor.java`).
- **Scheduling & Notifications:**
  - In-app smart reminders (`morning`, `afternoon`, `night`, `Daily`, `Selected Days`, `Alternate Days`)
  - Optional **Google Calendar OAuth2 sync** (`backend/google_calendar.py`)
  - Optional **SMTP Email Delivery** (`backend/email_service.py`) for refill, prescription expiry, course-ending, missed-dose, and emergency alerts
  - **6-hour background alert monitor daemon** inside `backend/app.py`
  - Standalone **Java 17 Reminder Scheduler** (`java/ReminderScheduler.java`)
- **DevOps & CI/CD:** `Dockerfile`, `docker-compose.yml`, `.dockerignore`, and `.github/workflows/ci.yml`.

---

## 2. Module Completion Matrix (Milestones 1–4)

| Module | Scope | Status | Primary Files |
| --- | --- | --- | --- |
| 1. Auth & RBAC | JWT login/register, password hashing, session persistence, 3 roles, audit logs, Google OAuth2 Calendar sync | Complete | `backend/auth.py`, `backend/app.py`, `src/js/views/authView.js`, `backend/google_calendar.py` |
| 2. Profiles & Medication Mgmt | Patient & caregiver profiles, conditions, CRUD, dosage schedules, multiple family/assigned profiles | Complete | `src/js/views/profileView.js`, `src/js/views/medicinesView.js`, `src/js/views/scheduleView.js` |
| 3. Medicine Upload & OCR | Drag-and-drop image upload, Tesseract OCR, multi-medicine parsing, editable checklist, transfer to schedule | Complete | `backend/ocr_service.py`, `src/js/views/ocrView.js` |
| 4. Smart Reminder System | Morning/Afternoon/Night, Daily/Selected/Alternate Days, Taken/Missed/Snooze/Undo, push/email/SMS prefs | Complete | `src/js/views/pillboxView.js`, `src/js/views/scheduleView.js`, `java/ReminderScheduler.java` |
| 5. Adherence Tracking | Taken/missed history, monthly calendar, weekly (7d) & monthly (30d) reports, streaks, circadian slot analysis | Complete | `src/js/views/historyView.js`, `src/js/views/analyticsView.js` |
| 6. AI Refill Prediction Engine | Remaining stock, adherence-adjusted daily rate, depletion date, recommended refill date, low-stock alerts | Complete | `backend/refill_engine.py`, `java/RefillPredictor.java`, `src/js/views/pillboxView.js` |
| 7. Disease-Based Organization | Blood Pressure, Diabetes, Thyroid, Antibiotics, Vitamins, Heart Medications | Complete | `src/js/views/conditionsView.js` |
| 8. Smart Notifications & Alerts | Real-time reminders, refill alerts, missed-dose alerts, prescription expiry, course-ending alerts, emergency caregiver trigger | Complete | `src/js/views/alertsView.js`, `backend/email_service.py`, `backend/app.py` |
| 9. Dashboard & Analytics | Patient, Caregiver & Admin dashboards, 14-day Bars/Area chart, CSV export, audit logs, workload balancing | Complete | `src/js/views/patientDashboardView.js`, `src/js/views/caregiverDashboardView.js`, `src/js/views/adminView.js`, `src/js/views/analyticsView.js` |
| 10. Integration, Testing & Deployment | End-to-end API/RBAC tests (`pytest`), Postman collection, Docker + Compose, GitHub Actions CI, PostgreSQL & MySQL schemas | Complete | `backend/test_api.py`, `Dockerfile`, `docker-compose.yml`, `.github/workflows/ci.yml`, `docs/PillSync.postman_collection.json` |

---

## 3. Running Locally vs Docker

### Local Development
1. Configure `.env` from `.env.example`.
2. Initialize database using `database/mysql_schema.sql` (MySQL) or `database/postgresql_schema.sql` (PostgreSQL).
3. Install dependencies: `npm install` and `pip install -r backend/requirements.txt`.
4. Start app: `npm run dev` (serves `http://localhost:3000`).

### Docker Compose (Production-Ready)
```bash
docker compose up --build -d
```
Verify health: `curl http://localhost:3000/api/health`.

### Cloud Deployment Options
- **Render / Railway / Azure App Service / AWS ECS:** Deploy the root `Dockerfile`, set `DATABASE_URL`, `PILLSYNC_JWT_SECRET`, and optional `SMTP_*` environment variables.

---

## 4. Testing & Validation

- **TypeScript check:** `npm run lint`
- **Production frontend build:** `npm run build`
- **Python E2E / RBAC / Alerts / OCR / Analytics suite:**
  ```bash
  pytest backend/test_api.py -v
  ```
- **Java Scheduler & Refill Predictor compilation:**
  ```bash
  javac java/ReminderScheduler.java java/RefillPredictor.java
  java -cp java RefillPredictor
  ```
- **Postman:** Import `docs/PillSync.postman_collection.json` and set `baseUrl` = `http://localhost:3000/api`.

---

## 5. Performance & Verification Targets

- **API Health & CRUD Latency:** Verified local/container `/api/health` < 50 ms; indexed queries on `patient_id`, `scheduled_date`, `medication_id`, and `action`.
- **Alert Deduplication:** Verified zero duplicate `refill`, `expiry`, and `course_ending` alerts on repeated `/api/reminders/check-due` sweeps.
- **RBAC Isolation:** Automated tests verify HTTP `403` for unauthorized cross-role access on `/api/settings/notifications`, `/api/notifications/ping`, and `/api/admin/audit-logs`.
- **Demo Accounts:** Patient `anu@pillsync.health` (`Anu123!`), Caregiver `lily@pillsync.health` (`Lily123!`), Admin `priya@pillsync.health` (`Priya123!`).
