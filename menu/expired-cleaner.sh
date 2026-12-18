#!/bin/bash
# expired-cleaner - hapus akun expired otomatis (service, cek tiap jam)
# Xray: /etc/gratis/expired/<user> lewat tanggal -> client dihapus (legacy user@YYYY-MM-DD juga).
# SSH : akun lewat tanggal expired -> userdel.
# Trial: /etc/gratis/trial/<proto>-<user> berisi epoch kedaluwarsa.
LOG=/var/log/gratis-expired.log
XRAY_CONFIG=/usr/local/etc/xray/config.json
mkdir -p /etc/gratis/trial /etc/gratis/expired
while true; do
    today="$(date +%Y-%m-%d)"; now="$(date +%s)"
    # Xray expired harian
    if [ -f "$XRAY_CONFIG" ]; then
        expired="$(jq -r --arg t "$today" \
            '[.inbounds[].settings.clients[]? | .email | select(test("@[0-9]{4}-[0-9]{2}-[0-9]{2}$")) | select(split("@")[1] < $t)] | unique[]' \
            "$XRAY_CONFIG" 2>/dev/null)"
        if [ -n "$expired" ]; then
            tmp="$(mktemp)"
            jq --arg t "$today" \
                '(.inbounds[] | select(.settings.clients) | .settings.clients) |= map(select((.email | test("@[0-9]{4}-[0-9]{2}-[0-9]{2}$") | not) or (.email | split("@")[1] >= $t)))' \
                "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
            systemctl restart xray
            for e in $expired; do
                echo "$(date '+%F %T') XRAY expired dihapus: $e" >> "$LOG"
                notify-telegram "Akun Xray $e expired, dihapus ($(hostname))"
                rm -f "/etc/gratis/expired/${e%@*}" /etc/gratis/limit-ip/*-"${e%@*}" /etc/gratis/quota/*-"${e%@*}"
            done
        fi
    fi
    # Xray expired dari file /etc/gratis/expired/<user>
    for f in /etc/gratis/expired/*; do
        [ -f "$f" ] || continue
        u="$(basename "$f")"; expd="$(cat "$f" 2>/dev/null)"
        case "$expd" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) continue;; esac
        [ "$expd" \< "$today" ] || continue
        if [ -f "$XRAY_CONFIG" ]; then
            tmp="$(mktemp)"
            jq --arg u "$u" '(.inbounds[] | select(.settings.clients) | .settings.clients) |= map(select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))) | not))' "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
            systemctl restart xray
        fi
        echo "$(date '+%F %T') XRAY expired dihapus: $u ($expd)" >> "$LOG"
        notify-telegram "Akun Xray $u expired, dihapus ($(hostname))"
        rm -f "$f" /etc/gratis/limit-ip/*-"$u" /etc/gratis/quota/*-"$u"
    done
    # SSH expired harian
    awk -F: '$3>=1000 && $7=="/bin/false" {print $1}' /etc/passwd | while read -r u; do
        exp="$(chage -l "$u" 2>/dev/null | awk -F': ' '/Account expires/{print $2}')"
        [ "$exp" = "never" ] || [ -z "$exp" ] && continue
        expd="$(date -d "$exp" +%Y-%m-%d 2>/dev/null)" || continue
        if [ "$expd" \< "$today" ]; then
            echo "$(date '+%F %T') SSH expired dihapus: $u ($expd)" >> "$LOG"
            pkill -u "$u" 2>/dev/null || true
            userdel -r "$u" 2>/dev/null
            rm -f "/etc/gratis/limit-ip/ssh-$u"
        fi
    done
    # Trial (presisi jam)
    for f in /etc/gratis/trial/*; do
        [ -f "$f" ] || continue
        base="$(basename "$f")"; proto="${base%%-*}"; user="${base#*-}"
        until="$(cat "$f" 2>/dev/null)"
        case "$until" in ''|*[!0-9]*) continue;; esac
        [ "$now" -lt "$until" ] && continue
        echo "$(date '+%F %T') TRIAL $proto $user habis, dihapus" >> "$LOG"
        if [ "$proto" = "ssh" ]; then
            pkill -u "$user" 2>/dev/null || true
            userdel -r "$user" 2>/dev/null
        else
            tmp="$(mktemp)"
            jq --arg u "$user" \
                '(.inbounds[] | select(.settings.clients) | .settings.clients) |= map(select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))) | not))' \
                "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
            systemctl restart xray
        fi
        rm -f "$f" "/etc/gratis/expired/$user" "/etc/gratis/limit-ip/$proto-$user" "/etc/gratis/quota/$proto-$user"
    done
    sleep 3600
done
