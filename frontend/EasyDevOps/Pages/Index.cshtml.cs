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

    // Blauw of groen: laat bij een uitrol zien welke van de twee antwoordt.
    public string Kleur { get; } = config["KLEUR"] ?? "geen";

    // Bewuste fout voor de proef: de pagina wacht 1,5 seconde, zoals bij een trage zoekopdracht in een database.
    public async Task OnGetAsync() => await Task.Delay(1500);
}
