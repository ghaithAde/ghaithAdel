using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Text;
using University.Domain.Entities;
using University.Infrastructure.Data;
using University.Infrastructure.Interfaces;

namespace University.Infrastructure.Repositories
{
    public class UserRepository : IUserRepository
    {
        private readonly ApplicationDbContext _context;
        public UserRepository(ApplicationDbContext context) => _context = context;

        public async Task<User?> LoginAsync(string username, string password)
        {
            return await _context.Users
                .FirstOrDefaultAsync(u => u.Username == username && u.PasswordHash == password);
        }

        public async Task<User?> GetByUsernameAsync(string username)
        {
            return await _context.Users.FirstOrDefaultAsync(u => u.Username == username);
        }

        public async Task UpdateAsync(User user)
        {
            _context.Users.Update(user);
            await _context.SaveChangesAsync();
        }

        public async Task AddAsync(User user)
        {
            // 1. جلب آخر مستخدم مسجل للحصول على أكبر رقم ID
            var lastUser = await _context.Users
                .OrderByDescending(u => u.Id) // الترتيب حسب الـ Primary Key
                .FirstOrDefaultAsync();

            int nextNumber = 1;

            if (lastUser != null && !string.IsNullOrEmpty(lastUser.EmployeeId))
            {
                // 2. محاولة استخراج الرقم من نص مثل "EMP005"
                // نقوم بإزالة كلمة EMP وتحويل ما بقى إلى رقم
                string numericPart = lastUser.EmployeeId.Replace("EMP", "");
                if (int.TryParse(numericPart, out int lastNumber))
                {
                    nextNumber = lastNumber + 1;
                }
            }

            // 3. تنسيق الرقم الجديد: EMP متبوعة برقم من 3 خانات
            // الرمز D3 يعني (001, 002, ...)
            user.EmployeeId = $"EMP{nextNumber:D3}";

            // 4. الحفظ في القاعدة
            await _context.Users.AddAsync(user);
            await _context.SaveChangesAsync();
        }

        public async Task<List<User>> GetAllUsersAsync() => await _context.Users.ToListAsync();

        public async Task<User?> GetByIdAsync(int id) => await _context.Users.FindAsync(id);

        public async Task DeleteAsync(int id)
        {
            var user = await _context.Users.FindAsync(id);
            if (user != null)
            {
                _context.Users.Remove(user);
                await _context.SaveChangesAsync();
            }
        }
    }
}
