#!/bin/bash
# Nom de machine neutre pour le serveur WSL : srv-vnc
sudo tee /etc/wsl.conf >/dev/null <<'EOF'
[boot]
systemd=true

[user]
default=diop

[network]
hostname=srv-vnc
generateHosts=true
EOF
grep -q 'srv-vnc' /etc/hosts || echo '127.0.1.1 srv-vnc' | sudo tee -a /etc/hosts >/dev/null
cat /etc/wsl.conf
