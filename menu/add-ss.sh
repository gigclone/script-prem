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
NS="$(cat /etc/gratis/slowdns/ns-domain 2>/dev/null)"
PUB="$(cat /etc/gratis/slowdns/server.pub 2>/dev/null)"
if [ -n "$NS" ]; then
    echo "NS Domain  : $NS"
    echo "SlowDNS Key: $PUB"
    echo "DNS Resolver SlowDNS: 8.8.8.8, 1.1.1.1, 9.9.9.9, 208.67.222.222, 94.140.14.14, 77.88.8.8, 8.26.56.26, 1.0.0.2"
fi
echo "=========================================="

command -v notify-telegram >/dev/null && notify-telegram "Akun SS baru: $user, expired $exp ($(hostname))"
