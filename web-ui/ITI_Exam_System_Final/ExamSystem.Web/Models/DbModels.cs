namespace ExamSystem.Web.Models;

public class StudentInfo
{
    public int StudentId { get; set; }
    public string FName { get; set; } = "";
    public string LName { get; set; } = "";
    public string FullName => $"{FName} {LName}".Trim();
}


public class InstructorInfo
{
    public int InstructorId { get; set; }
    public string FName { get; set; } = "";
    public string LName { get; set; } = "";
    public string FullName => $"{FName} {LName}".Trim();
}


public class ExamInfo
{
    public int ExamId { get; set; }
    public DateTime ExamDate { get; set; }
    public int DurationMin { get; set; }
    public int TotalDegree { get; set; }
    public int CourseId { get; set; }
    public int InstructorId { get; set; }
}


public class InstructorCourseRow
{
    public int InstructorId { get; set; }
    public string InstructorName { get; set; } = "";
    public int CourseId { get; set; }
    public string CourseName { get; set; } = "";
}


public class EnrolledStudentRow
{
    public int StudentId { get; set; }
    public string StudentName { get; set; } = "";
    public int CourseId { get; set; }
    public string CourseName { get; set; } = "";
    public DateTime? EnrollDate { get; set; }
    public decimal? Grade { get; set; }
}


public class AttemptRow
{
    public int StudentId { get; set; }
    public int ExamId { get; set; }
    public DateTime? StartTime { get; set; }
    public DateTime? SubmitTime { get; set; }
    public decimal? TotalScore { get; set; }
}


public class QuestionChoiceRow
{
    public int QuestionId { get; set; }
    public string QuestionText { get; set; } = "";
    public string TypeName { get; set; } = "";
    public int Grade { get; set; }
    public int? ChoiceId { get; set; }
    public string? ChoiceText { get; set; }
}


public class ExamResult
{
    public decimal TotalScore { get; set; }
    public int TotalDegree { get; set; }
}
