#!/bin/bash
# menu-vless - submenu VLESS
while true; do
    clear
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[42m           ∆ VLESS MANAGER ∆           \033[0m"
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[1;93m╔══════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;93m║\033[0m  \033[1;32m1.\033[0m CREATE ACCOUNT VLESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m2.\033[0m DELETE ACCOUNT VLESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m3.\033[0m LIST ACCOUNT VLESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m4.\033[0m CEK LOGIN VLESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m5.\033[0m RENEW ACCOUNT VLESS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m6.\033[0m TRIAL ACCOUNT VLESS"
    echo -e "\033[1;93m║\033[0m  \033[1;31m0.\033[0m BACK"
    echo -e "\033[1;93m╚══════════════════════════════════════════╝\033[0m"
    read -rp "Select menu [0-6]: " opt
    case "$opt" in
        1) add-vless ;;
        2) del-xray vless ;;
        3) list-xray vless ;;
        4) cek-login vless ;;
        5) renew-akun vless ;;
        6) trial-akun vless ;;
        0) exit 0 ;;
        *) echo "Pilihan tidak dikenal." ;;
    esac
    echo
    read -rp "Tekan Enter untuk kembali..." _
done
