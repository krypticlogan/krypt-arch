#!/usr/bin/env bash
set -euo pipefail

picker="${XDG_CONFIG_HOME:-$HOME/.config}/qs-wallpaper-picker"
export QS_WALLPAPER_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers"

for dependency in quickshell awww awww-daemon magick; do
    if ! command -v "$dependency" >/dev/null; then
        if [[ ${1:-} == --restore ]]; then
            exec hyprpaper
        fi
        notify-send "Wallpaper picker" "Missing dependency: $dependency"
        exit 1
    fi
done

if ! awww query >/dev/null 2>&1; then
    awww-daemon &
    for attempt in {1..30}; do
        if awww query >/dev/null 2>&1; then
            break
        fi
        sleep 0.1
    done
    if ! awww query >/dev/null 2>&1; then
        notify-send "Wallpaper picker" "The wallpaper daemon did not start"
        exit 1
    fi
fi

if [[ ${1:-} == --restore ]] || pgrep -u "$UID" -x hyprpaper >/dev/null; then
    last="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper_picker/last_wallpaper"
    if [[ ! -s "$last" ]] || ! "$picker/scripts/restore_wallpaper.sh"; then
        if [[ -f "$QS_WALLPAPER_DIR/great_wave.jpg" ]]; then
            awww img --transition-type none "$QS_WALLPAPER_DIR/great_wave.jpg"
        fi
    fi
    pkill -u "$UID" -x hyprpaper || true
fi

if [[ ${1:-} != --restore ]]; then
    exec "$picker/scripts/open_picker.sh"
fi
