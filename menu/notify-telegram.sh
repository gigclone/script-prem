#!/bin/bash
# notify-telegram - kirim notifikasi ke Telegram pemilik (bila sudah diisi)
# Setup: menu NOTIF TELEGRAM. Konfig: /etc/gratis/telegram-backup.conf
# Pakai: notify-telegram "pesan"
if [ "$1" = "setup" ]; then
    clear
    echo "=== NOTIF TELEGRAM ==="
    echo "Isi token bot (@BotFather) dan chat ID kamu:"
    read -rp "Token bot Telegram: " TG_TOKEN
    read -rp "Chat ID Telegram: " TG_CHAT
    mkdir -p /etc/gratis
    cat > /etc/gratis/telegram-backup.conf <<EOF
TG_TOKEN="$TG_TOKEN"
TG_CHAT="$TG_CHAT"
EOF
    chmod 600 /etc/gratis/telegram-backup.conf
    notify-telegram "Notifikasi gratis aktif di $(hostname)"
    echo "Tersimpan. Notifikasi tes terkirim."
    exit 0
fi
[ -f /etc/gratis/telegram-backup.conf ] || exit 0
source /etc/gratis/telegram-backup.conf
[ -n "$TG_TOKEN" ] && [ -n "$TG_CHAT" ] || exit 0
curl -s -m 10 -X POST "https://api.telegram.org/bot$TG_TOKEN/sendMessage" \
    -d chat_id="$TG_CHAT" -d text="$1" >/dev/null 2>&1 || true
