using University.Domain.Entities;
using University.Domain.Enums;

namespace University.Infrastructure.Interfaces
{
    public interface IStudentRequestRepository
    {
        Task<IEnumerable<StudentRequest>> GetAllAsync();
        Task<StudentRequest?> GetByIdAsync(int id);
        Task AddAsync(StudentRequest request);
        Task UpdateAsync(StudentRequest request);
        Task DeleteAsync(int id);

        Task UpdateStatusAsync(int id, RequestStatus status, string? adminComment);
        Task<IEnumerable<StudentRequest>> GetByUniversityIdAsync(string universityId);
    }
}
