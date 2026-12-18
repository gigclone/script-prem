#!/bin/bash
# del-xray [vmess|vless|trojan|ss] - hapus akun protokol itu, cukup nama
. /usr/sbin/xray-common
clear
proto="${1:-}"
list-xray "$proto"
read -rp "Username yang dihapus: " user
[ -n "$user" ] || exit 1
user="${user%@*}"
case "$proto" in
    vmess) tags='["vmess-ws","vmess-grpc"]' ;; vless) tags='["vless-ws","vless-grpc","vless-reality"]' ;;
    trojan) tags='["trojan-ws","trojan-grpc"]' ;; ss) tags='["ss-ws","ss-grpc"]' ;;
    *) tags='null' ;;
esac
tmp="$(mktemp)"
jq --arg u "$user" --argjson tags "$tags" \
    '(.inbounds[] | select(.settings.clients) | select($tags == null or (.tag as $t | $tags | index($t))) | .settings.clients) |= map(select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))) | not))' \
    "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
rm -f "/etc/gratis/expired/$user" /etc/gratis/limit-ip/vmess-"$user" /etc/gratis/limit-ip/vless-"$user" /etc/gratis/limit-ip/trojan-"$user" /etc/gratis/limit-ip/ss-"$user"
systemctl restart xray
if jq -e --arg u "$user" --argjson tags "$tags" '[.inbounds[] | select(.settings.clients) | select($tags == null or (.tag as $t | $tags | index($t))) | .settings.clients[] | select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))))] | length > 0' "$XRAY_CONFIG" >/dev/null; then echo "Akun $user GAGAL dihapus."; else echo "Akun $user dihapus."; fi
