# frontend

Hier staat de frontend van EasyDevOps: een ASP.NET Core webapp (Razor Pages) op .NET 10.

- Projectmap: `EasyDevOps/`
- De startpagina toont "EasyDevOps" met het zelfgemaakte ITM-logo (`EasyDevOps/wwwroot/img/itm-logo.svg`).
- De pagina laat ook het versienummer zien. Zo ziet iedere vestiging welke versie draait.
- `GET /api/status` geeft `{"app":"EasyDevOps","status":"ok","versie":"0.2.0","vestiging":"Utrecht"}`. Dat is voor tests en monitoring.

Zelf starten:

```bash
cd frontend/EasyDevOps
dotnet run --urls http://0.0.0.0:5020
```

Als container (vanuit deze map):

```bash
docker build -t easydevops:0.2.0 .
docker run -d -p 5020:8080 -e VESTIGING=Utrecht --name easydevops easydevops:0.2.0
```

Alle drie de vestigingen tegelijk, uit hetzelfde image (vanuit de hoofdmap):

```bash
docker compose up -d
```

Terug naar een oude versie: `EASYDEVOPS_VERSIE=0.1.0 docker compose up -d`.
