using University.Application.DTOs;
namespace University.Infrastructure.Interfaces
{
    public interface IRequestActionService
    {
        Task<RequestActionResult> ApproveAsync(int requestId, int processedById, string? adminComment);
        Task<RequestActionResult> RejectAsync(int requestId, int processedById, string adminComment);

        // أضف هذه الميثود للمعاينة
        Task<byte[]> GetPreviewPdfAsync(int requestId);
    }
}
