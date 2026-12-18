#!/bin/bash
# Backup otomatis ke GitHub setelah buat akun (jalan hanya jika sudah dikonfigurasi)
CONF="/etc/gratis/backup/github-backup.conf"
[ -f "$CONF" ] || exit 0
source "$CONF"
[ -n "$GH_USER" ] && [ -n "$GH_REPO" ] && [ -n "$GH_TOKEN" ] && [ -n "$BACKUP_PASS" ] || exit 0
name="backup-$(hostname)-$(date +%Y%m%d-%H%M%S).tar.gz.enc"
tar czf - --exclude=/etc/gratis/backup /etc/gratis /etc/xray/config.json 2>/dev/null | openssl enc -aes-256-cbc -salt -pbkdf2 -pass pass:"$BACKUP_PASS" -out "/tmp/$name" 2>/dev/null || exit 0
content=$(base64 -w0 "/tmp/$name")
curl -s -X PUT -H "Authorization: Bearer $GH_TOKEN" -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$GH_USER/$GH_REPO/contents/$name" \
  -d "{\"message\":\"auto backup $name\",\"content\":\"$content\"}" >/dev/null && echo "Backup GitHub: $name"
rm -f "/tmp/$name"
