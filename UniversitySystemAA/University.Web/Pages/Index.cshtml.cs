using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.AspNetCore.Mvc.Rendering;
using University.Domain.Entities;
using University.Domain.Enums;
using University.Infrastructure.Interfaces;

namespace University.Web.Pages
{
    public class IndexModel : PageModel
    {
        private readonly IStudentRequestRepository _repository;
        private readonly IStudentRepository _studentRepo;

        public IndexModel(IStudentRequestRepository repository, IStudentRepository studentRepo)
        {
            _repository = repository;
            _studentRepo = studentRepo;
        }

        public IEnumerable<StudentRequest> RecentRequests { get; set; }
        public int TotalCount { get; set; }
        public int PendingCount { get; set; }
        public int ApprovedCount { get; set; }
        public int RejectedCount { get; set; }
        public SelectList StudentList { get; set; }

        [BindProperty(SupportsGet = true)]
        public string? CurrentFilter { get; set; }

        // خصائص البحث الجديدة
        [BindProperty(SupportsGet = true)]
        public string? SearchTerm { get; set; }

        [BindProperty(SupportsGet = true)]
        public string? RequestTypeFilter { get; set; }

        [BindProperty]
        public RequestInputModel Input { get; set; }

        public async Task OnGetAsync(string? status, string? searchTerm, string? type)
        {
            CurrentFilter = status;
            SearchTerm = searchTerm;
            RequestTypeFilter = type;

            var allRequests = await _repository.GetAllAsync();

            // 1. حساب الإحصائيات (دائماً من البيانات الكاملة)
            TotalCount    = allRequests.Count();
            PendingCount  = allRequests.Count(x => x.Status == RequestStatus.Pending);
            ApprovedCount = allRequests.Count(x => x.Status == RequestStatus.Approved);
            RejectedCount = allRequests.Count(x => x.Status == RequestStatus.Rejected);

            // 2. تطبيق الفلترة حسب الحالة (عبر البطاقات)
            if (!string.IsNullOrEmpty(status) && Enum.TryParse<RequestStatus>(status, true, out var statusEnum))
            {
                allRequests = allRequests.Where(x => x.Status == statusEnum);
            }

            // 3. تطبيق البحث بالاسم أو الرقم الجامعي
            if (!string.IsNullOrEmpty(searchTerm))
            {
                allRequests = allRequests.Where(x =>
                    (x.Student != null && x.Student.FullName.Contains(searchTerm, StringComparison.OrdinalIgnoreCase)) ||
                    (x.Student != null && x.Student.UniversityId.Contains(searchTerm)));
            }

            // 4. تطبيق الفلترة بنوع الطلب
            if (!string.IsNullOrEmpty(type))
            {
                allRequests = allRequests.Where(x => x.RequestType == type);
            }

            RecentRequests = allRequests.OrderByDescending(x => x.CreatedAt).ToList();

            // جلب الطلاب للقائمة المنسدلة
            var students = await _studentRepo.GetAllAsync();
            StudentList = new SelectList(students, "Id", "FullName");
        }

        public async Task<IActionResult> OnPostAddRequestAsync()
        {
            if (!ModelState.IsValid) return Page();

            var studentRequest = new StudentRequest
            {
                StudentId = Input.StudentId,
                RequestType = Input.RequestType,
                Description = Input.Description,
                Status    = RequestStatus.Pending,
                CreatedAt = DateTime.Now
            };

            if (Input.File != null)
            {
                var uploadsFolder = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "uploads");
                if (!Directory.Exists(uploadsFolder)) Directory.CreateDirectory(uploadsFolder);

                var uniqueFileName = Guid.NewGuid().ToString() + Path.GetExtension(Input.File.FileName);
                var filePath = Path.Combine(uploadsFolder, uniqueFileName);

                using (var stream = new FileStream(filePath, FileMode.Create))
                {
                    await Input.File.CopyToAsync(stream);
                }
                studentRequest.AttachmentUrl = "/uploads/" + uniqueFileName;
            }

            await _repository.AddAsync(studentRequest);
            return RedirectToPage();
        }
    }

    public class RequestInputModel
    {
        public int StudentId { get; set; }
        public string RequestType { get; set; }
        public string Description { get; set; }
        public IFormFile? File { get; set; }
    }
}