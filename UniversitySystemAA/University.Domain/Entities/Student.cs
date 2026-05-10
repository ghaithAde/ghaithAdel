using University.Domain.Common;

namespace University.Domain.Entities
{
    public class Student : BaseEntity
    {
        public string UniversityId { get; set; } = string.Empty;
        public string FullName { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string Phone { get; set; } = string.Empty;
        public decimal GPA { get; set; } // المعدل التراكمي
        
        public int ProgramId { get; set; }

        public string? PasswordHash { get; set; }
        public string? FcmToken { get; set; }

        // Navigation Properties
        public Program Program { get; set; } = null!;
        public ICollection<StudentRequest> Requests { get; set; } = new List<StudentRequest>();
    }
}
