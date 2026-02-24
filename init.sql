-- =========================
-- USERS
-- =========================
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    password_hash TEXT,
    created_at TIMESTAMP DEFAULT now()
);

-- =========================
-- DATASETS
-- =========================
CREATE TABLE IF NOT EXISTS datasets (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(150),
    file_path TEXT,
    total_rows INT,
    total_columns INT,
    status VARCHAR(50), -- UPLOADED, DETECTED, ANONYMIZED
    created_at TIMESTAMP DEFAULT now()
);

-- =========================
-- DATASET COLUMNS (Schema + PII detection)
-- =========================
CREATE TABLE IF NOT EXISTS dataset_columns (
    id SERIAL PRIMARY KEY,
    dataset_id INT REFERENCES datasets(id) ON DELETE CASCADE,
    column_name VARCHAR(100),
    data_type VARCHAR(50),
    pii_label VARCHAR(50),     -- PII / QUASI / SAFE
    confidence FLOAT,
    created_at TIMESTAMP DEFAULT now()
);

-- =========================
-- ANONYMIZATION RULES
-- =========================
CREATE TABLE IF NOT EXISTS anonymization_rules (
    id SERIAL PRIMARY KEY,
    dataset_id INT REFERENCES datasets(id) ON DELETE CASCADE,
    column_name VARCHAR(100),
    action VARCHAR(50),        -- NONE / MASK / HASH / GENERALIZE / DROP
    mode VARCHAR(50),          -- YEAR / AGE_BUCKET
    created_at TIMESTAMP DEFAULT now()
);

-- =========================
-- JOBS (Async processing)
-- =========================
CREATE TABLE IF NOT EXISTS jobs (
    id SERIAL PRIMARY KEY,
    dataset_id INT REFERENCES datasets(id) ON DELETE CASCADE,
    status VARCHAR(50),        -- PENDING / RUNNING / COMPLETED / FAILED
    error_message TEXT,
    started_at TIMESTAMP,
    completed_at TIMESTAMP
);

-- =========================
-- ANONYMIZED OUTPUT FILES
-- =========================
CREATE TABLE IF NOT EXISTS anonymized_outputs (
    id SERIAL PRIMARY KEY,
    job_id INT REFERENCES jobs(id) ON DELETE CASCADE,
    output_file_path TEXT,
    created_at TIMESTAMP DEFAULT now()
);

-- =========================
-- RISK REPORTS
-- =========================
CREATE TABLE IF NOT EXISTS risk_reports (
    id SERIAL PRIMARY KEY,
    dataset_id INT REFERENCES datasets(id) ON DELETE CASCADE,
    job_id INT REFERENCES jobs(id) ON DELETE CASCADE,
    risk_score INT,            -- 0–100
    risk_level VARCHAR(20),    -- LOW / MEDIUM / HIGH
    uniqueness_percent FLOAT,
    k_anonymity INT,
    quasi_identifiers TEXT,
    created_at TIMESTAMP DEFAULT now()
);

-- =========================
-- PDF REPORTS
-- =========================
CREATE TABLE IF NOT EXISTS reports (
    id SERIAL PRIMARY KEY,
    dataset_id INT REFERENCES datasets(id) ON DELETE CASCADE,
    report_path TEXT,
    created_at TIMESTAMP DEFAULT now()
);

-- =========================
-- SAMPLE DATA (OPTIONAL)
-- =========================

INSERT INTO users (name, email, password_hash)
VALUES ('Dhruva', 'dhruva@example.com', 'hashed_password');

INSERT INTO datasets (user_id, name, file_path, total_rows, total_columns, status)
VALUES (1, 'Customer Data', '/uploads/customers.csv', 1000, 6, 'UPLOADED');

INSERT INTO dataset_columns (dataset_id, column_name, data_type, pii_label, confidence)
VALUES
(1, 'name', 'TEXT', 'PII', 0.95),
(1, 'email', 'TEXT', 'PII', 0.98),
(1, 'age', 'INT', 'QUASI', 0.75),
(1, 'city', 'TEXT', 'QUASI', 0.70),
(1, 'salary', 'INT', 'SENSITIVE', 0.85),
(1, 'id', 'INT', 'SAFE', 0.99);

INSERT INTO anonymization_rules (dataset_id, column_name, action, mode)
VALUES
(1, 'email', 'MASK', NULL),
(1, 'age', 'GENERALIZE', 'AGE_BUCKET'),
(1, 'salary', 'DROP', NULL);

INSERT INTO jobs (dataset_id, status, started_at)
VALUES (1, 'COMPLETED', now());

INSERT INTO anonymized_outputs (job_id, output_file_path)
VALUES (1, '/outputs/customer_anonymized.csv');

INSERT INTO risk_reports (
    dataset_id,
    job_id,
    risk_score,
    risk_level,
    uniqueness_percent,
    k_anonymity,
    quasi_identifiers
)
VALUES (
    1,
    1,
    72,
    'MEDIUM',
    18.5,
    5,
    'age,city'
);

INSERT INTO reports (dataset_id, report_path)
VALUES (1, '/reports/customer_privacy_report.pdf');
