#!/bin/bash
# menu-ss - submenu SHADOWSOCKS
while true; do
    clear
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[42m           ∆ SHADOWSOCKS MANAGER ∆           \033[0m"
    echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
    echo -e "\033[1;93m╔══════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;93m║\033[0m  \033[1;32m1.\033[0m CREATE ACCOUNT SHADOWSOCKS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m2.\033[0m DELETE ACCOUNT SHADOWSOCKS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m3.\033[0m LIST ACCOUNT SHADOWSOCKS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m4.\033[0m CEK LOGIN SHADOWSOCKS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m5.\033[0m RENEW ACCOUNT SHADOWSOCKS"
    echo -e "\033[1;93m║\033[0m  \033[1;32m6.\033[0m TRIAL ACCOUNT SHADOWSOCKS"
    echo -e "\033[1;93m║\033[0m  \033[1;31m0.\033[0m BACK"
    echo -e "\033[1;93m╚══════════════════════════════════════════╝\033[0m"
    read -rp "Select menu [0-6]: " opt
    case "$opt" in
        1) add-ss ;;
        2) del-xray ss ;;
        3) list-xray ss ;;
        4) cek-login ss ;;
        5) renew-akun ss ;;
        6) trial-akun ss ;;
        0) exit 0 ;;
        *) echo "Pilihan tidak dikenal." ;;
    esac
    echo
    read -rp "Tekan Enter untuk kembali..." _
done
