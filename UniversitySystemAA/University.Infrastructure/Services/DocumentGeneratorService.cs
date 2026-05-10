using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using University.Infrastructure.Interfaces;
using University.Domain.Entities;
using University.Domain.Enums;
using System.IO;

namespace University.Infrastructure.Services
{
    public class DocumentGeneratorService : IDocumentGeneratorService
    {
        private readonly string _docsFolder;
        private const string SkyBlue = "#0ea5e9"; // اللون السماوي المفضل

        public DocumentGeneratorService(IWebHostEnvironmentWrapper hostingEnv)
        {
            _docsFolder = Path.Combine(hostingEnv.WebRootPath, "documents");
            if (!Directory.Exists(_docsFolder)) Directory.CreateDirectory(_docsFolder);
            QuestPDF.Settings.License = LicenseType.Community;
        }

        public byte[] GenerateDocumentPreviewBytes(StudentRequest request, Student student)
        {
            return GeneratePdfInternal(request, student).GeneratePdf();
        }

        public async Task<string> GenerateDocumentAsync(StudentRequest request, Student student)
        {
            var fileName = $"doc_{request.Id}_{DateTime.Now:yyyyMMddHHmmss}.pdf";
            var fullPath = Path.Combine(_docsFolder, fileName);
            var relativePath = $"/documents/{fileName}";

            GeneratePdfInternal(request, student).GeneratePdf(fullPath);
            return await Task.FromResult(relativePath);
        }

        // دالة موحدة لبناء التصميم
        private IDocument GeneratePdfInternal(StudentRequest request, Student student)
        {
            var docType = DetermineDocumentType(request.RequestType);

            return Document.Create(container =>
            {
                container.Page(page =>
                {
                    page.Size(PageSizes.A4);
                    page.Margin(40);
                    page.ContentFromRightToLeft();
                    page.DefaultTextStyle(x => x.FontFamily("Arial").FontSize(11));

                    page.Header().Element(header => ComposeHeader(header, docType));
                    page.Content().Element(content => ComposeContent(content, request, student, docType));
                    page.Footer().Element(ComposeFooter);
                });
            });
        }

        private static DocumentType DetermineDocumentType(string requestType)
        {
            if (string.IsNullOrEmpty(requestType)) return DocumentType.StudentCertificate;
            var t = requestType.ToLower();
            if (t.Contains("تخصص") || t.Contains("تحويل")) return DocumentType.MajorChange;
            if (t.Contains("إيقاف")) return DocumentType.StopEnrollment;
            if (t.Contains("إعادة") || t.Contains("فتح")) return DocumentType.ResumeEnrollment;
            if (t.Contains("تأجيل")) return DocumentType.EnrollmentCertificate;
            return DocumentType.StudentCertificate;
        }

        private static void ComposeHeader(IContainer container, DocumentType docType)
        {
            container.Column(col =>
            {
                col.Item().Row(row =>
                {
                    row.RelativeItem().AlignRight().Column(c =>
                    {
                        c.Item().Text("الجامعة الإماراتية الدولية").Bold().FontSize(22).FontColor(SkyBlue);
                        c.Item().Text("عمادة شؤون الطلاب").FontSize(13).FontColor(Colors.Grey.Darken2);
                        c.Item().Text("نظام الخدمات الإلكترونية").FontSize(10).FontColor(Colors.Grey.Medium);
                    });

                    // تأكد من وجود الصورة في wwwroot/images/university_logo.jpeg
                    row.ConstantItem(80).Image("wwwroot/images/university_logo.jpeg");
                });

                col.Item().PaddingTop(8).LineHorizontal(2).LineColor(SkyBlue);
                col.Item().PaddingTop(6).AlignCenter().Text(GetDocumentTitle(docType))
                    .Bold().FontSize(16).FontColor(SkyBlue);
            });
        }

        private static void ComposeContent(IContainer container, StudentRequest request, Student student, DocumentType docType)
        {
            container.PaddingVertical(20).Column(col =>
            {
                col.Item().PaddingBottom(16).Row(row =>
                {
                    row.RelativeItem().AlignRight().Text(t => { t.Span("رقم المرجع: ").Bold(); t.Span($"QR-{request.Id:D6}"); });
                    row.RelativeItem().AlignLeft().Text(t => { t.Span("تاريخ الإصدار: ").Bold(); t.Span(DateTime.Now.ToString("yyyy/MM/dd")); });
                });

                col.Item().Border(1).BorderColor(Colors.Grey.Lighten2).Padding(15).Column(inner =>
                {
                    inner.Item().PaddingBottom(10).Text(text => {
                        text.Span("يفيد قسم شؤون الطلاب بأن الطالب/ة: ").FontSize(13);
                        text.Span(student.FullName).Bold().FontSize(14).FontColor(SkyBlue);
                    });

                    // تغيير النص بناءً على النوع
                    inner.Item().Text(text => {
                        text.DefaultTextStyle(x => x.FontSize(13));
                        switch (docType)
                        {
                            case DocumentType.MajorChange:
                                text.Span("قد تم اعتماد طلبه لتغيير التخصص الأكاديمي بناءً على معايير التحويل المعمول بها بالجامعة.");
                                break;
                            case DocumentType.StopEnrollment:
                                text.Span("قد صدرت له الموافقة الرسمية على إيقاف قيده الدراسي.");
                                break;
                            case DocumentType.ResumeEnrollment:
                                text.Span("قد تقرر إعادة قيده لمواصلة دراسته الأكاديمية.");
                                break;
                            case DocumentType.EnrollmentCertificate:
                                text.Span("قد صدرت له الموافقة الرسمية على تأجيل الدراسة للفصل الدراسي الحالي.");
                                break;
                            default:
                                text.Span("هو أحد الطلاب المقيدين والمنتظمين في مقاعد الدراسة بالجامعة حتى تاريخه.");
                                break;
                        }
                    });
                });

                // جدول البيانات الأكاديمية والديناميكية
                col.Item().PaddingTop(20).Table(table =>
                {
                    table.ColumnsDefinition(c => { c.RelativeColumn(3); c.RelativeColumn(1); });

                    AddTableRow(table, "الرقم الجامعي", student.UniversityId);
                    AddTableRow(table, "الكلية", student.Program?.Department?.College?.Name ?? "العلوم والهندسة");
                    AddTableRow(table, "التخصص", student.Program?.Department?.Name ?? "تقنية المعلومات");
                    
                    if (!string.IsNullOrWhiteSpace(request.Description))
                    {
                        AddTableRow(table, "سبب الطلب", request.Description);
                    }

                    // إدراج أي بيانات إضافية تم إرسالها (Dynamic Data)
                    if (!string.IsNullOrEmpty(request.DynamicDataJson))
                    {
                        try
                        {
                            var dynData = System.Text.Json.JsonSerializer.Deserialize<System.Text.Json.JsonElement>(request.DynamicDataJson);
                            if (dynData.ValueKind == System.Text.Json.JsonValueKind.Object)
                            {
                                foreach (var prop in dynData.EnumerateObject())
                                {
                                    AddTableRow(table, TranslateDynamicKey(prop.Name), prop.Value.ToString());
                                }
                            }
                        }
                        catch { /* Ignore parsing errors */ }
                    }
                });
            });
        }

        private static void AddTableRow(TableDescriptor table, string label, string value)
        {
            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten3).Background(Colors.Grey.Lighten5).Padding(8).Text(label).Bold().FontSize(10);
            table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten3).Padding(8).Text(value);
        }

        private static void ComposeFooter(IContainer container)
        {
            container.Column(col => {
                col.Item().PaddingTop(20).LineHorizontal(1).LineColor(Colors.Grey.Lighten2);
                col.Item().AlignCenter().Text(t => {
                    t.Span("هذه الوثيقة صادرة إلكترونياً ولا تحتاج إلى توقيع. للتحقق من صحة البيانات يرجى مسح رمز الاستجابة السريع.");
                    t.DefaultTextStyle(x => x.FontSize(8).FontColor(Colors.Grey.Medium));
                });
            });
        }

        private static string GetDocumentTitle(DocumentType docType) => docType switch
        {
            DocumentType.EnrollmentCertificate => "إشعار تأجيل دراسي",
            DocumentType.StopEnrollment => "قرار إيقاف قيد",
            DocumentType.ResumeEnrollment => "قرار إعادة قيد",
            DocumentType.MajorChange => "قرار اعتماد تغيير تخصص",
            _ => "إفادة قيد طالب"
        };

        private static string TranslateDynamicKey(string key) => key switch
        {
            "academicYear" => "العام الجامعي للإيقاف",
            "semester" => "الفصل الدراسي للإيقاف",
            "returnYear" => "سنة العودة المحددة",
            "lastSemester" => "آخر فصل تمت دراسته",
            "currentDepartment" => "التخصص الحالي",
            "targetDepartment" => "التخصص المراد الانتقال إليه",
            "level" => "المستوى الدراسي",
            "action" => "الإجراء المطلوب",
            _ => key
        };

        private enum DocumentType { EnrollmentCertificate, StudentCertificate, MajorChange, StopEnrollment, ResumeEnrollment }
    }
}