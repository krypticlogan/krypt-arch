#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
packages=(desktop apps wallpapers zsh)
declare -A old_links=(
    [.config/Thunar]=../dotfiles/apps/.config/Thunar
    [.config/fuzzel]=../dotfiles/desktop/.config/fuzzel
    [.config/gh/config.yml]=../../dotfiles/apps/.config/gh/config.yml
    [.config/gtk-3.0]=../dotfiles/desktop/.config/gtk-3.0
    [.config/hypr]=../dotfiles/desktop/.config/hypr
    [.config/kitty]=../dotfiles/desktop/.config/kitty
    [.config/waybar]=../dotfiles/desktop/.config/waybar
    [.config/waypaper]=../dotfiles/desktop/.config/waypaper
    [.config/zed/settings.json]=../../dotfiles/apps/.config/zed/settings.json
    [.local/share/wallpapers]=../../dotfiles/wallpapers/.local/share/wallpapers
    [.zshrc]=dotfiles/zsh/.zshrc
)
stow_args=(--dir="$repo/dotfiles" --target="$HOME")
pending=()
removed=()
for path in "${!old_links[@]}"; do
    target=$HOME/$path
    if [[ -L "$target" && ! -e "$target" && $(readlink -- "$target") == "${old_links[$path]}" ]]; then
        pending+=("$path")
    fi
done

restore_links() {
    local status=$?
    if (( status != 0 )); then
        for path in "${removed[@]}"; do
            if [[ ! -e "$HOME/$path" && ! -L "$HOME/$path" ]]; then
                ln -s -- "${old_links[$path]}" "$HOME/$path"
            fi
        done
    fi
}
trap restore_links EXIT

for path in "${pending[@]}"; do
    unlink -- "$HOME/$path"
    removed+=("$path")
done
mkdir -p -- "$HOME/.config" "$HOME/.local/share"
stow "${stow_args[@]}" --simulate "${packages[@]}"
stow "${stow_args[@]}" "${packages[@]}"
