#!/bin/bash
# Vérification de l'environnement WSL
echo "Utilisateur : $(whoami)"
grep PRETTY_NAME /etc/os-release
echo "Noyau       : $(uname -r)"
echo "PID 1       : $(ps -p 1 -o comm=)"
echo "systemd     : $(systemctl is-system-running 2>&1)"
echo "IP (hostname -I) : $(hostname -I)"
sudo -n true 2>/dev/null && echo "sudo        : OK (sans mot de passe, TP)"
echo "--- Ports TCP en écoute ---"
ss -tlnp
