-- Idempotent demo doctor seed expansion for Hospitaly (RS Permata Sehat).
-- Adds 15 additional demo doctors (2-3 per major outpatient specialty) with varied
-- Mon-Sat schedules and IDR fees. Safe to run multiple times without duplicates.

START TRANSACTION;

SET @demo_pw := (SELECT password_hash FROM users WHERE role = 'doctor' LIMIT 1);

DROP TEMPORARY TABLE IF EXISTS tmp_seed_doctors;
CREATE TEMPORARY TABLE tmp_seed_doctors (
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(64) NOT NULL,
    specialty VARCHAR(255) NOT NULL,
    license VARCHAR(64) NOT NULL,
    experience INT NOT NULL,
    education VARCHAR(255) NOT NULL,
    bio VARCHAR(255) NOT NULL,
    room VARCHAR(32) NOT NULL,
    fee INT NOT NULL,
    rating DOUBLE NOT NULL,
    review_count INT NOT NULL,
    total_patients INT NOT NULL,
    days VARCHAR(255) NOT NULL,
    start_time VARCHAR(16) NOT NULL,
    end_time VARCHAR(16) NOT NULL
);

INSERT INTO tmp_seed_doctors VALUES
('Dr. Aris Pratama, Sp.JP', 'aris-demo-v2@example.test', '081200000201', 'Cardiology', 'STR-DEMO-201', 12, 'Universitas Indonesia', 'Cardiologist focused on preventive heart care, arrhythmia checks, and hypertension.', '201', 250000, 4.9, 88, 640, 'monday,wednesday,friday', '09:00', '12:00'),
('Dr. Sinta Dewi, Sp.JP', 'sinta-demo-v2@example.test', '081200000202', 'Cardiology', 'STR-DEMO-202', 9, 'Universitas Airlangga', 'Cardiologist experienced in heart palpitation screening and follow-up consultations.', '202', 225000, 4.8, 64, 490, 'tuesday,thursday,saturday', '10:00', '13:00'),
('Dr. Nadia Kusuma, Sp.A', 'nadia-peds-demo-v2@example.test', '081200000203', 'Pediatrics', 'STR-DEMO-203', 9, 'Universitas Gadjah Mada', 'Pediatrician specializing in childhood infections, fever evaluation, and growth monitoring.', '104', 200000, 4.8, 72, 580, 'monday,wednesday,friday', '08:30', '11:30'),
('Dr. Dimas Prakoso, Sp.A', 'dimas-peds-demo-v2@example.test', '081200000204', 'Pediatrics', 'STR-DEMO-204', 7, 'Universitas Diponegoro', 'Friendly pediatrician supporting immunizations, coughs, and routine child checkups.', '105', 175000, 4.7, 51, 410, 'tuesday,thursday,saturday', '09:00', '12:00'),
('Dr. Sari Lestari, Sp.PD', 'sari-im-demo-v2@example.test', '081200000205', 'Internal Medicine', 'STR-DEMO-205', 10, 'Universitas Indonesia', 'Internist focused on digestive issues, diabetes care, and adult metabolic health.', '301', 210000, 4.8, 77, 610, 'monday,wednesday,friday', '13:00', '16:00'),
('Dr. Hendro Wijaya, Sp.PD', 'hendro-im-demo-v2@example.test', '081200000206', 'Internal Medicine', 'STR-DEMO-206', 13, 'Universitas Padjadjaran', 'Senior internist managing chronic hypertension, gastritis, and preventive adult care.', '302', 230000, 4.9, 95, 780, 'tuesday,thursday,saturday', '09:00', '12:00'),
('Dr. Hendra Gunawan', 'hendra-gp-demo-v2@example.test', '081200000207', 'General Medicine', 'STR-DEMO-207', 6, 'Universitas Diponegoro', 'General practitioner for initial fever, flu, fatigue, and general wellness visits.', '101', 125000, 4.7, 62, 520, 'monday,tuesday,thursday,saturday', '08:00', '12:00'),
('Dr. Clara Anindita', 'clara-gp-demo-v2@example.test', '081200000208', 'General Medicine', 'STR-DEMO-208', 5, 'Universitas Indonesia', 'Primary care physician helping patients with everyday symptoms and specialist referrals.', '102', 120000, 4.8, 49, 430, 'monday,wednesday,friday,saturday', '13:00', '17:00'),
('Dr. Bagas Mahendra, Sp.S', 'bagas-neuro-demo-v2@example.test', '081200000209', 'Neurology', 'STR-DEMO-209', 11, 'Universitas Airlangga', 'Neurologist experienced in migraines, recurring headaches, vertigo, and nerve tingling.', '206', 240000, 4.8, 69, 530, 'monday,wednesday,friday', '10:00', '13:00'),
('Dr. Laila Rahmawati, Sp.S', 'laila-neuro-demo-v2@example.test', '081200000210', 'Neurology', 'STR-DEMO-210', 8, 'Universitas Gadjah Mada', 'Neurologist caring for sleep disorders, chronic tension headaches, and neuropathy.', '207', 215000, 4.7, 44, 360, 'tuesday,thursday,saturday', '13:00', '16:00'),
('Dr. Rani Wijaya, Sp.KK', 'rani-derm-demo-v2@example.test', '081200000211', 'Dermatology', 'STR-DEMO-211', 8, 'Universitas Padjadjaran', 'Dermatologist treating rashes, eczema, allergic reactions, and skin infections.', '209', 195000, 4.9, 81, 620, 'tuesday,thursday,saturday', '09:30', '12:30'),
('Dr. Maya Putri, Sp.THT-KL', 'maya-ent-demo-v2@example.test', '081200000212', 'ENT', 'STR-DEMO-212', 7, 'Universitas Indonesia', 'ENT specialist covering ear pain, sinusitis, sore throat, and allergy-related congestion.', '210', 185000, 4.8, 57, 440, 'monday,wednesday,friday', '14:00', '17:00'),
('Dr. Yuda Pratama, Sp.OT', 'yuda-ortho-demo-v2@example.test', '081200000213', 'Orthopedics', 'STR-DEMO-213', 10, 'Universitas Airlangga', 'Orthopedic specialist helping with joint pain, knee injuries, and lower back discomfort.', '303', 240000, 4.8, 66, 510, 'tuesday,thursday,saturday', '10:00', '13:00'),
('Dr. Dewi Kartika, Sp.OG', 'dewi-obgyn-demo-v2@example.test', '081200000214', 'Obstetrics & Gynecology', 'STR-DEMO-214', 9, 'Universitas Gadjah Mada', 'OB-GYN specialist providing prenatal checkups and reproductive health consultations.', '306', 230000, 4.8, 73, 560, 'monday,wednesday,friday', '09:00', '12:00'),
('Dr. Kevin Saputra, drg.', 'kevin-dent-demo-v2@example.test', '081200000215', 'Dentistry', 'STR-DEMO-215', 6, 'Universitas Indonesia', 'Dentist providing routine dental checkups, scaling, and toothache evaluation.', '108', 150000, 4.8, 58, 470, 'monday,wednesday,friday,saturday', '09:00', '12:30');

-- 1. Insert doctor user accounts idempotently
INSERT IGNORE INTO users (
    id, name, email, password_hash, role, phone, has_password, created_at, updated_at
)
SELECT
    UUID_TO_BIN(UUID()),
    s.name,
    s.email,
    @demo_pw,
    'doctor',
    s.phone,
    1,
    NOW(6),
    NOW(6)
FROM tmp_seed_doctors s
WHERE NOT EXISTS (
    SELECT 1 FROM users u WHERE u.email = s.email
);

-- 2. Insert doctor directory records idempotently
INSERT INTO doctors (
    id, user_id, name, email, phone, specialty, status, license,
    experience, education, bio, join_date, total_patients, rating,
    avatar_url, review_count, practice
)
SELECT
    UUID_TO_BIN(UUID()),
    u.id,
    s.name,
    s.email,
    s.phone,
    s.specialty,
    'active',
    s.license,
    s.experience,
    s.education,
    s.bio,
    '2026-01-15',
    s.total_patients,
    s.rating,
    NULL,
    s.review_count,
    JSON_OBJECT('name', 'RS Permata Sehat', 'room', s.room, 'fee', s.fee, 'currency', 'IDR')
FROM tmp_seed_doctors s
JOIN users u ON u.email = s.email
WHERE NOT EXISTS (
    SELECT 1 FROM doctors d WHERE d.email = s.email
);

-- 3. Insert weekly schedules idempotently
INSERT INTO schedules (
    id, doctor_id, day_of_week, start_time, end_time, is_available, created_at
)
SELECT
    UUID_TO_BIN(UUID()),
    d.id,
    day_ref.day_name,
    s.start_time,
    s.end_time,
    1,
    NOW(6)
FROM tmp_seed_doctors s
JOIN doctors d ON d.email = s.email
JOIN (
    SELECT 'monday' AS day_name UNION ALL
    SELECT 'tuesday' UNION ALL
    SELECT 'wednesday' UNION ALL
    SELECT 'thursday' UNION ALL
    SELECT 'friday' UNION ALL
    SELECT 'saturday'
) day_ref ON FIND_IN_SET(day_ref.day_name, s.days) > 0
WHERE NOT EXISTS (
    SELECT 1
    FROM schedules sc
    WHERE sc.doctor_id = d.id
      AND sc.day_of_week = day_ref.day_name
      AND sc.start_time = s.start_time
      AND sc.end_time = s.end_time
);

DROP TEMPORARY TABLE IF EXISTS tmp_seed_doctors;

COMMIT;
