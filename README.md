# PillSync — Medication Management, Scheduling & Reminder Platform

PillSync is built with:
- **Frontend**: Pure **HTML, CSS, Vanilla JavaScript** (`index.html`, `src/index.css`, `src/main.js`, `src/js/*`)
- **Backend**: **Python** (Flask + SQLAlchemy + PyMySQL) in `backend/`
- **Database**: **MySQL** (`database/mysql_schema.sql`) and **PostgreSQL** (`database/postgresql_schema.sql`) with SQLite fallback for quick local testing
- **Java Services**: Standalone **Java** reminder scheduler (`java/ReminderScheduler.java`) and refill predictor (`java/RefillPredictor.java`)
- **OCR**: Tesseract OCR (server CLI + `tesseract.js` browser worker)
- **DevOps & CI**: `Dockerfile`, `docker-compose.yml`, and GitHub Actions (`.github/workflows/ci.yml`)
- **Docs & API Collection**: `docs/PROJECT_DOCUMENTATION.md` and `docs/PillSync.postman_collection.json`

---

## Quick Start in VS Code

1. **Database Setup** (choose one):
   ```sql
   -- MySQL
   mysql -u root -p < database/mysql_schema.sql

   -- PostgreSQL
   psql -d pillsync -f database/postgresql_schema.sql
   ```
   Configure `.env` (copy from `.env.example`):
   ```env
   DATABASE_URL=mysql+pymysql://root:YOUR_PASSWORD@localhost:3306/pill
   PILLSYNC_JWT_SECRET=pillsync-local-secret
   ```
   *(Optional)* Add `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, and `SMTP_FROM` to enable automated email alerts.

2. **Install & Run**:
   ```powershell
   npm install
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1
   pip install -r backend/requirements.txt
   npm run dev
   ```
   Open `http://localhost:3000`.

3. **Run with Docker Compose**:
   ```powershell
   docker compose up --build -d
   ```

4. **Run Tests & Java Services (Optional)**:
   ```powershell
   pytest backend/test_api.py -v
   javac java/ReminderScheduler.java java/RefillPredictor.java
   java -cp java RefillPredictor
   java -cp java ReminderScheduler
   ```

---

## Starter Accounts (1 per Role)

- **Patient (Anu)**: `anu@pillsync.health` / `Anu123!`
- **Caregiver / Doctor (Dr. Lily)**: `lily@pillsync.health` / `Lily123!`
- **Admin (Priya)**: `priya@pillsync.health` / `Priya123!`
