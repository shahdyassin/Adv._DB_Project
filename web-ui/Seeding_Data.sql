USE ITI_Exam_DB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRAN;

/* Instructors */
INSERT INTO Instructor (F_Name, L_Name, Email, Dept_ID)
SELECT v.F_Name, v.L_Name, v.Email, d.Dept_ID
FROM (VALUES
    (N'Youssef', N'Ahmed',   N'youssef.ahmed.seed@iti.gov.eg',   N'Data Science'),
    (N'Mariam',  N'Ali',     N'mariam.ali.seed@iti.gov.eg',      N'Data Science'),
    (N'Ziad',    N'Ibrahim', N'ziad.ibrahim.seed@iti.gov.eg',    N'Data Science'),
    (N'Omar',    N'Hassan',  N'omar.hassan.seed@iti.gov.eg',     N'Software Engineering'),
    (N'Farah',   N'Mahmoud', N'farah.mahmoud.seed@iti.gov.eg',   N'Software Engineering'),
    (N'Khaled',  N'Samir',   N'khaled.samir.seed@iti.gov.eg',    N'Software Engineering'),
    (N'Nour',    N'Adel',    N'nour.adel.seed@iti.gov.eg',       N'Open Source'),
    (N'Layla',   N'Tarek',   N'layla.tarek.seed@iti.gov.eg',     N'Open Source'),
    (N'Adam',    N'Kareem',  N'adam.kareem.seed@iti.gov.eg',     N'Cyber Security'),
    (N'Jana',    N'Mostafa', N'jana.mostafa.seed@iti.gov.eg',    N'Cyber Security')
) AS v (F_Name, L_Name, Email, Dept_Name)
CROSS APPLY (SELECT TOP (1) Dept_ID FROM Department
             WHERE Dept_Name = v.Dept_Name ORDER BY Dept_ID) AS d
WHERE NOT EXISTS (SELECT 1 FROM Instructor i WHERE i.Email = v.Email);

/* Instructor_Course */
INSERT INTO Instructor_Course (Instructor_ID, Course_ID)
SELECT i.Instructor_ID, c.Course_ID
FROM (VALUES
    (N'youssef.ahmed.seed@iti.gov.eg', N'SQL Server'),
    (N'mariam.ali.seed@iti.gov.eg',    N'SQL Server'),
    (N'ziad.ibrahim.seed@iti.gov.eg',  N'SQL Server'),
    (N'ziad.ibrahim.seed@iti.gov.eg',  N'Data Structures'),
    (N'omar.hassan.seed@iti.gov.eg',   N'Python Programming'),
    (N'omar.hassan.seed@iti.gov.eg',   N'C# Programming'),
    (N'farah.mahmoud.seed@iti.gov.eg', N'C# Programming'),
    (N'farah.mahmoud.seed@iti.gov.eg', N'Data Structures'),
    (N'khaled.samir.seed@iti.gov.eg',  N'Python Programming'),
    (N'khaled.samir.seed@iti.gov.eg',  N'Data Structures'),
    (N'nour.adel.seed@iti.gov.eg',     N'Web Fundamentals'),
    (N'layla.tarek.seed@iti.gov.eg',   N'Web Fundamentals'),
    (N'adam.kareem.seed@iti.gov.eg',   N'Networking Basics'),
    (N'jana.mostafa.seed@iti.gov.eg',  N'Networking Basics')
) AS v (Email, Course_Name)
JOIN Instructor i ON i.Email = v.Email
JOIN Course     c ON c.Course_Name = v.Course_Name
WHERE NOT EXISTS (SELECT 1 FROM Instructor_Course ic
                  WHERE ic.Instructor_ID = i.Instructor_ID
                    AND ic.Course_ID = c.Course_ID);

/* Student_Course */
INSERT INTO Student_Course (Student_ID, Course_ID, Enroll_Date, Grade)
SELECT s.Student_ID, c.Course_ID, v.Enroll_Date, v.Grade
FROM (VALUES
    (N'mariam.adel@student.iti.gov.eg',    N'SQL Server',         CAST('2026-12-05' AS DATE), CAST(88.00 AS DECIMAL(5,2))),
    (N'karim.samir@student.iti.gov.eg',    N'SQL Server',         CAST('2026-12-05' AS DATE), CAST(92.50 AS DECIMAL(5,2))),
    (N'salma.hany@student.iti.gov.eg',     N'Python Programming', CAST('2026-12-05' AS DATE), CAST(76.00 AS DECIMAL(5,2))),
    (N'salma.hany@student.iti.gov.eg',     N'C# Programming',     CAST('2026-12-06' AS DATE), CAST(NULL AS DECIMAL(5,2))),
    (N'mahmoud.fathy@student.iti.gov.eg',  N'C# Programming',     CAST('2026-12-05' AS DATE), CAST(64.00 AS DECIMAL(5,2))),
    (N'mahmoud.fathy@student.iti.gov.eg',  N'Data Structures',    CAST('2026-12-06' AS DATE), CAST(NULL AS DECIMAL(5,2))),
    (N'aya.sherif@student.iti.gov.eg',     N'Web Fundamentals',   CAST('2026-12-05' AS DATE), CAST(95.00 AS DECIMAL(5,2))),
    (N'mostafa.ashraf@student.iti.gov.eg', N'Web Fundamentals',   CAST('2026-12-05' AS DATE), CAST(58.00 AS DECIMAL(5,2))),
    (N'dina.magdy@student.iti.gov.eg',     N'Networking Basics',  CAST('2026-12-07' AS DATE), CAST(81.00 AS DECIMAL(5,2))),
    (N'ali.hossam@student.iti.gov.eg',     N'Networking Basics',  CAST('2026-12-07' AS DATE), CAST(NULL AS DECIMAL(5,2)))
) AS v (Email, Course_Name, Enroll_Date, Grade)
JOIN Student s ON s.Email = v.Email
JOIN Course  c ON c.Course_Name = v.Course_Name
WHERE NOT EXISTS (SELECT 1 FROM Student_Course sc
                  WHERE sc.Student_ID = s.Student_ID
                    AND sc.Course_ID  = c.Course_ID);

COMMIT;
GO