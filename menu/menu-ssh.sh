#!/bin/bash
# menu-ssh - submenu SSH
while true; do
    clear
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[42m           ∆ SSH MANAGER ∆           \033[0m"
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[1;93m╔══════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;93m║\033[0m  \033[1;32m1.\033[0m CREATE ACCOUNT SSH"
    echo -e "\033[1;93m║\033[0m  \033[1;32m2.\033[0m DELETE ACCOUNT SSH"
    echo -e "\033[1;93m║\033[0m  \033[1;32m3.\033[0m LIST ACCOUNT SSH"
    echo -e "\033[1;93m║\033[0m  \033[1;32m4.\033[0m CEK LOGIN SSH"
    echo -e "\033[1;93m║\033[0m  \033[1;32m5.\033[0m RENEW ACCOUNT SSH"
    echo -e "\033[1;93m║\033[0m  \033[1;32m6.\033[0m TRIAL ACCOUNT SSH"
    echo -e "\033[1;93m║\033[0m  \033[1;31m0.\033[0m BACK"
    echo -e "\033[1;93m╚══════════════════════════════════════════╝\033[0m"
    read -rp "Select menu [0-6]: " opt
    case "$opt" in
        1) add-ssh ;;
        2) del-ssh ;;
        3) list-ssh ;;
        4) cek-login ssh ;;
        5) renew-akun ssh ;;
        6) trial-akun ssh ;;
        0) exit 0 ;;
        *) echo "Pilihan tidak dikenal." ;;
    esac
    echo
    read -rp "Tekan Enter untuk kembali..." _
done
