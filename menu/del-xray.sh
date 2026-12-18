#!/bin/bash
# del-xray - hapus akun Xray berdasarkan username (semua protokol)
. /usr/sbin/xray-common
clear
list-xray
read -rp "Username yang dihapus: " user
[ -n "$user" ] || exit 1
tmp="$(mktemp)"
user="${user%@*}"
jq --arg u "$user" \
    '(.inbounds[] | select(.settings.clients) | .settings.clients) |= map(select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))) | not))' \
    "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
rm -f "/etc/gratis/expired/$user" /etc/gratis/limit-ip/vmess-"$user" /etc/gratis/limit-ip/vless-"$user" /etc/gratis/limit-ip/trojan-"$user" /etc/gratis/limit-ip/ss-"$user"
systemctl restart xray
if jq -e --arg u "$user" '[.inbounds[] | select(.settings.clients) | .settings.clients[] | select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))))] | length > 0' "$XRAY_CONFIG" >/dev/null; then echo "Akun $user GAGAL dihapus."; else echo "Akun $user dihapus dari semua protokol Xray."; fi
