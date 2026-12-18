#!/bin/bash
source /etc/gratis/common.sh
# Xray core dari installer resmi XTLS
if [ ! -x /usr/local/bin/xray ]; then
    bash -c "$(curl -L --happy-eyeballs-timeout-ms 200 https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
fi
mkdir -p /usr/local/etc/xray /var/log/xray
chown -R xray:xray /var/log/xray 2>/dev/null || true
tmp="$(mktemp)"
fetch "config/xray.json" "$tmp"
if [ -f /usr/local/etc/xray/config.json ] && jq -e '[.inbounds[].settings.clients[]?] | length > 0' /usr/local/etc/xray/config.json >/dev/null 2>&1; then
    # config lama ada akun: gabungkan inbound baru saja, akun dipertahankan
    merged="$(mktemp)"
    jq --slurpfile tpl "$tmp" '
        .inbounds as $old
        | .inbounds = ((($old // []) | unique_by(.tag)) + [$tpl[0].inbounds[] | select(.tag as $t | $old | map(.tag) | index($t) | not)])
        | .stats = ($tpl[0].stats // {})
        | .api = $tpl[0].api
        | .policy = $tpl[0].policy
        | .outbounds as $oldout
        | .outbounds = ((($oldout // []) | unique_by(.tag)) + [$tpl[0].outbounds[]? | select(.tag as $t | ($oldout // []) | map(.tag) | index($t) | not)])
        | .routing.rules = ([{type:"field",inboundTag:["api"],outboundTag:"api"},{type:"field",protocol:["bittorrent"],outboundTag:"block"}] + [(.routing.rules // [])[] | select(.outboundTag != "api" and .outboundTag != "block")])
    ' /usr/local/etc/xray/config.json > "$merged" && mv "$merged" /usr/local/etc/xray/config.json
    log "Inbound Xray digabung, akun lama dipertahankan."
else
    mv "$tmp" /usr/local/etc/xray/config.json
fi
rm -f "$tmp"
chmod 644 /usr/local/etc/xray/config.json
fetch "config/nginx-xray-locations.conf" /etc/nginx/gratis-xray-locations.inc
fetch "config/nginx-xray-locations-ntls.conf" /etc/nginx/gratis-xray-locations-ntls.inc
systemctl enable xray >/dev/null 2>&1
systemctl restart xray
nginx -t && systemctl restart nginx
log "Xray aktif: VMess/VLESS/Trojan/Shadowsocks WS+gRPC via nginx 80/443."
