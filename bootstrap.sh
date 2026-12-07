#!/usr/bin/env bash
set -euo pipefail

if [[ $# -eq 1 && ( $1 == --help || $1 == -h ) ]]; then
    printf 'Usage: %s [--aur]\n' "$0"
    printf 'Set up the desktop. Use --aur to run optional finalization afterward.\n'
    exit 0
fi
if (( EUID == 0 )); then
    echo "Run bootstrap as the desktop user. It uses sudo for system provisioning." >&2
    exit 1
fi
if [[ $# -gt 1 || ( $# -eq 1 && $1 != --aur ) ]]; then
    echo "Usage: $0 [--aur]" >&2
    exit 2
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

failed=0
printf 'Initial setup — system packages and services\n'
if ! sudo "$project/scripts/system.sh"; then
    printf 'System setup failed. Continuing with user setup where possible.\n' >&2
    failed=1
fi

printf 'Initial setup — user configuration\n'
if ! "$project/scripts/user.sh"; then
    failed=1
fi
if (( failed )); then
    printf 'Initial setup is incomplete. Fix the reported errors and rerun bootstrap.\n' >&2
    exit 1
fi

printf 'Initial setup complete. Reboot for the greetd login.\n'
if [[ ${1:-} == --aur ]]; then
    "$project/scripts/finalize.sh"
else
    printf 'Run ./scripts/finalize.sh when you want the optional AUR packages.\n'
fi
