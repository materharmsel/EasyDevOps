var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
builder.Services.AddRazorPages();

var app = builder.Build();

// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
    // The default HSTS value is 30 days. You may want to change this for production scenarios, see https://aka.ms/aspnetcore-hsts.
    app.UseHsts();
}

app.UseRouting();

app.UseAuthorization();

app.MapStaticAssets();
// Eenvoudige status voor controles (later: Postman/Newman en monitoring).
app.MapGet("/api/status", () => Results.Ok(new
{
    app = "EasyDevOps",
    status = "ok",
    versie = System.Reflection.Assembly.GetExecutingAssembly().GetName().Version?.ToString(3),
    vestiging = app.Configuration["VESTIGING"] ?? "onbekend",
    kleur = app.Configuration["KLEUR"] ?? "geen"
}));

app.MapRazorPages()
   .WithStaticAssets();

app.Run();
