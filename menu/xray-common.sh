#!/bin/bash
# xray-common.sh - fungsi bersama menu Xray, di-source add-*/del-*/list-*.
XRAY_CONFIG="/usr/local/etc/xray/config.json"
DOMAIN="$(cat /etc/gratis/domain 2>/dev/null || hostname -I | awk '{print $1}')"

# xray_add_client <tag> <json-client>
xray_add_client() {
    local tag="$1" client="$2" tmp
    tmp="$(mktemp)"
    jq --arg tag "$tag" --argjson client "$client" \
        '(.inbounds[] | select(.tag == $tag) | .settings.clients) += [$client]' \
        "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
    systemctl restart xray
}

xray_user_exists() {
    jq -e --arg u "$1" '[.inbounds[].settings.clients[]? | select((.email // "") == $u or ((.email // "") | startswith($u + "@")))] | length > 0' \
        "$XRAY_CONFIG" >/dev/null
}

ask_user_days() {
    read -rp "Username        : " user
    read -rp "Masa aktif (hari): " days
    read -rp "Limit IP (0=tanpa limit): " iplimit
    iplimit="${iplimit:-0}"
    read -rp "Limit kuota GB (0=tanpa limit): " quota
    quota="${quota:-0}"
    [ -n "$user" ] && [ -n "$days" ] || { echo "Input tidak lengkap."; exit 1; }
    xray_user_exists "$user" && { echo "User $user sudah ada."; exit 1; }
    exp="$(date -d "+$days days" +%Y-%m-%d)"
    # Catatan expired disimpan di nama email: user@YYYY-MM-DD
    email="$user@$exp"
    mkdir -p /etc/gratis/expired
    echo "$exp" > "/etc/gratis/expired/$user"
}

# save_ip_limit <proto> - simpan limit IP akun yang baru dibuat
save_ip_limit() {
    mkdir -p /etc/gratis/limit-ip
    echo "${iplimit:-0}" > "/etc/gratis/limit-ip/$1-$user"
    mkdir -p /etc/gratis/quota
    echo "${quota:-0}" > "/etc/gratis/quota/$1-$user"
}
