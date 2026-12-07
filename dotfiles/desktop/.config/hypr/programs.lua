return {
    terminal = "kitty",
    browser = [[if command -v zen-browser >/dev/null; then exec zen-browser; else exec firefox; fi]],
    browser_classes = { zen = true, ["zen-browser"] = true, firefox = true, ["org.mozilla.firefox"] = true },
    file_manager = "thunar",
    launcher = "fuzzel",
    editor = "zeditor",
}
