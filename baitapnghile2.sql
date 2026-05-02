CREATE DATABASE SchoolDB;
USE SchoolDB;

-- Bảng giảng viên
CREATE TABLE teachers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) CHECK (salary >= 0)
);

-- Bảng khóa học
CREATE TABLE courses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    teacher_id INT,
    credits INT CHECK (credits > 0),
    tuition_fee DECIMAL(10,2) CHECK (tuition_fee >= 0),

    FOREIGN KEY (teacher_id) REFERENCES teachers(id)
);

-- Bảng sinh viên
CREATE TABLE students (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender ENUM('Male', 'Female', 'Other')
);

-- Bảng đăng ký
CREATE TABLE enrollments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    date DATE,
    score DECIMAL(4,2),

    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (course_id) REFERENCES courses(id)
);

INSERT INTO teachers (full_name, salary) VALUES
('Nguyen Van A', 1000),
('Tran Thi B', 1200),
('Le Van C', 1100);

INSERT INTO courses (course_name, teacher_id, credits, tuition_fee) VALUES
('IT Basic', 1, 3, 300),
('IT Advanced', 1, 4, 500),
('Database Systems', 2, 3, 400),
('English', 3, 2, 200),
('Math', 2, 3, 350),
('Soft Skills', NULL, 2, 150); -- chưa phân công GV

INSERT INTO enrollments (student_id, course_id, date, score) VALUES
(1,1,'2025-01-01',8),
(2,1,'2025-01-02',7),
(3,2,'2025-01-03',9),
(4,2,'2025-01-04',6),
(5,3,'2025-01-05',8.5),
(6,3,'2025-01-06',7.5),
(7,4,'2025-01-07',9),
(8,4,'2025-01-08',NULL), -- chưa thi
(9,5,'2025-01-09',6),
(10,5,'2025-01-10',NULL), -- chưa thi
(1,2,'2025-01-11',8),
(2,3,'2025-01-12',7),
(3,4,'2025-01-13',8),
(4,5,'2025-01-14',9),
(5,6,'2025-01-15',7);

UPDATE teachers
SET salary = salary * 1.10
WHERE id IN (
    SELECT DISTINCT teacher_id
    FROM courses
    WHERE course_name LIKE '%IT%'
);

SELECT c.course_name,t.full_name AS teacher_name
FROM courses c
LEFT JOIN teachers t ON c.teacher_id = t.id;
    
SELECT *
FROM students
WHERE YEAR(date_of_birth) = 2005;

INSERT INTO courses (course_name, teacher_id, credits, tuition_fee)
VALUES ('Lập trình Web', 1, 3, 400);

SELECT s.id AS student_id,s.full_name,e.score
FROM enrollments e
JOIN students s ON e.student_id = s.id
JOIN courses c ON e.course_id = c.id
WHERE c.course_name = 'Lập trình Web'
ORDER BY e.score DESC;

SELECT t.full_name AS teacher_name,COUNT(c.id) AS total_courses
FROM teachers t
LEFT JOIN courses c ON t.id = c.teacher_id
GROUP BY t.id, t.full_name;

SELECT c.course_name,COUNT(e.student_id) AS total_students,c.tuition_fee,COUNT(e.student_id) * c.tuition_fee AS revenue
FROM courses c
LEFT JOIN enrollments e ON c.id = e.course_id
GROUP BY c.id, c.course_name, c.tuition_fee;

SELECT s.full_name,COUNT(e.course_id) AS total_courses
FROM students s
JOIN enrollments e ON s.id = e.student_id
GROUP BY s.id, s.full_name
HAVING COUNT(e.course_id) >= 3;

SELECT c.course_name,AVG(e.score) AS avg_score
FROM courses c
JOIN enrollments e ON c.id = e.course_id
WHERE e.score IS NOT NULL
GROUP BY c.id, c.course_name
HAVING AVG(e.score) < 5.0;
