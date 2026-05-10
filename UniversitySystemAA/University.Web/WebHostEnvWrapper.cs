using University.Infrastructure.Interfaces;

namespace University.Web
{
    /// <summary>
    /// Wrapper لتمرير IWebHostEnvironment إلى Infrastructure بدون تعارف مباشر
    /// </summary>
    public class WebHostEnvWrapper : IWebHostEnvironmentWrapper
    {
        private readonly IWebHostEnvironment _env;

        public WebHostEnvWrapper(IWebHostEnvironment env)
        {
            _env = env;
        }

        public string WebRootPath => _env.WebRootPath;
    }
}
