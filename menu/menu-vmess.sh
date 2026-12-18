#!/bin/bash
# menu-vmess - submenu VMESS
while true; do
    clear
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[42m           ∆ VMESS MANAGER ∆           \033[0m"
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[1;93m╔══════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;93m║\033[0m  \033[1;32m1.\033[0m CREATE ACCOUNT VMESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m2.\033[0m DELETE ACCOUNT VMESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m3.\033[0m LIST ACCOUNT VMESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m4.\033[0m CEK LOGIN VMESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m5.\033[0m RENEW ACCOUNT VMESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m6.\033[0m TRIAL ACCOUNT VMESS"
    echo -e "\033[1;93m║\033[0m  \033[1;31m0.\033[0m BACK"
    echo -e "\033[1;93m╚══════════════════════════════════════════╝\033[0m"
    read -rp "Select menu [0-6]: " opt
    case "$opt" in
        1) add-vmess ;;
        2) del-xray vmess ;;
        3) list-xray vmess ;;
        4) cek-login vmess ;;
        5) renew-akun vmess ;;
        6) trial-akun vmess ;;
        0) exit 0 ;;
        *) echo "Pilihan tidak dikenal." ;;
    esac
    echo
    read -rp "Tekan Enter untuk kembali..." _
done
