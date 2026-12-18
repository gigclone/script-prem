#!/bin/bash
# openvpn - OpenVPN server auth username/password (PAM) + akun
# Pakai: openvpn install | openvpn add <user> <password>
case "$1" in
install)
    export DEBIAN_FRONTEND=noninteractive
    apt-get install -y openvpn easy-rsa >/dev/null 2>&1
    mkdir -p /etc/openvpn/server
    if [ ! -f /etc/openvpn/server/ca.crt ]; then
        rm -rf /tmp/easyrsa && make-cadir /tmp/easyrsa >/dev/null 2>&1
        cd /tmp/easyrsa || exit 1
        ./easyrsa --batch init-pki >/dev/null 2>&1
        ./easyrsa --batch build-ca nopass >/dev/null 2>&1
        ./easyrsa --batch gen-req server nopass >/dev/null 2>&1
        ./easyrsa --batch sign-req server server >/dev/null 2>&1
        ./easyrsa gen-dh >/dev/null 2>&1
        cp pki/ca.crt pki/issued/server.crt pki/private/server.key pki/dh.pem /etc/openvpn/server/
        openvpn --genkey secret /etc/openvpn/server/ta.key
        cd - >/dev/null
    fi
    iface="$(ip route show default | awk '{print $5; exit}')"
    cat > /etc/openvpn/server/server.conf <<EOF
port 1194
proto udp
dev tun
ca ca.crt
cert server.crt
key server.key
dh dh.pem
tls-auth ta.key 0
server 10.8.0.0 255.255.255.0
push "redirect-gateway def1 bypass-dhcp"
push "dhcp-option DNS 8.8.8.8"
keepalive 10 120
plugin /usr/lib/x86_64-linux-gnu/openvpn/plugins/openvpn-plugin-auth-pam.so login
verify-client-cert none
username-as-common-name
comp-lzo
persist-key
persist-tun
status /var/log/openvpn-status.log
verb 3
EOF
    sysctl -w net.ipv4.ip_forward=1 >/dev/null
    iptables -t nat -C POSTROUTING -s 10.8.0.0/24 -o "$iface" -j MASQUERADE 2>/dev/null \
        || iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o "$iface" -j MASQUERADE
    ufw allow 1194/udp >/dev/null 2>&1
    systemctl enable --now openvpn-server@server
    echo "OpenVPN aktif port 1194/udp (auth username/password akun SSH)."
    ;;
add)
    [ -f /etc/openvpn/server/server.conf ] || exit 0
    domain="$(cat /etc/gratis/domain 2>/dev/null)"
    echo "OpenVPN  : $domain port 1194/udp, login pakai username/password akun ini"
    ;;
esac
