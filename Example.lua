--[[
    Forest UI - Full Feature Showcase
    The most feature-rich script hub UI library
]]

local ForestUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/grapegt8-lgtm/Forest-UI/main/ForestUI.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/grapegt8-lgtm/Forest-UI/main/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/grapegt8-lgtm/Forest-UI/main/Addons/InterfaceManager.lua"))()

-- Loading Screen
ForestUI:ShowLoadingScreen({
    Duration = 2,
    SubTitle = "Initializing..."
})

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
    Dashboard = Window:AddTab({ Title = "Dashboard", Icon = "layout-dashboard" }),
    Player = Window:AddTab({ Title = "Player", Icon = "user" }),
    Teleport = Window:AddTab({ Title = "Teleport", Icon = "map-pin" }),
    Combat = Window:AddTab({ Title = "Combat", Icon = "swords" }),
    Visuals = Window:AddTab({ Title = "Visuals", Icon = "eye" }),
    Server = Window:AddTab({ Title = "Server", Icon = "server" }),
    Misc = Window:AddTab({ Title = "Misc", Icon = "settings" }),
    Changelog = Window:AddTab({ Title = "Changelog", Icon = "file-text" }),
    Credits = Window:AddTab({ Title = "Credits", Icon = "heart" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" }),
}

local Options = ForestUI.Options

-- ==================== DASHBOARD ====================
do
    local Player = game.Players.LocalPlayer

    local PlayerInfo = Tabs.Dashboard:AddSection("Player Info")

    PlayerInfo:AddParagraph({
        Title = "Username",
        Content = Player.Name .. " (@" .. Player.DisplayName .. ")"
    })

    PlayerInfo:AddParagraph({
        Title = "User ID",
        Content = tostring(Player.UserId)
    })

    PlayerInfo:AddParagraph({
        Title = "Account Age",
        Content = Player.AccountAge .. " days"
    })

    PlayerInfo:AddParagraph({
        Title = "Team",
        Content = ForestUI:GetMyTeam()
    })

    local SystemInfo = Tabs.Dashboard:AddSection("System Info")

    local FPSLabel = SystemInfo:AddParagraph({
        Title = "FPS",
        Content = "Calculating..."
    })

    local PingLabel = SystemInfo:AddParagraph({
        Title = "Ping",
        Content = "Calculating..."
    })

    local TimeLabel = SystemInfo:AddParagraph({
        Title = "Local Time",
        Content = os.date("%H:%M:%S")
    })

    local DateLabel = SystemInfo:AddParagraph({
        Title = "Date",
        Content = os.date("%m/%d/%Y")
    })

    task.spawn(function()
        while ForestUI.Unloaded == false do
            task.wait(1)
            pcall(function()
                TimeLabel:SetTitle("Local Time: " .. os.date("%H:%M:%S"))
            end)
        end
    end)

    task.spawn(function()
        local RunService = game:GetService("RunService")
        local Stats = game:GetService("Stats")
        local frames = 0
        local lastTime = tick()

        RunService.RenderStepped:Connect(function()
            frames += 1
            if tick() - lastTime >= 1 then
                pcall(function()
                    FPSLabel:SetTitle("FPS: " .. frames)
                end)
                pcall(function()
                    PingLabel:SetTitle("Ping: " .. math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) .. "ms")
                end)
                frames = 0
                lastTime = tick()
            end
        end)
    end)

    local QuickActions = Tabs.Dashboard:AddSection("Quick Actions")

    QuickActions:AddButton({
        Title = "Toggle Watermark",
        Description = "Show/hide FPS, ping, and player info",
        Callback = function()
            ForestUI.WatermarkEnabled = not ForestUI.WatermarkEnabled
            ForestUI:ToggleWatermark(ForestUI.WatermarkEnabled)
        end
    })

    QuickActions:AddButton({
        Title = "Server Info",
        Description = "Show detailed server information",
        Callback = function()
            ForestUI:ServerInfo()
        end
    })

    QuickActions:AddButton({
        Title = "Copy Server ID",
        Description = "Copy the server join code",
        Callback = function()
            ForestUI:CopyServerId()
        end
    })

    QuickActions:AddButton({
        Title = "Check for Updates",
        Description = "Check if Forest UI has a new version",
        Callback = function()
            ForestUI:CheckForUpdates()
        end
    })
end

-- ==================== PLAYER ====================
do
    local SpeedSection = Tabs.Player:AddSection("Speed")

    SpeedSection:AddSlider("WalkSpeed", {
        Title = "Walk Speed",
        Description = "Changes your walk speed",
        Default = 16,
        Min = 0,
        Max = 500,
        Rounding = 0,
        Callback = function(Value)
            ForestUI:SetWalkSpeed(Value)
        end
    })

    SpeedSection:AddSlider("JumpPower", {
        Title = "Jump Power",
        Description = "Changes your jump power",
        Default = 50,
        Min = 0,
        Max = 500,
        Rounding = 0,
        Callback = function(Value)
            ForestUI:SetJumpPower(Value)
        end
    })

    SpeedSection:AddSlider("HipHeight", {
        Title = "Hip Height",
        Description = "Changes your hip height",
        Default = 0,
        Min = -10,
        Max = 50,
        Rounding = 1,
        Callback = function(Value)
            ForestUI:SetHipHeight(Value)
        end
    })

    local CharacterSection = Tabs.Player:AddSection("Character")

    CharacterSection:AddButton({
        Title = "Reset Speed",
        Description = "Reset walk speed and jump power to default",
        Callback = function()
            ForestUI:SetWalkSpeed(16)
            ForestUI:SetJumpPower(50)
            Options.WalkSpeed:SetValue(16)
            Options.JumpPower:SetValue(50)
        end
    })

    CharacterSection:AddButton({
        Title = "Respawn",
        Description = "Force respawn your character",
        Callback = function()
            local H = ForestUI:GetHumanoid()
            if H then
                H.Health = 0
            end
        end
    })

    CharacterSection:AddButton({
        Title = "Teleport to Spawn",
        Description = "TP to the nearest spawn point",
        Callback = function()
            ForestUI:TeleportToSpawn()
        end
    })

    local ToolSection = Tabs.Player:AddSection("Tools")

    ToolSection:AddToggle("AutoEquip", {
        Title = "Auto-Equip Tool",
        Description = "Auto-equip the first tool in backpack",
        Default = false,
        Callback = function(Value)
            if Value then
                local Tool = ForestUI:GetTool()
                if not Tool then
                    ForestUI:EquipTool(".")  
                end
            end
        end
    })

    ToolSection:AddButton({
        Title = "Unequip Tool",
        Description = "Put away current tool",
        Callback = function()
            ForestUI:UnequipTool()
        end
    })
end

-- ==================== TELEPORT ====================
do
    local TPSection = Tabs.Teleport:AddSection("Player Teleport")

    TPSection:AddInput("TPPlayerInput", {
        Title = "Player Name",
        Description = "Enter a player name to teleport to",
        Default = "",
        Placeholder = "Username or display name...",
        Numeric = false,
        Finished = false,
        Callback = function(Value)
            if Value ~= "" then
                ForestUI:TeleportToPlayer(Value)
            end
        end
    })

    local PlayerDropdown = TPSection:AddDropdown("TPDropdown", {
        Title = "Teleport To Player",
        Description = "Select a player from the list",
        Values = ForestUI:GetPlayers(),
        Multi = false,
        Default = 1,
        Callback = function(Value)
            ForestUI:TeleportToPlayer(Value)
        end
    })

    TPSection:AddButton({
        Title = "Refresh Player List",
        Description = "Update the dropdown with current players",
        Callback = function()
            Options.TPDropdown:SetValues(ForestUI:GetPlayers())
        end
    })

    local CoordSection = Tabs.Teleport:AddSection("Coordinates")

    CoordSection:AddButton({
        Title = "Get My Position",
        Description = "Copy your current coordinates",
        Callback = function()
            local Pos = ForestUI:GetPosition()
            local Text = string.format("{X = %.1f, Y = %.1f, Z = %.1f}", Pos.X, Pos.Y, Pos.Z)
            ForestUI:CopyToClipboard(Text)
        end
    })

    CoordSection:AddInput("CoordInput", {
        Title = "Teleport to Coordinates",
        Description = "Enter X, Y, Z separated by commas",
        Default = "",
        Placeholder = "X, Y, Z",
        Numeric = false,
        Finished = false,
        Callback = function(Value)
            local Args = string.split(Value, ",")
            if #Args >= 3 then
                local X, Y, Z = tonumber(Args[1]), tonumber(Args[2]), tonumber(Args[3])
                if X and Y and Z then
                    ForestUI:TeleportToPosition(Vector3.new(X, Y, Z))
                end
            end
        end
    })
end

-- ==================== COMBAT ====================
do
    local AimSection = Tabs.Combat:AddSection("Aimbot")

    AimSection:AddToggle("Aimbot", {
        Title = "Aimbot",
        Description = "Lock aim to nearest player",
        Default = false,
        Callback = function(Value)
            -- Placeholder for aimbot
            if Value then
                ForestUI:Notify({Title = "Forest UI", Content = "Aimbot enabled (placeholder)", Duration = 3})
            end
        end
    })

    AimSection:AddSlider("AimFOV", {
        Title = "Aim FOV",
        Description = "Field of view for aimbot",
        Default = 120,
        Min = 30,
        Max = 360,
        Rounding = 0,
        Callback = function() end
    })

    AimSection:AddToggle("AimTeam", {
        Title = "Ignore Teammates",
        Description = "Don't aim at your own team",
        Default = true,
        Callback = function() end
    })

    local HitSection = Tabs.Combat:AddSection("Hitbox Expander")

    HitSection:AddToggle("HitboxExpand", {
        Title = "Hitbox Expander",
        Description = "Expand player hitboxes",
        Default = false,
        Callback = function(Value)
            if Value then
                for _, Player in ipairs(game.Players:GetPlayers()) do
                    if Player ~= game.Players.LocalPlayer and Player.Character then
                        local HRP = Player.Character:FindFirstChild("HumanoidRootPart")
                        if HRP then
                            HRP.Size = Vector3.new(10, 10, 10)
                            HRP.Transparency = 0.7
                            HRP.BrickColor = BrickColor.new("Bright green")
                        end
                    end
                end
            else
                for _, Player in ipairs(game.Players:GetPlayers()) do
                    if Player ~= game.Players.LocalPlayer and Player.Character then
                        local HRP = Player.Character:FindFirstChild("HumanoidRootPart")
                        if HRP then
                            HRP.Size = Vector3.new(2, 2, 1)
                            HRP.Transparency = 1
                        end
                    end
                end
            end
        end
    })

    HitSection:AddSlider("HitboxSize", {
        Title = "Hitbox Size",
        Description = "Size of expanded hitboxes",
        Default = 10,
        Min = 5,
        Max = 50,
        Rounding = 0,
        Callback = function() end
    })
end

-- ==================== VISUALS ====================
do
    local ESPSection = Tabs.Visuals:AddSection("ESP")

    ESPSection:AddToggle("TeamESP", {
        Title = "Team ESP",
        Description = "Highlight players by team color",
        Default = false,
        Callback = function(Value)
            ForestUI:ToggleTeamESP(Value)
        end
    })

    ESPSection:AddColorpicker("ESPColor", {
        Title = "ESP Color",
        Description = "Color for ESP highlights",
        Default = Color3.fromRGB(16, 185, 129),
        Callback = function(Value)
            for Player, ESP in pairs(ForestUI.ESPObjects) do
                ESP.FillColor = Value
                ESP.OutlineColor = Value
            end
        end
    })

    local NametagSection = Tabs.Visuals:AddSection("Nametags")

    NametagSection:AddToggle("Nametags", {
        Title = "Show Nametags",
        Description = "Display nametags above players",
        Default = false,
        Callback = function(Value)
            if Value then
                for _, Player in ipairs(game.Players:GetPlayers()) do
                    if Player ~= game.Players.LocalPlayer then
                        ForestUI:AddNametag(Player)
                    end
                end
            else
                ForestUI:ClearNametags()
            end
        end
    })

    local WorldSection = Tabs.Visuals:AddSection("World")

    WorldSection:AddToggle("Fullbright", {
        Title = "Fullbright",
        Description = "Max brightness everywhere",
        Default = false,
        Callback = function(Value)
            if Value then
                game.Lighting.Brightness = 2
                game.Lighting.ClockTime = 14
                game.Lighting.FogEnd = 100000
                game.Lighting.GlobalShadows = false
            else
                game.Lighting.Brightness = 0
                game.Lighting.ClockTime = 14
                game.Lighting.FogEnd = 100000
                game.Lighting.GlobalShadows = true
            end
        end
    })

    WorldSection:AddSlider("FOV", {
        Title = "Camera FOV",
        Description = "Change field of view",
        Default = 70,
        Min = 30,
        Max = 120,
        Rounding = 0,
        Callback = function(Value)
            workspace.CurrentCamera.FieldOfView = Value
        end
    })

    WorldSection:AddToggle("NoFog", {
        Title = "Remove Fog",
        Description = "Remove all fog effects",
        Default = false,
        Callback = function(Value)
            game.Lighting.FogEnd = Value and 100000 or 10000
            game.Lighting.FogStart = Value and 0 or 0
        end
    })
end

-- ==================== SERVER ====================
do
    local ServerSection = Tabs.Server:AddSection("Server Actions")

    ServerSection:AddButton({
        Title = "Server Hop",
        Description = "Join a different server",
        Callback = function()
            ForestUI:ServerHop()
        end
    })

    ServerSection:AddButton({
        Title = "Rejoin Server",
        Description = "Rejoin the current server",
        Callback = function()
            ForestUI:Rejoin()
        end
    })

    ServerSection:AddButton({
        Title = "Copy Server ID",
        Description = "Copy the server join code",
        Callback = function()
            ForestUI:CopyServerId()
        end
    })

    ServerSection:AddButton({
        Title = "Server Info",
        Description = "Show detailed server information",
        Callback = function()
            ForestUI:ServerInfo()
        end
    })

    local AntiSection = Tabs.Server:AddSection("Anti-Detection")

    AntiSection:AddToggle("AntiAfk", {
        Title = "Anti-AFK",
        Description = "Prevents being kicked for idling",
        Default = false,
        Callback = function(Value)
            ForestUI:ToggleAntiAfk(Value)
        end
    })

    local InfoSection = Tabs.Server:AddSection("Server Info")

    InfoSection:AddParagraph({
        Title = "Place ID",
        Content = tostring(game.PlaceId)
    })

    InfoSection:AddParagraph({
        Title = "Server ID",
        Content = game.JobId:sub(1, 20) .. "..."
    })

    InfoSection:AddParagraph({
        Title = "Players",
        Content = #game.Players:GetPlayers() .. "/" .. game.Players.MaxPlayers
    })

    InfoSection:AddButton({
        Title = "Copy Full Server ID",
        Callback = function()
            ForestUI:CopyToClipboard(game.JobId)
        end
    })

    InfoSection:AddButton({
        Title = "Copy Full Place ID",
        Callback = function()
            ForestUI:CopyToClipboard(tostring(game.PlaceId))
        end
    })
end

-- ==================== MISC ====================
do
    local ClipboardSection = Tabs.Misc:AddSection("Clipboard")

    ClipboardSection:AddInput("ClipboardInput", {
        Title = "Clipboard",
        Description = "Type text to copy",
        Default = "",
        Placeholder = "Type here...",
        Numeric = false,
        Finished = false,
        Callback = function(Value)
            if Value ~= "" then
                ForestUI:CopyToClipboard(Value)
            end
        end
    })

    ClipboardSection:AddButton({
        Title = "Read Clipboard",
        Description = "Read from clipboard",
        Callback = function()
            local Content = ForestUI:ReadClipboard()
            if Content and Content ~= "" then
                ForestUI:Notify({
                    Title = "Clipboard",
                    Content = Content,
                    Duration = 8,
                })
            end
        end
    })

    local ExecuteSection = Tabs.Misc:AddSection("Quick Execute")

    ExecuteSection:AddButton({
        Title = "Loadstring Helper",
        Description = "Execute a script from clipboard",
        Callback = function()
            local Script = ForestUI:ReadClipboard()
            if Script and Script ~= "" then
                local Success, Err = pcall(loadstring, Script)
                if not Success then
                    ForestUI:Notify({
                        Title = "Forest UI",
                        Content = "Execution error: " .. tostring(Err),
                        Duration = 5,
                    })
                end
            end
        end
    })

    local ExtraSection = Tabs.Misc:AddSection("Extra")

    ExtraSection:AddButton({
        Title = "Rejoin",
        Description = "Rejoin the current server",
        Callback = function()
            ForestUI:Rejoin()
        end
    })

    ExtraSection:AddButton({
        Title = "Server Hop",
        Description = "Join a different server",
        Callback = function()
            ForestUI:ServerHop()
        end
    })

    ExtraSection:AddButton({
        Title = "Destroy UI",
        Description = "Fully unload Forest UI",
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

-- ==================== CHANGELOG ====================
do
    local ChangeSection = Tabs.Changelog:AddSection("Version History")

    ChangeSection:AddParagraph({
        Title = "v2.0.0 - Feature Update",
        Content = "Added watermark, loading screen, server utilities (ServerHop, Rejoin, Anti-AFK), player utilities (WalkSpeed, JumpPower, HipHeight, Teleport), ESP system, nametags, clipboard manager, performance monitor, auto-update checker, and more."
    })

    ChangeSection:AddParagraph({
        Title = "v1.1.0 - Updated",
        Content = "Added Forest UI branding, RightShift minimize, theme selector, changelog tab, credits tab, and placeholder feature elements."
    })

    ChangeSection:AddParagraph({
        Title = "v1.0.0 - Initial Release",
        Content = "Forest UI created with emerald/forest green theme. Features include Dashboard, Settings, Config saving, and all standard UI elements."
    })
end

-- ==================== CREDITS ====================
do
    local CreditsSection = Tabs.Credits:AddSection("Credits")

    CreditsSection:AddParagraph({
        Title = "Original Library",
        Content = "Fluent by dawid-scripts (MIT License)"
    })

    CreditsSection:AddParagraph({
        Title = "Forest UI",
        Content = "grapegt8-lgtm"
    })

    CreditsSection:AddParagraph({
        Title = "Animation Library",
        Content = "Flipper by Roblox"
    })

    CreditsSection:AddParagraph({
        Title = "Icons",
        Content = "Lucide Icons"
    })

    CreditsSection:AddParagraph({
        Title = "Community",
        Content = "Thanks to everyone using Forest UI!"
    })
end

-- ==================== SETTINGS ====================
do
    InterfaceManager:SetLibrary(ForestUI)
    SaveManager:SetLibrary(ForestUI)

    SaveManager:IgnoreThemeSettings()
    SaveManager:SetIgnoreIndexes({})

    InterfaceManager:SetFolder("ForestUI")
    SaveManager:SetFolder("ForestUI/specific-game")

    InterfaceManager:BuildInterfaceSection(Tabs.Settings)
    SaveManager:BuildConfigSection(Tabs.Settings)
end

-- Auto-check updates on load
task.spawn(function()
    task.wait(5)
    pcall(function()
        ForestUI:CheckForUpdates()
    end)
end)

Window:SelectTab(1)

ForestUI:Notify({
    Title = "Forest UI",
    Content = "Loaded successfully! v" .. ForestUI.Version,
    Duration = 5
})

SaveManager:LoadAutoloadConfig()
