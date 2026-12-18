#!/bin/bash
# add-trojan - buat akun Trojan WS (TLS 443)
. /usr/sbin/xray-common
clear
ask_user_days
save_ip_limit trojan
pass="$(cat /proc/sys/kernel/random/uuid)"
xray_add_client trojan-grpc "{\"password\":\"$pass\",\"email\":\"$email\"}"
xray_add_client trojan-ws "{\"password\":\"$pass\",\"email\":\"$email\"}"

clear
echo "=========================================="
echo "              AKUN TROJAN                 "
echo "=========================================="
NS="$(cat /etc/gratis/slowdns/ns-domain 2>/dev/null)"
PUB="$(cat /etc/gratis/slowdns/server.pub 2>/dev/null)"
if [ -n "$NS" ]; then
    echo "NS Domain  : $NS"
    echo "SlowDNS Key: $PUB"
    echo "DNS Resolver: 8.8.8.8"
    echo "------------------------------------------"
fi
echo "Host     : $DOMAIN"
echo "Username : $user"
echo "Password : $pass"
echo "Expired  : $exp"
echo "Limit IP : ${iplimit}"
echo "Kuota    : ${quota} GB"
echo "Network  : ws / grpc"
echo "Path WS  : /trojan-ws"
echo "ServiceName gRPC: trojan-grpc"
echo "Port TLS : 443"
echo "------------------------------------------"
echo "Link TLS : trojan://$pass@$DOMAIN:443?path=/trojan-ws&security=tls&type=ws&host=$DOMAIN&sni=$DOMAIN#$user"
echo "------------------------------------------"
echo "Link gRPC TLS: trojan://$pass@$DOMAIN:443?mode=gun&security=tls&type=grpc&serviceName=trojan-grpc&sni=$DOMAIN#$user-grpc"
if [ -n "$NS" ] && [ -n "$PUB" ]; then
    echo "------------------------------------------"
    echo "Link SlowDNS: trojan://$pass@$DOMAIN:80?path=/trojan-ws&security=none&type=ws&host=$DOMAIN&slowdns=$NS&slowdnskey=$PUB#$user-slowdns"
fi
echo "=========================================="

command -v notify-telegram >/dev/null && notify-telegram "Akun TROJAN baru: $user, expired $exp ($(hostname))"
bash /usr/sbin/auto-backup-github 2>/dev/null || true
