using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using University.Domain.Entities;
using University.Infrastructure.Data;
using University.Infrastructure.Interfaces;
using FirebaseAdmin.Messaging;
using Notification = University.Domain.Entities.Notification;

namespace University.Infrastructure.Services
{
    public class NotificationService : INotificationService
    {
        private readonly ApplicationDbContext _context;

        public NotificationService(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task SendNotificationAsync(int studentId, string title, string message, int? requestId = null, string? attachmentUrl = null)
        {
            // 1. إنشاء وحفظ الإشعار في قاعدة البيانات
            var notification = new Notification
            {
                StudentId = studentId,
                Title = title,
                Message = message,
                RequestId = requestId,
                AttachmentUrl = attachmentUrl,
                CreatedAt = DateTime.Now
            };

            _context.Notifications.Add(notification);
            await _context.SaveChangesAsync();

            // 2. محاولة إرسال إشعار FCM الحقيقي للطالب
            try
            {
                var student = await _context.Students.FindAsync(studentId);
                if (student != null && !string.IsNullOrEmpty(student.FcmToken))
                {
                    var messagePayload = new Message()
                    {
                        Token = student.FcmToken,
                        Notification = new FirebaseAdmin.Messaging.Notification()
                        {
                            Title = title,
                            Body = message
                        },
                        Data = new Dictionary<string, string>()
                        {
                            { "requestId", requestId?.ToString() ?? "" },
                            { "attachmentUrl", attachmentUrl ?? "" }
                        }
                    };

                    string response = await FirebaseMessaging.DefaultInstance.SendAsync(messagePayload);
                    Console.WriteLine($"Successfully sent FCM message: {response}");
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error sending FCM message: {ex.Message}");
            }
        }

        public async Task<List<Notification>> GetStudentNotificationsAsync(int studentId)
        {
            return await _context.Notifications
                .Where(n => n.StudentId == studentId)
                .OrderByDescending(n => n.CreatedAt)
                .ToListAsync();
        }

        public async Task MarkAsReadAsync(int notificationId)
        {
            var notification = await _context.Notifications.FindAsync(notificationId);
            if (notification != null)
            {
                notification.IsRead = true;
                await _context.SaveChangesAsync();
            }
        }
    }
}
