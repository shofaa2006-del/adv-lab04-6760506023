-- ============================================================================
-- รายวิชา: 05-104-223
-- ชื่อ-นามสกุล: Shofaa Masae | รหัสนักศึกษา: 6760506023
-- Database: lab04-shofaa (PostgreSQL on Dokploy)
-- ============================================================================

-- 1. สร้างตารางตามหลัก 3NF และกำหนด Constraints
CREATE TABLE students (
    student_id VARCHAR(15) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    major VARCHAR(50) NOT NULL DEFAULT 'Computer Engineering',
    gpa NUMERIC(3, 2) CHECK (gpa >= 0.00 AND gpa <= 4.00)
);

CREATE TABLE courses (
    course_code VARCHAR(15) PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INT NOT NULL CHECK (credits > 0 AND credits <= 6)
);

CREATE TABLE enrollments (
    enroll_id SERIAL PRIMARY KEY,
    student_id VARCHAR(15) NOT NULL,
    course_code VARCHAR(15) NOT NULL,
    semester VARCHAR(10) NOT NULL,
    grade NUMERIC(3, 2) CHECK (grade >= 0.00 AND grade <= 4.00),
    CONSTRAINT fk_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_course FOREIGN KEY (course_code) REFERENCES courses(course_code) ON DELETE RESTRICT,
    CONSTRAINT uq_enroll UNIQUE (student_id, course_code, semester)
);

-- 2. เพิ่มข้อมูลเริ่มต้น (INSERT)
INSERT INTO students (student_id, full_name, email, major, gpa) VALUES
('6760506023', 'Shofaa Masae', '6760506023@pnu.ac.th', 'Computer Engineering', 3.85),
('6760506001', 'Ananda Suksai', '6760506001@pnu.ac.th', 'Computer Engineering', 3.40),
('6760506002', 'Nattapong Jaidee', '6760506002@pnu.ac.th', 'Computer Engineering', 2.95),
('6760506003', 'Kanyarat Dee', '6760506003@pnu.ac.th', 'Computer Engineering', 3.60),
('6760506004', 'Phurin Meesuk', '6760506004@pnu.ac.th', 'Computer Engineering', 3.10),
('6760506005', 'Siriwan Kaew', '6760506005@pnu.ac.th', 'Computer Engineering', 3.75),
('6760506006', 'Thanakorn Wong', '6760506006@pnu.ac.th', 'Computer Engineering', 2.70),
('6760506007', 'Pimchanok Rak', '6760506007@pnu.ac.th', 'Computer Engineering', 3.50),
('6760506008', 'Wachira Bunsong', '6760506008@pnu.ac.th', 'Computer Engineering', 3.20),
('6760506009', 'Chutima Srisuk', '6760506009@pnu.ac.th', 'Computer Engineering', 3.90);

INSERT INTO courses (course_code, course_name, credits) VALUES
('05-104-223', 'Computer Engineering Hardware Lab', 1),
('05-104-201', 'Data Structures and Algorithms', 3),
('05-104-202', 'Database Systems', 3),
('05-104-203', 'Computer Networks', 3),
('05-104-204', 'Operating Systems', 3),
('05-104-205', 'Computer Architecture', 3),
('05-104-206', 'Object-Oriented Programming', 3),
('05-104-207', 'Microcontrollers and Embedded Systems', 3),
('05-104-208', 'Web Technologies', 3),
('05-104-209', 'Digital Image Processing', 3);

INSERT INTO enrollments (student_id, course_code, semester, grade) VALUES
('6760506023', '05-104-223', '1/2568', 4.00),
('6760506023', '05-104-201', '1/2568', 3.50),
('6760506023', '05-104-202', '1/2568', 4.00),
('6760506001', '05-104-223', '1/2568', 3.50),
('6760506001', '05-104-201', '1/2568', 3.00),
('6760506002', '05-104-223', '1/2568', 3.00),
('6760506003', '05-104-202', '1/2568', 3.50),
('6760506003', '05-104-203', '1/2568', 4.00),
('6760506004', '05-104-204', '1/2568', 3.00),
('6760506005', '05-104-205', '1/2568', 3.50),
('6760506006', '05-104-206', '1/2568', 2.50),
('6760506007', '05-104-207', '1/2568', 3.50);

-- 3. ทดสอบ Constraint Violation (คอมเมนต์ไว้เพื่อไม่ให้ขัดจังหวะตอนรันสคริปต์ทั้งหมด)
-- INSERT INTO enrollments (student_id, course_code, semester, grade) VALUES ('6799999999', '05-104-223', '1/2568', 4.00);
-- INSERT INTO students (student_id, full_name, email) VALUES ('6760506099', 'Test User', '6760506023@pnu.ac.th');
-- INSERT INTO courses (course_code, course_name, credits) VALUES ('05-104-999', 'Invalid Course', -3);

-- 4. ทดสอบ CRUD และ Transaction (ROLLBACK)
SELECT * FROM students WHERE student_id = '6760506023';
UPDATE students SET gpa = 3.95 WHERE student_id = '6760506001';
INSERT INTO courses VALUES ('05-104-998', 'Temp Course', 1);
DELETE FROM courses WHERE course_code = '05-104-998';

BEGIN;
UPDATE students SET gpa = 1.00 WHERE student_id = '6760506023';
ROLLBACK;

-- 5. การสืบค้นขั้นสูง (JOIN, GROUP BY/HAVING, CTE, VIEW)
SELECT s.student_id, s.full_name, c.course_code, c.course_name, e.grade
FROM students s
LEFT JOIN enrollments e ON s.student_id = e.student_id
LEFT JOIN courses c ON e.course_code = c.course_code
ORDER BY s.student_id;

SELECT s.student_id, s.full_name, COUNT(e.course_code) AS total_courses, SUM(c.credits) AS total_credits
FROM students s
INNER JOIN enrollments e ON s.student_id = e.student_id
INNER JOIN courses c ON e.course_code = c.course_code
GROUP BY s.student_id, s.full_name
HAVING COUNT(e.course_code) >= 2;

WITH high_achievers AS (
    SELECT student_id, full_name, gpa FROM students WHERE gpa >= 3.50
)
SELECT h.student_id, h.full_name, h.gpa, COUNT(e.enroll_id) AS enrolled_count
FROM high_achievers h
LEFT JOIN enrollments e ON h.student_id = e.student_id
GROUP BY h.student_id, h.full_name, h.gpa;

CREATE VIEW vw_student_transcript AS
SELECT s.student_id, s.full_name, c.course_code, c.course_name, c.credits, e.semester, e.grade
FROM students s
INNER JOIN enrollments e ON s.student_id = e.student_id
INNER JOIN courses c ON e.course_code = c.course_code;

SELECT * FROM vw_student_transcript;

-- 6. สร้างข้อมูลจำลอง 1,000 แถว (generate_series) และสร้าง Index
INSERT INTO students (student_id, full_name, email, major, gpa)
SELECT 
    '6799' || LPAD(gs::text, 6, '0'),
    'Student Mock ' || gs,
    'mock' || gs || '@pnu.ac.th',
    CASE WHEN gs % 2 = 0 THEN 'Computer Engineering' ELSE 'Information Technology' END,
    ROUND((RANDOM() * 2.00 + 2.00)::numeric, 2)
FROM generate_series(1, 1000) AS gs;

CREATE INDEX idx_students_full_name ON students(full_name);
EXPLAIN ANALYZE SELECT * FROM students WHERE full_name = 'Student Mock 850';