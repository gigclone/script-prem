#!/bin/bash
# change-banner - ganti banner SSH/Dropbear
clear
echo "Banner sekarang:"
cat /etc/gratis/banner.txt 2>/dev/null
echo "------------------------------------------"
echo "Ketik banner baru, akhiri dengan baris berisi END:"
tmp="$(mktemp)"
while IFS= read -r line; do
    [ "$line" = "END" ] && break
    echo "$line" >> "$tmp"
done
if [ -s "$tmp" ]; then
    mv "$tmp" /etc/gratis/banner.txt
    systemctl restart ssh 2>/dev/null || systemctl restart sshd 2>/dev/null
    systemctl restart dropbear 2>/dev/null
    echo "Banner diganti."
else
    rm -f "$tmp"
    echo "Banner gratis, tidak diubah."
fi
