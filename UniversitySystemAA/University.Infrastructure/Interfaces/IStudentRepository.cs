using University.Domain.Entities;

namespace University.Infrastructure.Interfaces
{
    public interface IStudentRepository
    {
        Task<IEnumerable<Student>> GetAllAsync();
        Task<Student?> GetByIdAsync(int id);

        /// <summary>
        /// جلب الطالب مع كامل بيانات البرنامج والقسم والكلية (مطلوب لتوليد الوثائق)
        /// </summary>
        Task<Student?> GetByIdWithDetailsAsync(int id);

        /// <summary>
        /// جلب الطالب بواسطة الرقم الجامعي مع كامل بيانات القسم (مطلوب لنظام الطلبات الديناميكي)
        /// </summary>
        Task<Student?> GetByUniversityIdWithDetailsAsync(string universityId);
    }
}