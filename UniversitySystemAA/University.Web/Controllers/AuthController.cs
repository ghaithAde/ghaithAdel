using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Identity;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using University.Infrastructure.Data;
using University.Domain.Entities;

namespace University.Web.Controllers
{
    [ApiController]
    [Route("api/Auth")]
    public class AuthController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly PasswordHasher<Student> _passwordHasher;
        private readonly IConfiguration _configuration;

        public AuthController(ApplicationDbContext context, IConfiguration configuration)
        {
            _context = context;
            _passwordHasher = new PasswordHasher<Student>();
            _configuration = configuration;
        }

   
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginDto dto)
        {
            // ─── تنظيف المدخلات أولاً ───
            var emailNormalized    = dto.Email.Trim().ToLower();
            var passwordInput      = dto.Password.Trim();

            var student = await _context.Students
                .Include(s => s.Program)
                    .ThenInclude(p => p.Department)
                .FirstOrDefaultAsync(s => s.Email.Trim().ToLower() == emailNormalized);

            if (student == null)
                return Unauthorized(new { success = false, message = "الحساب غير موجود" });

            bool needsPasswordReset = string.IsNullOrEmpty(student.PasswordHash);

            // ─── الحالة أ: المستخدم لديه كلمة مرور دائمة ───
            if (!needsPasswordReset)
            {
                // نمنع صراحةً استخدام الرقم الأكاديمي ككلمة مرور
                if (passwordInput.Trim().ToLower() == student.UniversityId.Trim().ToLower())
                    return Unauthorized(new
                    {
                        success = false,
                        message = "لديك كلمة مرور دائمة، لا يمكنك الدخول بالرقم الأكاديمي"
                    });

                var verifyResult = _passwordHasher.VerifyHashedPassword(
                    student, student.PasswordHash, passwordInput);

                if (verifyResult != PasswordVerificationResult.Success)
                    return Unauthorized(new { success = false, message = "كلمة المرور غير صحيحة" });
            }
            // ─── الحالة ب: أول دخول — يُقبل الرقم الأكاديمي فقط ───
            else
            {
                if (passwordInput.Trim() != student.UniversityId.Trim())
                    return Unauthorized(new
                    {
                        success = false,
                        message = "بيانات الدخول غير صحيحة. يرجى إدخال رقمك الأكاديمي ككلمة مرور مبدئية"
                    });
            }

            // ─── توليد JWT Token ───
            var token = GenerateJwtToken(student);

            return Ok(new
            {
                success = true,
                message = needsPasswordReset
                    ? "تم الدخول - يرجى تعيين كلمة مرور جديدة"
                    : "تم تسجيل الدخول بنجاح",
                token = token,
                data = new
                {
                    id                 = student.Id,
                    universityId       = student.UniversityId,
                    fullName           = student.FullName,
                    email              = student.Email,
                    department         = student.Program?.Department?.Name ?? "",
                    needsPasswordReset = needsPasswordReset
                }
            });
        }

        // ─────────────────────────────────────────────
        // POST /api/Auth/update-password
        // ─────────────────────────────────────────────
        [HttpPost("update-password")]
        public async Task<IActionResult> UpdatePassword([FromBody] UpdatePasswordDto dto)
        {
            var student = await _context.Students
                .FirstOrDefaultAsync(s => s.UniversityId == dto.StudentId);

            if (student == null)
                return NotFound(new { success = false, message = "الطالب غير موجود" });

            student.PasswordHash = _passwordHasher.HashPassword(student, dto.NewPassword);
            await _context.SaveChangesAsync();

            return Ok(new { success = true, message = "تم تحديث كلمة المرور بنجاح" });
        }
        // ─────────────────────────────────────────────
        // POST /api/Auth/update-fcm-token
        // ─────────────────────────────────────────────
        [HttpPost("update-fcm-token")]
        [Microsoft.AspNetCore.Authorization.Authorize(AuthenticationSchemes = Microsoft.AspNetCore.Authentication.JwtBearer.JwtBearerDefaults.AuthenticationScheme)]
        public async Task<IActionResult> UpdateFcmToken([FromBody] FcmTokenDto dto)
        {
            var universityIdClaim = User.Claims.FirstOrDefault(c => c.Type == ClaimTypes.NameIdentifier)?.Value 
                                    ?? User.Claims.FirstOrDefault(c => c.Type == JwtRegisteredClaimNames.Sub)?.Value;
            
            if (string.IsNullOrEmpty(universityIdClaim))
                return Unauthorized(new { success = false, message = "غير مصرح لك" });

            var student = await _context.Students.FirstOrDefaultAsync(s => s.UniversityId == universityIdClaim);
            if (student == null)
                return NotFound(new { success = false, message = "الطالب غير موجود" });

            student.FcmToken = dto.Token;
            await _context.SaveChangesAsync();

            return Ok(new { success = true, message = "تم تحديث توكن الإشعارات بنجاح" });
        }
        // ─────────────────────────────────────────────
        // Helper: توليد JWT Token
        // ─────────────────────────────────────────────
        private string GenerateJwtToken(Student student)
        {
            var jwtKey     = _configuration["Jwt:SecretKey"]!;
            var jwtIssuer  = _configuration["Jwt:Issuer"]!;
            var jwtAudience = _configuration["Jwt:Audience"]!;
            var expireHours = int.Parse(_configuration["Jwt:ExpireHours"] ?? "24");

            var claims = new[]
            {
                new Claim(JwtRegisteredClaimNames.Sub, student.UniversityId),
                new Claim(JwtRegisteredClaimNames.Email, student.Email),
                new Claim("studentId", student.Id.ToString()),
                new Claim("fullName", student.FullName),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
            };

            var key   = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey));
            var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

            var token = new JwtSecurityToken(
                issuer:   jwtIssuer,
                audience: jwtAudience,
                claims:   claims,
                expires:  DateTime.UtcNow.AddHours(expireHours),
                signingCredentials: creds
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        // ─────────────────────────────────────────────
        // GET /api/Auth/me
        // ─────────────────────────────────────────────
        [HttpGet("me")]
        [Microsoft.AspNetCore.Authorization.Authorize(AuthenticationSchemes = Microsoft.AspNetCore.Authentication.JwtBearer.JwtBearerDefaults.AuthenticationScheme)]
        public async Task<IActionResult> GetProfile()
        {
            var universityIdClaim = User.Claims.FirstOrDefault(c => c.Type == ClaimTypes.NameIdentifier)?.Value 
                                    ?? User.Claims.FirstOrDefault(c => c.Type == JwtRegisteredClaimNames.Sub)?.Value;
            
            if (string.IsNullOrEmpty(universityIdClaim))
                return Unauthorized(new { success = false, message = "غير مصرح لك" });

            var student = await _context.Students
                .Include(s => s.Program)
                    .ThenInclude(p => p.Department)
                .FirstOrDefaultAsync(s => s.UniversityId == universityIdClaim);

            if (student == null)
                return NotFound(new { success = false, message = "الطالب غير موجود" });

            return Ok(new
            {
                success = true,
                data = new
                {
                    id = student.Id,
                    universityId = student.UniversityId,
                    fullName = student.FullName,
                    email = student.Email,
                    phone = student.Phone,
                    department = student.Program?.Department?.Name ?? "غير متوفر",
                    gpa = student.GPA
                }
            });
        }
    }

    // ─── DTOs ───
    public class LoginDto
    {
        public string Email    { get; set; } = string.Empty;
        public string Password { get; set; } = string.Empty;
    }

    public class UpdatePasswordDto
    {
        public string StudentId   { get; set; } = string.Empty;
        public string NewPassword { get; set; } = string.Empty;
    }

    public class FcmTokenDto
    {
        public string Token { get; set; } = string.Empty;
    }
}