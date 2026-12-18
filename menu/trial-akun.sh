#!/bin/bash
# trial-akun <proto> - akun trial 1 jam / 1 hari, otomatis terhapus
proto="${1:-vmess}"
. /usr/sbin/xray-common
clear
echo "=== TRIAL ${proto^^} ==="
echo "1. Trial 1 jam"
echo "2. Trial 1 hari"
read -rp "Pilih: " opt
case "$opt" in
1) secs=3600; label="1 jam" ;;
2) secs=86400; label="1 hari" ;;
*) echo "Pilihan tidak dikenal."; exit 1 ;;
esac
user="trial$(tr -dc 'a-z0-9' </dev/urandom | head -c 6)"
pass="$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 8)"
mkdir -p /etc/gratis/trial
until_epoch=$(( $(date +%s) + secs ))
exp="$(date -d "+1 day" +%Y-%m-%d)"
echo "=========================================="
echo "TRIAL ${proto^^} $label"
echo "Host     : $DOMAIN"
echo "Username : $user"
if [ "$proto" = "ssh" ]; then
    useradd -m -s /bin/false -e "$exp" "$user"
    echo "$user:$pass" | chpasswd
    echo "Password : $pass"
    echo "Port WS  : 80 / TLS 443, path /ssh"
elif [ "$proto" = "trojan" ]; then
    email="$user@$exp"
    mkdir -p /etc/gratis/expired; echo "$exp" > "/etc/gratis/expired/$user"
    xray_add_client trojan-grpc "{\"password\":\"$pass\",\"email\":\"$email\"}"
    xray_add_client trojan-ws "{\"password\":\"$pass\",\"email\":\"$email\"}"
    echo "Password : $pass"
    echo "Link TLS : trojan://$pass@$DOMAIN:443?path=%2Ftrojan-ws&security=tls&host=$DOMAIN&type=ws&sni=$DOMAIN#$user"
    echo "Link NTLS: trojan://$pass@$DOMAIN:80?path=%2Ftrojan-ws&security=none&host=$DOMAIN&type=ws#$user"
    echo "Link gRPC: trojan://$pass@$DOMAIN:443?mode=gun&security=tls&type=grpc&serviceName=trojan-grpc&sni=$DOMAIN#$user-grpc"
elif [ "$proto" = "ss" ]; then
    email="$user@$exp"
    mkdir -p /etc/gratis/expired; echo "$exp" > "/etc/gratis/expired/$user"
    xray_add_client ss-grpc "{\"method\":\"aes-128-gcm\",\"password\":\"$pass\",\"email\":\"$email\"}"
    xray_add_client ss-ws "{\"method\":\"aes-128-gcm\",\"password\":\"$pass\",\"email\":\"$email\"}"
    echo "Password : $pass (aes-128-gcm)"
    auth="$(printf 'aes-128-gcm:%s' "$pass" | base64 -w0)"
    echo "Link TLS : ss://$auth@$DOMAIN:443?path=/ss-ws&security=tls&type=ws&host=$DOMAIN&sni=$DOMAIN#$user"
    echo "Link NTLS: ss://$auth@$DOMAIN:80?path=/ss-ws&security=none&type=ws&host=$DOMAIN#$user"
    echo "Link gRPC: ss://$auth@$DOMAIN:443?mode=gun&security=tls&type=grpc&serviceName=ss-grpc&sni=$DOMAIN#$user-grpc"
else
    email="$user@$exp"
    mkdir -p /etc/gratis/expired; echo "$exp" > "/etc/gratis/expired/$user"
    uuid="$(cat /proc/sys/kernel/random/uuid)"
    if [ "$proto" = "vless" ]; then
        xray_add_client vless-grpc "{\"id\":\"$uuid\",\"email\":\"$email\"}"
        xray_add_client vless-ws "{\"id\":\"$uuid\",\"email\":\"$email\"}"
        echo "UUID     : $uuid"
        echo "Link TLS : vless://$uuid@$DOMAIN:443?path=/vless&security=tls&encryption=none&type=ws&host=$DOMAIN&sni=$DOMAIN#$user"
        echo "Link NTLS: vless://$uuid@$DOMAIN:80?path=/vless&security=none&encryption=none&type=ws&host=$DOMAIN#$user"
        echo "Link gRPC: vless://$uuid@$DOMAIN:443?mode=gun&security=tls&encryption=none&type=grpc&serviceName=vless-grpc&sni=$DOMAIN#$user-grpc"
    else
        xray_add_client vmess-grpc "{\"id\":\"$uuid\",\"alterId\":0,\"email\":\"$email\"}"
        xray_add_client vmess-ws "{\"id\":\"$uuid\",\"alterId\":0,\"email\":\"$email\"}"
        link_tls="vmess://$(printf '{"v":"2","ps":"%s","add":"%s","port":"443","id":"%s","aid":"0","scy":"auto","net":"ws","type":"none","host":"%s","path":"/vmess","tls":"tls","sni":"%s"}' "$user" "$DOMAIN" "$uuid" "$DOMAIN" "$DOMAIN" | base64 -w0)"
        link_ntls="vmess://$(printf '{"v":"2","ps":"%s","add":"%s","port":"80","id":"%s","aid":"0","scy":"auto","net":"ws","type":"none","host":"%s","path":"/vmess","tls":"none","sni":""}' "$user" "$DOMAIN" "$uuid" "$DOMAIN" | base64 -w0)"
        link_grpc="vmess://$(printf '{"v":"2","ps":"%s-grpc","add":"%s","port":"443","id":"%s","aid":"0","scy":"auto","net":"grpc","type":"gun","host":"","path":"vmess-grpc","tls":"tls","sni":"%s"}' "$user" "$DOMAIN" "$uuid" "$DOMAIN" | base64 -w0)"
        echo "UUID     : $uuid"
        echo "Link TLS : $link_tls"
        echo "Link NTLS: $link_ntls"
        echo "Link gRPC: $link_grpc"
    fi
fi
echo "$until_epoch" > "/etc/gratis/trial/$proto-$user"
NS="$(cat /etc/gratis/slowdns/ns-domain 2>/dev/null)"
PUB="$(cat /etc/gratis/slowdns/server.pub 2>/dev/null)"
if [ -n "$NS" ]; then
    echo "NS Domain  : $NS"
    echo "SlowDNS Key: $PUB"
    echo "DNS Resolver SlowDNS: 8.8.8.8, 1.1.1.1, 9.9.9.9, 208.67.222.222, 94.140.14.14, 77.88.8.8, 8.26.56.26, 1.0.0.2"
fi
echo "Berakhir : $(date -d "@$until_epoch" '+%F %T')"
echo "=========================================="
