using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using University.Infrastructure.Interfaces;
using University.Domain.Entities;

namespace University.Web.Pages
{
    public class ApproveRequestModel : PageModel
    {
        private readonly IStudentRequestRepository _repository;
        private readonly IRequestActionService _actionService;

        public ApproveRequestModel(
            IStudentRequestRepository repository,
            IRequestActionService actionService)
        {
            _repository    = repository;
            _actionService = actionService;
        }

        public StudentRequest RequestData { get; set; } = null!;

        public async Task<IActionResult> OnGetAsync(int id)
        {
            var req = await _repository.GetByIdAsync(id);
            if (req == null) return NotFound();
            RequestData = req;
            return Page();
        }

        public async Task<IActionResult> OnPostAsync(int id, string? adminComment)
        {
            // استخدام الخدمة الجديدة — تُولِّد PDF تلقائياً وتحفظ DocumentPath
            var employeeId = GetCurrentEmployeeId();
            var result = await _actionService.ApproveAsync(id, employeeId, adminComment);
            
            if (!result.Success)
            {
                ModelState.AddModelError("", result.Message);
                var req = await _repository.GetByIdAsync(id);
                if (req != null) RequestData = req;
                return Page();
            }
            
            return RedirectToPage("Index");
        }

        private int GetCurrentEmployeeId()
        {
            var claim = User.FindFirst("UserId")?.Value;
            return int.TryParse(claim, out var id) ? id : 0;
        }
    }
}
