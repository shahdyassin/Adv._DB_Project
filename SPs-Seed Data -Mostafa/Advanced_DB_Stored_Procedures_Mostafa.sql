use ITI_Exam_DB;
go


/* ================================================================
   1. Exam
   ================================================================ */

-- show exams. optional filters can be used separately or together.
create or alter procedure dbo.sp_Exam_Select
    @Exam_ID int = null,
    @Course_ID int = null,
    @Instructor_ID int = null
as
begin
    set nocount on;

    select Exam_ID, Exam_Date, Duration_Min, Total_Degree, Course_ID, Instructor_ID
    from dbo.Exam
    where (@Exam_ID is null or Exam_ID = @Exam_ID)
      and (@Course_ID is null or Course_ID = @Course_ID)
      and (@Instructor_ID is null or Instructor_ID = @Instructor_ID);
end;
go

-- add one exam. the database creates Exam_ID automatically.
create or alter procedure dbo.sp_Exam_Insert
    @Exam_Date datetime,
    @Duration_Min int,
    @Total_Degree int,
    @Course_ID int,
    @Instructor_ID int
as
begin
    set nocount on;

    insert into dbo.Exam (Exam_Date, Duration_Min, Total_Degree, Course_ID, Instructor_ID)
    values (@Exam_Date, @Duration_Min, @Total_Degree, @Course_ID, @Instructor_ID);

    -- show the id created for the new exam.
    select convert(int, scope_identity()) as New_Exam_ID;
end;
go

-- change the details of one exam.
create or alter procedure dbo.sp_Exam_Update
    @Exam_ID int,
    @Exam_Date datetime,
    @Duration_Min int,
    @Total_Degree int,
    @Course_ID int,
    @Instructor_ID int
as
begin
    set nocount on;

    if not exists (select 1 from dbo.Exam where Exam_ID = @Exam_ID)
        throw 51011, 'Exam not found.', 1;

    update dbo.Exam
    set Exam_Date = @Exam_Date,
        Duration_Min = @Duration_Min,
        Total_Degree = @Total_Degree,
        Course_ID = @Course_ID,
        Instructor_ID = @Instructor_ID
    where Exam_ID = @Exam_ID;

    select @@rowcount as Rows_Affected;
end;
go

-- delete one exam by its id.
create or alter procedure dbo.sp_Exam_Delete
    @Exam_ID int
as
begin
    set nocount on;

    if not exists (select 1 from dbo.Exam where Exam_ID = @Exam_ID)
        throw 51011, 'Exam not found.', 1;

    begin try
        delete from dbo.Exam
        where Exam_ID = @Exam_ID;

        select @@rowcount as Rows_Affected;
    end try
    begin catch
        if error_number() = 547
            throw 51012, 'Cannot delete this exam because student exam records still use it.', 1;
        throw;
    end catch
end;
go

/* ================================================================
   2. Exam_Question
   primary key uses both Exam_ID and Question_ID.
   ================================================================ */

-- show exam-question links. use either filter or both filters.
create or alter procedure dbo.sp_Exam_Question_Select
    @Exam_ID int = null,
    @Question_ID int = null
as
begin
    set nocount on;

    select Exam_ID, Question_ID
    from dbo.Exam_Question
    where (@Exam_ID is null or Exam_ID = @Exam_ID)
      and (@Question_ID is null or Question_ID = @Question_ID);
end;
go

-- add a question to an exam.
create or alter procedure dbo.sp_Exam_Question_Insert
    @Exam_ID int,
    @Question_ID int
as
begin
    set nocount on;

    insert into dbo.Exam_Question (Exam_ID, Question_ID)
    values (@Exam_ID, @Question_ID);
end;
go

-- move an exam-question link to another exam or another question.
-- the first two values identify the old link; the new values replace them.
create or alter procedure dbo.sp_Exam_Question_Update
    @Exam_ID int,
    @Question_ID int,
    @New_Exam_ID int,
    @New_Question_ID int
as
begin
    set nocount on;

    if not exists (
        select 1 from dbo.Exam_Question
        where Exam_ID = @Exam_ID and Question_ID = @Question_ID
    )
        throw 51111, 'Exam-question link not found.', 1;

    update dbo.Exam_Question
    set Exam_ID = @New_Exam_ID,
        Question_ID = @New_Question_ID
    where Exam_ID = @Exam_ID
      and Question_ID = @Question_ID;

    select @@rowcount as Rows_Affected;
end;
go

-- remove one question from one exam.
create or alter procedure dbo.sp_Exam_Question_Delete
    @Exam_ID int,
    @Question_ID int
as
begin
    set nocount on;

    if not exists (
        select 1 from dbo.Exam_Question
        where Exam_ID = @Exam_ID and Question_ID = @Question_ID
    )
        throw 51111, 'Exam-question link not found.', 1;

    begin try
        delete from dbo.Exam_Question
        where Exam_ID = @Exam_ID
          and Question_ID = @Question_ID;

        select @@rowcount as Rows_Affected;
    end try
    begin catch
        if error_number() = 547
            throw 51112, 'Cannot remove this question because student answers still use it.', 1;
        throw;
    end catch
end;
go

/* ================================================================
   3. Student_Exam
  primary key uses Student_ID and Exam_ID together.
   ================================================================ */

-- show student exam attempts. either filter can be left as null.
create or alter procedure dbo.sp_Student_Exam_Select
    @Student_ID int = null,
    @Exam_ID int = null
as
begin
    set nocount on;

    select Student_ID, Exam_ID, Start_Time, Submit_Time, Total_Score
    from dbo.Student_Exam
    where (@Student_ID is null or Student_ID = @Student_ID)
      and (@Exam_ID is null or Exam_ID = @Exam_ID);
end;
go

-- add a student's attempt at an exam.
create or alter procedure dbo.sp_Student_Exam_Insert
    @Student_ID int,
    @Exam_ID int,
    @Start_Time datetime = null,
    @Submit_Time datetime = null,
    @Total_Score decimal(5,2) = null
as
begin
    set nocount on;

    insert into dbo.Student_Exam (Student_ID, Exam_ID, Start_Time, Submit_Time, Total_Score)
    values (@Student_ID, @Exam_ID, @Start_Time, @Submit_Time, @Total_Score);
end;
go

-- update the time or score for one student's exam attempt.
-- null means keep the current value for that column.
create or alter procedure dbo.sp_Student_Exam_Update
    @Student_ID int,
    @Exam_ID int,
    @Start_Time datetime = null,
    @Submit_Time datetime = null,
    @Total_Score decimal(5,2) = null
as
begin
    set nocount on;

    if not exists (
        select 1 from dbo.Student_Exam
        where Student_ID = @Student_ID and Exam_ID = @Exam_ID
    )
        throw 51211, 'Student exam record not found.', 1;

    update dbo.Student_Exam
    set Start_Time = coalesce(@Start_Time, Start_Time),
        Submit_Time = coalesce(@Submit_Time, Submit_Time),
        Total_Score = coalesce(@Total_Score, Total_Score)
    where Student_ID = @Student_ID
      and Exam_ID = @Exam_ID;

    select @@rowcount as Rows_Affected;
end;
go

-- delete one student's attempt at an exam.
create or alter procedure dbo.sp_Student_Exam_Delete
    @Student_ID int,
    @Exam_ID int
as
begin
    set nocount on;

    if not exists (
        select 1 from dbo.Student_Exam
        where Student_ID = @Student_ID and Exam_ID = @Exam_ID
    )
        throw 51211, 'Student exam record not found.', 1;

    delete from dbo.Student_Exam
    where Student_ID = @Student_ID
      and Exam_ID = @Exam_ID;

    select @@rowcount as Rows_Affected;
end;
go

/* ================================================================
   4. Student_Answer
   primary key uses Student_ID, Exam_ID, and Question_ID together.
   ================================================================ */

-- show student answers. any filter can be left as null.
create or alter procedure dbo.sp_Student_Answer_Select
    @Student_ID int = null,
    @Exam_ID int = null,
    @Question_ID int = null
as
begin
    set nocount on;

    select Student_ID, Exam_ID, Question_ID, Choice_ID, Is_Correct
    from dbo.Student_Answer
    where (@Student_ID is null or Student_ID = @Student_ID)
      and (@Exam_ID is null or Exam_ID = @Exam_ID)
      and (@Question_ID is null or Question_ID = @Question_ID);
end;
go

-- save an answer. Choice_ID can be null if the student skipped the question.
create or alter procedure dbo.sp_Student_Answer_Insert
    @Student_ID int,
    @Exam_ID int,
    @Question_ID int,
    @Choice_ID int = null,
    @Is_Correct bit = null
as
begin
    set nocount on;

    insert into dbo.Student_Answer (Student_ID, Exam_ID, Question_ID, Choice_ID, Is_Correct)
    values (@Student_ID, @Exam_ID, @Question_ID, @Choice_ID, @Is_Correct);
end;
go

-- change the selected choice or correctness value for one answer.
create or alter procedure dbo.sp_Student_Answer_Update
    @Student_ID int,
    @Exam_ID int,
    @Question_ID int,
    @Choice_ID int = null,
    @Is_Correct bit = null
as
begin
    set nocount on;

    if not exists (
        select 1 from dbo.Student_Answer
        where Student_ID = @Student_ID
          and Exam_ID = @Exam_ID
          and Question_ID = @Question_ID
    )
        throw 51311, 'Student answer not found.', 1;

    update dbo.Student_Answer
    set Choice_ID = @Choice_ID,
        Is_Correct = @Is_Correct
    where Student_ID = @Student_ID
      and Exam_ID = @Exam_ID
      and Question_ID = @Question_ID;

    select @@rowcount as Rows_Affected;
end;
go

-- delete one answer using its three key values.
create or alter procedure dbo.sp_Student_Answer_Delete
    @Student_ID int,
    @Exam_ID int,
    @Question_ID int
as
begin
    set nocount on;

    if not exists (
        select 1 from dbo.Student_Answer
        where Student_ID = @Student_ID
          and Exam_ID = @Exam_ID
          and Question_ID = @Question_ID
    )
        throw 51311, 'Student answer not found.', 1;

    delete from dbo.Student_Answer
    where Student_ID = @Student_ID
      and Exam_ID = @Exam_ID
      and Question_ID = @Question_ID;

    select @@rowcount as Rows_Affected;
end;
go