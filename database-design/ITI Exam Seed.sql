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
GO