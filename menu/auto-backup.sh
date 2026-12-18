#!/bin/bash
# auto-backup - backup otomatis harian 03:00 WIB ke Telegram/GitHub
# Dipasang langsung oleh installer/update; mode mengikuti konfig yang terisi.
if [ -f /etc/gratis/telegram-backup.conf ]; then
    mode=telegram
elif [ -f /etc/gratis/github-backup.conf ]; then
    mode=github
else
    mode=local
fi
tmp="$(mktemp)"
wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" \
    "https://raw.githubusercontent.com/gigclone/backup/main/backup-restore.sh?v=$(date +%s)" \
    && [ -s "$tmp" ] && bash "$tmp" "backup-$mode"
rm -f "$tmp"
