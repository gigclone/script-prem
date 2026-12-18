#!/bin/bash
# info-akun - detail semua akun: expired, limit IP, kuota, status
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m            ∆ INFO AKUN ∆               \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo "--- SSH ---"
awk -F: '$3>=1000 && $7=="/bin/false" {print $1}' /etc/passwd | while read -r u; do
    exp="$(chage -l "$u" 2>/dev/null | awk -F': ' '/Account expires/{print $2}')"
    lip="$(cat /etc/gratis/limit-ip/ssh-"$u" 2>/dev/null || echo 0)"
    quo="$(cat /etc/gratis/quota/ssh-"$u" 2>/dev/null || echo 0)"
    locked="$(passwd -S "$u" 2>/dev/null | awk '{print $2}')"
    printf " %-20s exp:%-14s limitIP:%-3s kuota:%sGB %s\n" "$u" "$exp" "$lip" "$quo" "$([ "$locked" = L ] && echo LOCKED)"
done
echo "--- XRAY ---"
jq -r '[.inbounds[].settings.clients[]? | .email] | unique[]' \
    /usr/local/etc/xray/config.json 2>/dev/null | while read -r e; do
    u="${e%@*}"; exp="$(cat /etc/gratis/expired/"$u" 2>/dev/null)"; [ -n "$exp" ] || exp="${e#*@}"; [ "$exp" = "$e" ] && exp="-"
    lip="$(cat /etc/gratis/limit-ip/*-"$u" 2>/dev/null | head -1)"; lip="${lip:-0}"
    quo="$(cat /etc/gratis/quota/*-"$u" 2>/dev/null | head -1)"; quo="${quo:-0}"
    printf " %-20s exp:%-14s limitIP:%-3s kuota:%sGB\n" "$u" "$exp" "$lip" "$quo"
done
echo "------------------------------------------"
