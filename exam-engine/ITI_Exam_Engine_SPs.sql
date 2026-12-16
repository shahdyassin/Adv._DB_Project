use ITI_Exam_DB;
go

if type_id(N'dbo.AnswerList') is null
	create type dbo.AnswerList as table
	(
		Question_ID int not null primary key,
		Choice_ID   int null      
	);
go



/* sp_Exam_Generate */
-- Params: @Course_ID, @Instructor_ID, @Exam_Date, @Duration_Min, @MCQ_Count, @TF_Count
-- Output: New_Exam_ID (error if the course/instructor is not found, the instructor does not teach the course,
--						the inputs are invalid, or the course has fewer questions than requested)
create or alter procedure sp_Exam_Generate
	@Course_ID     int,
	@Instructor_ID int,
	@Exam_Date     datetime,
	@Duration_Min  int,
	@MCQ_Count     int,
	@TF_Count      int
	as
	begin
		set nocount on;
		if not exists (select 1 from Course where Course_ID = @Course_ID)
			throw 50550, 'Course not found', 1;
		if not exists (select 1 from Instructor where Instructor_ID = @Instructor_ID)
			throw 50551, 'Instructor not found', 1;
		if not exists (select 1 from Instructor_Course where Instructor_ID = @Instructor_ID and Course_ID = @Course_ID)
			throw 50552, 'Instructor does not teach this course', 1;
		if @Exam_Date is null or @Duration_Min is null or @Duration_Min <= 0
			throw 50553, 'Exam date is required and duration must be greater than 0', 1;
		if @MCQ_Count is null or @TF_Count is null or @MCQ_Count < 0 or @TF_Count < 0 or (@MCQ_Count + @TF_Count) = 0
			throw 50554, 'Question counts must not be negative and at least one question is required', 1;

		---------------------------------------------------------------------------------

		declare @AvailMCQ int, @AvailTF int;
		select @AvailMCQ = count(case when qt.Type_Name = N'MCQ' then 1 end),
			   @AvailTF  = count(case when qt.Type_Name = N'True/False' then 1 end)
		from Question q
		join Topic t          on t.Topic_ID = q.Topic_ID
		join Question_Type qt on qt.Type_ID = q.Type_ID
		where t.Course_ID = @Course_ID
		  and exists (select 1 from Model_Answer ma where ma.Question_ID = q.Question_ID);

		if @MCQ_Count > @AvailMCQ
			throw 50555, 'Not enough MCQ questions in this course', 1;
		if @TF_Count > @AvailTF
			throw 50556, 'Not enough True/False questions in this course', 1;

		declare @Picked table (Question_ID int primary key, Grade int not null);
		declare @Total int, @Exam_ID int;

		begin try
			begin tran;

			insert into @Picked (Question_ID, Grade)
			select top (@MCQ_Count) q.Question_ID, q.Grade
			from Question q
			join Topic t          on t.Topic_ID = q.Topic_ID
			join Question_Type qt on qt.Type_ID = q.Type_ID
			where t.Course_ID = @Course_ID
			  and qt.Type_Name = N'MCQ'
			  and exists (select 1 from Model_Answer ma where ma.Question_ID = q.Question_ID)
			order by newid();

			insert into @Picked (Question_ID, Grade)
			select top (@TF_Count) q.Question_ID, q.Grade
			from Question q
			join Topic t          on t.Topic_ID = q.Topic_ID
			join Question_Type qt on qt.Type_ID = q.Type_ID
			where t.Course_ID = @Course_ID
			  and qt.Type_Name = N'True/False'
			  and exists (select 1 from Model_Answer ma where ma.Question_ID = q.Question_ID)
			order by newid();

	---------------------------------------------------------------------------------

			select @Total = sum(Grade) from @Picked;

			insert into Exam (Exam_Date, Duration_Min, Total_Degree, Course_ID, Instructor_ID)
			values (@Exam_Date, @Duration_Min, @Total, @Course_ID, @Instructor_ID);
			set @Exam_ID = scope_identity();

			insert into Exam_Question (Exam_ID, Question_ID)
			select @Exam_ID, Question_ID from @Picked;

			commit tran;
			select @Exam_ID as New_Exam_ID;
		end try
		begin catch
			if @@trancount > 0 rollback tran;
			throw;
		end catch
	end;
go



/* sp_Exam_GetQuestions */
-- Params: @Exam_ID, @Student_ID
-- Output: result set, one row per choice (Question_ID, Question_Text, Type_Name, Grade, Choice_ID, Choice_Text)
--         the correct answer is never returned. The first call also creates the Student_Exam row (Start_Time = now).
--         (error if the exam/student is not found, the student is not enrolled, already submitted, or outside the exam time)
create or alter procedure sp_Exam_GetQuestions
	@Exam_ID    int,
	@Student_ID int
	as
	begin
		set nocount on;
		declare @Course_ID int, @Exam_Date datetime, @Duration int;

		select @Course_ID = Course_ID, @Exam_Date = Exam_Date, @Duration = Duration_Min
		from Exam
		where Exam_ID = @Exam_ID;

		if @Course_ID is null
			throw 50560, 'Exam not found', 1;
		if not exists (select 1 from Student where Student_ID = @Student_ID)
			throw 50561, 'Student not found', 1;
		if not exists (select 1 from Student_Course where Student_ID = @Student_ID and Course_ID = @Course_ID)
			throw 50562, 'Student is not enrolled in the course of this exam', 1;
		if exists (select 1 from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Submit_Time is not null)
			throw 50563, 'Exam already submitted', 1;
		if getdate() < @Exam_Date
			throw 50564, 'Exam has not started yet', 1;
		if getdate() > dateadd(minute, @Duration, @Exam_Date)
			throw 50565, 'Exam time is over', 1;

		begin try
			if not exists (select 1 from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID)
				insert into Student_Exam (Student_ID, Exam_ID, Start_Time)
				values (@Student_ID, @Exam_ID, getdate());

	---------------------------------------------------------------------------------

			select q.Question_ID, q.Question_Text, qt.Type_Name, q.Grade,
				   c.Choice_ID, c.Choice_Text
			from Exam_Question eq
			join Question q       on q.Question_ID = eq.Question_ID
			join Question_Type qt on qt.Type_ID    = q.Type_ID
			join Choice c         on c.Question_ID = q.Question_ID
			where eq.Exam_ID = @Exam_ID
			order by q.Question_ID, c.Choice_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go



/* sp_Exam_SubmitAnswers */
-- Params: @Student_ID, @Exam_ID, @Answers (dbo.AnswerList: Question_ID, Choice_ID or NULL)
-- Output: none (error if the student did not start the exam, already submitted, is late (1 minute grace),
--         or an answer has a question outside the exam or a choice that does not belong to its question)
create or alter procedure sp_Exam_SubmitAnswers
	@Student_ID int,
	@Exam_ID    int,
	@Answers    dbo.AnswerList readonly
	as
	begin
		set nocount on;
		if not exists (select 1 from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID)
			throw 50570, 'Student has not started this exam', 1;
		if exists (select 1 from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Submit_Time is not null)
			throw 50571, 'Exam already submitted', 1;
		if exists (select 1 from Exam where Exam_ID = @Exam_ID
				   and getdate() > dateadd(minute, Duration_Min + 1, Exam_Date))
			throw 50572, 'Exam time is over', 1;
		if exists (select 1 from @Answers a
				   where not exists (select 1 from Exam_Question eq
									 where eq.Exam_ID = @Exam_ID and eq.Question_ID = a.Question_ID))
			throw 50573, 'An answer belongs to a question that is not in this exam', 1;
		if exists (select 1 from @Answers a
				   where a.Choice_ID is not null
				   and not exists (select 1 from Choice c
								   where c.Choice_ID = a.Choice_ID and c.Question_ID = a.Question_ID))
			throw 50574, 'A choice does not belong to its question', 1;

		begin try
			begin tran;

	---------------------------------------------------------------------------------

			insert into Student_Answer (Student_ID, Exam_ID, Question_ID, Choice_ID)
			select @Student_ID, @Exam_ID, eq.Question_ID, a.Choice_ID
			from Exam_Question eq
			left join @Answers a on a.Question_ID = eq.Question_ID
			where eq.Exam_ID = @Exam_ID;

			update Student_Exam
			set Submit_Time = getdate()
			where Student_ID = @Student_ID and Exam_ID = @Exam_ID;

			commit tran;
		end try
		begin catch
			if @@trancount > 0 rollback tran;
			throw;
		end catch
	end;
go



/* sp_Exam_Correct */
-- Params: @Student_ID, @Exam_ID
-- Output: Total_Score, Total_Degree (error if the student did not start/submit the exam).
--         Can be run more than once with the same result. Also updates Student_Course.Grade as a percentage.
create or alter procedure sp_Exam_Correct
	@Student_ID int,
	@Exam_ID    int
	as
	begin
		set nocount on;
		if not exists (select 1 from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID)
			throw 50580, 'Student has not taken this exam', 1;
		if not exists (select 1 from Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID and Submit_Time is not null)
			throw 50581, 'Exam is not submitted yet', 1;

		begin try
			begin tran;

	---------------------------------------------------------------------------------

			update sa
			set Is_Correct = case when sa.Choice_ID = ma.Choice_ID then 1 else 0 end
			from Student_Answer sa
			join Model_Answer ma on ma.Question_ID = sa.Question_ID
			where sa.Student_ID = @Student_ID and sa.Exam_ID = @Exam_ID;

	---------------------------------------------------------------------------------

			update Student_Exam
			set Total_Score = isnull((select sum(q.Grade)
									  from Student_Answer sa
									  join Question q on q.Question_ID = sa.Question_ID
									  where sa.Student_ID = @Student_ID and sa.Exam_ID = @Exam_ID
										and sa.Is_Correct = 1), 0)
			where Student_ID = @Student_ID and Exam_ID = @Exam_ID;

			update sc
			set Grade = cast(se.Total_Score * 100.0 / e.Total_Degree as decimal(5,2))
			from Student_Course sc
			join Exam e          on e.Course_ID  = sc.Course_ID
			join Student_Exam se on se.Exam_ID   = e.Exam_ID and se.Student_ID = sc.Student_ID
			where sc.Student_ID = @Student_ID and e.Exam_ID = @Exam_ID;

			commit tran;

			select se.Total_Score, e.Total_Degree
			from Student_Exam se
			join Exam e on e.Exam_ID = se.Exam_ID
			where se.Student_ID = @Student_ID and se.Exam_ID = @Exam_ID;
		end try
		begin catch
			if @@trancount > 0 rollback tran;
			throw;
		end catch
	end;
go
