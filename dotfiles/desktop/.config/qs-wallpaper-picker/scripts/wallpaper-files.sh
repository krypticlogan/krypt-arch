#!/usr/bin/env bash
set -euo pipefail

temporary=
trap 'if [[ -n $temporary ]]; then rm -f -- "$temporary"; fi' EXIT

check_image() {
    local file=$1 lowercase=${1,,}
    if [[ -f "$file" && $lowercase =~ \.(jpe?g|png|webp|gif)$ ]]; then
        return
    fi
    printf 'Choose a JPEG, PNG, WebP, or GIF image.\n' >&2
    return 1
}

case "${1:-}" in
    import)
        folder=$2
        shift 2
        for file in "$@"; do
            check_image "$file"
            magick identify -ping '-[0]' < "$file" > /dev/null
        done
        added=0
        for file in "$@"; do
            destination="$folder/${file##*/}"
            if [[ -e "$destination" || -L "$destination" ]]; then
                continue
            fi
            temporary=$(mktemp -- "$folder/.import.XXXXXXXX")
            cp -- "$file" "$temporary"
            mv -T --update=none -- "$temporary" "$destination"
            if [[ -e "$temporary" ]]; then
                rm -- "$temporary"
            else
                added=$((added + 1))
            fi
            temporary=
        done
        if (( added > 0 )); then
            "$(dirname -- "${BASH_SOURCE[0]}")/sync_thumbs.sh" "$folder" >&2
            printf 'Imported %d\n' "$added"
        else
            printf 'Already in wallpapers\n'
        fi
        ;;
    lock)
        check_image "$2"
        folder="$HOME/.local/share/krypt"
        mkdir -p -- "$folder"
        temporary=$(mktemp -- "$folder/.lockscreen.XXXXXXXX")
        if ! magick '-[0]' -auto-orient -resize '3840x2160>' -background '#17151d' \
            -alpha remove -alpha off -colorspace sRGB -strip -quality 92 "jpeg:$temporary" < "$2"; then
            printf 'Could not read the lock screen image.\n' >&2
            exit 1
        fi
        mv -T -- "$temporary" "$folder/lockscreen.jpg"
        temporary=
        printf 'Lock screen image updated\n'
        ;;
    *) exit 2 ;;
esac
