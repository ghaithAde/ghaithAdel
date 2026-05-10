using Microsoft.EntityFrameworkCore;
using University.Application.DTOs;
using University.Domain.Entities;
using University.Domain.Enums;
using University.Infrastructure.Data;
using University.Infrastructure.Interfaces;

namespace University.Infrastructure.Services
{
    public class RequestActionService : IRequestActionService
    {
        private readonly IStudentRequestRepository _requestRepo;
        private readonly IStudentRepository _studentRepo;
        private readonly IDocumentGeneratorService _documentGenerator;
        private readonly INotificationService _notificationService;
        // 1. أضفنا الـ Context هنا
        private readonly ApplicationDbContext _context;

        public RequestActionService(
            IStudentRequestRepository requestRepo,
            IStudentRepository studentRepo,
            IDocumentGeneratorService documentGenerator,
            INotificationService notificationService,
            ApplicationDbContext context) // 2. حقن الـ Context في المشيد
        {
            _requestRepo = requestRepo;
            _studentRepo = studentRepo;
            _documentGenerator = documentGenerator;
            _notificationService = notificationService;
            _context = context;
        }

        public async Task<byte[]> GetPreviewPdfAsync(int requestId)
        {
            var request = await _requestRepo.GetByIdAsync(requestId);
            if (request == null) return null;

            var student = await _studentRepo.GetByIdWithDetailsAsync(request.StudentId);
            if (student == null) return null;

            return _documentGenerator.GenerateDocumentPreviewBytes(request, student);
        }

        public async Task<RequestActionResult> ApproveAsync(int requestId, int processedById, string adminComment)
        {
            // جلب الطلب باستخدام الـ Context لضمان الـ Tracking
            var request = await _context.StudentRequests.FindAsync(requestId);
            if (request == null)
                return RequestActionResult.Fail("الطلب غير موجود");

            // تأكد أن الموظف موجود لتجنب خطأ Foreign Key Conflict
            var employeeExists = await _context.Users.AnyAsync(u => u.Id == processedById);
            if (!employeeExists)
                return RequestActionResult.Fail("الموظف المسؤول غير موجود في النظام.");

            // تحديث البيانات
            request.Status = RequestStatus.Approved;
            request.ProcessedById = processedById;
            request.AdminComment = adminComment;
            request.UpdatedAt = DateTime.Now;

            // جلب بيانات الطالب مع البرنامج الدراسي
            var student = await _context.Students.Include(s => s.Program)
                                         .FirstOrDefaultAsync(s => s.Id == request.StudentId);

            // توليد الملف
            var docPath = await _documentGenerator.GenerateDocumentAsync(request, student);
            request.DocumentPath = docPath;

            try
            {
                await _context.SaveChangesAsync();

                // ─── إرسال إشعار للطالب ───
                await _notificationService.SendNotificationAsync(
                    request.StudentId,
                    "تم قبول طلبك ✅",
                    $"تمت الموافقة على طلبك ({request.RequestType}). يمكنك الآن تحميل الوثيقة الرسمية من التطبيق.",
                    request.Id,
                    docPath
                );

                // نستخدم Ok لأنها الميثود المتعارف عليها في كلاس النتيجة لديك
                return RequestActionResult.Ok("تم قبول الطلب وتوليد الوثيقة", request.Status.ToString(), docPath);
            }
            catch (Exception ex)
            {
                return RequestActionResult.Fail("فشل تحديث القاعدة: " + ex.Message);
            }
        }

        public async Task<RequestActionResult> RejectAsync(int requestId, int processedById, string adminComment)
        {
            var request = await _context.StudentRequests.FindAsync(requestId);
            if (request == null)
                return RequestActionResult.Fail("الطلب غير موجود");

            request.Status = RequestStatus.Rejected;
            request.AdminComment = adminComment;
            request.ProcessedById = processedById;
            request.UpdatedAt = DateTime.Now;

            await _context.SaveChangesAsync();

            // ─── إرسال إشعار للطالب ───
            await _notificationService.SendNotificationAsync(
                request.StudentId,
                "تم رفض طلبك ❌",
                $"نعتذر منك، تم رفض طلبك ({request.RequestType}). السبب: {adminComment}",
                request.Id
            );

            return RequestActionResult.Ok("تم رفض الطلب", nameof(RequestStatus.Rejected));
        }

    }
}