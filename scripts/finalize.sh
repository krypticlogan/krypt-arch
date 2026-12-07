#!/usr/bin/env bash
set -euo pipefail

if [[ $# -eq 1 && ( $1 == --help || $1 == -h ) ]]; then
    printf 'Usage: %s [AUR package ...]\n' "$0"
    printf 'Run after bootstrap as the desktop user. With no arguments, install all packages in packages/aur.txt.\n'
    exit 0
fi
if (( EUID == 0 )); then
    printf 'Run finalization as the desktop user.\n' >&2
    exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

configure_spotifast() {
    # Spotifast reads regular palette files and writes its own settings.
    local config="${XDG_CONFIG_HOME:-$HOME/.config}/spotifast"
    mkdir -p -- "$config/themes" &&
        install -m 644 -- "$project/themes/spotifast/Krypt.json" "$config/themes/Krypt.json" ||
        return 1
    if [[ ! -e "$config/settings.json" && ! -L "$config/settings.json" ]]; then
        (
            umask 077
            printf '%s\n' '{"theme":"dark","custom_theme":"Krypt.json","accent_from_art":false}' > "$config/settings.json"
        )
    fi
}

printf 'Optional finalization — AUR packages and app preferences\n'
failed=0
"$project/scripts/packages.sh" "$@" || failed=$?
if (( failed == 2 )); then
    exit 2
fi

if command -v zen-browser >/dev/null; then
    if ! xdg-mime default zen.desktop x-scheme-handler/http x-scheme-handler/https text/html; then
        printf 'Could not set Zen as the default browser.\n' >&2
        failed=1
    fi
    if ! python3 "$project/scripts/zen-transparency.py"; then
        printf 'Could not configure Zen transparency. Open and close Zen once, then retry finalization.\n' >&2
        failed=1
    fi
fi

if command -v spotifast >/dev/null || pacman -Qq spotifast-bin >/dev/null 2>&1; then
    if ! configure_spotifast; then
        printf 'Could not configure the Spotifast palette.\n' >&2
        failed=1
    fi
fi

if (( failed )); then
    printf 'Optional finalization is incomplete. Retry the reported steps when ready.\n' >&2
else
    printf 'Optional finalization complete.\n'
fi
exit "$failed"
