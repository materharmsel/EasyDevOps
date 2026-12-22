# ansible

De inrichting van de servers van ITM als code (Infrastructure as Code). Ansible zet elke server in dezelfde toestand.

| Bestand | Wat het doet |
|---|---|
| `inventory.yml` | de lijst met servers |
| `group_vars/` | de afspraken: versies, pakketten, tijdzone |
| `roles/basis` | geldt voor elke server: pakketten, tijdzone, beveiligingsupdates, versienummer |
| `roles/uitrolserver` | Trivy, de gebruiker `uitrol` en de bestanden uit `deploy/` voor blue/green |
| `roles/bewaking` | zet EasyDevOps in Prometheus en Grafana, met een alarm |
| `site.yml` | voert alles uit, een server tegelijk |
| `overzicht.yml` | laat zien welke basisversie waar staat |
| `proefservers.yml` | drie lege proefservers in containers |

Op de server die alles beheert (Ubuntu 24.04):

```bash
bash installeer.sh                                   # Ansible in ~/ansible, vaste versies
export PATH=~/ansible/bin:$PATH
ansible-playbook site.yml --check                    # laat alleen zien wat er zou veranderen
ansible-playbook site.yml                            # voert het uit
```

Docker en de monitoring van week 2 (`/opt/monitoring`) moeten al op de applicatieserver staan.
