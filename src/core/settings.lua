-- inject virutal env cuz why not
if game:GetService("RunService"):IsStudio() then
	if script:FindFirstChild("Modules"):FindFirstChild("VirtualFS") then
		for namefunc, func in require(script.Modules.VirtualFS) do
			getfenv()[namefunc] = func
			--print("Inserting "..namefunc)
		end
	end
end

local oldgame = oldgame or game

local isFsSupported = readfile and writefile and isfile and isfolder and listfiles and delfile and delfolder

-- Main vars
local Main, Explorer, Properties, ScriptViewer, Console, SaveInstance, ModelViewer--[[, SecretServicePanel]], DefaultSettings, Notebook, Serializer, Lib local ggv = getgenv or nil
local API, RMD

-- Default Settings
DefaultSettings = (function()
	local rgb = Color3.fromRGB	
	
	return {
		Explorer = {
			_Recurse = true,
			Sorting = true,
			TeleportToOffset = Vector3.new(0,0,0),
			ClickToRename = true,
			AutoUpdateSearch = true,
			AutoUpdateMode = 0, -- 0 Default, 1 no tree update, 2 no descendant events, 3 frozen
			PartSelectionBox = true,
			GuiSelectionBox = true,
			CopyPathUseGetChildren = true
		},
		Properties = {
			_Recurse = true,
			MaxConflictCheck = 50,
			ShowDeprecated = true,
			ShowHidden = false,
			ClearOnFocus = false,
			LoadstringInput = true,
			NumberRounding = 3,
			ShowAttributes = true,
			MaxAttributes = 50,
			ScaleType = 1 -- 0 Full Name Shown, 1 Equal/Fitted Halves (prevents right-edge overflow)
		},
		Theme = {
			_Recurse = true,
			Main1 = UI.Colors.Surface2,
			Main2 = UI.Colors.Surface1,
			Outline1 = UI.Colors.BezelMid,
			Outline2 = UI.Colors.Surface3,
			Outline3 = UI.Colors.Surface0,
			TextBox = UI.Colors.Surface0,
			Menu = UI.Colors.Surface2,
			ListSelection = UI.Colors.Accent,
			Button = UI.Colors.Surface3,
			ButtonHover = UI.Colors.SurfaceHover,
			ButtonPress = UI.Colors.SurfacePress,
			Highlight = UI.Colors.AccentSoft,
			Text = UI.Colors.Text,
			PlaceholderText = UI.Colors.TextMuted,
			Important = UI.Colors.Danger,
			ExplorerIconMap = "",
			MiscIconMap = "",
			Syntax = {
				Text = rgb(226,228,240),
				Background = UI.Colors.Surface0,
				Selection = rgb(255,255,255),
				SelectionBack = rgb(66,62,158),
				Operator = rgb(186,190,214),
				Number = rgb(246,196,92),
				String = rgb(138,228,166),
				Comment = rgb(104,108,132),
				Keyword = rgb(246,118,144),
				Error = rgb(246,84,96),
				FindBackground = rgb(126,102,30),
				MatchingWord = rgb(62,64,88),
				BuiltIn = rgb(124,206,252),
				CurrentLine = rgb(26,26,38),
				LocalMethod = rgb(252,226,142),
				LocalProperty = rgb(146,158,255),
				Nil = rgb(246,196,92),
				Bool = rgb(246,196,92),
				Function = rgb(246,118,144),
				Local = rgb(246,118,144),
				Self = rgb(246,118,144),
				FunctionName = rgb(252,226,142),
				Bracket = rgb(186,190,214)
			},
		},
		Window = {
			TitleOnMiddle = false,
			Transparency = 0
		},
		RemoteBlockWriteAttribute = false, -- writes attribute to remote instance if remote is blocked/unblocked
		AI = {
			_Recurse = true,
			ApiKey = "",
			ApiKeys = "", -- multiple keys, one per line
			Model = "gemini-3.6-flash",
			ThinkingLevel = "high",
			MaxOutputTokens = 32768,
			MaxIterations = math.huge,
			AllowExecuteScript = false, -- security: AI can run code
			AllowFireRemote = false, -- security: AI can fire remotes
			AllowSetProperty = false, -- security: AI can set properties
			AllowModifyInstances = false, -- security: AI can clone/destroy
			AllowTeleport = false, -- security: AI can teleport player
		},
		ClassIcon = "NewDark",
		UITheme = "ObsidianPurple", -- "ClassicBlue" | "ObsidianPurple"
		UIThemeVersion = 4,
		MCP = {
			_Recurse = true,
			Enabled = true,
			AutoConnect = true,
			Host = "127.0.0.1",
			Port = 17420,
			AuthToken = "",
			Preset = "Developer", -- "ReadOnly" | "Developer" | "FullAccess" | "Custom"
			Permissions = {
				_Recurse = true,
				Inspect = true,
				Decompile = true,
				Execute = true,
				Modify = true,
				Remotes = false,
				UIAuto = true,
				Files = false,
			},
		},
		-- What available icons:
		-- > Vanilla3
		-- > Old
		-- > NewDark
	}
end)()

-- Vars
local function deepCopySettings(t)
	local res = {}
	for k, v in pairs(t) do
		if type(v) == "table" then
			res[k] = deepCopySettings(v)
		else
			res[k] = v
		end
	end
	return res
end

local Settings = deepCopySettings(DefaultSettings)
local Apps = {}
local env = {}

local service = setmetatable({},{__index = function(self,name)
	local serv = cloneref(game:GetService(name))
	self[name] = serv
	return serv
end})
local plr = service.Players.LocalPlayer or service.Players.PlayerAdded:Wait()

local create = function(data)
	local insts = {}
	for i,v in pairs(data) do insts[v[1]] = Instance.new(v[2]) end

	for _,v in pairs(data) do
		for prop,val in pairs(v[3]) do
			if type(val) == "table" then
				insts[v[1]][prop] = insts[val[1]]
			else
				insts[v[1]][prop] = val
			end
		end
	end

	return insts[1]
end

local createSimple = function(class,props)
	local inst = Instance.new(class)
	for i,v in next,props do
		inst[i] = v
	end
	return inst
end

