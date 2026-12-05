# krypt-arch

These GNU Stow packages target the home directory. The desktop uses Hyprland's Lua configuration with UWSM, Waybar, Fuzzel, and Kitty.

## Set up a fresh Arch install

Run bootstrap from the project checkout. Use `--aur` with an existing Paru installation to include Waypaper and Zen Browser.

```bash
./bootstrap.sh --aur
chsh -s /usr/bin/zsh
```

Package lists live under `packages/`. Run `./scripts/dotfiles.sh` to apply the Stow packages without installing software. The Stow packages live under `dotfiles/`, including the default wallpaper.

Log out and back in to start a Zsh login session. Choose the Hyprland UWSM session in your display manager, or run `uwsm start hyprland.desktop` from a TTY. The network tray expects NetworkManager to be running.

## Everyday use

- **Super+Shift+/** opens the searchable shortcut list. Right-click the Waybar launcher icon to open the same list.
- **Super+W** opens Waypaper. The default wallpaper is in `~/.local/share/wallpapers`. Subsequent wallpaper selections are saved in the user's Waypaper state.
- **Super+L** locks the screen. Hypridle requests a lock after ten idle minutes and before suspend.
- Edit `dotfiles/desktop/.config/hypr/keybinds.lua` for shortcuts and `dotfiles/desktop/.config/hypr/programs.lua` for application commands.
