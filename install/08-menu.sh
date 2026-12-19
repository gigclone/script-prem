#!/bin/bash
source /etc/gratis/common.sh
for f in add-ss add-ssh add-trojan add-vless add-vmess auto-backup auto-backup-github auto-reboot backup-restore cek-login change-banner change-domain del-ssh del-xray dns-changer expired-cleaner info-akun install-bbr install-udp install-wireguard limit-ip list-ssh list-xray lock-akun menu menu-slowdns menu-ss menu-ssh menu-trojan menu-vless menu-vmess notify-telegram port-info quota-checker renew-akun restart-service running-system slowdns-info speedtest swap-ram trial-akun uninstall update-xray-auto usage xray-changer xray-common; do
    tmp="$(mktemp)"
    if wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/menu/$f.sh?v=$(date +%s)" && [ -s "$tmp" ] && bash -n "$tmp"; then
        install -m 755 "$tmp" "/usr/sbin/$f"
    else
        warn "Gagal pasang $f (versi lama dipertahankan)"
    fi
    rm -f "$tmp"
done
mkdir -p /etc/gratis/limit-ip
cat > /etc/systemd/system/limit-ip.service <<'EOF'
[Unit]
Description=GRATIS Limit IP akun SSH & Xray
After=network.target

[Service]
ExecStart=/usr/sbin/limit-ip
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now limit-ip >/dev/null 2>&1 || true
systemctl restart limit-ip 2>/dev/null || true

# menu otomatis saat login SSH interaktif (root)
cat > /etc/profile.d/gratis-menu.sh <<'EOF'
# KAMPRET DASAR: tampilkan menu saat masuk VPS
if [ -n "$PS1" ] && [ "$(id -u)" = "0" ] && [ -x /usr/sbin/menu ]; then
    menu
fi
EOF
chmod 644 /etc/profile.d/gratis-menu.sh

for svc in expired-cleaner quota-checker; do
    cat > /etc/systemd/system/$svc.service <<EOF
[Unit]
Description=GRATIS $svc
After=network.target

[Service]
ExecStart=/usr/sbin/$svc
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
done
systemctl daemon-reload
systemctl enable --now expired-cleaner quota-checker >/dev/null 2>&1 || true
systemctl restart expired-cleaner quota-checker 2>/dev/null || true
mkdir -p /etc/gratis/trial /etc/gratis/quota /etc/gratis/locked

# auto reboot harian 04:00 WIB (langsung terpasang, tanpa menu)
timedatectl set-timezone Asia/Jakarta 2>/dev/null || ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime

log "Menu terpasang, tampil otomatis saat login. Ketik: menu"
