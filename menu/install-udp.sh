#!/bin/bash
# install-udp - arahkan ke satu file install-udp.sh di repo UDP
# https://github.com/gigclone/UDP
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ INSTALL UDP ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
tmp="$(mktemp)"
if wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" \
    "https://raw.githubusercontent.com/gigclone/UDP/main/install-udp.sh?v=$(date +%s)" \
    && [ -s "$tmp" ]; then
    bash "$tmp"
else
    echo "Gagal unduh install-udp.sh dari repo UDP."
fi
rm -f "$tmp"
