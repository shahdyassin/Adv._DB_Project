USE ITI_Exam_DB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @DeptA NVARCHAR(100) = N'Data Science';
DECLARE @DeptB NVARCHAR(100) = N'Software Engineering';
DECLARE @DeptC NVARCHAR(100) = N'Open Source';
DECLARE @DeptD NVARCHAR(100) = N'Cyber Security';

IF EXISTS (SELECT 1
           FROM (VALUES (@DeptA), (@DeptB), (@DeptC), (@DeptD)) AS v (Dept_Name)
           WHERE NOT EXISTS (SELECT 1 FROM Department d WHERE d.Dept_Name = v.Dept_Name))
    THROW 50010, 'Department name not found. Check the names in Department.', 1;

BEGIN TRAN;

/* ---------- Students (new only) ---------- */
INSERT INTO Student (F_Name, L_Name, Email, Birth_Date, Dept_ID)
SELECT v.F_Name, v.L_Name, v.Email, v.Birth_Date, d.Dept_ID
FROM (VALUES
    (N'Mariam',  N'Adel',   N'mariam.adel@student.iti.gov.eg',    '2002-02-14', @DeptA),
    (N'Karim',   N'Samir',  N'karim.samir@student.iti.gov.eg',    '2001-06-03', @DeptA),
    (N'Salma',   N'Hany',   N'salma.hany@student.iti.gov.eg',     '2003-04-19', @DeptB),
    (N'Mahmoud', N'Fathy',  N'mahmoud.fathy@student.iti.gov.eg',  '2000-10-08', @DeptB),
    (N'Aya',     N'Sherif', N'aya.sherif@student.iti.gov.eg',     '2002-12-27', @DeptC),
    (N'Mostafa', N'Ashraf', N'mostafa.ashraf@student.iti.gov.eg', '1999-08-15', @DeptC),
    (N'Dina',    N'Magdy',  N'dina.magdy@student.iti.gov.eg',     '2001-01-22', @DeptD),
    (N'Ali',     N'Hossam', N'ali.hossam@student.iti.gov.eg',     '2003-07-11', @DeptD)
) AS v (F_Name, L_Name, Email, Birth_Date, Dept_Name)
CROSS APPLY (SELECT TOP (1) Dept_ID
             FROM Department
             WHERE Dept_Name = v.Dept_Name
             ORDER BY Dept_ID) AS d
WHERE NOT EXISTS (SELECT 1 FROM Student s WHERE s.Email = v.Email);

/* ---------- Courses (existing ones are skipped) ---------- */
INSERT INTO Course (Course_Name, Duration_Hours, Dept_ID)
SELECT v.Course_Name, v.Duration_Hours, d.Dept_ID
FROM (VALUES
    (N'SQL Server',         40, @DeptA),
    (N'Python Programming', 50, @DeptB),
    (N'C# Programming',     60, @DeptB),
    (N'Web Fundamentals',   45, @DeptC),
    (N'Data Structures',    50, @DeptB),
    (N'Networking Basics',  36, @DeptD)
) AS v (Course_Name, Duration_Hours, Dept_Name)
CROSS APPLY (SELECT TOP (1) Dept_ID
             FROM Department
             WHERE Dept_Name = v.Dept_Name
             ORDER BY Dept_ID) AS d
WHERE NOT EXISTS (SELECT 1 FROM Course c WHERE c.Course_Name = v.Course_Name);

/* ---------- Topics (course looked up by name) ---------- */
INSERT INTO Topic (Topic_Name, Course_ID)
SELECT v.Topic_Name, c.Course_ID
FROM (VALUES
    (N'Joins',               N'SQL Server'),
    (N'Constraints',         N'SQL Server'),
    (N'Stored Procedures',   N'SQL Server'),
    (N'Data Types',          N'Python Programming'),
    (N'Functions',           N'Python Programming'),
    (N'OOP',                 N'Python Programming'),
    (N'Classes and Objects', N'C# Programming'),
    (N'LINQ',                N'C# Programming'),
    (N'HTML',                N'Web Fundamentals'),
    (N'CSS',                 N'Web Fundamentals'),
    (N'Arrays',              N'Data Structures'),
    (N'Linked Lists',        N'Data Structures'),
    (N'OSI Model',           N'Networking Basics'),
    (N'IP Addressing',       N'Networking Basics')
) AS v (Topic_Name, Course_Name)
JOIN Course c ON c.Course_Name = v.Course_Name
WHERE NOT EXISTS (SELECT 1 FROM Topic t
                  WHERE t.Topic_Name = v.Topic_Name AND t.Course_ID = c.Course_ID);

COMMIT;

