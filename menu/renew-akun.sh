#!/bin/bash
# renew-akun <proto> - perpanjang masa aktif tanpa buat ulang
proto="${1:-xray}"
XRAY_CONFIG=/usr/local/etc/xray/config.json
clear
echo "=== RENEW AKUN ${proto^^} ==="
[ "$proto" = "ssh" ] && list-ssh || list-xray "$proto"
read -rp "Username: " user
read -rp "Tambah hari: " days
[ -n "$user" ] && [ -n "$days" ] || { echo "Input tidak lengkap."; exit 1; }
if [ "$proto" = "ssh" ]; then
    id "$user" >/dev/null 2>&1 || { echo "User SSH $user tidak ada."; exit 1; }
    cur="$(chage -l "$user" | awk -F': ' '/Account expires/{print $2}')"
    base="$(date +%Y-%m-%d)"
    if [ "$cur" != "never" ]; then
        curd="$(date -d "$cur" +%Y-%m-%d)"
        [ -n "$curd" ] && [ "$curd" \> "$base" ] && base="$curd"
    fi
    exp="$(date -d "$base +$days days" +%Y-%m-%d)"
    chage -E "$exp" "$user"
    echo "SSH $user diperpanjang sampai $exp"
else
    user="${user%@*}"
    old="$(jq -r --arg u "$user" '[.inbounds[].settings.clients[]? | .email | select(. == $u or startswith($u + "@"))] | first // empty' "$XRAY_CONFIG")"
    [ -n "$old" ] || { echo "User Xray $user tidak ada."; exit 1; }
    curd="$(cat /etc/gratis/expired/"$user" 2>/dev/null)"; [ -n "$curd" ] || curd="${old#*@}"; [ "$curd" = "$old" ] && curd=""; base="$(date +%Y-%m-%d)"
    [ -n "$curd" ] && [ "$curd" \> "$base" ] && base="$curd"
    exp="$(date -d "$base +$days days" +%Y-%m-%d)"
    tmp="$(mktemp)"
    jq --arg old "$old" --arg new "$user@$exp" \
        '(.inbounds[].settings.clients[] | select(.email==$old) | .email) = $new' \
        "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
    mkdir -p /etc/gratis/expired; echo "$exp" > "/etc/gratis/expired/$user"
    systemctl restart xray
    echo "${proto^^} $user diperpanjang sampai $exp (UUID/password tetap)"
fi
