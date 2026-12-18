#!/bin/bash
source /etc/gratis/common.sh
mkdir -p /etc/gratis
cat > /etc/gratis/banner.txt <<'EOF'
====================================
        GRATIS SSH WEBSOCKET
     Dilarang torrent & spam!
====================================
EOF
grep -q '^Banner' /etc/ssh/sshd_config || echo 'Banner /etc/gratis/banner.txt' >> /etc/ssh/sshd_config
grep -q '^Port 22' /etc/ssh/sshd_config || echo 'Port 22' >> /etc/ssh/sshd_config
sed -i 's|^#\?PasswordAuthentication.*|PasswordAuthentication yes|' /etc/ssh/sshd_config
# shell tunnel
grep -q '^/bin/false' /etc/shells || echo '/bin/false' >> /etc/shells
# dropbear 109 + 143
if [ -f /etc/default/dropbear ]; then
    sed -i 's|^NO_START=.*|NO_START=0|' /etc/default/dropbear
    sed -i 's|^DROPBEAR_PORT=.*|DROPBEAR_PORT=109|' /etc/default/dropbear
    grep -q 'DROPBEAR_EXTRA_ARGS' /etc/default/dropbear \
        && sed -i 's|^DROPBEAR_EXTRA_ARGS=.*|DROPBEAR_EXTRA_ARGS="-p 143 -p 442 -p 1099 -b /etc/gratis/banner.txt"|' /etc/default/dropbear \
        || echo 'DROPBEAR_EXTRA_ARGS="-p 143 -p 442 -p 1099 -b /etc/gratis/banner.txt"' >> /etc/default/dropbear
fi
systemctl enable ssh dropbear >/dev/null 2>&1
for pt in 2222 777 888; do
    grep -qx "Port $pt" /etc/ssh/sshd_config || echo "Port $pt" >> /etc/ssh/sshd_config
done
systemctl restart ssh dropbear
log "SSH 22 + Dropbear 109/143 aktif."
