#!/usr/bin/env bash
# EasyDevOps - installatiescript voor Ubuntu 24.04
# Doet vier dingen: 1) Git installeren  2) .NET SDK 10 installeren
#                   3) de repo klonen (of bijwerken)  4) de frontend starten
# Gebruik: bash install.sh            (app draait daarna op de achtergrond)
#          bash install.sh --voorgrond (app draait in dit venster, stoppen met Ctrl+C)
set -euo pipefail

REPO="${EASYDEVOPS_REPO:-https://github.com/materharmsel/EasyDevOps.git}"
DIR="${EASYDEVOPS_DIR:-$HOME/EasyDevOps}"
PORT="${EASYDEVOPS_PORT:-5020}"
DOTNET_DIR="$HOME/.dotnet"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1

stap() { printf '\n== %s ==\n' "$*"; }

stap "1/4 Git"
if command -v git >/dev/null 2>&1; then
  echo "Git staat er al: $(git --version)"
else
  sudo apt-get update -qq
  sudo apt-get install -y -qq git
  echo "Geinstalleerd: $(git --version)"
fi

stap "2/4 .NET SDK 10"
export PATH="$DOTNET_DIR:$PATH" DOTNET_ROOT="$DOTNET_DIR"
if command -v dotnet >/dev/null 2>&1 && dotnet --list-sdks | grep -q '^10\.'; then
  echo ".NET SDK 10 staat er al: $(dotnet --list-sdks | grep '^10\.' | head -1)"
else
  # Benodigde bibliotheken voor .NET op Ubuntu (meestal al aanwezig).
  sudo apt-get update -qq
  sudo apt-get install -y -qq curl ca-certificates libicu74 >/dev/null
  # Officieel script van Microsoft. Installeert in ~/.dotnet, zonder root.
  curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh
  bash /tmp/dotnet-install.sh --channel 10.0 --install-dir "$DOTNET_DIR"
  # Pad vastleggen voor volgende keren.
  grep -q 'DOTNET_ROOT' "$HOME/.bashrc" 2>/dev/null || \
    printf '\nexport DOTNET_ROOT="%s"\nexport PATH="$DOTNET_ROOT:$PATH"\n' "$DOTNET_DIR" >> "$HOME/.bashrc"
  echo "Geinstalleerd: $(dotnet --list-sdks | grep '^10\.' | head -1)"
fi

stap "3/4 Repo klonen"
if [ -d "$DIR/.git" ]; then
  git -C "$DIR" pull --ff-only
  echo "Bijgewerkt: $DIR"
else
  git clone "$REPO" "$DIR"
fi
echo "Commit: $(git -C "$DIR" log -1 --format='%h %s')"

stap "4/4 Frontend starten"
APP="$DIR/frontend/EasyDevOps"
dotnet build "$APP" -c Release -nologo -v q
URL="http://0.0.0.0:$PORT"
if [ "${1:-}" = "--voorgrond" ]; then
  exec dotnet run --project "$APP" -c Release --no-build --no-launch-profile --urls "$URL"
fi
# Oude versie stoppen: zowel "dotnet run" als het programma zelf bevatten het pad van de app.
if pkill -f "$APP" 2>/dev/null; then echo "Oude versie gestopt."; sleep 2; fi
nohup dotnet run --project "$APP" -c Release --no-build --no-launch-profile --urls "$URL" > "$DIR/easydevops.log" 2>&1 &
PID=$!
for i in $(seq 1 30); do
  kill -0 "$PID" 2>/dev/null || { echo "FOUT: de app is gestopt. Zie $DIR/easydevops.log" >&2; exit 1; }
  if curl -fs "http://localhost:$PORT/api/status" >/dev/null; then
    echo "EasyDevOps draait: http://$(hostname -I | awk '{print $1}'):$PORT  (log: $DIR/easydevops.log)"
    curl -s "http://localhost:$PORT/api/status"; echo
    exit 0
  fi
  sleep 1
done
echo "FOUT: de app reageert niet. Zie $DIR/easydevops.log" >&2
exit 1
