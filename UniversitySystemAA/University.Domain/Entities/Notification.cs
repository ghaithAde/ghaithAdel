using System;
using University.Domain.Common;

namespace University.Domain.Entities
{
    public class Notification : BaseEntity
    {
        public int StudentId { get; set; }
        public Student Student { get; set; } = null!;

        public string Title { get; set; } = string.Empty;
        public string Message { get; set; } = string.Empty;
        public bool IsRead { get; set; } = false;
        
        // معلومات الطلب المرتبط
        public int? RequestId { get; set; }
        public StudentRequest? Request { get; set; }

        public string? AttachmentUrl { get; set; } // رابط الوثيقة في حال القبول
    }
}
