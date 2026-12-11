USE ITI_Exam_DB;

--Seed Data for Topics and course
-- 1- Course

GO
INSERT INTO Course (Course_Name, Duration_Hours, Dept_ID)
VALUES
('Database Fundamentals', 50, 3),
('Advanced SQL Server', 40, 4),
('Data Structures and Algorithms', 60, 5),
('Computer Networks', 45, 6),
('Operating Systems', 40, 7),
('HTML and CSS', 35, 8),
('JavaScript Programming', 50, 9),
('Frontend Development', 60, 10),
('Backend Development', 70, 11),
('Software Engineering', 45, 12),
('Web Application Development', 65, 13);
GO
--test
SELECT *
FROM Course;


--2-Topic 
INSERT INTO Topic (Topic_Name, Course_ID)
VALUES
('Variables and Data Types', 2),
('Loops', 2),
('Database Concepts', 4),
('Stored Procedures', 5),
('Views', 5),
('Arrays and Linked Lists', 6),
('Stacks and Queues', 6),
('Trees', 6),
('Searching and Sorting', 6),
('Network Models', 7),
('Processes and Threads', 8),
('Memory Management', 8),
('HTML Elements', 9),
('CSS Selectors', 9),
('JavaScript Basics', 10),
('Adv JavaScript', 10),
('React Fundamentals', 11),
('REST APIs', 12),
('Software Development Life Cycle', 13),
('Design Patterns', 13),
('Web Application Architecture', 14)
GO
--test
SELECT *
FROM Topic ;