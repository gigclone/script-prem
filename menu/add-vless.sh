#!/bin/bash
# add-vless - buat akun VLESS WS (TLS 443 + non-TLS 80)
. /usr/sbin/xray-common
clear
ask_user_days
save_ip_limit vless
uuid="$(cat /proc/sys/kernel/random/uuid)"
xray_add_client vless-grpc "{\"id\":\"$uuid\",\"email\":\"$email\"}"
xray_add_client vless-ws "{\"id\":\"$uuid\",\"email\":\"$email\"}"

clear
echo "=========================================="
echo "              AKUN VLESS                  "
echo "=========================================="
echo "Host     : $DOMAIN"
echo "Username : $user"
echo "UUID     : $uuid"
echo "Expired  : $exp"
echo "Limit IP : ${iplimit}"
echo "Kuota    : ${quota} GB"
echo "Encryption: none"
echo "Network  : ws / grpc"
echo "Path WS  : /vless"
echo "ServiceName gRPC: vless-grpc"
echo "Port TLS : 443"
echo "Port NTLS: 80"
echo "------------------------------------------"
echo "Link TLS : vless://$uuid@$DOMAIN:443?path=/vless&security=tls&encryption=none&type=ws&host=$DOMAIN&sni=$DOMAIN#$user"
echo "------------------------------------------"
echo "Link NTLS: vless://$uuid@$DOMAIN:80?path=/vless&security=none&encryption=none&type=ws&host=$DOMAIN#$user"
echo "------------------------------------------"
echo "Link gRPC TLS : vless://$uuid@$DOMAIN:443?mode=gun&security=tls&encryption=none&type=grpc&serviceName=vless-grpc&sni=$DOMAIN#$user-grpc"
echo "------------------------------------------"
NS="$(cat /etc/gratis/slowdns/ns-domain 2>/dev/null)"
PUB="$(cat /etc/gratis/slowdns/server.pub 2>/dev/null)"
if [ -n "$NS" ] && [ -n "$PUB" ]; then
    echo "------------------------------------------"
    echo "Link SlowDNS: vless://$uuid@$DOMAIN:80?path=/vless&security=none&encryption=none&type=ws&host=$DOMAIN&slowdns=$NS&slowdnskey=$PUB#$user-slowdns"
    echo "DNS Resolver SlowDNS (coba satu-satu di aplikasi):"
    echo "  8.8.8.8, 8.8.4.4 (Google)"
    echo "  1.1.1.1, 1.0.0.1 (Cloudflare)"
    echo "  9.9.9.9, 149.112.112.112 (Quad9)"
    echo "  208.67.222.222, 208.67.220.220 (OpenDNS)"
    echo "  94.140.14.14, 94.140.15.15 (AdGuard)"
    echo "  77.88.8.8, 77.88.8.1 (Yandex)"
    echo "  8.26.56.26, 8.20.247.20 (Comodo)"
    echo "  1.0.0.2, 1.1.1.2 (Cloudflare Malware)"
fi
NS="$(cat /etc/gratis/slowdns/ns-domain 2>/dev/null)"
PUB="$(cat /etc/gratis/slowdns/server.pub 2>/dev/null)"
if [ -n "$NS" ]; then
    echo "NS Domain  : $NS"
    echo "SlowDNS Key: $PUB"
    echo "DNS Resolver SlowDNS: 8.8.8.8, 1.1.1.1, 9.9.9.9, 208.67.222.222, 94.140.14.14, 77.88.8.8, 8.26.56.26, 1.0.0.2"
fi
echo "=========================================="

reality add "$user" "$uuid" "$exp"
command -v notify-telegram >/dev/null && notify-telegram "Akun VLESS baru: $user, expired $exp ($(hostname))"
