#!/bin/bash
source /etc/gratis/common.sh
export DEBIAN_FRONTEND=noninteractive
# tunggu kunci apt (unattended-upgrades) maks 10 menit
for i in $(seq 1 60); do
    fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1 || break
    [ "$i" = 1 ] && warn "Menunggu kunci apt..."
    sleep 10
done
apt-get update -y
apt-get install -y -o Dpkg::Options::="--force-confold" \
    openssh-server dropbear nginx python3 jq curl wget unzip \
    vnstat fail2ban ufw netcat-openbsd lsof cron rsyslog gnupg
log "Paket terpasang."
systemctl enable --now fail2ban vnstat >/dev/null 2>&1 || true
