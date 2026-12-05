#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run bootstrap as the desktop user. It uses sudo for system provisioning." >&2
    exit 1
fi
if [[ $# -gt 1 || ( $# -eq 1 && $1 != --aur ) ]]; then
    echo "Usage: $0 [--aur]" >&2
    exit 2
fi
if [[ ${1:-} == --aur ]] && ! command -v paru >/dev/null; then
    echo "Paru is required with --aur." >&2
    exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
sudo "$project/scripts/system.sh"

"$project/scripts/user.sh" "$@"
