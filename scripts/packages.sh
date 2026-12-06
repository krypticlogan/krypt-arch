#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run this script as the desktop user." >&2
    exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
mapfile -t aur_packages < "$project/packages/aur.txt"
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT

for package in "${aur_packages[@]}"; do
    if pacman -Qq "$package" >/dev/null 2>&1; then
        continue
    fi
    checkout=$build_dir/$package
    git clone --depth=1 "https://aur.archlinux.org/$package.git" "$checkout"
    (cd -- "$checkout" && makepkg --syncdeps --install --needed --noconfirm)
done
