namespace University.Application.DTOs
{
    /// <summary>
    /// نتيجة موحدة لجميع عمليات إجراءات الطلبات - يقرأها تطبيق Flutter
    /// </summary>
    public class RequestActionResult
    {
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;
        public string? NewStatus { get; set; }
        public string? DocumentUrl { get; set; }

        public static RequestActionResult Ok(string message, string newStatus, string? documentUrl = null)
        {
            return new RequestActionResult
            {
                Success = true,
                Message = message,
                NewStatus = newStatus,
                DocumentUrl = documentUrl
            };
        }

        public static RequestActionResult Fail(string message)
        {
            return new RequestActionResult
            {
                Success = false,
                Message = message
            };
        }
    }
}
