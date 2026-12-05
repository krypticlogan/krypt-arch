#!/usr/bin/env bash

choice=$(printf '%s\n' \
    "Lock" \
    "Suspend" \
    "Log out" \
    "Reboot" \
    "Shutdown" |
    fuzzel --dmenu --prompt="Power: ")

case "$choice" in
    "Lock")     hyprlock ;;
    "Suspend")  systemctl suspend ;;
    "Log out")  uwsm stop ;;
    "Reboot")   systemctl reboot ;;
    "Shutdown") systemctl poweroff ;;
esac
