USE ITI_Exam_DB;
GO

SET NOCOUNT ON;
BEGIN TRY
    BEGIN TRAN;

/*1. ITI */
INSERT INTO ITI (ITI_Name, Address)
VALUES (N'Information Technology Institute', N'Smart Village, Giza, Egypt');

 /*  2. Branch */
INSERT INTO Branch (Branch_Name, Location, ITI_ID)
SELECT v.Branch_Name, v.Location, i.ITI_ID
FROM (VALUES
            (N'Smart Village', N'Giza'),
            (N'Alexandria',    N'Alexandria'),
            (N'Assiut',        N'Assiut'),
            (N'Mansoura',      N'Dakahlia'),
            (N'Menofia',       N'Menofia')
         ) AS v (Branch_Name, Location)
CROSS JOIN ITI i
WHERE i.ITI_Name = N'Information Technology Institute';

/* 3. Department*/
INSERT INTO Department (Dept_Name, Branch_ID)
SELECT v.Dept_Name, b.Branch_ID
FROM (VALUES
            (N'Smart Village', N'Open Source'),
            (N'Smart Village', N'Software Engineering'),
            (N'Smart Village', N'Data Science'),
            (N'Smart Village', N'Cyber Security'),

            (N'Alexandria',    N'Open Source'),
            (N'Alexandria',    N'Software Engineering'),
            (N'Alexandria',    N'Data Science'),

            (N'Assiut',        N'Software Engineering'),
            (N'Assiut',        N'Embedded Systems'),

            (N'Mansoura',      N'Open Source'),
            (N'Mansoura',      N'Software Engineering'),

            (N'Menofia',       N'Software Engineering'),
            (N'Menofia',       N'Data Science')
         ) AS v (Branch_Name, Dept_Name)
JOIN Branch b ON b.Branch_Name = v.Branch_Name;

 /* 4. Question_Type */
INSERT INTO Question_Type (Type_Name)
VALUES 
        (N'MCQ'),
        (N'True/False'),
        (N'Text');

/* 5. Course */
INSERT INTO Course (Course_Name, Duration_Hours, Dept_ID)
SELECT v.Course_Name, v.Duration_Hours, d.Dept_ID
FROM (VALUES
            (N'SQL Server',         40, N'Smart Village', N'Data Science'),
            (N'Python Programming', 50, N'Smart Village', N'Software Engineering')
         ) AS v (Course_Name, Duration_Hours, Branch_Name, Dept_Name)
JOIN Branch     b ON b.Branch_Name = v.Branch_Name
JOIN Department d ON d.Branch_ID   = b.Branch_ID
                 AND d.Dept_Name   = v.Dept_Name;

/* 6. Topic */
INSERT INTO Topic (Topic_Name, Course_ID)
SELECT v.Topic_Name, c.Course_ID
FROM (VALUES
            (N'SQL Server',         N'Joins'),
            (N'SQL Server',         N'Constraints'),
            (N'Python Programming', N'Data Types'),
            (N'Python Programming', N'Functions')
         ) AS v (Course_Name, Topic_Name)
JOIN Course c ON c.Course_Name = v.Course_Name;

/* 7. Instructor */
INSERT INTO Instructor (F_Name, L_Name, Email, Dept_ID)
SELECT v.F_Name, v.L_Name, v.Email, d.Dept_ID
FROM (VALUES
            (N'Ahmed', N'Hassan', N'ahmed.hassan@iti.gov.eg', N'Smart Village', N'Data Science'),
            (N'Mona',  N'Adel',   N'mona.adel@iti.gov.eg',    N'Smart Village', N'Software Engineering'),
            (N'Karim', N'Samy',   N'karim.samy@iti.gov.eg',   N'Alexandria',    N'Software Engineering')
         ) AS v (F_Name, L_Name, Email, Branch_Name, Dept_Name)
JOIN Branch     b ON b.Branch_Name = v.Branch_Name
JOIN Department d ON d.Branch_ID   = b.Branch_ID
                 AND d.Dept_Name   = v.Dept_Name;

/* 8. Student */
INSERT INTO Student (F_Name, L_Name, Email, Birth_Date, Dept_ID)
SELECT v.F_Name, v.L_Name, v.Email, v.Birth_Date, d.Dept_ID
FROM (VALUES
            (N'Omar',   N'Khaled',  N'omar.khaled@student.iti.gov.eg',   '20010312', N'Smart Village', N'Data Science'),
            (N'Sara',   N'Ibrahim', N'sara.ibrahim@student.iti.gov.eg',  '20020725', N'Smart Village', N'Data Science'),
            (N'Youssef',N'Nabil',   N'youssef.nabil@student.iti.gov.eg', '20000130', N'Smart Village', N'Software Engineering'),
            (N'Laila',  N'Mostafa', N'laila.mostafa@student.iti.gov.eg', '20011109', N'Alexandria',    N'Software Engineering'),
            (N'Hassan', N'Gamal',   N'hassan.gamal@student.iti.gov.eg',  '19990518', N'Assiut',        N'Software Engineering'),
            (N'Nour',   N'Tarek',   N'nour.tarek@student.iti.gov.eg',    '20030921', N'Mansoura',      N'Software Engineering')
         ) AS v (F_Name, L_Name, Email, Birth_Date, Branch_Name, Dept_Name)
JOIN Branch     b ON b.Branch_Name = v.Branch_Name
JOIN Department d ON d.Branch_ID   = b.Branch_ID
                 AND d.Dept_Name   = v.Dept_Name;


/* 9. Question */
INSERT INTO Question (Question_Text, Grade, Type_ID, Topic_ID)
SELECT v.Question_Text, v.Grade, qt.Type_ID, t.Topic_ID
FROM (VALUES
            (N'Which JOIN returns only the matching rows from both tables?',                5, N'MCQ',        N'Joins'),
            (N'A LEFT JOIN returns all rows from the left table.',                          5, N'True/False', N'Joins'),
            (N'Which constraint uniquely identifies each row and cannot be NULL?',          5, N'MCQ',        N'Constraints'),
            (N'A FOREIGN KEY enforces referential integrity between two tables.',           5, N'True/False', N'Constraints'),
            (N'Which of these Python types is immutable?',                                  4, N'MCQ',        N'Data Types'),
            (N'A Python function without a return statement returns None.',                 3, N'True/False', N'Functions'),
            (N'Which keyword defines a function in Python?',                                3, N'MCQ',        N'Functions')
         ) AS v (Question_Text, Grade, Type_Name, Topic_Name)
JOIN Question_Type qt ON qt.Type_Name = v.Type_Name
JOIN Topic         t  ON t.Topic_Name = v.Topic_Name;


/* 10. Choice */
INSERT INTO Choice (Choice_Text, Question_ID)
SELECT v.Choice_Text, q.Question_ID
FROM (VALUES
            (N'Which JOIN returns only the matching rows from both tables?',                N'INNER JOIN'),
            (N'Which JOIN returns only the matching rows from both tables?',                N'LEFT JOIN'),
            (N'Which JOIN returns only the matching rows from both tables?',                N'FULL JOIN'),
            (N'Which JOIN returns only the matching rows from both tables?',                N'CROSS JOIN'),

            (N'A LEFT JOIN returns all rows from the left table.',                          N'True'),
            (N'A LEFT JOIN returns all rows from the left table.',                          N'False'),

            (N'Which constraint uniquely identifies each row and cannot be NULL?',          N'PRIMARY KEY'),
            (N'Which constraint uniquely identifies each row and cannot be NULL?',          N'FOREIGN KEY'),
            (N'Which constraint uniquely identifies each row and cannot be NULL?',          N'CHECK'),
            (N'Which constraint uniquely identifies each row and cannot be NULL?',          N'DEFAULT'),

            (N'A FOREIGN KEY enforces referential integrity between two tables.',           N'True'),
            (N'A FOREIGN KEY enforces referential integrity between two tables.',           N'False'),

            (N'Which of these Python types is immutable?',                                  N'tuple'),
            (N'Which of these Python types is immutable?',                                  N'list'),
            (N'Which of these Python types is immutable?',                                  N'dict'),
            (N'Which of these Python types is immutable?',                                  N'set'),

            (N'A Python function without a return statement returns None.',                 N'True'),
            (N'A Python function without a return statement returns None.',                 N'False'),

            (N'Which keyword defines a function in Python?',                                N'def'),
            (N'Which keyword defines a function in Python?',                                N'function'),
            (N'Which keyword defines a function in Python?',                                N'func'),
            (N'Which keyword defines a function in Python?',                                N'define')
         ) AS v (Question_Text, Choice_Text)
JOIN Question q ON q.Question_Text = v.Question_Text;

/* 11. Model_Answer */
INSERT INTO Model_Answer (Question_ID, Choice_ID)
SELECT q.Question_ID, ch.Choice_ID
FROM (VALUES
            (N'Which JOIN returns only the matching rows from both tables?',                N'INNER JOIN'),
            (N'A LEFT JOIN returns all rows from the left table.',                          N'True'),
            (N'Which constraint uniquely identifies each row and cannot be NULL?',          N'PRIMARY KEY'),
            (N'A FOREIGN KEY enforces referential integrity between two tables.',           N'True'),
            (N'Which of these Python types is immutable?',                                  N'tuple'),
            (N'A Python function without a return statement returns None.',                 N'True'),
            (N'Which keyword defines a function in Python?',                                N'def')
         ) AS v (Question_Text, Choice_Text)
JOIN Question q  ON q.Question_Text = v.Question_Text
JOIN Choice   ch ON ch.Question_ID  = q.Question_ID
                AND ch.Choice_Text  = v.Choice_Text;

/* 12. Exam */
INSERT INTO Exam (Exam_Date, Duration_Min, Total_Degree, Course_ID, Instructor_ID)
SELECT v.Exam_Date, v.Duration_Min, v.Total_Degree, c.Course_ID, i.Instructor_ID
FROM (VALUES
            ('20261115 10:00', 60, 20, N'SQL Server',         N'ahmed.hassan@iti.gov.eg'),
            ('20261122 10:00', 45, 10, N'Python Programming', N'mona.adel@iti.gov.eg')
         ) AS v (Exam_Date, Duration_Min, Total_Degree, Course_Name, Instructor_Email)
JOIN Course     c ON c.Course_Name = v.Course_Name
JOIN Instructor i ON i.Email       = v.Instructor_Email;

/* 13. Instructor_Course */
INSERT INTO Instructor_Course (Instructor_ID, Course_ID)
SELECT i.Instructor_ID, c.Course_ID
FROM (VALUES
            (N'ahmed.hassan@iti.gov.eg', N'SQL Server'),
            (N'ahmed.hassan@iti.gov.eg', N'Python Programming'),
            (N'mona.adel@iti.gov.eg',    N'Python Programming'),
            (N'karim.samy@iti.gov.eg',   N'SQL Server')
         ) AS v (Email, Course_Name)
JOIN Instructor i ON i.Email       = v.Email
JOIN Course     c ON c.Course_Name = v.Course_Name;

/* 14. Student_Course */
INSERT INTO Student_Course (Student_ID, Course_ID)
SELECT s.Student_ID, c.Course_ID
FROM (VALUES
            (N'omar.khaled@student.iti.gov.eg',   N'SQL Server'),
            (N'omar.khaled@student.iti.gov.eg',   N'Python Programming'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming'),
            (N'youssef.nabil@student.iti.gov.eg', N'SQL Server'),
            (N'youssef.nabil@student.iti.gov.eg', N'Python Programming'),
            (N'laila.mostafa@student.iti.gov.eg', N'SQL Server'),
            (N'hassan.gamal@student.iti.gov.eg',  N'SQL Server'),
            (N'nour.tarek@student.iti.gov.eg',    N'Python Programming')
         ) AS v (Email, Course_Name)
JOIN Student s ON s.Email       = v.Email
JOIN Course  c ON c.Course_Name = v.Course_Name;

/* 15. Exam_Question */
INSERT INTO Exam_Question (Exam_ID, Question_ID)
SELECT e.Exam_ID, q.Question_ID
FROM (VALUES
            (N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?'),
            (N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.'),
            (N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?'),
            (N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.'),

            (N'Python Programming', N'Which of these Python types is immutable?'),
            (N'Python Programming', N'A Python function without a return statement returns None.'),
            (N'Python Programming', N'Which keyword defines a function in Python?')
         ) AS v (Course_Name, Question_Text)
JOIN Course   c ON c.Course_Name   = v.Course_Name
JOIN Exam     e ON e.Course_ID     = c.Course_ID
JOIN Question q ON q.Question_Text = v.Question_Text;


/* 16. Student_Exam */
INSERT INTO Student_Exam (Student_ID, Exam_ID, Start_Time, Submit_Time)
SELECT s.Student_ID, e.Exam_ID, v.Start_Time, v.Submit_Time
FROM (VALUES
            (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         '20261115 10:00', '20261115 10:48'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         '20261115 10:00', '20261115 10:55'),
            (N'youssef.nabil@student.iti.gov.eg', N'SQL Server',         '20261115 10:00', '20261115 10:40'),
            (N'laila.mostafa@student.iti.gov.eg', N'SQL Server',         '20261115 10:00', '20261115 10:58'),
            (N'hassan.gamal@student.iti.gov.eg',  N'SQL Server',         '20261115 10:00', NULL),

            (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', '20261122 10:00', '20261122 10:30'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', '20261122 10:00', '20261122 10:41'),
            (N'youssef.nabil@student.iti.gov.eg', N'Python Programming', '20261122 10:00', '20261122 10:35')
         ) AS v (Email, Course_Name, Start_Time, Submit_Time)
JOIN Student s ON s.Email       = v.Email
JOIN Course  c ON c.Course_Name = v.Course_Name
JOIN Exam    e ON e.Course_ID   = c.Course_ID;


/* 17. Student_Answer */
INSERT INTO Student_Answer (Student_ID, Exam_ID, Question_ID, Choice_ID)
SELECT s.Student_ID, e.Exam_ID, q.Question_ID, ch.Choice_ID
FROM (VALUES
            (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?',        N'INNER JOIN'),
            (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.',                  N'True'),
            (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?',  N'PRIMARY KEY'),
            (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.',   N'True'),

            (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?',        N'LEFT JOIN'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.',                  N'True'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?',  N'PRIMARY KEY'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.',   N'False'),

            (N'youssef.nabil@student.iti.gov.eg', N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?',        N'INNER JOIN'),
            (N'youssef.nabil@student.iti.gov.eg', N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.',                  N'False'),
            (N'youssef.nabil@student.iti.gov.eg', N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?',  N'PRIMARY KEY'),
            (N'youssef.nabil@student.iti.gov.eg', N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.',   N'True'),

            (N'laila.mostafa@student.iti.gov.eg', N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?',        N'INNER JOIN'),
            (N'laila.mostafa@student.iti.gov.eg', N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.',                  N'True'),
            (N'laila.mostafa@student.iti.gov.eg', N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?',  N'CHECK'),
            (N'laila.mostafa@student.iti.gov.eg', N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.',   N'False'),

            (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'Which of these Python types is immutable?',                          N'tuple'),
            (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'A Python function without a return statement returns None.',         N'True'),
            (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'Which keyword defines a function in Python?',                        N'def'),

            (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'Which of these Python types is immutable?',                          N'list'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'A Python function without a return statement returns None.',         N'True'),
            (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'Which keyword defines a function in Python?',                        N'def'),

            (N'youssef.nabil@student.iti.gov.eg', N'Python Programming', N'Which of these Python types is immutable?',                          N'tuple'),
            (N'youssef.nabil@student.iti.gov.eg', N'Python Programming', N'A Python function without a return statement returns None.',         N'False'),
            (N'youssef.nabil@student.iti.gov.eg', N'Python Programming', N'Which keyword defines a function in Python?',                        N'function')
         ) AS v (Email, Course_Name, Question_Text, Choice_Text)
JOIN Student  s  ON s.Email         = v.Email
JOIN Course   c  ON c.Course_Name   = v.Course_Name
JOIN Exam     e  ON e.Course_ID     = c.Course_ID
JOIN Question q  ON q.Question_Text = v.Question_Text
JOIN Choice   ch ON ch.Question_ID  = q.Question_ID
                AND ch.Choice_Text  = v.Choice_Text;


/* grade the choice answers against Model_Answer, then total each submitted exam */
UPDATE sa
SET    Is_Correct = CASE WHEN sa.Choice_ID = ma.Choice_ID THEN 1 ELSE 0 END
FROM   Student_Answer sa
JOIN   Model_Answer   ma ON ma.Question_ID = sa.Question_ID;

UPDATE se
SET    Total_Score = ISNULL(g.Score, 0)
FROM   Student_Exam se
OUTER APPLY (
    SELECT SUM(q.Grade) AS Score
    FROM   Student_Answer sa
    JOIN   Question       q ON q.Question_ID = sa.Question_ID
    WHERE  sa.Student_ID = se.Student_ID
      AND  sa.Exam_ID    = se.Exam_ID
      AND  sa.Is_Correct = 1
) g
WHERE  se.Submit_Time IS NOT NULL;

UPDATE sc
SET    Grade = CAST(se.Total_Score * 100.0 / e.Total_Degree AS DECIMAL(5,2))
FROM   Student_Course sc
JOIN   Exam           e  ON e.Course_ID  = sc.Course_ID
JOIN   Student_Exam   se ON se.Student_ID = sc.Student_ID
                        AND se.Exam_ID    = e.Exam_ID
WHERE  se.Total_Score IS NOT NULL;

    COMMIT TRAN;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    THROW;
END CATCH
GO

/* Test*/
SELECT * FROM ITI;
SELECT * FROM Branch;
SELECT d.Dept_ID, d.Dept_Name, b.Branch_Name
FROM   Department d JOIN Branch b ON b.Branch_ID = d.Branch_ID
ORDER BY b.Branch_Name, d.Dept_Name;
SELECT * FROM Question_Type;
SELECT * FROM Course;
SELECT * FROM Topic;
SELECT * FROM Instructor;
SELECT * FROM Student;
SELECT * FROM Question;
SELECT * FROM Choice;
SELECT * FROM Model_Answer;
SELECT * FROM Exam;
SELECT * FROM Exam_Question;
SELECT * FROM Student_Course;
SELECT * FROM Student_Exam;
SELECT * FROM Student_Answer;
GO
