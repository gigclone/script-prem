#!/bin/bash
# xray-changer - ganti versi Xray core memakai installer resmi XTLS.
# Config dan akun tidak disentuh.
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ XRAYCORE CHANGER ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
xray version 2>/dev/null | head -1
echo
echo " 1. Update ke versi terbaru"
echo " 2. Pasang versi tertentu (contoh: v25.1.1)"
echo " 0. Batal"
read -rp "Select menu [0-2]: " opt
case "$opt" in
    1) bash -c "$(curl -L --happy-eyeballs-timeout-ms 200 https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install ;;
    2) read -rp "Versi (vX.Y.Z): " ver
       [ -n "$ver" ] || exit 1
       bash -c "$(curl -L --happy-eyeballs-timeout-ms 200 https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install --version "$ver" ;;
    *) exit 0 ;;
esac
systemctl restart xray
xray version | head -1
echo "Xray $(systemctl is-active xray)."
