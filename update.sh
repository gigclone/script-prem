#!/bin/bash
# gratis - update menu & ws-proxy tanpa reinstall
REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/gigclone/script-prem/main}"
[ "$(id -u)" = "0" ] || { echo "Jalankan sebagai root."; exit 1; }
update_file() { # update_file <path-repo> <tujuan> <mode>
    local tmp; tmp="$(mktemp)"
    if wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/$1?v=$(date +%s)" && [ -s "$tmp" ]; then
        install -m "$3" "$tmp" "$2" && echo "[+] OK: $2"
    else
        echo "[!] GAGAL: $1 (file lama dipertahankan)"
    fi
    rm -f "$tmp"
}
update_file "lib/common.sh" /etc/gratis/common.sh 644
update_file "config/ws-proxy.py" /etc/gratis/ws-proxy.py 755
for f in add-ss add-ssh add-trojan add-vless add-vmess auto-backup auto-backup-github auto-reboot backup-restore cek-login change-banner change-domain del-ssh del-xray dns-changer expired-cleaner info-akun install-bbr install-udp install-wireguard limit-ip list-ssh list-xray lock-akun menu menu-slowdns menu-ss menu-ssh menu-trojan menu-vless menu-vmess notify-telegram port-info quota-checker renew-akun restart-service running-system slowdns-info speedtest swap-ram trial-akun uninstall update-xray-auto usage xray-changer xray-common; do
    update_file "menu/$f.sh" "/usr/sbin/$f" 755
done
systemctl restart ssh-ws 2>/dev/null || true
# Xray: gabung inbound baru tanpa menyentuh akun
tmp="$(mktemp)"
if wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/config/xray.json?v=$(date +%s)" && [ -s "$tmp" ] && [ -f /usr/local/etc/xray/config.json ]; then
    merged="$(mktemp)"
    if jq --slurpfile tpl "$tmp" '
        .inbounds as $old
        | .inbounds = ((($old // []) | unique_by(.tag)) + [$tpl[0].inbounds[] | select(.tag as $t | $old | map(.tag) | index($t) | not)])
        | .stats = ($tpl[0].stats // {})
        | .api = $tpl[0].api
        | .policy = $tpl[0].policy
        | .outbounds as $oldout
        | .outbounds = (((($oldout // []) | unique_by(.tag)) + [$tpl[0].outbounds[]? | select(.tag as $t | ($oldout // []) | map(.tag) | index($t) | not)]) | sort_by(if .tag=="direct" then 0 else 1 end))
        | .routing.rules = ([{type:"field",inboundTag:["api"],outboundTag:"api"},{type:"field",protocol:["bittorrent"],outboundTag:"block"}] + [(.routing.rules // [])[] | select(.outboundTag != "api" and .outboundTag != "block")])
    ' /usr/local/etc/xray/config.json > "$merged" && jq empty "$merged"; then
        cp /usr/local/etc/xray/config.json /usr/local/etc/xray/config.json.bak
        mv "$merged" /usr/local/etc/xray/config.json
        chmod 644 /usr/local/etc/xray/config.json
        if ! /usr/local/bin/xray run -test -config /usr/local/etc/xray/config.json >/dev/null 2>&1; then
            mv /usr/local/etc/xray/config.json.bak /usr/local/etc/xray/config.json
            echo "[!] Config Xray hasil merge tidak valid, dikembalikan ke sebelumnya"
        fi
        chown -R xray:xray /var/log/xray 2>/dev/null || true
        systemctl restart xray 2>/dev/null || true
        echo "[+] OK: inbound Xray diperbarui (akun dipertahankan)"
    else
        rm -f "$merged"; echo "[!] GAGAL: merge config Xray (config lama dipertahankan)"
    fi
fi
rm -f "$tmp"
tmp="$(mktemp)"
if wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/config/nginx-xray-locations.conf?v=$(date +%s)" && [ -s "$tmp" ]; then
    mv "$tmp" /etc/nginx/gratis-xray-locations.inc
    nginx -t 2>/dev/null && { systemctl reload nginx 2>/dev/null || systemctl restart nginx; echo "[+] OK: lokasi nginx Xray diperbarui"; }
else
    rm -f "$tmp"
fi
update_file "config/nginx-xray-locations-ntls.conf" /etc/nginx/gratis-xray-locations-ntls.inc 644
tmp="$(mktemp)"
if wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/config/nginx-ssh-ws.conf?v=$(date +%s)" && [ -s "$tmp" ]; then
    mv "$tmp" /etc/nginx/conf.d/gratis-ssh-ws.conf
    sed -i 's|proxy_pass http://127.0.0.1:8880;|proxy_pass http://127.0.0.1:10000;|' /etc/nginx/conf.d/gratis-ssl.conf 2>/dev/null
    # bersihkan multi port TLS lama: tinggal 443
    sed -i -E '/listen (\[::\]:)?(8443|2053|2083|2087|2096) ssl/d' /etc/nginx/conf.d/gratis-ssl.conf 2>/dev/null
    for pt in 80 443; do ufw allow $pt/tcp >/dev/null 2>&1; done
    if nginx -t 2>/dev/null; then
        systemctl restart nginx && echo "[+] OK: port NTLS nginx diperbarui"
    else
        echo "[!] nginx -t gagal, cek konfigurasi"
    fi
else
    rm -f "$tmp"; echo "[!] GAGAL: unduh nginx conf"
fi
mkdir -p /etc/gratis/limit-ip
if [ ! -f /etc/systemd/system/limit-ip.service ]; then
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
    systemctl enable limit-ip >/dev/null 2>&1 || true
fi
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
(crontab -l 2>/dev/null | grep -v 'gratis-auto-reboot'; echo "0 4 * * * /sbin/reboot # gratis-auto-reboot") | crontab -

(crontab -l 2>/dev/null | grep -v 'gratis-auto-backup' | grep -v 'gratis-xray-auto'; \
 echo "0 3 * * * /usr/sbin/auto-backup # gratis-auto-backup"; \
 echo "30 3 * * 1 /usr/sbin/update-xray-auto # gratis-xray-auto") | crontab -

# port SSH custom 2222 langsung aktif
for pt in 2222 777 888; do
    grep -qx "Port $pt" /etc/ssh/sshd_config 2>/dev/null || echo "Port $pt" >> /etc/ssh/sshd_config
    ufw allow $pt/tcp >/dev/null 2>&1
done
for pt in 442 1099; do ufw allow $pt/tcp >/dev/null 2>&1; done
sed -i 's|DROPBEAR_EXTRA_ARGS=.*|DROPBEAR_EXTRA_ARGS="-p 143 -p 442 -p 1099 -b /etc/gratis/banner.txt"|' /etc/default/dropbear 2>/dev/null
systemctl restart dropbear 2>/dev/null || true
sshd -t 2>/dev/null && systemctl restart ssh 2>/dev/null || true

systemctl enable --now fail2ban >/dev/null 2>&1 || true

# SlowDNS: redirect UDP 53 -> 5300 harus dipasang ulang tiap service start,
# karena aturan iptables hilang setelah reboot (auto-reboot harian 04:00)
if [ -f /etc/systemd/system/slowdns.service ]; then
    if ! grep -q 'ExecStartPre=.*REDIRECT --to-ports 5300' /etc/systemd/system/slowdns.service; then
        sed -i '/^ExecStart=\/etc\/gratis\/slowdns\/dnstt-server/i ExecStartPre=/bin/sh -c "iptables -t nat -C PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null || iptables -t nat -A PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300"\nExecStartPre=/bin/sh -c "iptables -C INPUT -p udp --dport 53 -j ACCEPT 2>/dev/null || iptables -A INPUT -p udp --dport 53 -j ACCEPT"\nExecStartPre=/bin/sh -c "iptables -C INPUT -p udp --dport 5300 -j ACCEPT 2>/dev/null || iptables -A INPUT -p udp --dport 5300 -j ACCEPT"' /etc/systemd/system/slowdns.service
    fi
    ufw allow 53/udp >/dev/null 2>&1 || true
    systemctl daemon-reload
    systemctl restart slowdns 2>/dev/null || true
    echo "[+] SlowDNS: redirect UDP 53 -> 5300 dipasang permanen di unit systemd"
fi
echo "Update selesai."
