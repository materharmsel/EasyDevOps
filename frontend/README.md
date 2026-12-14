# frontend

Hier staat de frontend van EasyDevOps: een ASP.NET Core webapp (Razor Pages) op .NET 10.

- Projectmap: `EasyDevOps/`
- De startpagina toont "EasyDevOps" met het zelfgemaakte ITM-logo (`EasyDevOps/wwwroot/img/itm-logo.svg`).
- De pagina laat ook het versienummer zien. Zo ziet iedere vestiging welke versie draait.
- `GET /api/status` geeft `{"app":"EasyDevOps","status":"ok"}`. Dat is voor tests en monitoring.

Zelf starten:

```bash
cd frontend/EasyDevOps
dotnet run --urls http://0.0.0.0:5020
```
