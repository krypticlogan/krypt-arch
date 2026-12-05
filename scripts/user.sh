#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run this script as the desktop user." >&2
    exit 1
fi
if [[ $# -gt 1 || ( $# -eq 1 && $1 != --aur ) ]]; then
    echo "Usage: $0 [--aur]" >&2
    exit 2
fi
if [[ ${1:-} == --aur ]] && ! command -v paru >/dev/null; then
    echo "Paru is required with --aur." >&2
    exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
if [[ ${1:-} == --aur ]]; then
    "$project/scripts/packages.sh"
fi
"$project/scripts/dotfiles.sh"

user=$(id -un)
login_entry=$(getent passwd "$user")
if [[ ${login_entry##*:} != /usr/bin/zsh ]]; then
    sudo chsh -s /usr/bin/zsh "$user"
fi
