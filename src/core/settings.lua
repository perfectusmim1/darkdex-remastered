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
			ScaleType = 0 -- 0 Full Name Shown, 1 Equal Halves
		},
		Theme = {
			_Recurse = true,
			Main1 = rgb(30,30,36),
			Main2 = rgb(22,22,28),
			Outline1 = rgb(38,38,46), -- Mainly frames
			Outline2 = rgb(56,56,66), -- Mainly button
			Outline3 = rgb(24,24,30), -- Mainly textbox
			TextBox = rgb(30,30,38),
			Menu = rgb(26,26,32),
			ListSelection = rgb(10,132,255),
			Button = rgb(42,42,52),
			ButtonHover = rgb(58,60,72),
			ButtonPress = rgb(30,30,38),
			Highlight = rgb(74,78,92),
			Text = rgb(236,236,240),
			PlaceholderText = rgb(120,124,136),
			Important = rgb(255,80,86),
			ExplorerIconMap = "",
			MiscIconMap = "",
			Syntax = {
				Text = rgb(204,204,204),
				Background = rgb(36,36,36),
				Selection = rgb(255,255,255),
				SelectionBack = rgb(11,90,175),
				Operator = rgb(204,204,204),
				Number = rgb(255,198,0),
				String = rgb(173,241,149),
				Comment = rgb(102,102,102),
				Keyword = rgb(248,109,124),
				Error = rgb(255,0,0),
				FindBackground = rgb(141,118,0),
				MatchingWord = rgb(85,85,85),
				BuiltIn = rgb(132,214,247),
				CurrentLine = rgb(45,50,65),
				LocalMethod = rgb(253,251,172),
				LocalProperty = rgb(97,161,241),
				Nil = rgb(255,198,0),
				Bool = rgb(255,198,0),
				Function = rgb(248,109,124),
				Local = rgb(248,109,124),
				Self = rgb(248,109,124),
				FunctionName = rgb(253,251,172),
				Bracket = rgb(204,204,204)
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

