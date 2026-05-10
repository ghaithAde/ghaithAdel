using University.Domain.Entities;

namespace University.Infrastructure.Interfaces
{
    public interface IDocumentGeneratorService
    {
        // هاتان الدالتان فقط هما ما نحتاجهما
        Task<string> GenerateDocumentAsync(StudentRequest request, Student student);
        byte[] GenerateDocumentPreviewBytes(StudentRequest request, Student student);
    }
}