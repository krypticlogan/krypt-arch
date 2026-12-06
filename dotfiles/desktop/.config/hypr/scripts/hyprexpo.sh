#!/usr/bin/env bash
set -euo pipefail

repository=https://github.com/sandwichfarm/hyprexpo
registered() {
    hyprpm list | grep 'Repository hyprexpo ' >/dev/null
}

if [[ ${1:-} == --startup ]]; then
    if registered && hyprpm reload; then
        exit 0
    fi
    exec kitty --class krypt-plugin-setup --title "HyprExpo setup" "$0"
fi

# Build against the ABI of the installed and running Hyprland session.
if ! hyprpm update; then
    echo "HyprExpo setup could not update Hyprland headers or plugins."
    exit 1
fi
if ! registered; then
    hyprpm add "$repository" <<< y
fi
hyprpm enable hyprexpo
hyprpm reload
