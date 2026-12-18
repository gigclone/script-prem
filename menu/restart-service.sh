#!/bin/bash
# restart-service - restart semua service gratis + tampilkan status
for svc in ssh dropbear ssh-ws xray nginx fail2ban; do
    systemctl restart "$svc" 2>/dev/null || systemctl restart sshd 2>/dev/null || true
    printf "%-12s : %s\n" "$svc" "$(systemctl is-active "$svc" 2>/dev/null)"
done
