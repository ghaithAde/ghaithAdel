using System;
using System.Collections.Generic;
using System.Text;
using University.Domain.Common;
using University.Domain.Enums;

namespace University.Domain.Entities
{
    public class StudentRequest : BaseEntity
    {
        // العلاقات
        public int StudentId { get; set; }
        public Student Student { get; set; } = null!;

        public string RequestType { get; set; } = string.Empty; // (مثلاً: تأجيل ترم، إفادة، تغيير تخصص)
        public string Description { get; set; } = string.Empty;
        public string? AttachmentUrl { get; set; } // مسار الملف المرفق (PDF أو صورة)
        
        // حالة الطلب (Enum بدلاً من string)
        public RequestStatus Status { get; set; } = RequestStatus.Pending;
        
        public string? AdminComment { get; set; } // ملاحظات الموظف
        public string? DocumentPath { get; set; } // رابط ملف الوثيقة PDF المُنشأ تلقائياً

        public string? DynamicDataJson { get; set; }

        // معلومات المعالجة
        public int? ProcessedById { get; set; }
        public User? ProcessedBy { get; set; }
        public DateTime? UpdatedAt { get; set; }
    }
}


