#!/bin/bash
# install-ssh.sh - SlowDNS khusus SSH saja.
# Tunnel diteruskan ke OpenSSH 127.0.0.1:22.
REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/gigclone/script-prem/main}"
tmp="$(mktemp)"
wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/slowdns/lib.sh?v=$(date +%s)" \
    && [ -s "$tmp" ] || { echo "Gagal unduh slowdns/lib.sh"; exit 1; }
source "$tmp"; rm -f "$tmp"
require_root
echo "=== Install SlowDNS: SSH saja ==="
slowdns_prompt_ns
slowdns_build
slowdns_service 127.0.0.1:22 ssh
