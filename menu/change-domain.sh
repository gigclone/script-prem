#!/bin/bash
# change-domain - ganti domain + terbitkan ulang sertifikat SSL
clear
echo "Domain sekarang: $(cat /etc/gratis/domain 2>/dev/null || echo -)"
read -rp "Domain baru: " DOMAIN
[ -n "$DOMAIN" ] || exit 1
echo "$DOMAIN" > /etc/gratis/domain
sed -i "s/server_name .*/server_name $DOMAIN;/" /etc/nginx/conf.d/gratis-ssh-ws.conf 2>/dev/null
sed -i "s/server_name .*/server_name $DOMAIN;/" /etc/nginx/conf.d/gratis-ssl.conf 2>/dev/null
echo "Menerbitkan sertifikat untuk $DOMAIN ..."
if [ ! -x ~/.acme.sh/acme.sh ]; then
    curl -s --happy-eyeballs-timeout-ms 200 https://get.acme.sh | sh -s email=admin@"$DOMAIN" >/dev/null 2>&1
fi
systemctl stop nginx
if ~/.acme.sh/acme.sh --set-default-ca --server letsencrypt >/dev/null 2>&1; ~/.acme.sh/acme.sh --register-account -m admin@"$DOMAIN" --server letsencrypt >/dev/null 2>&1; ~/.acme.sh/acme.sh --update-account -m admin@"$DOMAIN" >/dev/null 2>&1; ~/.acme.sh/acme.sh --issue -d "$DOMAIN" --standalone -k ec-384 --force; then
    mkdir -p /etc/gratis/ssl
    ~/.acme.sh/acme.sh --install-cert -d "$DOMAIN" --ecc \
        --key-file /etc/gratis/ssl/key.pem \
        --fullchain-file /etc/gratis/ssl/cert.pem
    echo "Sertifikat $DOMAIN terpasang."
else
    echo "[!] Penerbitan sertifikat gagal. Pastikan A record $DOMAIN mengarah ke IP VPS ini dan port 80 terbuka."
fi
nginx -t && systemctl restart nginx
echo "Domain diganti ke $DOMAIN."
