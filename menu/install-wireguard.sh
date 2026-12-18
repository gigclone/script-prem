#!/bin/bash
# install-wireguard - WireGuard server + buat client
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m          ∆ WIREGUARD ∆                 \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo " 1. Install WireGuard server"
echo " 2. Buat client WireGuard"
echo " 0. Batal"
read -rp "Pilih: " opt
case "$opt" in
1)
    export DEBIAN_FRONTEND=noninteractive
    apt-get install -y wireguard qrencode >/dev/null 2>&1 || apt-get install -y wireguard
    mkdir -p /etc/wireguard
    [ -f /etc/wireguard/server.key ] || { wg genkey > /etc/wireguard/server.key; chmod 600 /etc/wireguard/server.key; }
    pub="$(wg pubkey < /etc/wireguard/server.key)"
    iface="$(ip route show default | awk '{print $5; exit}')"
    cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
Address = 10.66.66.1/24
ListenPort = 51820
PrivateKey = $(cat /etc/wireguard/server.key)
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o $iface -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o $iface -j MASQUERADE
EOF
    chmod 600 /etc/wireguard/wg0.conf
    sysctl -w net.ipv4.ip_forward=1 >/dev/null
    grep -q '^net.ipv4.ip_forward=1' /etc/sysctl.conf || echo 'net.ipv4.ip_forward=1' >> /etc/sysctl.conf
    ufw allow 51820/udp >/dev/null 2>&1
    systemctl enable --now wg-quick@wg0
    echo "WireGuard aktif port 51820/udp. Server pubkey: $pub"
    ;;
2)
    [ -f /etc/wireguard/wg0.conf ] || { echo "Install server dulu (menu 1)."; exit 1; }
    read -rp "Nama client: " name
    [ -n "$name" ] || exit 1
    n=$(( $(grep -c '^\[Peer\]' /etc/wireguard/wg0.conf) + 2 ))
    priv="$(wg genkey)"; pub="$(echo "$priv" | wg pubkey)"
    spub="$(wg pubkey < /etc/wireguard/server.key)"
    domain="$(cat /etc/gratis/domain 2>/dev/null || hostname -I | awk '{print $1}')"
    cat >> /etc/wireguard/wg0.conf <<EOF

# $name
[Peer]
PublicKey = $pub
AllowedIPs = 10.66.66.$n/32
EOF
    systemctl restart wg-quick@wg0
    echo "=========================================="
    echo "[Interface]"
    echo "PrivateKey = $priv"
    echo "Address = 10.66.66.$n/32"
    echo "DNS = 8.8.8.8"
    echo ""
    echo "[Peer]"
    echo "PublicKey = $spub"
    echo "Endpoint = $domain:51820"
    echo "AllowedIPs = 0.0.0.0/0"
    echo "PersistentKeepalive = 25"
    echo "=========================================="
    command -v qrencode >/dev/null && printf '[Interface]\nPrivateKey = %s\nAddress = 10.66.66.%s/32\nDNS = 8.8.8.8\n[Peer]\nPublicKey = %s\nEndpoint = %s:51820\nAllowedIPs = 0.0.0.0/0\nPersistentKeepalive = 25\n' "$priv" "$n" "$spub" "$domain" | qrencode -t ansiutf8
    ;;
*) exit 0 ;;
esac
