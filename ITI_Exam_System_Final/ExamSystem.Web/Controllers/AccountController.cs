using System.Security.Claims;
using ExamSystem.Web.DAL;
using ExamSystem.Web.Models;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace ExamSystem.Web.Controllers;

public class AccountController : AppController
{
    public AccountController(IExamRepository repo, ILogger<AccountController> log) : base(repo, log) { }

    [HttpGet, AllowAnonymous]
    public IActionResult Login()
    {
        if (User.Identity?.IsAuthenticated == true) return RedirectHome();
        return View(new LoginViewModel());
    }

    
    [HttpPost, AllowAnonymous, ValidateAntiForgeryToken]
    public async Task<IActionResult> Login(LoginViewModel vm)
    {
        if (!ModelState.IsValid) return View(vm);

        try
        {
            var name = Normalize(vm.FullName);
            var students = (await Repo.GetStudentsAsync()).Where(s => Normalize(s.FullName) == name).ToList();
            var instructors = (await Repo.GetInstructorsAsync()).Where(i => Normalize(i.FullName) == name).ToList();

            if (students.Count + instructors.Count == 0)
            {
                ModelState.AddModelError(nameof(vm.FullName), "No student or instructor has this name. Check the spelling.");
                return View(vm);
            }
            if (students.Count + instructors.Count > 1)
            {
                ModelState.AddModelError(nameof(vm.FullName),
                    "More than one person has this name. Ask your instructor to fix it in the system.");
                return View(vm);
            }

            var (id, fullName, role) = instructors.Count == 1
                ? (instructors[0].InstructorId, instructors[0].FullName, Roles.Instructor)
                : (students[0].StudentId, students[0].FullName, Roles.Student);

            var identity = new ClaimsIdentity(new[]
            {
                new Claim(ClaimTypes.NameIdentifier, id.ToString()),
                new Claim(ClaimTypes.Name, fullName),
                new Claim(ClaimTypes.Role, role)
            }, CookieAuthenticationDefaults.AuthenticationScheme);

            await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, new ClaimsPrincipal(identity));
            return RedirectHome(role);
        }
        catch (SqlException ex)
        {
            ModelState.AddModelError("", Friendly(ex));
            return View(vm);
        }
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return RedirectToAction(nameof(Login));
    }

    [HttpGet, AllowAnonymous]
    public IActionResult Denied() => View();

    private IActionResult RedirectHome(string? role = null)
    {
        role ??= User.FindFirstValue(ClaimTypes.Role);
        return role == Roles.Instructor
            ? RedirectToAction("Dashboard", "Instructor")
            : RedirectToAction("Start", "Exam");
    }
}
