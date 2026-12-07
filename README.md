# krypt-arch

An Arch Linux desktop with Hyprland, UWSM, Waybar, Fuzzel, Kitty, Zed, and Zen Browser. GNU Stow links the user configuration from this checkout.

## Install Arch from the live TTY

Boot the official Arch ISO, connect to the network, and open this checkout in the live shell. Run `./scripts/install-arch.sh` as root. The installer lists the disks and offers a guided installation or the option to keep an existing OS. **Installing can permanently destroy data. Back up important files and check the target devices before confirming.**

To keep the old OS, use UEFI mode and prepare two new partitions in free space or on a separate disk. Use an empty ext4 root partition and an empty FAT32 EFI system partition. Keep the old OS partitions and its EFI partition intact. Replace the device names below with the new partitions you prepared.

```bash
mount --mkdir /dev/ARCH_ROOT /mnt/archinstall
mount --mkdir /dev/ARCH_EFI /mnt/archinstall/boot
./scripts/install-arch.sh --keep-old-os
```

In Archinstall, set up a sudo user and keep the pre-mounted layout and systemd-boot. Choose **Save configuration → Save all** and use the temporary directory printed by the script. Choose **Install** to finish the dry run. The script validates the saved plan, prints the destinations, and asks you to type `INSTALL` before writing. Once installed, use the firmware boot menu to choose between Arch and the old OS.

### Intel Mac with Apple T2

From the [T2 Arch ISO](https://github.com/t2linux/archiso-t2/releases/latest), connect to the network and run this from the checkout as root:

```bash
./scripts/install-arch.sh -t2
```

This opens the ISO's `t2archinstall` after confirmation. To keep macOS, prepare space in macOS Disk Utility, then use **Prepare Partitions** for the empty placeholder or **Mount Existing** for prepared Linux partitions. Select only the intended Linux targets, create a sudo user, and leave the desktop for bootstrap. The installer sets up the T2 kernel and bootloader. If the live image lacks `t2archinstall`, follow the [T2 Arch installation guide](https://wiki.t2linux.org/distributions/arch/installation/).

Use wired networking or USB tethering if Wi-Fi is unavailable. Supported Broadcom adapters need model-specific firmware from macOS. See the [T2 Wi-Fi and Bluetooth guide](https://wiki.t2linux.org/guides/wifi-bluetooth/) if firmware is missing. After reboot, confirm that the installed system is running the T2 kernel before setting up the desktop.

## Initial desktop setup

Start from a bootable x86-64 Arch installation with internet access, a non-root user with sudo access, and graphics support for your hardware.

```bash
sudo pacman -Syu --needed git
git clone https://github.com/krypticlogan/krypt-arch.git
cd krypt-arch
./bootstrap.sh
```

Bootstrap installs official Arch packages, configures greetd and its GNOME Keyring PAM hooks, enables services, links the desktop files, and sets Zsh as the login shell. Firefox is available immediately. When `Super+B` launches a new browser window, it prefers Zen if installed. The official development packages include GitHub CLI, Cargo, Node.js and npm, Codex, Fastfetch, Neovim, ripgrep, and the HyprExpo build tools. Reboot and sign in through Tuigreet. The Login keyring unlocks when its password matches your sign-in password.

On a fresh home, bootstrap creates `~/desktop`, `~/documents`, `~/downloads`, `~/pictures`, and `~/.local/bin`. Zen uses the system download directory, `~/downloads`, unless the browser has a custom folder selected. Ani-cli downloads to `~/downloads/Anime`.

On Realtek RTL8723DE adapters, NetworkManager defaults to Wi-Fi power saving off to help the connection recover after sleep. Explicit connection settings can override this default.

Bootstrap enables Tailscale. After rebooting, run `sudo tailscale up` and follow the sign-in link to join your tailnet.

Package selection is defined in `packages/`. Run `./bootstrap.sh` again to retry initial setup, or `./scripts/dotfiles.sh` to apply just the Stow packages. Stow reports conflicts and continues linking the other packages.

## Optional finalization

Run this as the desktop user whenever you want the AUR packages:

```bash
./scripts/finalize.sh
```

This installs Zen Browser, Spotifast, mpvpaper, Ani-cli, and ZVM, then applies the available apps' preferences. Pass package names to install a subset, such as `./scripts/finalize.sh zvm-bin zen-browser-bin`. Each package is attempted independently. Rerun finalization to retry failures. Packages already installed are skipped. Run `./bootstrap.sh --aur` to do both phases in one invocation. Use `zvm install <version>` to select the Zig toolchain for your project.

To enable the optional workspace overview, run `~/.config/hypr/scripts/hyprexpo.sh` after signing in to Hyprland. It builds against the running Hyprland version and may ask for your sudo password.

## Displays and workspaces

- **Super+Shift+D** opens display settings. Saved monitor layouts apply to the current machine.
- **Super+Ctrl+arrow** focuses a display. Add **Shift** to move the focused window there. **Super+Ctrl+D** picks a saved display profile, or opens display settings if you have none.
- **Super+Tab** opens HyprExpo after its optional setup.
- Drag window borders to resize, or use **Super+right-drag**. **Super+V** toggles floating mode.
- **Super+H** hides the focused window. **Super+Shift+H** shows hidden windows. Focus one and use **Super+Shift+1–0** to move it to a numbered workspace.
- New Kitty, Zed, and browser windows start on workspaces **1**, **2**, and **3**, respectively.

## Everyday use

- **Super+Shift+/** opens keyboard shortcuts. Right-clicking the Waybar launcher opens the same list.
- **Super+W** opens [QS Wallpaper Picker](https://github.com/magetsu002/qs-wallpaper-picker). Click **Import** to copy images into `~/.local/share/wallpapers`, or click an image to set your desktop wallpaper. The last desktop selection is restored on sign-in. Video wallpapers require the optional mpvpaper package. The bundled picker is based on upstream revision `64692fa`.
- **Super+Alt+W** toggles Waybar to give the wallpaper the full desktop.
- Click the Waybar clock to open the calendar. Hover over storage usage to see mounted drives.
- **Super+N** opens notifications. Right-click the Waybar notification icon to toggle Do Not Disturb.
- Open Waybar’s extras drawer and click the VPN icon for Tailscale status, connection controls, and your Tailscale IP.
- Zen uses a translucent browser interface with normal webpage backgrounds. Quit and reopen Zen after applying the preference. To restore the stock appearance, remove the Krypt Zen transparency block from the profile's `user.js` and reset `zen.widget.linux.transparency` in `about:config`.

## Media and power

- **Super+Shift+M** opens mpv. MP4, WebM, and Matroska files use mpv by default on fresh installs. mpv remembers playback position when you quit.
- **Super+Shift+A** opens Ani-cli with dubbed audio by default. For a subtitled session, run `ANI_CLI_MODE=sub ani-cli`. Video and the Ani-cli terminal open on workspace **4**.
- **Super+Shift+T**, or clicking CPU or memory in Waybar, opens btop fullscreen on workspace **9**. The shortcut returns to the existing btop window if it is open.
- Middle-click Waybar’s volume indicator to open audio profiles for speakers and HDMI.
- The hardware volume, microphone mute, and built-in display brightness keys show a brief level indicator through SwayNC.
- **Super+L** locks the session. Hypridle also locks after ten idle minutes and before suspend, and powers off the displays after fifteen idle minutes. Input wakes the displays. The power menu handles suspend and shutdown.
- The lock screen starts with the bundled Violet Hour wallpaper. In the wallpaper picker, right-click a local image and select **Use for Lock Screen**. It appears the next time you lock. GTK file managers and dialogs use the same plum palette as the bar and calendar.

## Preview desktop changes

From a terminal in Hyprland, run this from the checkout:

```bash
./scripts/preview.sh
```

Stow links point into the checkout, so a branch switch changes the files behind existing links. The preview command validates Hyprland, applies any new links, and reloads Hyprland, Waybar, SwayNC, and Kitty. Reopen GTK apps, the launcher, and the wallpaper picker to see their changes. The lock screen reads its settings the next time you lock. Sign out and back in to apply services and programs configured to start at login.

## Greeter previews and rollback

Tuigreet uses a static terminal palette. Preview its built-in background in a spare terminal before editing `system/greetd/config.toml`.

```bash
tuigreet --mock --background doom --background-fps 12 --doom-colors '#17151d,#24202c,#50435f'
```

A new animated renderer requires a [Tuigreet source change](https://github.com/tuigreet/tuigreet), a rebuild, and a test on a spare TTY. Install a tested greeter configuration without reinstalling packages:

```bash
sudo install --backup=numbered -m 644 system/greetd/config.toml /etc/greetd/config.toml
```

To switch back, unlink the current Stow packages while their files are still present, save pending changes, and switch to a known-good branch. For example, if the baseline is on `master`:

```bash
stow --delete --dir=dotfiles --target="$HOME" desktop apps wallpapers zsh codex
git stash push --include-untracked -m "Desktop rollback"
git switch master
./scripts/dotfiles.sh
```

Log out and back in after changing the idle or startup configuration. System provisioning creates numbered backups when it replaces greetd or PAM files. Restore the matching backup from a TTY and reboot if a greeter change needs to be undone.

If you installed the media tools locally in a `krypt-media` data directory, remove its wrappers from `~/.local/bin` and its `mpv.desktop` entry from the local applications directory before removing that data directory. Change video file associations in Thunar if you want to restore a different default player.
