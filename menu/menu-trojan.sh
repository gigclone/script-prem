#!/bin/bash
# menu-trojan - submenu TROJAN
while true; do
    clear
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[42m           ∆ TROJAN MANAGER ∆           \033[0m"
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[1;93m╔══════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;93m║\033[0m  \033[1;32m1.\033[0m CREATE ACCOUNT TROJAN"
    echo -e "\033[1;93m║\033[0m  \033[1;32m2.\033[0m DELETE ACCOUNT TROJAN"
    echo -e "\033[1;93m║\033[0m  \033[1;32m3.\033[0m LIST ACCOUNT TROJAN"
    echo -e "\033[1;93m║\033[0m  \033[1;32m4.\033[0m CEK LOGIN TROJAN"
    echo -e "\033[1;93m║\033[0m  \033[1;32m5.\033[0m RENEW ACCOUNT TROJAN"
    echo -e "\033[1;93m║\033[0m  \033[1;32m6.\033[0m TRIAL ACCOUNT TROJAN"
    echo -e "\033[1;93m║\033[0m  \033[1;31m0.\033[0m BACK"
    echo -e "\033[1;93m╚══════════════════════════════════════════╝\033[0m"
    read -rp "Select menu [0-6]: " opt
    case "$opt" in
        1) add-trojan ;;
        2) del-xray trojan ;;
        3) list-xray trojan ;;
        4) cek-login trojan ;;
        5) renew-akun trojan ;;
        6) trial-akun trojan ;;
        0) exit 0 ;;
        *) echo "Pilihan tidak dikenal." ;;
    esac
    echo
    read -rp "Tekan Enter untuk kembali..." _
done
