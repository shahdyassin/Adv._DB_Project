use ITI_Exam_DB;
go

/*
    this script can be run more than once. it checks for existing rows
    before adding them.
*/

set nocount on;
go

/* ---------------------------------------------------------------
   1. add two exams if they are not already in the database
   --------------------------------------------------------------- */

insert into dbo.Exam (Exam_Date, Duration_Min, Total_Degree, Course_ID, Instructor_ID)
select v.Exam_Date, v.Duration_Min, question_totals.Total_Degree, c.Course_ID, i.Instructor_ID
from (values
    (convert(datetime, '2027-01-15T09:00:00', 126), 60, N'SQL Server', N'ahmed.hassan@iti.gov.eg'),
    (convert(datetime, '2027-01-16T09:00:00', 126), 45, N'Python Programming', N'mona.adel@iti.gov.eg')
) as v (Exam_Date, Duration_Min, Course_Name, Instructor_Email)
join dbo.Course as c
    on c.Course_Name = v.Course_Name
join dbo.Instructor as i
    on i.Email = v.Instructor_Email
cross apply (
    select sum(q.Grade) as Total_Degree
    from dbo.Question as q
    join dbo.Topic as t on t.Topic_ID = q.Topic_ID
    where t.Course_ID = c.Course_ID
      and (
            (v.Course_Name = N'SQL Server' and q.Question_Text in (
                N'Which JOIN returns only the matching rows from both tables?',
                N'A LEFT JOIN returns all rows from the left table.',
                N'Which constraint uniquely identifies each row and cannot be NULL?',
                N'A FOREIGN KEY enforces referential integrity between two tables.'
            ))
         or (v.Course_Name = N'Python Programming' and q.Question_Text in (
                N'Which of these Python types is immutable?',
                N'A Python function without a return statement returns None.',
                N'Which keyword defines a function in Python?'
            ))
      )
) as question_totals
where not exists (
    select 1
    from dbo.Exam as old_exam
    where old_exam.Exam_Date = v.Exam_Date
      and old_exam.Course_ID = c.Course_ID
      and old_exam.Instructor_ID = i.Instructor_ID
);

/* ---------------------------------------------------------------
   2. add the course questions to each exam
   --------------------------------------------------------------- */

insert into dbo.Exam_Question (Exam_ID, Question_ID)
select e.Exam_ID, q.Question_ID
from (values
    (N'SQL Server', N'Which JOIN returns only the matching rows from both tables?'),
    (N'SQL Server', N'A LEFT JOIN returns all rows from the left table.'),
    (N'SQL Server', N'Which constraint uniquely identifies each row and cannot be NULL?'),
    (N'SQL Server', N'A FOREIGN KEY enforces referential integrity between two tables.'),
    (N'Python Programming', N'Which of these Python types is immutable?'),
    (N'Python Programming', N'A Python function without a return statement returns None.'),
    (N'Python Programming', N'Which keyword defines a function in Python?')
) as chosen (Course_Name, Question_Text)
join dbo.Course as c
    on c.Course_Name = chosen.Course_Name
join dbo.Exam as e
    on e.Course_ID = c.Course_ID
   and e.Exam_Date = case
        when chosen.Course_Name = N'SQL Server' then convert(datetime, '2027-01-15T09:00:00', 126)
        else convert(datetime, '2027-01-16T09:00:00', 126)
   end
join dbo.Question as q
    on q.Question_Text = chosen.Question_Text
join dbo.Topic as t
    on t.Topic_ID = q.Topic_ID
   and t.Course_ID = c.Course_ID
where not exists (
    select 1
    from dbo.Exam_Question as old_link
    where old_link.Exam_ID = e.Exam_ID
      and old_link.Question_ID = q.Question_ID
);

-- keep each exam's total degree equal to the grades of its linked questions.
update e
set Total_Degree = question_totals.Total_Degree
from dbo.Exam as e
cross apply (
    select sum(q.Grade) as Total_Degree
    from dbo.Exam_Question as eq
    join dbo.Question as q on q.Question_ID = eq.Question_ID
    where eq.Exam_ID = e.Exam_ID
) as question_totals
where e.Exam_Date in (
    convert(datetime, '2027-01-15T09:00:00', 126),
    convert(datetime, '2027-01-16T09:00:00', 126)
);

/* ---------------------------------------------------------------
   3. create student exam attempts
   one attempt is left unsubmitted for testing in-progress exams.
   --------------------------------------------------------------- */

insert into dbo.Student_Exam (Student_ID, Exam_ID, Start_Time, Submit_Time, Total_Score)
select s.Student_ID, e.Exam_ID, v.Start_Time, v.Submit_Time, null
from (values
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         convert(datetime, '2027-01-15T09:00:00', 126), convert(datetime, '2027-01-15T09:48:00', 126)),
    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         convert(datetime, '2027-01-15T09:00:00', 126), convert(datetime, '2027-01-15T09:55:00', 126)),
    (N'youssef.nabil@student.iti.gov.eg', N'SQL Server',         convert(datetime, '2027-01-15T09:00:00', 126), null),
    (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', convert(datetime, '2027-01-16T09:00:00', 126), convert(datetime, '2027-01-16T09:32:00', 126)),
    (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', convert(datetime, '2027-01-16T09:00:00', 126), convert(datetime, '2027-01-16T09:40:00', 126))
) as v (Student_Email, Course_Name, Start_Time, Submit_Time)
join dbo.Student as s
    on s.Email = v.Student_Email
join dbo.Course as c
    on c.Course_Name = v.Course_Name
join dbo.Exam as e
    on e.Course_ID = c.Course_ID
   and e.Exam_Date = case
        when v.Course_Name = N'SQL Server' then convert(datetime, '2027-01-15T09:00:00', 126)
        else convert(datetime, '2027-01-16T09:00:00', 126)
   end
where not exists (
    select 1
    from dbo.Student_Exam as old_attempt
    where old_attempt.Student_ID = s.Student_ID
      and old_attempt.Exam_ID = e.Exam_ID
);

/* ---------------------------------------------------------------
   4. add sample answers
   Choice_ID is found by matching the question and answer text.
   Some answers are intentionally incorrect for correction testing.
   --------------------------------------------------------------- */

insert into dbo.Student_Answer (Student_ID, Exam_ID, Question_ID, Choice_ID, Is_Correct)
select s.Student_ID, e.Exam_ID, q.Question_ID, ch.Choice_ID, null
from (values
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?',               N'INNER JOIN'),
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.',                         N'True'),
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?',       N'PRIMARY KEY'),
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.',        N'True'),

    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?',               N'LEFT JOIN'),
    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.',                         N'False'),
    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?',       N'PRIMARY KEY'),
    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.',        N'True'),

    (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'Which of these Python types is immutable?',                                 N'tuple'),
    (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'A Python function without a return statement returns None.',                N'True'),
    (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'Which keyword defines a function in Python?',                               N'def'),

    (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'Which of these Python types is immutable?',                                 N'list'),
    (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'A Python function without a return statement returns None.',                null),
    (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'Which keyword defines a function in Python?',                               N'function')
) as v (Student_Email, Course_Name, Question_Text, Choice_Text)
join dbo.Student as s
    on s.Email = v.Student_Email
join dbo.Course as c
    on c.Course_Name = v.Course_Name
join dbo.Exam as e
    on e.Course_ID = c.Course_ID
   and e.Exam_Date = case
        when v.Course_Name = N'SQL Server' then convert(datetime, '2027-01-15T09:00:00', 126)
        else convert(datetime, '2027-01-16T09:00:00', 126)
   end
join dbo.Question as q
    on q.Question_Text = v.Question_Text
join dbo.Exam_Question as eq
    on eq.Exam_ID = e.Exam_ID
   and eq.Question_ID = q.Question_ID
left join dbo.Choice as ch
    on ch.Question_ID = q.Question_ID
   and ch.Choice_Text = v.Choice_Text
where not exists (
    select 1
    from dbo.Student_Answer as old_answer
    where old_answer.Student_ID = s.Student_ID
      and old_answer.Exam_ID = e.Exam_ID
      and old_answer.Question_ID = q.Question_ID
);

/* ---------------------------------------------------------------
   5. view the rows added for these two exams
   --------------------------------------------------------------- */

select e.Exam_ID, c.Course_Name, e.Exam_Date, e.Duration_Min, e.Total_Degree
from dbo.Exam as e
join dbo.Course as c on c.Course_ID = e.Course_ID
where e.Exam_Date in (
    convert(datetime, '2027-01-15T09:00:00', 126),
    convert(datetime, '2027-01-16T09:00:00', 126)
)
order by e.Exam_Date;

go


