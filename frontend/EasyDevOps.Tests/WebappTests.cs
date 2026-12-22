using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc.Testing;

namespace EasyDevOps.Tests;

// Start de echte app in het geheugen en vraagt pagina's op. Er is geen server of poort nodig.
public class WebappTests(WebApplicationFactory<Program> fabriek) : IClassFixture<WebApplicationFactory<Program>>
{
    private record Status(string App, string status, string Versie, string Vestiging);

    [Fact]
    public async Task Startpagina_toont_EasyDevOps_en_het_logo()
    {
        var antwoord = await fabriek.CreateClient().GetAsync("/");
        var html = await antwoord.Content.ReadAsStringAsync();

        Assert.Equal(HttpStatusCode.OK, antwoord.StatusCode);
        Assert.Contains("EasyDevOps", html);
        Assert.Contains("itm-logo", html);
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
