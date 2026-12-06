#!/usr/bin/env python3
import configparser
import os
import re
import subprocess
from pathlib import Path
from tempfile import NamedTemporaryFile, TemporaryDirectory


def default_profiles(registry):
    if not registry.is_file():
        # Let the installed Zen build register its own release profile.
        with TemporaryDirectory(prefix="krypt-zen-") as directory:
            subprocess.run(
                ["zen-browser", "--headless", "--no-remote", "--screenshot",
                 str(Path(directory) / "first-run.png"), "about:blank"],
                check=True,
                timeout=30,
            )

    profiles = configparser.ConfigParser(interpolation=None)
    with registry.open() as file:
        profiles.read_file(file)
    defaults = {profiles[section].get("Default") for section in profiles if section.startswith("Install")}
    profiles_by_path = [profiles[section] for section in profiles if section.startswith("Profile")]
    selected = [profile for profile in profiles_by_path if profile.get("Path") in defaults]
    if not selected:
        selected = [profile for profile in profiles_by_path if profile.get("Default") == "1"]
    if not selected and len(profiles_by_path) == 1:
        selected = profiles_by_path
    if not selected:
        raise SystemExit("Couldn't identify the default Zen profile.")

    return {registry.parent / Path(profile["Path"]) for profile in selected}


def apply_preferences(path, preferences):
    path = path.resolve()
    previous = path.read_bytes() if path.is_file() else b""
    original = re.sub(
        rb"(?ms)^// BEGIN Krypt Zen transparency\r?\n.*?^// END Krypt Zen transparency(?:\r?\n|$)",
        b"",
        previous,
    )
    separator = b"\n" if original and not original.endswith(b"\n") else b""
    updated = original + separator + b"// BEGIN Krypt Zen transparency\n" + preferences + b"\n// END Krypt Zen transparency\n"
    if updated == previous:
        return

    with NamedTemporaryFile(dir=path.parent, delete=False) as temp:
        temporary_path = Path(temp.name)
        try:
            temp.write(updated)
            temp.close()
            temporary_path.replace(path)
        finally:
            temporary_path.unlink(missing_ok=True)


if __name__ == "__main__":
    project = Path(__file__).resolve().parent.parent
    preferences = (project / "themes/zen/transparency.js").read_bytes().rstrip()
    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    for profile_dir in default_profiles(config / "zen/profiles.ini"):
        apply_preferences(profile_dir / "user.js", preferences)
