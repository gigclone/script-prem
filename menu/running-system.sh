#!/bin/bash
# running-system - status semua service
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ RUNNING SYSTEM ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
for svc in ssh dropbear ssh-ws xray nginx fail2ban cron vnstat; do
    if systemctl is-active --quiet "$svc" 2>/dev/null; then
        printf " %-14s : \033[1;32mRUNNING\033[0m\n" "$svc"
    else
        printf " %-14s : \033[1;31mSTOPPED\033[0m\n" "$svc"
    fi
done
