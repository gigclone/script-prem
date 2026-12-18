#!/bin/bash
# reality - VLESS Reality inbound + akun
# Pakai: reality install | reality add <user> <uuid>
XRAY_CONFIG=/usr/local/etc/xray/config.json
case "$1" in
install)
    if jq -e '.inbounds[] | select(.tag=="vless-reality")' "$XRAY_CONFIG" >/dev/null 2>&1; then
        # migrasi port lama 8443 (bentrok nginx multi port) ke 9443
        if jq -e '.inbounds[] | select(.tag=="vless-reality" and .port==8443)' "$XRAY_CONFIG" >/dev/null 2>&1; then
            tmp="$(mktemp)"
            jq '(.inbounds[] | select(.tag=="vless-reality") | .port) = 9443'                 "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
            ufw allow 9443/tcp >/dev/null 2>&1
            systemctl restart xray
            echo "Reality dimigrasi ke port 9443."
        else
            echo "Reality sudah terpasang."
        fi
        exit 0
    fi
    keys="$(/usr/local/bin/xray x25519)"
    priv="$(echo "$keys" | awk -F': ' '/Private/{print $2}')"
    pub="$(echo "$keys" | awk -F': ' '/Public/{print $2}')"
    sid="$(openssl rand -hex 8)"
    mkdir -p /etc/gratis
    echo "$pub" > /etc/gratis/reality-pubkey
    echo "$sid" > /etc/gratis/reality-shortid
    tmp="$(mktemp)"
    jq --arg priv "$priv" --arg sid "$sid" '
        .inbounds += [{
            tag: "vless-reality", listen: "0.0.0.0", port: 9443,
            protocol: "vless",
            settings: {clients: [], decryption: "none"},
            streamSettings: {
                network: "tcp", security: "reality",
                realitySettings: {
                    show: false, dest: "www.microsoft.com:443",
                    xver: 0, serverNames: ["www.microsoft.com"],
                    privateKey: $priv, shortIds: [$sid]
                }
            }
        }]' "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
    ufw allow 9443/tcp >/dev/null 2>&1
    systemctl restart xray
    echo "VLESS Reality aktif port 9443."
    echo "Public key: $pub"
    echo "Short ID  : $sid"
    ;;
add)
    jq -e '.inbounds[] | select(.tag=="vless-reality")' "$XRAY_CONFIG" >/dev/null 2>&1 || exit 0
    user="$2"; uuid="$3"; exp="$4"
    tmp="$(mktemp)"
    jq --arg id "$uuid" --arg email "$user@$exp" '
        (.inbounds[] | select(.tag=="vless-reality") | .settings.clients) +=
        [{id: $id, flow: "xtls-rprx-vision", email: $email}]' \
        "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
    systemctl restart xray
    domain="$(cat /etc/gratis/domain 2>/dev/null)"
    pub="$(cat /etc/gratis/reality-pubkey 2>/dev/null)"
    sid="$(cat /etc/gratis/reality-shortid 2>/dev/null)"
    echo "Reality  : vless://$uuid@$domain:9443?security=reality&encryption=none&pbk=$pub&sid=$sid&sni=www.microsoft.com&flow=xtls-rprx-vision&type=tcp#$user"
    ;;
esac
