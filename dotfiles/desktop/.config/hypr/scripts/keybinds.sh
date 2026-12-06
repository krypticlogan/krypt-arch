#!/usr/bin/env bash
set -euo pipefail

hyprctl binds -j | jq -r '
    def hasmod($bit): (.modmask / $bit | floor) % 2 == 1;
    def key_label:
        if .key == "slash" then "/"
        elif .key == "mouse:272" then "Left mouse"
        elif .key == "mouse:273" then "Right mouse"
        elif .key == "mouse_up" then "Scroll up"
        elif .key == "mouse_down" then "Scroll down"
        elif .key == "" then "Keycode " + (.keycode | tostring)
        elif (.key | length) == 1 then (.key | ascii_upcase)
        else .key
        end;

    map(select((.description // "") != ""))
    | sort_by(.description | ascii_downcase)
    | .[]
    | [
        (if hasmod(64) then "Super" else empty end),
        (if hasmod(4) then "Ctrl" else empty end),
        (if hasmod(8) then "Alt" else empty end),
        (if hasmod(1) then "Shift" else empty end),
        key_label
      ] as $keys
    | .description + "  —  " + ($keys | join(" + "))
' | fuzzel --dmenu --prompt="Shortcut: " --width=76 --lines=18
