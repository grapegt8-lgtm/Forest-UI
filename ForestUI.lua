--[[
    Forest UI - Updated
    Emerald/Forest Green Script Hub UI Library
    Made by grapegt8-lgtm
    
    Usage:
    local ForestUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/grapegt8-lgtm/Forest-UI/main/ForestUI.lua"))()
    
    MIT License
]]

local BASE = "https://raw.githubusercontent.com/grapegt8-lgtm/Forest-UI/main/src/"

local function fetch(path)
    local url = BASE .. path
    local r = game:HttpGet(url)
    assert(r and #r > 0, "Forest UI: Failed to fetch " .. path)
    return r
end

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end
local Container = Instance.new("Folder")
Container.Name = "ForestUI_Loader"
Container.Parent = game:GetService("CoreGui")
ProtectGui(Container)

local function make(name, parent, src, class)
    class = class or "ModuleScript"
    local s = Instance.new(class)
    s.Name = name
    s.Source = src or ""
    s.Parent = parent
    return s
end

local Root = make("src", Container, nil, "Folder")

-- Themes
local Themes = make("Themes", Root, nil, "Folder")
for _, n in ipairs({"Forest","Dark","Darker","Light","Aqua","Amethyst","Rose"}) do
    make(n, Themes, fetch("Themes/"..n..".lua"))
end
make("init", Themes, fetch("Themes/init.lua"))

-- Flipper
local Pkg = make("Packages", Root, nil, "Folder")
local Flip = make("Flipper", Pkg, nil, "Folder")
for _, n in ipairs({"init","BaseMotor","SingleMotor","GroupMotor","Spring","Instant","Linear","Signal","isMotor"}) do
    make(n, Flip, fetch("Packages/Flipper/"..n..".lua"))
end

-- Acrylic
local Acry = make("Acrylic", Root, nil, "Folder")
for _, n in ipairs({"init","AcrylicBlur","AcrylicPaint","CreateAcrylic","Utils"}) do
    make(n, Acry, fetch("Acrylic/"..n..".lua"))
end

-- Components
local Comp = make("Components", Root, nil, "Folder")
for _, n in ipairs({"Assets","Button","Dialog","Element","Notification","Section","Tab","Textbox","TitleBar","Window"}) do
    make(n, Comp, fetch("Components/"..n..".lua"))
end

-- Elements
local Elem = make("Elements", Root, nil, "Folder")
for _, n in ipairs({"init","Button","Colorpicker","Dropdown","Input","Keybind","Paragraph","Slider","Toggle"}) do
    make(n, Elem, fetch("Elements/"..n..".lua"))
end

-- Top-level
make("Icons", Root, fetch("Icons.lua"))
make("Creator", Root, fetch("Creator.lua"))
make("init", Root, fetch("init.lua"))

local Library = require(Root.init)
Container:Destroy()
return Library
