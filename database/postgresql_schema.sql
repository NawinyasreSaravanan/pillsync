-- PillSync PostgreSQL 15+ Relational Schema (Milestone 1-4)
-- Usage:
--   createdb pillsync
--   psql -d pillsync -f database/postgresql_schema.sql

CREATE TABLE IF NOT EXISTS roles (
  id SERIAL PRIMARY KEY,
  name VARCHAR(32) NOT NULL UNIQUE,
  description VARCHAR(200)
);

INSERT INTO roles (name, description) VALUES
  ('patient', 'Patient managing personal medicines, schedules, and reminders'),
  ('caregiver', 'Caregiver or clinician monitoring assigned patients and alert settings'),
  ('admin', 'Platform administrator managing user accounts and caregiver assignments')
ON CONFLICT (name) DO NOTHING;

CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(180) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(32) NOT NULL DEFAULT 'patient',
  phone VARCHAR(40),
  avatar_color VARCHAR(24) NOT NULL DEFAULT '#0F766E',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_users_role ON users (role);

CREATE TABLE IF NOT EXISTS caregiver_profiles (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(180) NOT NULL,
  phone VARCHAR(40),
  specialization VARCHAR(120) DEFAULT 'Medication Care',
  notes TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS patient_profiles (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id) ON DELETE SET NULL,
  caregiver_id INT REFERENCES users(id) ON DELETE SET NULL,
  full_name VARCHAR(120) NOT NULL,
  age INT,
  date_of_birth VARCHAR(24),
  phone VARCHAR(40),
  email VARCHAR(180),
  relationship_label VARCHAR(64) NOT NULL DEFAULT 'Self',
  primary_condition VARCHAR(120) NOT NULL DEFAULT 'General Wellness',
  emergency_contact VARCHAR(160),
  notes TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS health_conditions (
  id SERIAL PRIMARY KEY,
  patient_id INT NOT NULL REFERENCES patient_profiles(id) ON DELETE CASCADE,
  condition_name VARCHAR(140) NOT NULL,
  notes TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_hc_patient ON health_conditions (patient_id);

CREATE TABLE IF NOT EXISTS medications (
  id SERIAL PRIMARY KEY,
  patient_id INT NOT NULL REFERENCES patient_profiles(id) ON DELETE CASCADE,
  name VARCHAR(140) NOT NULL,
  medicine_type VARCHAR(40) NOT NULL DEFAULT 'Tablet',
  dosage VARCHAR(64) NOT NULL,
  condition_category VARCHAR(64) NOT NULL DEFAULT 'General Wellness',
  initial_quantity DOUBLE PRECISION NOT NULL DEFAULT 30,
  remaining_stock DOUBLE PRECISION NOT NULL DEFAULT 30,
  unit VARCHAR(32) NOT NULL DEFAULT 'tablets',
  qty_per_dose DOUBLE PRECISION NOT NULL DEFAULT 1,
  frequency_per_day INT NOT NULL DEFAULT 1,
  schedule_slots VARCHAR(80) NOT NULL DEFAULT 'morning',
  morning_time VARCHAR(10) NOT NULL DEFAULT '08:00',
  afternoon_time VARCHAR(10) NOT NULL DEFAULT '13:30',
  night_time VARCHAR(10) NOT NULL DEFAULT '21:00',
  start_date VARCHAR(24),
  end_date VARCHAR(24),
  repeat_days VARCHAR(64) NOT NULL DEFAULT 'Daily',
  instructions VARCHAR(255),
  prescription_expiry VARCHAR(32),
  lead_time_days INT NOT NULL DEFAULT 5,
  ocr_source_text TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_meds_patient ON medications (patient_id);

CREATE TABLE IF NOT EXISTS dose_logs (
  id SERIAL PRIMARY KEY,
  medication_id INT NOT NULL REFERENCES medications(id) ON DELETE CASCADE,
  patient_id INT NOT NULL REFERENCES patient_profiles(id) ON DELETE CASCADE,
  scheduled_date VARCHAR(16) NOT NULL,
  slot VARCHAR(24) NOT NULL,
  scheduled_time VARCHAR(10) NOT NULL DEFAULT '08:00',
  status VARCHAR(24) NOT NULL DEFAULT 'pending',
  action_at TIMESTAMP,
  quantity_taken DOUBLE PRECISION NOT NULL DEFAULT 0,
  notes VARCHAR(255)
);
CREATE INDEX IF NOT EXISTS idx_dose_med ON dose_logs (medication_id);
CREATE INDEX IF NOT EXISTS idx_dose_patient_date ON dose_logs (patient_id, scheduled_date);

CREATE TABLE IF NOT EXISTS notification_logs (
  id SERIAL PRIMARY KEY,
  patient_id INT NOT NULL REFERENCES patient_profiles(id) ON DELETE CASCADE,
  recipient_user_id INT REFERENCES users(id) ON DELETE SET NULL,
  medication_id INT REFERENCES medications(id) ON DELETE SET NULL,
  alert_type VARCHAR(32) NOT NULL,
  channel VARCHAR(24) NOT NULL DEFAULT 'push',
  title VARCHAR(160) NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_notif_patient ON notification_logs (patient_id);

CREATE TABLE IF NOT EXISTS notification_settings (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  push_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  email_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  sms_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  low_stock_threshold_days INT NOT NULL DEFAULT 5,
  caregiver_escalation_minutes INT NOT NULL DEFAULT 45,
  morning_window VARCHAR(10) NOT NULL DEFAULT '08:00',
  afternoon_window VARCHAR(10) NOT NULL DEFAULT '13:30',
  night_window VARCHAR(10) NOT NULL DEFAULT '21:00'
);

CREATE TABLE IF NOT EXISTS audit_logs (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id) ON DELETE SET NULL,
  user_email VARCHAR(180),
  user_role VARCHAR(32),
  action VARCHAR(64) NOT NULL,
  resource VARCHAR(80) NOT NULL,
  details TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_audit_action ON audit_logs (action);
CREATE INDEX IF NOT EXISTS idx_audit_user ON audit_logs (user_id);
