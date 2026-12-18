#!/bin/bash
# gratis - fungsi bersama
REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/gigclone/script-prem/main}"
log()  { echo -e "\e[1;32m[+]\e[0m $*"; }
warn() { echo -e "\e[1;33m[!]\e[0m $*"; }
die()  { echo -e "\e[1;31m[x]\e[0m $*"; exit 1; }

require_root() {
    [ "$(id -u)" = "0" ] || die "Jalankan sebagai root."
    . /etc/os-release
    case "$ID" in debian|ubuntu) ;; *) die "OS tidak didukung: $ID (perlu Debian/Ubuntu)";; esac
}

fetch() { # fetch <path-repo> <tujuan>
    local tmp; tmp="$(mktemp)"
    if wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/$1?v=$(date +%s)" && [ -s "$tmp" ]; then
        mv "$tmp" "$2"
    else
        rm -f "$tmp"; die "Gagal unduh $1"
    fi
}

run_module() { # run_module <nama>
    local tmp; tmp="$(mktemp)"
    log "Modul: $1"
    wget --prefer-family=IPv4 --timeout=15 --tries=3 -q -O "$tmp" "$REPO_RAW/install/$1?v=$(date +%s)" || die "Gagal unduh modul $1"
    [ -s "$tmp" ] || die "Modul $1 kosong"
    bash "$tmp" || die "Modul $1 gagal"
    rm -f "$tmp"
}
