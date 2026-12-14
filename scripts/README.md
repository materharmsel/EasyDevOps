# scripts

| Script | Voor | Wat het doet |
|---|---|---|
| `install.sh` | Ubuntu 24.04 | installeert Git en .NET SDK 10, kloont deze repo en start de frontend |
| `install.ps1` | Windows 10/11 en Windows Server 2022 | hetzelfde, voor Windows |

Beide scripts kun je vaker draaien. Wat er al is, slaan ze over. Bestaat de repo al, dan halen ze de nieuwste versie op (`git pull`).

Instellingen (omgevingsvariabelen):

| Naam | Standaard | Betekenis |
|---|---|---|
| `EASYDEVOPS_DIR` | `~/EasyDevOps` | waar de repo komt |
| `EASYDEVOPS_PORT` | `5020` | poort van de app |
| `EASYDEVOPS_REPO` | `https://github.com/materharmsel/EasyDevOps.git` | welke repo |

Linux: `bash scripts/install.sh`. Windows: `powershell -ExecutionPolicy Bypass -File scripts\install.ps1`.
