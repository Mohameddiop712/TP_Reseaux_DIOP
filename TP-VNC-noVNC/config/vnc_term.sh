#!/bin/bash
# Ouvre un terminal XFCE dans la session VNC :1, ex??cute un script de d??monstration,
# attend que la fen??tre soit affich??e puis la met au premier plan.
# Usage : vnc_term.sh <script_demo> <geometrie COLSxLIGNES+X+Y>
SCRIPT="$1"; GEOM="${2:-110x24+60+110}"; FONT="${3:-DejaVu Sans Mono 8}"
export DISPLAY=:1 GDK_BACKEND=x11
unset WAYLAND_DISPLAY
pkill -u diop -x xfce4-terminal; sleep 1
setsid nohup xfce4-terminal --disable-server --geometry="$GEOM" --font="$FONT" --title="Terminal - diop@srv-vnc" \
  -x bash -c "bash $SCRIPT; exec bash --norc -i" > ~/tp/term.log 2>&1 &
WID=$(timeout 20 xdotool search --sync --name 'Terminal - diop@srv-vnc' | head -1)
echo "fenetre: $WID"
[ -n "$WID" ] && xdotool windowactivate --sync "$WID" 2>/dev/null; sleep 2
