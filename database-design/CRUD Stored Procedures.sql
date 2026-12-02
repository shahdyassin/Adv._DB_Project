USE ITI_Exam_DB;
GO

/* 1. ITI*/
CREATE OR ALTER PROCEDURE sp_ITI_Select
    @ITI_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ITI_ID, ITI_Name, Address
    FROM   ITI
    WHERE  @ITI_ID IS NULL OR ITI_ID = @ITI_ID;
END;
GO

CREATE OR ALTER PROCEDURE sp_ITI_Insert
    @ITI_Name NVARCHAR(100),
    @Address  NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO ITI (ITI_Name, Address)
        VALUES (@ITI_Name, @Address);

        SELECT SCOPE_IDENTITY() AS New_ITI_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_ITI_Update
    @ITI_ID   INT,
    @ITI_Name NVARCHAR(100),
    @Address  NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM ITI WHERE ITI_ID = @ITI_ID)
        THROW 50001, 'ITI not found.', 1;

    BEGIN TRY
        UPDATE ITI
        SET    ITI_Name = @ITI_Name,
               Address  = @Address
        WHERE  ITI_ID = @ITI_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_ITI_Delete
    @ITI_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM ITI WHERE ITI_ID = @ITI_ID)
        THROW 50002, 'ITI not found.', 1;

    BEGIN TRY
        DELETE FROM ITI WHERE ITI_ID = @ITI_ID;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547
            THROW 50003, 'Cannot delete this ITI because it still has branches.', 1;
        THROW;
    END CATCH
END;
GO

/* 2. Branch*/
CREATE OR ALTER PROCEDURE sp_Branch_Select
    @Branch_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Branch_ID, Branch_Name, Location, ITI_ID
    FROM   Branch
    WHERE  @Branch_ID IS NULL OR Branch_ID = @Branch_ID;
END;
GO

CREATE OR ALTER PROCEDURE sp_Branch_Insert
    @Branch_Name NVARCHAR(100),
    @Location    NVARCHAR(200) = NULL,
    @ITI_ID      INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM ITI WHERE ITI_ID = @ITI_ID)
        THROW 50011, 'ITI not found.', 1;

    BEGIN TRY
        INSERT INTO Branch (Branch_Name, Location, ITI_ID)
        VALUES (@Branch_Name, @Location, @ITI_ID);

        SELECT SCOPE_IDENTITY() AS New_Branch_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Branch_Update
    @Branch_ID   INT,
    @Branch_Name NVARCHAR(100),
    @Location    NVARCHAR(200) = NULL,
    @ITI_ID      INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Branch WHERE Branch_ID = @Branch_ID)
        THROW 50012, 'Branch not found.', 1;
    IF NOT EXISTS (SELECT 1 FROM ITI WHERE ITI_ID = @ITI_ID)
        THROW 50011, 'ITI not found.', 1;

    BEGIN TRY
        UPDATE Branch
        SET    Branch_Name = @Branch_Name,
               Location    = @Location,
               ITI_ID      = @ITI_ID
        WHERE  Branch_ID = @Branch_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Branch_Delete
    @Branch_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Branch WHERE Branch_ID = @Branch_ID)
        THROW 50013, 'Branch not found.', 1;

    BEGIN TRY
        DELETE FROM Branch WHERE Branch_ID = @Branch_ID;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547
            THROW 50014, 'Cannot delete this branch because it still has departments.', 1;
        THROW;
    END CATCH
END;
GO

/* 3. Department*/
CREATE OR ALTER PROCEDURE sp_Department_Select
    @Dept_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Dept_ID, Dept_Name, Branch_ID
    FROM   Department
    WHERE  @Dept_ID IS NULL OR Dept_ID = @Dept_ID;
END;
GO

CREATE OR ALTER PROCEDURE sp_Department_Insert
    @Dept_Name NVARCHAR(100),
    @Branch_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Branch WHERE Branch_ID = @Branch_ID)
        THROW 50021, 'Branch not found.', 1;

    BEGIN TRY
        INSERT INTO Department (Dept_Name, Branch_ID)
        VALUES (@Dept_Name, @Branch_ID);

        SELECT SCOPE_IDENTITY() AS New_Dept_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Department_Update
    @Dept_ID   INT,
    @Dept_Name NVARCHAR(100),
    @Branch_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
        THROW 50022, 'Department not found.', 1;
    IF NOT EXISTS (SELECT 1 FROM Branch WHERE Branch_ID = @Branch_ID)
        THROW 50021, 'Branch not found.', 1;

    BEGIN TRY
        UPDATE Department
        SET    Dept_Name = @Dept_Name,
               Branch_ID = @Branch_ID
        WHERE  Dept_ID = @Dept_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Department_Delete
    @Dept_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
        THROW 50023, 'Department not found.', 1;

    BEGIN TRY
        DELETE FROM Department WHERE Dept_ID = @Dept_ID;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547
            THROW 50024, 'Cannot delete this department because it still has students or instructors.', 1;
        THROW;
    END CATCH
END;
GO

/* 4. Question_Type*/
CREATE OR ALTER PROCEDURE sp_Question_Type_Select
    @Type_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Type_ID, Type_Name
    FROM   Question_Type
    WHERE  @Type_ID IS NULL OR Type_ID = @Type_ID;
END;
GO

CREATE OR ALTER PROCEDURE sp_Question_Type_Insert
    @Type_Name NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO Question_Type (Type_Name)
        VALUES (@Type_Name);

        SELECT SCOPE_IDENTITY() AS New_Type_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Question_Type_Update
    @Type_ID   INT,
    @Type_Name NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Question_Type WHERE Type_ID = @Type_ID)
        THROW 50031, 'Question type not found.', 1;

    BEGIN TRY
        UPDATE Question_Type
        SET    Type_Name = @Type_Name
        WHERE  Type_ID = @Type_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Question_Type_Delete
    @Type_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Question_Type WHERE Type_ID = @Type_ID)
        THROW 50032, 'Question type not found.', 1;

    BEGIN TRY
        DELETE FROM Question_Type WHERE Type_ID = @Type_ID;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547
            THROW 50033, 'Cannot delete this question type because questions still use it.', 1;
        THROW;
    END CATCH
END;
GO

/* 5. Model_Answer*/
CREATE OR ALTER PROCEDURE sp_Model_Answer_Select
    @Model_Answer_ID INT = NULL,
    @Question_ID     INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Model_Answer_ID, Question_ID, Choice_ID, Answer_Text
    FROM   Model_Answer
    WHERE  (@Model_Answer_ID IS NULL OR Model_Answer_ID = @Model_Answer_ID)
      AND  (@Question_ID     IS NULL OR Question_ID     = @Question_ID);
END;
GO

CREATE OR ALTER PROCEDURE sp_Model_Answer_Insert
    @Question_ID INT,
    @Choice_ID   INT            = NULL,
    @Answer_Text NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Question WHERE Question_ID = @Question_ID)
        THROW 50041, 'Question not found.', 1;
    IF @Choice_ID IS NULL AND @Answer_Text IS NULL
        THROW 50046, 'Provide a Choice_ID or an Answer_Text.', 1;
    IF @Choice_ID IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM Choice WHERE Choice_ID = @Choice_ID AND Question_ID = @Question_ID)
        THROW 50042, 'This choice does not belong to the question.', 1;
    IF EXISTS (SELECT 1 FROM Model_Answer WHERE Question_ID = @Question_ID)
        THROW 50043, 'This question already has a model answer. Use sp_Model_Answer_Update.', 1;

    BEGIN TRY
        INSERT INTO Model_Answer (Question_ID, Choice_ID, Answer_Text)
        VALUES (@Question_ID, @Choice_ID, @Answer_Text);

        SELECT SCOPE_IDENTITY() AS New_Model_Answer_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Model_Answer_Update
    @Model_Answer_ID INT,
    @Choice_ID       INT            = NULL,
    @Answer_Text     NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Question_ID INT;
    SELECT @Question_ID = Question_ID FROM Model_Answer WHERE Model_Answer_ID = @Model_Answer_ID;

    IF @Question_ID IS NULL
        THROW 50044, 'Model answer not found.', 1;
    IF @Choice_ID IS NULL AND @Answer_Text IS NULL
        THROW 50046, 'Provide a Choice_ID or an Answer_Text.', 1;
    IF @Choice_ID IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM Choice WHERE Choice_ID = @Choice_ID AND Question_ID = @Question_ID)
        THROW 50042, 'This choice does not belong to the question.', 1;

    BEGIN TRY
        UPDATE Model_Answer
        SET    Choice_ID   = @Choice_ID,
               Answer_Text = @Answer_Text
        WHERE  Model_Answer_ID = @Model_Answer_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_Model_Answer_Delete
    @Model_Answer_ID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Model_Answer WHERE Model_Answer_ID = @Model_Answer_ID)
        THROW 50045, 'Model answer not found.', 1;

    BEGIN TRY
        DELETE FROM Model_Answer WHERE Model_Answer_ID = @Model_Answer_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO