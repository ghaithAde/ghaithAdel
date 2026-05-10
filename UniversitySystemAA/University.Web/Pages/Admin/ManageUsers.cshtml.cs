using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using University.Domain.Entities;
using University.Infrastructure.Interfaces;

namespace University.Web.Pages.Admin
{
    [Authorize(Roles = "Admin")]
    public class ManageUsersModel : PageModel
    {
        private readonly IUserRepository _userRepo;
        public ManageUsersModel(IUserRepository userRepo) => _userRepo = userRepo;

        public List<User> UsersList { get; set; }

        public async Task OnGetAsync()
        {
            UsersList = await _userRepo.GetAllUsersAsync();
        }

        public async Task<IActionResult> OnPostDeleteAsync(int id)
        {
            await _userRepo.DeleteAsync(id);
            return RedirectToPage();
        }
    }
}
