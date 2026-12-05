USE ITI_Exam_DB;
GO

CREATE OR ALTER VIEW vw_Student_Grade
AS
SELECT
    s.Student_ID,
    s.F_Name + N' ' + s.L_Name AS Student_Name,
    d.Dept_Name,
    c.Course_ID,
    c.Course_Name,
    e.Exam_ID,
    e.Exam_Date,
    se.Submit_Time,
    e.Total_Degree,
    se.Total_Score AS Score,
    CAST(p.Pct AS DECIMAL(5,2)) AS Percentage,
    CASE
        WHEN se.Submit_Time IS NULL THEN N'Not submitted'
        WHEN se.Total_Score IS NULL THEN N'Not corrected'
        WHEN p.Pct >= 60 THEN N'Pass'
        ELSE N'Fail'
    END AS Result
FROM Student_Exam se
JOIN Student     s ON s.Student_ID = se.Student_ID
JOIN Department  d ON d.Dept_ID    = s.Dept_ID
JOIN Exam        e ON e.Exam_ID    = se.Exam_ID
JOIN Course      c ON c.Course_ID  = e.Course_ID
OUTER APPLY (
    -- sum of the grades of all the questions in this exam
    SELECT SUM(q.Grade) AS Max_Score
    FROM   Exam_Question eq
    JOIN   Question      q ON q.Question_ID = eq.Question_ID
    WHERE  eq.Exam_ID = e.Exam_ID
) m
CROSS APPLY (
    SELECT se.Total_Score * 100.0 / NULLIF(m.Max_Score, 0) AS Pct
) p;
GO

/* Test*/
SELECT * FROM vw_Student_Grade;
SELECT * FROM vw_Student_Grade WHERE Student_ID = 1 ORDER BY Exam_Date;