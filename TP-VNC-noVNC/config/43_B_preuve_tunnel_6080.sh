#!/bin/bash
# Preuve : la connexion WebSocket recue par websockify (6080) provient de sshd (tunnel)
p() { echo -e "\e[1;32mdiop@srv-vnc\e[0m:\e[1;34m~\e[0m\$ $1"; eval "$1"; }
p "sudo ss -tnp state established '( sport = :6080 )'"
p "sudo ss -tnp state established '( dport = :6080 )'"
p "sudo grep -E 'sshd\[[0-9]+\]: Accepted' /var/log/auth.log | tail -1"
