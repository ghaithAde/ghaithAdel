using System;
using System.Collections.Generic;
using System.Text;

namespace University.Domain.Common
{
    public class BaseEntity
    {
        public int Id { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.Now; // إضافة اختيارية مفيدة جداً لطلبات الطلاب
    }


}
