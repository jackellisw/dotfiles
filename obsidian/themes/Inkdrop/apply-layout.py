#!/usr/bin/env python3
"""Add the Inkdrop note-list column to an Obsidian vault's saved layout.

Obsidian reads .obsidian/workspace.json only at startup and rewrites it while it
runs, so this must run while Obsidian is closed. It opens Notes.base as a second
tab group in the left sidebar, which the Inkdrop theme lays out as the note list.
Running it again changes nothing.

    apply-layout.py <vault>          patch now; refuses while Obsidian is open
    apply-layout.py <vault> --wait   wait for Obsidian to quit, then patch
"""
import json
import os
import secrets
import shutil
import subprocess
import sys
import time
from pathlib import Path

BASE_FILE = "Notes.base"
MIN_WIDTH = 513  # 200px notebooks + 313px note list, as in Inkdrop
WAIT_LIMIT_SECONDS = 12 * 60 * 60


def obsidian_is_running() -> bool:
    if sys.platform == "darwin":
        return subprocess.run(["pgrep", "-x", "Obsidian"], capture_output=True).returncode == 0
    # Chromium keeps <profile>/SingletonLock -> "<host>-<pid>" while the app runs.
    config_home = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config"))
    lock = config_home / "obsidian" / "SingletonLock"
    try:
        pid = int(os.readlink(lock).rsplit("-", 1)[1])
    except (OSError, ValueError, IndexError):
        return False
    return Path(f"/proc/{pid}").exists()


def leaves(node: dict):
    if node.get("type") == "leaf":
        yield node
    for child in node.get("children", []):
        yield from leaves(child)


def patch(vault: Path) -> str:
    workspace_path = vault / ".obsidian" / "workspace.json"
    workspace = json.loads(workspace_path.read_text())
    left = workspace["left"]

    has_note_list = any(
        leaf.get("state", {}).get("type") == "bases"
        and leaf["state"].get("state", {}).get("file") == BASE_FILE
        for leaf in leaves(left)
    )
    wide_enough = left.get("width", 0) >= MIN_WIDTH
    if has_note_list and wide_enough and not left.get("collapsed"):
        return "layout already has the note list; nothing to do"

    if not has_note_list:
        left["children"].append(
            {
                "id": secrets.token_hex(8),
                "type": "tabs",
                "children": [
                    {
                        "id": secrets.token_hex(8),
                        "type": "leaf",
                        "state": {
                            "type": "bases",
                            "state": {"file": BASE_FILE, "viewName": "Notebook"},
                            "icon": "lucide-list",
                            "title": "Notes",
                        },
                    }
                ],
            }
        )
    left["width"] = max(left.get("width", 0), MIN_WIDTH)
    left.pop("collapsed", None)

    backup = workspace_path.with_name("workspace.pre-inkdrop.json")
    if not backup.exists():
        shutil.copy2(workspace_path, backup)
    tmp = workspace_path.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(workspace, indent=2))
    tmp.replace(workspace_path)
    return f"note list added to the left sidebar (previous layout kept at {backup.name})"


def main() -> int:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    wait = "--wait" in sys.argv
    if len(args) != 1:
        print(__doc__)
        return 2
    vault = Path(args[0]).expanduser()
    if not (vault / BASE_FILE).exists():
        print(f"{vault / BASE_FILE} is missing; the note list needs it")
        return 1

    if obsidian_is_running():
        if not wait:
            print("Obsidian is open and would overwrite the layout. Quit it first, or pass --wait.")
            return 1
        deadline = time.monotonic() + WAIT_LIMIT_SECONDS
        while obsidian_is_running():
            if time.monotonic() > deadline:
                print("gave up waiting for Obsidian to quit")
                return 1
            time.sleep(0.5)
        time.sleep(0.5)  # let the final workspace.json write land

    print(patch(vault))
    return 0


if __name__ == "__main__":
    sys.exit(main())
