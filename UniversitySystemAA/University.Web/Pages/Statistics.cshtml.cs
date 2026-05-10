//using Microsoft.AspNetCore.Mvc.RazorPages;
//using System.Globalization;
//using University.Infrastructure.Interfaces;

//namespace University.Web.Pages
//{
//    public class StatisticsModel : PageModel
//    {
//        private readonly IStudentRequestRepository _repository;

//        // Cards Data
//        public int TotalCount { get; set; }
//        public int PendingCount { get; set; }
//        public int ApprovedCount { get; set; }
//        public int RejectedCount { get; set; }
//        public int IncompleteCount { get; set; }
//        public double DailyCompletionRate { get; set; }

//        // Chart Data
//        public Dictionary<string, int> TypeCounts { get; set; } = new();
//        public Dictionary<string, int> DailyRequests { get; set; } = new();
//        public Dictionary<string, int> MonthlyRequests { get; set; } = new();

//        public StatisticsModel(IStudentRequestRepository repository)
//        {
//            _repository = repository;
//        }

//        public async Task OnGetAsync()
//        {
//            var allRequestsList = await _repository.GetAllAsync();
//            var allRequests = allRequestsList.ToList();

//            TotalCount = allRequests.Count;
//            PendingCount = allRequests.Count(r => r.Status == "قيد الانتظار" || r.Status == "Pending");
//            ApprovedCount = allRequests.Count(r => r.Status == "مقبول" || r.Status == "Approved" || r.Status == "مكتمل");
//            RejectedCount = allRequests.Count(r => r.Status == "مرفوض" || r.Status == "Rejected");
//            IncompleteCount = allRequests.Count(r => r.Status == "غير مكتمل" || r.Status == "Incomplete");

//            // Daily Completion Rate
//            var todayRequests = allRequests.Where(r => r.CreatedAt.Date == DateTime.Today).ToList();
//            var completedToday = todayRequests.Count(r => r.Status == "مقبول" || r.Status == "Approved" || r.Status == "مكتمل");
//            DailyCompletionRate = todayRequests.Count > 0 ? Math.Round(((double)completedToday / todayRequests.Count) * 100, 1) : 0;

//            // Requests by Type
//            TypeCounts = allRequests
//                .GroupBy(r => string.IsNullOrEmpty(r.RequestType) ? "أخرى" : r.RequestType)
//                .ToDictionary(g => g.Key, g => g.Count());

//            // Daily Requests for Current Month (Line Chart)
//            DailyRequests = allRequests
//                .Where(r => r.CreatedAt.Month == DateTime.Now.Month && r.CreatedAt.Year == DateTime.Now.Year)
//                .GroupBy(r => r.CreatedAt.Date)
//                .OrderBy(g => g.Key)
//                .ToDictionary(g => g.Key.ToString("dd MMM", new CultureInfo("ar-SA")), g => g.Count());

//            // Monthly Requests for Current Year (Bar Chart)
//            MonthlyRequests = allRequests
//                .Where(r => r.CreatedAt.Year == DateTime.Now.Year)
//                .GroupBy(r => r.CreatedAt.Month)
//                .OrderBy(g => g.Key)
//                .ToDictionary(g => CultureInfo.GetCultureInfo("ar-SA").DateTimeFormat.GetMonthName(g.Key), g => g.Count());

//            // Handle edge case if dictionaries are empty, to prevent chart.js errors
//            if (!DailyRequests.Any()) {
//                DailyRequests.Add(DateTime.Today.ToString("dd MMM", new CultureInfo("ar-SA")), 0);
//            }
//            if (!MonthlyRequests.Any()) {
//                MonthlyRequests.Add(CultureInfo.GetCultureInfo("ar-SA").DateTimeFormat.GetMonthName(DateTime.Now.Month), 0);
//            }
//        }
//    }
//}

using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using University.Domain.Enums;
using University.Infrastructure.Data;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace University.Web.Pages
{
    public class StatisticsModel : PageModel
    {
        private readonly ApplicationDbContext _context;

        public StatisticsModel(ApplicationDbContext context)
        {
            _context = context;
        }

        // إحصائيات عامة
        public int TotalRequests { get; set; }
        public int PendingRequests { get; set; }
        public int CompletedRequests { get; set; }

        // بيانات الرسم البياني
        public List<int> DailyCounts { get; set; } = new();
        public List<string> DailyLabels { get; set; } = new();

        public async Task OnGetAsync()
        {
            // 1. الأرقام الرئيسية
            TotalRequests     = await _context.StudentRequests.CountAsync();
            PendingRequests   = await _context.StudentRequests.CountAsync(r => r.Status == RequestStatus.Pending);
            CompletedRequests = await _context.StudentRequests.CountAsync(r => r.Status == RequestStatus.Approved);

            // 2. إحصائيات آخر 7 أيام
            var last7Days = Enumerable.Range(0, 7)
                .Select(i => DateTime.Today.AddDays(-i))
                .OrderBy(d => d)
                .ToList();

            var dailyData = await _context.StudentRequests
                .Where(r => r.CreatedAt >= DateTime.Today.AddDays(-7))
                .GroupBy(r => r.CreatedAt.Date)
                .Select(g => new { Date = g.Key, Count = g.Count() })
                .ToListAsync();

            foreach (var day in last7Days)
            {
                DailyLabels.Add(day.ToString("dd/MM"));
                DailyCounts.Add(dailyData.FirstOrDefault(d => d.Date == day.Date)?.Count ?? 0);
            }
        }
    }
}