#!/bin/bash
# gratis - auto install SSH WebSocket + Xray (file terpisah-pisah)
REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/gigclone/script-prem/main}"
export REPO_RAW
[ "$(id -u)" = "0" ] || { echo "Jalankan sebagai root."; exit 1; }
mkdir -p /etc/gratis
wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O /etc/gratis/common.sh "$REPO_RAW/lib/common.sh?v=$(date +%s)" || { echo "Gagal unduh lib/common.sh"; exit 1; }
source /etc/gratis/common.sh
require_root
# gerbang ijin
IJIN_URL="https://raw.githubusercontent.com/gigclone/ijin/main/ijin.txt"
read -rp "Masukkan nama ijin: " IJIN_NAMA
IJIN_IP="$(wget --prefer-family=IPv4 -qO- -T 10 https://api.ipify.org || hostname -I | awk '{print $1}')"
IJIN_LIST="$(wget --prefer-family=IPv4 -qO- -T 15 "$IJIN_URL?v=$(date +%s)")"
[ -n "$IJIN_LIST" ] || { echo "Gagal mengambil daftar ijin. Install dibatalkan."; exit 1; }
IJIN_EXP="$(printf '%s\n' "$IJIN_LIST" | awk -F'|' -v n="$IJIN_NAMA" -v ip="$IJIN_IP" '$1 == n && $2 == ip {print $3}')"
[ -n "$IJIN_EXP" ] || { echo "Nama '$IJIN_NAMA' dengan IP $IJIN_IP tidak ada di daftar ijin. Install dibatalkan."; exit 1; }
[ "$(date +%Y-%m-%d)" \> "$IJIN_EXP" ] && { echo "Ijin expired $IJIN_EXP. Install dibatalkan."; exit 1; }
echo "$IJIN_NAMA" > /etc/gratis/ijin-nama; echo "$IJIN_EXP" > /etc/gratis/ijin-exp
if ! swapon --show 2>/dev/null | grep -q swapfile; then fallocate -l 2G /swapfile 2>/dev/null && chmod 600 /swapfile && mkswap /swapfile >/dev/null 2>&1 && swapon /swapfile 2>/dev/null && echo '/swapfile none swap sw 0 0' >> /etc/fstab; fi
while fuser /var/lib/apt/lists/lock >/dev/null 2>&1; do echo "Menunggu apt..."; sleep 5; done


TOTAL=9
STEP=0
START_ALL=$(date +%s)
step() { # step <judul> <modul>
    STEP=$((STEP + 1))
    local start end
    start=$(date +%s)
    echo ""
    echo -e "\e[1;93m╔══════════════════════════════════════════╗\e[0m"
    echo -e "\e[1;93m║\e[0m \e[1;32m[$STEP/$TOTAL]\e[0m $1"
    echo -e "\e[1;93m╚══════════════════════════════════════════╝\e[0m"
    run_module "$2"
    end=$(date +%s)
    echo -e "\e[1;32m✔ [$STEP/$TOTAL] $1 selesai\e[0m ($((end - start)) detik)"
}

clear
echo "=========================================="
echo "  KAMPRET DASAR - AUTO INSTALL"
echo "  SSH WebSocket + Xray"
echo "=========================================="
read -rp "NS domain SlowDNS (contoh ns-idn1.domainmu): " NS
export NS
read -rp "Domain (kosongkan jika tidak ada): " DOMAIN
echo "$DOMAIN" > /etc/gratis/domain
echo "Domain: ${DOMAIN:-(tanpa domain, SSL dilewati)}"

step "Install paket dasar"            01-packages.sh
step "Konfigurasi SSH + Dropbear"     02-ssh.sh
step "WebSocket proxy SSH"            03-websocket.sh
step "Nginx port 80"                  04-nginx.sh
step "Xray VMess/VLESS/Trojan/SS"     05-xray.sh
step "SSL Let's Encrypt port 443"     06-ssl.sh
step "Firewall"                       07-firewall.sh
step "Menu manager"                   08-menu.sh
STEP=$((STEP+1)); echo "[$STEP/$TOTAL] SlowDNS"; wget --prefer-family=IPv4 -q -O /tmp/slowdns-lib.sh "$REPO_RAW/slowdns/lib.sh?v=$(date +%s)"; wget --prefer-family=IPv4 -q -O /tmp/install-slowdns.sh "$REPO_RAW/slowdns/install-ssh-xray.sh?v=$(date +%s)"; NS="$NS" bash /tmp/install-slowdns.sh || echo "SlowDNS gagal, install dari menu 6"

STEP=$((STEP+1)); echo "[$STEP/$TOTAL] OpenVPN"; wget --prefer-family=IPv4 -q -O /tmp/openvpn.sh "$REPO_RAW/protocols/openvpn.sh?v=$(date +%s)"; bash /tmp/openvpn.sh || echo "OpenVPN gagal"
STEP=$((STEP+1)); echo "[$STEP/$TOTAL] WireGuard"; wget --prefer-family=IPv4 -q -O /tmp/install-wireguard.sh "$REPO_RAW/menu/install-wireguard.sh?v=$(date +%s)"; bash /tmp/install-wireguard.sh || echo "WireGuard gagal"
STEP=$((STEP+1)); echo "[$STEP/$TOTAL] UDP"; wget --prefer-family=IPv4 -q -O /tmp/install-udp.sh "$REPO_RAW/menu/install-udp.sh?v=$(date +%s)"; bash /tmp/install-udp.sh || echo "UDP gagal"
IP="$(wget --prefer-family=IPv4 --timeout=15 --tries=3 -qO- api.ipify.org)"
echo ""
echo "=========================================="
echo -e "  \e[1;32m✔ INSTALL SELESAI\e[0m (total $(( $(date +%s) - START_ALL )) detik)"
echo "=========================================="
echo "Domain/IP    : ${DOMAIN:-$IP}"
echo "Port SSH     : 22"
echo "Port Dropbear: 109, 143"
echo "Port WS NTLS : 80"
echo "Port WS TLS  : 443"
echo "Path SSH     : /ssh"
echo "Xray         : VMess/VLESS/Trojan/SS WS+gRPC 80/443"
echo "Menu         : ketik menu"
echo "=========================================="
systemctl is-active ssh nginx xray slowdns fail2ban openvpn wg-quick@wg0 udpgw || true
read -rp "Tekan Enter untuk reboot VPS..." _
reboot
