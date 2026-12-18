#!/bin/bash
# backup-restore - arahkan ke satu file di repo backup
# https://github.com/gigclone/backup
tmp="$(mktemp)"
if wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" \
    "https://raw.githubusercontent.com/gigclone/backup/main/backup-restore.sh?v=$(date +%s)" \
    && [ -s "$tmp" ]; then
    bash "$tmp"
else
    echo "Gagal unduh backup-restore.sh dari repo backup."
fi
rm -f "$tmp"
