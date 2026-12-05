#!/usr/bin/env bash
set -euo pipefail

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
"$project/scripts/packages.sh" "$@"
"$project/scripts/dotfiles.sh"
