using Microsoft.EntityFrameworkCore;
using University.Domain.Entities;
using University.Infrastructure.Data;
using University.Infrastructure.Interfaces;

namespace University.Infrastructure.Repositories
{
    public class StudentRepository : IStudentRepository
    {
        private readonly ApplicationDbContext _context;

        public StudentRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<Student>> GetAllAsync()
        {
            return await _context.Students.ToListAsync();
        }

        public async Task<Student?> GetByIdAsync(int id)
        {
            return await _context.Students.FindAsync(id);
        }

        /// <summary>
        /// جلب الطالب مع كامل التسلسل الهرمي: Program → Department → College
        /// مطلوب لتوليد وثائق PDF الاحترافية
        /// </summary>
        public async Task<Student?> GetByIdWithDetailsAsync(int id)
        {
            return await _context.Students
                .Include(s => s.Program)
                    .ThenInclude(p => p.Department)
                        .ThenInclude(d => d.College)
                .FirstOrDefaultAsync(s => s.Id == id);
        }

        /// <summary>
        /// جلب الطالب بواسطة الرقم الجامعي مع بيانات القسم الكاملة
        /// مطلوب لنظام الطلبات الديناميكي (تغيير تخصص، بيانات الطالب)
        /// </summary>
        public async Task<Student?> GetByUniversityIdWithDetailsAsync(string universityId)
        {
            return await _context.Students
                .Include(s => s.Program)
                    .ThenInclude(p => p.Department)
                        .ThenInclude(d => d.College)
                .FirstOrDefaultAsync(s => s.UniversityId == universityId);
        }
    }
}