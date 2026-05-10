using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using System.Threading.Tasks;
using University.Infrastructure.Interfaces;

namespace University.Web.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
    public class NotificationsController : ControllerBase
    {
        private readonly INotificationService _notificationService;
        private readonly IStudentRepository _studentRepository;

        public NotificationsController(INotificationService notificationService, IStudentRepository studentRepository)
        {
            _notificationService = notificationService;
            _studentRepository = studentRepository;
        }

        [HttpGet]
        public async Task<IActionResult> GetNotifications()
        {
            var universityId = User.Claims.FirstOrDefault(c => c.Type == ClaimTypes.NameIdentifier)?.Value 
                               ?? User.Claims.FirstOrDefault(c => c.Type == System.IdentityModel.Tokens.Jwt.JwtRegisteredClaimNames.Sub)?.Value;

            if (string.IsNullOrEmpty(universityId)) return Unauthorized();

            var student = await _studentRepository.GetByUniversityIdWithDetailsAsync(universityId);
            if (student == null) return NotFound();

            var notifications = await _notificationService.GetStudentNotificationsAsync(student.Id);
            
            return Ok(new { success = true, data = notifications });
        }

        [HttpPost("{id}/read")]
        public async Task<IActionResult> MarkAsRead(int id)
        {
            await _notificationService.MarkAsReadAsync(id);
            return Ok(new { success = true });
        }

        // مسار جديد لاختبار إرسال الإشعارات
        [HttpPost("test-push")]
        public async Task<IActionResult> TestPush()
        {
            var universityId = User.Claims.FirstOrDefault(c => c.Type == ClaimTypes.NameIdentifier)?.Value 
                               ?? User.Claims.FirstOrDefault(c => c.Type == System.IdentityModel.Tokens.Jwt.JwtRegisteredClaimNames.Sub)?.Value;

            if (string.IsNullOrEmpty(universityId)) return Unauthorized();

            var student = await _studentRepository.GetByUniversityIdWithDetailsAsync(universityId);
            if (student == null) return NotFound();

            // إرسال إشعار تجريبي للطالب نفسه
            await _notificationService.SendNotificationAsync(
                student.Id,
                "إشعار تجريبي 🚀",
                "هذا إشعار تجريبي للتأكد من أن نظام Firebase يعمل بنجاح."
            );

            return Ok(new { success = true, message = "تم إرسال إشعار تجريبي" });
        }
    }
}
