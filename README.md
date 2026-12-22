# ปฏิบัติการฐานข้อมูล PostgreSQL บน Dokploy (รายวิชา 05-104-223)

- **ชื่อ-นามสกุล:** Shofaa Masae
- **รหัสนักศึกษา:** 6760506023
- **Database Name:** `lab04-shofaa` (Port: `27231`)

## โครงสร้างฐานข้อมูล (3NF)
1. **`students`**: เก็บข้อมูลนักศึกษา (`student_id` PK, `email` UNIQUE, `gpa` CHECK 0.00–4.00)
2. **`courses`**: เก็บข้อมูลรายวิชา (`course_code` PK, `credits` CHECK 1–6)
3. **`enrollments`**: เก็บประวัติการลงทะเบียน (`enroll_id` PK, `student_id` FK ON DELETE CASCADE, `course_code` FK ON DELETE RESTRICT, UNIQUE `(student_id, course_code, semester)`)

## สิ่งที่ดำเนินการในปฏิบัติการนี้
- ออกแบบและสร้างตารางตามหลัก 3NF พร้อม Constraints ครบถ้วน
- ทดสอบการทำงานของ Constraint Violation (Foreign Key, UNIQUE, CHECK)
- ทดสอบคำสั่ง CRUD และการทำงานของ Transaction (`BEGIN` / `ROLLBACK`)
- เขียนคำสั่งสืบค้นขั้นสูงด้วย `LEFT JOIN`, `GROUP BY / HAVING`, `CTE (WITH)` และสร้าง View (`vw_student_transcript`)
- สร้างข้อมูลทดสอบจำนวน 1,000 แถวด้วย `generate_series` และเพิ่มประสิทธิภาพการค้นหาด้วย `INDEX` พร้อมวัดผลด้วย `EXPLAIN ANALYZE`