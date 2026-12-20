using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.AspNetCore.Mvc.ModelBinding.Validation;

namespace ExamSystem.Web.Models;


public class LoginViewModel
{
    [Required(ErrorMessage = "Enter your first and last name.")]
    public string FullName { get; set; } = "";
}


public class StartViewModel
{
    [Required(ErrorMessage = "Enter the exam number.")]
    [Range(1, int.MaxValue, ErrorMessage = "The exam number must be greater than 0.")]
    public int? ExamId { get; set; }
}

public class ChoiceVM
{
    public int ChoiceId { get; set; }
    public string Text { get; set; } = "";
}

public class QuestionVM
{
    public int QuestionId { get; set; }
    public string Text { get; set; } = "";
    public string TypeName { get; set; } = "";
    public int Grade { get; set; }
    public List<ChoiceVM> Choices { get; set; } = new();

    public bool IsTrueFalse => TypeName.Contains("True", StringComparison.OrdinalIgnoreCase);
}

public class TakeExamViewModel
{
    public string StudentName { get; set; } = "";
    public int ExamId { get; set; }
    public int DurationMin { get; set; }
    public int RemainingSeconds { get; set; }
    public List<QuestionVM> Questions { get; set; } = new();
    public int TotalPoints => Questions.Sum(q => q.Grade);
}

public class ResultViewModel
{
    public const decimal PassMark = 60m;   

    public string StudentName { get; set; } = "";
    public int ExamId { get; set; }
    public decimal TotalScore { get; set; }
    public int TotalDegree { get; set; }

    public decimal Percentage => TotalDegree > 0 ? Math.Round(TotalScore * 100m / TotalDegree, 2) : 0m;
    public bool Passed => Percentage >= PassMark;
}

public class GenerateExamViewModel : IValidatableObject
{
    [Required(ErrorMessage = "Choose a course.")]
    public int? CourseId { get; set; }

    public DateTime? StartTime { get; set; }              

    [Required(ErrorMessage = "Enter the duration in minutes.")]
    [Range(1, 600, ErrorMessage = "The duration must be between 1 and 600 minutes.")]
    public int? DurationMin { get; set; } = 60;

    [Required(ErrorMessage = "Enter the number of MCQ questions (0 if none).")]
    [Range(0, 200, ErrorMessage = "Enter a number between 0 and 200.")]
    public int? McqCount { get; set; } = 10;

    [Required(ErrorMessage = "Enter the number of True/False questions (0 if none).")]
    [Range(0, 200, ErrorMessage = "Enter a number between 0 and 200.")]
    public int? TfCount { get; set; } = 3;

    [BindNever, ValidateNever]
    public List<InstructorCourseRow> Courses { get; set; } = new();   

    public IEnumerable<ValidationResult> Validate(ValidationContext context)
    {
        if ((McqCount ?? 0) + (TfCount ?? 0) == 0)
            yield return new ValidationResult("The exam needs at least one question.", new[] { nameof(McqCount) });
    }
}

public class ExamCreatedViewModel
{
    public int ExamId { get; set; }
    public string CourseName { get; set; } = "";
    public DateTime StartsAt { get; set; }
    public DateTime ClosesAt { get; set; }
    public int DurationMin { get; set; }
    public int TotalDegree { get; set; }
    public bool IsOpenNow => StartsAt <= DateTime.Now && DateTime.Now < ClosesAt;
    public List<EnrolledStudentRow> Students { get; set; } = new();
}

public class CourseStudentsVM
{
    public int CourseId { get; set; }
    public string CourseName { get; set; } = "";
    public List<EnrolledStudentRow> Students { get; set; } = new();
}

public class ExamRowVM
{
    public int ExamId { get; set; }
    public string CourseName { get; set; } = "";
    public DateTime ExamDate { get; set; }
    public int DurationMin { get; set; }
    public int TotalDegree { get; set; }

    public string Status
    {
        get
        {
            var now = DateTime.Now;
            if (now < ExamDate) return "Not open yet";
            return now < ExamDate.AddMinutes(DurationMin) ? "Open now" : "Closed";
        }
    }
}

public class InstructorDashboardViewModel
{
    public string Name { get; set; } = "";
    public List<ExamRowVM> Exams { get; set; } = new();
    public List<CourseStudentsVM> Courses { get; set; } = new();
}

public class ResultRowVM
{
    public string StudentName { get; set; } = "";
    public string State { get; set; } = "";          
    public DateTime? SubmitTime { get; set; }
    public decimal? Score { get; set; }
    public decimal? Percentage { get; set; }
    public bool? Passed { get; set; }
}

public class ExamResultsViewModel
{
    public int ExamId { get; set; }
    public string CourseName { get; set; } = "";
    public DateTime ExamDate { get; set; }
    public int TotalDegree { get; set; }
    public List<ResultRowVM> Rows { get; set; } = new();
    public int SubmittedCount => Rows.Count(r => r.State == "Submitted");
}
