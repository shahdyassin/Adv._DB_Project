use ITI_Exam_DB;
go

/* 1. Question */
-- Params: @Question_ID (optional, NULL = all rows)
-- Output: result set of Question rows
create or alter procedure sp_Question_Select
	@Question_ID int = null
	as
	begin
		set nocount on;
		select Question_ID, Question_Text,Type_ID, Topic_ID, Grade
		from Question
		where @Question_ID is null or Question_ID = @Question_ID
	end;
go
-----------------------------------------------------------------
-- Params: @Question_Text, @Type_ID, @Topic_ID, @Grade (must be > 0)
-- Output: New_Question_ID (error if the type/topic is not found or the grade is invalid)
create or alter procedure sp_Question_Insert
	@Question_Text nvarchar(1000),
	@Type_ID int,
	@Topic_ID int,
	@Grade int
	as
	begin
		set nocount on;
		if not exists (select 1 from Question_Type where Type_ID = @Type_ID)
		throw 50504, 'Question Type not found', 1;
		if not exists (select 1 from Topic where Topic_ID = @Topic_ID)
		throw 50505, 'Question Topic not found', 1;
		if @Grade is null or @Grade <= 0
		throw 50506, 'Grade must be greater than 0', 1;
		begin try
			insert into Question (Question_Text, Type_ID, Topic_ID, Grade)
			values (@Question_Text, @Type_ID,@Topic_ID, @Grade); 
			select scope_identity() as New_Question_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
-- Params: @Question_ID, @Question_Text, @Type_ID, @Topic_ID, @Grade (must be > 0)
-- Output: none (error if the question/type/topic is not found, the grade is invalid,
--         or the grade/type is changed for a question that is already used in an exam)
create or alter procedure sp_Question_Update
	@Question_ID int,
	@Question_Text nvarchar(1000),
	@Type_ID int,
	@Topic_ID int,
	@Grade int
	as 
	begin
		set nocount on;
		if not exists (select 1 from Question where Question_ID = @Question_ID)
		throw 50501, 'Question not found', 1;
		if not exists (select 1 from Question_Type where Type_ID = @Type_ID)
		throw 50504, 'Question Type not found', 1;
		if not exists (select 1 from Topic where Topic_ID = @Topic_ID)
		throw 50505, 'Question Topic not found', 1;
		if @Grade is null or @Grade <= 0
		throw 50506, 'Grade must be greater than 0', 1;

		-- changing the grade or the type of a question that is already in an exam would break Exam.Total_Degree
		if exists (select 1 from Exam_Question where Question_ID = @Question_ID)
		   and exists (select 1 from Question
					   where Question_ID = @Question_ID
					   and (Grade <> @Grade or Type_ID <> @Type_ID))
			throw 50507, 'Can not change the grade or the type of a question that is used in an exam', 1;

		begin try
			update Question
			set Question_Text = @Question_Text,
				Type_ID = @Type_ID,
				Topic_ID = @Topic_ID,
				Grade = @Grade
			where Question_ID = @Question_ID;
		end try

		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
-- Params: @Question_ID
-- Output: none (error if not found or it still has choices, a model answer or is used in exams)
create or alter procedure sp_Question_Delete
	@Question_ID int
	as
	begin
	set nocount on;
	if not exists (select 1 from Question where Question_ID = @Question_ID)
		throw 50502, 'Question not found', 1;

		begin try
			delete from Question where Question_ID = @Question_ID
		end try

		begin catch
			if error_number() = 547
				throw 50503, 'Can not delete this question as it still has choices or a model answer, or it is used in exams', 1;
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
-----------------------------------------------------------------
/* 2. Choice */
-- Params: @Choice_ID (optional), @Question_ID (optional), NULL = no filter
-- Output: result set of Choice rows
create or alter procedure sp_Choice_Select
	@Choice_ID int = null,
	@Question_ID int = null
	as
	begin
		set nocount on;
		select Choice_ID, Choice_Text, Question_ID
		from Choice
		where (Choice_ID = @Choice_ID or @Choice_ID is null) and 
			(Question_ID = @Question_ID or @Question_ID is null)
	end;
go
-----------------------------------------------------------------
-- Params: @Choice_Text, @Question_ID
-- Output: New_Choice_ID (error if the question is not found)
create or alter procedure sp_Choice_Insert
	@Choice_Text nvarchar(500),
	@Question_ID int
	as 
	begin
		set nocount on;
		if not exists (select 1 from Question where Question_ID = @Question_ID)
			throw 50513, 'Question does not exist', 1;
		begin try
			insert into Choice (Choice_Text, Question_ID)
			values (@Choice_Text, @Question_ID)
			select scope_identity() as New_Choice_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
-- Params: @Choice_ID, @Choice_Text
-- Output: none (error if the choice is not found)
create or alter procedure sp_Choice_Update
	@Choice_ID int,
	@Choice_Text nvarchar(500)
	as
	begin 
		set nocount on;
		if not exists (select 1 from Choice where Choice_ID = @Choice_ID)
			throw 50514, 'Choice does not exist', 1;
		begin try
			update Choice
			set Choice_Text = @Choice_Text
			where Choice_ID = @Choice_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
-- Params: @Choice_ID
-- Output: none (error if not found, it is a model answer, or students answered with it)
create or alter procedure sp_Choice_Delete
	@Choice_ID int
	as
	begin
		set nocount on;
		if not exists (select 1 from Choice where Choice_ID = @Choice_ID)
			throw 50517, 'Choice does not exist', 1;
		if exists (select 1 from Model_Answer where Choice_ID = @Choice_ID)
			throw 50518, 'Choice is selected as an answer', 1;

		begin try
			delete from Choice where Choice_ID = @Choice_ID;
		end try
		begin catch
		if error_number() = 547
			throw 50519, 'Can not delete this choice as it is selected as an answer by student', 1;
		throw;
		end catch
	end;
go
-----------------------------------------------------------------
-----------------------------------------------------------------
/* 3. Model_Answer */
-- Params: @Model_Answer_ID (optional), @Question_ID (optional), NULL = no filter
-- Output: result set of Model_Answer rows
create or alter procedure sp_Model_Answer_Select
	@Model_Answer_ID int = null,
	@Question_ID int = null
	as
	begin
		set nocount on;
		select Model_Answer_ID, Question_ID, Choice_ID
		from Model_Answer
		where (Model_Answer_ID = @Model_Answer_ID or @Model_Answer_ID is null) and
			(Question_ID = @Question_ID or @Question_ID is null)
	end;
go
-----------------------------------------------------------------
-- Params: @Question_ID, @Choice_ID
-- Output: New_Model_Answer_ID (error if the question is not found, already has a model answer, or the choice belongs to another question)
create or alter procedure sp_Model_Answer_Insert
	@Question_ID int, 
	@Choice_ID int
	as
	begin
		set nocount on;
		if not exists (select 1 from Question where Question_ID = @Question_ID)
			throw 50521, 'Question does not exist', 1;
		if exists (select 1 from Model_Answer where Question_ID = @Question_ID)
			throw 50522, 'Already has a model answer', 1;
		if not exists (select 1 from Choice where Choice_ID = @Choice_ID and Question_ID = @Question_ID)
			throw 50523, 'Choice does not belong to this question', 1;
		begin try
			insert into Model_Answer (Question_ID, Choice_ID)
			values (@Question_ID, @Choice_ID);
			select scope_identity() as New_Model_Answer_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
-- Params: @Model_Answer_ID, @Choice_ID
-- Output: none (error if the model answer is not found or the choice belongs to another question)
create or alter procedure sp_Model_Answer_Update
	@Model_Answer_ID int,
	@Choice_ID int
	as
	begin
		set nocount on;
		declare @Question_ID int;
		select @Question_ID = Question_ID
		from Model_Answer
		where Model_Answer_ID = @Model_Answer_ID;
		if @Question_ID is null
			throw 50524, 'Model answer does not exist', 1;
		if not exists (select 1 from Choice where Choice_ID = @Choice_ID and Question_ID = @Question_ID)
			throw 50525, 'Choice does not belong to this question', 1;
		begin try
			update Model_Answer
			set Choice_ID = @Choice_ID
			where Model_Answer_ID = @Model_Answer_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
-- Params: @Model_Answer_ID
-- Output: none (error if the model answer is not found or its question is used in an exam)
create or alter procedure sp_Model_Answer_Delete
	@Model_Answer_ID int
	as
	begin
		set nocount on;
		if not exists (select 1 from Model_Answer where Model_Answer_ID = @Model_Answer_ID)
			throw 50526, 'Model answer does not exist', 1;
		-- without a model answer, sp_Exam_Correct could not correct this question in the exams that use it
		if exists (select 1 from Model_Answer ma
				   join Exam_Question eq on eq.Question_ID = ma.Question_ID
				   where ma.Model_Answer_ID = @Model_Answer_ID)
			throw 50527, 'Can not delete the model answer of a question that is used in an exam', 1;
		begin try
			delete from Model_Answer 
			where Model_Answer_ID = @Model_Answer_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
