local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local StarterGui = game:GetService("StarterGui")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local Teams = game:GetService("Teams")

local Root = script
local Creator = require(Root.Creator)
local ElementsTable = require(Root.Elements)
local Acrylic = require(Root.Acrylic)
local Components = Root.Components
local NotificationModule = require(Components.Notification)

local New = Creator.New

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end
local GUI = New("ScreenGui", {
	Parent = RunService:IsStudio() and LocalPlayer.PlayerGui or game:GetService("CoreGui"),
})
ProtectGui(GUI)
NotificationModule:Init(GUI)

local Library = {
	Version = "2.0.0",

	OpenFrames = {},
	Options = {},
	Themes = require(Root.Themes).Names,

	Window = nil,
	WindowFrame = nil,
	Unloaded = false,

	Theme = "Forest",
	DialogOpen = false,
	UseAcrylic = false,
	Acrylic = false,
	Transparency = true,
	MinimizeKeybind = nil,
	MinimizeKey = Enum.KeyCode.RightShift,

	GUI = GUI,

	Watermark = nil,
	WatermarkEnabled = false,
	LoadingScreen = nil,
	AntiAfkConnection = nil,
}

function Library:SafeCallback(Function, ...)
	if not Function then
		return
	end

	local Success, Event = pcall(Function, ...)
	if not Success then
		local _, i = Event:find(":%d+: ")

		if not i then
			return Library:Notify({
				Title = "Forest UI",
				Content = "Callback error",
				SubContent = Event,
				Duration = 5,
			})
		end

		return Library:Notify({
			Title = "Forest UI",
			Content = "Callback error",
			SubContent = Event:sub(i + 1),
			Duration = 5,
		})
	end
end

function Library:Round(Number, Factor)
	if Factor == 0 then
		return math.floor(Number)
	end
	Number = tostring(Number)
	return Number:find("%.") and tonumber(Number:sub(1, Number:find("%.") + Factor)) or Number
end

local Icons = require(Root.Icons).assets
function Library:GetIcon(Name)
	if Name ~= nil and Icons["lucide-" .. Name] then
		return Icons["lucide-" .. Name]
	end
	return nil
end

local Elements = {}
Elements.__index = Elements
Elements.__namecall = function(Table, Key, ...)
	return Elements[Key](...)
end

for _, ElementComponent in ipairs(ElementsTable) do
	Elements["Add" .. ElementComponent.__type] = function(self, Idx, Config)
		ElementComponent.Container = self.Container
		ElementComponent.Type = self.Type
		ElementComponent.ScrollFrame = self.ScrollFrame
		ElementComponent.Library = Library

		return ElementComponent:New(Idx, Config)
	end
end

Library.Elements = Elements

function Library:CreateWindow(Config)
	assert(Config.Title, "Window - Missing Title")

	if Library.Window then
		print("You cannot create more than one window.")
		return
	end

	Library.MinimizeKey = Config.MinimizeKey or Enum.KeyCode.RightShift
	Library.UseAcrylic = Config.Acrylic or false
	Library.Acrylic = Config.Acrylic or false
	Library.Theme = Config.Theme or "Forest"
	if Config.Acrylic then
		Acrylic.init()
	end

	local Window = require(Components.Window)({
		Parent = GUI,
		Size = Config.Size,
		Title = Config.Title,
		SubTitle = Config.SubTitle,
		TabWidth = Config.TabWidth,
	})

	Library.Window = Window
	Library:SetTheme(Config.Theme)

	return Window
end

function Library:SetTheme(Value)
	if Library.Window and table.find(Library.Themes, Value) then
		Library.Theme = Value
		Creator.UpdateTheme()
	end
end

function Library:Destroy()
	if Library.Window then
		Library.Unloaded = true
		if Library.UseAcrylic then
			Library.Window.AcrylicPaint.Model:Destroy()
		end
		if Library.Watermark then
			pcall(function() Library.Watermark:Destroy() end)
		end
		if Library.AntiAfkConnection then
			Library.AntiAfkConnection:Disconnect()
		end
		Creator.Disconnect()
		Library.GUI:Destroy()
	end
end

function Library:ToggleAcrylic(Value)
	if Library.Window then
		if Library.UseAcrylic then
			Library.Acrylic = Value
			Library.Window.AcrylicPaint.Model.Transparency = Value and 0.98 or 1
			if Value then
				Acrylic.Enable()
			else
				Acrylic.Disable()
			end
		end
	end
end

function Library:ToggleTransparency(Value)
	if Library.Window then
		Library.Window.AcrylicPaint.Frame.Background.BackgroundTransparency = Value and 0.35 or 0
	end
end

function Library:Notify(Config)
	return NotificationModule:New(Config)
end

-- ===== WATERMARK =====
function Library:ToggleWatermark(Enabled)
	Library.WatermarkEnabled = Enabled

	if Library.Watermark then
		Library.Watermark.Visible = Enabled
	end

	if not Enabled then
		return
	end

	if Library.Watermark then
		return
	end

	local Watermark = New("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		AutomaticSize = Enum.AutomaticSize.X,
		Height = UDim2.new(0, 28, 0, 0),
		BackgroundTransparency = 0.3,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Parent = GUI,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		New("UIStroke", {
			Thickness = 1,
			Color = Color3.fromRGB(16, 185, 129),
			Transparency = 0.5,
		}),
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 5),
			PaddingBottom = UDim.new(0, 5),
		}),
		New("TextLabel", {
			Name = "Label",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
			TextSize = 11,
			TextColor3 = Color3.fromRGB(16, 185, 129),
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
	})

	Library.Watermark = Watermark

	task.spawn(function()
		while not Library.Unloaded do
			task.wait(0.5)
			if Library.Watermark and Library.WatermarkEnabled then
				local FPS = math.floor(1 / RunService.RenderStepped:Wait())
				local Ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
				local Players = #game.Players:GetPlayers()
				local MaxPlayers = game.Players.MaxPlayers

				local ServerName = game.PlaceId .. " | " .. game.JobId:sub(1, 8)
				local Text = string.format(
					"Forest UI v%s  |  %s  |  %d FPS  |  %dms  |  %d/%d Players",
					Library.Version,
					LocalPlayer.Name,
					FPS,
					Ping,
					Players,
					MaxPlayers
				)

				Library.Watermark.Label.Text = Text
				Library.Watermark.Size = UDim2.new(0, Library.Watermark.Label.TextBounds.X + 20, 0, 28)
			end
		end
	end)
end

-- ===== LOADING SCREEN =====
function Library:ShowLoadingScreen(Config)
	Config = Config or {}
	local Duration = Config.Duration or 2.5
	local SubTitle = Config.SubTitle or "Loading..."

	local LoadingGui = New("ScreenGui", {
		Parent = RunService:IsStudio() and LocalPlayer.PlayerGui or game:GetService("CoreGui"),
		DisplayOrder = 100,
	})
	ProtectGui(LoadingGui)

	local Background = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0,
		Parent = LoadingGui,
	})

	local TitleLabel = New("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.new(0.8, 0, 0, 40),
		BackgroundTransparency = 1,
		Text = "Forest UI",
		FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold),
		TextSize = 36,
		TextColor3 = Color3.fromRGB(16, 185, 129),
		TextTransparency = 1,
		Parent = Background,
	})

	local SubLabel = New("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.new(0.8, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = SubTitle,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular),
		TextSize = 14,
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextTransparency = 1,
		Parent = Background,
	})

	local ProgressBarBG = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.62),
		Size = UDim2.new(0.3, 0, 0, 4),
		BackgroundColor3 = Color3.fromRGB(40, 40, 40),
		BackgroundTransparency = 1,
		Parent = Background,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	local ProgressBar = New("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(16, 185, 129),
		BackgroundTransparency = 1,
		Parent = ProgressBarBG,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	local VersionLabel = New("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.7),
		Size = UDim2.new(0.8, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = "v" .. Library.Version,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular),
		TextSize = 11,
		TextColor3 = Color3.fromRGB(120, 120, 120),
		TextTransparency = 1,
		Parent = Background,
	})

	TweenService:Create(TitleLabel, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
	task.wait(0.2)
	TweenService:Create(SubLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
	task.wait(0.1)
	TweenService:Create(ProgressBarBG, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.3}):Play()
	TweenService:Create(ProgressBar, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(VersionLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
	task.wait(0.2)

	local StartTick = tick()
	TweenService:Create(ProgressBar, TweenInfo.new(Duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.new(1, 0, 1, 0)
	}):Play()

	task.wait(Duration)

	TweenService:Create(TitleLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
	TweenService:Create(SubLabel, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
	TweenService:Create(ProgressBar, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
	TweenService:Create(ProgressBarBG, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
	TweenService:Create(VersionLabel, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
	TweenService:Create(Background, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()

	task.wait(0.6)
	LoadingGui:Destroy()
end

-- ===== SERVER UTILITIES =====
function Library:GetServerId()
	return game.JobId
end

function Library:GetPlaceId()
	return game.PlaceId
end

function Library:GetPlayerCount()
	return #game.Players:GetPlayers(), game.Players.MaxPlayers
end

function Library:GetServerType()
	if game.PlaceId == 2753915549 then
		return "Blox Fruits"
	elseif game.PlaceId == 4441596156 then
		return "Blox Fruits (New)"
	else
		return "Game " .. tostring(game.PlaceId)
	end
end

function Library:CopyServerId()
	if setclipboard then
		setclipboard(game.JobId)
	elseif (syn and syn.clipboard) then
		syn.clipboard.set(game.JobId)
	end
	Library:Notify({
		Title = "Forest UI",
		Content = "Server ID copied to clipboard!",
		Duration = 3,
	})
end

function Library:ServerHop()
	Library:Notify({
		Title = "Forest UI",
		Content = "Searching for a new server...",
		Duration = 3,
	})

	local Success, Err = pcall(function()
		local Servers = HttpService:JSONDecode(game:HttpGet(
			"https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"
		))

		if Servers and Servers.data then
			for _, Server in ipairs(Servers.data) do
				if Server.id ~= game.JobId and Server.playing < Server.maxPlayers then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, Server.id, LocalPlayer)
					return
				end
			end
		end

		Library:Notify({
			Title = "Forest UI",
			Content = "No alternative servers found. Try again later.",
			Duration = 5,
		})
	end)

	if not Success then
		Library:Notify({
			Title = "Forest UI",
			Content = "Server hop failed: " .. tostring(Err),
			Duration = 5,
		})
	end
end

function Library:Rejoin()
	local Success, Err = pcall(function()
		TeleportService:Teleport(game.PlaceId, LocalPlayer)
	end)

	if not Success then
		Library:Notify({
			Title = "Forest UI",
			Content = "Rejoin failed: " .. tostring(Err),
			Duration = 5,
		})
	end
end

function Library:ServerInfo()
	local Info = {
		ServerId = game.JobId,
		PlaceId = tostring(game.PlaceId),
		Players = #game.Players:GetPlayers() .. "/" .. game.Players.MaxPlayers,
		ServerAge = math.floor(workspace.DistributedGameTime / 60) .. " min",
	}

	local Content = ""
	for Key, Value in pairs(Info) do
		Content = Content .. Key .. ": " .. Value .. "\n"
	end

	Library:Notify({
		Title = "Server Info",
		Content = Content,
		Duration = 8,
	})
end

-- ===== ANTI-AFK =====
function Library:ToggleAntiAfk(Enabled)
	if Library.AntiAfkConnection then
		Library.AntiAfkConnection:Disconnect()
		Library.AntiAfkConnection = nil
	end

	if Enabled then
		local VirtualUser = game:GetService("VirtualUser")
		Library.AntiAfkConnection = LocalPlayer.Idled:Connect(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
		Library:Notify({
			Title = "Forest UI",
			Content = "Anti-AFK enabled",
			Duration = 3,
		})
	else
		Library:Notify({
			Title = "Forest UI",
			Content = "Anti-AFK disabled",
			Duration = 3,
		})
	end
end

-- ===== AUTO-UPDATE CHECKER =====
function Library:CheckForUpdates()
	local Success, Result = pcall(function()
		return HttpService:JSONDecode(game:HttpGet(
			"https://api.github.com/repos/grapegt8-lgtm/Forest-UI/releases/latest"
		))
	end)

	if Success and Result then
		local LatestVersion = Result.tag_name or Result.name
		if LatestVersion and LatestVersion ~= Library.Version then
			Library:Notify({
				Title = "Forest UI",
				Content = "Update available: " .. LatestVersion .. " (current: " .. Library.Version .. ")",
				Duration = 10,
			})
			return true, LatestVersion
		else
			Library:Notify({
				Title = "Forest UI",
				Content = "You're up to date! (v" .. Library.Version .. ")",
				Duration = 4,
			})
			return false
		end
	end

	Library:Notify({
		Title = "Forest UI",
		Content = "Could not check for updates",
		Duration = 4,
	})
	return false
end

-- ===== CLIPBOARD =====
function Library:CopyToClipboard(Text)
	if setclipboard then
		setclipboard(Text)
	elseif (syn and syn.clipboard) then
		syn.clipboard.set(Text)
	elseif (writeclipboard) then
		writeclipboard(Text)
	end
	Library:Notify({
		Title = "Forest UI",
		Content = "Copied to clipboard!",
		Duration = 3,
	})
end

function Library:ReadClipboard()
	if getclipboard then
		return getclipboard()
	elseif (syn and syn.clipboard) then
		return syn.clipboard.get()
	elseif (readclipboard) then
		return readclipboard()
	end
	return ""
end

-- ===== PERFORMANCE MONITOR =====
function Library:GetFps()
	return math.floor(1 / RunService.RenderStepped:Wait())
end

function Library:GetPing()
	return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
end

function Library:GetMemory()
	return math.floor(stats():GetMemoryUsageMb())
end

-- ===== CHARACTER UTILITIES =====
function Library:GetCharacter()
	return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

function Library:GetHumanoid()
	local Char = Library:GetCharacter()
	return Char and Char:FindFirstChildOfClass("Humanoid")
end

function Library:GetHumanoidRootPart()
	local Char = Library:GetCharacter()
	return Char and Char:FindFirstChild("HumanoidRootPart")
end

function Library:SetWalkSpeed(Speed)
	local H = Library:GetHumanoid()
	if H then
		H.WalkSpeed = Speed
	end
end

function Library:SetJumpPower(Power)
	local H = Library:GetHumanoid()
	if H then
		H.JumpPower = Power
	end
end

function Library:SetHipHeight(Height)
	local H = Library:GetHumanoid()
	if H then
		H.HipHeight = Height
	end
end

function Library:TeleportToPosition(Position)
	local Root = Library:GetHumanoidRootPart()
	if Root then
		Root.CFrame = CFrame.new(Position)
	end
end

function Library:TeleportToPlayer(PlayerName)
	for _, Player in ipairs(game.Players:GetPlayers()) do
		if Player.Name:lower():find(PlayerName:lower()) or Player.DisplayName:lower():find(PlayerName:lower()) then
			local TheirChar = Player.Character
			local MyRoot = Library:GetHumanoidRootPart()
			if TheirChar and TheirChar:FindFirstChild("HumanoidRootPart") and MyRoot then
				MyRoot.CFrame = TheirChar.HumanoidRootPart.CFrame + Vector3.new(3, 0, 0)
				Library:Notify({
					Title = "Forest UI",
					Content = "Teleported to " .. Player.Name,
					Duration = 3,
				})
				return true
			end
		end
	end
	Library:Notify({
		Title = "Forest UI",
		Content = "Player not found",
		Duration = 3,
	})
	return false
end

function Library:GetPlayers()
	local PlayerList = {}
	for _, Player in ipairs(game.Players:GetPlayers()) do
		table.insert(PlayerList, Player.Name)
	end
	return PlayerList
end

function Library:GetMyTeam()
	return LocalPlayer.Team and LocalPlayer.Team.Name or "No Team"
end

-- ===== INVENTORY =====
function Library:GetTool()
	local Char = Library:GetCharacter()
	if Char then
		return Char:FindFirstChildOfClass("Tool")
	end
	return nil
end

function Library:EquipTool(ToolName)
	for _, Tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
		if Tool:IsA("Tool") and Tool.Name:lower():find(ToolName:lower()) then
			local H = Library:GetHumanoid()
			if H then
				H:EquipTool(Tool)
			end
			return true
		end
	end
	return false
end

function Library:UnequipTool()
	local H = Library:GetHumanoid()
	if H then
		H:UnequipTools()
	end
end

-- ===== ESP (Basic) =====
Library.ESPObjects = {}

function Library:AddESP(Player, Color)
	if Library.ESPObjects[Player] then
		return
	end

	Color = Color or Color3.fromRGB(16, 185, 129)

	local Highlight = Instance.new("Highlight")
	Highlight.Name = "ForestESP"
	Highlight.FillColor = Color
	Highlight.OutlineColor = Color
	Highlight.FillTransparency = 0.7
	Highlight.OutlineTransparency = 0
	Highlight.Adornee = Player.Character
	Highlight.Parent = GUI

	Library.ESPObjects[Player] = Highlight
end

function Library:RemoveESP(Player)
	if Library.ESPObjects[Player] then
		Library.ESPObjects[Player]:Destroy()
		Library.ESPObjects[Player] = nil
	end
end

function Library:ClearESP()
	for Player, ESP in pairs(Library.ESPObjects) do
		ESP:Destroy()
	end
	Library.ESPObjects = {}
end

function Library:ToggleTeamESP(Enabled)
	Library:ClearESP()

	if Enabled then
		for _, Player in ipairs(game.Players:GetPlayers()) do
			if Player ~= LocalPlayer and Player.Team then
				Library:AddESP(Player, Player.Team.TeamColor.Color)
			end
		end

		game.Players.PlayerAdded:Connect(function(Player)
			Player:GetPropertyChangedSignal("Team"):Connect(function()
				if Library.ESPObjects[Player] then
					Library:RemoveESP(Player)
				end
				if Player.Team then
					Library:AddESP(Player, Player.Team.TeamColor.Color)
				end
			end)
		end)
	end
end

-- ===== TELEPORT UTILITIES =====
function Library:TeleportToSpawn()
	local Char = Library:GetCharacter()
	if Char then
		local Spawn = workspace:FindFirstChildOfClass("SpawnLocation")
		if Spawn then
			Char:SetPrimaryPartCFrame(Spawn.CFrame + Vector3.new(0, 3, 0))
		else
			Char:SetPrimaryPartCFrame(CFrame.new(0, 50, 0))
		end
	end
end

function Library:GetPosition()
	local Root = Library:GetHumanoidRootPart()
	return Root and Root.Position or Vector3.new(0, 0, 0)
end

function Library:GetCFrame()
	local Root = Library:GetHumanoidRootPart()
	return Root and Root.CFrame or CFrame.new()
end

-- ===== NAMETAGS =====
Library.NametagObjects = {}

function Library:AddNametag(Player, Text, Color)
	if Library.NametagObjects[Player] then
		Library:RemoveNametag(Player)
	end

	Color = Color or Color3.fromRGB(16, 185, 129)

	local Billboard = Instance.new("BillboardGui")
	Billboard.Name = "ForestNametag"
	Billboard.Size = UDim2.new(0, 200, 0, 40)
	Billboard.StudsOffset = Vector3.new(0, 3, 0)
	Billboard.AlwaysOnTop = true
	Billboard.Adornee = Player.Character and Player.Character:FindFirstChild("Head")
	Billboard.Parent = GUI

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, 0, 1, 0)
	Label.BackgroundTransparency = 1
	Label.Text = Text or Player.Name
	Label.TextColor3 = Color
	Label.TextStrokeTransparency = 0.5
	Label.TextStrokeColor3 = Color3.new(0, 0, 0)
	Label.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
	Label.TextSize = 14
	Label.Parent = Billboard

	Library.NametagObjects[Player] = Billboard
end

function Library:RemoveNametag(Player)
	if Library.NametagObjects[Player] then
		Library.NametagObjects[Player]:Destroy()
		Library.NametagObjects[Player] = nil
	end
end

function Library:ClearNametags()
	for Player, Tag in pairs(Library.NametagObjects) do
		Tag:Destroy()
	end
	Library.NametagObjects = {}
end

if getgenv then
	getgenv().ForestUI = Library
end

return Library
