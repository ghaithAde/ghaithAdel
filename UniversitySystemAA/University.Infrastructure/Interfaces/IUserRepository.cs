using System;
using System.Collections.Generic;
using System.Text;
using University.Domain.Entities;

namespace University.Infrastructure.Interfaces
{

    public interface IUserRepository
    {
        Task<User?> LoginAsync(string username, string password);
        Task<User?> GetByUsernameAsync(string username);
        Task UpdateAsync(User user);

        Task AddAsync(User user);

        Task<List<User>> GetAllUsersAsync();
        Task DeleteAsync(int id);
        Task<User?> GetByIdAsync(int id);
    }
}
