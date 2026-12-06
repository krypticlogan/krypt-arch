#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
packages=(desktop apps wallpapers zsh codex)
stow_args=(--dir="$repo/dotfiles" --target="$HOME")

# Keep directories shared with applications outside the Stow packages.
mkdir -p -- "$HOME/.config/"{gh,zed} "$HOME/.local/share/icons/hicolor/scalable/apps" "$HOME/.codex"
stow "${stow_args[@]}" --simulate "${packages[@]}"
stow "${stow_args[@]}" "${packages[@]}"

lock_image="$HOME/.local/share/krypt/lockscreen.jpg"
if [[ ! -e "$lock_image" && ! -L "$lock_image" ]]; then
    mkdir -p -- "${lock_image%/*}"
    ln -sT -- ../wallpapers/violet-hour.jpg "$lock_image" ||
        [[ -e "$lock_image" || -L "$lock_image" ]]
fi
