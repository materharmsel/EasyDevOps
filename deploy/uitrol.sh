#!/usr/bin/env bash
# Uitrol van EasyDevOps op ITM-APP met blue/green. Staat op de server in /opt/easydevops en is van root.
# De SSH-sleutel van Jenkins mag alleen dit script starten, met een van deze opdrachten:
#   bouw <versie> <commit>   image bouwen (broncode komt als tar binnen via stdin)
#   scan <versie>            image controleren met Trivy
#   klaarzetten <versie>     op de kleur zetten die niet live is (poort 5120-5122)
#   live <versie>            omschakelen; gaat het mis, dan vanzelf terug
#   terug                    met de hand terug naar de vorige kleur
#   status                   wat draait waar
set -euo pipefail
cd /opt/easydevops; export TZ=Europe/Amsterdam
read -r OPDRACHT VERSIE COMMIT REST <<<"${SSH_ORIGINAL_COMMAND:-$*} " || true
stop() { echo "FOUT: $*" >&2; exit 1; }
[[ -z "${REST// /}" ]] || stop "te veel woorden"
versie_ok() { [[ "$VERSIE" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || stop "ongeldige versie"; }
live_kleur() { grep -oE 'blauw|groen' stand/kleur.conf; }
andere() { [ "$1" = blauw ] && echo groen || echo blauw; }
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" | tee -a stand/uitrol.log; }
schakel() {
  echo "map \$host \$live { default $1; }" > stand/kleur.nieuw && mv stand/kleur.nieuw stand/kleur.conf
  docker exec easydevops-proxy nginx -s reload 2>/dev/null
}
# Geven alle drie de vestigingen antwoord met deze versie en kleur? $1 = 50 (live) of 51 (klaar), $2 = kleur
controle() {
  local p s
  for p in 20 21 22; do
    s=$(curl -fsS -m 3 "http://127.0.0.1:$1$p/api/status" 2>&1) || { echo "poort $1$p: geen goed antwoord"; return 1; }
    [[ "$s" == *"\"versie\":\"$VERSIE\""* && "$s" == *"\"kleur\":\"$2\""* ]] || { echo "poort $1$p: verkeerde versie: $s"; return 1; }
    curl -fsS -m 3 -o /dev/null "http://127.0.0.1:$1$p/" || { echo "poort $1$p: startpagina werkt niet"; return 1; }
  done
}
wacht_op() { local uit; for _ in $(seq 1 30); do uit=$(controle "$1" "$2") && return 0; sleep 1; done; echo "$uit"; return 1; }

case "$OPDRACHT" in
  bouw)
    versie_ok; [[ "$COMMIT" =~ ^[0-9a-f]{7,40}$ ]] || stop "ongeldige commit"
    docker build --pull --progress=plain -t "easydevops:$VERSIE" --build-arg "VERSIE=$VERSIE" \
      --label "org.opencontainers.image.version=$VERSIE" --label "org.opencontainers.image.revision=$COMMIT" - 2>&1
    log "gebouwd  $VERSIE commit ${COMMIT:0:7}" ;;
  scan)
    versie_ok
    trivy image --cache-dir trivy-cache --scanners vuln,secret --severity HIGH,CRITICAL --ignore-unfixed \
      --exit-code 1 --no-progress "easydevops:$VERSIE" 2>&1 || { log "AFGEKEURD $VERSIE door Trivy"; exit 1; } ;;
  klaarzetten)
    versie_ok; K=$(andere "$(live_kleur)")
    KLEUR=$K VERSIE=$VERSIE docker compose -p "easydevops-$K" -f compose.kleur.yaml up -d --quiet-pull 2>&1
    wacht_op 51 "$K" || { log "MISLUKT  $VERSIE op $K, live blijft $(live_kleur)"; exit 1; }
    log "klaar    $VERSIE op $K (poort 5120-5122), live is $(live_kleur)" ;;
  live)
    versie_ok; OUD=$(live_kleur); K=$(andere "$OUD")
    controle 51 "$K" || stop "$VERSIE staat niet goed klaar"
    schakel "$K"; echo "omgeschakeld van $OUD naar $K, nu 10 seconden meekijken"
    wacht_op 50 "$K" || { schakel "$OUD"; log "TERUG    $VERSIE werkte niet live, weer op $OUD"; exit 1; }
    for _ in $(seq 1 10); do
      controle 50 "$K" || { schakel "$OUD"; log "TERUG    $VERSIE viel uit, weer op $OUD"; exit 1; }
      sleep 1
    done
    log "live     $VERSIE op $K"
    # Bewaar de images die nog draaien en de drie nieuwste. De rest mag weg.
    docker images easydevops --format '{{.Tag}}' | sort -Vr | tail -n +4 | sed 's/^/easydevops:/' | xargs -r docker rmi >/dev/null 2>&1 || true ;;
  terug)
    OUD=$(live_kleur); K=$(andere "$OUD"); schakel "$K"; log "TERUG    met de hand van $OUD naar $K" ;;
  status)
    echo "live: $(live_kleur)"
    for p in 5020 5021 5022 5120 5121 5122; do echo "$p $(curl -s -m 3 "http://127.0.0.1:$p/api/status")"; done
    docker ps --filter name=easydevops --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
    tail -n 12 stand/uitrol.log 2>/dev/null || true ;;
  *) stop "onbekende opdracht" ;;
esac
