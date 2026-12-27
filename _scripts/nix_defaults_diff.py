#!/usr/bin/env python3
"""Shows which macOS settings activating a nix-darwin system would change.

nix-darwin applies `system.defaults` (and CustomUserPreferences) as a run of
`defaults write <domain> <key> '<plist>'` lines in the system's `activate`
script. This reads those lines out of a built system, reads the same keys on
this Mac, and prints the ones whose value would change.

It compares against the live values rather than the previous generation, so a
setting changed by hand in System Settings since the last switch shows up too.

Blind spots, by construction:
  - Settings applied any other way (activation scripts such as the
    input-source shortcuts in macos-defaults.nix, the hostname, the time zone)
    are not `defaults write` lines and are not shown.
  - A setting removed from the config is not shown: nix-darwin never resets it,
    so the switch does not change it either.

Usage: nix_defaults_diff.py <darwin-system-path>
"""

import getpass
import plistlib
import re
import shlex
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote

# `... sudo --user=NAME -- defaults write [-currentHost] DOMAIN KEY '<?xml ... </plist>'`
WRITE = re.compile(
    r"sudo --user=(?P<user>\S+) -- defaults write (?P<args>.*?</plist>\s*')",
    re.DOTALL,
)

# Dock tiles carry per-machine bookkeeping (GUIDs, mod dates); compare paths.
TILE_KEYS = {
    ("com.apple.dock", "persistent-apps"),
    ("com.apple.dock", "persistent-others"),
}

MISSING = object()


def parse_writes(activate: str):
    for m in WRITE.finditer(activate):
        args = shlex.split(m["args"])
        current_host = args[0] == "-currentHost"
        if current_host:
            args = args[1:]
        domain, key, xml = args
        value = plistlib.loads(xml.encode())
        yield m["user"], current_host, domain, key, value


_live_cache: dict = {}


def live_domain(domain: str, current_host: bool) -> dict:
    cache_key = (domain, current_host)
    if cache_key not in _live_cache:
        cmd = ["defaults"]
        if current_host:
            cmd.append("-currentHost")
        cmd += ["export", "NSGlobalDomain" if domain == "-g" else domain, "-"]
        out = subprocess.run(cmd, capture_output=True, check=False).stdout
        try:
            _live_cache[cache_key] = plistlib.loads(out) if out else {}
        except plistlib.InvalidFileException:
            _live_cache[cache_key] = {}
    return _live_cache[cache_key]


def tile_paths(tiles) -> list[str]:
    paths = []
    for tile in tiles or []:
        url = (
            tile.get("tile-data", {})
            .get("file-data", {})
            .get("_CFURLString", "")
        )
        path = unquote(url.removeprefix("file://")).rstrip("/")
        # Safari is served from a cryptex; /Applications/Safari.app is the
        # same app, so don't report the two spellings as a change.
        path = path.removeprefix("/System/Volumes/Preboot/Cryptexes/App/System")
        if tile.get("tile-type") == "spacer-tile":
            path = "(spacer)"
        paths.append(path or "(unknown)")
    return paths


def show(value) -> str:
    if value is MISSING:
        return "(unset)"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    if isinstance(value, (list, dict)):
        text = repr(value)
        return (
            text
            if len(text) <= 60
            else f"<{type(value).__name__} of {len(value)}>"
        )
    return repr(value) if isinstance(value, str) else str(value)


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__.strip().splitlines()[-1], file=sys.stderr)
        return 2
    activate = Path(sys.argv[1], "activate").read_text()
    me = getpass.getuser()

    changes: dict[str, list[str]] = {}
    other_users: set[str] = set()
    for user, current_host, domain, key, new in parse_writes(activate):
        if user != me:
            # Reading another account's preferences needs sudo; say so instead.
            other_users.add(user)
            continue
        old = live_domain(domain, current_host).get(key, MISSING)
        label = "NSGlobalDomain" if domain == "-g" else domain

        if (domain, key) in TILE_KEYS:
            old_paths = tile_paths(None if old is MISSING else old)
            new_paths = tile_paths(new)
            if old_paths == new_paths:
                continue
            lines = [f"{key}:"]
            lines += [f"  - {p}" for p in old_paths if p not in new_paths]
            lines += [f"  + {p}" for p in new_paths if p not in old_paths]
            kept_old = [p for p in old_paths if p in new_paths]
            kept_new = [p for p in new_paths if p in old_paths]
            if kept_old != kept_new:
                lines.append("  (order changes)")
            changes.setdefault(label, []).append("\n      ".join(lines))
            continue

        # == on purpose: true over a stored 1, or 65 over 65.0, changes nothing
        # that reads the setting.
        if old is not MISSING and old == new:
            continue
        changes.setdefault(label, []).append(
            f"{key}: {show(old)} → {show(new)}"
        )

    if not changes:
        print("No macOS settings change.")
    else:
        count = sum(len(v) for v in changes.values())
        print(f"macOS settings that change ({count}):")
        for domain in sorted(changes, key=str.lower):
            print(f"  {domain}")
            for line in changes[domain]:
                print(f"    {line}")
    if other_users:
        print(
            f"(not checked: settings for {', '.join(sorted(other_users))}; run as that user)"
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
