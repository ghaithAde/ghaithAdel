using Microsoft.AspNetCore.SignalR;
using System.Threading.Tasks;

namespace University.Web.Hubs
{
    public class NotificationHub : Hub
    {
        // Join a group specifically for a student so we can send notifications to a specific student
        public async Task JoinStudentGroup(string studentId)
        {
            await Groups.AddToGroupAsync(Context.ConnectionId, $"Student_{studentId}");
        }

        public async Task LeaveStudentGroup(string studentId)
        {
            await Groups.RemoveFromGroupAsync(Context.ConnectionId, $"Student_{studentId}");
        }
    }
}
