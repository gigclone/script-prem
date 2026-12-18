#!/bin/bash
# list-xray [vmess|vless|trojan|ss] - daftar akun per protokol, nama saja
. /usr/sbin/xray-common
clear
case "$1" in
    vmess) tags="vmess-ws" ;; vless) tags="vless-ws" ;;
    trojan) tags="trojan-ws" ;; ss) tags="ss-ws" ;;
    *) tags="vmess-ws vless-ws trojan-ws ss-ws" ;;
esac
for tag in $tags; do
    echo "== $tag =="
    jq -r --arg tag "$tag" \
        '.inbounds[] | select(.tag == $tag) | .settings.clients[]? | " - " + (.email | split("@")[0])' \
        "$XRAY_CONFIG"
    echo
done
