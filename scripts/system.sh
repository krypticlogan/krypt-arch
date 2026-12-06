#!/usr/bin/env bash
set -euo pipefail

if (( EUID != 0 )); then
    echo "Run this script as root." >&2
    exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

arch_packages=()
for group in system base desktop applications development fonts; do
    mapfile -t group_packages < "$project/packages/$group.txt"
    arch_packages+=("${group_packages[@]}")
done
pacman -Syu --needed --noconfirm "${arch_packages[@]}"

deploy_config() {
    local source=$1 target=$2
    if ! cmp -s -- "$source" "$target"; then
        install --backup=numbered -m 644 -- "$source" "$target"
    fi
}

deploy_config "$project/system/greetd/config.toml" /etc/greetd/config.toml
deploy_config "$project/system/greetd/pam" /etc/pam.d/greetd
install -d -m 755 /etc/NetworkManager/conf.d
deploy_config "$project/system/networkmanager/20-rtl8723de-powersave.conf" \
    /etc/NetworkManager/conf.d/20-rtl8723de-powersave.conf

systemctl enable NetworkManager.service tailscaled.service bluetooth.service \
    systemd-timesyncd.service greetd.service
