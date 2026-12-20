using System.Data;
using Dapper;
using ExamSystem.Web.Models;
using Microsoft.Data.SqlClient;

namespace ExamSystem.Web.DAL;

public interface IExamRepository
{
   
    Task<IReadOnlyList<StudentInfo>> GetStudentsAsync(int? studentId = null);
    Task<IReadOnlyList<InstructorInfo>> GetInstructorsAsync(int? instructorId = null);

    
    Task<ExamInfo?> GetExamAsync(int examId);
    Task<IReadOnlyList<QuestionVM>> GetQuestionsAsync(int examId, int studentId);
    Task SubmitAnswersAsync(int studentId, int examId, IEnumerable<(int QuestionId, int? ChoiceId)> answers);
    Task<ExamResult?> CorrectExamAsync(int studentId, int examId);

    
    Task<IReadOnlyList<InstructorCourseRow>> GetInstructorCoursesAsync(int? instructorId = null);
    Task<IReadOnlyList<ExamInfo>> GetExamsAsync(int instructorId);
    Task<int> GenerateExamAsync(int courseId, int instructorId, DateTime examDate, int durationMin, int mcqCount, int tfCount);
    Task<IReadOnlyList<EnrolledStudentRow>> GetEnrolledStudentsAsync(int courseId);
    Task<IReadOnlyList<AttemptRow>> GetAttemptsAsync(int examId);
}

public class ExamRepository : IExamRepository
{
    private readonly string _cs;

    public ExamRepository(IConfiguration config)
    {
        _cs = config.GetConnectionString("Default")
              ?? throw new InvalidOperationException("Connection string 'Default' is missing in appsettings.json.");
    }

    private async Task<IReadOnlyList<T>> ListAsync<T>(string sp, object? param = null)
    {
        await using var con = new SqlConnection(_cs);
        var rows = await con.QueryAsync<T>(sp, param, commandType: CommandType.StoredProcedure);
        return rows.ToList();
    }

    public Task<IReadOnlyList<StudentInfo>> GetStudentsAsync(int? studentId = null) =>
        ListAsync<StudentInfo>("sp_Student_Select", new { Student_ID = studentId });

    public Task<IReadOnlyList<InstructorInfo>> GetInstructorsAsync(int? instructorId = null) =>
        ListAsync<InstructorInfo>("sp_Instructor_Select", new { Instructor_ID = instructorId });

    public async Task<ExamInfo?> GetExamAsync(int examId) =>
        (await ListAsync<ExamInfo>("sp_Exam_Select", new { Exam_ID = examId })).FirstOrDefault();

    public Task<IReadOnlyList<ExamInfo>> GetExamsAsync(int instructorId) =>
        ListAsync<ExamInfo>("sp_Exam_Select", new { Instructor_ID = instructorId });

    public async Task<IReadOnlyList<QuestionVM>> GetQuestionsAsync(int examId, int studentId)
    {
        var rows = await ListAsync<QuestionChoiceRow>("sp_Exam_GetQuestions",
            new { Exam_ID = examId, Student_ID = studentId });

        
        return rows
            .GroupBy(r => r.QuestionId)
            .Select(g => new QuestionVM
            {
                QuestionId = g.Key,
                Text = g.First().QuestionText,
                TypeName = g.First().TypeName,
                Grade = g.First().Grade,
                Choices = g.Where(r => r.ChoiceId.HasValue)
                           .Select(r => new ChoiceVM { ChoiceId = r.ChoiceId!.Value, Text = r.ChoiceText ?? "" })
                           .ToList()
            })
            .ToList();
    }

    public async Task SubmitAnswersAsync(int studentId, int examId,
                                         IEnumerable<(int QuestionId, int? ChoiceId)> answers)
    {
        
        var table = new DataTable();
        table.Columns.Add("Question_ID", typeof(int));
        table.Columns.Add("Choice_ID", typeof(int));
        foreach (var (questionId, choiceId) in answers)
            table.Rows.Add(questionId, choiceId.HasValue ? (object)choiceId.Value : DBNull.Value);

        await using var con = new SqlConnection(_cs);
        await con.ExecuteAsync(
            "sp_Exam_SubmitAnswers",
            new
            {
                Student_ID = studentId,
                Exam_ID = examId,
                Answers = table.AsTableValuedParameter("dbo.AnswerList")
            },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<ExamResult?> CorrectExamAsync(int studentId, int examId) =>
        (await ListAsync<ExamResult>("sp_Exam_Correct", new { Student_ID = studentId, Exam_ID = examId })).FirstOrDefault();

    public Task<IReadOnlyList<InstructorCourseRow>> GetInstructorCoursesAsync(int? instructorId = null) =>
        ListAsync<InstructorCourseRow>("sp_Instructor_Course_Select", new { Instructor_ID = instructorId });

    public async Task<int> GenerateExamAsync(int courseId, int instructorId, DateTime examDate,
                                             int durationMin, int mcqCount, int tfCount)
    {
        await using var con = new SqlConnection(_cs);
        return await con.ExecuteScalarAsync<int>(
            "sp_Exam_Generate",
            new
            {
                Course_ID = courseId,
                Instructor_ID = instructorId,
                Exam_Date = examDate,
                Duration_Min = durationMin,
                MCQ_Count = mcqCount,
                TF_Count = tfCount
            },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<IReadOnlyList<EnrolledStudentRow>> GetEnrolledStudentsAsync(int courseId) =>
        (await ListAsync<EnrolledStudentRow>("sp_Student_Course_Select", new { Course_ID = courseId }))
            .OrderBy(r => r.StudentName).ToList();

    public Task<IReadOnlyList<AttemptRow>> GetAttemptsAsync(int examId) =>
        ListAsync<AttemptRow>("sp_Student_Exam_Select", new { Exam_ID = examId });
}
