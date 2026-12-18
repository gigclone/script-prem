#!/bin/bash
# uninstall - copot script gratis (akun SSH/Xray TIDAK dihapus)
clear
echo "=== UNINSTALL GRATIS ==="
echo "Yang dihapus: menu, service ssh-ws/limit-ip/expired-cleaner/quota-checker,"
echo "konfigurasi nginx gratis, /etc/gratis, menu otomatis login."
echo "Akun SSH & Xray, sertifikat, dan Xray core TIDAK dihapus."
read -rp "Ketik UNINSTALL untuk lanjut: " confirm
[ "$confirm" = "UNINSTALL" ] || { echo "Batal."; exit 0; }
for svc in ssh-ws limit-ip expired-cleaner quota-checker slowdns; do
    systemctl disable --now "$svc" >/dev/null 2>&1 || true
    rm -f "/etc/systemd/system/$svc.service"
done
systemctl daemon-reload
rm -f /etc/nginx/conf.d/gratis-ssh-ws.conf /etc/nginx/conf.d/gratis-ssl.conf \
      /etc/nginx/gratis-xray-locations.inc /etc/profile.d/gratis-menu.sh
nginx -t 2>/dev/null && systemctl restart nginx
rm -f /usr/sbin/menu /usr/sbin/menu-* /usr/sbin/add-* /usr/sbin/del-* /usr/sbin/list-* \
      /usr/sbin/xray-common /usr/sbin/running-system /usr/sbin/restart-service \
      /usr/sbin/port-info /usr/sbin/load-info /usr/sbin/change-* /usr/sbin/backup-restore \
      /usr/sbin/speedtest /usr/sbin/dns-changer /usr/sbin/netflix-checker /usr/sbin/swap-ram \
      /usr/sbin/xray-changer /usr/sbin/install-udp /usr/sbin/install-bbr /usr/sbin/slowdns-info \
      /usr/sbin/limit-ip /usr/sbin/expired-cleaner /usr/sbin/quota-checker /usr/sbin/cek-login \
      /usr/sbin/renew-akun /usr/sbin/trial-akun /usr/sbin/lock-akun /usr/sbin/auto-reboot \
      /usr/sbin/uninstall
rm -rf /etc/gratis
echo "Uninstall selesai."
