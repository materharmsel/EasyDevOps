# deploy

Uitrol van EasyDevOps op de applicatieserver met **blue/green**. Er draaien twee kleuren naast elkaar: blauw en groen.
Eén kleur is live (poort 5020 Utrecht, 5021 Düsseldorf, 5022 Orange). De andere staat klaar op poort 5120 tot en met 5122.

| Bestand | Wat het doet |
|---|---|
| `uitrol.sh` | bouwen, controleren, klaarzetten, live zetten en terugdraaien |
| `compose.kleur.yaml` | de drie vestigingen van één kleur |
| `compose.proxy.yaml` en `nginx.conf` | de router die bepaalt welke kleur live is |

Deze bestanden staan op de server in `/opt/easydevops` en zijn van root. De pipeline kan ze niet aanpassen.
Een beheerder zet een wijziging in deze map op de server met Ansible (zie `ansible/`).
De `compose.yaml` in de hoofdmap is de oude, eenvoudige manier zonder router. Gebruik die niet tegelijk: de poorten zijn gelijk.
