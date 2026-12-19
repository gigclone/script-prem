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
    IFACE=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
    read TODAY_RX TODAY_TX TODAY_TOT <<< "$(vnstat -i "$IFACE" 2>/dev/null | awk '/today/{print $2$3, $5$6, $8$9}')"
    read YEST_RX YEST_TX YEST_TOT <<< "$(vnstat -i "$IFACE" 2>/dev/null | awk '/yesterday/{print $2$3, $5$6, $8$9}')"
    read MON_RX MON_TX MON_TOT <<< "$(vnstat -i "$IFACE" -m 2>/dev/null | awk -v m="$(date +%Y-%m)" '$1==m{print $2$3, $5$6, $8$9}')"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║[38;5;196m Domain : ${DOMAIN:-} ${N}"
    [ -n "$NS" ] && echo -e "${C}║[38;5;202m NS     : $NS ${N}"
    echo -e "${C}║[38;5;208m IP     : ${IP:-} ${N}"
    echo -e "${C}║[38;5;214m OS     : ${OS:-} ${N}"
    echo -e "${C}║[38;5;220m RAM    : $RAM ${N}"
    echo -e "${C}║[38;5;226m Uptime : $UPTIME ${N}"
    EXP=$(cat /etc/gratis/ijin-exp 2>/dev/null)
    echo -e "${C}║[38;5;46m Exp Script : ${EXP:-} ${N}"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║${C} SSH $(svc ssh)  Xray $(svc xray)  Nginx $(svc nginx)  SlowDNS $(svc slowdns) ${N}"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║${C} Daily Usage     : ${TODAY_TOT:-0} ${N}"
    echo -e "${C}║${C} Yesterday Usage : ${YEST_TOT:-0} ${N}"
    echo -e "${C}║${C} Monthly Usage   : ${MON_TOT:-0} ${N}"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║${C}                 MENU UTAMA                   ${N}"
    echo -e "${C}║${N}"
    echo -e "${C}║${N}"
    echo -e "${C}║${G}  [1]${C} SSH            ${G}[5]${C} Shadowsocks ${N}"
    echo -e "${C}║${G}  [2]${C} VMess          ${G}[6]${C} SlowDNS ${N}"
    echo -e "${C}║${G}  [3]${C} VLESS          ${G}[7]${Y} Restart Service ${N}"
    echo -e "${C}║${G}  [4]${C} Trojan         ${G}[8]${Y} Info Akun ${N}"
    echo -e "${C}║${G}  [9]${C} WireGuard      ${G}[14]${Y} Telegram Notify ${N}"
    echo -e "${C}║${G} [10]${C} UDP Custom     ${G}[15]${Y} Ganti Domain/Banner ${N}"
    echo -e "${C}║${G} [11]${Y} Limit IP/Kuota ${G}[16]${Y} Speedtest ${N}"
    echo -e "${C}║${G} [12]${Y} Port Info      ${G}[17]${Y} BBR / Swap / DNS ${N}"
    echo -e "${C}║${G} [13]${Y} Backup/Restore ${G}[18]${Y} Auto Reboot ${N}"
    echo -e "${C}║${R}  [0]${R} Keluar ${N}"
    echo -e "${C}╠══════════════════════════════════════════════╣${N}"
    echo -e "${C}║${Y}      Gunakan script ini dengan bijak       ${C}║${N}"
    echo -e "${C}╚══════════════════════════════════════════════╝${N}"
    read -rp "Pilih [0-18]: " opt
    case "$opt" in
        1) menu-ssh ;; 2) menu-vmess ;; 3) menu-vless ;;
        4) menu-trojan ;; 5) menu-ss ;; 6) menu-slowdns ;;
        7) restart-service ;; 8) info-akun ;; 0) exit 0 ;;
        9) install-wireguard ;; 10) install-udp ;;
        11) echo "Limit IP/Kuota diatur saat buat akun." ;; 12) port-info ;; 13) backup-restore ;; 14) notify-telegram ;;
        15) change-domain ;; 16) speedtest ;; 17) install-bbr ;; 18) auto-reboot ;;
        *) echo "Pilihan tidak dikenal." ;;
    esac
    echo; read -rp "Tekan Enter untuk kembali..." _
done
