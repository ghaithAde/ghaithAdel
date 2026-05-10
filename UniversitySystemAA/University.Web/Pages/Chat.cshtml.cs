using Microsoft.AspNetCore.Mvc.RazorPages;
using University.Domain.Entities;
using University.Infrastructure.Interfaces;

namespace University.Web.Pages
{
    public class ChatModel : PageModel
    {
        private readonly IStudentRepository _studentRepository;
        public IEnumerable<Student> Students { get; set; } = new List<Student>();

        public ChatModel(IStudentRepository studentRepository)
        {
            _studentRepository = studentRepository;
        }

        public async Task OnGetAsync()
        {
            // جلب قائمة الطلاب لعرضهم في الشريط الجانبي
            Students = await _studentRepository.GetAllAsync();
        }
    }
}
