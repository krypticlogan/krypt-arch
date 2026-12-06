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

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
"$project/scripts/home-dirs.sh"
"$project/scripts/packages.sh"
"$project/scripts/dotfiles.sh"

# Codex stores machine-specific preferences in its writable local config.
codex_config="${CODEX_HOME:-$HOME/.codex}/config.toml"
if [[ ! -e "$codex_config" && ! -L "$codex_config" ]]; then
    mkdir -p -- "$(dirname -- "$codex_config")"
    install -m 600 "$project/dotfiles/codex/.codex/config.toml" "$codex_config"
fi

# Spotifast reads regular palette files and writes its own settings.
spotifast_config="${XDG_CONFIG_HOME:-$HOME/.config}/spotifast"
mkdir -p -- "$spotifast_config/themes"
install -m 644 -- "$project/themes/spotifast/Krypt.json" "$spotifast_config/themes/Krypt.json"
if [[ ! -e "$spotifast_config/settings.json" && ! -L "$spotifast_config/settings.json" ]]; then
    (
        umask 077
        printf '%s\n' '{"theme":"dark","custom_theme":"Krypt.json","accent_from_art":false}' > "$spotifast_config/settings.json"
    )
fi

xdg-mime default zen.desktop x-scheme-handler/http x-scheme-handler/https text/html
python3 "$project/scripts/zen-transparency.py"
xdg-mime default mpv.desktop video/mp4 video/webm video/x-matroska

user=$(id -un)
login_entry=$(getent passwd "$user")
if [[ ${login_entry##*:} != /usr/bin/zsh ]]; then
    sudo chsh -s /usr/bin/zsh "$user"
fi
