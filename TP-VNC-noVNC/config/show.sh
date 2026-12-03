#!/bin/bash
# Affiche puis exécute chaque commande d'un fichier "démo" (une commande par ligne),
# comme si elle était tapée dans le terminal, pour les captures d'écran.
# Usage : show.sh <fichier_demo> <titre_fenetre> <fichier_marqueur>
DEMO="$1"; TITLE="$2"; MARK="$3"
printf '\e]0;%s\a' "$TITLE"
# évite que les applis lancées dans la session VNC s'affichent aussi sur Windows via WSLg
unset WAYLAND_DISPLAY
sleep 2            # laisse le temps à PowerShell de redimensionner la fenêtre
clear
cd ~
while IFS= read -r cmd || [ -n "$cmd" ]; do
  [ -z "$cmd" ] && continue
  case "$cmd" in \#*) continue;; esac
  d="${PWD/#$HOME/\~}"
  printf '\e[1;32m%s@%s\e[0m:\e[1;34m%s\e[0m$ %s\n' "$USER" "$(hostname)" "$d" "$cmd"
  eval "$cmd"
done < "$DEMO"
d="${PWD/#$HOME/\~}"
printf '\e[1;32m%s@%s\e[0m:\e[1;34m%s\e[0m$ ' "$USER" "$(hostname)" "$d"
[ -n "$MARK" ] && touch "$MARK"
sleep 600
