#!/bin/bash
# slowdns/lib.sh - fungsi bersama install SlowDNS (dnstt)
# Dipakai slowdns/install-ssh.sh dan slowdns/install-ssh-xray.sh
source /etc/gratis/common.sh

slowdns_prompt_ns() {
    # NS diisi manual satu kali saat install SlowDNS
    NS="${NS:-}"
    while [ -z "$NS" ]; do
        read -rp "NS server SlowDNS (contoh: ns-idn2.pawangssh.my.id): " NS
    done
    echo "$NS" > /tmp/gratis-slowdns-ns
}

slowdns_build() {
    mkdir -p /etc/gratis/slowdns
    if [ ! -x /etc/gratis/slowdns/dnstt-server ]; then
        export DEBIAN_FRONTEND=noninteractive
        apt-get install -y git >/dev/null 2>&1 || true
        # dnstt butuh Go >= 1.21; Go apt lama terlalu tua, pakai Go resmi
        if ! go version 2>/dev/null | grep -qE 'go1\.(2[1-9]|[3-9][0-9])'; then
            log "Memasang Go resmi untuk build dnstt..."
            arch="$(dpkg --print-architecture)"
            wget --prefer-family=IPv4 --timeout=30 --tries=3 -q -O /tmp/go.tar.gz \
                "https://go.dev/dl/go1.23.4.linux-${arch}.tar.gz" || die "Gagal unduh Go"
            rm -rf /usr/local/go
            tar -C /usr/local -xzf /tmp/go.tar.gz
            rm -f /tmp/go.tar.gz
            export PATH="/usr/local/go/bin:$PATH"
        fi
        go version
        build="$(mktemp -d)"
        git clone -q https://www.bamsoftware.com/git/dnstt.git "$build/dnstt" \
            || die "Gagal clone source dnstt"
        (cd "$build/dnstt/dnstt-server" && go build -o /etc/gratis/slowdns/dnstt-server .) \
            || die "Build dnstt-server gagal"
        (cd "$build/dnstt/dnstt-client" && go build -o /etc/gratis/slowdns/dnstt-client .) \
            || die "Build dnstt-client gagal"
        rm -rf "$build"
    fi
    chmod +x /etc/gratis/slowdns/dnstt-server /etc/gratis/slowdns/dnstt-client
    # kunci server sekali saja, jangan diganti agar akun lama tetap valid
    if [ ! -f /etc/gratis/slowdns/server.key ]; then
        /etc/gratis/slowdns/dnstt-server -gen-key \
            -privkey-file /etc/gratis/slowdns/server.key \
            -pubkey-file /etc/gratis/slowdns/server.pub
        chmod 600 /etc/gratis/slowdns/server.key
    fi
}

# slowdns_service <target host:port> <mode>
slowdns_service() {
    local target="$1" mode="$2"
    NS="$(cat /tmp/gratis-slowdns-ns)"
    echo "$NS" > /etc/gratis/slowdns/ns-domain
    echo "$mode" > /etc/gratis/slowdns/mode
    cat > /etc/systemd/system/slowdns.service <<EOF
[Unit]
Description=SlowDNS dnstt-server (gratis $mode)
After=network.target nginx.service ssh.service

[Service]
Type=simple
ExecStartPre=/bin/sh -c "iptables -t nat -C PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null || iptables -t nat -A PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300"
ExecStartPre=/bin/sh -c "iptables -C INPUT -p udp --dport 53 -j ACCEPT 2>/dev/null || iptables -A INPUT -p udp --dport 53 -j ACCEPT"
ExecStartPre=/bin/sh -c "iptables -C INPUT -p udp --dport 5300 -j ACCEPT 2>/dev/null || iptables -A INPUT -p udp --dport 5300 -j ACCEPT"
ExecStart=/etc/gratis/slowdns/dnstt-server -mtu 512 -udp :5300 -privkey-file /etc/gratis/slowdns/server.key $NS $target
Restart=always
RestartSec=3
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
EOF
    iptables -t nat -C PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null \
        || iptables -t nat -A PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
    iptables -C INPUT -p udp --dport 5300 -j ACCEPT 2>/dev/null \
        || iptables -A INPUT -p udp --dport 5300 -j ACCEPT
    command -v ufw >/dev/null 2>&1 && ufw allow 53/udp >/dev/null || true
    command -v netfilter-persistent >/dev/null 2>&1 && netfilter-persistent save >/dev/null 2>&1 || true
    systemctl daemon-reload
    systemctl enable slowdns >/dev/null 2>&1 || true
    systemctl restart slowdns
    sleep 1
    systemctl is-active --quiet slowdns || { journalctl -u slowdns -n 20 --no-pager; die "slowdns gagal start"; }
    DOMAIN="$(cat /etc/gratis/domain 2>/dev/null)"
    echo "=========================================="
    echo "  SlowDNS aktif (mode: $mode)"
    echo "  NS Domain : $NS"
    echo "  Pubkey    : $(cat /etc/gratis/slowdns/server.pub)"
    echo "  Target    : $target"
    echo "------------------------------------------"
    echo "  Buat record DNS (DNS only, tanpa proxy):"
    echo "  NS  $NS  ->  ${DOMAIN:-domain-vps-kamu}"
    echo "=========================================="
}
