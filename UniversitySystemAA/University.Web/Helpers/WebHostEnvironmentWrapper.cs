using University.Infrastructure.Interfaces;
using Microsoft.AspNetCore.Hosting;

namespace University.Web.Helpers
{
    public class WebHostEnvironmentWrapper : IWebHostEnvironmentWrapper
    {
        private readonly IWebHostEnvironment _env;

        public WebHostEnvironmentWrapper(IWebHostEnvironment env)
        {
            _env = env;
        }

        // هذا السطر هو الذي سيعطينا مسار مجلد wwwroot
        public string WebRootPath => _env.WebRootPath;
    }
}