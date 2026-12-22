using System.Net.Http.Json;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Mvc.Testing;

namespace EasyDevOps.Tests;

// Start de echte app in het geheugen en vraagt pagina's op. Er is geen server of poort nodig.
public class WebappTests(WebApplicationFactory<Program> fabriek) : IClassFixture<WebApplicationFactory<Program>>
{
    private record Status(string App, string status, string Versie, string Vestiging);

    [Fact]
    public async Task Startpagina_werkt_en_elk_plaatje_laadt()
    {
        var client = fabriek.CreateClient();
        var html = await client.GetStringAsync("/");
        var plaatjes = Regex.Matches(html, "<img[^>]+src=\"([^\"]+)\"").Select(m => m.Groups[1].Value).ToList();

        Assert.Contains("<h1 class=\"display-3 fw-bold\">EasyDevOps</h1>", html);
        Assert.NotEmpty(plaatjes);
        foreach (var adres in plaatjes)
        {
            var antwoord = await client.GetAsync(adres);
            Assert.True(antwoord.IsSuccessStatusCode, $"Plaatje {adres} geeft {(int)antwoord.StatusCode}");
        }
    }

    [Theory]
    [InlineData("Utrecht")]
    [InlineData("Düsseldorf")]
    [InlineData("Orange")]
    public async Task Status_geeft_de_ingestelde_vestiging(string vestiging)
    {
        var app = fabriek.WithWebHostBuilder(b => b.UseSetting("VESTIGING", vestiging));

        var status = await app.CreateClient().GetFromJsonAsync<Status>("/api/status");

        Assert.Equal("ok", status!.status);
        Assert.Equal(vestiging, status.Vestiging);
    }

    [Fact]
    public async Task Status_geeft_het_versienummer_van_de_app()
    {
        var verwacht = typeof(Program).Assembly.GetName().Version!.ToString(3);

        var status = await fabriek.CreateClient().GetFromJsonAsync<Status>("/api/status");

        Assert.Equal(verwacht, status!.Versie);
    }
}
