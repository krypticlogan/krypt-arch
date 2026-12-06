#!/usr/bin/env bash
set -euo pipefail

usage="—"
state="normal"
tooltip="Main storage usage unavailable"
mounts=""
while read -r used mountpoint; do
    [[ $used =~ ^[0-9]+%$ ]] || continue

    if [[ $mountpoint == / ]]; then
        usage=$used
        percent=${used%?}
        if (( percent >= 90 )); then
            state="critical"
        elif (( percent >= 70 )); then
            state="warning"
        fi
        tooltip="Main storage (/) • $used used"
    else
        mounts+=$'\n'"+ $mountpoint • $used used"
    fi
done < <(LC_ALL=C df -l -x tmpfs -x devtmpfs -x efivarfs -x squashfs --output=pcent,target)

jq -cn --arg text "$usage" --arg tooltip "$tooltip$mounts" --arg class "$state" \
    '{text: $text, tooltip: ($tooltip | @html), class: $class}'
