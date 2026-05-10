using University.Domain.Common;

namespace University.Domain.Entities
{
    public class User : BaseEntity
    {

        public string Username { get; set; }
        public string PasswordHash { get; set; }
        public string FullName { get; set; }
        public string? Email { get; set; }
        public string Role { get; set; } // Admin, Employee

        public string? JobTitle { get; set; }     // المسمى الوظيفي: مدير القسم
        public string? Department { get; set; }   // القسم: شؤون الطلاب
        public string? EmployeeId { get; set; }   // رقم الموظف: EMP001
        public string? ProfilePicturePath { get; set; }

        public virtual ICollection<StudentRequest> ProcessedRequests { get; set; } = new List<StudentRequest>();


    }
}
