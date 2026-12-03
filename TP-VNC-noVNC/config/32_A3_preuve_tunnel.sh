#!/bin/bash
# Ouvre un terminal dans la session VNC :1 montrant la preuve du passage par SSH
unset WAYLAND_DISPLAY
export DISPLAY=:1
pkill -u diop -x xfce4-terminal
cat > ~/tp/preuve.sh <<'EOF'
p() { echo -e "\e[1;32mdiop@srv-vnc\e[0m:\e[1;34m~\e[0m\$ $1"; eval "$1"; }
p "sudo ss -tnp state established '( sport = :5901 )'"
p "sudo ss -tnp state established '( dport = :5901 )'"
p "sudo grep -E 'sshd\[[0-9]+\]: Accepted' /var/log/auth.log | tail -1"
EOF
setsid nohup xfce4-terminal --disable-server --geometry=150x16+40+110 \
  --title="Terminal - diop@srv-vnc" \
  -x bash -c 'bash ~/tp/preuve.sh; exec bash --norc -i' >/dev/null 2>&1 &
sleep 2; pgrep -a xfce4-terminal | cut -c1-60
