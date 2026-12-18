#!/bin/bash
# quota-checker - limit kuota Xray per akun (service, cek tiap 5 menit)
# Kuota disimpan di /etc/gratis/quota/<proto>-<user> (isi: GB, 0=tanpa limit)
# Xray: pemakaian dari stats API 127.0.0.1:10085.
# SSH : pemakaian dari counter iptables OUTPUT per uid user.
LOG=/var/log/gratis-quota.log
XRAY_CONFIG=/usr/local/etc/xray/config.json
mkdir -p /etc/gratis/quota
while true; do
    for f in /etc/gratis/quota/*; do
        [ -f "$f" ] || continue
        base="$(basename "$f")"
        case "$base" in *.disabled) continue;; esac
        proto="${base%%-*}"; user="${base#*-}"
        gb="$(cat "$f" 2>/dev/null)"
        case "$gb" in ''|*[!0-9]*|0) continue;; esac
        if [ "$proto" = "ssh" ]; then
            uid="$(id -u "$user" 2>/dev/null)" || continue
            iptables -C OUTPUT -m owner --uid-owner "$uid" -j ACCEPT 2>/dev/null \
                || iptables -A OUTPUT -m owner --uid-owner "$uid" -j ACCEPT
            used="$(iptables -L OUTPUT -v -x -n 2>/dev/null | awk -v u="UID match $uid" '$0 ~ u {print $2; exit}')"
            limit=$(( gb * 1024 * 1024 * 1024 ))
            if [ "${used:-0}" -ge "$limit" ]; then
                echo "$(date '+%F %T') QUOTA ssh $user: $used >= $limit byte, akun dikunci" >> "$LOG"
                usermod -L "$user" 2>/dev/null || true
                pkill -u "$user" 2>/dev/null || true
                mv "$f" "$f.disabled" 2>/dev/null || true
            fi
            continue
        fi
        email="$(jq -r --arg u "$user" '[.inbounds[].settings.clients[]? | .email | select(. == $u or startswith($u + "@"))] | first // empty' "$XRAY_CONFIG" 2>/dev/null)"
        [ -n "$email" ] || continue
        used="$(/usr/local/bin/xray api statsquery --server=127.0.0.1:10085 \
            -pattern "user>>>$email>>>traffic" 2>/dev/null \
            | grep -o '"value": "[0-9]*"' | grep -o '[0-9]*' \
            | awk '{s+=$1} END {print s+0}')"
        limit=$(( gb * 1024 * 1024 * 1024 ))
        if [ "${used:-0}" -ge "$limit" ]; then
            echo "$(date '+%F %T') QUOTA $proto $user: $used >= $limit byte, akun dinonaktifkan" >> "$LOG"
            tmp="$(mktemp)"
            jq --arg u "$user" \
                '(.inbounds[] | select(.settings.clients) | .settings.clients) |= map(select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))) | not))' \
                "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
            systemctl restart xray
            mv "$f" "$f.disabled" 2>/dev/null || true
        fi
    done
    sleep 300
done
