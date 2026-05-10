using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using System.Text;
using University.Infrastructure.Data;
using University.Infrastructure.Interfaces;
using University.Infrastructure.Repositories;
using University.Infrastructure.Services;
using University.Web.Helpers;
using University.Web.Hubs;

namespace University.Web
{
    public class Program
    {
        public static void Main(string[] args)
        {
            var builder = WebApplication.CreateBuilder(args);

            // ─── تهيئة Firebase Admin SDK ───
            try
            {
                var firebaseConfigPath = Path.Combine(Directory.GetCurrentDirectory(), "admin_sdk.json");
                if (File.Exists(firebaseConfigPath))
                {
                    FirebaseAdmin.FirebaseApp.Create(new FirebaseAdmin.AppOptions()
                    {
                        Credential = Google.Apis.Auth.OAuth2.GoogleCredential.FromFile(firebaseConfigPath)
                    });
                    Console.WriteLine("Firebase Admin Initialized Successfully.");
                }
                else
                {
                    Console.WriteLine("WARNING: admin_sdk.json not found. Push notifications will fail.");
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Firebase Admin Initialization Error: {ex.Message}");
            }

            // 1. إضافة الخدمات الأساسية
            builder.Services.AddControllers()
                .AddJsonOptions(options =>
                {
                    options.JsonSerializerOptions.ReferenceHandler = System.Text.Json.Serialization.ReferenceHandler.IgnoreCycles;
                    options.JsonSerializerOptions.Converters.Add(new System.Text.Json.Serialization.JsonStringEnumConverter());
                });

            // إعداد سياسات الوصول لصفحات Razor
            builder.Services.AddRazorPages(options =>
            {
                // حماية المجلد بالكامل (تطلب تسجيل دخول)
                options.Conventions.AuthorizeFolder("/");

                // استثناء صفحة تسجيل الدخول
                options.Conventions.AllowAnonymousToPage("/Login");

                // --- التعديل الجديد: حماية صفحات الإدارة ---
                // منع الموظف من دخول مجلد Admin (يجب أن يكون Admin)
                options.Conventions.AuthorizeFolder("/Admin", "AdminOnly");

                // منع الموظف من دخول صفحة الإحصائيات (إذا كانت خارج مجلد Admin)
                options.Conventions.AuthorizePage("/Statistics", "AdminOnly");

                // صفحة البروفايل متاحة للجميع (Admin و Employee) لأنها تتبع "/" المسموح بها للمسجلين
            });

            // إضافة سياسة الـ Authorization
            builder.Services.AddAuthorization(options =>
            {
                // تعريف سياسة "للمدير فقط" تعتمد على الـ Role المخزن في الكوكيز
                options.AddPolicy("AdminOnly", policy => policy.RequireRole("Admin"));
            });

            // إضافة دعم OpenAPI و Swagger
            builder.Services.AddOpenApi();
            builder.Services.AddSwaggerGen();

            // 2. تسجيل قاعدة البيانات
            builder.Services.AddDbContext<ApplicationDbContext>(options =>
                options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

            // 3. تسجيل الـ Repositories
            builder.Services.AddScoped<IStudentRequestRepository, StudentRequestRepository>();
            builder.Services.AddScoped<IChatRepository, ChatRepository>();
            builder.Services.AddScoped<IStudentRepository, StudentRepository>();
            builder.Services.AddScoped<IUserRepository, UserRepository>();

            // 1. تسجيل الـ Wrapper
            builder.Services.AddSingleton<IWebHostEnvironmentWrapper, WebHostEnvironmentWrapper>();

            // 2. تسجيل خدمة الـ PDF (التي ستستخدم الـ Wrapper تلقائياً)
            builder.Services.AddSingleton<IDocumentGeneratorService, DocumentGeneratorService>();

            // 4. تسجيل خدمات دورة العمل وتوليد الوثائق
            builder.Services.AddScoped<IRequestActionService, RequestActionService>();
            builder.Services.AddScoped<INotificationService, NotificationService>();
            //builder.Services.AddSingleton<IWebHostEnvironmentWrapper>(
            //    sp => new WebHostEnvWrapper(sp.GetRequiredService<IWebHostEnvironment>()));

            // خدمات SignalR و CORS
            builder.Services.AddSignalR();
            builder.Services.AddCors(options => {
                options.AddPolicy("AllowFlutter", b => b.WithOrigins("http://localhost:XXXX")
                    .AllowAnyHeader().AllowAnyMethod().AllowCredentials());
            });

            // إعدادات المصادقة — Cookie للويب + JWT لـ Flutter API
            var jwtKey = builder.Configuration["Jwt:SecretKey"]!;
            var jwtIssuer = builder.Configuration["Jwt:Issuer"]!;
            var jwtAudience = builder.Configuration["Jwt:Audience"]!;

            builder.Services.AddAuthentication(options =>
            {
                // الـ Razor Pages تستخدم Cookie كـ default
                options.DefaultAuthenticateScheme = CookieAuthenticationDefaults.AuthenticationScheme;
                options.DefaultChallengeScheme = CookieAuthenticationDefaults.AuthenticationScheme;
            })
            .AddCookie(options =>
            {
                options.LoginPath = "/Login";
                options.AccessDeniedPath = "/AccessDenied";
                options.ExpireTimeSpan = TimeSpan.FromHours(8);
            })
            .AddJwtBearer(JwtBearerDefaults.AuthenticationScheme, options =>
            {
                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidateAudience = true,
                    ValidateLifetime = true,
                    ValidateIssuerSigningKey = true,
                    ValidIssuer = jwtIssuer,
                    ValidAudience = jwtAudience,
                    IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey))
                };
                // ─── مهم: SignalR يرسل الـ JWT عبر Query String عند استخدام WebSocket ───
                options.Events = new Microsoft.AspNetCore.Authentication.JwtBearer.JwtBearerEvents
                {
                    OnMessageReceived = context =>
                    {
                        var accessToken = context.Request.Query["access_token"];
                        var path = context.HttpContext.Request.Path;
                        if (!string.IsNullOrEmpty(accessToken) &&
                            (path.StartsWithSegments("/chatHub") || path.StartsWithSegments("/notificationHub")))
                        {
                            context.Token = accessToken;
                        }
                        return System.Threading.Tasks.Task.CompletedTask;
                    }
                };
            });


            builder.Services.AddCors(options =>
            {
                options.AddPolicy("AllowAll",
                    builder =>
                    {
                        builder.AllowAnyOrigin()
                               .AllowAnyMethod()
                               .AllowAnyHeader();
                    });
            });
            var app = builder.Build();

            // إعدادات الـ Middleware
            // app.UseHttpsRedirection(); // تعطيل التحويل لـ HTTPS لتسهيل ربط الجوال بالسيرفر محلياً
            app.UseCors("AllowAll");
            app.UseStaticFiles();
    

            app.UseRouting();
            app.UseCors("AllowFlutter");

            // الترتيب هنا حيوي جداً: المصادقة ثم التفويض
            app.UseAuthentication();
            app.UseAuthorization();

            if (app.Environment.IsDevelopment())
            {
                app.MapOpenApi();
                app.UseSwagger();
                app.UseSwaggerUI();
            }

            app.MapHub<ChatHub>("/chatHub");
            app.MapHub<NotificationHub>("/notificationHub");
            app.MapControllers();
            app.MapRazorPages();

            app.Run();
        }
    }
}