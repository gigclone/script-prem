#!/bin/bash
# auto-reboot - jadwal reboot harian
clear
echo "=== AUTO REBOOT ==="
crontab -l 2>/dev/null | grep -q 'gratis-auto-reboot' \
    && echo "Status: AKTIF ($(crontab -l | grep gratis-auto-reboot))" \
    || echo "Status: NONAKTIF"
echo "1. Aktifkan (pilih jam)"
echo "2. Nonaktifkan"
read -rp "Pilih: " opt
case "$opt" in
1)
    read -rp "Jam reboot (0-23) [5]: " hour
    hour="${hour:-5}"
    (crontab -l 2>/dev/null | grep -v 'gratis-auto-reboot'; \
     echo "0 $hour * * * /sbin/reboot # gratis-auto-reboot") | crontab -
    echo "Auto reboot aktif tiap jam $hour:00."
    ;;
2)
    crontab -l 2>/dev/null | grep -v 'gratis-auto-reboot' | crontab -
    echo "Auto reboot nonaktif."
    ;;
*) echo "Pilihan tidak dikenal." ;;
esac
