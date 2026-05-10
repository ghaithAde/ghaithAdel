using System;
using System.Collections.Generic;
using System.Text;
using University.Domain.Entities;
using University.Domain.Enums;
using Microsoft.EntityFrameworkCore;

namespace University.Infrastructure.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options) : base(options)
        {
        }

        // DbSets (الجداول)
        public DbSet<College> Colleges { get; set; }
        public DbSet<Department> Departments { get; set; }
        public DbSet<Program> Programs { get; set; }
        public DbSet<Student> Students { get; set; }
        public DbSet<User> Users { get; set; }
        public DbSet<StudentRequest> StudentRequests { get; set; }
        public DbSet<ChatMessage> ChatMessages { get; set; }
        public DbSet<Notification> Notifications { get; set; }
        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Fluent API Configurations

            // علاقة الكلية مع الأقسام
            modelBuilder.Entity<College>()
                .HasMany(c => c.Departments)
                .WithOne(d => d.College)
                .HasForeignKey(d => d.CollegeId)
                .OnDelete(DeleteBehavior.Restrict);

            // علاقة القسم مع البرامج
            modelBuilder.Entity<Department>()
                .HasMany(d => d.Programs)
                .WithOne(p => p.Department)
                .HasForeignKey(p => p.DepartmentId)
                .OnDelete(DeleteBehavior.Restrict);

            // علاقة البرنامج مع الطلاب
            modelBuilder.Entity<Program>()
                .HasMany(p => p.Students)
                .WithOne(s => s.Program)
                .HasForeignKey(s => s.ProgramId)
                .OnDelete(DeleteBehavior.Restrict);

            // إعدادات الطالب (الرقم الجامعي فريد)
            modelBuilder.Entity<Student>()
                .HasIndex(s => s.UniversityId)
                .IsUnique();
            
            modelBuilder.Entity<Student>()
                .Property(s => s.GPA)
                .HasColumnType("decimal(4,2)");

            // علاقة الطالب مع الطلبات
            modelBuilder.Entity<Student>()
                .HasMany(s => s.Requests)
                .WithOne(r => r.Student)
                .HasForeignKey(r => r.StudentId)
                .OnDelete(DeleteBehavior.Cascade); // إذا تم حذف الطالب يتم حذف طلباته

            modelBuilder.Entity<StudentRequest>()
                .HasOne(r => r.ProcessedBy)
                .WithMany(u => u.ProcessedRequests)
                .HasForeignKey(r => r.ProcessedById)
                .OnDelete(DeleteBehavior.SetNull);

            // علاقة الطالب مع الإشعارات
            modelBuilder.Entity<Notification>()
                .HasOne(n => n.Student)
                .WithMany()
                .HasForeignKey(n => n.StudentId)
                .OnDelete(DeleteBehavior.NoAction); // تغيير لتجنب الـ Multiple Cascade Paths

            // علاقة الإشعار بالطلب
            modelBuilder.Entity<Notification>()
                .HasOne(n => n.Request)
                .WithMany()
                .HasForeignKey(n => n.RequestId)
                .OnDelete(DeleteBehavior.NoAction);

            // تخزين حالة الطلب كنص (string) في قاعدة البيانات بدلاً من رقم
            modelBuilder.Entity<StudentRequest>()
                .Property(r => r.Status)
                .HasConversion<string>()
                .HasMaxLength(20)
                .HasDefaultValue(RequestStatus.Pending);

            // تحديد الحد الأقصى لحقل DocumentPath
            modelBuilder.Entity<StudentRequest>()
                .Property(r => r.DocumentPath)
                .HasMaxLength(500);

            // --- إدخال بيانات افتراضية (Seeding) ---

            var staticDate = new DateTime(2024, 1, 1);

            modelBuilder.Entity<College>().HasData(
                new College { Id = 1, Name = "كلية علوم وهندسة الحاسبات", Code = "CCSE", CreatedAt = staticDate }
            );

            modelBuilder.Entity<Department>().HasData(
                new Department { Id = 1, Name = "علوم الحاسب", CollegeId = 1, CreatedAt = staticDate },
                new Department { Id = 2, Name = "تقنية المعلومات", CollegeId = 1, CreatedAt = staticDate }
            );

            modelBuilder.Entity<Program>().HasData(
                new Program { Id = 1, Name = "بكالوريوس علوم الحاسب", Degree = "بكالوريوس", DepartmentId = 1, CreatedAt = staticDate },
                new Program { Id = 2, Name = "بكالوريوس تقنية المعلومات", Degree = "بكالوريوس", DepartmentId = 2, CreatedAt = staticDate }
            );

            modelBuilder.Entity<Student>().HasData(
                new Student { Id = 1, FullName = "أحمد محمد", UniversityId = "442001", Email = "ahmed@edu.sa", Phone = "0500000001", GPA = 4.5m, ProgramId = 1, CreatedAt = staticDate },
                new Student { Id = 2, FullName = "فاطمة علي", UniversityId = "442002", Email = "fatima@edu.sa", Phone = "0500000002", GPA = 3.8m, ProgramId = 2, CreatedAt = staticDate }
            );

            modelBuilder.Entity<User>().HasData(
                new User { Id = 1, FullName = "مدير النظام", Username = "admin", PasswordHash = "admin123", Role = "Admin", CreatedAt = staticDate },
                new User { Id = 2, FullName = "موظف شؤون الطلاب", Username = "employee1", PasswordHash = "emp123", Role = "Employee", CreatedAt = staticDate }
            );

          
        }
    }
}