using System.Collections.Generic;
using System.Threading.Tasks;
using University.Domain.Entities;

namespace University.Infrastructure.Interfaces
{
    public interface IChatRepository
    {
        Task AddMessageAsync(ChatMessage message);
        Task<IEnumerable<ChatMessage>> GetMessagesByRoomAsync(string roomName);
        Task<ChatMessage?> GetLastMessageByRoomAsync(string roomName);
    }
}