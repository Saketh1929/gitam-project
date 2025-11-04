-- GITAM Course Registration System Database Setup
-- PostgreSQL Database Schema and Sample Data (v3 - Complete Faculty)

-- Drop existing tables for a clean setup
DROP TABLE IF EXISTS enrollments CASCADE;
DROP TABLE IF EXISTS faculty CASCADE;
DROP TABLE IF EXISTS courses CASCADE;
DROP TABLE IF EXISTS students CASCADE;

-- Create Students table
CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    student_id VARCHAR(20) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Courses table
CREATE TABLE courses (
    id SERIAL PRIMARY KEY,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    course_name VARCHAR(200) NOT NULL,
    credits INTEGER NOT NULL,
    semester INTEGER NOT NULL
);

-- Create Faculty table
CREATE TABLE faculty (
    id SERIAL PRIMARY KEY,
    course_code VARCHAR(20) NOT NULL REFERENCES courses(course_code) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    room VARCHAR(50) NOT NULL,
    schedule TEXT[] NOT NULL
);

-- Create Enrollments table
CREATE TABLE enrollments (
    id SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    course_code VARCHAR(20) NOT NULL REFERENCES courses(course_code) ON DELETE CASCADE,
    faculty_name VARCHAR(100) NOT NULL,
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(student_id, course_code)
);

-- Insert Courses for All Semesters
INSERT INTO courses (course_code, course_name, credits, semester) VALUES
-- Semester 1
('CHEM1001', 'Chemistry', 4, 1), 
('CSEN1011', 'Problem Solving and Programming in C', 3, 1), 
('MATH1001', 'Single Variable Calculus', 2, 1),
-- Semester 2
('CSEN1021', 'Programming with Python', 3, 2), 
('EECE1001', 'Basic Electrical and Electronics Engineering', 4, 2), 
('MATH1041', 'Discrete Mathematics', 2, 2),
-- Semester 3
('CSEN1051', 'Digital Logic Circuit', 3, 3), 
('CSEN2001', 'Data Structures', 4, 3), 
('MATH2291', 'Linear Algebra', 2, 3),
-- Semester 4
('CSEN1101', 'Operating Systems', 4, 4), 
('CSEN1111', 'Object Oriented Programming With Java', 2, 4), 
('CSEN2021', 'Computer Networks', 4, 4),
-- Semester 5
('CLAD2001', 'Preparation For Campus Placement-1', 1, 5), 
('CSEN1031', 'Artificial Intelligence Applications', 1, 5), 
('CSEN1131', 'Software Engineering', 4, 5), 
('CSEN1131P', 'Software Engineering Lab', 0, 5), 
('CSEN2041', 'Formal Languages and Automata Theory', 3, 5), 
('CSEN2061', 'Database Management Systems', 4, 5), 
('CSEN2061P', 'Database Management Systems Lab', 0, 5), 
('CSEN3001', 'Design and Analysis of Algorithms', 3, 5);

-- ============================================================
-- MODIFICATION: ADDED FACULTY FOR ALL COURSES TO FIX DROPDOWNS
-- ============================================================
INSERT INTO faculty (course_code, name, room, schedule) VALUES
-- Semester 1 Faculty
('CHEM1001', 'Dr. Aruna K', 'AB-I / 101', ARRAY['Monday: 09:00:00 - 09:50:00', 'Wednesday: 10:00:00 - 10:50:00']),
('CHEM1001', 'Dr. P. Srinivas', 'AB-I / 102', ARRAY['Tuesday: 09:00:00 - 09:50:00', 'Thursday: 10:00:00 - 10:50:00']),
('CSEN1011', 'Prof. B Ramesh Naik', 'AB-II / 201', ARRAY['Monday: 11:00:00 - 11:50:00', 'Friday: 11:00:00 - 11:50:00']),
('CSEN1011', 'Prof. G. Sridevi', 'AB-II / 202', ARRAY['Tuesday: 11:00:00 - 11:50:00', 'Thursday: 11:00:00 - 11:50:00']),
('MATH1001', 'Dr. S. K. Singh', 'AB-I / 105', ARRAY['Monday: 14:00:00 - 14:50:00']),
('MATH1001', 'Dr. M. N. Rao', 'AB-I / 106', ARRAY['Wednesday: 14:00:00 - 14:50:00']),
-- Semester 2 Faculty
('CSEN1021', 'Prof. M. Anand', 'AB-II / 203', ARRAY['Tuesday: 10:00:00 - 10:50:00', 'Thursday: 09:00:00 - 09:50:00']),
('CSEN1021', 'Prof. K. Lakshmi', 'AB-II / 204', ARRAY['Wednesday: 10:00:00 - 10:50:00', 'Friday: 09:00:00 - 09:50:00']),
('EECE1001', 'Dr. V. Sharma', 'VLSI / 301', ARRAY['Monday: 08:00:00 - 08:50:00', 'Wednesday: 08:00:00 - 08:50:00']),
('EECE1001', 'Dr. R. Kumar', 'VLSI / 302', ARRAY['Tuesday: 08:00:00 - 08:50:00', 'Thursday: 08:00:00 - 08:50:00']),
('MATH1041', 'Dr. P. Kumar', 'AB-I / 107', ARRAY['Friday: 15:00:00 - 15:50:00']),
('MATH1041', 'Dr. A. Gupta', 'AB-I / 108', ARRAY['Thursday: 15:00:00 - 15:50:00']),
-- Semester 3 Faculty
('CSEN1051', 'Prof. S. Verma', 'AB-II / 301', ARRAY['Monday: 10:00:00 - 10:50:00', 'Wednesday: 11:00:00 - 11:50:00']),
('CSEN1051', 'Prof. D. Patel', 'AB-II / 302', ARRAY['Tuesday: 10:00:00 - 10:50:00', 'Thursday: 11:00:00 - 11:50:00']),
('CSEN2001', 'Dr. N. Reddy', 'AB-II / 303', ARRAY['Monday: 13:00:00 - 13:50:00', 'Friday: 13:00:00 - 13:50:00']),
('CSEN2001', 'Dr. T. Menon', 'AB-II / 304', ARRAY['Tuesday: 13:00:00 - 13:50:00', 'Thursday: 13:00:00 - 13:50:00']),
('MATH2291', 'Dr. H. Desai', 'AB-I / 205', ARRAY['Wednesday: 09:00:00 - 09:50:00']),
('MATH2291', 'Dr. L. Joshi', 'AB-I / 206', ARRAY['Friday: 09:00:00 - 09:50:00']),
-- Semester 4 Faculty
('CSEN1101', 'Prof. R. Singh', 'AB-II / 401', ARRAY['Monday: 09:00:00 - 09:50:00', 'Wednesday: 10:00:00 - 10:50:00']),
('CSEN1101', 'Prof. A. Iyer', 'AB-II / 402', ARRAY['Tuesday: 09:00:00 - 09:50:00', 'Thursday: 10:00:00 - 10:50:00']),
('CSEN1111', 'Dr. K. Murthy', 'AB-II / 403', ARRAY['Monday: 11:00:00 - 11:50:00']),
('CSEN1111', 'Dr. S. Pillai', 'AB-II / 404', ARRAY['Wednesday: 11:00:00 - 11:50:00']),
('CSEN2021', 'Prof. J. Abraham', 'AB-II / 405', ARRAY['Tuesday: 14:00:00 - 14:50:00', 'Thursday: 14:00:00 - 14:50:00']),
('CSEN2021', 'Prof. P. George', 'AB-II / 406', ARRAY['Wednesday: 14:00:00 - 14:50:00', 'Friday: 14:00:00 - 14:50:00']),
-- Semester 5 Faculty
('CLAD2001', 'Soft Skills Dept A', 'Main / 101', ARRAY['Monday: 15:00:00 - 15:50:00']),
('CLAD2001', 'Soft Skills Dept B', 'Main / 102', ARRAY['Tuesday: 15:00:00 - 15:50:00']),
('CSEN1031', 'Dr. Priya Sharma', 'AI-Lab / 01', ARRAY['Wednesday: 15:00:00 - 15:50:00']),
('CSEN1031', 'Dr. Rohan Das', 'AI-Lab / 02', ARRAY['Thursday: 15:00:00 - 15:50:00']),
('CSEN1131', 'T Saravanan', 'AB-II / 518', ARRAY['Tuesday: 09:00:00 - 09:50:00', 'Wednesday: 09:00:00 - 09:50:00']),
('CSEN1131', 'C Gopala Krishnan', 'AB-II / 519', ARRAY['Monday: 13:00:00 - 13:50:00', 'Thursday: 10:00:00 - 10:50:00']),
('CSEN1131P', 'Lab Asst. 1', 'SE-Lab / A', ARRAY['Friday: 10:00:00 - 11:50:00']),
('CSEN1131P', 'Lab Asst. 2', 'SE-Lab / B', ARRAY['Saturday: 10:00:00 - 11:50:00']),
('CSEN2041', 'Dr. Anil Kumar', 'AB-II / 520', ARRAY['Monday: 08:00:00 - 08:50:00']),
('CSEN2041', 'Dr. Sunita Rao', 'AB-II / 521', ARRAY['Tuesday: 08:00:00 - 08:50:00']),
('CSEN2061', 'Putta Hemalatha', 'AB-II / 517', ARRAY['Friday: 12:00:00 - 12:50:00', 'Wednesday: 12:00:00 - 12:50:00']),
('CSEN2061', 'Chetana D T', 'AB-II / 522', ARRAY['Tuesday: 11:00:00 - 11:50:00', 'Thursday: 13:00:00 - 13:50:00']),
('CSEN2061P', 'Lab Asst. 3', 'DB-Lab / A', ARRAY['Saturday: 08:00:00 - 09:50:00']),
('CSEN2061P', 'Lab Asst. 4', 'DB-Lab / B', ARRAY['Friday: 08:00:00 - 09:50:00']),
('CSEN3001', 'Madhuri Malakar', 'AB-II / 517', ARRAY['Tuesday: 08:00:00 - 08:50:00', 'Friday: 14:00:00 - 14:50:00']),
('CSEN3001', 'Deepak M D', 'AB-II / 526', ARRAY['Wednesday: 08:00:00 - 08:50:00', 'Thursday: 12:00:00 - 12:50:00']);

-- Create indexes for performance
CREATE INDEX idx_students_username ON students(username);
CREATE INDEX idx_courses_semester ON courses(semester);
CREATE INDEX idx_enrollments_student_id ON enrollments(student_id);