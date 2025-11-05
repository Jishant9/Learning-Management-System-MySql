-- Database for LMS
CREATE DATABASE LMS;
-- LMS database
USE LMS;

-- Student Table
CREATE TABLE Student (
    student_id Int PRIMARY KEY AUTO_INCREMENT,          
    first_name VARCHAR(50) NOT NULL,                    
    last_name Varchar(50),                             
    email VARCHAR(100) UNIQUE,                         
    dob date,                                           
    gender CHAR(1) CHECK (gender IN ('M','F')),-- gender restricted to 'M' or 'F'
    registration_date DATETIME DEFAULT CURRENT_TIMESTAMP -- record date/time
);

-- Teacher Table
CREATE TABLE Teacher (
    teacher_id Int PRIMARY KEY AUTO_INCREMENT,         
    name Varchar(100) NOT NULL,                         
    email Varchar(100) UNIQUE,                          
    specialization VARCHAR(100),                        
    salary DECIMAL(10,2) CHECK (salary > 0) -- salary should be greater than zero
);

-- Course Table
CREATE TABLE Course (
    course_id Int PRIMARY KEY AUTO_INCREMENT,          
    course_name Varchar(100) NOT NULL,                  
    teacher_id INT,-- Foregin key referencing teacher table
    duration_weeks Int DEFAULT 4,-- course duration 4 weeks by default
    fee Decimal(8,2) CHECK (fee >= 0),
    FOREIGN KEY (teacher_id) REFERENCES Teacher(teacher_id) -- relationship with teacher
);

-- Enrollment Table(Linking Student and course by this)
CREATE TABLE Enrollment (
    enrollment_id int PRIMARY KEY AUTO_INCREMENT,       
    student_id INT,                                     
    course_id int,                                      
    enrollment_date DATETIME DEFAULT CURRENT_TIMESTAMP, 
    status VARCHAR(20) DEFAULT 'Active', 
    FOREIGN KEY (student_id) REFERENCES Student(student_id), -- link to student table
    FOREIGN KEY (course_id) REFERENCES Course(course_id)-- link to course table
);

-- Quiz Table
CREATE TABLE Quiz (
    quiz_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT,-- Foreign key referencing course
    quiz_title VARCHAR(100),                            
    total_marks INT CHECK (total_marks > 0),            
    FOREIGN KEY (course_id) REFERENCES Course(course_id) -- link to course table
);

-- Quiz Result Table(Linking Student and quiz by this)
CREATE TABLE Quiz_Result (
    result_id INT PRIMARY KEY AUTO_INCREMENT,          
    quiz_id INT,                                        
    student_id INT,                                     
    marks_obtained INT CHECK (marks_obtained >= 0),     
    attempt_date DATETIME DEFAULT CURRENT_TIMESTAMP,    
    FOREIGN KEY (quiz_id) REFERENCES Quiz(quiz_id),     -- link to quiz
    FOREIGN KEY (student_id) REFERENCES Student(student_id) -- link to student
);

-- Payment Table
CREATE TABLE Payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,         
    student_id INT,                                     
    course_id INT,                                     
    amount DECIMAL(10,2),                               
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    method VARCHAR(20) CHECK (method IN ('UPI','Card','Cash','Net-Banking')), 
    FOREIGN KEY (student_id) REFERENCES Student(student_id),-- link to student
    FOREIGN KEY (course_id) REFERENCES Course(course_id) -- link to course
);

-- Insert in teacher
INSERT INTO Teacher (name, email, specialization, salary)
VALUES 
('Jishant Malhotra', 'jishantmalhotra@lms.com', 'Mathematics', 50000),
('Ram', 'ram@lms.com', 'Computer Science', 60000);

-- Insert in students
INSERT INTO Student (first_name, last_name, email, dob, gender)
VALUES
('Yashnit', 'Pant', 'yashnit@gmail.com', '2003-06-15', 'M'),
('Sham', 'Sharma', 'sham@gmail.com', '2002-12-10', 'F');

-- Insert in Course
INSERT INTO Course (course_name, teacher_id, duration_weeks, fee)
VALUES
('Java Programming', 2, 6, 3000),
('Mathematics Basics', 1, 4, 2000);

-- Insert Enrolled Students in course

INSERT INTO Enrollment (student_id, course_id)
VALUES
(1,1),   -- Yashnit → Java Programming
(2,2);   -- Sham → Mathematics Basics

-- Insert into Quizzes
INSERT INTO Quiz (course_id, quiz_title, total_marks)
VALUES
(1,'Java Quiz',100),
(2,'Math Quiz',50);

-- Insert into Quiz results
INSERT INTO Quiz_Result (quiz_id, student_id, marks_obtained)
VALUES
(1,1,85),    -- Yashnit scored 85 in Java
(2,2,40);    -- Sham scored 40 in Math 

-- Insert into Payments
INSERT INTO Payment (student_id, course_id, amount, method)
VALUES
(1,1,3000,'UPI'),
(2,2,2000,'Net-Banking');

-- Select & DQL Queries

-- Get all students whose first name starts with 'S'
SELECT * 
FROM Student
WHERE first_name LIKE 'S%'
ORDER BY registration_date DESC;

-- Join Students with their Enrolled Courses
SELECT s.first_name, c.course_name, e.status
FROM Student s
INNER JOIN Enrollment e ON s.student_id = e.student_id
INNER JOIN Course c ON e.course_id = c.course_id;

-- Count how many students are enrolled per course (only courses with >0 students)
SELECT c.course_name, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrollment e ON c.course_id = e.course_id
GROUP BY c.course_name
HAVING COUNT(e.student_id) > 0
ORDER BY total_students DESC;

-- Get students who scored above the average marks in any quiz
SELECT first_name, last_name 
FROM Student 
WHERE student_id IN (
    SELECT student_id 
    FROM Quiz_Result 
    WHERE marks_obtained > (SELECT AVG(marks_obtained) FROM Quiz_Result)
);

-- Find teacher(s) who teach the most expensive course
SELECT name, email 
FROM Teacher 
WHERE teacher_id = (
    SELECT teacher_id FROM Course WHERE fee = (SELECT MAX(fee) FROM Course)
);

-- DML Queries

-- Update student email address
UPDATE Student
SET email = 'yashnit.pant@lms.com'
WHERE student_id = 1;

-- Delete a specific quiz result
DELETE FROM Quiz_Result WHERE result_id = 2;

-- Truncate table (deletes all records but keeps structure)
TRUNCATE TABLE Payment;

-- Alter table - add a new column for phone numbers
ALTER TABLE Student ADD phone VARCHAR(15);

-- Alter table - modify column datatype to allow longer course names
ALTER TABLE Course MODIFY course_name VARCHAR(150);

-- Drop a table completely (permanently removes it)
DROP TABLE IF EXISTS Quiz_Result;

-- Add new CHECK constraint to ensure valid email format
ALTER TABLE Student
ADD CONSTRAINT chk_email CHECK (email LIKE '%@%.%');

-- DQL Queries

-- Show all female students
SELECT first_name, last_name, gender
FROM Student
WHERE gender = 'F';

-- Show students whose email ends with 'gmail.com'
SELECT student_id, first_name, email
FROM Student
WHERE email LIKE '%gmail.com';

-- Show all teachers ordered by highest salary
SELECT teacher_id, name, specialization, salary
FROM Teacher
ORDER BY salary DESC;

-- Show unique payment methods used by students
SELECT DISTINCT method
FROM Payment;

-- Show courses with fee between 1000 and 4000
SELECT course_name, fee
FROM Course
WHERE fee BETWEEN 1000 AND 4000;

-- Show all students enrolled in course IDs 1 or 2
SELECT student_id, first_name
FROM Student
WHERE student_id IN (
  SELECT student_id FROM Enrollment WHERE course_id IN (1, 2)
);

-- Show total number of students enrolled in each course
SELECT c.course_name, COUNT(e.student_id) AS total_enrolled
FROM Course c
JOIN Enrollment e ON c.course_id = e.course_id
GROUP BY c.course_name;

-- Show courses having more than 1 enrollment
SELECT c.course_name, COUNT(e.student_id) AS enrolled_students
FROM Course c
JOIN Enrollment e ON c.course_id = e.course_id
GROUP BY c.course_name
HAVING COUNT(e.student_id) > 1;

-- Show all students ordered by gender first, then name alphabetically
SELECT student_id, first_name, gender
FROM Student
ORDER BY gender ASC, first_name ASC;

-- Show top 2 students by most recent registration
SELECT student_id, first_name, registration_date
FROM Student
ORDER BY registration_date DESC
LIMIT 2;

-- Join Queries

-- Inner Join students and their enrolled courses
SELECT s.first_name, c.course_name
FROM Student s
INNER JOIN Enrollment e ON s.student_id = e.student_id
INNER JOIN Course c ON e.course_id = c.course_id;

-- Left Join show all students, even if not enrolled
SELECT s.first_name, c.course_name
FROM Student s
LEFT JOIN Enrollment e ON s.student_id = e.student_id
LEFT JOIN Course c ON e.course_id = c.course_id;

-- Right Join show all courses even if no students enrolled
SELECT c.course_name, s.first_name
FROM Student s
RIGHT JOIN Enrollment e ON s.student_id = e.student_id
RIGHT JOIN Course c ON e.course_id = c.course_id;

-- Full Outer Join
SELECT s.first_name, c.course_name
FROM Student s
LEFT JOIN Enrollment e ON s.student_id = e.student_id
LEFT JOIN Course c ON e.course_id = c.course_id
UNION
SELECT s.first_name, c.course_name
FROM Student s
RIGHT JOIN Enrollment e ON s.student_id = e.student_id
RIGHT JOIN Course c ON e.course_id = c.course_id;

-- Natural Join matches same column names course_id
SELECT *
FROM Enrollment
NATURAL JOIN Course;

-- multiple table join Student + Course + Teacher
SELECT s.first_name AS Student, c.course_name AS Course, t.name AS Teacher
FROM Student s
INNER JOIN Enrollment e ON s.student_id = e.student_id
INNER JOIN Course c ON e.course_id = c.course_id
INNER JOIN Teacher t ON c.teacher_id = t.teacher_id;

-- students enrolled under teacher ram 
SELECT s.first_name, c.course_name, t.name AS Teacher
FROM Student s
JOIN Enrollment e ON s.student_id = e.student_id
JOIN Course c ON e.course_id = c.course_id
JOIN Teacher t ON c.teacher_id = t.teacher_id
WHERE t.name = 'Ram'
ORDER BY s.first_name ASC;

-- average quiz marks for each student
SELECT s.first_name, AVG(qr.marks_obtained) AS avg_marks
FROM Student s
JOIN Quiz_Result qr ON s.student_id = qr.student_id
GROUP BY s.first_name
ORDER BY avg_marks DESC;

--Subqueries

-- students who made payment
SELECT first_name, email
FROM Student
WHERE student_id IN (SELECT DISTINCT student_id FROM Payment);

-- student with total number of enrollments
SELECT s.first_name,
       (SELECT COUNT(*) FROM Enrollment e WHERE e.student_id = s.student_id) AS total_enrollments
FROM Student s;

--students whose quiz marks are above average
SELECT s.first_name, qr.marks_obtained
FROM Student s
JOIN Quiz_Result qr ON s.student_id = qr.student_id
WHERE qr.marks_obtained > (
    SELECT AVG(marks_obtained)
    FROM Quiz_Result
    WHERE student_id = s.student_id
);

-- course with highest fee
SELECT course_name, fee
FROM Course
WHERE fee = (SELECT MAX(fee) FROM Course);

-- teacher who teaches the most number of courses
SELECT t.name, COUNT(c.course_id) AS total_courses
FROM Teacher t
LEFT JOIN Course c ON t.teacher_id = c.teacher_id
GROUP BY t.name
ORDER BY total_courses DESC
LIMIT 1;

--student who enrolled in the most courses
SELECT s.first_name, COUNT(e.course_id) AS courses_enrolled
FROM Student s
JOIN Enrollment e ON s.student_id = e.student_id
GROUP BY s.first_name
ORDER BY courses_enrolled DESC
LIMIT 1;

-- students whohave not made payment
SELECT first_name, email
FROM Student
WHERE student_id NOT IN (
    SELECT student_id FROM Payment
);
