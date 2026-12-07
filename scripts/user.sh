#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run this script as the desktop user." >&2
    exit 1
fi
if (( $# )); then
    echo "Usage: $0. Run scripts/finalize.sh to install optional packages." >&2
    exit 2
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
failed=0

run_step() {
    local description=$1
    shift
    if ! "$@"; then
        printf 'Could not %s.\n' "$description" >&2
        failed=1
    fi
}

install_codex_config() {
    # Codex stores machine-specific preferences in its writable local config.
    local config="${CODEX_HOME:-$HOME/.codex}/config.toml"
    if [[ ! -e $config && ! -L $config ]]; then
        mkdir -p -- "${config%/*}" &&
            install -m 600 -- "$project/dotfiles/codex/.codex/config.toml" "$config"
    fi
}

set_login_shell() {
    local user login_entry
    user=$(id -un) && login_entry=$(getent passwd "$user") || return 1
    if [[ ${login_entry##*:} != /usr/bin/zsh ]]; then
        [[ -x /usr/bin/zsh ]] && sudo chsh -s /usr/bin/zsh "$user"
    fi
}

run_step 'link desktop configuration' "$project/scripts/dotfiles.sh"
run_step 'set up home directories' "$project/scripts/home-dirs.sh"
run_step 'seed Codex configuration' install_codex_config
if ! command -v zen-browser >/dev/null && command -v firefox >/dev/null; then
    run_step 'set Firefox as the default browser' \
        xdg-mime default firefox.desktop x-scheme-handler/http x-scheme-handler/https text/html
fi
run_step 'set media file associations' xdg-mime default mpv.desktop video/mp4 video/webm video/x-matroska
run_step 'set Zsh as the login shell' set_login_shell
exit "$failed"
