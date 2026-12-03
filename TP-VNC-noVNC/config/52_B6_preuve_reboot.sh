#!/bin/bash
p() { echo -e "\e[1;32mdiop@srv-vnc\e[0m:\e[1;34m~\e[0m\$ $1"; eval "$1"; }
p "uptime -p"
p "systemctl is-active vncserver@:1 novnc"
