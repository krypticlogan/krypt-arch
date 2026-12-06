local programs = require("programs")
local mainMod = "SUPER"
local dsp = hl.dsp

-- Show bindings
hl.bind(
    "SUPER + SHIFT + slash",
    hl.dsp.exec_cmd("~/.config/hypr/scripts/keybinds.sh"),
    { description = "Show keyboard shortcuts" }
)

-- Helpers
local function bind(key, dispatcher, description, options)
    options = options or {}
    options.description = description
    hl.bind(mainMod .. " + " .. key, dispatcher, options)
end

local function exec(key, command, description)
    bind(key, dsp.exec_cmd(command), description)
end

-- Wallpapers
exec("W", "~/.config/hypr/scripts/wallpaper-picker.sh", "Select wallpaper")
-- ============================================================
-- Applications
-- ============================================================

exec("SPACE", programs.launcher, "Open app launcher")
exec("B", programs.browser, "Open browser")
exec("T", programs.terminal, "Open terminal")
exec("E", programs.file_manager, "Open file manager")
exec("Z", programs.editor, "Open editor")
exec("SHIFT + D", "nwg-displays", "Arrange displays")

-- ============================================================
-- Window management
-- ============================================================

bind("Q", dsp.window.close(), "Close active window")
bind("H", dsp.window.move({ workspace = "special:minimized", follow = false }), "Minimize active window")
bind("SHIFT + H", dsp.workspace.toggle_special("minimized"), "Show or hide minimized windows")
bind("F", dsp.window.fullscreen(), "Toggle fullscreen")
bind("V", dsp.window.float({ action = "toggle" }), "Toggle floating")
bind("P", dsp.window.pseudo(), "Toggle pseudo-tiling")
bind("J", dsp.layout("togglesplit"), "Toggle Dwindle split direction") -- Dwindle only

-- Directional focus and movement
local directions = {
    "left",
    "right",
    "up",
    "down",
}

for _, direction in ipairs(directions) do
    bind(direction, dsp.focus({
        direction = direction,
    }), "Focus window " .. direction)

    bind("SHIFT + " .. direction, dsp.window.move({
        direction = direction,
    }), "Move active window " .. direction)
end

-- ============================================================
-- Workspaces
-- ============================================================

bind("TAB", function()
    local ok = pcall(function()
        hl.plugin.hyprexpo.expo("toggle")
    end)
    if not ok then
        hl.exec_cmd("notify-send 'Workspace overview' 'HyprExpo is not loaded'")
    end
end, "Toggle workspace overview")

for i = 1, 10 do
    local key = tostring(i % 10)

    bind(key, dsp.focus({
        workspace = i,
    }), "Switch to workspace " .. i)

    bind("SHIFT + " .. key, dsp.window.move({
        workspace = i,
    }), "Move active window to workspace " .. i)
end

-- Scratchpad
bind("S", dsp.workspace.toggle_special("magic"), "Toggle scratchpad")

bind("CTRL + S", dsp.window.move({
    workspace = "special:magic",
}), "Move active window to scratchpad")

-- Scroll through existing workspaces
bind("mouse_down", dsp.focus({ workspace = "e+1" }), "Switch to next occupied workspace")
bind("mouse_up", dsp.focus({ workspace = "e-1" }), "Switch to previous occupied workspace")

-- ============================================================
-- Mouse controls
-- ============================================================

bind("mouse:272", dsp.window.drag(), "Drag window", { mouse = true })
bind("mouse:273", dsp.window.resize(), "Resize window", { mouse = true })

-- ============================================================
-- Session management
-- ============================================================

exec("SHIFT + Q", "uwsm stop", "Log out of UWSM session")

-- Preserve original Hyprland shutdown binding
exec("M", [[
    command -v hyprshutdown >/dev/null 2>&1 &&
    hyprshutdown ||
    hyprctl dispatch 'hl.dsp.exit()'
]], "Exit Hyprland")

exec("L", "hyprlock", "Lock screen")
exec("N", "swaync-client -t", "Toggle notification panel")

-- ============================================================
-- Audio controls
-- ============================================================

hl.bind(
    "XF86AudioRaiseVolume",
    dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true, description = "Raise volume" }
)

hl.bind(
    "XF86AudioLowerVolume",
    dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true, description = "Lower volume" }
)

hl.bind(
    "XF86AudioMute",
    dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, description = "Toggle speaker mute" }
)

hl.bind(
    "XF86AudioMicMute",
    dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, description = "Toggle microphone mute" }
)

-- ============================================================
-- Brightness controls
-- ============================================================

hl.bind(
    "XF86MonBrightnessUp",
    dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),
    { locked = true, repeating = true, description = "Raise brightness" }
)

hl.bind(
    "XF86MonBrightnessDown",
    dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),
    { locked = true, repeating = true, description = "Lower brightness" }
)

-- ============================================================
-- Media playback
-- ============================================================

local media_keys = {
    XF86AudioNext = { "playerctl next", "Next track" },
    XF86AudioPrev = { "playerctl previous", "Previous track" },
    XF86AudioPlay = { "playerctl play-pause", "Toggle playback" },
    XF86AudioPause = { "playerctl play-pause", "Toggle playback" },
}

for key, media in pairs(media_keys) do
    hl.bind(key, dsp.exec_cmd(media[1]), { locked = true, description = media[2] })
end

-- ============================================================
-- Clipboard
-- ============================================================

exec(
    "SHIFT + V",
    "cliphist list | fuzzel --dmenu | cliphist decode | wl-copy",
    "Choose an item from clipboard history"
)

-- ============================================================
-- Screenshots
-- ============================================================

hl.bind("PRINT", dsp.exec_cmd("grim - | wl-copy"), { description = "Copy full screenshot" })

exec("SHIFT + S", [[area=$(slurp) && grim -g "$area" - | wl-copy]], "Copy selected area screenshot")
