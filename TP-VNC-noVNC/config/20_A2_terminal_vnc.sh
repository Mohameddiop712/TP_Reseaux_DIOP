#!/bin/bash
# Ouvre un terminal XFCE dans la session VNC :1 et y exécute "ip a"
unset WAYLAND_DISPLAY
export DISPLAY=:1
xdpyinfo 2>/dev/null | grep dimensions
setsid nohup xfce4-terminal --disable-server --geometry=95x28+330+120 \
  --title="Terminal - diop@srv-vnc" \
  -x bash -c 'PS1="\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ "; echo -e "\e[1;32mdiop@srv-vnc\e[0m:\e[1;34m~\e[0m\$ ip a"; ip a; exec bash --norc -i' \
  >/dev/null 2>&1 &
sleep 2
pgrep -a xfce4-terminal
