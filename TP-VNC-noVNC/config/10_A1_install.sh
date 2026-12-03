#!/bin/bash
# Partie A.1 — Mise à jour et installation du serveur VNC + XFCE
export DEBIAN_FRONTEND=noninteractive
set -x
sudo -E apt-get update
sudo -E apt-get upgrade -y
sudo -E apt-get install -y tigervnc-standalone-server tigervnc-common xfce4 xfce4-goodies dbus-x11
echo "=== FIN INSTALL rc=$? ==="
