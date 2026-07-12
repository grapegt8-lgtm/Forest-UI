--[[
    Forest UI - Updated
    Emerald/Forest Green Script Hub UI Library
    Forked from Fluent by dawid-scripts
    Made by grapegt8-lgtm
    
    Usage:
    local ForestUI = loadstring(game:HttpGet("https://github.com/grapegt8-lgtm/Forest-UI/releases/latest/download/ForestUI.lua"))()
    
    MIT License
]]

local BASE = "https://raw.githubusercontent.com/grapegt8-lgtm/Forest-UI/main/src/"

local function fetch(path)
    local s, r = pcall(game.HttpGet, game, BASE .. path, true)
    assert(s, "Forest UI: Failed to fetch " .. path .. "\n" .. tostring(r))
    return r
end

-- Create folder structure in CoreGui for require() to work
local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end
local Container = Instance.new("Folder")
Container.Name = "ForestUI_Loader"
Container.Parent = game:GetService("CoreGui")
ProtectGui(Container)

local function makeScript(name, parent, source, className)
    className = className or "ModuleScript"
    local s = Instance.new(className)
    s.Name = name
    s.Source = source
    s.Parent = parent
    return s
end

-- Build the module tree
local Root = Instance.new("Folder")
Root.Name = "src"
Root.Parent = Container

-- Themes
local ThemesFolder = makeScript("Themes", Root, "", "Folder")
for _, name in ipairs({"Forest", "Dark", "Darker", "Light", "Aqua", "Amethyst", "Rose"}) do
    makeScript(name, ThemesFolder, fetch("Themes/" .. name .. ".lua"))
end
makeScript("init", ThemesFolder, fetch("Themes/init.lua"))

-- Packages/Flipper
local PackagesFolder = makeScript("Packages", Root, "", "Folder")
local FlipperFolder = makeScript("Flipper", PackagesFolder, "", "Folder")
for _, name in ipairs({"init", "BaseMotor", "SingleMotor", "GroupMotor", "Spring", "Instant", "Linear", "Signal", "isMotor"}) do
    makeScript(name, FlipperFolder, fetch("Packages/Flipper/" .. name .. ".lua"))
end

-- Acrylic
local AcrylicFolder = makeScript("Acrylic", Root, "", "Folder")
for _, name in ipairs({"init", "AcrylicBlur", "AcrylicPaint", "CreateAcrylic", "Utils"}) do
    makeScript(name, AcrylicFolder, fetch("Acrylic/" .. name .. ".lua"))
end

-- Components
local ComponentsFolder = makeScript("Components", Root, "", "Folder")
for _, name in ipairs({"Assets", "Button", "Dialog", "Element", "Notification", "Section", "Tab", "Textbox", "TitleBar", "Window"}) do
    makeScript(name, ComponentsFolder, fetch("Components/" .. name .. ".lua"))
end

-- Elements
local ElementsFolder = makeScript("Elements", Root, "", "Folder")
for _, name in ipairs({"init", "Button", "Colorpicker", "Dropdown", "Input", "Keybind", "Paragraph", "Slider", "Toggle"}) do
    makeScript(name, ElementsFolder, fetch("Elements/" .. name .. ".lua"))
end

-- Icons
makeScript("Icons", Root, fetch("Icons.lua"))

-- Creator
makeScript("Creator", Root, fetch("Creator.lua"))

-- Main init
makeScript("init", Root, fetch("init.lua"))

-- Load the library
local Library = require(Root.init)

-- Cleanup loader folder
Container:Destroy()

return Library
