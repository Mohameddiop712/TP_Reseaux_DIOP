#!/bin/bash
# Script affiché dans le terminal de la session VNC pendant le test noVNC
p() { echo -e "\e[1;32mdiop@srv-vnc\e[0m:\e[1;34m~\e[0m\$ $1"; eval "$1"; }
p "sudo ss -tlnp '( sport = :6080 )'"
p "sudo ss -tnp state established '( dport = :5901 )'"
