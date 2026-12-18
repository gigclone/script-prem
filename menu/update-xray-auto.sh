#!/bin/bash
# update-xray-auto - cek & update Xray core dari installer resmi (cron mingguan)
before="$(/usr/local/bin/xray version 2>/dev/null | head -1)"
bash -c "$(curl -sL --happy-eyeballs-timeout-ms 200 https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install >/dev/null 2>&1
after="$(/usr/local/bin/xray version 2>/dev/null | head -1)"
systemctl restart xray
echo "$(date '+%F %T') Xray: $before -> $after" >> /var/log/gratis-xray-update.log
if [ "$before" != "$after" ]; then
    notify-telegram "Xray core diperbarui di $(hostname): $after"
fi
