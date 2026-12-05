# krypt-env

These GNU Stow packages target the home directory. The desktop uses Hyprland's Lua configuration with UWSM, Waybar, Fuzzel, and Kitty.

## Set up a fresh Arch install

Run bootstrap from the project checkout. Use `--aur` with an existing Paru installation to include Waypaper and Zen Browser.

```bash
./bootstrap.sh --aur
chsh -s /usr/bin/zsh
```

Package lists live under `packages/`. Run `./scripts/dotfiles.sh` to apply the Stow packages without installing software. The Stow packages live under `dotfiles/`, including the default wallpaper.

If Stow reports a conflict, move the existing file to a backup and rerun the dry run. Log out and back in for the shell and startup changes. Choose the Hyprland UWSM session in your display manager, or run `uwsm start hyprland.desktop` from a TTY. The network tray expects NetworkManager to be running.

## Everyday use

- **Super+Shift+/** opens the searchable shortcut list. Right-click the Waybar launcher icon to open the same list.
- **Super+W** opens Waypaper. The default wallpaper is in `~/.local/share/wallpapers`. Subsequent wallpaper selections are saved in the user's Waypaper state.
- **Super+L** locks the screen. Hypridle requests a lock after ten idle minutes and before suspend.
- Edit `dotfiles/desktop/.config/hypr/keybinds.lua` for shortcuts and `dotfiles/desktop/.config/hypr/programs.lua` for application commands.

The `apps` package includes Thunar, Zed, and GitHub CLI preferences. GitHub login credentials, Zen profiles, PulseAudio cookies, and app-generated state live in the user's home directory.

The Arch Zsh profile uses Oh My Zsh with the Git plugin when it is installed in `~/.oh-my-zsh`. The original macOS profile is archived as `dotfiles/zsh/zshrc_reference`.

## Repair links after moving the checkout

For the move from `~/dotfiles` to `~/meta/dotfiles`, run the following from a terminal with write access to your home directory.

```bash
~/meta/scripts/dotfiles.sh
```

The script replaces dangling links to the former checkout and leaves other files and links in place. If Stow encounters a conflict, it reports the path and the script restores the old links it removed.

## Settings kept on this machine

- GitHub CLI authentication lives in `~/.config/gh/hosts.yml`. Run `gh auth login` on a fresh machine.
- Zen profiles, dconf data, and the PulseAudio compatibility cookie contain per-user data. Thunar's last view and window state live under `~/.config/xfce4`, and Pavucontrol stores its window and device visibility preferences in `pavucontrol.ini`.
- `~/.config/mimeapps.list` adds Zed to the available actions for directories. The desktop setup does not require that association.
- Oh My Zsh is installed separately. The Zsh profile also picks up Cargo and an existing Zig version manager under `${XDG_DATA_HOME:-$HOME/.local/share}/zvm`. Bash startup files belong to the fallback shell.
