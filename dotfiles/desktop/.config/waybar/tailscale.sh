#!/usr/bin/env bash
set -euo pipefail

if ! state=$(tailscale status --json 2>/dev/null | jq -er '.BackendState'); then
    exec notify-send "Tailscale" "The service is unavailable."
fi

actions=("Show status" "Open admin console")
case "$state" in
    Running)
        status=Connected
        actions+=("Copy Tailscale IP" "Disconnect")
        ;;
    NeedsLogin|NoState)
        status="Sign-in required"
        actions+=("Sign in")
        ;;
    Stopped)
        status=Disconnected
        actions+=("Connect")
        ;;
    NeedsMachineAuth) status="Approval required" ;;
    *) status=$state ;;
esac

if ! choice=$(printf '%s\n' "${actions[@]}" | fuzzel --dmenu --lines "${#actions[@]}" --prompt "Tailscale ($status)> "); then
    exit 0
fi

case "$choice" in
    "Show status") exec kitty --title Tailscale --hold tailscale status ;;
    "Open admin console") exec xdg-open https://login.tailscale.com/admin/machines ;;
    "Copy Tailscale IP")
        address=$(tailscale ip -4)
        printf '%s' "$address" | wl-copy
        exec notify-send "Tailscale" "IP address copied."
        ;;
    "Connect"|"Sign in") exec kitty --title Tailscale --hold sudo tailscale up ;;
    "Disconnect") exec kitty --title Tailscale --hold sudo tailscale down ;;
esac
