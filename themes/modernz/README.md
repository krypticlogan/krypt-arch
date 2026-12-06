# ModernZ for mpv

The Stow desktop package installs [ModernZ v0.3.3](https://github.com/Samillion/ModernZ/releases/tag/v0.3.3) with compact controls and the Krypt palette. The Lua script and icon font are the unmodified release assets. Their licenses are included here.

After applying Stow, open a new mpv window and move the pointer near the bottom during playback. Edit `~/.config/mpv/script-opts/modernz.conf` to adjust the palette and controls.

To use mpv’s built-in controls for one session, run `mpv --load-scripts=no --osc=yes VIDEO`. To restore them permanently, remove the ModernZ controller and subtitle-position settings from `mpv.conf`, then remove the ModernZ script, icon font, and options from the Stow package.
