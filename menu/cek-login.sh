#!/bin/bash
# cek-login <proto> - siapa yang sedang online untuk protokol itu
proto="${1:-semua}"
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m          ∆ CEK LOGIN ${proto^^} ∆          \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
if [ "$proto" = "ssh" ] || [ "$proto" = "semua" ]; then
    echo "--- SSH online ---"
    who 2>/dev/null | awk '{gsub(/[()]/,"",$5); printf " %-20s %s %s %s\n", $1, $5, $3, $4}'
    [ -z "$(who 2>/dev/null)" ] && echo " (tidak ada)"
fi
if [ "$proto" != "ssh" ]; then
    echo "--- ${proto^^} online (5 menit terakhir) ---"
    since="$(date -d '5 minutes ago' '+%Y/%m/%d %H:%M')"
    awk -v s="$since" -v p="$proto" '
        substr($0,1,16) >= s && /email:/ && index($0, "[" p "-") {
            ip=$3; sub(/:[0-9]+$/,"",ip)
            for (i=1;i<=NF;i++) if ($i=="email:") email=$(i+1)
            sub(/@.*/,"",email); key=email" "ip
            if (!seen[key]++) print " "email"  "ip
        }' /var/log/xray/access.log 2>/dev/null | sort
fi
echo "------------------------------------------"
