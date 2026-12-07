#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run this script as the desktop user." >&2
    exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
mapfile -t aur_packages < "$project/packages/aur.txt"

if (( $# )); then
    for package in "$@"; do
        if ! printf '%s\n' "${aur_packages[@]}" | grep -Fxq -- "$package"; then
            printf 'Unknown optional package: %s\n' "$package" >&2
            exit 2
        fi
    done
    aur_packages=("$@")
fi
for dependency in pacman git makepkg; do
    if ! command -v "$dependency" >/dev/null; then
        printf 'Missing %s. Run bootstrap before installing AUR packages.\n' "$dependency" >&2
        exit 1
    fi
done

build_dir=$(mktemp -d)
trap 'find "$build_dir" -depth -delete' EXIT

failed=()
for package in "${aur_packages[@]}"; do
    if pacman -Qq "$package" >/dev/null 2>&1; then
        continue
    fi
    printf 'Installing %s from the AUR\n' "$package"
    checkout=$build_dir/$package
    if ! { git clone --depth=1 "https://aur.archlinux.org/$package.git" "$checkout" &&
        (cd -- "$checkout" && makepkg --syncdeps --install --needed --noconfirm); }; then
        failed+=("$package")
    fi
done

if (( ${#failed[@]} )); then
    printf 'AUR packages to retry: %s\n' "${failed[*]}" >&2
    exit 1
fi
