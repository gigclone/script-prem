#!/bin/bash
# lock-akun - kunci / buka akun SSH & Xray tanpa menghapus
XRAY_CONFIG=/usr/local/etc/xray/config.json
LOCK_DIR=/etc/gratis/locked
mkdir -p "$LOCK_DIR"
clear
echo "=== LOCK / UNLOCK AKUN ==="
echo "1. Kunci SSH"
echo "2. Buka SSH"
echo "3. Kunci Xray"
echo "4. Buka Xray"
read -rp "Pilih: " opt
read -rp "Username: " user
[ -n "$user" ] || exit 1
user="${user%@*}"
case "$opt" in
1) usermod -L "$user" && pkill -u "$user" 2>/dev/null; echo "SSH $user dikunci." ;;
2) usermod -U "$user"; echo "SSH $user dibuka." ;;
3)
    jq --arg u "$user" \
        '[.inbounds[] | {tag, clients: [.settings.clients[]? | select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))))]} | select(.clients | length > 0)]' \
        "$XRAY_CONFIG" > "$LOCK_DIR/xray-$user.json"
    tmp="$(mktemp)"
    jq --arg u "$user" \
        '(.inbounds[] | select(.settings.clients) | .settings.clients) |= map(select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))) | not))' \
        "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
    systemctl restart xray
    echo "Xray $user dikunci (client disimpan, bisa dibuka lagi)."
    ;;
4)
    [ -f "$LOCK_DIR/xray-$user.json" ] || { echo "Tidak ada data kunci untuk $user."; exit 1; }
    tmp="$(mktemp)"
    jq --slurpfile lock "$LOCK_DIR/xray-$user.json" '
        reduce $lock[0][] as $e (.;
            (.inbounds[] | select(.tag == $e.tag) | .settings.clients) += $e.clients)
    ' "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
    systemctl restart xray
    rm -f "$LOCK_DIR/xray-$user.json"
    echo "Xray $user dibuka lagi."
    ;;
*) echo "Pilihan tidak dikenal." ;;
esac
