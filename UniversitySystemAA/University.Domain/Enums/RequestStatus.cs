namespace University.Domain.Enums
{
    public enum RequestStatus
    {
        Pending = 0,      // قيد الانتظار
        InProgress = 1,   // قيد المعالجة
        Approved = 3,     // تمت الموافقة
        Rejected = 4      // مرفوض
    }
}