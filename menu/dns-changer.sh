#!/bin/bash
# dns-changer - ganti resolver /etc/resolv.conf
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ DNS CHANGER ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo "Resolver sekarang:"
grep nameserver /etc/resolv.conf
echo
echo " 1. Cloudflare  1.1.1.1 / 1.0.0.1"
echo " 2. Google      8.8.8.8 / 8.8.4.4"
echo " 3. Quad9       9.9.9.9 / 149.112.112.112"
echo " 4. Manual"
echo " 0. Batal"
read -rp "Select menu [0-4]: " opt
case "$opt" in
    1) ns1=1.1.1.1; ns2=1.0.0.1 ;;
    2) ns1=8.8.8.8; ns2=8.8.4.4 ;;
    3) ns1=9.9.9.9; ns2=149.112.112.112 ;;
    4) read -rp "Nameserver 1: " ns1; read -rp "Nameserver 2 (boleh gratis): " ns2 ;;
    *) exit 0 ;;
esac
[ -n "$ns1" ] || exit 1
cp /etc/resolv.conf /etc/resolv.conf.bak
{
    echo "nameserver $ns1"
    [ -n "$ns2" ] && echo "nameserver $ns2"
} > /etc/resolv.conf
echo "Resolver diganti. Cadangan lama: /etc/resolv.conf.bak"
getent hosts github.com >/dev/null && echo "Tes resolusi github.com: OK" || echo "Tes resolusi gagal, cek koneksi."
