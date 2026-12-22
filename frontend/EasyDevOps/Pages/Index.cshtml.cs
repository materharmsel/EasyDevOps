using System.Reflection;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EasyDevOps.Pages;

public class IndexModel(IWebHostEnvironment env, IConfiguration config) : PageModel
{
    public string Versie { get; } =
        Assembly.GetExecutingAssembly().GetName().Version?.ToString(3) ?? "onbekend";

    public string Omgeving { get; } = env.EnvironmentName;

    // Komt van buiten de app: de omgevingsvariabele VESTIGING. Zo is het image overal gelijk.
    public string Vestiging { get; } = config["VESTIGING"] ?? "onbekend";

    public void OnGet() { }
}
