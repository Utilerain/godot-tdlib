#!/usr/bin/env python3
"""Builds GitHub release notes from the CHANGELOG.md section for a tag.

Usage: python3 scripts/extract_changelog.py <tag>
Prints the section body. If no section matches the tag, prints a fallback note.
"""

import re
import sys
from pathlib import Path


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: extract_changelog.py <tag>", file=sys.stderr)
        return 1
    tag = sys.argv[1]
    changelog = (Path(__file__).resolve().parent.parent / "CHANGELOG.md").read_text(encoding="utf-8")
    pattern = rf"^## \[{re.escape(tag)}\][^\n]*\n(.*?)(?=^## \[|\Z)"
    match = re.search(pattern, changelog, re.M | re.S)
    if match is None:
        print(f"warning: no CHANGELOG.md section for [{tag}], using a fallback note", file=sys.stderr)
        print(f"# Godot-TDLib {tag}\n\nSee CHANGELOG.md for the full list of changes.")
        return 0

    versions = re.fullmatch(r"(\d+\.\d+\.\d+)-(\d+\.\d+\.\d+)", tag)
    title = f"# Godot-TDLib {versions.group(1)} — TDLib {versions.group(2)}" if versions else f"# Godot-TDLib {tag}"

    headings = re.findall(r"^## \[([^\]]+)\]", changelog, re.M)
    previous_tag = None
    if tag in headings:
        for heading in headings[headings.index(tag) + 1:]:
            if re.fullmatch(r"\d+\.\d+\.\d+-\d+\.\d+\.\d+", heading):
                previous_tag = heading
                break

    notes = [
        title,
        "",
        "This release includes the fixes and updates listed below.",
        "",
        "## Highlights",
        "",
        match.group(1).strip(),
    ]
    if previous_tag:
        notes.extend([
            "",
            f"**Full Changelog**: https://github.com/Utilerain/godot-tdlib/compare/{previous_tag}...{tag}",
        ])
    notes.extend([
        "",
        "## Notes",
        "",
        "All versions of Godot-TDLib are tested in the following environments:",
        "- Windows 11 x64",
        "- Debian Linux x64 (WSL)",
        "- Android arm64 (physical device)",
        "",
        "If you encounter any compatibility issues (related to Linux distribution, processor architecture, etc.), please report them in the [Issues](https://github.com/Utilerain/godot-tdlib/issues) section.",
    ])
    print("\n".join(notes))
    return 0


if __name__ == "__main__":
    sys.exit(main())
