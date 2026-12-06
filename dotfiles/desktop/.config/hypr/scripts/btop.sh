#!/usr/bin/env bash
set -euo pipefail

address=$(hyprctl clients -j | jq -r 'first(.[] | select(.class == "krypt-btop") | .address) // empty')
if [[ $address =~ ^0x[0-9a-fA-F]+$ ]]; then
    exec hyprctl dispatch "hl.dsp.focus({ window = \"address:$address\" })"
fi

exec flock -n "${XDG_RUNTIME_DIR:?}/krypt-btop.lock" kitty --class krypt-btop -o font_size=11 -e btop
