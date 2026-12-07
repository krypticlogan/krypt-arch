#!/usr/bin/env bash
set -euo pipefail

if (( EUID != 0 )); then
    echo "Run this script as root." >&2
    exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

arch_packages=()
for group in system base desktop applications fonts; do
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

failed=0
if ! { install -d -m 755 /etc/NetworkManager/conf.d &&
    deploy_config "$project/system/networkmanager/20-rtl8723de-powersave.conf" \
        /etc/NetworkManager/conf.d/20-rtl8723de-powersave.conf; }; then
    printf 'Could not install the NetworkManager power-saving override.\n' >&2
    failed=1
fi

for service in NetworkManager tailscaled bluetooth systemd-timesyncd; do
    if ! systemctl enable "$service.service"; then
        printf 'Could not enable %s.service.\n' "$service" >&2
        failed=1
    fi
done

if ! { deploy_config "$project/system/greetd/config.toml" /etc/greetd/config.toml &&
    deploy_config "$project/system/greetd/pam" /etc/pam.d/greetd &&
    systemctl enable greetd.service; }; then
    printf 'Could not configure or enable the greetd login.\n' >&2
    failed=1
fi

mapfile -t development_packages < "$project/packages/development.txt"
if ! pacman -S --needed --noconfirm "${development_packages[@]}"; then
    printf 'Development packages could not be installed. Rerun bootstrap to retry.\n' >&2
    failed=1
fi
exit "$failed"
