USE ITI_Exam_DB;
GO

CREATE OR ALTER VIEW vw_Student_Grade
AS
SELECT
    s.Student_ID,
    s.Full_Name AS Student_Name,
    d.Dept_Name,
    c.Course_ID,
    c.Course_Name,
    e.Exam_ID,
    e.Exam_Date,
    se.Submit_Time,
    e.Total_Degree,
    ISNULL(sc.Score, 0)  AS Score,
    CAST(ISNULL(sc.Score, 0) * 100.0 / e.Total_Degree AS DECIMAL(5,2)) AS Percentage,
    CASE
        WHEN se.Submit_Time IS NULL THEN N'Not submitted'
        WHEN ISNULL(sc.Score, 0) * 100.0 / e.Total_Degree >= 60 THEN N'Pass'
        ELSE N'Fail'
    END AS Result
FROM Student_Exam se
JOIN Student     s ON s.Student_ID = se.Student_ID
JOIN Department  d ON d.Dept_ID    = s.Dept_ID
JOIN Exam        e ON e.Exam_ID    = se.Exam_ID
JOIN Course      c ON c.Course_ID  = e.Course_ID
OUTER APPLY (
    -- sum the degrees of the questions the student answered correctly
    SELECT SUM(eq.Degree) AS Score
    FROM   Student_Answer sa
    JOIN   Exam_Question  eq ON eq.Exam_ID     = sa.Exam_ID
                            AND eq.Question_ID = sa.Question_ID
    LEFT JOIN Model_Answer ma ON ma.Question_ID = sa.Question_ID
    WHERE  sa.Student_Exam_ID = se.Student_Exam_ID
      AND (
            (sa.Choice_ID IS NOT NULL AND sa.Choice_ID = ma.Choice_ID)  -- MCQ / True-False: matches Model_Answer
         OR (sa.Choice_ID IS NULL     AND sa.Is_Correct = 1)            -- Text: graded value
          )
) sc;
GO

/* Test*/
SELECT * FROM vw_Student_Grade;
SELECT * FROM vw_Student_Grade WHERE Student_ID = 1 ORDER BY Exam_Date;