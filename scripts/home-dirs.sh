#!/usr/bin/env bash
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p -- "$HOME"/{downloads,.local/bin} "$config_dir"

user_dirs=$(realpath -m -- "$config_dir/user-dirs.dirs")
temp=$(mktemp -- "$(dirname -- "$user_dirs")/.user-dirs.XXXXXXXX")
trap 'rm -- "$temp"' EXIT

if [[ -f "$user_dirs" ]]; then
    sed -E '/^[[:space:]]*XDG_DOWNLOAD_DIR[[:space:]]*=/d' "$user_dirs" > "$temp"
    chmod --reference="$user_dirs" "$temp"
else
    mkdir -p -- "$HOME"/{desktop,documents,pictures}
    cat > "$temp" <<'EOF'
XDG_DESKTOP_DIR="$HOME/desktop"
XDG_DOCUMENTS_DIR="$HOME/documents"
XDG_PICTURES_DIR="$HOME/pictures"
XDG_MUSIC_DIR="$HOME"
XDG_VIDEOS_DIR="$HOME"
XDG_PUBLICSHARE_DIR="$HOME"
XDG_TEMPLATES_DIR="$HOME"
EOF
fi
printf '%s\n' 'XDG_DOWNLOAD_DIR="$HOME/downloads"' >> "$temp"

if ! cmp -s -- "$temp" "$user_dirs"; then
    mv -T -- "$temp" "$user_dirs"
    trap - EXIT
fi
