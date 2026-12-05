#!/usr/bin/env bash

hyprctl binds -j | jq -r '
    def hasmod($bit):
        (.modmask / $bit | floor) % 2 == 1;

    .[] |
    [
        (if hasmod(64) then "SUPER" else empty end),
        (if hasmod(1)  then "SHIFT" else empty end),
        (if hasmod(4)  then "CTRL"  else empty end),
        (if hasmod(8)  then "ALT"   else empty end),
        (if .key != "" then .key else "code:" + (.keycode | tostring) end)
    ] as $keys |

    ($keys | join(" + ")) + "  —  " +
    (if (.description // "") != ""
        then .description
        else "Undocumented binding"
    end)
' | sort | fuzzel --dmenu \
    --prompt="Shortcuts: " \
    --width=80 \
    --lines=20
