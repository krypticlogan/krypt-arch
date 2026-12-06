# krypt-arch

An Arch Linux desktop with Hyprland, UWSM, Waybar, Fuzzel, Kitty, Zed, and Zen Browser. GNU Stow links the user configuration from this checkout.

## Fresh install

Start from a bootable x86-64 Arch installation with internet access, a non-root user with sudo access, and graphics support for your hardware.

```bash
sudo pacman -Syu --needed git
git clone https://github.com/krypticlogan/krypt-arch.git
cd krypt-arch
./bootstrap.sh
```

Bootstrap installs official packages and builds Zen Browser, Spotifast, and mpvpaper from the AUR as your user. It installs greetd and its GNOME Keyring PAM hooks, enables the system services, links the desktop files, and sets Zsh and Zen as the login shell and browser defaults. Reboot and sign in through Tuigreet. The Login keyring unlocks when its password matches your sign-in password.

Package selection is defined in `packages/` and follows Arch's current repositories. Run `./scripts/dotfiles.sh` to apply only the Stow packages.

## Displays and workspaces

- **Super+Shift+D** opens display settings. Saved monitor layouts apply to the current machine.
- **Super+Tab** opens HyprExpo. On first login, a terminal prepares the plugin for the running Hyprland version and may ask for your sudo password. If the build fails, run `~/.config/hypr/scripts/hyprexpo.sh` from a terminal in Hyprland to retry.
- Drag window borders to resize, or use **Super+right-drag**. **Super+V** toggles floating mode.
- **Super+H** hides the focused window. **Super+Shift+H** shows hidden windows. Focus one and use **Super+Shift+1–0** to move it to a numbered workspace.
- New Kitty, Zed, and Zen windows start on workspaces **1**, **2**, and **3**, respectively.

## Everyday use

- **Super+Shift+/** opens keyboard shortcuts. Right-clicking the Waybar launcher opens the same list.
- **Super+W** opens [QS Wallpaper Picker](https://github.com/magetsu002/qs-wallpaper-picker). Put wallpapers in `~/.local/share/wallpapers`. The last selection is restored on sign-in. The bundled picker is based on upstream revision `64692fa`.
- Click the Waybar clock to open the calendar. Hover over storage usage to see mounted drives.
- **Super+N** opens notifications. Right-click the Waybar notification icon to toggle Do Not Disturb.
- **Super+L** locks the screen. Hypridle requests a lock after ten idle minutes and before suspend.
