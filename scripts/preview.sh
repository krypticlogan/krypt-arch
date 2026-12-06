#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
if [[ -z ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || ! hyprctl version >/dev/null; then
    printf 'Run this command from a terminal in Hyprland.\n' >&2
    exit 1
fi

if ! verification=$(Hyprland --verify-config -c "$repo/dotfiles/desktop/.config/hypr/hyprland.lua" 2>&1); then
    printf '%s\n' "$verification" >&2
    exit 1
fi

"$repo/scripts/dotfiles.sh"
hyprctl reload

if pgrep -u "$UID" -x waybar >/dev/null; then
    pkill -USR2 -u "$UID" -x waybar
fi
if pgrep -u "$UID" -x swaync >/dev/null; then
    swaync-client --skip-wait --reload-config
    swaync-client --skip-wait --reload-css
fi
if pgrep -u "$UID" -x kitty >/dev/null; then
    pkill -USR1 -u "$UID" -x kitty
fi

printf 'Desktop preview ready. Reopen GTK apps, the launcher, or the wallpaper picker to see their changes.\n'
