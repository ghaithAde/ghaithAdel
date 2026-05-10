using University.Domain.Common;

namespace University.Domain.Entities
{
    public class College : BaseEntity
    {
        public string Name { get; set; } = string.Empty;
        public string Code { get; set; } = string.Empty;

        // Navigation Properties
        public ICollection<Department> Departments { get; set; } = new List<Department>();
    }
}
