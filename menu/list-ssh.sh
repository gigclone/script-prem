#!/bin/bash
echo "=========================================="
echo "            DAFTAR AKUN SSH"
echo "=========================================="
printf "%-20s %s\n" "USERNAME" "EXPIRED"
awk -F: '$3>=1000 && $7=="/bin/false" {print $1}' /etc/passwd | while read -r u; do
    exp="$(chage -l "$u" 2>/dev/null | awk -F': ' '/Account expires/{print $2}')"
    printf "%-20s %s\n" "$u" "${exp:-never}"
done
echo "=========================================="
