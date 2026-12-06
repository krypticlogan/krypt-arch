#!/usr/bin/env bash
set -euo pipefail

show_level() {
    local tag=$1 title=$2 icon=$3 body=$4 percent=$5
    notify-send --app-name="Desktop controls" --icon="$icon" --urgency=low \
        --expire-time=1400 --transient \
        --hint="string:x-canonical-private-synchronous:$tag" \
        --hint="int:value:$((percent > 100 ? 100 : percent))" "$title" "$body" || true
}

speaker=@DEFAULT_AUDIO_SINK@
microphone=@DEFAULT_AUDIO_SOURCE@
endpoint=$speaker
tag=volume
title=Volume
icon=audio-volume-high-symbolic

case "${1:-}" in
    volume-up) wpctl set-volume -l 1 "$speaker" 5%+ ;;
    volume-down) wpctl set-volume "$speaker" 5%- ;;
    speaker-mute) wpctl set-mute "$speaker" toggle ;;
    mic-mute)
        endpoint=$microphone
        tag=microphone
        title=Microphone
        icon=audio-input-microphone-symbolic
        wpctl set-mute "$endpoint" toggle
        ;;
    brightness-up|brightness-down)
        change=5%+
        [[ $1 == brightness-up ]] || change=5%-
        brightness=$(brightnessctl --class=backlight -m -e4 -n2 set "$change")
        IFS=, read -r _ _ _ level _ <<< "$brightness"
        show_level brightness Brightness display-brightness-symbolic "$level" "${level%%%}"
        exit
        ;;
    *) printf 'Unknown desktop control: %s\n' "${1:-}" >&2; exit 2 ;;
esac

volume=$(wpctl get-volume "$endpoint")
read -r _ level flag <<< "$volume"
percent=$(LC_ALL=C awk -v level="$level" 'BEGIN { printf "%.0f", level * 100 }')
if [[ $flag == '[MUTED]' ]]; then
    icon=audio-volume-muted-symbolic
    [[ $endpoint != "$microphone" ]] || icon=microphone-sensitivity-muted-symbolic
    show_level "$tag" "$title" "$icon" Muted 0
else
    show_level "$tag" "$title" "$icon" "$percent%" "$percent"
fi
