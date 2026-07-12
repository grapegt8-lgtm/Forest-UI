--[[
    Forest UI - Updated
    Made by grapegt8-lgtm
]]

-- Try different HttpGet patterns for executor compatibility
local httpGet = game.HttpGet and function(url) return game:HttpGet(url) end
    or (HttpGet and function(url) return HttpGet(url) end)
    or (syn and syn.request and function(url) return syn.request({Url=url, Method="GET"}).Body end)

assert(httpGet, "Forest UI: No HttpGet available")

local BASE = "https://raw.githubusercontent.com/grapegt8-lgtm/Forest-UI/main/src/"

local function fetch(path)
    local ok, r = pcall(httpGet, BASE .. path)
    assert(ok and r and #r > 0, "Failed to fetch: " .. path)
    return r
end

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end
local C = Instance.new("Folder")
C.Name = "FUI"
C.Parent = game:GetService("CoreGui")
ProtectGui(C)

local function m(name, par, src, cls)
    local s = Instance.new(cls or "ModuleScript")
    s.Name = name
    s.Source = src or ""
    s.Parent = par
    return s
end

local R = m("src", C, nil, "Folder")

local T = m("Themes", R, nil, "Folder")
for _,n in ipairs({"Forest","Dark","Darker","Light","Aqua","Amethyst","Rose"}) do
    m(n, T, fetch("Themes/"..n..".lua"))
end
m("init", T, fetch("Themes/init.lua"))

local P = m("Packages", R, nil, "Folder")
local F = m("Flipper", P, nil, "Folder")
for _,n in ipairs({"init","BaseMotor","SingleMotor","GroupMotor","Spring","Instant","Linear","Signal","isMotor"}) do
    m(n, F, fetch("Packages/Flipper/"..n..".lua"))
end

local A = m("Acrylic", R, nil, "Folder")
for _,n in ipairs({"init","AcrylicBlur","AcrylicPaint","CreateAcrylic","Utils"}) do
    m(n, A, fetch("Acrylic/"..n..".lua"))
end

local Co = m("Components", R, nil, "Folder")
for _,n in ipairs({"Assets","Button","Dialog","Element","Notification","Section","Tab","Textbox","TitleBar","Window"}) do
    m(n, Co, fetch("Components/"..n..".lua"))
end

local E = m("Elements", R, nil, "Folder")
for _,n in ipairs({"init","Button","Colorpicker","Dropdown","Input","Keybind","Paragraph","Slider","Toggle"}) do
    m(n, E, fetch("Elements/"..n..".lua"))
end

m("Icons", R, fetch("Icons.lua"))
m("Creator", R, fetch("Creator.lua"))
m("init", R, fetch("init.lua"))

local Library = require(R.init)
C:Destroy()
return Library
