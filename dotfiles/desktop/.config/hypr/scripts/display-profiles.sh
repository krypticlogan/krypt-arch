#!/usr/bin/env bash
set -euo pipefail

shopt -s nullglob
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/nwg-displays"
profiles=("$config_dir"/profiles/*.json)
if (( ${#profiles[@]} == 0 )); then
    exec nwg-displays
fi

names=("${profiles[@]##*/}")
selection=$(printf '%s\n' "${names[@]%.json}" |
    fuzzel --dmenu --only-match --prompt="Display profile: " --width=46 --lines=8) || exit 0
[[ -n $selection ]] || exit 0

if ! nwg-displays-apply --profile="$selection"; then
    notify-send "Display profiles" "Could not apply $selection"
    exit 1
fi
