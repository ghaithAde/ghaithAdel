using System;
using University.Domain.Common;

namespace University.Domain.Entities
{
    public class ChatMessage : BaseEntity
    {
        public required string RoomName { get; set; } // اسم الغرفة (student_{universityId})
        public int? RequestId { get; set; }  // اختياري
        public required string SenderId { get; set; }
        public required string MessageText { get; set; }
        public bool IsFromAdmin { get; set; }
        public DateTime SentAt { get; set; } = DateTime.Now;
    }
}
