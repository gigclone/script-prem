#!/bin/bash
# install-ssh-xray.sh - SlowDNS untuk SSH + Xray.
# Tunnel diteruskan ke nginx 127.0.0.1:80, jadi satu tunnel membawa
# SSH WS (/ssh) dan Xray NTLS (/vmess, /vless, /ss-ws).
# Trojan butuh TLS, lewat SlowDNS pakai VMess/VLESS/SS non-TLS.
REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/gigclone/script-prem/main}"
tmp="$(mktemp)"
wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/slowdns/lib.sh?v=$(date +%s)" \
    && [ -s "$tmp" ] || { echo "Gagal unduh slowdns/lib.sh"; exit 1; }
source "$tmp"; rm -f "$tmp"
require_root
echo "=== Install SlowDNS: SSH + Xray ==="
slowdns_prompt_ns
slowdns_build
slowdns_service 127.0.0.1:80 ssh-xray
