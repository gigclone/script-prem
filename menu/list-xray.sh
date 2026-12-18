#!/bin/bash
# list-xray - daftar akun Xray per protokol
. /usr/sbin/xray-common
clear
for tag in vmess-ws vless-ws trojan-ws ss-ws; do
    echo "== $tag =="
    jq -r --arg tag "$tag" \
        '.inbounds[] | select(.tag == $tag) | .settings.clients[]? | " - " + (.email | split("@")[0])' \
        "$XRAY_CONFIG"
    echo
done
