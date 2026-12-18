#!/bin/bash
read -rp "Username yang dihapus: " user
[ -z "$user" ] && exit 1
if id "$user" >/dev/null 2>&1; then
    userdel -r "$user" 2>/dev/null
    rm -f "/etc/gratis/limit-ip/ssh-$user" "/etc/gratis/quota/ssh-$user"
    echo "User $user dihapus."
else
    echo "User $user tidak ditemukan."
fi
