#!/bin/bash
# speedtest - uji kecepatan memakai speedtest-cli dari repo distro
clear
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
echo -e "\033[42m           ∆ SPEEDTEST ∆           \033[0m"
echo -e "\033[1;93m══════════════════════════════════════════\033[0m"
if ! command -v speedtest-cli >/dev/null 2>&1; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y >/dev/null
    apt-get install -y speedtest-cli
fi
speedtest-cli --simple
