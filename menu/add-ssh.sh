#!/bin/bash
DOMAIN="$(cat /etc/gratis/domain 2>/dev/null)"
IP="$(wget --prefer-family=IPv4 --timeout=15 --tries=3 -qO- api.ipify.org)"
read -rp "Username: " user
[ -z "$user" ] && { echo "Username gratis."; exit 1; }
id "$user" >/dev/null 2>&1 && { echo "User $user sudah ada."; exit 1; }
read -rp "Password: " pass
read -rp "Masa aktif (hari): " days
read -rp "Limit IP: " iplimit
iplimit="${iplimit:-0}"
read -rp "Limit kuota GB: " quota
quota="${quota:-0}"
days="${days:-30}"
exp="$(date -d "+$days days" +%Y-%m-%d)"
useradd -m -s /bin/false -e "$exp" "$user"
echo "$user:$pass" | chpasswd
mkdir -p /etc/gratis/limit-ip
echo "$iplimit" > "/etc/gratis/limit-ip/ssh-$user"
mkdir -p /etc/gratis/quota
echo "$quota" > "/etc/gratis/quota/ssh-$user"
clear
echo "=========================================="
echo "         AKUN SSH WEBSOCKET"
echo "=========================================="
echo "Host/IP  : ${DOMAIN:-$IP}"
echo "Username : $user"
echo "Password : $pass"
echo "Expired  : $exp"
echo "Limit IP : $iplimit"
echo "Kuota    : $quota GB"
echo "------------------------------------------"
echo "Port SSH     : 22, 2222, 777, 888"
echo "Port Dropbear: 109, 143, 442, 1099"
echo "Port Dropbear: 109, 143"
echo "Port WS NTLS : 80, 81, 8000, 8080, 8880, 2052, 2082, 2086, 2095"
echo "Port WS TLS  : 443, 8443, 2053, 2083, 2087, 2096"
echo "Path         : /ssh"
echo "------------------------------------------"
echo "Payload WS:"
echo "GET /ssh HTTP/1.1[crlf]Host: ${DOMAIN:-$IP}[crlf]Upgrade: websocket[crlf][crlf]"
NS="$(cat /etc/gratis/slowdns/ns-domain 2>/dev/null)"
PUB="$(cat /etc/gratis/slowdns/server.pub 2>/dev/null)"
if [ -n "$NS" ] && [ -n "$PUB" ]; then
    echo "------------------------------------------"
    echo "SlowDNS NS    : $NS"
    echo "SlowDNS Pubkey: $PUB"
fi
NS="$(cat /etc/gratis/slowdns/ns-domain 2>/dev/null)"
PUB="$(cat /etc/gratis/slowdns/server.pub 2>/dev/null)"
if [ -n "$NS" ]; then
    echo "NS Domain  : $NS"
    echo "SlowDNS Key: $PUB"
    echo "DNS Resolver SlowDNS: 8.8.8.8, 1.1.1.1, 9.9.9.9, 208.67.222.222, 94.140.14.14, 77.88.8.8, 8.26.56.26, 1.0.0.2"
fi
echo "=========================================="

openvpn add "$user" "$pass"
command -v notify-telegram >/dev/null && notify-telegram "Akun SSH baru: $user, expired $exp ($(hostname))"
