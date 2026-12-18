--[[
	Save Instance App Module
	
	Revival of the old dex's Save Instance
]] 

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, SaveInstance, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	SaveInstance = Apps.SaveInstance
	Notebook = Apps.Notebook
end

local function main()
	local SaveInstance = {}
	local window, ListFrame
	local placeId = game.PlaceId
	local defaultFileName = "Place_" .. tostring(placeId) .. "_{TIMESTAMP}"
	local fileName = defaultFileName
	local Saving = false

	local function resolvePlaceNameAsync(onResolved)
		if not placeId or placeId == 0 then return end
		task.spawn(function()
			local placeName

			-- Primary: MarketplaceService (wrapped in pcall; may fail on Wave / execution-grant contexts)
			local ok, info = pcall(function()
				return service.MarketplaceService:GetProductInfo(placeId)
			end)
			if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
				placeName = info.Name
			end

			-- Fallback: Roblox Games API via executor HTTP (works even when MarketplaceService is blocked on Wave)
			if not placeName and env and env.request and game.GameId and game.GameId ~= 0 then
				local hOk, resp = pcall(env.request, {
					Url = "https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId),
					Method = "GET",
				})
				if hOk and type(resp) == "table" and resp.StatusCode == 200 and type(resp.Body) == "string" then
					local jOk, decoded = pcall(service.HttpService.JSONDecode, service.HttpService, resp.Body)
					local entry = jOk and type(decoded) == "table" and type(decoded.data) == "table" and decoded.data[1]
					if type(entry) == "table" and type(entry.name) == "string" and entry.name ~= "" then
						placeName = entry.name
					end
				end
			end

			if placeName then
				local safeName = (env and env.parsefile) and env.parsefile(placeName) or tostring(placeName):gsub("[*\\/:?\"<>|]+", ""):sub(1, 120)
				safeName = safeName:gsub("^%s+", ""):gsub("%s+$", "")
				if safeName ~= "" then
					fileName = "Place_" .. tostring(placeId) .. "_" .. safeName .. "_{TIMESTAMP}"
					if onResolved then
						onResolved(fileName)
					end
				end
			end
		end)
	end
	
	local SaveInstanceArgs = {
		Decompile = true,
		DecompileTimeout = 10,
		DecompileIgnore = {"Chat", "CoreGui", "CorePackages"},
		NilInstances = false,
		RemovePlayerCharacters = true,
		SavePlayers = false,
		MaxThreads = 3,
		ShowStatus = true,
		IgnoreDefaultProps = true,
		IsolateStarterPlayer = true
	}
	
	local function AddCheckbox(title, default)
		local row = Instance.new("Frame")
		row.BackgroundColor3 = UI.Colors.Surface2
		row.BorderSizePixel = 0
		row.Size = UDim2.new(1, 0, 0, 32)
		row.Parent = ListFrame
		UI.Corner(row, 8)
		UI.Pad(row, 10, 10, 0, 0)

		local checkbox = Lib.Checkbox.new(1)
		checkbox.Gui.Parent = row
		checkbox.Gui.AnchorPoint = Vector2.new(0, 0.5)
		checkbox.Gui.Position = UDim2.new(0, 0, 0.5, 0)
		checkbox.Gui.Size = UDim2.new(0, 18, 0, 18)

		local label = Lib.Label.new()
		label.Gui.Parent = row
		label.Gui.Position = UDim2.new(0, 28, 0, 0)
		label.Gui.Size = UDim2.new(1, -28, 1, 0)
		label.Gui.FontFace = UI.F_SEMI
		label.Gui.TextSize = 12
		label.Gui.Text = title
		label.Gui.TextTruncate = Enum.TextTruncate.AtEnd

		checkbox:SetState(default)
		return checkbox
	end
	
	local function AddTextbox(title, default, sizeX)
		default = tostring(default)
		local row = Instance.new("Frame")
		row.BackgroundColor3 = UI.Colors.Surface2
		row.BorderSizePixel = 0
		row.Size = UDim2.new(1, 0, 0, 34)
		row.Parent = ListFrame
		UI.Corner(row, 8)
		UI.Pad(row, 10, 10, 0, 0)

		local label = Lib.Label.new()
		label.Gui.Parent = row
		label.Gui.Position = UDim2.new(0, 0, 0, 0)
		label.Gui.Size = UDim2.new(0.48, -8, 1, 0)
		label.Gui.FontFace = UI.F_SEMI
		label.Gui.TextSize = 12
		label.Gui.Text = title
		label.Gui.TextTruncate = Enum.TextTruncate.AtEnd

		local inputWell = Instance.new("Frame")
		inputWell.BackgroundColor3 = UI.Colors.Surface0
		inputWell.BorderSizePixel = 0
		inputWell.AnchorPoint = Vector2.new(1, 0.5)
		inputWell.Position = UDim2.new(1, 0, 0.5, 0)
		inputWell.Size = UDim2.new(0.52, 0, 0, 24)
		inputWell.ClipsDescendants = true
		inputWell.Parent = row
		UI.Corner(inputWell, 6)

		local textbox = Instance.new("TextBox")
		textbox.BackgroundTransparency = 1
		textbox.BorderSizePixel = 0
		textbox.ClipsDescendants = true
		textbox.ClearTextOnFocus = false
		textbox.TextColor3 = UI.Colors.Text
		textbox.PlaceholderColor3 = UI.Colors.TextDim
		textbox.FontFace = UI.M_SEMI
		textbox.TextSize = 12
		textbox.TextXAlignment = Enum.TextXAlignment.Left
		textbox.Size = UDim2.new(1, -14, 1, 0)
		textbox.Position = UDim2.new(0, 7, 0, 0)
		textbox.Text = default
		textbox.Parent = inputWell
		UI.BindFocusWell(inputWell, textbox)

		return {TextBox = textbox}
	end
	
	SaveInstance.Init = function()
		window = Lib.Window.new()
		window:SetTitle("Save Instance")
		window:Resize(426, 424)
		SaveInstance.Window = window
		
		ListFrame = Instance.new("ScrollingFrame")
		ListFrame.Parent = window.GuiElems.Content
		ListFrame.Size = UDim2.new(1, 0, 1, -82)
		ListFrame.Position = UDim2.new(0, 0, 0, 0)
		ListFrame.BackgroundTransparency = 1
		ListFrame.CanvasSize = UDim2.new(0,0,0,0)
		ListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ListFrame.ScrollBarThickness = 5
		ListFrame.BottomImage = ""
		ListFrame.TopImage = ""
		ListFrame.ScrollBarImageColor3 = UI.Colors.SurfaceHover
		ListFrame.ScrollBarImageTransparency = 0.2
		ListFrame.ZIndex = 2
		ListFrame.BorderSizePixel = 0
		
		local ListLayout = Instance.new("UIListLayout")
		ListLayout.Parent = ListFrame
		ListLayout.Padding = UDim.new(0, 6)
		
		UI.Pad(ListFrame, 10, 12, 10, 10)
		
		-- Options
		
		local Decompile = AddCheckbox("Decompile Scripts (LocalScript and ModuleScript)", SaveInstanceArgs.Decompile)
		Decompile.OnInput:Connect(function()
			SaveInstanceArgs.Decompile = Decompile.Toggled
		end)
		
		local decompileTimeout = AddTextbox("Decompile Timeout (s)", SaveInstanceArgs.DecompileTimeout, 15)
		decompileTimeout.TextBox.FocusLost:Connect(function()
			local n = tonumber(decompileTimeout.TextBox.Text)
			if n and n > 0 then
				SaveInstanceArgs.DecompileTimeout = n
			else
				decompileTimeout.TextBox.Text = tostring(SaveInstanceArgs.DecompileTimeout)
			end
		end)
		
		local decompileThread = AddTextbox("Decompiler Max Threads", SaveInstanceArgs.MaxThreads, 15)
		decompileThread.TextBox.FocusLost:Connect(function()
			local n = tonumber(decompileThread.TextBox.Text)
			if n and n >= 1 then
				SaveInstanceArgs.MaxThreads = math.floor(n)
			else
				decompileThread.TextBox.Text = tostring(SaveInstanceArgs.MaxThreads)
			end
		end)
		
		local decompileIgnore = AddTextbox("Decompile Ignore", table.concat(SaveInstanceArgs.DecompileIgnore, ","), 50)
		decompileIgnore.TextBox.FocusLost:Connect(function()
			local inputText = decompileIgnore.TextBox.Text
			local finalList = {}
			for _, item in ipairs(string.split(inputText, ",")) do
				local trimmed = item:match("^%s*(.-)%s*$")
				if trimmed and trimmed ~= "" then
					finalList[#finalList + 1] = trimmed
				end
			end
			SaveInstanceArgs.DecompileIgnore = finalList
		end)

		
		local NilObj = AddCheckbox("Save Nil Instances", SaveInstanceArgs.NilInstances)
		NilObj.OnInput:Connect(function()
			SaveInstanceArgs.NilInstances = NilObj.Toggled
		end)

		local RemovePlayerChar = AddCheckbox("Remove Player Characters", SaveInstanceArgs.RemovePlayerCharacters)
		RemovePlayerChar.OnInput:Connect(function()
			SaveInstanceArgs.RemovePlayerCharacters = RemovePlayerChar.Toggled
		end)
		
		local SavePlayerObj = AddCheckbox("Save Player Instance", SaveInstanceArgs.SavePlayers)
		SavePlayerObj.OnInput:Connect(function()
			SaveInstanceArgs.SavePlayers = SavePlayerObj.Toggled
		end)
		
		local IsolateStarterPlr = AddCheckbox("Isolate StarterPlayer", SaveInstanceArgs.IsolateStarterPlayer)
		IsolateStarterPlr.OnInput:Connect(function()
			SaveInstanceArgs.IsolateStarterPlayer = IsolateStarterPlr.Toggled
		end)
		
		local IgnoreDefaultProps = AddCheckbox("Ignore Default Properties", SaveInstanceArgs.IgnoreDefaultProps)
		IgnoreDefaultProps.OnInput:Connect(function()
			SaveInstanceArgs.IgnoreDefaultProps = IgnoreDefaultProps.Toggled
		end)
		
		local ShowStat = AddCheckbox("Show Status", SaveInstanceArgs.ShowStatus)
		ShowStat.OnInput:Connect(function()
			SaveInstanceArgs.ShowStatus = ShowStat.Toggled
		end)
		
		
		-- Bottom action tray
		local actionTray = Instance.new("Frame")
		actionTray.BackgroundColor3 = UI.Colors.Surface2
		actionTray.BorderSizePixel = 0
		actionTray.Size = UDim2.new(1, 0, 0, 80)
		actionTray.Position = UDim2.new(0, 0, 1, -80)
		actionTray.Parent = window.GuiElems.Content

		local FilenameTextBox = Lib.ViewportTextBox.new()
		FilenameTextBox.Gui.Parent = actionTray
		FilenameTextBox.Size = UDim2.new(1, -20, 0, 28)
		FilenameTextBox.Position = UDim2.new(0, 10, 0, 8)
		FilenameTextBox.TextBox.FontFace = UI.M_MED
		FilenameTextBox.TextBox.TextSize = 12

		local Button = Instance.new("TextButton")
		Button.Parent = actionTray
		Button.AutoButtonColor = false
		Button.BorderSizePixel = 0
		Button.BackgroundColor3 = UI.Colors.Accent
		Button.Size = UDim2.new(1, -20, 0, 30)
		Button.Position = UDim2.new(0, 10, 0, 42)
		Button.FontFace = UI.F_BOLD
		Button.TextSize = 13
		Button.TextColor3 = UI.Colors.White
		Button.Text = "Save Place"
		UI.Corner(Button, 8)
		UI.BindSurface(Button, UI.Colors.Accent, UI.Colors.AccentHover, UI.Colors.AccentPress)
		
		FilenameTextBox.TextBox.Text = fileName
		resolvePlaceNameAsync(function(resolvedName)
			if FilenameTextBox.TextBox.Text == defaultFileName then
				FilenameTextBox.TextBox.Text = resolvedName
			end
		end)

		Button.MouseButton1Click:Connect(function()
			if Saving then return end
			if not env.saveinstance then
				window:SetTitle("Save Instance - Unavailable")
				warn("[DarkDex] SaveInstance is not available in this executor.")
				task.delay(3, function()
					if not Saving then window:SetTitle("Save Instance") end
				end)
				return
			end

			Saving = true
			local rawName = FilenameTextBox.TextBox.Text
			if not rawName or rawName == "" then
				rawName = fileName
			end
			local resolvedFileName = rawName:gsub("{TIMESTAMP}", os.date("%d-%m-%Y_%H-%M-%S"))
			if env.parsefile then
				resolvedFileName = env.parsefile(resolvedFileName)
			end

			window:SetTitle("Save Instance - Saving")
			local s, result = pcall(env.saveinstance, game, resolvedFileName, SaveInstanceArgs)
			if s then
				window:SetTitle("Save Instance - Saved")
			else
				window:SetTitle("Save Instance - Error")
				warn("[DarkDex] Failed to save the game: " .. tostring(result))
			end
			task.wait(5)
			Saving = false
			window:SetTitle("Save Instance")
		end)
	end

	return SaveInstance
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
