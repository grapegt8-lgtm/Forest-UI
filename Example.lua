--[[
    Forest UI Example
    Shows all tabs, elements, and features
]]

local ForestUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/Forest-UI/main/ForestUI.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/Forest-UI/main/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/Forest-UI/main/Addons/InterfaceManager.lua"))()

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
    Dashboard = Window:AddTab({ Title = "Dashboard", Icon = "trees" }),
    Main = Window:AddTab({ Title = "Main", Icon = "cpu" }),
    Changelog = Window:AddTab({ Title = "Changelog", Icon = "file-text" }),
    Credits = Window:AddTab({ Title = "Credits", Icon = "heart" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}

local Options = ForestUI.Options

-- Dashboard Tab
do
    local Player = game.Players.LocalPlayer

    local PlayerInfo = Tabs.Dashboard:AddSection("Player Info")

    PlayerInfo:AddParagraph({
        Title = "Player Name",
        Content = Player.Name
    })

    PlayerInfo:AddParagraph({
        Title = "User ID",
        Content = tostring(Player.UserId)
    })

    PlayerInfo:AddParagraph({
        Title = "Account Age",
        Content = Player.AccountAge .. " days"
    })

    local SystemInfo = Tabs.Dashboard:AddSection("System Info")

    local TimeLabel = SystemInfo:AddParagraph({
        Title = "Current Time",
        Content = os.date("%H:%M:%S")
    })

    local FPSLabel = SystemInfo:AddParagraph({
        Title = "FPS",
        Content = "Calculating..."
    })

    task.spawn(function()
        while ForestUI.Unloaded == false do
            task.wait(1)
            pcall(function()
                TimeLabel:SetTitle("Current Time: " .. os.date("%H:%M:%S"))
            end)
        end
    end)

    task.spawn(function()
        local RunService = game:GetService("RunService")
        local frames = 0
        local lastTime = tick()

        RunService.RenderStepped:Connect(function()
            frames += 1
            if tick() - lastTime >= 1 then
                pcall(function()
                    FPSLabel:SetTitle("FPS: " .. frames)
                end)
                frames = 0
                lastTime = tick()
            end
        end)
    end)
end

-- Main Tab (Placeholder Features)
do
    local FarmSection = Tabs.Main:AddSection("Automation")

    FarmSection:AddToggle("AutoFarm", {
        Title = "Auto Farm",
        Description = "Automatically farms resources",
        Default = false,
        Callback = function(Value)
            print("Forest UI - Auto Farm:", Value)
        end
    })

    FarmSection:AddToggle("AutoCollect", {
        Title = "Auto Collect",
        Description = "Automatically collects items",
        Default = false,
        Callback = function(Value)
            print("Forest UI - Auto Collect:", Value)
        end
    })

    FarmSection:AddToggle("ESPEnabled", {
        Title = "ESP Enabled",
        Description = "Shows player highlights",
        Default = false,
        Callback = function(Value)
            print("Forest UI - ESP:", Value)
        end
    })

    local MovementSection = Tabs.Main:AddSection("Movement")

    MovementSection:AddSlider("WalkSpeed", {
        Title = "Walk Speed",
        Description = "Changes walk speed",
        Default = 16,
        Min = 16,
        Max = 500,
        Rounding = 0,
        Callback = function(Value)
            print("Forest UI - Walk Speed:", Value)
        end
    })

    MovementSection:AddSlider("JumpPower", {
        Title = "Jump Power",
        Description = "Changes jump power",
        Default = 50,
        Min = 50,
        Max = 500,
        Rounding = 0,
        Callback = function(Value)
            print("Forest UI - Jump Power:", Value)
        end
    })

    local CombatSection = Tabs.Main:AddSection("Combat")

    CombatSection:AddDropdown("WeaponSelect", {
        Title = "Weapon Select",
        Description = "Choose your weapon",
        Values = { "Sword", "Bow", "Staff" },
        Multi = false,
        Default = 1,
        Callback = function(Value)
            print("Forest UI - Weapon:", Value)
        end
    })

    CombatSection:AddColorpicker("ESPColor", {
        Title = "ESP Color",
        Description = "Color of ESP highlights",
        Default = Color3.fromRGB(16, 185, 129),
        Callback = function(Value)
            print("Forest UI - ESP Color:", Value)
        end
    })

    local MiscSection = Tabs.Main:AddSection("Misc")

    MiscSection:AddKeybind("PanicKey", {
        Title = "Panic Key",
        Description = "Emergency hide keybind",
        Mode = "Toggle",
        Default = "LeftControl",
        Callback = function(Value)
            print("Forest UI - Panic Key:", Value)
        end
    })

    MiscSection:AddInput("CustomCommand", {
        Title = "Custom Command",
        Description = "Enter a custom command",
        Default = "",
        Placeholder = "Type here...",
        Numeric = false,
        Finished = false,
        Callback = function(Value)
            print("Forest UI - Command:", Value)
        end
    })

    MiscSection:AddButton({
        Title = "Teleport to Base",
        Description = "Teleports to spawn point",
        Callback = function()
            print("Forest UI - Teleport to Base clicked!")
        end
    })

    MiscSection:AddButton({
        Title = "Reset Character",
        Description = "Resets your character",
        Callback = function()
            print("Forest UI - Reset Character clicked!")
        end
    })
end

-- Changelog Tab
do
    local ChangelogSection = Tabs.Changelog:AddSection("Version History")

    ChangelogSection:AddParagraph({
        Title = "v1.0.0 - Initial Release",
        Content = "Forest UI created with emerald/forest green theme. Features include Dashboard, Settings, Config saving, and all standard UI elements."
    })

    ChangelogSection:AddParagraph({
        Title = "v1.1.0 - Updated",
        Content = "Added Forest UI branding, RightShift minimize, theme selector, changelog tab, credits tab, and placeholder feature elements."
    })

    ChangelogSection:AddParagraph({
        Title = "v1.2.0 - Future",
        Content = "More features coming soon..."
    })
end

-- Credits Tab
do
    local CreditsSection = Tabs.Credits:AddSection("Credits")

    CreditsSection:AddParagraph({
        Title = "Original Library",
        Content = "Fluent by dawid-scripts (MIT License)"
    })

    CreditsSection:AddParagraph({
        Title = "Forest UI",
        Content = "Your Name / Your Team"
    })

    CreditsSection:AddParagraph({
        Title = "Animation Library",
        Content = "Flipper by Roblox"
    })

    CreditsSection:AddParagraph({
        Title = "Icons",
        Content = "Lucide Icons"
    })
end

-- Settings Tab
do
    InterfaceManager:SetLibrary(ForestUI)
    SaveManager:SetLibrary(ForestUI)

    SaveManager:IgnoreThemeSettings()
    SaveManager:SetIgnoreIndexes({})

    InterfaceManager:SetFolder("ForestUI")
    SaveManager:SetFolder("ForestUI/specific-game")

    InterfaceManager:BuildInterfaceSection(Tabs.Settings)
    SaveManager:BuildConfigSection(Tabs.Settings)

    Tabs.Settings:AddButton({
        Title = "Destroy UI",
        Description = "Unloads Forest UI completely",
        Callback = function()
            Window:Dialog({
                Title = "Destroy UI",
                Content = "Are you sure you want to destroy Forest UI?",
                Buttons = {
                    {
                        Title = "Yes",
                        Callback = function()
                            ForestUI:Destroy()
                        end
                    },
                    {
                        Title = "No"
                    }
                }
            })
        end
    })
end

Window:SelectTab(1)

ForestUI:Notify({
    Title = "Forest UI",
    Content = "The script has been loaded.",
    Duration = 8
})

SaveManager:LoadAutoloadConfig()
