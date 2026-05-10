using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using University.Infrastructure.Interfaces;

namespace University.Web.Pages
{
    public class AttachmentViewerModel : PageModel
    {
        private readonly IStudentRequestRepository _repository;

        public AttachmentViewerModel(IStudentRequestRepository repository)
        {
            _repository = repository;
        }

        public string AttachmentUrl { get; set; }
        public int RequestId { get; set; }

        public async Task<IActionResult> OnGetAsync(int id)
        {
            var req = await _repository.GetByIdAsync(id);
            if (req == null) return NotFound();

            AttachmentUrl = req.AttachmentUrl;
            RequestId = req.Id;
            return Page();
        }
    }
}
