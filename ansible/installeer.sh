#!/usr/bin/env bash
# Zet Ansible neer in een eigen map (~/ansible), met vaste versies. Verandert verder niets aan de server.
set -euo pipefail
cd "$(dirname "$0")"
sudo apt-get install -y -q python3-venv >/dev/null
python3 -m venv ~/ansible
~/ansible/bin/pip install -q --disable-pip-version-check -r requirements.txt
~/ansible/bin/ansible-galaxy collection install -r requirements.yml
~/ansible/bin/ansible --version | head -1
