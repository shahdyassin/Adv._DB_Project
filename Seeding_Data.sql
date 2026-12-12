USE ITI_Exam_DB;
GO

INSERT INTO Instructor (F_Name, L_Name, Email, Dept_ID)
SELECT v.F_Name, v.L_Name, v.Email, 3
FROM (VALUES
    (N'Youssef', N'Ahmed', N'youssef.ahmed.seed@iti.gov.eg'),
    (N'Mariam', N'Ali', N'mariam.ali.seed@iti.gov.eg'),
    (N'Omar', N'Hassan', N'omar.hassan.seed@iti.gov.eg'),
    (N'Farah', N'Mahmoud', N'farah.mahmoud.seed@iti.gov.eg'),
    (N'Khaled', N'Samir', N'khaled.samir.seed@iti.gov.eg'),
    (N'Nour', N'Adel', N'nour.adel.seed@iti.gov.eg'),
    (N'Layla', N'Tarek', N'layla.tarek.seed@iti.gov.eg'),
    (N'Adam', N'Kareem', N'adam.kareem.seed@iti.gov.eg'),
    (N'Jana', N'Mostafa', N'jana.mostafa.seed@iti.gov.eg'),
    (N'Ziad', N'Ibrahim', N'ziad.ibrahim.seed@iti.gov.eg')
) AS v(F_Name, L_Name, Email)
WHERE NOT EXISTS (
    SELECT 1 FROM Instructor i
    WHERE i.Email = v.Email
);
GO

INSERT INTO Instructor_Course (Instructor_ID, Course_ID)
SELECT i.Instructor_ID, c.Course_ID
FROM Instructor i
CROSS JOIN Course c
WHERE i.Email IN (
    N'youssef.ahmed.seed@iti.gov.eg',
    N'mariam.ali.seed@iti.gov.eg',
    N'omar.hassan.seed@iti.gov.eg',
    N'farah.mahmoud.seed@iti.gov.eg',
    N'khaled.samir.seed@iti.gov.eg',
    N'nour.adel.seed@iti.gov.eg',
    N'layla.tarek.seed@iti.gov.eg',
    N'adam.kareem.seed@iti.gov.eg',
    N'jana.mostafa.seed@iti.gov.eg',
    N'ziad.ibrahim.seed@iti.gov.eg'
)
AND c.Course_ID IN (1, 2)
AND NOT EXISTS (
    SELECT 1
    FROM Instructor_Course ic
    WHERE ic.Instructor_ID = i.Instructor_ID
      AND ic.Course_ID = c.Course_ID
);
GO

INSERT INTO Student_Course
    (Student_ID, Course_ID, Enroll_Date, Grade)
SELECT v.Student_ID, v.Course_ID, v.Enroll_Date, v.Grade
FROM (VALUES
    (1, 2, CAST('2026-12-05' AS DATE), CAST(88 AS DECIMAL(5,2))),
    (2, 2, CAST('2026-12-05' AS DATE), CAST(92 AS DECIMAL(5,2))),
    (3, 1, CAST('2026-12-05' AS DATE), CAST(85 AS DECIMAL(5,2)))
) AS v(Student_ID, Course_ID, Enroll_Date, Grade)
WHERE NOT EXISTS (
    SELECT 1
    FROM Student_Course sc
    WHERE sc.Student_ID = v.Student_ID
      AND sc.Course_ID = v.Course_ID
);
GO
