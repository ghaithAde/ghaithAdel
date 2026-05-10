using University.Domain.Common;

namespace University.Domain.Entities
{
    public class Department : BaseEntity
    {
        public string Name { get; set; } = string.Empty;
        
        public int CollegeId { get; set; }
        
        // Navigation Properties
        public College College { get; set; } = null!;
        public ICollection<Program> Programs { get; set; } = new List<Program>();
    }
}
