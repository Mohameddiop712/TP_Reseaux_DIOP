#!/bin/bash
# Partie A.3 — serveur SSH
export DEBIAN_FRONTEND=noninteractive
sudo -E apt-get install -y openssh-server > ~/tp/ssh_install.log 2>&1; echo "install rc=$?"
sudo systemctl enable --now ssh
sudo sshd -T | grep -iE "^(port|passwordauthentication|kbdinteractiveauthentication|usepam) "
systemctl is-active ssh; systemctl is-enabled ssh
ss -tlnp | grep ':22 '
ls -l /var/log/auth.log
