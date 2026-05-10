using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using University.Domain.Entities;
using University.Domain.Enums;
using University.Infrastructure.Interfaces;
using University.Web.Controllers;

namespace University.Web.Pages
{
    public class RequestsModel : PageModel
    {
        private readonly IStudentRequestRepository _repository;
        public IEnumerable<StudentRequest> Requests { get; set; } = new List<StudentRequest>();

        [BindProperty]
        public RequestUploadDto NewRequest { get; set; }

        public RequestsModel(IStudentRequestRepository repository)
        {
            _repository = repository;
        }

        public async Task OnGetAsync()
        {
            Requests = (await _repository.GetAllAsync()).OrderByDescending(r => r.CreatedAt);
        }

        public async Task<IActionResult> OnPostAsync()
        {
            if (!ModelState.IsValid)
            {
                Requests = (await _repository.GetAllAsync()).OrderByDescending(r => r.CreatedAt);
                return Page();
            }

            var studentRequest = new StudentRequest
            {
                StudentId = NewRequest.StudentId,
                RequestType = NewRequest.RequestType,
                Description = NewRequest.Description,
                Status = RequestStatus.Pending
            };

            if (NewRequest.File != null)
            {
                var uploadsFolder = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "uploads");
                if (!Directory.Exists(uploadsFolder)) Directory.CreateDirectory(uploadsFolder);

                var uniqueFileName = Guid.NewGuid().ToString() + Path.GetExtension(NewRequest.File.FileName);
                var filePath = Path.Combine(uploadsFolder, uniqueFileName);

                using (var stream = new FileStream(filePath, FileMode.Create))
                {
                    await NewRequest.File.CopyToAsync(stream);
                }

                studentRequest.AttachmentUrl = "/uploads/" + uniqueFileName;
            }

            await _repository.AddAsync(studentRequest);
            return RedirectToPage();
        }
    }
}
