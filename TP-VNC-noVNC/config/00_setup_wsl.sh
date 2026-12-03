#!/bin/bash
# Préparation d'Ubuntu WSL pour le TP (exécuté en root)
set -e
id diop >/dev/null 2>&1 || useradd -m -s /bin/bash -G sudo diop
cat > /etc/wsl.conf <<'EOF'
[boot]
systemd=true

[user]
default=diop
EOF
# sudo sans mot de passe pendant le TP uniquement (supprimé à la fin)
echo 'diop ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/tp-vnc
chmod 440 /etc/sudoers.d/tp-vnc
visudo -c
cat /etc/wsl.conf
id diop
