#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
packages=(desktop apps wallpapers zsh codex)
stow_args=(--dir="$repo/dotfiles" --target="$HOME")

# Keep directories shared with applications outside the Stow packages.
mkdir -p -- "$HOME/.config/"{gh,zed} "$HOME/.local/share/icons/hicolor/scalable/apps" "$HOME/.codex"
failed=0
for package in "${packages[@]}"; do
    if ! { stow "${stow_args[@]}" --simulate "$package" &&
        stow "${stow_args[@]}" "$package"; }; then
        printf 'Could not link the %s Stow package. Resolve its conflicts and rerun setup.\n' "$package" >&2
        failed=1
    fi
done

lock_image="$HOME/.local/share/krypt/lockscreen.jpg"
if [[ ! -e "$lock_image" && ! -L "$lock_image" && -f "$HOME/.local/share/wallpapers/violet-hour.jpg" ]]; then
    mkdir -p -- "${lock_image%/*}"
    ln -sT -- ../wallpapers/violet-hour.jpg "$lock_image" ||
        [[ -e "$lock_image" || -L "$lock_image" ]]
fi
exit "$failed"
