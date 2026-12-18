#!/bin/bash
# add-vmess - buat akun VMess WS (TLS 443 + non-TLS 80)
. /usr/sbin/xray-common
clear
ask_user_days
save_ip_limit vmess
uuid="$(cat /proc/sys/kernel/random/uuid)"
xray_add_client vmess-grpc "{\"id\":\"$uuid\",\"alterId\":0,\"email\":\"$email\"}"
xray_add_client vmess-ws "{\"id\":\"$uuid\",\"alterId\":0,\"email\":\"$email\"}"

link_tls="vmess://$(printf '{"v":"2","ps":"%s","add":"%s","port":"443","id":"%s","aid":"0","net":"ws","type":"none","host":"%s","path":"/vmess","tls":"tls","sni":"%s"}' "$user" "$DOMAIN" "$uuid" "$DOMAIN" "$DOMAIN" | base64 -w0)"
link_ntls="vmess://$(printf '{"v":"2","ps":"%s","add":"%s","port":"80","id":"%s","aid":"0","net":"ws","type":"none","host":"%s","path":"/vmess","tls":"none"}' "$user" "$DOMAIN" "$uuid" "$DOMAIN" | base64 -w0)"

clear
echo "=========================================="
echo "              AKUN VMESS                  "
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
echo "UUID     : $uuid"
echo "Expired  : $exp"
echo "Limit IP : ${iplimit}"
echo "Kuota    : ${quota} GB"
echo "AlterId  : 0"
echo "Security : auto"
echo "Network  : ws / grpc"
echo "Path WS  : /vmess"
echo "ServiceName gRPC: vmess-grpc"
echo "Port TLS : 443"
echo "Port NTLS: 80"
echo "------------------------------------------"
echo "Link TLS : $link_tls"
echo "------------------------------------------"
echo "Link NTLS: $link_ntls"
link_grpc_tls="vmess://$(printf '{"v":"2","ps":"%s-grpc","add":"%s","port":"443","id":"%s","aid":"0","net":"grpc","type":"none","host":"%s","path":"vmess-grpc","tls":"tls","sni":"%s"}' "$user" "$DOMAIN" "$uuid" "$DOMAIN" "$DOMAIN" | base64 -w0)"
echo "------------------------------------------"
echo "Link gRPC TLS : $link_grpc_tls"
echo "------------------------------------------"
if [ -n "$NS" ] && [ -n "$PUB" ]; then
    link_slowdns="vmess://$(printf '{"v":"2","ps":"%s-slowdns","add":"%s","port":"80","id":"%s","aid":"0","scy":"auto","net":"ws","type":"none","host":"%s","path":"/vmess","tls":"none","slowdns":"%s","slowdnskey":"%s"}' "$user" "$DOMAIN" "$uuid" "$DOMAIN" "$NS" "$PUB" | base64 -w0)"
    echo "------------------------------------------"
    echo "Link SlowDNS: $link_slowdns"
fi
echo "=========================================="

command -v notify-telegram >/dev/null && notify-telegram "Akun VMESS baru: $user, expired $exp ($(hostname))"
bash /usr/sbin/auto-backup-github 2>/dev/null || true
