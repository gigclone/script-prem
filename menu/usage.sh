#!/bin/bash
# usage - pemakaian bandwidth harian, mingguan, bulanan (vnstat)
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ BANDWIDTH USAGE ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
if ! command -v vnstat >/dev/null; then
    echo "vnstat belum terpasang. Memasang..."
    apt-get install -y vnstat >/dev/null 2>&1
    systemctl enable --now vnstat >/dev/null 2>&1
fi
echo "--- DAILY (harian) ---"
vnstat -d 2>/dev/null | tail -n +4
echo "--- WEEKLY (mingguan) ---"
vnstat -w 2>/dev/null | tail -n +4
echo "--- MONTHLY (bulanan) ---"
vnstat -m 2>/dev/null | tail -n +4
echo "------------------------------------------"
