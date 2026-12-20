using System.Security.Claims;
using ExamSystem.Web.DAL;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace ExamSystem.Web.Controllers;

public static class Roles
{
    public const string Student = "Student";
    public const string Instructor = "Instructor";
}


public abstract class AppController : Controller
{
    protected readonly IExamRepository Repo;
    private readonly ILogger _log;

    protected AppController(IExamRepository repo, ILogger log)
    {
        Repo = repo;
        _log = log;
    }

    
    protected int CurrentUserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
    protected string CurrentUserName => User.Identity?.Name ?? "";

    
    protected string Friendly(SqlException ex)
    {
        if (ex.Number >= 50000) return ex.Message;
        _log.LogError(ex, "Database error {Number}", ex.Number);
        return "The exam server could not reach the database. Try again, or tell your instructor.";
    }

   
    protected static string Normalize(string? s) =>
        string.Join(" ", (s ?? "").Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries)).ToLowerInvariant();
}
