#!/bin/bash
source /etc/gratis/common.sh
DOMAIN="$(cat /etc/gratis/domain 2>/dev/null)"
[ -z "$DOMAIN" ] && { warn "Tanpa domain, SSL dilewati."; exit 0; }
if [ ! -x ~/.acme.sh/acme.sh ]; then
    curl -s --happy-eyeballs-timeout-ms 200 https://get.acme.sh | sh -s email=admin@"$DOMAIN" >/dev/null 2>&1
fi
systemctl stop nginx
~/.acme.sh/acme.sh --set-default-ca --server letsencrypt >/dev/null 2>&1; ~/.acme.sh/acme.sh --register-account -m admin@"$DOMAIN" --server letsencrypt >/dev/null 2>&1; ~/.acme.sh/acme.sh --update-account -m admin@"$DOMAIN" >/dev/null 2>&1; ~/.acme.sh/acme.sh --issue -d "$DOMAIN" --standalone -k ec-384 --force || warn "Issue sertifikat gagal, lanjut tanpa SSL."
mkdir -p /etc/gratis/ssl
if ~/.acme.sh/acme.sh --install-cert -d "$DOMAIN" --ecc \
    --key-file /etc/gratis/ssl/key.pem \
    --fullchain-file /etc/gratis/ssl/cert.pem; then
    cat > /etc/nginx/conf.d/gratis-ssl.conf <<EOF
server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name $DOMAIN;
    ssl_certificate /etc/gratis/ssl/cert.pem;
    ssl_certificate_key /etc/gratis/ssl/key.pem;
    ssl_protocols TLSv1.2 TLSv1.3;

    location /ssh {
        proxy_pass http://127.0.0.1:10000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_read_timeout 86400s;
        proxy_send_timeout 86400s;
    }

    include /etc/nginx/gratis-xray-locations.inc;

    location / {
        return 200 "GRATIS SSH WebSocket\n";
        add_header Content-Type text/plain;
    }
}
EOF
    log "SSL aktif di 443 untuk $DOMAIN."
fi
systemctl restart nginx
