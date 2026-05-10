using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using University.Infrastructure.Interfaces;
using University.Domain.Entities;
using System.Text.Json;

namespace University.Web.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class RequestActionController : ControllerBase
    {
        private readonly IRequestActionService _actionService;
        private readonly IStudentRequestRepository _requestRepository;
        private readonly IStudentRepository _studentRepository;
        private readonly INotificationService _notificationService;

        public RequestActionController(
            IRequestActionService actionService,
            IStudentRequestRepository requestRepository,
            IStudentRepository studentRepository,
            INotificationService notificationService)
        {
            _actionService       = actionService;
            _requestRepository   = requestRepository;
            _studentRepository   = studentRepository;
            _notificationService = notificationService;
        }

        // ─────────────────────────────────────────────────────────────────
        // GET /api/RequestAction/student-info/{universityId}
        // يُرجع بيانات الطالب (الاسم، القسم الحالي) لعرضها في النموذج
        // ─────────────────────────────────────────────────────────────────
        [HttpGet("student-info/{universityId}")]
        [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
        public async Task<IActionResult> GetStudentInfo(string universityId)
        {
            var student = await _studentRepository.GetByUniversityIdWithDetailsAsync(universityId);
            if (student == null)
                return NotFound(new { success = false, message = $"لا يوجد طالب بالرقم {universityId}" });

            return Ok(new
            {
                success = true,
                data = new
                {
                    studentId    = student.Id,
                    universityId = student.UniversityId,
                    fullName     = student.FullName,
                    department   = student.Program?.Department?.Name ?? "غير محدد",
                    program      = student.Program?.Name ?? "غير محدد",
                    college      = student.Program?.Department?.College?.Name ?? "غير محدد"
                }
            });
        }

        // ─────────────────────────────────────────────────────────────────
        // POST /api/RequestAction/submit
        // استقبال الطلب الجديد من Flutter (مع JWT)
        // ─────────────────────────────────────────────────────────────────
        [HttpPost("submit")]
        [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
        public async Task<IActionResult> SubmitRequest([FromForm] SubmitRequestFormDto dto)
        {
            if (dto == null)
                return BadRequest(new { success = false, message = "بيانات الطلب غير صالحة" });

            // استخراج UniversityId من الـ JWT بدلاً من استقباله من العميل (لزيادة الأمان)
            var universityId = User.Claims.FirstOrDefault(c => c.Type == System.Security.Claims.ClaimTypes.NameIdentifier)?.Value 
                               ?? User.Claims.FirstOrDefault(c => c.Type == System.IdentityModel.Tokens.Jwt.JwtRegisteredClaimNames.Sub)?.Value;

            if (string.IsNullOrEmpty(universityId))
                return Unauthorized(new { success = false, message = "غير مصرح لك بتقديم هذا الطلب" });

            // البحث عن الطالب بواسطة الرقم الجامعي
            var student = await _studentRepository.GetByUniversityIdWithDetailsAsync(universityId);
            if (student == null)
                return NotFound(new { success = false, message = $"لا يوجد طالب بالرقم {universityId}" });

            Console.WriteLine("=== [SubmitRequest] طلب جديد وصل من Flutter ===");
            Console.WriteLine($"الطالب: {student.FullName} ({student.UniversityId})");
            Console.WriteLine($"نوع الطلب: {dto.RequestType}");
            Console.WriteLine($"البيانات الديناميكية: {dto.DynamicDataJson}");

            var newRequest = new StudentRequest
            {
                StudentId       = student.Id,
                RequestType     = dto.RequestType,
                Description     = dto.Description ?? "",
                CreatedAt       = DateTime.Now,
                Status          = University.Domain.Enums.RequestStatus.Pending,
                DynamicDataJson = dto.DynamicDataJson
            };

            // رفع المرفق إن وجد
            if (dto.Attachment != null)
            {
                var folder = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/uploads");
                if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);

                var fileName = Guid.NewGuid() + Path.GetExtension(dto.Attachment.FileName);
                var filePath = Path.Combine(folder, fileName);
                
                using (var stream = new FileStream(filePath, FileMode.Create))
                {
                    await dto.Attachment.CopyToAsync(stream);
                }
                newRequest.AttachmentUrl = "/uploads/" + fileName;
            }

            try
            {
                await _requestRepository.AddAsync(newRequest);
                Console.WriteLine($"=== [SubmitRequest] تم الحفظ — RequestId: {newRequest.Id} ===");

                // ─── إرسال إشعار تأكيد الاستلام للطالب (بشكل غير متزامن لسرعة الاستجابة) ───
                _ = Task.Run(async () => {
                    try 
                    {
                        await _notificationService.SendNotificationAsync(
                            student.Id,
                            "تم استلام طلبك 📥",
                            $"تم استلام طلبك ({newRequest.RequestType}) بنجاح. سيتم مراجعته خلال 3-5 أيام عمل.",
                            newRequest.Id
                        );
                    }
                    catch (Exception ex)
                    {
                        Console.WriteLine($"[Notification Error] {ex.Message}");
                    }
                });

                var officialText = GenerateOfficialText(newRequest, student);

                return Ok(new
                {
                    success = true,
                    message = "تم استلام طلبك بنجاح وسيتم مراجعته خلال 3-5 أيام عمل",
                    data = new
                    {
                        requestId      = newRequest.Id,
                        documentNumber = $"QR-{newRequest.Id:D6}",
                        issueDate      = DateTime.Now.ToString("yyyy/MM/dd"),
                        officialText   = officialText
                    }
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine($"=== [SubmitRequest ERROR] {ex.Message} ===");
                return StatusCode(500, new { success = false, message = "خطأ أثناء حفظ الطلب: " + ex.Message });
            }
        }


        // ─────────────────────────────────────────────────────────────────
        // GET /api/RequestAction/{id}/preview  (للموظف في الويب)
        // ─────────────────────────────────────────────────────────────────
        [HttpGet("{id}/preview")]
        public async Task<IActionResult> GetPreview(int id)
        {
            var pdfBytes = await _actionService.GetPreviewPdfAsync(id);
            if (pdfBytes == null || pdfBytes.Length == 0)
                return NotFound(new { success = false, message = "لا يمكن توليد معاينة لهذا الطلب" });

            return File(pdfBytes, "application/pdf", $"Preview_{id}.pdf");
        }

        [HttpPost("{id}/approve")]
        public async Task<IActionResult> Approve(int id, [FromBody] ActionDto dto)
        {
            var result = await _actionService.ApproveAsync(id, dto.ProcessedById, dto.AdminComment);
            if (!result.Success) return BadRequest(result);

            if (!string.IsNullOrEmpty(result.DocumentUrl))
            {
                var baseUrl = $"{Request.Scheme}://{Request.Host}{Request.PathBase}";
                result.DocumentUrl = baseUrl.TrimEnd('/') + "/" + result.DocumentUrl.TrimStart('/');
            }

            return Ok(result);
        }

        [HttpPost("{id}/reject")]
        public async Task<IActionResult> Reject(int id, [FromBody] ActionDto dto)
        {
            if (string.IsNullOrWhiteSpace(dto.AdminComment))
                return BadRequest(new { success = false, message = "يجب إدخال سبب الرفض" });

            var result = await _actionService.RejectAsync(id, dto.ProcessedById, dto.AdminComment);
            if (!result.Success) return BadRequest(result);
            return Ok(result);
        }



        // ─────────────────────────────────────────────────────────────────
        // Helper: توليد النص الرسمي المبدئي بناءً على النوع والبيانات
        // ─────────────────────────────────────────────────────────────────
        private string GenerateOfficialText(StudentRequest request, Student student)
        {
            try
            {
                var dynData = string.IsNullOrEmpty(request.DynamicDataJson) 
                                ? new JsonElement() 
                                : JsonSerializer.Deserialize<JsonElement>(request.DynamicDataJson);

                if (request.RequestType == "إيقاف قيد")
                {
                    var year = dynData.ValueKind == JsonValueKind.Object && dynData.TryGetProperty("academicYear", out var y) ? y.GetString() : "...";
                    var sem = dynData.ValueKind == JsonValueKind.Object && dynData.TryGetProperty("semester", out var s) ? s.GetString() : "...";
                    return $"بناءً على طلب الطالب المذكور أعلاه، تم الموافقة على إيقاف قيده للعام الدراسي ({year}) الفصل ({sem}).";
                }
                else if (request.RequestType == "إعادة قيد")
                {
                    var rYear = dynData.ValueKind == JsonValueKind.Object && dynData.TryGetProperty("returnYear", out var y) ? y.GetString() : "...";
                    var lSem = dynData.ValueKind == JsonValueKind.Object && dynData.TryGetProperty("lastSemester", out var s) ? s.GetString() : "...";
                    return $"نفيدكم علماً بأنه تقرر إعادة قيد الطالب لمواصلة دراسته ابتداءً من الفصل ({lSem}) للعام ({rYear}).";
                }
                else if (request.RequestType == "تغيير تخصص")
                {
                    var curr = dynData.ValueKind == JsonValueKind.Object && dynData.TryGetProperty("currentDepartment", out var c) ? c.GetString() : "...";
                    var target = dynData.ValueKind == JsonValueKind.Object && dynData.TryGetProperty("targetDepartment", out var t) ? t.GetString() : "...";
                    return $"بناءً على طلب الطالب، تم الموافقة على تغيير تخصصه الأكاديمي من قسم ({curr}) إلى قسم ({target}) بتاريخ {DateTime.Now:yyyy/MM/dd}.";
                }
                else if (request.RequestType == "كشف درجات")
                {
                    return $"نفيدكم بأن الطالب مقيد لدينا بصورة منتظمة، وقد مُنح هذا الكشف بناءً على طلبه. الغرض من الطلب: {request.Description}";
                }
                else if (request.RequestType == "إفادة")
                {
                    return $"نفيدكم بأن الطالب مقيد ومنتظم في مقاعد الدراسة بالجامعة حتى تاريخه. الغرض من الإفادة: {request.Description}";
                }
            }
            catch
            {
                // Ignore parse errors and fallback
            }

            return "نفيدكم بأن الطالب مقيد لدينا بصورة منتظمة في الجامعة.";
        }
    }

    // ─── DTOs ───────────────────────────────────────────────────────────

    public class ActionDto
    {
        public int ProcessedById { get; set; }
        public string? AdminComment { get; set; }
    }

    public class SubmitRequestFormDto
    {
        public string RequestType { get; set; } = string.Empty;
        public string? Description { get; set; }
        public string? DynamicDataJson { get; set; }
        public IFormFile? Attachment { get; set; }
    }
}