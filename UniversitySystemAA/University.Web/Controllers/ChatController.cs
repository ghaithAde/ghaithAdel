using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using University.Infrastructure.Interfaces;

namespace University.Web.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    // ─── يقبل كلاً من JWT (Flutter) و Cookie (Web) ───
    [Authorize(AuthenticationSchemes =
        JwtBearerDefaults.AuthenticationScheme + "," +
        CookieAuthenticationDefaults.AuthenticationScheme)]
    public class ChatController : ControllerBase
    {
        private readonly IChatRepository _chatRepository;
        private readonly IStudentRepository _studentRepository;

        public ChatController(IChatRepository chatRepository, IStudentRepository studentRepository)
        {
            _chatRepository = chatRepository;
            _studentRepository = studentRepository;
        }

        // ─── GET /api/Chat/room/{roomName}/messages ───
        [HttpGet("room/{roomName}/messages")]
        public async Task<IActionResult> GetMessages(string roomName)
        {
            var messages = await _chatRepository.GetMessagesByRoomAsync(roomName);

            var result = messages.Select(m => new
            {
                id = m.Id,
                roomName = m.RoomName,
                senderId = m.SenderId,
                messageText = m.MessageText,
                isFromAdmin = m.IsFromAdmin,
                sentAt = m.SentAt.ToString("yyyy-MM-ddTHH:mm:ss")
            });

            return Ok(new { success = true, data = result });
        }

        // ─── GET /api/Chat/my-room ─── (للـ Flutter فقط)
        [HttpGet("my-room")]
        public IActionResult GetMyRoom()
        {
            var universityId =
                User.Claims.FirstOrDefault(c => c.Type == ClaimTypes.NameIdentifier)?.Value
                ?? User.Claims.FirstOrDefault(c =>
                    c.Type == System.IdentityModel.Tokens.Jwt.JwtRegisteredClaimNames.Sub)?.Value;

            if (string.IsNullOrEmpty(universityId)) return Unauthorized();

            return Ok(new { success = true, roomName = $"student_{universityId}" });
        }
    }
}
