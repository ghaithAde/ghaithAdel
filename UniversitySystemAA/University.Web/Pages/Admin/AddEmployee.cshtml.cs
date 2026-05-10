using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using University.Domain.Entities;
using University.Infrastructure.Interfaces;

namespace University.Web.Pages.Admin
{
    [Authorize(Roles = "Admin")] // تأمين الصفحة للمدراء فقط
    public class AddEmployeeModel : PageModel
    {
        private readonly IUserRepository _userRepo;

        public AddEmployeeModel(IUserRepository userRepo)
        {
            _userRepo = userRepo;
        }

        [BindProperty]
        public User NewEmployee { get; set; }

        public void OnGet()
        {
            // إنشاء كائن جديد وتفريغ الحقول تماماً لضمان عدم ظهور بيانات قديمة
            NewEmployee = new User
            {
                FullName = "",
                PasswordHash = "",
                JobTitle = "",
                Department = "",
                Username = string.Empty,
            };
        }

        public async Task<IActionResult> OnPostAsync()
        {
            // 1. تعيين الرتبة برمجياً لأنها مطلوبة في قاعدة البيانات
            NewEmployee.Role = "Employee";

            // 2. إزالة حقل Role من فحص ModelState لكي لا يظهر خطأ "Field is required"
            ModelState.Remove("NewEmployee.Role");

            // 3. التحقق من بقية الحقول (الاسم، اسم المستخدم، إلخ)
            if (!ModelState.IsValid)
            {
                return Page();
            }

            try
            {
                // 4. حفظ الموظف في قاعدة البيانات
                await _userRepo.AddAsync(NewEmployee);

                // 5. إعداد رسالة النجاح وإعادة التوجيه
                TempData["SuccessMessage"] = "تم إضافة الموظف بنجاح إلى المنظومة.";
                return RedirectToPage("/Admin/ManageUsers");
            }
            catch (Exception ex)
            {
                // في حال حدوث خطأ غير متوقع في قاعدة البيانات
                ModelState.AddModelError(string.Empty, "حدث خطأ أثناء الحفظ: " + ex.Message);
                return Page();
            }
        }
    }
}