#!/usr/bin/env bash
set -euo pipefail

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
if [[ $# -gt 1 || ( $# -eq 1 && $1 != --aur ) ]]; then
    echo "Usage: $0 [--aur]" >&2
    exit 2
fi
if [[ ${1:-} == --aur ]] && ! command -v paru >/dev/null; then
    echo "Paru is required with --aur." >&2
    exit 1
fi

arch_packages=()
for group in base desktop applications development fonts; do
    mapfile -t group_packages < "$project/packages/$group.txt"
    arch_packages+=("${group_packages[@]}")
done
sudo pacman -Syu --needed "${arch_packages[@]}"

if [[ ${1:-} == --aur ]]; then
    mapfile -t aur_packages < "$project/packages/aur.txt"
    paru -S --needed "${aur_packages[@]}"
fi
