#!/bin/bash
source /etc/gratis/common.sh
fetch "config/ws-proxy.py" /etc/gratis/ws-proxy.py
chmod +x /etc/gratis/ws-proxy.py
cat > /etc/systemd/system/ssh-ws.service <<'EOF'
[Unit]
Description=GRATIS SSH WebSocket Proxy
After=network.target ssh.service

[Service]
ExecStart=/usr/bin/python3 /etc/gratis/ws-proxy.py
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now ssh-ws >/dev/null 2>&1
systemctl restart ssh-ws
log "WebSocket proxy aktif di 127.0.0.1:10000."
