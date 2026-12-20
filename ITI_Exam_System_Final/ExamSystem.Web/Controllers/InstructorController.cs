using ExamSystem.Web.DAL;
using ExamSystem.Web.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace ExamSystem.Web.Controllers;


[Authorize(Roles = Roles.Instructor)]
public class InstructorController : AppController
{
    public InstructorController(IExamRepository repo, ILogger<InstructorController> log) : base(repo, log) { }

   
    [HttpGet]
    public async Task<IActionResult> Dashboard()
    {
        var vm = new InstructorDashboardViewModel { Name = CurrentUserName };
        try
        {
            var courses = await Repo.GetInstructorCoursesAsync(CurrentUserId);
            var names = courses.ToDictionary(c => c.CourseId, c => c.CourseName);

            foreach (var c in courses.OrderBy(c => c.CourseName))
                vm.Courses.Add(new CourseStudentsVM
                {
                    CourseId = c.CourseId,
                    CourseName = c.CourseName,
                    Students = (await Repo.GetEnrolledStudentsAsync(c.CourseId)).ToList()
                });

            vm.Exams = (await Repo.GetExamsAsync(CurrentUserId))
                .OrderByDescending(e => e.ExamDate)
                .Select(e => new ExamRowVM
                {
                    ExamId = e.ExamId,
                    CourseName = names.TryGetValue(e.CourseId, out var n) ? n : "Course " + e.CourseId,
                    ExamDate = e.ExamDate,
                    DurationMin = e.DurationMin,
                    TotalDegree = e.TotalDegree
                })
                .ToList();
        }
        catch (SqlException ex)
        {
            ModelState.AddModelError("", Friendly(ex));
        }
        return View(vm);
    }

    
    [HttpGet]
    public async Task<IActionResult> Generate()
    {
        var vm = new GenerateExamViewModel();
        try { vm.Courses = (await Repo.GetInstructorCoursesAsync(CurrentUserId)).ToList(); }
        catch (SqlException ex) { ModelState.AddModelError("", Friendly(ex)); }
        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Generate(GenerateExamViewModel vm)
    {
        try
        {
            vm.Courses = (await Repo.GetInstructorCoursesAsync(CurrentUserId)).ToList();
            if (!ModelState.IsValid) return View(vm);

            
            if (!vm.Courses.Any(c => c.CourseId == vm.CourseId))
            {
                ModelState.AddModelError(nameof(vm.CourseId), "Choose one of your courses.");
                return View(vm);
            }

            
            var start = vm.StartTime ?? DateTime.Now.AddMinutes(-1);

            var examId = await Repo.GenerateExamAsync(vm.CourseId!.Value, CurrentUserId, start,
                vm.DurationMin!.Value, vm.McqCount!.Value, vm.TfCount!.Value);
            return RedirectToAction(nameof(Created), new { examId });
        }
        catch (SqlException ex)
        {
            ModelState.AddModelError("", Friendly(ex));   
            return View(vm);
        }
    }

    [HttpGet]
    public async Task<IActionResult> Created(int examId)
    {
        try
        {
            var exam = await Repo.GetExamAsync(examId);
            if (exam is null) return RedirectToAction(nameof(Dashboard));
            if (exam.InstructorId != CurrentUserId) return Forbid();

            var course = (await Repo.GetInstructorCoursesAsync(CurrentUserId)).FirstOrDefault(c => c.CourseId == exam.CourseId);

            return View(new ExamCreatedViewModel
            {
                ExamId = exam.ExamId,
                CourseName = course?.CourseName ?? "",
                StartsAt = exam.ExamDate,
                ClosesAt = exam.ExamDate.AddMinutes(exam.DurationMin),
                DurationMin = exam.DurationMin,
                TotalDegree = exam.TotalDegree,
                Students = (await Repo.GetEnrolledStudentsAsync(exam.CourseId)).ToList()
            });
        }
        catch (SqlException ex)
        {
            TempData["Error"] = Friendly(ex);
            return RedirectToAction(nameof(Dashboard));
        }
    }

    
    [HttpGet]
    public async Task<IActionResult> Results(int examId)
    {
        try
        {
            var exam = await Repo.GetExamAsync(examId);
            if (exam is null) return RedirectToAction(nameof(Dashboard));
            if (exam.InstructorId != CurrentUserId) return Forbid();

            var attempts = (await Repo.GetAttemptsAsync(examId)).ToList();

            
            var uncorrected = attempts.Where(a => a.SubmitTime != null && a.TotalScore == null).ToList();
            foreach (var a in uncorrected) await Repo.CorrectExamAsync(a.StudentId, examId);
            if (uncorrected.Count > 0) attempts = (await Repo.GetAttemptsAsync(examId)).ToList();

            var enrolled = await Repo.GetEnrolledStudentsAsync(exam.CourseId);
            var allStudents = (await Repo.GetStudentsAsync()).ToDictionary(s => s.StudentId, s => s.FullName);
            var course = (await Repo.GetInstructorCoursesAsync(CurrentUserId)).FirstOrDefault(c => c.CourseId == exam.CourseId);

            var ids = enrolled.Select(s => s.StudentId).Union(attempts.Select(a => a.StudentId)).Distinct();
            var rows = ids.Select(id =>
            {
                var a = attempts.FirstOrDefault(x => x.StudentId == id);
                var row = new ResultRowVM
                {
                    StudentName = allStudents.TryGetValue(id, out var n) ? n : "Student " + id,
                    State = a is null ? "Not started" : a.SubmitTime is null ? "In progress" : "Submitted"
                };
                if (a?.SubmitTime != null)
                {
                    row.SubmitTime = a.SubmitTime;
                    row.Score = a.TotalScore;
                    if (a.TotalScore != null && exam.TotalDegree > 0)
                    {
                        row.Percentage = Math.Round(a.TotalScore.Value * 100m / exam.TotalDegree, 2);
                        row.Passed = row.Percentage >= ResultViewModel.PassMark;
                    }
                }
                return row;
            }).OrderBy(r => r.StudentName).ToList();

            return View(new ExamResultsViewModel
            {
                ExamId = exam.ExamId,
                CourseName = course?.CourseName ?? "",
                ExamDate = exam.ExamDate,
                TotalDegree = exam.TotalDegree,
                Rows = rows
            });
        }
        catch (SqlException ex)
        {
            TempData["Error"] = Friendly(ex);
            return RedirectToAction(nameof(Dashboard));
        }
    }
}
