# krypt-arch project instructions

## Coverage

- Treat this checkout as the source of truth for the desktop and its fresh-install path. Keep changes to dependencies, services, launchers, palettes, and keybindings in the appropriate package lists, scripts, or Stow packages.
- Keep privileged provisioning in `scripts/system.sh` and desktop-user provisioning in `scripts/user.sh`. Make provisioning repeatable. Use package manifests for dependencies and preserve existing application data unless the task explicitly requires a change.
- Edit managed user configuration in `dotfiles/`. Use `themes/` for reusable theme assets that applications require as regular files. Keep credentials, trust decisions, caches, generated files, and hardware-specific state outside the staged baseline.
- Validate changes with the relevant checks. Use `bash -n` for changed shell scripts, a Stow dry run against the live home plus a clean temporary home for layout changes, Hyprland's config verifier for Lua configuration, and `git diff --check` before staging. Report anything that requires hardware, a graphical session, or a privileged install to verify.

## Language

- Write documentation for a fresh supported Arch install. Use `$HOME`, standard XDG locations, and the checkout root. Describe machine-specific behavior only when the setup detects it or the user needs to supply a choice.
- Keep instructions concise and focused on supported commands, defaults, and observable behavior. Omit migration history, local usernames, absolute checkout paths, and setup commentary.
- Keep changes scoped. Record what changed and what was verified, and distinguish a staged baseline from a commit, tag, or push.
