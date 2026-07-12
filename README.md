# Forest UI - Updated

Emerald/forest green script hub UI library for Roblox.

Made by **grapegt8-lgtm**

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

## Quick Start (Single Loadstring)
```lua
local ForestUI = loadstring(game:HttpGet("https://github.com/grapegt8-lgtm/Forest-UI/releases/latest/download/ForestUI.lua"))()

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

## Setup (For the repo owner)

### 1. Upload to GitHub
```bash
cd Forest-UI
git init
git add .
git commit -m "Forest UI v1.0.0"
git remote add origin https://github.com/grapegt8-lgtm/Forest-UI.git
git push -u origin main
```

### 2. Create Release
1. Go to **Releases** > **Create a new release**
2. Tag: `v1.0.0`
3. Upload `ForestUI.lua` as release asset
4. Publish

### 3. Use It
```lua
local ForestUI = loadstring(game:HttpGet("https://github.com/grapegt8-lgtm/Forest-UI/releases/latest/download/ForestUI.lua"))()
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
- **grapegt8-lgtm** - Forest UI creator
- **Fluent** by dawid-scripts (original library)
- **Flipper** by Roblox (animation library)
- **Lucide Icons** (icon set)

## License
MIT License - see [LICENSE](LICENSE)
