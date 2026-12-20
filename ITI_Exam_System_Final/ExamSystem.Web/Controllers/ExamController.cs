using ExamSystem.Web.DAL;
using ExamSystem.Web.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace ExamSystem.Web.Controllers;


[Authorize(Roles = Roles.Student)]
public class ExamController : AppController
{
    
    private const int ExamAlreadySubmittedOnSubmit = 50571;

    public ExamController(IExamRepository repo, ILogger<ExamController> log) : base(repo, log) { }

    
    [HttpGet]
    public IActionResult Start(int? examId) => View(new StartViewModel { ExamId = examId });

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Start(StartViewModel vm)
    {
        if (!ModelState.IsValid) return View(vm);

        try
        {
            var exam = await Repo.GetExamAsync(vm.ExamId!.Value);
            if (exam is null)
            {
                ModelState.AddModelError(nameof(vm.ExamId), "There is no exam with this number.");
                return View(vm);
            }
            return RedirectToAction(nameof(Take), new { examId = exam.ExamId });
        }
        catch (SqlException ex)
        {
            ModelState.AddModelError("", Friendly(ex));
            return View(vm);
        }
    }

    
    [HttpGet]
    public async Task<IActionResult> Take(int examId)
    {
        try
        {
            var exam = await Repo.GetExamAsync(examId);
            if (exam is null) return RedirectToAction(nameof(Start));

            var questions = await Repo.GetQuestionsAsync(examId, CurrentUserId);
            if (questions.Count == 0)
            {
                TempData["Error"] = "This exam has no questions yet.";
                return RedirectToAction(nameof(Start));
            }

            
            var closesAt = exam.ExamDate.AddMinutes(exam.DurationMin);
            var remaining = (int)Math.Max(0, (closesAt - DateTime.Now).TotalSeconds);

            return View(new TakeExamViewModel
            {
                StudentName = CurrentUserName,
                ExamId = exam.ExamId,
                DurationMin = exam.DurationMin,
                RemainingSeconds = remaining,
                Questions = questions.ToList()
            });
        }
        catch (SqlException ex)
        {
            TempData["Error"] = Friendly(ex);
            return RedirectToAction(nameof(Start));
        }
    }

    
    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Submit(int examId, Dictionary<int, int>? answers)
    {
        var list = (answers ?? new Dictionary<int, int>())
            .Select(a => (a.Key, (int?)a.Value))
            .ToList();
        try
        {
            await Repo.SubmitAnswersAsync(CurrentUserId, examId, list);
            return RedirectToAction(nameof(Result), new { examId });
        }
        catch (SqlException ex) when (ex.Number == ExamAlreadySubmittedOnSubmit)
        {
            
            return RedirectToAction(nameof(Result), new { examId });
        }
        catch (SqlException ex)
        {
            TempData["Error"] = Friendly(ex);
            return RedirectToAction(nameof(Start));
        }
    }

    
    [HttpGet]
    public async Task<IActionResult> Result(int examId)
    {
        try
        {
            var result = await Repo.CorrectExamAsync(CurrentUserId, examId);
            if (result is null) return RedirectToAction(nameof(Start));

            return View(new ResultViewModel
            {
                StudentName = CurrentUserName,
                ExamId = examId,
                TotalScore = result.TotalScore,
                TotalDegree = result.TotalDegree
            });
        }
        catch (SqlException ex)
        {
            TempData["Error"] = Friendly(ex);
            return RedirectToAction(nameof(Start));
        }
    }
}
