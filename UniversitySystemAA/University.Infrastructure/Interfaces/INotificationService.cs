using System.Threading.Tasks;
using University.Domain.Entities;
using System.Collections.Generic;

namespace University.Infrastructure.Interfaces
{
    public interface INotificationService
    {
        Task SendNotificationAsync(int studentId, string title, string message, int? requestId = null, string? attachmentUrl = null);
        Task<List<Notification>> GetStudentNotificationsAsync(int studentId);
        Task MarkAsReadAsync(int notificationId);
    }
}
