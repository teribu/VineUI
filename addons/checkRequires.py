"""Check literal Luau imports against the source tree and the Rojo example."""

import json
import posixpath
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
files = [
    path
    for folder in ("src", "tests", "addons")
    for path in (root / folder).rglob("*.luau")
]
# Compare strings because Windows paths compare case-insensitively.
modules = {path.relative_to(root).as_posix() for path in files}
project = json.loads((root / "default.project.json").read_text(encoding="utf-8"))
imports = re.compile(r"""\brequire\s*\(\s*["']([^"']+)["']\s*\)""")


def resolve(source, target):
    if target.startswith("@game/"):
        node = project["tree"]
        for part in target[6:].split("/"):
            node = node.get(part, {})
        return node.get("$path")
    if target.startswith("@self/"):
        base = source.parent if source.stem == "init" else source.with_suffix("")
        target = target[6:]
    elif target.startswith(("./", "../")):
        base = source.parent
    else:
        return None
    return posixpath.normpath(posixpath.join(base.relative_to(root).as_posix(), target))


count = 0
errors = []
for source in files:
    for target in imports.findall(source.read_text(encoding="utf-8")):
        count += 1
        if source == root / "tests/vindex.luau" and target in {"@lune/fs", "@lune/luau", "@lune/roblox"}:
            continue
        path = resolve(source, target)
        if not path or not ({path + ".luau", path + "/init.luau"} & modules):
            errors.append(f"{source.relative_to(root)}: {target}")

if errors:
    raise SystemExit("\n".join(errors))
print(f"Checked {count} imports across {len(files)} files.")
