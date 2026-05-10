using Microsoft.AspNetCore.Mvc;
using University.Domain.Entities;
using University.Domain.Enums;
using University.Infrastructure.Interfaces;

namespace University.Web.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class StudentRequestsController : ControllerBase
    {
        private readonly IStudentRequestRepository _repository;
        private readonly IStudentRepository _studentRepo;

        public StudentRequestsController(
            IStudentRequestRepository repository,
            IStudentRepository studentRepo)
        {
            _repository  = repository;
            _studentRepo = studentRepo;
        }

        // 1. جلب كل الطلبات (للموظف في الويب)
        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            var requests = await _repository.GetAllAsync();
            var result = requests.Select(r => MapToDto(r));
            return Ok(result);
        }

        // 1.1 جلب طلبات الطالب الحالي (لتطبيق Flutter)
        [HttpGet("my-requests")]
        [Microsoft.AspNetCore.Authorization.Authorize(AuthenticationSchemes = Microsoft.AspNetCore.Authentication.JwtBearer.JwtBearerDefaults.AuthenticationScheme)]
        public async Task<IActionResult> GetMyRequests()
        {
            var universityId = User.Claims.FirstOrDefault(c => c.Type == System.Security.Claims.ClaimTypes.NameIdentifier)?.Value 
                               ?? User.Claims.FirstOrDefault(c => c.Type == System.IdentityModel.Tokens.Jwt.JwtRegisteredClaimNames.Sub)?.Value;

            if (string.IsNullOrEmpty(universityId))
                return Unauthorized(new { message = "غير مصرح لك بالوصول" });

            var requests = await _repository.GetByUniversityIdAsync(universityId);
            var result = requests.Select(r => MapToDto(r));
            return Ok(new { success = true, data = result });
        }

        // 2. جلب طلبات طالب محدد (لتطبيق Flutter)
        // GET /api/StudentRequests/student/{universityId}
        [HttpGet("student/{universityId}")]
        public async Task<IActionResult> GetByStudent(string universityId)
        {
            var requests = await _repository.GetByUniversityIdAsync(universityId);
            var result = requests.Select(r => MapToDto(r));
            return Ok(result);
        }

        // 3. إضافة طلب جديد (من تطبيق Flutter)
        [HttpPost]
        public async Task<IActionResult> Create([FromForm] RequestUploadDto dto)
        {
            var student = await _studentRepo.GetByIdAsync(dto.StudentId);
            if (student == null)
                return BadRequest(new { message = $"لا يوجد طالب بالرقم {dto.StudentId}" });

            var newRequest = new StudentRequest
            {
                StudentId   = dto.StudentId,
                RequestType = dto.RequestType,
                Description = dto.Description,
                Status      = RequestStatus.Pending,
                CreatedAt   = DateTime.Now
            };

            if (dto.File != null)
            {
                var folder = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/uploads");
                if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);

                var fileName = Guid.NewGuid() + Path.GetExtension(dto.File.FileName);
                using var stream = new FileStream(Path.Combine(folder, fileName), FileMode.Create);
                await dto.File.CopyToAsync(stream);
                newRequest.AttachmentUrl = "/uploads/" + fileName;
            }

            await _repository.AddAsync(newRequest);
            return Ok(new { message = "تم إرسال الطلب بنجاح", data = MapToDto(newRequest) });
        }

        // 4. تحديث الحالة مباشرة (مبسط — يُفضَّل استخدام /api/RequestAction بدلاً منه)
        [HttpPatch("{id}/status")]
        public async Task<IActionResult> UpdateStatus(int id, [FromBody] StatusDto dto)
        {
            if (!Enum.TryParse<RequestStatus>(dto.Status, true, out var statusEnum))
                return BadRequest(new { message = "حالة غير صحيحة. المقبول: Pending, InProgress, Approved, Rejected" });

            await _repository.UpdateStatusAsync(id, statusEnum, dto.AdminComment);
            return Ok(new { message = "تم تحديث حالة الطلب" });
        }

        // ---- Helper: تحويل الطلب إلى DTO واضح لتطبيق Flutter ----
        private static object MapToDto(StudentRequest r) => new
        {
            r.Id,
            r.RequestType,
            r.Description,
            r.CreatedAt,
            r.UpdatedAt,
            Status       = r.Status.ToString(),         // يرجع نص واضح مثل "Approved"
            r.AdminComment,
            r.AttachmentUrl,
            DocumentUrl  = r.DocumentPath,              // رابط PDF — Flutter يعرض زر التحميل إذا كان غير null
            IsApproved   = r.Status == RequestStatus.Approved,
            HasDocument  = !string.IsNullOrEmpty(r.DocumentPath),
            Student = r.Student == null ? null : new
            {
                r.Student.FullName,
                r.Student.UniversityId,
                r.Student.Email
            }
        };
    }

    // DTOs
    public class RequestUploadDto
    {
        public int StudentId { get; set; }
        public string RequestType { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
        public IFormFile? File { get; set; }
    }

    public class StatusDto
    {
        public string Status { get; set; } = string.Empty;
        public string? AdminComment { get; set; }
    }
}