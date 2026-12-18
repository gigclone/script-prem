#!/bin/bash
source /etc/gratis/common.sh
ufw allow 777/tcp >/dev/null 2>&1
ufw allow 888/tcp >/dev/null 2>&1
ufw allow 442/tcp >/dev/null 2>&1
ufw allow 1099/tcp >/dev/null 2>&1
ufw allow 22/tcp >/dev/null 2>&1
ufw allow 2222/tcp >/dev/null 2>&1
ufw allow 80/tcp >/dev/null 2>&1
ufw allow 443/tcp >/dev/null 2>&1
ufw allow 109/tcp >/dev/null 2>&1
ufw allow 143/tcp >/dev/null 2>&1
ufw --force enable >/dev/null 2>&1
log "Firewall: 22, 109, 143 + TLS 443 + NTLS 80 dibuka."
