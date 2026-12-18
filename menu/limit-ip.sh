#!/bin/bash
# limit-ip - penegak limit IP akun SSH & Xray, jalan sebagai service.
# Limit disimpan di /etc/gratis/limit-ip/<proto>-<user> (isi: angka, 0=tanpa limit)
# SSH  : IP unik dari sesi login; lewat limit -> akun langsung DIHAPUS.
# Xray : IP unik dari access.log 5 menit terakhir; lewat limit -> akun
#        langsung DIHAPUS (client dibuang dari config), dicatat di log.
LIMIT_DIR=/etc/gratis/limit-ip
LOG=/var/log/gratis-limit.log
XRAY_CONFIG=/usr/local/etc/xray/config.json
mkdir -p "$LIMIT_DIR"

check_ssh() { # check_ssh <user> <limit>
    local user="$1" limit="$2" ips count
    ips="$(who 2>/dev/null | awk -v u="$user" '$1==u {gsub(/[()]/,"",$5); print $5}' | sort -u)"
    count="$(printf '%s\n' "$ips" | grep -c .)"
    if [ "$count" -gt "$limit" ]; then
        echo "$(date '+%F %T') SSH $user: $count IP > limit $limit, akun DIHAPUS" >> "$LOG"
        pkill -u "$user" 2>/dev/null || true
        userdel -r "$user" 2>/dev/null
        rm -f "$LIMIT_DIR/ssh-$user" "/etc/gratis/quota/ssh-$user"
        notify-telegram "Akun SSH $user DIHAPUS: $count IP melebihi limit $limit ($(hostname))"
    fi
}

check_xray() { # check_xray <proto> <user> <limit>
    local proto="$1" user="$2" limit="$3" since ips count
    [ -f /var/log/xray/access.log ] || return
    since="$(date -d '5 minutes ago' '+%Y/%m/%d %H:%M')"
    ips="$(awk -v s="$since" -v u="$user" '
        substr($0,1,16) >= s && $0 ~ ("email: " u "(@|$)") {
            ip=$3; sub(/:[0-9]+$/,"",ip); print ip
        }' /var/log/xray/access.log | sort -u)"
    count="$(printf '%s\n' "$ips" | grep -c .)"
    if [ "$count" -gt "$limit" ]; then
        echo "$(date '+%F %T') XRAY $proto $user: $count IP > limit $limit, akun DIHAPUS" >> "$LOG"
        tmp="$(mktemp)"
        jq --arg u "$user" \
            '(.inbounds[] | select(.settings.clients) | .settings.clients) |= map(select(((.email // "") == $u or ((.email // "") | startswith($u + "@"))) | not))' \
            "$XRAY_CONFIG" > "$tmp" && jq empty "$tmp" && mv "$tmp" "$XRAY_CONFIG" && chmod 644 "$XRAY_CONFIG"
        systemctl restart xray
        rm -f "/etc/gratis/expired/$user" "$LIMIT_DIR/$proto-$user" "/etc/gratis/quota/$proto-$user"
        notify-telegram "Akun $proto $user DIHAPUS: $count IP melebihi limit $limit ($(hostname))"
    fi
}

while true; do
    for f in "$LIMIT_DIR"/*; do
        [ -f "$f" ] || continue
        base="$(basename "$f")"
        case "$base" in *.disabled) continue;; esac
        proto="${base%%-*}"; user="${base#*-}"
        limit="$(cat "$f" 2>/dev/null)"
        case "$limit" in ''|*[!0-9]*|0) continue;; esac
        if [ "$proto" = "ssh" ]; then
            check_ssh "$user" "$limit"
        else
            check_xray "$proto" "$user" "$limit"
        fi
    done
    sleep 60
done
