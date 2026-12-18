#!/bin/bash
# swap-ram - buat/atur swapfile lokal (tanpa unduh script luar)
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ SWAP RAM ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
free -m
swapon --show
echo
read -rp "Ukuran swap baru (GB, 0 = hapus swapfile): " gb
case "$gb" in ''|*[!0-9]*) echo "Angka tidak valid."; exit 1 ;; esac

swapoff /swapfile 2>/dev/null
rm -f /swapfile
sed -i '\|/swapfile|d' /etc/fstab
if [ "$gb" -gt 0 ]; then
    fallocate -l "${gb}G" /swapfile 2>/dev/null || dd if=/dev/zero of=/swapfile bs=1M count=$((gb * 1024)) status=none
    chmod 600 /swapfile
    mkswap /swapfile >/dev/null
    swapon /swapfile
    echo "/swapfile none swap sw 0 0" >> /etc/fstab
    echo "Swap ${gb}GB aktif dan permanen di /etc/fstab."
else
    echo "Swapfile dihapus."
fi
free -m
