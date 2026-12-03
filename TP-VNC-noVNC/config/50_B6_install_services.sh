#!/bin/bash
# Partie B.6 — installation des services systemd (démarrage automatique)
C=/mnt/c/Users/mathl/OneDrive/Dokumenter/TP_VNC_noVNC/config
# arrêter la session lancée à la main
vncserver -kill :1 >/dev/null 2>&1
for p in xfce4-session xfwm4 xfce4-panel xfdesktop xfsettingsd xfce4-terminal; do pkill -u diop -x "$p"; done
sleep 1
sed 's/\r$//' $C/vncserver@.service | sudo tee /etc/systemd/system/vncserver@.service >/dev/null
sed 's/\r$//' $C/novnc.service      | sudo tee /etc/systemd/system/novnc.service >/dev/null
sudo systemctl daemon-reload
sudo systemctl enable --now vncserver@:1.service
sudo systemctl enable --now novnc.service
sleep 8
systemctl is-active vncserver@:1 novnc
systemctl is-enabled vncserver@:1 novnc
ss -tlnp | grep -E ':5901 |:6080 '
for p in xfce4-session xfwm4 xfce4-panel xfdesktop; do printf '%-14s %s\n' $p "$(pgrep -u diop -x $p)"; done
