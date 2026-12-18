#!/bin/bash
source /etc/gratis/common.sh
touch /etc/nginx/gratis-xray-locations.inc /etc/nginx/gratis-xray-locations-ntls.inc
fetch "config/nginx-ssh-ws.conf" /etc/nginx/conf.d/gratis-ssh-ws.conf
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl enable --now nginx >/dev/null 2>&1
systemctl restart nginx
log "Nginx port 80 aktif, path /ssh."
