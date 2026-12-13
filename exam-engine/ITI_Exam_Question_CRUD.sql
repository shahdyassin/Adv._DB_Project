use ITI_Exam_DB;
go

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
		begin try
			insert into Question (Question_Text, Type_ID, Topic_ID, Grade)
			values (@Question_Text, @Type_ID,@Topic_ID, @Grade); 
			select scope_identity() as new_Question_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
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
				throw 50503, 'Can not delete this question as it has choices', 1;
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
-----------------------------------------------------------------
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
			select scope_identity() as new_Choice_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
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
			select scope_identity() as new_Model_Answer_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
-----------------------------------------------------------------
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
create or alter procedure sp_Model_Answer_Delete
	@Model_Answer_ID int
	as
	begin
		set nocount on;
		if not exists (select 1 from Model_Answer where Model_Answer_ID = @Model_Answer_ID)
			throw 50526, 'Model answer does not exist', 1;
		begin try
			delete from Model_Answer 
			where Model_Answer_ID = @Model_Answer_ID;
		end try
		begin catch
			throw;
		end catch
	end;
go
