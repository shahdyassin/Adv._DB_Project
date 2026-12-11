USE ITI_Exam_DB;
GO
-- 1 sp select students
CREATE OR ALTER PROCEDURE sp_Student_Select
    @Student_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  Student_ID,  F_Name,  L_Name, Email,  Birth_Date,  Dept_ID
    FROM Student
    WHERE @Student_ID IS NULL
       OR Student_ID = @Student_ID;
END;
GO

EXEC sp_Student_Select;

--2 sp insert student
USE ITI_Exam_DB;

GO
CREATE OR ALTER PROCEDURE sp_Student_Insert
    @F_Name NVARCHAR(50),
    @L_Name NVARCHAR(50),
    @Email NVARCHAR(150),
    @Birth_Date DATE = NULL,
    @Dept_ID INT
AS
BEGIN
    SET NOCOUNT ON;
	 IF EXISTS (
        SELECT 1
        FROM Student
        WHERE Email = @Email
    )
        THROW 50001, 'Email already exists.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM Department
        WHERE Dept_ID = @Dept_ID
    )
        THROW 50002, 'Department not found.', 1;
    INSERT INTO Student
        (F_Name, L_Name, Email, Birth_Date, Dept_ID)
    VALUES
        (@F_Name, @L_Name, @Email, @Birth_Date, @Dept_ID);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Student_ID;
END;
GO

SELECT Dept_ID, Dept_Name
FROM Department;

EXEC sp_Student_Insert
    @F_Name = 'Ahmed',
    @L_Name = 'Mohamed',
    @Email = 'ahmed.test2026@student.iti.gov.eg',
    @Birth_Date = '2003-05-10',
    @Dept_ID = 4;

--3 sp update student
GO
CREATE OR ALTER PROCEDURE sp_Student_Update
    @Student_ID INT,
    @F_Name NVARCHAR(50),
    @L_Name NVARCHAR(50),
    @Email NVARCHAR(150),
    @Dept_ID INT,
    @Birth_Date DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Student
    SET
        F_Name = @F_Name,
        L_Name = @L_Name,
        Email = @Email,
        Dept_ID = @Dept_ID,
        Birth_Date = @Birth_Date
    WHERE Student_ID = @Student_ID;
    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
--test
EXEC sp_Student_Update
    @Student_ID = 7,
    @F_Name = 'Ahmed',
    @L_Name = 'Mohamed',
    @Email = 'ahmed.mohammed@student.iti.gov.eg',
    @Dept_ID = 4,
    @Birth_Date = '2003-05-10';

--4 sp delete student
GO
CREATE OR ALTER PROCEDURE sp_Student_Delete
    @Student_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM Student
    WHERE Student_ID = @Student_ID;

    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
--test
EXEC sp_Student_Delete @Student_ID = 9;
EXEC sp_Student_Select @Student_ID = 9;

-- sp course 
--1 sp course select 
GO
CREATE OR ALTER PROCEDURE sp_Course_Select
    @Course_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  Course_ID,  Course_Name,  Duration_Hours,  Dept_ID
    FROM Course
    WHERE @Course_ID IS NULL
       OR Course_ID = @Course_ID;
END;
GO
--test
EXEC sp_Course_Select;
EXEC sp_Course_Select @Course_ID = 1;

--2 sp course insert
GO
CREATE OR ALTER PROCEDURE sp_Course_Insert
    @Course_Name NVARCHAR(100),
    @Duration_Hours INT = NULL,
    @Dept_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Course
        (Course_Name, Duration_Hours, Dept_ID)
    VALUES
        (@Course_Name, @Duration_Hours, @Dept_ID);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Course_ID;
END;
GO
--test
EXEC sp_Course_Insert
    @Course_Name = 'C# course',
    @Duration_Hours = 40,
    @Dept_ID = 4;

--3 sp course update
GO
CREATE OR ALTER PROCEDURE sp_Course_Update
    @Course_ID INT,
    @Course_Name NVARCHAR(100),
    @Duration_Hours INT = NULL,
    @Dept_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Course
    SET
        Course_Name = @Course_Name,
        Duration_Hours = @Duration_Hours,
        Dept_ID = @Dept_ID
    WHERE Course_ID = @Course_ID;

    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
--4 sp course delete 
GO
CREATE OR ALTER PROCEDURE sp_Course_Delete
    @Course_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Course
    WHERE Course_ID = @Course_ID;
    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
--test
EXEC sp_Course_Delete @Course_ID = 3;

-- sp Topic
-- 1 sp topic select
GO
CREATE OR ALTER PROCEDURE sp_Topic_Select
    @Topic_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Topic_ID, Topic_Name, Course_ID
    FROM Topic
    WHERE @Topic_ID IS NULL
       OR Topic_ID = @Topic_ID;
END;
GO
--test
EXEC sp_Topic_Select;
EXEC sp_Topic_Select @Topic_ID = 1;

-- 2 sp topic insert
GO
CREATE OR ALTER PROCEDURE sp_Topic_Insert
    @Topic_Name NVARCHAR(150),
    @Course_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Topic
        (Topic_Name, Course_ID)
    VALUES
        (@Topic_Name, @Course_ID);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Topic_ID;
END;
GO
--test
EXEC sp_Topic_Insert
    @Topic_Name = 'Database Fundamentals',
    @Course_ID = 1;

--3 sp topic update
GO
CREATE OR ALTER PROCEDURE sp_Topic_Update
    @Topic_ID INT,
    @Topic_Name NVARCHAR(150),
    @Course_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Topic
    SET
        Topic_Name = @Topic_Name,
        Course_ID = @Course_ID
    WHERE Topic_ID = @Topic_ID;

    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
--4 sp topic delete
GO
CREATE OR ALTER PROCEDURE sp_Topic_Delete
    @Topic_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Topic
    WHERE Topic_ID = @Topic_ID;
    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
--test
EXEC sp_Topic_Delete @Topic_ID = 5;

-- test names of 12 sp

SELECT name AS Procedure_Name
FROM sys.procedures
WHERE name LIKE 'sp_Student_%'
   OR name LIKE 'sp_Course_%'
   OR name LIKE 'sp_Topic_%'
ORDER BY name;

