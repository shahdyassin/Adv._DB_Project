use ITI_Exam_DB;
go

/* ============================================================
   Test script for the exam engine SPs
   - picks its own IDs (no hard-coded values)
   - runs everything inside ONE transaction and rolls it back at the end,
     so your database stays clean
   - prints a PASS / FAIL table at the end
   - the whole test is wrapped in TRY/CATCH: an unexpected error is logged as a FAIL row and
     the transaction is rolled back, so it is never left open.
     (SET XACT_ABORT ON is NOT used on purpose: it would also doom the transaction on the
     errors this script triggers deliberately, and the rest of the tests could not run.)
   Run these first, in this order: ITI_Exam_Seed.sql, ITI_Exam_Question_Seed.sql,
   ITI_Exam_Question_Seed_Extra.sql, ITI_Exam_Question_CRUD.sql, ITI_Exam_Engine_SPs.sql.
   ============================================================ */
set nocount on;

declare @Course_ID int, @Instructor_ID int, @Student_ID int, @Unenrolled_ID int;
declare @Exam_ID int, @FutureExam_ID int, @ExpiredExam_ID int, @OtherQuestion_ID int, @OtherChoice_ID int;
declare @exp decimal(7,2), @act decimal(7,2), @expRows int;
-- EXEC parameters cannot be function calls, so the dates are prepared as variables
declare @Now datetime = getdate();
declare @WinOpen datetime = dateadd(minute, -5, getdate());   -- exam started 5 minutes ago
declare @Tomorrow datetime = dateadd(day, 1, getdate());
declare @Earlier datetime = dateadd(hour, -3, getdate());

declare @log table (Id int identity, Test nvarchar(100), Expected nvarchar(50), Actual nvarchar(50));
declare @new table (New_Exam_ID int);
declare @qs  table (Question_ID int, Question_Text nvarchar(1000), Type_Name nvarchar(50), Grade int, Choice_ID int, Choice_Text nvarchar(500));
declare @sc  table (Total_Score decimal(5,2), Total_Degree int);
declare @a   dbo.AnswerList;

begin try
begin tran;

/* ---------- Setup: a course with an instructor and an enrolled student ---------- */
select top 1 @Course_ID = ic.Course_ID, @Instructor_ID = ic.Instructor_ID, @Student_ID = sc.Student_ID
from Instructor_Course ic
join Student_Course sc on sc.Course_ID = ic.Course_ID
order by ic.Course_ID;

select top 1 @Unenrolled_ID = s.Student_ID
from Student s
where not exists (select 1 from Student_Course sc where sc.Student_ID = s.Student_ID and sc.Course_ID = @Course_ID);

if @Course_ID is null
	throw 51000, 'No course with both an instructor and an enrolled student was found. Check ITI_Exam_Seed.sql.', 1;

print concat('Using Course_ID=', @Course_ID, ', Instructor_ID=', @Instructor_ID, ', Student_ID=', @Student_ID);

/* ---------- 1. sp_Exam_Generate ---------- */
-- 1.1 normal case: 5 MCQ + 3 T/F, the exam window includes "now"
insert into @new
exec sp_Exam_Generate @Course_ID, @Instructor_ID, @WinOpen, 60, 5, 3;
select @Exam_ID = New_Exam_ID from @new;
delete from @new;

insert into @log (Test, Expected, Actual)
select N'Generate: 8 questions linked', N'8', cast(count(*) as nvarchar(50)) from Exam_Question where Exam_ID = @Exam_ID;

insert into @log (Test, Expected, Actual)
select N'Generate: 5 MCQ', N'5', cast(count(*) as nvarchar(50))
from Exam_Question eq join Question q on q.Question_ID = eq.Question_ID join Question_Type qt on qt.Type_ID = q.Type_ID
where eq.Exam_ID = @Exam_ID and qt.Type_Name = N'MCQ';

insert into @log (Test, Expected, Actual)
select N'Generate: 3 True/False', N'3', cast(count(*) as nvarchar(50))
from Exam_Question eq join Question q on q.Question_ID = eq.Question_ID join Question_Type qt on qt.Type_ID = q.Type_ID
where eq.Exam_ID = @Exam_ID and qt.Type_Name = N'True/False';

insert into @log (Test, Expected, Actual)
select N'Generate: Total_Degree = sum of grades',
	   cast((select sum(q.Grade) from Exam_Question eq join Question q on q.Question_ID = eq.Question_ID where eq.Exam_ID = @Exam_ID) as nvarchar(50)),
	   cast(Total_Degree as nvarchar(50))
from Exam where Exam_ID = @Exam_ID;

-- 1.2 error cases (expected error numbers)
begin try exec sp_Exam_Generate @Course_ID, @Instructor_ID, @Now, 60, 9999, 0;
	insert into @log values (N'Generate: too many MCQ', N'50555', N'no error');
end try begin catch insert into @log values (N'Generate: too many MCQ', N'50555', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Exam_Generate @Course_ID, @Instructor_ID, @Now, 60, 0, 9999;
	insert into @log values (N'Generate: too many T/F', N'50556', N'no error');
end try begin catch insert into @log values (N'Generate: too many T/F', N'50556', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Exam_Generate @Course_ID, @Instructor_ID, @Now, 0, 1, 1;
	insert into @log values (N'Generate: duration 0', N'50553', N'no error');
end try begin catch insert into @log values (N'Generate: duration 0', N'50553', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Exam_Generate @Course_ID, @Instructor_ID, @Now, 60, 0, 0;
	insert into @log values (N'Generate: zero questions', N'50554', N'no error');
end try begin catch insert into @log values (N'Generate: zero questions', N'50554', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Exam_Generate -1, @Instructor_ID, @Now, 60, 1, 1;
	insert into @log values (N'Generate: course not found', N'50550', N'no error');
end try begin catch insert into @log values (N'Generate: course not found', N'50550', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Exam_Generate @Course_ID, -1, @Now, 60, 1, 1;
	insert into @log values (N'Generate: instructor not found', N'50551', N'no error');
end try begin catch insert into @log values (N'Generate: instructor not found', N'50551', cast(error_number() as nvarchar(20))); end catch;

-- 1.3 CRUD rules for a question that is already used in an exam
declare @UsedQ int, @UsedType int, @UsedTopic int, @UsedGrade int, @UsedText nvarchar(1000), @NewGrade int, @UsedMA int;
select top 1 @UsedQ = q.Question_ID, @UsedType = q.Type_ID, @UsedTopic = q.Topic_ID, @UsedGrade = q.Grade, @UsedText = q.Question_Text
from Exam_Question eq join Question q on q.Question_ID = eq.Question_ID
where eq.Exam_ID = @Exam_ID
order by q.Question_ID;
set @NewGrade = @UsedGrade + 1;
set @UsedMA = (select Model_Answer_ID from Model_Answer where Question_ID = @UsedQ);

begin try exec sp_Question_Update @UsedQ, @UsedText, @UsedType, @UsedTopic, @NewGrade;
	insert into @log values (N'Question update: grade change blocked when used in an exam', N'50507', N'no error');
end try begin catch insert into @log values (N'Question update: grade change blocked when used in an exam', N'50507', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Question_Update @UsedQ, @UsedText, @UsedType, @UsedTopic, @UsedGrade;
	insert into @log values (N'Question update: no grade/type change is allowed', N'no error', N'no error');
end try begin catch insert into @log values (N'Question update: no grade/type change is allowed', N'no error', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Model_Answer_Delete @UsedMA;
	insert into @log values (N'Model answer delete: blocked when the question is used in an exam', N'50527', N'no error');
end try begin catch insert into @log values (N'Model answer delete: blocked when the question is used in an exam', N'50527', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Question_Insert N'Temporary test question', @UsedType, @UsedTopic, 0;
	insert into @log values (N'Question insert: grade 0 is rejected', N'50506', N'no error');
end try begin catch insert into @log values (N'Question insert: grade 0 is rejected', N'50506', cast(error_number() as nvarchar(20))); end catch;

/* ---------- 2. sp_Exam_GetQuestions ---------- */
insert into @qs
exec sp_Exam_GetQuestions @Exam_ID, @Student_ID;

select @expRows = count(*)
from Exam_Question eq join Choice c on c.Question_ID = eq.Question_ID
where eq.Exam_ID = @Exam_ID;

insert into @log select N'GetQuestions: one row per choice', cast(@expRows as nvarchar(50)), cast(count(*) as nvarchar(50)) from @qs;
insert into @log select N'GetQuestions: 8 distinct questions', N'8', cast(count(distinct Question_ID) as nvarchar(50)) from @qs;
insert into @log select N'GetQuestions: Student_Exam row created', N'1', cast(count(*) as nvarchar(50))
	from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Start_Time is not null and Submit_Time is null;

-- calling it again must not create a second Student_Exam row
delete from @qs;
insert into @qs exec sp_Exam_GetQuestions @Exam_ID, @Student_ID;
insert into @log select N'GetQuestions: second call keeps 1 row', N'1', cast(count(*) as nvarchar(50))
	from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID;

-- not started yet
insert into @new exec sp_Exam_Generate @Course_ID, @Instructor_ID, @Tomorrow, 60, 1, 0;
select @FutureExam_ID = New_Exam_ID from @new; delete from @new;
begin try exec sp_Exam_GetQuestions @FutureExam_ID, @Student_ID;
	insert into @log values (N'GetQuestions: exam not started', N'50564', N'no error');
end try begin catch insert into @log values (N'GetQuestions: exam not started', N'50564', cast(error_number() as nvarchar(20))); end catch;

-- time is over
insert into @new exec sp_Exam_Generate @Course_ID, @Instructor_ID, @Earlier, 60, 1, 0;
select @ExpiredExam_ID = New_Exam_ID from @new; delete from @new;
begin try exec sp_Exam_GetQuestions @ExpiredExam_ID, @Student_ID;
	insert into @log values (N'GetQuestions: exam time over', N'50565', N'no error');
end try begin catch insert into @log values (N'GetQuestions: exam time over', N'50565', cast(error_number() as nvarchar(20))); end catch;

begin try exec sp_Exam_GetQuestions -1, @Student_ID;
	insert into @log values (N'GetQuestions: exam not found', N'50560', N'no error');
end try begin catch insert into @log values (N'GetQuestions: exam not found', N'50560', cast(error_number() as nvarchar(20))); end catch;

if @Unenrolled_ID is not null
begin
	begin try exec sp_Exam_GetQuestions @Exam_ID, @Unenrolled_ID;
		insert into @log values (N'GetQuestions: student not enrolled', N'50562', N'no error');
	end try begin catch insert into @log values (N'GetQuestions: student not enrolled', N'50562', cast(error_number() as nvarchar(20))); end catch;
end;

/* ---------- 3. sp_Exam_SubmitAnswers ---------- */
-- 3.1 error: a student who never started this exam
begin try exec sp_Exam_SubmitAnswers @Student_ID, @FutureExam_ID, @a;
	insert into @log values (N'Submit: exam not started by student', N'50570', N'no error');
end try begin catch insert into @log values (N'Submit: exam not started by student', N'50570', cast(error_number() as nvarchar(20))); end catch;

-- 3.2 error: a question that is not in the exam
select top 1 @OtherQuestion_ID = q.Question_ID, @OtherChoice_ID = c.Choice_ID
from Question q join Choice c on c.Question_ID = q.Question_ID
where not exists (select 1 from Exam_Question eq where eq.Exam_ID = @Exam_ID and eq.Question_ID = q.Question_ID);
insert into @a values (@OtherQuestion_ID, @OtherChoice_ID);
begin try exec sp_Exam_SubmitAnswers @Student_ID, @Exam_ID, @a;
	insert into @log values (N'Submit: question not in exam', N'50573', N'no error');
end try begin catch insert into @log values (N'Submit: question not in exam', N'50573', cast(error_number() as nvarchar(20))); end catch;
delete from @a;

-- 3.3 error: a choice that belongs to another question
insert into @a
select top 1 eq.Question_ID, @OtherChoice_ID
from Exam_Question eq where eq.Exam_ID = @Exam_ID and eq.Question_ID <> @OtherQuestion_ID;
begin try exec sp_Exam_SubmitAnswers @Student_ID, @Exam_ID, @a;
	insert into @log values (N'Submit: choice of another question', N'50574', N'no error');
end try begin catch insert into @log values (N'Submit: choice of another question', N'50574', cast(error_number() as nvarchar(20))); end catch;
delete from @a;

-- 3.4 normal case, questions ordered by ID:
--     1-3 correct, 4-5 wrong, 6 left NULL, 7-8 not sent at all
;with eq as (
	select q.Question_ID, q.Grade, row_number() over (order by q.Question_ID) as rn
	from Exam_Question e join Question q on q.Question_ID = e.Question_ID
	where e.Exam_ID = @Exam_ID
)
select @exp = sum(Grade) from eq where rn <= 3;

;with eq as (
	select q.Question_ID, row_number() over (order by q.Question_ID) as rn
	from Exam_Question e join Question q on q.Question_ID = e.Question_ID
	where e.Exam_ID = @Exam_ID
)
insert into @a (Question_ID, Choice_ID)
select eq.Question_ID,
	   case when eq.rn <= 3 then ma.Choice_ID
			when eq.rn <= 5 then (select top 1 c.Choice_ID from Choice c
								  where c.Question_ID = eq.Question_ID and c.Choice_ID <> ma.Choice_ID order by c.Choice_ID)
			else null end
from eq join Model_Answer ma on ma.Question_ID = eq.Question_ID
where eq.rn <= 6;

exec sp_Exam_SubmitAnswers @Student_ID, @Exam_ID, @a;

insert into @log select N'Submit: all 8 questions saved (even unanswered)', N'8', cast(count(*) as nvarchar(50))
	from Student_Answer where Student_ID = @Student_ID and Exam_ID = @Exam_ID;
insert into @log select N'Submit: 3 unanswered rows have NULL choice', N'3', cast(count(*) as nvarchar(50))
	from Student_Answer where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Choice_ID is null;
insert into @log select N'Submit: Submit_Time is set', N'1', cast(count(*) as nvarchar(50))
	from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Submit_Time is not null;

-- 3.5 error: submitting twice
begin try exec sp_Exam_SubmitAnswers @Student_ID, @Exam_ID, @a;
	insert into @log values (N'Submit: second submit', N'50571', N'no error');
end try begin catch insert into @log values (N'Submit: second submit', N'50571', cast(error_number() as nvarchar(20))); end catch;

-- 3.6 error: GetQuestions after submit
begin try exec sp_Exam_GetQuestions @Exam_ID, @Student_ID;
	insert into @log values (N'GetQuestions: after submit', N'50563', N'no error');
end try begin catch insert into @log values (N'GetQuestions: after submit', N'50563', cast(error_number() as nvarchar(20))); end catch;

/* ---------- 4. sp_Exam_Correct ---------- */
begin try exec sp_Exam_Correct -1, -1;
	insert into @log values (N'Correct: exam not taken', N'50580', N'no error');
end try begin catch insert into @log values (N'Correct: exam not taken', N'50580', cast(error_number() as nvarchar(20))); end catch;

insert into @sc exec sp_Exam_Correct @Student_ID, @Exam_ID;
select @act = Total_Score from @sc;
insert into @log values (N'Correct: Total_Score = sum of 3 correct grades', cast(@exp as nvarchar(50)), cast(@act as nvarchar(50)));

insert into @log select N'Correct: Is_Correct = 1 for 3 answers', N'3', cast(count(*) as nvarchar(50))
	from Student_Answer where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Is_Correct = 1;
insert into @log select N'Correct: Is_Correct = 0 for 5 answers (wrong + unanswered)', N'5', cast(count(*) as nvarchar(50))
	from Student_Answer where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Is_Correct = 0;

-- running it again must give the same result
delete from @sc;
insert into @sc exec sp_Exam_Correct @Student_ID, @Exam_ID;
insert into @log select N'Correct: second run, same score', cast(@exp as nvarchar(50)), cast(Total_Score as nvarchar(50)) from @sc;

insert into @log
select N'Correct: Student_Course.Grade = percentage',
	   cast(cast(@exp * 100.0 / e.Total_Degree as decimal(5,2)) as nvarchar(50)),
	   cast(sc.Grade as nvarchar(50))
from Student_Course sc join Exam e on e.Exam_ID = @Exam_ID
where sc.Student_ID = @Student_ID and sc.Course_ID = @Course_ID;

insert into @log select N'View: result is Pass or Fail (not "Not corrected")', N'1',
	cast(count(*) as nvarchar(50)) from vw_Student_Grade
	where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Result in (N'Pass', N'Fail');

/* ---------- 5. Seed data: every course must have 50+ questions that have a model answer ---------- */
insert into @log (Test, Expected, Actual)
select left(N'Course has 50+ questions with a model answer: ' + c.Course_Name, 100), N'1',
	   case when count(q.Question_ID) >= 50 then N'1' else N'0' end
from Course c
left join Topic t    on t.Course_ID = c.Course_ID
left join Question q on q.Topic_ID  = t.Topic_ID
					and exists (select 1 from Model_Answer ma where ma.Question_ID = q.Question_ID)
group by c.Course_ID, c.Course_Name;

end try
begin catch
	-- anything unexpected is shown as a FAIL row instead of leaving the transaction open
	insert into @log (Test, Expected, Actual)
	values (left(N'UNEXPECTED ERROR: ' + error_message(), 100), N'no error', concat(error_number(), N' line ', error_line()));
end catch;

/* ---------- Result (@log is a table variable, so it survives the rollback) ---------- */
if @@trancount > 0 rollback tran;   -- remove this line to keep the test data and inspect it

select Id, Test, Expected, Actual,
	   case when Expected = Actual then 'PASS' else 'FAIL' end as Status
from @log
order by Id;
go
