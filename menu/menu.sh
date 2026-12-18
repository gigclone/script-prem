#!/bin/bash
# menu - KAMPRET DASAR
R='\033[1;31m'; G='\033[1;32m'; Y='\033[1;33m'; C='\033[1;36m'; W='\033[1;37m'; N='\033[0m'
svc() { systemctl is-active --quiet "$1" && echo -e "${G}ON${N}" || echo -e "${R}OFF${N}"; }
while true; do
    clear
    DOMAIN=$(cat /etc/gratis/domain 2>/dev/null)
    NS=$(cat /etc/gratis/slowdns/ns-domain 2>/dev/null)
    IP=$(curl -s -4 --max-time 3 ipinfo.io/ip)
    OS=$(. /etc/os-release 2>/dev/null; echo "$PRETTY_NAME")
    RAM=$(free -m | awk '/Mem:/{printf "%d/%d MB",$3,$2}')
    UPTIME=$(uptime -p | sed 's/up //')
    echo -e "${C}╔══════════════════════════════════════════════╗${N}"
    echo -e "${C}║${Y}           ∆  KAMPRET DASAR  ∆               ${C}║${N}"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║${W} Domain : ${DOMAIN:-} ${N}"
    [ -n "$NS" ] && echo -e "${C}║${W} NS     : $NS ${N}"
    echo -e "${C}║${W} IP     : ${IP:-} ${N}"
    echo -e "${C}║${W} OS     : ${OS:-} ${N}"
    echo -e "${C}║${W} RAM    : $RAM ${N}"
    echo -e "${C}║${W} Uptime : $UPTIME ${N}"
    EXP=$(curl -s --max-time 5 https://raw.githubusercontent.com/gigclone/ijin/main/ijin.txt | awk -F'|' -v ip="$IP" '$2==ip{print $3}')
    echo -e "${C}║${W} Exp Script : ${EXP:-} ${N}"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║${W} SSH $(svc ssh)  Xray $(svc xray)  Nginx $(svc nginx)  SlowDNS $(svc slowdns) ${N}"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║${G}  [1]${W} SSH            ${G}[5]${W} Shadowsocks ${N}"
    echo -e "${C}║${G}  [2]${W} VMess          ${G}[6]${W} SlowDNS ${N}"
    echo -e "${C}║${G}  [3]${W} VLESS          ${G}[7]${W} Restart Service ${N}"
    echo -e "${C}║${G}  [4]${W} Trojan         ${G}[8]${W} Info Akun ${N}"
    echo -e "${C}║${G}  [9]${W} WireGuard      ${G}[15]${W} Backup/Restore ${N}"
    echo -e "${C}║${G} [10]${W} Reality        ${G}[16]${W} Telegram Notify ${N}"
    echo -e "${C}║${G} [11]${W} OpenVPN        ${G}[17]${W} Ganti Domain/Banner ${N}"
    echo -e "${C}║${G} [12]${W} UDP Custom     ${G}[18]${W} Speedtest ${N}"
    echo -e "${C}║${G} [13]${W} Limit IP/Kuota ${G}[19]${W} BBR / Swap / DNS ${N}"
    echo -e "${C}║${G} [14]${W} Port Info      ${G}[20]${W} Auto Reboot ${N}"
    echo -e "${C}║${R}  [0]${W} Keluar ${N}"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║${Y}      Gunakan script ini dengan bijak       ${C}║${N}"
    echo -e "${C}╚══════════════════════════════════════════════╝${N}"
    read -rp "Pilih [0-20]: " opt
    case "$opt" in
        1) menu-ssh ;; 2) menu-vmess ;; 3) menu-vless ;;
        4) menu-trojan ;; 5) menu-ss ;; 6) menu-slowdns ;;
        7) restart-service ;; 8) info-akun ;; 0) exit 0 ;;
        9) install-wireguard ;; 10) bash <(wget -qO- https://raw.githubusercontent.com/gigclone/script-prem/main/protocols/reality.sh) ;;
        11) bash <(wget -qO- https://raw.githubusercontent.com/gigclone/script-prem/main/protocols/openvpn.sh) ;; 12) install-udp ;;
        13) echo "Limit IP/Kuota diatur saat buat akun." ;; 14) port-info ;; 15) backup-restore ;; 16) notify-telegram ;;
        17) change-domain ;; 18) speedtest ;; 19) install-bbr ;; 20) auto-reboot ;;
        *) echo "Pilihan tidak dikenal." ;;
    esac
    echo; read -rp "Tekan Enter untuk kembali..." _
done
