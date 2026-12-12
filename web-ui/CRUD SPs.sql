USE ITI_Exam_DB;
GO

-- 1. Instructor 
-- Params: @Instructor_ID (optional), @Dept_ID (optional)  - NULL = no filter
-- Output: result set (Instructor_ID, F_Name, L_Name, Email, Dept_ID)
CREATE OR ALTER PROCEDURE sp_Instructor_Select
    @Instructor_ID INT = NULL,
    @Dept_ID       INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Instructor_ID, F_Name, L_Name, Email, Dept_ID
    FROM   Instructor
    WHERE  (@Instructor_ID IS NULL OR Instructor_ID = @Instructor_ID)
      AND  (@Dept_ID       IS NULL OR Dept_ID       = @Dept_ID);
END;
GO

-- Params: @F_Name, @L_Name, @Email, @Dept_ID
-- Output: New_Instructor_ID (error if the department is not found or the email is already used)
CREATE OR ALTER PROCEDURE sp_Instructor_Insert
    @F_Name  NVARCHAR(50),
    @L_Name  NVARCHAR(50),
    @Email   NVARCHAR(150),
    @Dept_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
        THROW 50051, 'Department not found.', 1;
    IF EXISTS (SELECT 1 FROM Instructor WHERE Email = @Email)
        THROW 50053, 'An instructor with this email already exists.', 1;

    BEGIN TRY
        INSERT INTO Instructor (F_Name, L_Name, Email, Dept_ID)
        VALUES (@F_Name, @L_Name, @Email, @Dept_ID);

        SELECT SCOPE_IDENTITY() AS New_Instructor_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Params: @Instructor_ID, @F_Name, @L_Name, @Email, @Dept_ID
-- Output: none (error if the instructor or the department is not found, or the email belongs to another instructor)
CREATE OR ALTER PROCEDURE sp_Instructor_Update
    @Instructor_ID INT,
    @F_Name        NVARCHAR(50),
    @L_Name        NVARCHAR(50),
    @Email         NVARCHAR(150),
    @Dept_ID       INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Instructor WHERE Instructor_ID = @Instructor_ID)
        THROW 50052, 'Instructor not found.', 1;
    IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
        THROW 50051, 'Department not found.', 1;
    IF EXISTS (SELECT 1 FROM Instructor WHERE Email = @Email AND Instructor_ID <> @Instructor_ID)
        THROW 50053, 'Another instructor already uses this email.', 1;

    BEGIN TRY
        UPDATE Instructor
        SET    F_Name  = @F_Name,
               L_Name  = @L_Name,
               Email   = @Email,
               Dept_ID = @Dept_ID
        WHERE  Instructor_ID = @Instructor_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Params: @Instructor_ID
-- Output: none (error if not found or the instructor still has exams; his Instructor_Course rows are deleted automatically)
CREATE OR ALTER PROCEDURE sp_Instructor_Delete
    @Instructor_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Instructor WHERE Instructor_ID = @Instructor_ID)
        THROW 50052, 'Instructor not found.', 1;

    BEGIN TRY
        DELETE FROM Instructor WHERE Instructor_ID = @Instructor_ID;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547
            THROW 50054, 'Cannot delete this instructor because he/she still has exams.', 1;
        THROW;
    END CATCH
END;
GO

-- 2. Instructor_Course 
-- Params: @Instructor_ID (optional), @Course_ID (optional)  - NULL = no filter
-- Output: result set (Instructor_ID, Instructor_Name, Course_ID, Course_Name)
CREATE OR ALTER PROCEDURE sp_Instructor_Course_Select
    @Instructor_ID INT = NULL,
    @Course_ID     INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ic.Instructor_ID,
           i.F_Name + N' ' + i.L_Name AS Instructor_Name,
           ic.Course_ID,
           c.Course_Name
    FROM   Instructor_Course ic
    JOIN   Instructor i ON i.Instructor_ID = ic.Instructor_ID
    JOIN   Course     c ON c.Course_ID     = ic.Course_ID
    WHERE  (@Instructor_ID IS NULL OR ic.Instructor_ID = @Instructor_ID)
      AND  (@Course_ID     IS NULL OR ic.Course_ID     = @Course_ID);
END;
GO

-- Params: @Instructor_ID, @Course_ID
-- Output: none (error if the instructor or the course is not found, or the assignment already exists)
CREATE OR ALTER PROCEDURE sp_Instructor_Course_Insert
    @Instructor_ID INT,
    @Course_ID     INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Instructor WHERE Instructor_ID = @Instructor_ID)
        THROW 50061, 'Instructor not found.', 1;
    IF NOT EXISTS (SELECT 1 FROM Course WHERE Course_ID = @Course_ID)
        THROW 50062, 'Course not found.', 1;
    IF EXISTS (SELECT 1 FROM Instructor_Course WHERE Instructor_ID = @Instructor_ID AND Course_ID = @Course_ID)
        THROW 50063, 'This instructor is already assigned to this course.', 1;

    BEGIN TRY
        INSERT INTO Instructor_Course (Instructor_ID, Course_ID)
        VALUES (@Instructor_ID, @Course_ID);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- This table has no columns besides its key, so "update" moves an assignment to a new instructor and/or course.
-- Params: @Instructor_ID, @Course_ID (current assignment), @New_Instructor_ID, @New_Course_ID (new assignment)
-- Output: none (error if the current assignment, the new instructor or the new course is not found, or the new assignment already exists)
CREATE OR ALTER PROCEDURE sp_Instructor_Course_Update
    @Instructor_ID     INT,
    @Course_ID         INT,
    @New_Instructor_ID INT,
    @New_Course_ID     INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Instructor_Course WHERE Instructor_ID = @Instructor_ID AND Course_ID = @Course_ID)
        THROW 50064, 'Assignment not found.', 1;
    IF NOT EXISTS (SELECT 1 FROM Instructor WHERE Instructor_ID = @New_Instructor_ID)
        THROW 50061, 'Instructor not found.', 1;
    IF NOT EXISTS (SELECT 1 FROM Course WHERE Course_ID = @New_Course_ID)
        THROW 50062, 'Course not found.', 1;
    IF (@New_Instructor_ID <> @Instructor_ID OR @New_Course_ID <> @Course_ID)
       AND EXISTS (SELECT 1 FROM Instructor_Course
                   WHERE Instructor_ID = @New_Instructor_ID AND Course_ID = @New_Course_ID)
        THROW 50063, 'This instructor is already assigned to this course.', 1;

    BEGIN TRY
        UPDATE Instructor_Course
        SET    Instructor_ID = @New_Instructor_ID,
               Course_ID     = @New_Course_ID
        WHERE  Instructor_ID = @Instructor_ID
          AND  Course_ID     = @Course_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Params: @Instructor_ID, @Course_ID
-- Output: none (error if the assignment is not found)
CREATE OR ALTER PROCEDURE sp_Instructor_Course_Delete
    @Instructor_ID INT,
    @Course_ID     INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Instructor_Course WHERE Instructor_ID = @Instructor_ID AND Course_ID = @Course_ID)
        THROW 50064, 'Assignment not found.', 1;

    BEGIN TRY
        DELETE FROM Instructor_Course
        WHERE  Instructor_ID = @Instructor_ID
          AND  Course_ID     = @Course_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 3. Student_Course 
-- Params: @Student_ID (optional), @Course_ID (optional)  - NULL = no filter
-- Output: result set (Student_ID, Student_Name, Course_ID, Course_Name, Enroll_Date, Grade)
CREATE OR ALTER PROCEDURE sp_Student_Course_Select
    @Student_ID INT = NULL,
    @Course_ID  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT sc.Student_ID,
           s.F_Name + N' ' + s.L_Name AS Student_Name,
           sc.Course_ID,
           c.Course_Name,
           sc.Enroll_Date,
           sc.Grade
    FROM   Student_Course sc
    JOIN   Student s ON s.Student_ID = sc.Student_ID
    JOIN   Course  c ON c.Course_ID  = sc.Course_ID
    WHERE  (@Student_ID IS NULL OR sc.Student_ID = @Student_ID)
      AND  (@Course_ID  IS NULL OR sc.Course_ID  = @Course_ID);
END;
GO

-- Params: @Student_ID, @Course_ID, @Enroll_Date (optional, default today), @Grade (optional, 0-100)
-- Output: none (error if the student or the course is not found, the enrollment already exists, or the grade is out of range)
CREATE OR ALTER PROCEDURE sp_Student_Course_Insert
    @Student_ID  INT,
    @Course_ID   INT,
    @Enroll_Date DATE         = NULL,
    @Grade       DECIMAL(5,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Student WHERE Student_ID = @Student_ID)
        THROW 50071, 'Student not found.', 1;
    IF NOT EXISTS (SELECT 1 FROM Course WHERE Course_ID = @Course_ID)
        THROW 50072, 'Course not found.', 1;
    IF EXISTS (SELECT 1 FROM Student_Course WHERE Student_ID = @Student_ID AND Course_ID = @Course_ID)
        THROW 50073, 'This student is already enrolled in this course.', 1;
    IF @Grade IS NOT NULL AND (@Grade < 0 OR @Grade > 100)
        THROW 50075, 'Grade must be between 0 and 100.', 1;

    BEGIN TRY
        INSERT INTO Student_Course (Student_ID, Course_ID, Enroll_Date, Grade)
        VALUES (@Student_ID, @Course_ID, ISNULL(@Enroll_Date, CAST(GETDATE() AS DATE)), @Grade);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Params: @Student_ID, @Course_ID, @Enroll_Date (optional, NULL = keep the current date), @Grade (NULL clears the grade)
-- Output: none (error if the enrollment is not found or the grade is out of range)
CREATE OR ALTER PROCEDURE sp_Student_Course_Update
    @Student_ID  INT,
    @Course_ID   INT,
    @Enroll_Date DATE         = NULL,
    @Grade       DECIMAL(5,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Student_Course WHERE Student_ID = @Student_ID AND Course_ID = @Course_ID)
        THROW 50074, 'Enrollment not found.', 1;
    IF @Grade IS NOT NULL AND (@Grade < 0 OR @Grade > 100)
        THROW 50075, 'Grade must be between 0 and 100.', 1;

    BEGIN TRY
        UPDATE Student_Course
        SET    Enroll_Date = ISNULL(@Enroll_Date, Enroll_Date),
               Grade       = @Grade
        WHERE  Student_ID = @Student_ID
          AND  Course_ID  = @Course_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Params: @Student_ID, @Course_ID
-- Output: none (error if the enrollment is not found)
CREATE OR ALTER PROCEDURE sp_Student_Course_Delete
    @Student_ID INT,
    @Course_ID  INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Student_Course WHERE Student_ID = @Student_ID AND Course_ID = @Course_ID)
        THROW 50074, 'Enrollment not found.', 1;

    BEGIN TRY
        DELETE FROM Student_Course
        WHERE  Student_ID = @Student_ID
          AND  Course_ID  = @Course_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO