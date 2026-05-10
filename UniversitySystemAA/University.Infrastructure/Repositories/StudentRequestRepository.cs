using Microsoft.EntityFrameworkCore;
using University.Domain.Entities;
using University.Domain.Enums;
using University.Infrastructure.Data;
using University.Infrastructure.Interfaces;

namespace University.Infrastructure.Repositories
{
    public class StudentRequestRepository : IStudentRequestRepository
    {
        private readonly ApplicationDbContext _context;

        public StudentRequestRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<StudentRequest>> GetAllAsync()
        {
            return await _context.StudentRequests
                .Include(r => r.Student)
                .ToListAsync();
        }

        public async Task<StudentRequest?> GetByIdAsync(int id)
        {
            return await _context.StudentRequests
                .Include(r => r.Student)
                .FirstOrDefaultAsync(r => r.Id == id);
        }

        public async Task AddAsync(StudentRequest request)
        {
            await _context.StudentRequests.AddAsync(request);
            await _context.SaveChangesAsync();
        }

        public async Task UpdateAsync(StudentRequest request)
        {
            // أضف هذا السطر لضمان تحديث وقت التعديل تلقائياً
            request.UpdatedAt = DateTime.Now;

            // استخدام Update أفضل من تغيير الحالة يدوياً لتجنب مشاكل الـ Tracking
            _context.StudentRequests.Update(request);
            await _context.SaveChangesAsync();
        }

        public async Task UpdateStatusAsync(int id, RequestStatus status, string? adminComment)
        {
            var request = await _context.StudentRequests.FindAsync(id);
            if (request != null)
            {
                request.Status = status;
                request.AdminComment = adminComment;
                request.UpdatedAt = DateTime.Now;

                // ملاحظة: إذا كنت تستخدم هذه الدالة للقبول، فهي لن تحدث DocumentPath 
                // لذا يفضل دائماً استخدام UpdateAsync(request) من داخل الـ PageModel 
                // بعد تعبئة مسار الملف.

                await _context.SaveChangesAsync();
            }
        }


        public async Task DeleteAsync(int id)
        {
            var request = await GetByIdAsync(id);
            if (request != null)
            {
                _context.StudentRequests.Remove(request);
                await _context.SaveChangesAsync();
            }
        }

        public async Task<IEnumerable<StudentRequest>> GetByUniversityIdAsync(string universityId)
        {
            return await _context.StudentRequests
                .Include(r => r.Student)
                .Where(r => r.Student.UniversityId == universityId)
                .OrderByDescending(r => r.CreatedAt)
                .ToListAsync();
        }
    }
}