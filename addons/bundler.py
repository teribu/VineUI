NAME_TOOL = "@teribu's Luau Bundler"
VERSION = "v1.3.0"
NOTE = "-- Don't try to edit this file, that's stupid."
MESSAGE = f"""-- This file was @auto-generated using {NAME_TOOL} {VERSION}.
{NOTE}
"""

# a folder containing init.lua is treated as a ModuleScript.
# otherwise, it is treated as a normal Folder.

"""
Project: Scan source files -> Build a virtual ModuleScript tree
↓
Store module factories as:
Modules[instance] = function(script, require)
    ...
end
↓
Resolve local string paths against each source module at build time.
The bundle uses root-relative links to load cached module factories.
"""

import posixpath
import re
import sys
from pathlib import Path

requirePattern = re.compile(r'require\s*\(\s*["\']([^"\']+)["\']\s*\)')

def rewriteRequires(source, modulePath):
    def replacer(match):
        path = match.group(1)
        if path.startswith("@self/"):
            target = posixpath.join(modulePath, path[6:])
        elif path.startswith(("./", "../")):
            target = posixpath.join(posixpath.dirname(modulePath), path)
        else:
            return match.group(0)

        target = posixpath.normpath(target)
        if target == ".." or target.startswith("../"):
            raise ValueError(f"Module path outside bundle: {modulePath} -> {path}")

        link = "@self" if target == "." else f"@self/{target}"
        return f'require("{link}")'

    return requirePattern.sub(replacer, source)


args = {}

for arg in sys.argv[1:]:
    if "=" in arg:
        key, value = arg.split("=", 1)
        args[key] = value


name = args.get("name", "Project")
inputPath = args.get("input", "src")
outputPath = args.get("output", "main.luau")

sourceExtensions = {
    ".lua",
    ".luau",
}

tree = {}
varId = 0

content = f"""{MESSAGE}
--[[
{name} folder tree:
"""


def nextVar():
    global varId
    varId += 1
    return f"v{varId}"


def buildTree(folder):
    tree = {}

    global content

    for item in sorted(Path(folder).iterdir()):
        if item.is_dir():
            content += f"Folder: {item.name}\n"

            tree[nextVar()] = [
                "Folder",
                item.name,
                buildTree(item),
                f"Folder: {item.name}",
            ]

        elif item.suffix in sourceExtensions:
            content += f"{folder}\\{item.stem}\n"

            tree[nextVar()] = [
                "ModuleScript",
                item.stem,
                item.read_text(encoding="utf-8"),
                f"{folder}\\{item.stem}\n",
            ]

    return tree


tree = buildTree(inputPath)

content += f"""]]

local Modules = {{}}
local Links = {{}}
local {name} = Instance.new("ModuleScript")
{name}.Name = "{name}"

"""


def generateSource(source, modulePath):
    source = rewriteRequires(source, modulePath)
    source = "\n".join("    " + line if line else "" for line in source.splitlines())

    return f"""function(script, require)
{source}
end
"""


def generateMap(tree, parent, parentPath=""):
    global content

    for file, source in tree.items():
        content += f"-- {source[3]}"
        modulePath = posixpath.join(parentPath, source[1])

        if source[0] == "Folder":
            kind = (
                "ModuleScript"
                if any(child[1] == "init" for child in source[2].values())
                else "Folder"
            )

            content += f'\nlocal {file} = Instance.new("{kind}", {parent})\n'
            content += f'{file}.Name = "{source[1]}"\n\n'

            generateMap(source[2], file, modulePath)

        else:
            if source[1] == "init":
                modulePath = parentPath
                file = parent
            else:
                content += f"local {file} = Instance.new('ModuleScript', {parent})\n"
                content += f'{file}.Name = "{source[1]}"\n'

            link = f"@self/{modulePath}" if modulePath else "@self"
            content += f'Links["{link}"] = {file}\n'
            content += f"\nModules[{file}] = {generateSource(source[2], modulePath)}\n"


generateMap(tree, name)

content += f"""local Cache = {{}}
local Loading = {{}}
local OldRequire = require

local function Require(link)
    local target = Links[link] or link
    if Modules[target] ~= nil then
        if Cache[target] == Loading then
            error("Circular require detected: " .. target:GetFullName())
        end

        if Cache[target] ~= nil then
            return Cache[target]
        end

        Cache[target] = Loading

        local factory = Modules[target]
        local result = factory(target, Require)

        if result == nil then
            error("ModuleScript '" .. target:GetFullName() .. "' did not return exactly one value", 2)
        end

        Cache[target] = result

        return result
    end

    return OldRequire(target)
end

return Require("@self")
"""


Path(outputPath).write_bytes(content.encode("utf-8"))
