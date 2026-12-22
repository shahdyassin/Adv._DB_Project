USE ITI_Exam_DB;
GO

-- 1. Students by Department
-- Parameter: @Dept_ID

CREATE OR ALTER PROCEDURE SP_StudentsByDepartment
    @Dept_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Department WHERE Dept_ID = @Dept_ID)
            THROW 50001, 'Department not found.', 1;

        SELECT
            S.Student_ID,
            S.F_Name + N' ' + S.L_Name AS Student_Name,
            S.Email,
            S.Birth_Date,
            D.Dept_ID,
            D.Dept_Name,
            B.Branch_Name
        FROM Student S
        INNER JOIN Department D
            ON S.Dept_ID = D.Dept_ID
        LEFT JOIN Branch B
            ON D.Branch_ID = B.Branch_ID
        WHERE D.Dept_ID = @Dept_ID
        ORDER BY
            D.Dept_ID,
            S.Student_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO


-- 2. Student Grades
-- Parameter: @Student_ID

CREATE OR ALTER PROCEDURE SP_StudentGrades
    @Student_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Student WHERE Student_ID = @Student_ID)
            THROW 50002, 'Student not found.', 1;

        SELECT
            S.Student_ID,
            S.F_Name + N' ' + S.L_Name AS Student_Name,
            C.Course_ID,
            C.Course_Name,
            CASE
                WHEN SC.Grade IS NULL THEN 'No Grade'
                ELSE CAST(SC.Grade AS VARCHAR(20))
            END AS Grade,
            SC.Enroll_Date
        FROM Student S
        INNER JOIN Student_Course SC
            ON S.Student_ID = SC.Student_ID
        INNER JOIN Course C
            ON SC.Course_ID = C.Course_ID
        WHERE S.Student_ID = @Student_ID
        ORDER BY
            S.Student_ID,
            C.Course_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO


-- 3. Instructor Courses
-- Parameter: @Instructor_ID

CREATE OR ALTER PROCEDURE SP_InstructorCourses
    @Instructor_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Instructor WHERE Instructor_ID = @Instructor_ID)
            THROW 50003, 'Instructor not found.', 1;

        SELECT
            I.Instructor_ID,
            I.F_Name + N' ' + I.L_Name AS Instructor_Name,
            C.Course_ID,
            C.Course_Name,
            COUNT(SC.Student_ID) AS NumberOfStudents
        FROM Instructor I
        INNER JOIN Instructor_Course IC
            ON I.Instructor_ID = IC.Instructor_ID
        INNER JOIN Course C
            ON IC.Course_ID = C.Course_ID
        LEFT JOIN Student_Course SC
            ON C.Course_ID = SC.Course_ID
        WHERE I.Instructor_ID = @Instructor_ID
        GROUP BY
            I.Instructor_ID,
            I.F_Name,
            I.L_Name,
            C.Course_ID,
            C.Course_Name
        ORDER BY
            I.Instructor_ID,
            C.Course_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO


-- 4. Course Topics
-- Parameter: @Course_ID

CREATE OR ALTER PROCEDURE SP_CourseTopics
    @Course_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course WHERE Course_ID = @Course_ID)
            THROW 50004, 'Course not found.', 1;

        SELECT
            C.Course_ID,
            C.Course_Name,
            T.Topic_ID,
            T.Topic_Name
        FROM Course C
        INNER JOIN Topic T
            ON C.Course_ID = T.Course_ID
        WHERE C.Course_ID = @Course_ID
        ORDER BY
            C.Course_ID,
            T.Topic_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO


-- 5. Exam Questions
-- Parameter: @Exam_ID

CREATE OR ALTER PROCEDURE SP_ExamQuestions
    @Exam_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exam WHERE Exam_ID = @Exam_ID)
            THROW 50005, 'Exam not found.', 1;

        SELECT
            E.Exam_ID,
            E.Exam_Date,
            C.Course_Name,
            E.Total_Degree,
            Q.Question_ID,
            Q.Question_Text,
            QT.Type_Name,
            T.Topic_Name,
            Q.Grade,
            CH.Choice_ID,
            CH.Choice_Text,
            CASE
                WHEN EXISTS (
                    SELECT 1
                    FROM Model_Answer MA
                    WHERE MA.Question_ID = Q.Question_ID
                      AND MA.Choice_ID = CH.Choice_ID
                )
                THEN 1
                ELSE 0
            END AS Is_Correct_Choice
        FROM Exam E
        INNER JOIN Course C
            ON E.Course_ID = C.Course_ID
        INNER JOIN Exam_Question EQ
            ON E.Exam_ID = EQ.Exam_ID
        INNER JOIN Question Q
            ON EQ.Question_ID = Q.Question_ID
        LEFT JOIN Question_Type QT
            ON Q.Type_ID = QT.Type_ID
        LEFT JOIN Topic T
            ON Q.Topic_ID = T.Topic_ID
        LEFT JOIN Choice CH
            ON Q.Question_ID = CH.Question_ID
        WHERE E.Exam_ID = @Exam_ID
        ORDER BY
            E.Exam_ID,
            Q.Question_ID,
            CH.Choice_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO


-- 6. Student Exam Answers
-- Parameters: @Exam_ID, @Student_ID

CREATE OR ALTER PROCEDURE SP_StudentExamAnswers
    @Exam_ID INT,
    @Student_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exam WHERE Exam_ID = @Exam_ID)
            THROW 50006, 'Exam not found.', 1;

        IF NOT EXISTS (SELECT 1 FROM Student WHERE Student_ID = @Student_ID)
            THROW 50007, 'Student not found.', 1;

        IF NOT EXISTS (SELECT 1 FROM Student_Exam
                       WHERE Exam_ID = @Exam_ID AND Student_ID = @Student_ID)
            THROW 50008, 'This student did not take this exam.', 1;

        SELECT
            S.Student_ID,
            S.F_Name + N' ' + S.L_Name AS Student_Name,
            E.Exam_ID,
            E.Exam_Date,
            C.Course_Name,
            Q.Question_ID,
            Q.Question_Text,
            Q.Grade AS Question_Grade,
            SA.Choice_ID AS Student_Choice_ID,
            CH.Choice_Text AS Student_Answer,
            (
                SELECT STUFF((
                    SELECT N', ' + C2.Choice_Text
                    FROM Model_Answer MA
                    INNER JOIN Choice C2
                        ON C2.Choice_ID = MA.Choice_ID
                       AND C2.Question_ID = MA.Question_ID
                    WHERE MA.Question_ID = Q.Question_ID
                    ORDER BY C2.Choice_ID
                    FOR XML PATH(''), TYPE
                ).value('.', 'NVARCHAR(MAX)'), 1, 2, N'')
            ) AS Correct_Answer,
            ISNULL(SA.Is_Correct, 0) AS Is_Correct,
            SE.Total_Score
        FROM Student_Exam SE
        INNER JOIN Student S
            ON SE.Student_ID = S.Student_ID
        INNER JOIN Exam E
            ON SE.Exam_ID = E.Exam_ID
        INNER JOIN Course C
            ON E.Course_ID = C.Course_ID
        INNER JOIN Exam_Question EQ
            ON E.Exam_ID = EQ.Exam_ID
        INNER JOIN Question Q
            ON EQ.Question_ID = Q.Question_ID
        LEFT JOIN Student_Answer SA
            ON SA.Student_ID = S.Student_ID
           AND SA.Exam_ID = E.Exam_ID
           AND SA.Question_ID = Q.Question_ID
        LEFT JOIN Choice CH
            ON SA.Choice_ID = CH.Choice_ID
           AND SA.Question_ID = CH.Question_ID
        WHERE E.Exam_ID = @Exam_ID
          AND S.Student_ID = @Student_ID
        ORDER BY
            S.Student_ID,
            E.Exam_ID,
            Q.Question_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO