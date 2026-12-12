USE ITI_Exam_DB;
GO
SET NOCOUNT ON;
GO
--Student

-- 1) sp_Student_Select
-- Params: @Student_ID (optional, NULL = all) | Output: Student_ID, F_Name, L_Name, Email, Birth_Date, Dept_ID
IF OBJECT_ID('dbo.sp_Student_Select','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Student_Select;
GO
CREATE PROCEDURE dbo.sp_Student_Select
    @Student_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT Student_ID, F_Name, L_Name, Email, Birth_Date, Dept_ID
        FROM Student
        WHERE @Student_ID IS NULL
           OR Student_ID = @Student_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 2) sp_Student_Insert
-- Params: @F_Name, @L_Name, @Email, @Dept_ID, @Birth_Date (optional) | Output: New_Student_ID
-- Errors: 50082 email duplicate | 50083 department not found
IF OBJECT_ID('dbo.sp_Student_Insert','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Student_Insert;
GO
CREATE PROCEDURE dbo.sp_Student_Insert
    @F_Name NVARCHAR(50),
    @L_Name NVARCHAR(50),
    @Email NVARCHAR(150),
    @Dept_ID INT,
    @Birth_Date DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM Student WHERE Email = @Email)
            THROW 50082, 'Email already exists.', 1;

        IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
            THROW 50083, 'Department not found.', 1;

        INSERT INTO Student (F_Name, L_Name, Email, Birth_Date, Dept_ID)
        VALUES (@F_Name, @L_Name, @Email, @Birth_Date, @Dept_ID);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Student_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 3) sp_Student_Update
-- Params: @Student_ID, @F_Name, @L_Name, @Email, @Dept_ID, @Birth_Date (optional) | Output: Rows_Affected
-- Errors: 50081 student not found | 50082 email duplicate | 50083 department not found
IF OBJECT_ID('dbo.sp_Student_Update','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Student_Update;
GO
CREATE PROCEDURE dbo.sp_Student_Update
    @Student_ID INT,
    @F_Name NVARCHAR(50),
    @L_Name NVARCHAR(50),
    @Email NVARCHAR(150),
    @Dept_ID INT,
    @Birth_Date DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Student WHERE Student_ID = @Student_ID)
            THROW 50081, 'Student not found.', 1;

        -- الإيميل لازم يكون فاضي، مع استثناء صف الطالب نفسه
        IF EXISTS (SELECT 1 FROM Student WHERE Email = @Email AND Student_ID <> @Student_ID)
            THROW 50082, 'Email already exists.', 1;

        IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
            THROW 50083, 'Department not found.', 1;

        UPDATE Student
        SET F_Name     = @F_Name,
            L_Name     = @L_Name,
            Email      = @Email,
            Dept_ID    = @Dept_ID,
            Birth_Date = @Birth_Date
        WHERE Student_ID = @Student_ID;

        SELECT @@ROWCOUNT AS Rows_Affected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 4) sp_Student_Delete
-- Params: @Student_ID | Output: Rows_Affected
-- Errors: 50081 student not found | 50084 student still referenced (FK 547)
IF OBJECT_ID('dbo.sp_Student_Delete','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Student_Delete;
GO
CREATE PROCEDURE dbo.sp_Student_Delete
    @Student_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Student WHERE Student_ID = @Student_ID)
            THROW 50081, 'Student not found.', 1;

        DELETE FROM Student WHERE Student_ID = @Student_ID;

        SELECT @@ROWCOUNT AS Rows_Affected;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547
            THROW 50084, 'Cannot delete: this student is still referenced by other records.', 1;
        THROW;
    END CATCH
END;
GO

--COURSE 

-- 5) sp_Course_Select
-- Params: @Course_ID (optional, NULL = all) | Output: Course_ID, Course_Name, Duration_Hours, Dept_ID
IF OBJECT_ID('dbo.sp_Course_Select','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Course_Select;
GO
CREATE PROCEDURE dbo.sp_Course_Select
    @Course_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT Course_ID, Course_Name, Duration_Hours, Dept_ID
        FROM Course
        WHERE @Course_ID IS NULL
           OR Course_ID = @Course_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 6) sp_Course_Insert
-- Params: @Course_Name, @Dept_ID, @Duration_Hours (optional) | Output: New_Course_ID
-- Errors: 50092 course name duplicate | 50093 department not found
IF OBJECT_ID('dbo.sp_Course_Insert','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Course_Insert;
GO
CREATE PROCEDURE dbo.sp_Course_Insert
    @Course_Name NVARCHAR(100),
    @Dept_ID INT,
    @Duration_Hours INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM Course WHERE Course_Name = @Course_Name)
            THROW 50092, 'Course name already exists.', 1;

        IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
            THROW 50093, 'Department not found.', 1;

        INSERT INTO Course (Course_Name, Duration_Hours, Dept_ID)
        VALUES (@Course_Name, @Duration_Hours, @Dept_ID);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Course_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 7) sp_Course_Update
-- Params: @Course_ID, @Course_Name, @Dept_ID, @Duration_Hours (optional) | Output: Rows_Affected
-- Errors: 50091 course not found | 50092 course name duplicate | 50093 department not found
IF OBJECT_ID('dbo.sp_Course_Update','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Course_Update;
GO
CREATE PROCEDURE dbo.sp_Course_Update
    @Course_ID INT,
    @Course_Name NVARCHAR(100),
    @Dept_ID INT,
    @Duration_Hours INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course WHERE Course_ID = @Course_ID)
            THROW 50091, 'Course not found.', 1;

        IF EXISTS (SELECT 1 FROM Course WHERE Course_Name = @Course_Name AND Course_ID <> @Course_ID)
            THROW 50092, 'Course name already exists.', 1;

        IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
            THROW 50093, 'Department not found.', 1;

        UPDATE Course
        SET Course_Name    = @Course_Name,
            Duration_Hours = @Duration_Hours,
            Dept_ID        = @Dept_ID
        WHERE Course_ID = @Course_ID;

        SELECT @@ROWCOUNT AS Rows_Affected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 8) sp_Course_Delete
-- Params: @Course_ID | Output: Rows_Affected
-- Errors: 50091 course not found | 50094 course still referenced (FK 547)
IF OBJECT_ID('dbo.sp_Course_Delete','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Course_Delete;
GO
CREATE PROCEDURE dbo.sp_Course_Delete
    @Course_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course WHERE Course_ID = @Course_ID)
            THROW 50091, 'Course not found.', 1;

        DELETE FROM Course WHERE Course_ID = @Course_ID;

        SELECT @@ROWCOUNT AS Rows_Affected;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547
            THROW 50094, 'Cannot delete: this course still has topics or other records linked to it.', 1;
        THROW;
    END CATCH
END;
GO

--TOPIC 

-- 9) sp_Topic_Select
-- Params: @Topic_ID (optional, NULL = all) | Output: Topic_ID, Topic_Name, Course_ID
IF OBJECT_ID('dbo.sp_Topic_Select','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Topic_Select;
GO
CREATE PROCEDURE dbo.sp_Topic_Select
    @Topic_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT Topic_ID, Topic_Name, Course_ID
        FROM Topic
        WHERE @Topic_ID IS NULL
           OR Topic_ID = @Topic_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 10) sp_Topic_Insert
-- Params: @Topic_Name, @Course_ID | Output: New_Topic_ID
-- Errors: 50114 topic name duplicate in this course | 50112 course not found
IF OBJECT_ID('dbo.sp_Topic_Insert','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Topic_Insert;
GO
CREATE PROCEDURE dbo.sp_Topic_Insert
    @Topic_Name NVARCHAR(150),
    @Course_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course WHERE Course_ID = @Course_ID)
            THROW 50112, 'Course not found.', 1;

        IF EXISTS (SELECT 1 FROM Topic WHERE Topic_Name = @Topic_Name AND Course_ID = @Course_ID)
            THROW 50114, 'This topic already exists in this course.', 1;

        INSERT INTO Topic (Topic_Name, Course_ID)
        VALUES (@Topic_Name, @Course_ID);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Topic_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 11) sp_Topic_Update
-- Params: @Topic_ID, @Topic_Name, @Course_ID | Output: Rows_Affected
-- Errors: 50111 topic not found | 50114 topic name duplicate in this course | 50112 course not found
IF OBJECT_ID('dbo.sp_Topic_Update','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Topic_Update;
GO
CREATE PROCEDURE dbo.sp_Topic_Update
    @Topic_ID INT,
    @Topic_Name NVARCHAR(150),
    @Course_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Topic WHERE Topic_ID = @Topic_ID)
            THROW 50111, 'Topic not found.', 1;

        IF NOT EXISTS (SELECT 1 FROM Course WHERE Course_ID = @Course_ID)
            THROW 50112, 'Course not found.', 1;

        IF EXISTS (SELECT 1 FROM Topic WHERE Topic_Name = @Topic_Name
                     AND Course_ID = @Course_ID AND Topic_ID <> @Topic_ID)
            THROW 50114, 'This topic already exists in this course.', 1;

        UPDATE Topic
        SET Topic_Name = @Topic_Name,
            Course_ID  = @Course_ID
        WHERE Topic_ID = @Topic_ID;

        SELECT @@ROWCOUNT AS Rows_Affected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 12) sp_Topic_Delete
-- Params: @Topic_ID | Output: Rows_Affected
-- Errors: 50111 topic not found | 50113 topic still referenced (FK 547)
IF OBJECT_ID('dbo.sp_Topic_Delete','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Topic_Delete;
GO
CREATE PROCEDURE dbo.sp_Topic_Delete
    @Topic_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Topic WHERE Topic_ID = @Topic_ID)
            THROW 50111, 'Topic not found.', 1;

        DELETE FROM Topic WHERE Topic_ID = @Topic_ID;

        SELECT @@ROWCOUNT AS Rows_Affected;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547
            THROW 50113, 'Cannot delete: this topic is still referenced by other records.', 1;
        THROW;
    END CATCH
END;
GO
