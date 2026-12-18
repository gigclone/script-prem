#!/bin/bash
# add-ss - buat akun Shadowsocks WS (aes-128-gcm, TLS 443 + non-TLS 80)
. /usr/sbin/xray-common
clear
ask_user_days
save_ip_limit ss
pass="$(cat /proc/sys/kernel/random/uuid)"
method="aes-128-gcm"
xray_add_client ss-grpc "{\"method\":\"$method\",\"password\":\"$pass\",\"email\":\"$email\"}"
xray_add_client ss-ws "{\"method\":\"$method\",\"password\":\"$pass\",\"email\":\"$email\"}"
auth="$(printf '%s:%s' "$method" "$pass" | base64 -w0)"

clear
echo "=========================================="
echo "           AKUN SHADOWSOCKS               "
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
echo "Method   : $method"
echo "Password : $pass"
echo "Expired  : $exp"
echo "Limit IP : ${iplimit}"
echo "Kuota    : ${quota} GB"
echo "Network  : ws / grpc"
echo "Path WS  : /ss-ws"
echo "ServiceName gRPC: ss-grpc"
echo "Port TLS : 443"
echo "Port NTLS: 80"
echo "------------------------------------------"
echo "Link TLS : ss://$auth@$DOMAIN:443?path=/ss-ws&security=tls&type=ws&host=$DOMAIN&sni=$DOMAIN#$user"
echo "------------------------------------------"
echo "Link NTLS: ss://$auth@$DOMAIN:80?path=/ss-ws&security=none&type=ws&host=$DOMAIN#$user"
echo "------------------------------------------"
echo "Link gRPC TLS : ss://$auth@$DOMAIN:443?mode=gun&security=tls&type=grpc&serviceName=ss-grpc&sni=$DOMAIN#$user-grpc"
echo "------------------------------------------"
if [ -n "$NS" ] && [ -n "$PUB" ]; then
    echo "------------------------------------------"
    echo "Link SlowDNS: ss://$auth@$DOMAIN:80?path=/ss-ws&security=none&type=ws&host=$DOMAIN&slowdns=$NS&slowdnskey=$PUB#$user-slowdns"
fi
echo "=========================================="

command -v notify-telegram >/dev/null && notify-telegram "Akun SS baru: $user, expired $exp ($(hostname))"
bash /usr/sbin/auto-backup-github 2>/dev/null || true
