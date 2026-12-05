#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run this script as the desktop user." >&2
    exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

if ! command -v paru >/dev/null; then
    echo "Paru is required to install the AUR packages." >&2
    exit 1
fi

mapfile -t aur_packages < "$project/packages/aur.txt"
paru -S --needed "${aur_packages[@]}"
