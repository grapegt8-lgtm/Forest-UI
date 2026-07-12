# Forest UI - Updated

Emerald/forest green script hub UI library for Roblox.

## Features
- **Emerald/Forest Theme** - Deep green color scheme
- **RightShift Minimize** - Toggle UI with RightShift key
- **Theme Selector** - 7 built-in themes (Forest, Dark, Darker, Light, Aqua, Amethyst, Rose)
- **Config Saving** - Save/load configurations automatically
- **Dashboard** - Player name, UserId, account age, time, FPS
- **Changelog** - Version history tab
- **Credits** - Attribution tab
- **Settings** - Theme, acrylic, transparency, keybind controls
- **Smooth Animations** - Spring-based physics animations
- **Placeholder Elements** - Ready-to-use toggles, sliders, buttons, etc.

## Quick Start
```lua
local ForestUI = loadstring(game:HttpGet("YOUR_URL/releases/latest/download/ForestUI.lua"))()

local Window = ForestUI:CreateWindow({
    Title = "Forest UI",
    SubTitle = "Updated",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Forest",
    MinimizeKey = Enum.KeyCode.RightShift
})

local Tabs = {
    Main = Window:AddTab({ Title = "Main", Icon = "trees" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}

Tabs.Main:AddToggle("MyToggle", { Title = "My Toggle", Default = false })
```

## Tabs
| Tab | Icon | Description |
|-----|------|-------------|
| Dashboard | trees | Player info, time, FPS |
| Main | cpu | Feature toggles and controls |
| Changelog | file-text | Version history |
| Credits | heart | Attribution |
| Settings | settings | Theme, acrylic, config |

## Themes
| Theme | Accent Color |
|-------|-------------|
| Forest | Emerald Green |
| Dark | Blue |
| Darker | Dark Blue |
| Light | Blue |
| Aqua | Teal |
| Amethyst | Purple |
| Rose | Pink |

## Credits
- **Fluent** by dawid-scripts (original library)
- **Flipper** by Roblox (animation library)
- **Lucide Icons** (icon set)

## License
MIT License - see [LICENSE](LICENSE)
