using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using University.Domain.Entities;
using University.Infrastructure.Interfaces;
using University.Domain.Enums;
using System.Text.Json; // مكتبة التعامل مع الـ JSON

namespace University.Web.Pages
{
    // كلاسات مساعدة لتمثيل البيانات الديناميكية القادمة من فلاتر
    public class ChangeMajorData { public string CurrentDepartment { get; set; } public string TargetDepartment { get; set; } }
    public class StopEnrollmentData { public string AcademicYear { get; set; } public string Semester { get; set; } }

    public class DetailsModel : PageModel
    {
        private readonly IStudentRequestRepository _repository;
        private readonly IStudentRepository _studentRepository;
        private readonly IDocumentGeneratorService _documentService;
        private readonly IRequestActionService _actionService;

        public DetailsModel(
            IStudentRequestRepository repository,
            IStudentRepository studentRepository,
            IDocumentGeneratorService documentService,
            IRequestActionService actionService)
        {
            _repository = repository;
            _studentRepository = studentRepository;
            _documentService = documentService;
            _actionService = actionService;
        }

        public StudentRequest RequestData { get; set; } = null!;

        // كائنات لعرض البيانات المفككة في الواجهة
        public ChangeMajorData? ChangeMajorInfo { get; set; }
        public StopEnrollmentData? StopEnrollmentInfo { get; set; }

        public async Task<IActionResult> OnGetAsync(int id)
        {
            // تأكد من استخدام دالة تجلب بيانات الطالب (Student) مع الطلب
            RequestData = await _repository.GetByIdAsync(id);
            if (RequestData == null) return NotFound();

            // فك تشفير البيانات الديناميكية بناءً على نوع الطلب
            if (!string.IsNullOrEmpty(RequestData.DynamicDataJson))
            {
                try
                {
                    if (RequestData.RequestType == "تغيير تخصص")
                        ChangeMajorInfo = JsonSerializer.Deserialize<ChangeMajorData>(RequestData.DynamicDataJson, new JsonSerializerOptions { PropertyNameCaseInsensitive = true });
                    else if (RequestData.RequestType == "إيقاف قيد")
                        StopEnrollmentInfo = JsonSerializer.Deserialize<StopEnrollmentData>(RequestData.DynamicDataJson, new JsonSerializerOptions { PropertyNameCaseInsensitive = true });
                }
                catch { /* معالجة الخطأ في حال كان الـ JSON غير صالح */ }
            }

            return Page();
        }

        public async Task<IActionResult> OnPostUpdateStatusAsync(int id, string status, string? adminComment)
        {
            if (string.IsNullOrEmpty(status) || !Enum.TryParse<RequestStatus>(status, true, out var statusEnum))
                return RedirectToPage(new { id });

            var employeeId = GetCurrentEmployeeId();

            if (statusEnum == RequestStatus.Approved)
            {
                var result = await _actionService.ApproveAsync(id, employeeId, adminComment ?? "");
                if (!result.Success)
                {
                    ModelState.AddModelError("", result.Message);
                    return await OnGetAsync(id);
                }
            }
            else if (statusEnum == RequestStatus.Rejected)
            {
                var result = await _actionService.RejectAsync(id, employeeId, adminComment ?? "");
                if (!result.Success)
                {
                    ModelState.AddModelError("", result.Message);
                    return await OnGetAsync(id);
                }
            }
            else
            {
                var request = await _repository.GetByIdAsync(id);
                if (request == null) return NotFound();

                request.Status = statusEnum;
                request.AdminComment = adminComment;
                await _repository.UpdateAsync(request);
            }

            return RedirectToPage("Index");
        }

        private int GetCurrentEmployeeId()
        {
            var claim = User.FindFirst("UserId")?.Value;
            return int.TryParse(claim, out var id) ? id : 0;
        }
    }
}