using System.Reflection;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EasyDevOps.Pages;

public class IndexModel(IWebHostEnvironment env) : PageModel
{
    public string Versie { get; } =
        Assembly.GetExecutingAssembly().GetName().Version?.ToString(3) ?? "onbekend";

    public string Omgeving { get; } = env.EnvironmentName;

    public void OnGet() { }
}
