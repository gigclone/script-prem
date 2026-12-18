#!/bin/bash
# port-info - daftar port layanan
DOMAIN="$(cat /etc/gratis/domain 2>/dev/null || echo -)"
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ PORT VPS INFO ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo " Domain              : $DOMAIN"
echo " OpenSSH             : 22, 2222, 777, 888"
echo " Dropbear            : 109, 143, 442, 1099"
echo " SSH WebSocket NTLS  : 80 (path /ssh)"
echo " SSH WebSocket TLS   : 443 (path /ssh)"
echo " VMess WS NTLS/TLS   : 80 / 443 (path /vmess)"
echo " VLESS WS NTLS/TLS   : 80 / 443 (path /vless)"
echo " Trojan WS TLS       : 443 (path /trojan-ws)"
echo " Shadowsocks NTLS/TLS: 80 / 443 (path /ss-ws)"
echo " VMess gRPC          : 443 (serviceName vmess-grpc)"
echo " VLESS gRPC          : 443 (serviceName vless-grpc)"
echo " Trojan gRPC         : 443 (serviceName trojan-grpc)"
echo " Shadowsocks gRPC    : 443 (serviceName ss-grpc)"
echo "------------------------------------------"
ss -tlnp 2>/dev/null | grep -E ':(22|80|109|143|443) ' || ss -tln | grep -E ':(22|80|109|143|443) '
