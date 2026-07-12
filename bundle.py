import os, re

SRC = "src"
OUT = "ForestUI.lua"

# Known folder modules (init files that act as containers)
FOLDER_MODULES = {"Themes", "Elements", "Acrylic", "Flipper"}


def read(path):
    with open(path, "r", encoding="utf-8") as f:
        return f.read()


# Module name mapping (file path -> module key)
MODULE_MAP = {
    "src/init.lua": "_init",
    "src/Creator.lua": "Creator",
    "src/Icons.lua": "Icons",
    "src/Themes/init.lua": "Themes",
    "src/Themes/Forest.lua": "Themes.Forest",
    "src/Themes/Dark.lua": "Themes.Dark",
    "src/Themes/Darker.lua": "Themes.Darker",
    "src/Themes/Light.lua": "Themes.Light",
    "src/Themes/Aqua.lua": "Themes.Aqua",
    "src/Themes/Amethyst.lua": "Themes.Amethyst",
    "src/Themes/Rose.lua": "Themes.Rose",
    "src/Components/Assets.lua": "Components.Assets",
    "src/Components/Button.lua": "Components.Button",
    "src/Components/Dialog.lua": "Components.Dialog",
    "src/Components/Element.lua": "Components.Element",
    "src/Components/Notification.lua": "Components.Notification",
    "src/Components/Section.lua": "Components.Section",
    "src/Components/Tab.lua": "Components.Tab",
    "src/Components/Textbox.lua": "Components.Textbox",
    "src/Components/TitleBar.lua": "Components.TitleBar",
    "src/Components/Window.lua": "Components.Window",
    "src/Elements/init.lua": "Elements",
    "src/Elements/Button.lua": "Elements.Button",
    "src/Elements/Colorpicker.lua": "Elements.Colorpicker",
    "src/Elements/Dropdown.lua": "Elements.Dropdown",
    "src/Elements/Input.lua": "Elements.Input",
    "src/Elements/Keybind.lua": "Elements.Keybind",
    "src/Elements/Paragraph.lua": "Elements.Paragraph",
    "src/Elements/Slider.lua": "Elements.Slider",
    "src/Elements/Toggle.lua": "Elements.Toggle",
    "src/Acrylic/init.lua": "Acrylic",
    "src/Acrylic/AcrylicBlur.lua": "Acrylic.AcrylicBlur",
    "src/Acrylic/AcrylicPaint.lua": "Acrylic.AcrylicPaint",
    "src/Acrylic/CreateAcrylic.lua": "Acrylic.CreateAcrylic",
    "src/Acrylic/Utils.lua": "Acrylic.Utils",
    "src/Packages/Flipper/init.lua": "Flipper",
    "src/Packages/Flipper/BaseMotor.lua": "Flipper.BaseMotor",
    "src/Packages/Flipper/SingleMotor.lua": "Flipper.SingleMotor",
    "src/Packages/Flipper/GroupMotor.lua": "Flipper.GroupMotor",
    "src/Packages/Flipper/Spring.lua": "Flipper.Spring",
    "src/Packages/Flipper/Instant.lua": "Flipper.Instant",
    "src/Packages/Flipper/Linear.lua": "Flipper.Linear",
    "src/Packages/Flipper/Signal.lua": "Flipper.Signal",
    "src/Packages/Flipper/isMotor.lua": "Flipper.isMotor",
}


def get_folder(module_name):
    """Get the parent folder module name. E.g. 'Components.Window' -> 'Components'"""
    if "." in module_name:
        return module_name.rsplit(".", 1)[0]
    # For root-level or folder-init modules
    if module_name in FOLDER_MODULES:
        return module_name  # e.g., "Elements" folder -> folder is "Elements"
    return "_root"


def resolve_require(match_str, current_module):
    """Resolve a require path to a ForestUI module name."""
    folder = get_folder(current_module)

    # Root-level references
    if match_str == "Root":
        return "_init"
    if match_str.startswith("Root."):
        rest = match_str[5:]  # Root.Creator -> Creator
        # Special: Root.Packages.Flipper -> Flipper
        if rest == "Packages.Flipper":
            return "Flipper"
        return rest

    # Components.X direct references
    if match_str.startswith("Components."):
        return match_str
    if match_str == "Components":
        return "Components"

    # script.Parent.Parent.X (two levels up = root level)
    if match_str.startswith("script.Parent.Parent."):
        rest = match_str[len("script.Parent.Parent.") :]
        return rest

    if match_str == "script.Parent.Parent":
        return "_init"

    # script.Parent.X (one level up = parent folder)
    if match_str.startswith("script.Parent."):
        rest = match_str[len("script.Parent.") :]
        if folder == "_root":
            return rest
        else:
            return folder + "." + rest

    if match_str == "script.Parent":
        if folder == "_root":
            return "_init"
        else:
            return folder

    # script.X (child of current module = sibling in same folder)
    if match_str.startswith("script."):
        rest = match_str[len("script.") :]
        if folder == "_root":
            return rest
        else:
            return folder + "." + rest

    if match_str == "script":
        return current_module

    # Fallback
    return match_str


def replace_requires(code, current_module):
    """Replace all require() calls with ForestUI.require() calls."""

    def replace_require_call(m):
        inner = m.group(1).strip()
        resolved = resolve_require(inner, current_module)
        return f'ForestUI.require("{resolved}")'

    code = re.sub(r"require\(([^()]+(?:\([^()]*\))?)\)", replace_require_call, code)
    return code


# Header
header = """--[[
    Forest UI - Updated
    Emerald/Forest Green Script Hub UI Library
    Made by grapegt8-lgtm
    Single bundled file - works on all executors

    Usage:
    local ForestUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/grapegt8-lgtm/Forest-UI/main/ForestUI.lua"))()

    MIT License
]]

local ForestUI = {}
ForestUI._modules = {}
ForestUI._cache = {}

function ForestUI.register(name, func)
    ForestUI._modules[name] = func
end

function ForestUI.require(name)
    if ForestUI._cache[name] then
        return ForestUI._cache[name]
    end
    if not ForestUI._modules[name] then
        error("ForestUI: module not found: " .. tostring(name))
    end
    ForestUI._cache[name] = ForestUI._modules[name]()
    return ForestUI._cache[name]
end

"""

footer = """
return ForestUI.require("_init")
"""

# Build the output
output = header

for filepath, module_name in MODULE_MAP.items():
    if not os.path.exists(filepath):
        print(f"SKIP: {filepath} not found")
        continue

    code = read(filepath)

    # Replace require calls
    code = replace_requires(code, module_name)

    # Remove the original variable assignment lines that are no longer needed
    code = re.sub(
        r"^local Root = script\.Parent\.Parent\n", "", code, flags=re.MULTILINE
    )
    code = re.sub(r"^local Root = script\.Parent\n", "", code, flags=re.MULTILINE)
    code = re.sub(r"^local Root = script\n", "", code, flags=re.MULTILINE)
    code = re.sub(r"^local Components = script\.Parent\n", "", code, flags=re.MULTILINE)
    code = re.sub(
        r"^local Components = Root\.Components\n", "", code, flags=re.MULTILINE
    )

    # Wrap in register call
    output += f'ForestUI.register("{module_name}", function()\n'
    output += code
    output += "\nend)\n\n"

output += footer

with open(OUT, "w", encoding="utf-8") as f:
    f.write(output)

print(f"Bundled {len(MODULE_MAP)} modules into {OUT}")
print(f"File size: {len(output)} bytes")
