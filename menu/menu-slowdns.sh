#!/bin/bash
# menu-slowdns - install SlowDNS terpisah (SSH saja / SSH + Xray)
clear
echo "=========================================="
echo "           INSTALL SLOWDNS"
echo "=========================================="
if [ -f /etc/gratis/slowdns/ns-domain ]; then
    echo "SlowDNS sudah terpasang."
    echo "NS Domain  : $(cat /etc/gratis/slowdns/ns-domain)"
    echo "SlowDNS Key: $(cat /etc/gratis/slowdns/server.pub 2>/dev/null)"
    echo "Status     : $(systemctl is-active slowdns 2>/dev/null)"
    echo "=========================================="
    echo " 1. Ganti NS Domain"
    echo " 0. Kembali"
    read -rp "Select menu [0-1]: " opt
    if [ "$opt" = "1" ]; then
        read -rp "NS domain baru: " NEWNS
        OLDNS=$(cat /etc/gratis/slowdns/ns-domain)
        echo "$NEWNS" > /etc/gratis/slowdns/ns-domain
        sed -i "s/$OLDNS/$NEWNS/g" /etc/systemd/system/slowdns.service
        systemctl daemon-reload; systemctl restart slowdns
        echo "NS diganti: $OLDNS -> $NEWNS"
        echo "Jangan lupa buat record NS $NEWNS di Cloudflare mengarah ke domain VPS."
    fi
    exit 0
fi
echo " 1. SlowDNS SSH saja"
echo " 2. SlowDNS SSH + Xray"
echo " 0. Batal"
read -rp "Select menu [0-2]: " opt
REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/gigclone/script-prem/main}"
case "$opt" in
    1) file=install-ssh.sh ;;
    2) file=install-ssh-xray.sh ;;
    *) exit 0 ;;
esac
tmp="$(mktemp)"
wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/slowdns/$file?v=$(date +%s)" \
    && [ -s "$tmp" ] || { echo "Gagal unduh slowdns/$file"; exit 1; }
bash "$tmp"; rm -f "$tmp"
