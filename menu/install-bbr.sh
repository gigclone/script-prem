#!/bin/bash
# install-bbr - aktifkan TCP BBR + fq lewat sysctl (bawaan kernel)
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ INSTALL BBR ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo "Kernel          : $(uname -r)"
echo "Congestion saat ini: $(sysctl -n net.ipv4.tcp_congestion_control)"
echo "Tersedia        : $(sysctl -n net.ipv4.tcp_available_congestion_control)"

cat > /etc/sysctl.d/99-gratis-bbr.conf <<'EOF'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
sysctl -p /etc/sysctl.d/99-gratis-bbr.conf

if [ "$(sysctl -n net.ipv4.tcp_congestion_control)" = "bbr" ]; then
    echo "BBR aktif."
else
    echo "Kernel tidak mendukung BBR, tidak ada perubahan efektif."
fi
