#!/usr/bin/env bash
set -euo pipefail

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

confirm() {
    local expected=$1 answer
    printf 'Type %s to continue, or press Enter to cancel: ' "$expected" >&2
    IFS= read -r answer </dev/tty && [[ $answer == "$expected" ]]
}

partition_at() {
    local mount=$1 expected_fs=$2 details source fs fsroot options id
    [[ $(realpath -e -- "$mount") == "$mount" ]] || fail "Use a real directory for $mount."
    details=$(findmnt -nr --mountpoint "$mount" -o SOURCE,FSTYPE,FSROOT,VFS-OPTIONS,ID) ||
        fail "Mount a prepared $expected_fs partition at $mount."
    read -r source fs fsroot options id <<< "$details"
    if [[ $details == *$'\n'* || $source != /dev/* || $fs != "$expected_fs" || $fsroot != / || ,$options, != *,rw,* ]] ||
        [[ $(lsblk -dnro TYPE -- "$source") != part ]]; then
        fail "$mount must be a single writable $expected_fs partition mounted at its filesystem root."
    fi
    printf '%s %s\n' "$source" "$id"
}

check_preserve_mounts() {
    local target=$1 root_mount esp_mount esp targets part_type contents
    root_mount=$(partition_at "$target" ext4) || return
    esp_mount=$(partition_at "$target/boot" vfat) || return
    targets=$(findmnt -nr --submounts --mountpoint "$target" -o TARGET) ||
        fail "Could not inspect the mounts under $target."
    [[ $targets == "$target"$'\n'"$target/boot" ]] ||
        fail "Mount only the new root and EFI partitions under $target."

    esp=${esp_mount% *}
    part_type=$(lsblk -dnro PARTTYPE -- "$esp") || fail "Could not inspect the EFI partition."
    [[ ${root_mount% *} != "$esp" && ${part_type,,} == c12a7328-f81f-11d2-ba4b-00a0c93ec93b ]] ||
        fail "Use a separate GPT EFI system partition at $target/boot."
    contents=$(find "$target" -mindepth 1 -maxdepth 1 ! -name lost+found ! -name boot -print -quit) ||
        fail "Could not inspect the Arch root partition."
    [[ -z $contents ]] ||
        fail "The Arch root partition must be empty."
    contents=$(find "$target/boot" -mindepth 1 -maxdepth 1 -print -quit) ||
        fail "Could not inspect the Arch EFI partition."
    [[ -z $contents ]] ||
        fail "The Arch EFI partition must be empty. Keep the old system's EFI partition separate."

    printf '%s\n%s\n' "$root_mount" "$esp_mount"
}

check_preserve_config() {
    python3 - "$1" "$2" <<'PY'
import json
import sys
from pathlib import Path

try:
    config = json.loads(Path(sys.argv[1]).read_text())
    if config["disk_config"] != {"config_type": "pre_mounted_config", "mountpoint": sys.argv[2]}:
        raise ValueError("Keep the pre-mounted disk layout selected.")
    if config["bootloader_config"]["bootloader"] != "Systemd-boot":
        raise ValueError("Keep systemd-boot selected.")
    if config.get("custom_commands"):
        raise ValueError("Remove custom commands from the preserved install plan.")
except (OSError, ValueError, KeyError, TypeError) as error:
    sys.exit(f"Installation plan rejected. {error}")
PY
}

install_preserving_old_os() (
    local target=/mnt/archinstall project mounts current work config creds root esp
    [[ -d /sys/firmware/efi/efivars ]] || fail "Boot the Arch ISO in UEFI mode for this option."
    mounts=$(check_preserve_mounts "$target")
    read -r root _ <<< "$mounts"
    read -r esp _ <<< "${mounts#*$'\n'}"
    project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
    work=$(mktemp -d /run/krypt-install.XXXXXXXX)
    config="$work/user_configuration.json"
    creds="$work/user_credentials.json"
    trap 'find "$work" -depth -delete' EXIT

    printf 'Arch root %s\nArch EFI  %s\n' "$root" "$esp"
    printf "\nConfigure a sudo user in Archinstall. Keep the pre-mounted layout and systemd-boot.\n"
    printf 'Once the settings are ready, choose Save configuration → Save all and save to %s.\n' "$work"
    printf 'Then choose Install to exit the dry run.\n'
    archinstall --dry-run --config "$project/system/archinstall/keep-old-os.json"

    [[ -f $config && -f $creds ]] || fail "Save the Archinstall configuration and credentials before installing."
    check_preserve_config "$config" "$target"
    printf '\nInstallation will write to %s and %s and may change UEFI boot order.\n' "$root" "$esp"
    printf 'Double-check the devices. Selecting the wrong partitions can destroy data.\n'
    confirm INSTALL || exit 0
    current=$(check_preserve_mounts "$target")
    [[ $current == "$mounts" ]] || fail "The target mounts changed. Start again and review the destinations."
    archinstall --silent --config "$config" --creds "$creds"
)

main() {
    local mode=${1:-}
    if [[ $mode == --help || $mode == -h ]]; then
        printf 'Usage: %s [--keep-old-os | --guided]\n' "$0"
        printf 'Run as root from the official Arch ISO. Installation can destroy data.\n'
        return
    fi
    [[ $# -le 1 && ( -z $mode || $mode == --keep-old-os || $mode == --guided ) ]] ||
        fail "Use --help to see the available options."
    (( EUID == 0 )) && [[ -d /run/archiso ]] || fail "Run as root from the official Arch live ISO."
    command -v archinstall >/dev/null || fail "Archinstall is unavailable on this live medium."

    printf 'WARNING: Installing an OS can permanently destroy data or change how the computer boots.\n'
    printf 'Back up important files and verify the target devices.\n\n'
    lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
    if [[ -z $mode ]]; then
        printf '\n1) Keep the existing OS (prepared Arch root and EFI partitions)\n2) Guided installation (may erase selected disks)\n'
        printf 'Choose 1 or 2, or press Enter to cancel: '
        IFS= read -r mode </dev/tty || return 0
    fi
    case "$mode" in
        1|--keep-old-os) install_preserving_old_os ;;
        2|--guided)
            printf 'A guided layout can erase every partition on the selected disk.\n'
            confirm GUIDED || return 0
            archinstall
            ;;
        *) printf 'Installation cancelled.\n' ;;
    esac
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    main "$@"
fi
