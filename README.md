# EasyDevOps

EasyDevOps is de nieuwe DevOps-app van **ITM** (Internationale Transport Maatschappij).
Dit is de eerste versie. Hij is gemaakt voor de module Technisch Beheer & Monitoring (Saxion, 2026-2027).

## Waarom

Bij ITM hebben de vestigingen Utrecht, Düsseldorf en Orange vaak een andere versie van dezelfde applicatie.
Wijzigingen duren lang en worden met de hand uitgerold. EasyDevOps is het voorbeeld waarmee ITM leert
om software op één plek te bewaren (deze repository), automatisch te bouwen en overal dezelfde versie uit te rollen.

## Mappen

| Map | Inhoud |
|---|---|
| `frontend/` | de webapp (ASP.NET Core Razor Pages, .NET 10) |
| `backend/` | plek voor de backend (API en database), volgt later |
| `scripts/` | scripts om de app te installeren en te starten |

## Snel starten

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/materharmsel/EasyDevOps/main/scripts/install.ps1 | iex
```

Linux (Ubuntu 24.04):

```bash
curl -fsSL https://raw.githubusercontent.com/materharmsel/EasyDevOps/main/scripts/install.sh | bash
```

Daarna draait de app op http://localhost:5020. Het statusadres is http://localhost:5020/api/status.
