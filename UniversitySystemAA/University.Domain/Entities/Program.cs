using University.Domain.Common;

namespace University.Domain.Entities
{
    public class Program : BaseEntity
    {
        public string Name { get; set; } = string.Empty;
        public string Degree { get; set; } = string.Empty; // e.g., Bachelor, Master, Diploma
        
        public int DepartmentId { get; set; }

        // Navigation Properties
        public Department Department { get; set; } = null!;
        public ICollection<Student> Students { get; set; } = new List<Student>();
    }
}
