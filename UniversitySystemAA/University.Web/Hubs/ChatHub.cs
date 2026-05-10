using Microsoft.AspNetCore.SignalR;
using System.Security.Claims;
using University.Domain.Entities;
using University.Infrastructure.Interfaces;

namespace University.Web.Hubs
{
    // لا نضع [Authorize] هنا لأن الويب يستخدم Cookie auth والموبايل JWT
    // نتحقق من الهوية يدوياً داخل الدوال
    public class ChatHub : Hub
    {
        private readonly IChatRepository _chatRepository;
        private readonly INotificationService _notificationService;
        private readonly IStudentRepository _studentRepository;

        public ChatHub(
            IChatRepository chatRepository,
            INotificationService notificationService,
            IStudentRepository studentRepository)
        {
            _chatRepository = chatRepository;
            _notificationService = notificationService;
            _studentRepository = studentRepository;
        }

        // ─── الانضمام لغرفة الدردشة ───
        public async Task JoinRoom(string roomName)
        {
            await Groups.AddToGroupAsync(Context.ConnectionId, roomName);
            Console.WriteLine($"[ChatHub] {GetSenderName()} joined room: {roomName}");
        }

        // ─── مغادرة الغرفة ───
        public async Task LeaveRoom(string roomName)
        {
            await Groups.RemoveFromGroupAsync(Context.ConnectionId, roomName);
        }

        // ─── إرسال رسالة ───
        public async Task SendMessage(string roomName, string messageText)
        {
            if (string.IsNullOrWhiteSpace(messageText)) return;

            var senderId = GetSenderId();
            var senderName = GetSenderName();
            var isFromAdmin = IsAdmin();

            Console.WriteLine($"[ChatHub] SendMessage: room={roomName}, sender={senderName}, isAdmin={isFromAdmin}, text={messageText}");

            // 1. حفظ في قاعدة البيانات
            var message = new ChatMessage
            {
                RoomName = roomName,
                SenderId = string.IsNullOrEmpty(senderId) ? "unknown" : senderId,
                MessageText = messageText.Trim(),
                IsFromAdmin = isFromAdmin,
                SentAt = DateTime.Now
            };
            await _chatRepository.AddMessageAsync(message);

            // 2. بث الرسالة لكل من في الغرفة
            var payload = new
            {
                id = message.Id,
                roomName = roomName,
                senderId = message.SenderId,
                senderName = senderName,
                messageText = message.MessageText,
                isFromAdmin = isFromAdmin,
                sentAt = message.SentAt.ToString("yyyy-MM-ddTHH:mm:ss")
            };

            await Clients.Group(roomName).SendAsync("ReceiveMessage", payload);

            Console.WriteLine($"[ChatHub] Message broadcast done → room: {roomName}");

            // 3. إشعار Firebase إذا كان المرسل موظفاً
            if (isFromAdmin)
            {
                try
                {
                    var universityId = roomName.Replace("student_", "");
                    var student = await _studentRepository.GetByUniversityIdWithDetailsAsync(universityId);
                    if (student != null && !string.IsNullOrEmpty(student.FcmToken))
                    {
                        await _notificationService.SendNotificationAsync(
                            studentId: student.Id,
                            title: "رسالة جديدة من شؤون الطلاب 💬",
                            message: messageText.Length > 60 ? messageText[..60] + "..." : messageText
                        );
                    }
                }
                catch (Exception ex)
                {
                    Console.WriteLine($"[ChatHub] FCM error: {ex.Message}");
                }
            }
        }

        // ─── مؤشر الكتابة ───
        public async Task TypingIndicator(string roomName, bool isTyping)
        {
            var isFromAdmin = IsAdmin();
            await Clients.OthersInGroup(roomName)
                .SendAsync("TypingIndicator", isFromAdmin, isTyping);
        }

        public override async Task OnConnectedAsync()
        {
            Console.WriteLine($"[ChatHub] Connected: {GetSenderName()} | isAdmin={IsAdmin()} | connId={Context.ConnectionId}");
            await base.OnConnectedAsync();
        }

        public override async Task OnDisconnectedAsync(Exception? exception)
        {
            Console.WriteLine($"[ChatHub] Disconnected: {GetSenderName()}");
            await base.OnDisconnectedAsync(exception);
        }

        // ─── Helpers ───
        private string GetSenderId()
        {
            return Context.User?.FindFirst(ClaimTypes.NameIdentifier)?.Value
                ?? Context.User?.FindFirst("sub")?.Value
                ?? Context.User?.Identity?.Name
                ?? "unknown";
        }

        private string GetSenderName()
        {
            return Context.User?.FindFirst("fullName")?.Value
                ?? Context.User?.FindFirst(ClaimTypes.Name)?.Value
                ?? Context.User?.Identity?.Name
                ?? "مجهول";
        }

        private bool IsAdmin()
        {
            // إذا كان المستخدم مسجّلاً دخول عبر Cookie (Razor Pages) → هو موظف/إدارة
            if (Context.User?.Identity?.IsAuthenticated == true)
            {
                var role = Context.User.FindFirst(ClaimTypes.Role)?.Value;
                // إذا كانت لديه role معيّنة → إدارة
                if (role == "Admin" || role == "Employee") return true;
                // إذا لم يكن لديه role لكنه مصادَق عبر Cookie → الغالب هو موظف ويب
                // Flutter يرسل JWT، الويب يرسل Cookie
                var authType = Context.User.Identity?.AuthenticationType;
                if (authType == "Cookies") return true;
            }
            return false;
        }
    }
}