use ITI_Exam_DB;
go

/*
    seed data for tables: Exam, Exam_Question, Student_Exam, Student_Answer.
*/

set nocount on;

declare @Exam1 datetime = convert(datetime, '2026-12-08T09:00:00', 126);   -- SQL Server exam
declare @Exam2 datetime = convert(datetime, '2026-12-09T09:00:00', 126);   -- Python exam

/* ---------------------------------------------------------------
   1. add two exams if they are not already in the database
   --------------------------------------------------------------- */

insert into dbo.Exam (Exam_Date, Duration_Min, Total_Degree, Course_ID, Instructor_ID)
select v.Exam_Date, v.Duration_Min, question_totals.Total_Degree, c.Course_ID, i.Instructor_ID
from (values
    (@Exam1, 60, N'SQL Server',         N'ahmed.hassan@iti.gov.eg'),
    (@Exam2, 45, N'Python Programming', N'mona.adel@iti.gov.eg')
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
   2. add the chosen questions to each exam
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
   and e.Exam_Date = case when chosen.Course_Name = N'SQL Server' then @Exam1 else @Exam2 end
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
where e.Exam_Date in (@Exam1, @Exam2);

/* ---------------------------------------------------------------
   3. create student exam attempts
   one attempt is left unsubmitted for testing in-progress exams.
   --------------------------------------------------------------- */

insert into dbo.Student_Exam (Student_ID, Exam_ID, Start_Time, Submit_Time, Total_Score)
select s.Student_ID, e.Exam_ID, v.Start_Time, v.Submit_Time, null
from (values
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         dateadd(minute, 0, @Exam1), dateadd(minute, 48, @Exam1)),
    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         dateadd(minute, 0, @Exam1), dateadd(minute, 55, @Exam1)),
    (N'youssef.nabil@student.iti.gov.eg', N'SQL Server',         dateadd(minute, 0, @Exam1), cast(null as datetime)),
    (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', dateadd(minute, 0, @Exam2), dateadd(minute, 32, @Exam2)),
    (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', dateadd(minute, 0, @Exam2), dateadd(minute, 40, @Exam2))
) as v (Student_Email, Course_Name, Start_Time, Submit_Time)
join dbo.Student as s
    on s.Email = v.Student_Email
join dbo.Course as c
    on c.Course_Name = v.Course_Name
join dbo.Exam as e
    on e.Course_ID = c.Course_ID
   and e.Exam_Date = case when v.Course_Name = N'SQL Server' then @Exam1 else @Exam2 end
where not exists (
    select 1
    from dbo.Student_Exam as old_attempt
    where old_attempt.Student_ID = s.Student_ID
      and old_attempt.Exam_ID = e.Exam_ID
);

/* ---------------------------------------------------------------
   4. add sample answers
   Choice_ID is found by matching the question and answer text.
   Some answers are intentionally wrong, and one is left blank (NULL).
   --------------------------------------------------------------- */

insert into dbo.Student_Answer (Student_ID, Exam_ID, Question_ID, Choice_ID, Is_Correct)
select s.Student_ID, e.Exam_ID, q.Question_ID, ch.Choice_ID, null
from (values
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?',         N'INNER JOIN'),
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.',                   N'True'),
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?',   N'PRIMARY KEY'),
    (N'omar.khaled@student.iti.gov.eg',   N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.',    N'True'),

    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'Which JOIN returns only the matching rows from both tables?',         N'LEFT JOIN'),
    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'A LEFT JOIN returns all rows from the left table.',                   N'False'),
    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'Which constraint uniquely identifies each row and cannot be NULL?',   N'PRIMARY KEY'),
    (N'sara.ibrahim@student.iti.gov.eg',  N'SQL Server',         N'A FOREIGN KEY enforces referential integrity between two tables.',    N'True'),

    (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'Which of these Python types is immutable?',                           N'tuple'),
    (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'A Python function without a return statement returns None.',          N'True'),
    (N'omar.khaled@student.iti.gov.eg',   N'Python Programming', N'Which keyword defines a function in Python?',                         N'def'),

    (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'Which of these Python types is immutable?',                           N'list'),
    (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'A Python function without a return statement returns None.',          null),
    (N'sara.ibrahim@student.iti.gov.eg',  N'Python Programming', N'Which keyword defines a function in Python?',                         N'function')
) as v (Student_Email, Course_Name, Question_Text, Choice_Text)
join dbo.Student as s
    on s.Email = v.Student_Email
join dbo.Course as c
    on c.Course_Name = v.Course_Name
join dbo.Exam as e
    on e.Course_ID = c.Course_ID
   and e.Exam_Date = case when v.Course_Name = N'SQL Server' then @Exam1 else @Exam2 end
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
   5. correct the submitted attempts of these two exams
   (same rule as sp_Exam_Correct: compare with Model_Answer, blank = wrong,
   Total_Score = sum of the grades of the correct answers)
   --------------------------------------------------------------- */

update sa
set Is_Correct = case when sa.Choice_ID = ma.Choice_ID then 1 else 0 end
from dbo.Student_Answer as sa
join dbo.Model_Answer as ma on ma.Question_ID = sa.Question_ID
join dbo.Exam as e on e.Exam_ID = sa.Exam_ID
join dbo.Student_Exam as se on se.Student_ID = sa.Student_ID and se.Exam_ID = sa.Exam_ID
where e.Exam_Date in (@Exam1, @Exam2)
  and se.Submit_Time is not null;

update se
set Total_Score = isnull((
        select sum(q.Grade)
        from dbo.Student_Answer as sa
        join dbo.Question as q on q.Question_ID = sa.Question_ID
        where sa.Student_ID = se.Student_ID
          and sa.Exam_ID = se.Exam_ID
          and sa.Is_Correct = 1
    ), 0)
from dbo.Student_Exam as se
join dbo.Exam as e on e.Exam_ID = se.Exam_ID
where e.Exam_Date in (@Exam1, @Exam2)
  and se.Submit_Time is not null;

/* ---------------------------------------------------------------
   6. view the rows added for these two exams
   --------------------------------------------------------------- */

select e.Exam_ID, c.Course_Name, e.Exam_Date, e.Duration_Min, e.Total_Degree
from dbo.Exam as e
join dbo.Course as c on c.Course_ID = e.Course_ID
where e.Exam_Date in (@Exam1, @Exam2)
order by e.Exam_Date;

select s.F_Name, e.Exam_ID, se.Submit_Time, se.Total_Score, e.Total_Degree
from dbo.Student_Exam as se
join dbo.Student as s on s.Student_ID = se.Student_ID
join dbo.Exam as e on e.Exam_ID = se.Exam_ID
where e.Exam_Date in (@Exam1, @Exam2)
order by e.Exam_Date, s.F_Name;
go
