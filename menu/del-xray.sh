#!/bin/bash
# del-xray - hapus akun Xray berdasarkan username (semua protokol)
. /usr/sbin/xray-common
clear
list-xray
read -rp "Username yang dihapus: " user
[ -n "$user" ] || exit 1
tmp="$(mktemp)"
jq --arg prefix "$user@" \
    '(.inbounds[] | select(.settings.clients) | .settings.clients) |= map(select((.email // "") | startswith($prefix) | not))' \
    "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
rm -f /etc/gratis/limit-ip/vmess-"$user" /etc/gratis/limit-ip/vless-"$user" /etc/gratis/limit-ip/trojan-"$user" /etc/gratis/limit-ip/ss-"$user"
systemctl restart xray
echo "Akun $user dihapus dari semua protokol Xray."
