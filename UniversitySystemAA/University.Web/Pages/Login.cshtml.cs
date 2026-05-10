using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using University.Infrastructure.Interfaces;

namespace University.Web.Pages
{
    public class LoginModel : PageModel
    {
        private readonly IUserRepository _userRepo;

        public LoginModel(IUserRepository userRepo)
        {
            _userRepo = userRepo;
        }

        // --- التعديل هنا: تغليف الحقول داخل كائن Input ---
        [BindProperty]
        public InputModel Input { get; set; }

        public class InputModel
        {
            public string Username { get; set; }
            public string Password { get; set; }
        }
        // ----------------------------------------------

        public async Task<IActionResult> OnPostAsync()
        {
            // التحقق من صحة المدخلات
            if (!ModelState.IsValid) return Page();

            // 1. التحقق من المستخدم عبر الـ Repository (باستخدام Input.Username)
            var user = await _userRepo.LoginAsync(Input.Username, Input.Password);

            if (user != null)
            {
                // 2. إنشاء الهوية (Claims) لتمييز الأدمن والموظف
                var claims = new List<Claim>
                {
                    new Claim(ClaimTypes.Name, user.Username),
                    new Claim(ClaimTypes.Role, user.Role), // الأدمن سيحمل قيمة "Admin"
                    new Claim("FullName", user.FullName ?? ""),
                    new Claim("EmployeeId", user.EmployeeId ?? ""),
                    new Claim("JobTitle", user.JobTitle ?? ""),
                    new Claim("UserId", user.Id.ToString())
                };

                var claimsIdentity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);

                // 3. خصائص الجلسة
                var authProperties = new AuthenticationProperties
                {
                    IsPersistent = true,
                    ExpiresUtc = DateTimeOffset.UtcNow.AddHours(8)
                };

                // 4. تسجيل الدخول
                await HttpContext.SignInAsync(
                    CookieAuthenticationDefaults.AuthenticationScheme,
                    new ClaimsPrincipal(claimsIdentity),
                    authProperties);

                // 5. التوجيه الذكي (إذا كان أدمن يذهب للإحصائيات، وإذا موظف يذهب للبروفايل)
                if (user.Role == "Admin")
                {
                    return RedirectToPage("/Statistics");
                }
                else
                {
                    return RedirectToPage("/Profile");
                }
            }

            // في حال فشل تسجيل الدخول
            ModelState.AddModelError(string.Empty, "اسم المستخدم أو كلمة المرور غير صحيحة.");
            return Page();
        }
    }
}