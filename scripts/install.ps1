# EasyDevOps - installatiescript voor Windows (10/11, Server 2022)
# Doet vier dingen: 1) Git installeren  2) .NET SDK 10 installeren
#                   3) de repo klonen (of bijwerken)  4) de frontend starten
# Gebruik: powershell -ExecutionPolicy Bypass -File install.ps1 [-Voorgrond]
param([switch]$Voorgrond)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = if ($env:EASYDEVOPS_REPO) { $env:EASYDEVOPS_REPO } else { 'https://github.com/materharmsel/EasyDevOps.git' }
$Dir  = if ($env:EASYDEVOPS_DIR)  { $env:EASYDEVOPS_DIR }  else { Join-Path $HOME 'EasyDevOps' }
$Port = if ($env:EASYDEVOPS_PORT) { $env:EASYDEVOPS_PORT } else { '5020' }
$env:DOTNET_CLI_TELEMETRY_OPTOUT = '1'; $env:DOTNET_NOLOGO = '1'

function Stap($t) { Write-Host "`n== $t ==" -ForegroundColor Cyan }
function Ververs-Pad {
  $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
}

Stap '1/4 Git'
if (Get-Command git -ErrorAction SilentlyContinue) {
  Write-Host "Git staat er al"
} elseif (Get-Command winget -ErrorAction SilentlyContinue) {
  winget install --id Git.Git -e --silent --accept-package-agreements --accept-source-agreements
  Ververs-Pad
} else {
  # Windows Server heeft geen winget: haal de nieuwste Git for Windows van GitHub.
  $rel = Invoke-RestMethod 'https://api.github.com/repos/git-for-windows/git/releases/latest'
  $url = ($rel.assets | Where-Object name -match '^Git-.*-64-bit\.exe$' | Select-Object -First 1).browser_download_url
  $exe = Join-Path $env:TEMP 'git-installer.exe'
  Invoke-WebRequest $url -OutFile $exe
  Start-Process $exe -ArgumentList '/VERYSILENT','/NORESTART' -Wait
  Ververs-Pad
}
Write-Host "Git: $(git --version)"

Stap '2/4 .NET SDK 10'
$heeftSdk = (Get-Command dotnet -ErrorAction SilentlyContinue) -and (@(dotnet --list-sdks) -match '^10\.').Count -gt 0
if ($heeftSdk) {
  Write-Host ".NET SDK 10 staat er al: $(@(dotnet --list-sdks) -match '^10\.' | Select-Object -First 1)"
} else {
  # Officieel script van Microsoft. Installeert in %LOCALAPPDATA%\Microsoft\dotnet, zonder beheerder.
  $ps = Join-Path $env:TEMP 'dotnet-install.ps1'
  Invoke-WebRequest 'https://dot.net/v1/dotnet-install.ps1' -OutFile $ps
  & $ps -Channel 10.0
  $dn = Join-Path $env:LOCALAPPDATA 'Microsoft\dotnet'
  $env:Path = "$dn;$env:Path"; $env:DOTNET_ROOT = $dn
  $userPad = [Environment]::GetEnvironmentVariable('Path','User')
  if ($userPad -notlike "*$dn*") { [Environment]::SetEnvironmentVariable('Path', "$dn;$userPad", 'User') }
  Write-Host "Geinstalleerd: $(@(dotnet --list-sdks) -match '^10\.' | Select-Object -First 1)"
}

Stap '3/4 Repo klonen'
if (Test-Path (Join-Path $Dir '.git')) {
  git -C $Dir pull --ff-only
  Write-Host "Bijgewerkt: $Dir"
} else {
  git clone $Repo $Dir
}
Write-Host "Commit: $(git -C $Dir log -1 --format='%h %s')"

Stap '4/4 Frontend starten'
$App = Join-Path $Dir 'frontend\EasyDevOps'
dotnet build $App -c Release -nologo -v q
if ($LASTEXITCODE -ne 0) { throw 'Build mislukt' }
$Url = "http://0.0.0.0:$Port"
if ($Voorgrond) { dotnet run --project $App -c Release --no-build --no-launch-profile --urls $Url; return }
# Oude versie stoppen: zowel "dotnet run" als EasyDevOps.exe bevatten het pad van de app.
Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($App) } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue; Write-Host 'Oude versie gestopt.' }
$log = Join-Path $Dir 'easydevops.log'
$proc = Start-Process dotnet -PassThru -ArgumentList 'run','--project',"`"$App`"",'-c','Release','--no-build','--no-launch-profile','--urls',$Url `
  -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError "$log.err"
foreach ($i in 1..30) {
  if ($proc.HasExited) { throw "De app is gestopt. Zie $log.err" }
  try {
    $s = Invoke-RestMethod "http://localhost:$Port/api/status"
    Write-Host "EasyDevOps draait: http://localhost:$Port  (log: $log)" -ForegroundColor Green
    $s | ConvertTo-Json -Compress
    return
  } catch { Start-Sleep 1 }
}
throw "De app reageert niet. Zie $log"
