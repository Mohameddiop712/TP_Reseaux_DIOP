#!/bin/bash
# Partie A.1 — mot de passe VNC (lu sur stdin, jamais écrit en clair)
# Equivalent non interactif de la commande "vncpasswd".
mkdir -p ~/.vnc
sed -e 's/^\xEF\xBB\xBF//' -e 's/\r$//' | head -1 | vncpasswd -f > ~/.vnc/passwd
chmod 600 ~/.vnc/passwd
ls -l ~/.vnc/passwd
