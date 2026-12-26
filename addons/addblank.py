#!/usr/bin/env python3
"""Insert blank lines between logical blocks in Luau files.

Only blank lines are ever added. Nothing else in a file changes, and the script
verifies that before it writes anything.

Usage:
    python addblank.py PATH [PATH ...]            # dry run, prints a summary
    python addblank.py --write PATH [PATH ...]    # write changes in place
    python addblank.py --diff  PATH [PATH ...]    # show a unified diff

PATH can be a file or a folder (folders are searched for *.luau).
Run stylua afterwards if you like: it keeps single blank lines.
"""

from __future__ import annotations

import difflib
import re
import sys
from pathlib import Path

# Lines that continue onto the next line, so a blank line must not follow them.
CONTINUES = re.compile(r"(,|\(|\{|=|\.\.|\+|-|\*|/|\band|\bor|\bthen|\bdo|\belse|\brepeat|\bnot|function\s*\(.*\))$")
BLOCK_END = {"end", "end)", "})", "}", ")"}
BLOCK_START = re.compile(r"^(if|for|while|repeat|do)\b|^(local\s+)?function\b")
NO_BLANK_BEFORE = re.compile(r"^(end|else|elseif|until|\}|\)|\.|:|and\b|or\b|\.\.)")


def indent_of(line: str) -> int:
    return len(line) - len(line.lstrip(" \t"))


def statements_before(out: list[str], indent: int) -> int:
    """Count statement lines at this indent since the last blank line or outer block."""
    count = 0
    for l in reversed(out):
        if not l.strip():
            break
        i = indent_of(l)
        if i < indent:
            break
        if i == indent and not NO_BLANK_BEFORE.match(l.strip()) and not l.strip().startswith("--"):
            count += 1
    return count


def run_of_locals(out: list[str]) -> int:
    """Count consecutive single-level `local` lines at the end of the output."""
    count = 0
    indent = indent_of(out[-1])
    for l in reversed(out):
        if l.strip().startswith("local ") and indent_of(l) == indent:
            count += 1
        else:
            break
    return count


def process(text: str) -> str:
    eol = "\r\n" if "\r\n" in text else "\n"
    lines = text.replace("\r\n", "\n").split("\n")
    out: list[str] = []
    in_long_string = False

    for line in lines:
        stripped = line.strip()

        if in_long_string:
            out.append(line)
            if "]]" in line:
                in_long_string = False
            continue
        if "[[" in line and "]]" not in line.split("[[", 1)[1]:
            in_long_string = True

        prev = next((l for l in reversed(out) if l.strip()), None)
        prev_is_blank = bool(out) and not out[-1].strip()

        if stripped and prev is not None and not prev_is_blank and not in_long_string:
            p = prev.strip()
            same_level = indent_of(line) == indent_of(prev)
            prev_is_comment = p.startswith("--")
            prev_complete = not CONTINUES.search(p) and not prev_is_comment

            if same_level and prev_complete and not NO_BLANK_BEFORE.match(stripped):
                insert = False
                if p in BLOCK_END:
                    insert = True  # something follows a finished block
                elif BLOCK_START.match(stripped):
                    # a new if/for/while/function, unless it is tight with a single line above
                    insert = statements_before(out, indent_of(line)) >= 2
                elif (
                    p.startswith("local ")
                    and not stripped.startswith(("local ", "return"))
                    and run_of_locals(out) >= 2
                ):
                    insert = True  # end of a run of two or more local declarations
                elif stripped.startswith("return ") and indent_of(line) == 0:
                    insert = True  # module-level return
                if insert:
                    out.append("")

        out.append(line)

    return eol.join(out)


def non_blank(text: str) -> list[str]:
    return [l for l in text.replace("\r\n", "\n").split("\n") if l.strip()]


def collect(paths: list[str]) -> list[Path]:
    files: list[Path] = []
    for raw in paths:
        p = Path(raw)
        if p.is_dir():
            files.extend(sorted(p.rglob("*.luau")))
        elif p.is_file():
            files.append(p)
    return files


def main(argv: list[str]) -> int:
    write = "--write" in argv
    show_diff = "--diff" in argv
    paths = [a for a in argv if not a.startswith("--")]
    if not paths:
        print(__doc__)
        return 1

    changed = 0
    added = 0
    for path in collect(paths):
        with open(path, encoding="utf-8", newline="") as handle:
            original = handle.read()
        updated = process(original)
        if updated == original:
            continue
        if non_blank(original) != non_blank(updated):
            print(f"SKIPPED (content would change, bug in script): {path}")
            continue
        new_blank = (
            updated.replace("\r\n", "\n").count("\n\n") - original.replace("\r\n", "\n").count("\n\n")
        )
        changed += 1
        added += new_blank
        print(f"{path}: +{new_blank} blank lines")
        if show_diff:
            sys.stdout.writelines(
                difflib.unified_diff(
                    original.splitlines(keepends=True),
                    updated.splitlines(keepends=True),
                    str(path),
                    str(path) + " (new)",
                    n=2,
                )
            )
        if write:
            with open(path, "w", encoding="utf-8", newline="") as handle:
                handle.write(updated)

    print(f"\n{changed} files, about {added} blank lines added." + ("" if write else " (dry run, nothing written)"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
