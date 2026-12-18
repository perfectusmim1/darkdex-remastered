local selection
local nodes = {}

local oldgame = game
local game = workspace.Parent

cloneref = cloneref or (function()
	if not getreg then
		return function(ref) return ref end
	end

	local InstanceList
	local ok, reg = pcall(getreg)
	if ok and type(reg) == "table" then
		local probe = Instance.new("Part")
		for _, c in pairs(reg) do
			if type(c) == "table" and rawget(c, "__mode") == "kvs" then
				for _, e in pairs(c) do
					if e == probe then
						InstanceList = c
						break
					end
				end
				if InstanceList then break end
			end
		end
		probe:Destroy()
	end

	return function(ref)
		if not InstanceList then return ref end
		for k, v in pairs(InstanceList) do
			if v == ref then
				InstanceList[k] = nil
				return ref
			end
		end
		return ref
	end
end)()
-- Unified Tactile Design System ("Obsidian Foundry" + Live Theme Engine)
local UI = (function()
	local TweenService = game:GetService("TweenService")
	local rgb = Color3.fromRGB

	local FONT_PRIMARY = "rbxasset://fonts/families/Montserrat.json"
	local FONT_FALLBACK = "rbxasset://fonts/families/GothamSSm.json"
	local FONT_MONO = "rbxasset://fonts/families/RobotoMono.json"

	local function makeFont(family, fallbackFamily, weight)
		local ok, f = pcall(Font.new, family, weight, Enum.FontStyle.Normal)
		if ok and f then return f end
		local ok2, f2 = pcall(Font.new, fallbackFamily, weight, Enum.FontStyle.Normal)
		if ok2 and f2 then return f2 end
		return Font.fromEnum(Enum.Font.GothamBold)
	end

	local UI = {}

	UI.F_MED   = makeFont(FONT_PRIMARY, FONT_FALLBACK, Enum.FontWeight.Medium)
	UI.F_SEMI  = makeFont(FONT_PRIMARY, FONT_FALLBACK, Enum.FontWeight.SemiBold)
	UI.F_BOLD  = makeFont(FONT_PRIMARY, FONT_FALLBACK, Enum.FontWeight.Bold)
	UI.F_EXTRA = makeFont(FONT_PRIMARY, FONT_FALLBACK, Enum.FontWeight.ExtraBold)

	UI.M_MED   = makeFont(FONT_MONO, FONT_FALLBACK, Enum.FontWeight.Medium)
	UI.M_SEMI  = makeFont(FONT_MONO, FONT_FALLBACK, Enum.FontWeight.SemiBold)
	UI.M_BOLD  = makeFont(FONT_MONO, FONT_FALLBACK, Enum.FontWeight.Bold)

	UI.TopBarHeight = 32
	UI.ToolBarHeight = 36
	UI.ScrollBarWidth = 10

	UI.Themes = {
		ObsidianPurple = {
			Id = "ObsidianPurple",
			Name = "Obsidian Purple",
			Subtitle = "Electric violet accent on deep warm obsidian",
			Colors = {
				ShellTop      = rgb(26, 26, 36),
				ShellBot      = rgb(15, 15, 21),
				BezelTop      = rgb(96, 92, 168),
				BezelMid      = rgb(46, 46, 66),
				BezelBot      = rgb(24, 24, 35),

				Surface0      = rgb(12, 12, 17),
				Surface1      = rgb(19, 19, 26),
				Surface1Alt   = rgb(22, 22, 31),
				Surface2      = rgb(27, 27, 37),
				Surface3      = rgb(37, 37, 52),
				SurfaceHover  = rgb(49, 49, 68),
				SurfacePress  = rgb(29, 29, 41),

				Divider       = rgb(42, 42, 58),

				Accent        = rgb(112, 108, 250),
				AccentHover   = rgb(134, 130, 255),
				AccentPress   = rgb(88, 84, 220),
				AccentSoft    = rgb(38, 36, 76),
				AccentStroke  = rgb(132, 128, 255),

				Gold          = rgb(242, 184, 75),
				Success       = rgb(46, 196, 126),
				SuccessHover  = rgb(66, 214, 144),
				SuccessPress  = rgb(34, 166, 104),
				Danger        = rgb(236, 82, 96),
				DangerHover   = rgb(248, 104, 116),
				DangerSoft    = rgb(72, 28, 38),

				Text          = rgb(240, 241, 248),
				TextBright    = rgb(255, 255, 255),
				TextMuted     = rgb(156, 158, 180),
				TextDim       = rgb(108, 110, 132),
				White         = rgb(255, 255, 255),
			},
		},
		ClassicBlue = {
			Id = "ClassicBlue",
			Name = "Classic Dark (Blue)",
			Subtitle = "Classic steel-dark slate with crisp cobalt blue",
			Colors = {
				ShellTop      = rgb(24, 28, 36),
				ShellBot      = rgb(14, 17, 22),
				BezelTop      = rgb(64, 138, 246),
				BezelMid      = rgb(44, 54, 74),
				BezelBot      = rgb(22, 26, 36),

				Surface0      = rgb(12, 14, 19),
				Surface1      = rgb(19, 22, 29),
				Surface1Alt   = rgb(23, 27, 35),
				Surface2      = rgb(27, 32, 42),
				Surface3      = rgb(37, 44, 58),
				SurfaceHover  = rgb(49, 58, 76),
				SurfacePress  = rgb(29, 35, 47),

				Divider       = rgb(42, 49, 64),

				Accent        = rgb(52, 132, 246),
				AccentHover   = rgb(80, 152, 255),
				AccentPress   = rgb(36, 106, 214),
				AccentSoft    = rgb(26, 46, 80),
				AccentStroke  = rgb(86, 158, 255),

				Gold          = rgb(242, 184, 75),
				Success       = rgb(46, 196, 126),
				SuccessHover  = rgb(66, 214, 144),
				SuccessPress  = rgb(34, 166, 104),
				Danger        = rgb(236, 82, 96),
				DangerHover   = rgb(248, 104, 116),
				DangerSoft    = rgb(72, 28, 38),

				Text          = rgb(238, 242, 248),
				TextBright    = rgb(255, 255, 255),
				TextMuted     = rgb(154, 164, 184),
				TextDim       = rgb(104, 114, 136),
				White         = rgb(255, 255, 255),
			},
		},
	}

	UI.ThemeOrder = {"ClassicBlue", "ObsidianPurple"}
	UI.ActiveTheme = "ObsidianPurple"

	UI.Colors = {}
	for k, v in pairs(UI.Themes.ObsidianPurple.Colors) do
		UI.Colors[k] = v
	end

	local trackedGuis = setmetatable({}, {__mode = "k"})
	local trackedBezelGrads = setmetatable({}, {__mode = "k"})
	local trackedShellGrads = setmetatable({}, {__mode = "k"})
	local trackedFocusStrokes = setmetatable({}, {__mode = "k"})
	local trackedSurfaces = setmetatable({}, {__mode = "k"})
	local themeListeners = {}

	local function colorEquals(a, b)
		if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then return false end
		return math.abs(a.R - b.R) < 0.005 and math.abs(a.G - b.G) < 0.005 and math.abs(a.B - b.B) < 0.005
	end

	local function findColorKey(col)
		if typeof(col) ~= "Color3" then return nil end
		for k, v in pairs(UI.Colors) do
			if colorEquals(col, v) then return k end
		end
		return nil
	end

	function UI.RegisterGui(gui)
		if gui then trackedGuis[gui] = true end
	end

	function UI.OnThemeChanged(fn)
		table.insert(themeListeners, fn)
	end

	UI.TI_FAST   = TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	UI.TI_MED    = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	UI.TI_SMOOTH = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	function UI.Tween(obj, props, ti)
		if not obj or not obj.Parent then return nil end
		if type(ti) == "number" then
			ti = TweenInfo.new(ti, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		local tw = TweenService:Create(obj, ti or UI.TI_FAST, props)
		tw:Play()
		return tw
	end

	function UI.Corner(parent, radius)
		local c = parent:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius or 8)
		c.Parent = parent
		return c
	end

	function UI.Pad(parent, l, r, t, b)
		local p = parent:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, l or 0)
		p.PaddingRight = UDim.new(0, r or l or 0)
		p.PaddingTop = UDim.new(0, t or l or 0)
		p.PaddingBottom = UDim.new(0, b or t or l or 0)
		p.Parent = parent
		return p
	end

	-- Airtight flush outer bezel (Size 1,1 matching CornerRadius -> zero seam gap)
	function UI.AttachBezel(host, radius, thickness, zIndex)
		local target = host
		local bezel, c
		if not host.ClipsDescendants then
			bezel = host:FindFirstChild("MachinedBezel")
			if not bezel then
				bezel = Instance.new("Frame")
				bezel.Name = "MachinedBezel"
				bezel.BackgroundTransparency = 1
				bezel.Size = UDim2.fromScale(1, 1)
				bezel.Position = UDim2.fromOffset(0, 0)
				bezel.ZIndex = zIndex or 30
				bezel.Parent = host
			end
			c = UI.Corner(bezel, radius or 12)
			target = bezel
		else
			c = UI.Corner(host, radius or 12)
		end

		local st = target:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Thickness = thickness or 3
		st.Color = Color3.new(1, 1, 1)
		st.Transparency = 0.16
		st.Parent = target

		local grad = st:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
		grad.Rotation = 135
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, UI.Colors.BezelTop),
			ColorSequenceKeypoint.new(0.45, UI.Colors.BezelMid),
			ColorSequenceKeypoint.new(1, UI.Colors.BezelBot),
		})
		grad.Parent = st
		trackedBezelGrads[grad] = true
		return bezel or host, st, c
	end

	-- Soft 2px cushion stroke for tactile inputs/pills (never 1px metallic wireframe)
	function UI.CushionStroke(parent, color, transparency, thickness)
		local st = parent:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Thickness = thickness or 2
		st.Color = color or UI.Colors.BezelMid
		st.Transparency = transparency ~= nil and transparency or 0.58
		st.Parent = parent
		return st
	end

	function UI.ShellGradient(parent)
		local grad = parent:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
		grad.Rotation = 135
		grad.Color = ColorSequence.new(UI.Colors.ShellTop, UI.Colors.ShellBot)
		grad.Parent = parent
		trackedShellGrads[grad] = true
		return grad
	end

	-- Zero-jitter pure color/transparency hover & press surface interaction (live-theme reactive)
	function UI.BindSurface(btn, restCol, hoverCol, pressCol, opts)
		opts = opts or {}
		local hovered = false
		local pressed = false
		local restTrans = opts.restTrans
		local hoverTrans = opts.hoverTrans
		local pressTrans = opts.pressTrans

		local restKey = findColorKey(restCol)
		local hoverKey = findColorKey(hoverCol)
		local pressKey = findColorKey(pressCol)

		local function resolveRest() return (restKey and UI.Colors[restKey]) or restCol end
		local function resolveHover() return (hoverKey and UI.Colors[hoverKey]) or hoverCol end
		local function resolvePress() return (pressKey and UI.Colors[pressKey]) or pressCol or resolveHover() end

		if restCol then btn.BackgroundColor3 = resolveRest() end
		if restTrans ~= nil then btn.BackgroundTransparency = restTrans end

		trackedSurfaces[btn] = function()
			if not hovered and not pressed and restCol then
				btn.BackgroundColor3 = resolveRest()
			end
		end

		local function apply(col, trans, ti)
			local props = {}
			if col then props.BackgroundColor3 = col end
			if trans ~= nil then props.BackgroundTransparency = trans end
			if next(props) ~= nil then
				UI.Tween(btn, props, ti or UI.TI_FAST)
			end
		end

		btn.MouseEnter:Connect(function()
			hovered = true
			if not pressed then apply(resolveHover(), hoverTrans, UI.TI_FAST) end
		end)
		btn.MouseLeave:Connect(function()
			hovered = false
			if not pressed then apply(resolveRest(), restTrans, UI.TI_MED) end
		end)
		btn.MouseButton1Down:Connect(function()
			pressed = true
			apply(resolvePress(), pressTrans ~= nil and pressTrans or hoverTrans, UI.TI_FAST)
		end)
		btn.MouseButton1Up:Connect(function()
			pressed = false
			if hovered then
				apply(resolveHover(), hoverTrans, UI.TI_FAST)
			else
				apply(resolveRest(), restTrans, UI.TI_MED)
			end
		end)
	end

	-- Recessed input well with smooth focus glow stroke
	function UI.BindFocusWell(container, textBox)
		local st = UI.CushionStroke(container, UI.Colors.BezelMid, 0.72, 2)
		trackedFocusStrokes[st] = textBox
		textBox.Focused:Connect(function()
			UI.Tween(st, { Color = UI.Colors.AccentStroke, Transparency = 0.22 }, UI.TI_FAST)
		end)
		textBox.FocusLost:Connect(function()
			UI.Tween(st, { Color = UI.Colors.BezelMid, Transparency = 0.72 }, UI.TI_MED)
		end)
		return st
	end

	-- Live Theme Switching across all DarkDex ScreenGuis with zero restart
	function UI.ApplyTheme(themeId, settingsObj)
		local theme = UI.Themes[themeId]
		if not theme then return false end

		local oldColors = {}
		for k, v in pairs(UI.Colors) do
			oldColors[k] = v
		end

		UI.ActiveTheme = theme.Id
		for k, v in pairs(theme.Colors) do
			UI.Colors[k] = v
		end

		-- Build exact color swap list (skip neutral White/TextBright/Gold/Success/Danger that didn't change)
		local swaps = {}
		for k, oldCol in pairs(oldColors) do
			local newCol = UI.Colors[k]
			if newCol and not colorEquals(oldCol, newCol) then
				table.insert(swaps, {oldCol, newCol})
			end
		end

		local function remapColor(c)
			for i = 1, #swaps do
				if colorEquals(c, swaps[i][1]) then
					return swaps[i][2]
				end
			end
			return nil
		end

		-- Update Settings.Theme in place
		if settingsObj then
			settingsObj.UITheme = theme.Id
			local st = settingsObj.Theme
			if st then
				st.Main1 = UI.Colors.Surface2
				st.Main2 = UI.Colors.Surface1
				st.Outline1 = UI.Colors.BezelMid
				st.Outline2 = UI.Colors.Surface3
				st.Outline3 = UI.Colors.Surface0
				st.TextBox = UI.Colors.Surface0
				st.Menu = UI.Colors.Surface2
				st.ListSelection = UI.Colors.Accent
				st.Button = UI.Colors.Surface3
				st.ButtonHover = UI.Colors.SurfaceHover
				st.ButtonPress = UI.Colors.SurfacePress
				st.Highlight = UI.Colors.AccentSoft
				st.Text = UI.Colors.Text
				st.PlaceholderText = UI.Colors.TextMuted
				st.Important = UI.Colors.Danger
				if st.Syntax then
					st.Syntax.Background = UI.Colors.Surface0
					st.Syntax.SelectionBack = UI.Colors.AccentSoft
				end
			end
		end

		-- Update all bezels & shell gradients
		local bezelSeq = ColorSequence.new({
			ColorSequenceKeypoint.new(0, UI.Colors.BezelTop),
			ColorSequenceKeypoint.new(0.45, UI.Colors.BezelMid),
			ColorSequenceKeypoint.new(1, UI.Colors.BezelBot),
		})
		for grad in pairs(trackedBezelGrads) do
			if grad and grad.Parent then
				grad.Color = bezelSeq
			end
		end

		local shellSeq = ColorSequence.new(UI.Colors.ShellTop, UI.Colors.ShellBot)
		for grad in pairs(trackedShellGrads) do
			if grad and grad.Parent then
				grad.Color = shellSeq
			end
		end

		for st, tb in pairs(trackedFocusStrokes) do
			if st and st.Parent then
				local focused = tb and tb.Parent and tb:IsFocused()
				st.Color = focused and UI.Colors.AccentStroke or UI.Colors.BezelMid
			end
		end

		-- Sweep all tracked DarkDex ScreenGuis
		if #swaps > 0 then
			for gui in pairs(trackedGuis) do
				if gui and gui.Parent then
					for _, d in ipairs(gui:GetDescendants()) do
						if d:GetAttribute("LockThemeColor") then continue end
						if d:IsA("GuiObject") then
							local nb = remapColor(d.BackgroundColor3)
							if nb then d.BackgroundColor3 = nb end
							if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
								local nt = remapColor(d.TextColor3)
								if nt then d.TextColor3 = nt end
							elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
								local ni = remapColor(d.ImageColor3)
								if ni then d.ImageColor3 = ni end
							end
							if d:IsA("ScrollingFrame") then
								local ns = remapColor(d.ScrollBarImageColor3)
								if ns then d.ScrollBarImageColor3 = ns end
							end
						elseif d:IsA("UIStroke") then
							local nc = remapColor(d.Color)
							if nc then d.Color = nc end
						end
					end
				end
			end
		end

		for btn, refreshFn in pairs(trackedSurfaces) do
			if btn and btn.Parent then
				pcall(refreshFn)
			end
		end

		for i = 1, #themeListeners do
			pcall(themeListeners[i], theme.Id)
		end

		return true
	end

	return UI
end)()
local EmbeddedModules = {
["Console"] = function()
--[[
	Console Module
]]
-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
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
	Notebook = Apps.Notebook
end

local function main()
	local Console = {}

	local window,ConsoleFrame

	local OutputLimit = 500 -- Same as Roblox Console.


	local G2L = {};

	-- Window
	window = Lib.Window.new()
	window:SetTitle("Console")
	window:Resize(540,400)
	Console.Window = window

	ConsoleFrame = Instance.new("ImageButton", window.GuiElems.Content);
	ConsoleFrame.BorderSizePixel = 0;
	ConsoleFrame.AutoButtonColor = false;
	ConsoleFrame.BackgroundTransparency = 1;
	ConsoleFrame.Selectable = false;
	ConsoleFrame.Size = UDim2.new(1,0,1,0);
	ConsoleFrame.Name = "Console";
	ConsoleFrame.Position = UDim2.new(0,0,0,0);

	-- Command Line (bottom recessed well)
	G2L["3"] = Instance.new("Frame", ConsoleFrame);
	G2L["3"].BorderSizePixel = 0;
	G2L["3"].BackgroundColor3 = UI.Colors.Surface0;
	G2L["3"].AnchorPoint = Vector2.new(0.5, 1);
	G2L["3"].ClipsDescendants = true;
	G2L["3"].Size = UDim2.new(1, -16, 0, 30);
	G2L["3"].Position = UDim2.new(0.5, 0, 1, -8);
	G2L["3"].Name = "CommandLine";
	UI.Corner(G2L["3"], 8);

	G2L["5"] = Instance.new("ScrollingFrame", G2L["3"]);
	G2L["5"].Active = true;
	G2L["5"].ScrollingDirection = Enum.ScrollingDirection.X;
	G2L["5"].BorderSizePixel = 0;
	G2L["5"].CanvasSize = UDim2.new(0, 0, 0, 0);
	G2L["5"].ElasticBehavior = Enum.ElasticBehavior.Never;
	G2L["5"].TopImage = "";
	G2L["5"].BottomImage = "";
	G2L["5"].HorizontalScrollBarInset = Enum.ScrollBarInset.Always;
	G2L["5"].AutomaticCanvasSize = Enum.AutomaticSize.X;
	G2L["5"].Size = UDim2.new(1, 0, 1, 0);
	G2L["5"].ScrollBarImageColor3 = UI.Colors.SurfaceHover;
	G2L["5"].ScrollBarThickness = 2;
	G2L["5"].BackgroundTransparency = 1;

	G2L["6"] = Instance.new("TextBox", G2L["5"]);
	G2L["6"].CursorPosition = -1;
	G2L["6"].TextXAlignment = Enum.TextXAlignment.Left;
	G2L["6"].PlaceholderColor3 = UI.Colors.TextDim;
	G2L["6"].BorderSizePixel = 0;
	G2L["6"].TextSize = 13;
	G2L["6"].TextColor3 = UI.Colors.Text;
	G2L["6"].FontFace = UI.M_SEMI;
	G2L["6"].AutomaticSize = Enum.AutomaticSize.X;
	G2L["6"].ClearTextOnFocus = false;
	G2L["6"].PlaceholderText = "Run Luau command...";
	G2L["6"].Size = UDim2.new(1, 0, 1, 0);
	G2L["6"].Text = "";
	G2L["6"].BackgroundTransparency = 1;
	UI.Pad(G2L["6"], 10, 10, 0, 0);
	UI.BindFocusWell(G2L["3"], G2L["6"]);

	G2L["8"] = Instance.new("TextLabel", G2L["5"]);
	G2L["8"].Interactable = false;
	G2L["8"].ZIndex = 2;
	G2L["8"].BorderSizePixel = 0;
	G2L["8"].TextSize = 13;
	G2L["8"].TextXAlignment = Enum.TextXAlignment.Left;
	G2L["8"].FontFace = UI.M_SEMI;
	G2L["8"].TextColor3 = UI.Colors.Text;
	G2L["8"].BackgroundTransparency = 1;
	G2L["8"].RichText = true;
	G2L["8"].Size = UDim2.new(1, 0, 1, 0);
	G2L["8"].Text = "";
	G2L["8"].Selectable = false;
	G2L["8"].AutomaticSize = Enum.AutomaticSize.X;
	G2L["8"].Name = "Highlight";
	UI.Pad(G2L["8"], 10, 10, 0, 0);

	-- Output well
	G2L["backgroundOutput"] = Instance.new("Frame", ConsoleFrame);
	G2L["backgroundOutput"].BorderSizePixel = 0;
	G2L["backgroundOutput"].BackgroundColor3 = UI.Colors.Surface0;
	G2L["backgroundOutput"].Name = "BackgroundOutput";
	G2L["backgroundOutput"].Size = UDim2.new(1, -16, 1, -86);
	G2L["backgroundOutput"].Position = UDim2.new(0, 8, 0, 40);
	G2L["backgroundOutput"].ZIndex = 1;
	UI.Corner(G2L["backgroundOutput"], 10);

	G2L["a"] = Instance.new("ScrollingFrame", ConsoleFrame);
	G2L["a"].Active = true;
	G2L["a"].BorderSizePixel = 0;
	G2L["a"].CanvasSize = UDim2.new(0, 0, 0, 0);
	G2L["a"].TopImage = "";
	G2L["a"].BottomImage = "";
	G2L["a"].BackgroundTransparency = 1;
	G2L["a"].Name = "Output";
	G2L["a"].ScrollBarImageTransparency = 0.2;
	G2L["a"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
	G2L["a"].Size = UDim2.new(1, -16, 1, -86);
	G2L["a"].Position = UDim2.new(0, 8, 0, 40);
	G2L["a"].ScrollBarImageColor3 = UI.Colors.SurfaceHover;
	G2L["a"].ScrollBarThickness = 5;
	G2L["a"].ZIndex = 2;

	G2L["b"] = Instance.new("UIListLayout", G2L["a"]);
	G2L["b"].SortOrder = Enum.SortOrder.LayoutOrder;
	G2L["b"].Padding = UDim.new(0, 2);

	G2L["d"] = Instance.new("NumberValue", G2L["a"]);
	G2L["d"].Name = "OutputTextSize";
	G2L["d"].Value = 13;

	G2L["e"] = Instance.new("NumberValue", G2L["a"]);
	G2L["e"].Name = "OutputLimit";
	G2L["e"].Value = OutputLimit;

	UI.Pad(G2L["a"], 8, 12, 8, 8);

	-- Top Toolbar controls
	G2L["10"] = Instance.new("Frame", ConsoleFrame);
	G2L["10"].BorderSizePixel = 0;
	G2L["10"].BackgroundColor3 = UI.Colors.Surface0;
	G2L["10"].ClipsDescendants = true;
	G2L["10"].Size = UDim2.new(0, 48, 0, 24);
	G2L["10"].Position = UDim2.new(0, 8, 0, 8);
	G2L["10"].Name = "TextSizeBox";
	UI.Corner(G2L["10"], 7);

	G2L["11"] = Instance.new("TextBox", G2L["10"]);
	G2L["11"].PlaceholderColor3 = UI.Colors.TextDim;
	G2L["11"].BorderSizePixel = 0;
	G2L["11"].TextSize = 12;
	G2L["11"].TextColor3 = UI.Colors.Text;
	G2L["11"].FontFace = UI.M_SEMI;
	G2L["11"].PlaceholderText = "Size";
	G2L["11"].Size = UDim2.new(1, 0, 1, 0);
	G2L["11"].Text = "";
	G2L["11"].BackgroundTransparency = 1;
	UI.BindFocusWell(G2L["10"], G2L["11"]);

	G2L["14"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["14"].AutoButtonColor = false;
	G2L["14"].BorderSizePixel = 0;
	G2L["14"].BackgroundColor3 = UI.Colors.Surface3;
	G2L["14"].Size = UDim2.new(0, 62, 0, 24);
	G2L["14"].Name = "Clear";
	G2L["14"].Position = UDim2.new(1, -70, 0, 8);
	UI.Corner(G2L["14"], 7);
	UI.BindSurface(G2L["14"], UI.Colors.Surface3, UI.Colors.DangerSoft, UI.Colors.Danger);

	G2L["15"] = Instance.new("TextLabel", G2L["14"]);
	G2L["15"].Interactable = false;
	G2L["15"].BorderSizePixel = 0;
	G2L["15"].TextSize = 12;
	G2L["15"].FontFace = UI.F_BOLD;
	G2L["15"].TextColor3 = UI.Colors.Text;
	G2L["15"].BackgroundTransparency = 1;
	G2L["15"].Size = UDim2.new(1, 0, 1, 0);
	G2L["15"].Text = "Clear";

	G2L["17"] = Instance.new("TextBox", ConsoleFrame);
	G2L["17"].Visible = false;
	G2L["17"].Active = false;
	G2L["17"].Name = "OutputTemplate";
	G2L["17"].TextXAlignment = Enum.TextXAlignment.Left;
	G2L["17"].BorderSizePixel = 0;
	G2L["17"].TextEditable = false;
	G2L["17"].TextWrapped = true;
	G2L["17"].TextSize = 13;
	G2L["17"].TextColor3 = UI.Colors.TextMuted;
	G2L["17"].RichText = true;
	G2L["17"].FontFace = UI.M_MED;
	G2L["17"].AutomaticSize = Enum.AutomaticSize.Y;
	G2L["17"].Selectable = false;
	G2L["17"].ClearTextOnFocus = false;
	G2L["17"].Size = UDim2.new(1, 0, 0, 1);
	G2L["17"].Text = "";
	G2L["17"].BackgroundTransparency = 1;

	G2L["19"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["19"].AutoButtonColor = false;
	G2L["19"].BorderSizePixel = 0;
	G2L["19"].BackgroundColor3 = UI.Colors.Surface3;
	G2L["19"].Size = UDim2.new(0, 82, 0, 24);
	G2L["19"].Name = "CtrlScroll";
	G2L["19"].Position = UDim2.new(0, 62, 0, 8);
	UI.Corner(G2L["19"], 7);

	G2L["1a"] = Instance.new("TextLabel", G2L["19"]);
	G2L["1a"].Interactable = false;
	G2L["1a"].BorderSizePixel = 0;
	G2L["1a"].TextSize = 11;
	G2L["1a"].FontFace = UI.F_BOLD;
	G2L["1a"].TextColor3 = UI.Colors.Text;
	G2L["1a"].BackgroundTransparency = 1;
	G2L["1a"].Size = UDim2.new(1, 0, 1, 0);
	G2L["1a"].Text = "Ctrl Scroll";

	G2L["20"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["20"].AutoButtonColor = false;
	G2L["20"].BorderSizePixel = 0;
	G2L["20"].BackgroundColor3 = UI.Colors.Surface3;
	G2L["20"].Size = UDim2.new(0, 84, 0, 24);
	G2L["20"].Name = "AutoScroll";
	G2L["20"].Position = UDim2.new(0, 150, 0, 8);
	UI.Corner(G2L["20"], 7);

	G2L["1e"] = Instance.new("TextLabel", G2L["20"]);
	G2L["1e"].Interactable = false;
	G2L["1e"].BorderSizePixel = 0;
	G2L["1e"].TextSize = 11;
	G2L["1e"].FontFace = UI.F_BOLD;
	G2L["1e"].TextColor3 = UI.Colors.Text;
	G2L["1e"].BackgroundTransparency = 1;
	G2L["1e"].Size = UDim2.new(1, 0, 1, 0);
	G2L["1e"].Text = "Auto Scroll";


	local SyntaxHighlightingModule = (function()
		local highlighter = {}
		local keywords = {
			lua = {
				"and", "break", "or", "else", "elseif", "if", "then", "until", "repeat", "while", "do", "for", "in", "end",
				"local", "return", "function", "export"
			},
			rbx = {
				"game", "workspace", "script", "math", "string", "table", "task", "wait", "select", "next", "Enum",
				"error", "warn", "tick", "assert", "shared", "loadstring", "tonumber", "tostring", "type",
				"typeof", "unpack", "print", "Instance", "CFrame", "Vector3", "Vector2", "Color3", "UDim", "UDim2", "Ray", "BrickColor",
				"OverlapParams", "RaycastParams", "Axes", "Random", "Region3", "Rect", "TweenInfo",
				"collectgarbage", "not", "utf8", "pcall", "xpcall", "_G", "setmetatable", "getmetatable", "os", "pairs", "ipairs"
			},
			exploit = {
				"hookmetamethod", "hookfunction", "getgc", "filtergc", "Drawing", "getgenv", "getsenv", "getrenv", "getfenv", "setfenv",
				"decompile", "saveinstance", "getrawmetatable", "setrawmetatable", "checkcaller", "cloneref", "clonefunction",
				"iscclosure", "islclosure", "isexecutorclosure", "newcclosure", "getfunctionhash", "crypt", "writefile", "appendfile", "loadfile", "readfile", "listfiles",
				"makefolder", "isfolder", "isfile", "delfile", "delfolder", "getcustomasset", "fireclickdetector", "firetouchinterest", "fireproximityprompt"
			},
			operators = {
				"#", "+", "-", "*", "%", "/", "^", "=", "~", "<", ">", ",", ".", "(", ")", "{", "}", "[", "]", ";", ":"
			}
		}

		local colors = {
			numbers = Color3.fromRGB(255, 198, 0):ToHex(),
			boolean = Color3.fromRGB(255, 198, 0):ToHex(),
			operator = Color3.fromRGB(204, 204, 204):ToHex(),
			lua = Color3.fromRGB(132, 214, 247):ToHex(),
			exploit = Color3.fromRGB(171, 84, 247):ToHex(),
			rbx = Color3.fromRGB(248, 109, 124):ToHex(),
			str = Color3.fromRGB(173, 241, 132):ToHex(),
			comment = Color3.fromRGB(102, 102, 102):ToHex(),
			null = Color3.fromRGB(255, 198, 0):ToHex(),
			call = Color3.fromRGB(253, 251, 172):ToHex(),
			self_call = Color3.fromRGB(253, 251, 172):ToHex(),
			local_color = Color3.fromRGB(248, 109, 115):ToHex(),
			function_color = Color3.fromRGB(248, 109, 115):ToHex(),
			self_color = Color3.fromRGB(248, 109, 115):ToHex(),
			local_property = Color3.fromRGB(97, 161, 241):ToHex(),
		}

		local specialTokenColors = {
			["local"] = colors.local_color,
			["function"] = colors.function_color,
			["self"] = colors.self_color,
		}

		local function createKeywordSet(list)
			local set = {}
			for _, kw in ipairs(list) do set[kw] = true end
			return set
		end

		local luaSet = createKeywordSet(keywords.lua)
		local exploitSet = createKeywordSet(keywords.exploit)
		local rbxSet = createKeywordSet(keywords.rbx)
		local operatorsSet = createKeywordSet(keywords.operators)

		local escapeMap = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;" }
		local function escapeRich(s)
			return (s:gsub("[&<>]", escapeMap))
		end

		local function getHighlight(tokens, index)
			local token = tokens[index]
			if token == "" then return nil end

			local special = specialTokenColors[token]
			if special then return special end

			if tonumber(token) then
				return colors.numbers
			elseif token == "nil" then
				return colors.null
			elseif token:sub(1, 2) == "--" then
				return colors.comment
			elseif operatorsSet[token] then
				return colors.operator
			elseif luaSet[token] then
				return colors.rbx
			elseif rbxSet[token] then
				return colors.lua
			elseif exploitSet[token] then
				return colors.exploit
			elseif token:sub(1, 1) == "\"" or token:sub(1, 1) == "'" then
				return colors.str
			elseif token == "true" or token == "false" then
				return colors.boolean
			end

			if tokens[index + 1] == "(" then
				if tokens[index - 1] == ":" then
					return colors.self_call
				end
				return colors.call
			end

			if tokens[index - 1] == "." then
				if tokens[index - 2] == "Enum" then
					return colors.rbx
				end
				return colors.local_property
			end
			return nil
		end

		function highlighter.run(source)
			local tokens = {}
			local tCount = 0
			local len = #source
			local i = 1
			local sub = string.sub
			local find = string.find

			while i <= len do
				local ch = sub(source, i, i)
				if ch == "-" and sub(source, i, i + 1) == "--" then
					local endPos
					if sub(source, i + 2, i + 3) == "[[" then
						local _, closeEnd = find(source, "]]", i + 4, true)
						endPos = closeEnd or len
					else
						local nl = find(source, "\n", i + 2, true)
						endPos = nl and (nl - 1) or len
					end
					tCount += 1
					tokens[tCount] = sub(source, i, endPos)
					i = endPos + 1
				elseif ch == "\"" or ch == "'" then
					local quote = ch
					local j = i + 1
					while j <= len do
						local c = sub(source, j, j)
						if c == "\\" then
							j += 2
						elseif c == quote or c == "\n" then
							break
						else
							j += 1
						end
					end
					tCount += 1
					tokens[tCount] = sub(source, i, math.min(j, len))
					i = j + 1
				elseif operatorsSet[ch] then
					tCount += 1
					tokens[tCount] = ch
					i += 1
				elseif find(ch, "[%w_]") then
					local _, wordEnd = find(source, "^[%w_]+", i)
					tCount += 1
					tokens[tCount] = sub(source, i, wordEnd)
					i = wordEnd + 1
				else
					tCount += 1
					tokens[tCount] = ch
					i += 1
				end
			end

			local highlighted = table.create(tCount)
			for idx = 1, tCount do
				local token = tokens[idx]
				local hex = getHighlight(tokens, idx)
				local safe = escapeRich(token)
				if hex then
					highlighted[idx] = '<font color="#' .. hex .. '">' .. safe .. "</font>"
				else
					highlighted[idx] = safe
				end
			end

			return table.concat(highlighted)
		end

		highlighter.escapeRich = escapeRich
		return highlighter
	end)()

	Console.Init = function()
		local CtrlScroll = false
		local AutoScroll = false

		local LogService = service.LogService
		local UserInputService = service.UserInputService

		local Console = ConsoleFrame
		local OutputTextSize = Console.Output.OutputTextSize
		local escapeRich = SyntaxHighlightingModule.escapeRich

		local function Tween(obj, info, prop)
			local tween = game:GetService("TweenService"):Create(obj, info, prop)
			tween:Play()
			return tween
		end



		-- MOUSE STUFFS

		Console.CtrlScroll.BackgroundColor3 = CtrlScroll and UI.Colors.Accent or UI.Colors.Surface3
		Console.CtrlScroll.MouseButton1Click:Connect(function()
			CtrlScroll = not CtrlScroll
			UI.Tween(Console.CtrlScroll, { BackgroundColor3 = CtrlScroll and UI.Colors.Accent or UI.Colors.Surface3 }, UI.TI_FAST)
		end)

		local IsHoldingCTRL = false
		UserInputService.InputBegan:Connect(function(input, gameproc)
			if not gameproc then
				if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
					IsHoldingCTRL = true
				end
			end
		end)
		UserInputService.InputEnded:Connect(function(input, gameproc)
			if not gameproc then
				if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
					IsHoldingCTRL = false
				end
			end
		end)

		Console.AutoScroll.BackgroundColor3 = AutoScroll and UI.Colors.Accent or UI.Colors.Surface3
		Console.AutoScroll.MouseButton1Click:Connect(function()
			AutoScroll = not AutoScroll
			UI.Tween(Console.AutoScroll, { BackgroundColor3 = AutoScroll and UI.Colors.Accent or UI.Colors.Surface3 }, UI.TI_FAST)
			if AutoScroll then
				Console.Output.CanvasPosition = Vector2.new(0, 9e9)
			end
		end)

		-- Console part (O(1) ring queue + single TextSize listener -> zero connection leaks)
		local displayedOutput = {}
		local headIdx, tailIdx = 1, 0
		local OutputLimit = Console.Output.OutputLimit

		Console.TextSizeBox.TextBox.Text = tostring(OutputTextSize.Value)

		Console.TextSizeBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
			local tonum = tonumber(Console.TextSizeBox.TextBox.Text)
			if tonum then
				local clamped = math.clamp(math.floor(tonum), 6, 48)
				if OutputTextSize.Value ~= clamped then
					OutputTextSize.Value = clamped
				end
			end
		end)
		OutputTextSize:GetPropertyChangedSignal("Value"):Connect(function()
			local newSize = OutputTextSize.Value
			local strVal = tostring(newSize)
			if Console.TextSizeBox.TextBox.Text ~= strVal then
				Console.TextSizeBox.TextBox.Text = strVal
			end
			for i = headIdx, tailIdx do
				local box = displayedOutput[i]
				if box then box.TextSize = newSize end
			end
		end)

		local scrollConsoleInput
		Console.Output.MouseEnter:Connect(function()
			if scrollConsoleInput then scrollConsoleInput:Disconnect() end
			scrollConsoleInput = UserInputService.InputChanged:Connect(function(input)
				if CtrlScroll and input.UserInputType == Enum.UserInputType.MouseWheel and IsHoldingCTRL == true then
					Console.Output.ScrollingEnabled = false
					local newTextSize = math.clamp(OutputTextSize.Value + input.Position.Z, 6, 48)
					if newTextSize ~= OutputTextSize.Value then
						OutputTextSize.Value = newTextSize
					end
				else
					Console.Output.ScrollingEnabled = true
				end
			end)
		end)
		Console.Output.MouseLeave:Connect(function()
			if scrollConsoleInput then
				scrollConsoleInput:Disconnect()
				scrollConsoleInput = nil
			end
			Console.Output.ScrollingEnabled = true
		end)

		local focussedOutput

		Console.Clear.MouseButton1Click:Connect(function()
			for i = headIdx, tailIdx do
				local box = displayedOutput[i]
				if box then box:Destroy() end
				displayedOutput[i] = nil
			end
			headIdx, tailIdx = 1, 0
			focussedOutput = nil
		end)

		local pendingScroll = false
		LogService.MessageOut:Connect(function(msg, msgtype)
			local timestamp = os.date("%H:%M:%S")
			local safeMsg = escapeRich(tostring(msg))
			local unformattedText = timestamp .. "   " .. tostring(msg)
			local formattedText
			if msgtype == Enum.MessageType.MessageOutput then
				formattedText = timestamp .. '   <font color="rgb(204, 204, 204)">' .. safeMsg .. "</font>"
			elseif msgtype == Enum.MessageType.MessageWarning then
				formattedText = timestamp .. '   <b><font color="rgb(255, 142, 60)">' .. safeMsg .. "</font></b>"
			elseif msgtype == Enum.MessageType.MessageError then
				formattedText = timestamp .. '   <b><font color="rgb(255, 68, 68)">' .. safeMsg .. "</font></b>"
			elseif msgtype == Enum.MessageType.MessageInfo then
				formattedText = timestamp .. '   <font color="rgb(128, 215, 255)">' .. safeMsg .. "</font>"
			else
				formattedText = timestamp .. "   " .. safeMsg
			end

			local newOutputText = Console.OutputTemplate:Clone()
			newOutputText.Text = formattedText
			newOutputText.TextSize = OutputTextSize.Value

			tailIdx += 1
			displayedOutput[tailIdx] = newOutputText
			if (tailIdx - headIdx + 1) > OutputLimit.Value then
				local oldest = displayedOutput[headIdx]
				displayedOutput[headIdx] = nil
				headIdx += 1
				if oldest then oldest:Destroy() end
			end

			newOutputText.Focused:Connect(function()
				focussedOutput = newOutputText
				newOutputText.Text = unformattedText
			end)
			newOutputText.FocusLost:Connect(function()
				focussedOutput = nil
				newOutputText.Text = formattedText
			end)

			newOutputText.Parent = Console.Output
			newOutputText.Visible = true

			if AutoScroll and not pendingScroll then
				pendingScroll = true
				task.defer(function()
					pendingScroll = false
					if AutoScroll then
						Console.Output.CanvasPosition = Vector2.new(0, 9e9)
					end
				end)
			end
		end)

		Console.Output.MouseLeave:Connect(function()
			if focussedOutput then
				focussedOutput:ReleaseFocus()
			end
		end)

		local cmdTextBox = Console.CommandLine.ScrollingFrame.TextBox
		local cmdHighlight = Console.CommandLine.ScrollingFrame.Highlight
		cmdTextBox:GetPropertyChangedSignal("Text"):Connect(function()
			local current = cmdTextBox.Text
			if string.find(current, "\n", 1, true) then
				local oneliner = string.gsub(current, "\n", "    ")
				cmdTextBox.Text = oneliner
				current = oneliner
			end
			cmdHighlight.Text = SyntaxHighlightingModule.run(current)
		end)

		cmdTextBox.FocusLost:Connect(function(enterPressed)
			local cmd = cmdTextBox.Text
			if enterPressed and cmd ~= "" then
				print("> " .. cmd)
				local runner = env.loadstring or loadstring
				if not runner then
					warn("[Console] loadstring is not available in this executor.")
					return
				end
				local fn, compileErr = runner(cmd)
				if not fn then
					warn("[Console] Compile error: " .. tostring(compileErr))
					return
				end
				local ok, runtimeErr = pcall(fn)
				if not ok then
					warn("[Console] Runtime error: " .. tostring(runtimeErr))
				end
			end
		end)
	end

	return Console
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["Explorer"] = function()
--[[
	Explorer App Module
	
	The main explorer interface
]]

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, ModelViewer, Notebook -- Major Apps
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
	ModelViewer = Apps.ModelViewer
	Notebook = Apps.Notebook
end

local function main()
	local Explorer = {}
	local tree,treeDepths,listEntries,explorerOrders,searchResults,specResults = {},{},{},{},{},{}
	local dirtyNodes = {}
	local expanded
	local entryTemplate,treeFrame,toolBar,descendantAddedCon,descendantRemovingCon,itemChangedCon
	local ffa = game.FindFirstAncestorWhichIsA
	local getDescendants = game.GetDescendants
	local getTextSize = service.TextService.GetTextSize
	local updateDebounce,refreshDebounce = false,false
	local nilNode = {Obj = Instance.new("Folder")}
	local idCounter = 0
	local scrollV,scrollH,clipboard
	local renameBox,renamingNode,searchFunc
	local sortingEnabled,autoUpdateSearch
	local table,math = table,math
	local nilMap,nilCons = {},{}
	local connectSignal = game.DescendantAdded.Connect
	local addObject,removeObject,moveObject = nil,nil,nil

	local iconData
	local remote_blocklist = {} -- list of remotes beng blocked, k = the remote instance, v = their old function :3
	nodes = nodes or {}
	Explorer.Nodes = nodes

	addObject = function(root)
		if nodes[root] then return end

		local isNil = false
		local rootParObj = ffa(root,"Instance")
		local par = nodes[rootParObj]

		-- Nil Handling
		if not par then
			if nilMap[root] then
				nilCons[root] = nilCons[root] or {
					connectSignal(root.ChildAdded,addObject),
					connectSignal(root.AncestryChanged,moveObject),
				}
				par = nilNode
				isNil = true
			else
				return
			end
		elseif nilMap[rootParObj] or par == nilNode then
			nilMap[root] = true
			nilCons[root] = nilCons[root] or {
				connectSignal(root.ChildAdded,addObject),
				connectSignal(root.AncestryChanged,moveObject),
			}
			isNil = true
		end

		local newNode = {Obj = root, Parent = par}
		nodes[root] = newNode

		-- Automatic sorting if expanded
		if sortingEnabled and expanded[par] and par.Sorted then
			local left,right = 1,#par
			local floor = math.floor
			local sorter = Explorer.NodeSorter
			local pos = (right == 0 and 1)

			if not pos then
				while true do
					if left >= right then
						if sorter(newNode,par[left]) then
							pos = left
						else
							pos = left+1
						end
						break
					end

					local mid = floor((left+right)/2)
					if sorter(newNode,par[mid]) then
						right = mid-1
					else
						left = mid+1
					end
				end
			end

			table.insert(par,pos,newNode)
		else
			par[#par+1] = newNode
			par.Sorted = nil
		end

		local insts = getDescendants(root)
		for i = 1,#insts do
			local obj = insts[i]
			if nodes[obj] then continue end -- Deferred

			local par = nodes[ffa(obj,"Instance")]
			if not par then continue end
			local newNode = {Obj = obj, Parent = par}
			nodes[obj] = newNode
			par[#par+1] = newNode

			-- Nil Handling
			if isNil then
				nilMap[obj] = true
				nilCons[obj] = nilCons[obj] or {
					connectSignal(obj.ChildAdded,addObject),
					connectSignal(obj.AncestryChanged,moveObject),
				}
			end
		end

		if searchFunc and autoUpdateSearch then
			searchFunc({newNode})
		end

		if not updateDebounce and Explorer.IsNodeVisible(par) then
			if expanded[par] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	removeObject = function(root)
		local node = nodes[root]
		if not node then return end

		-- Nil Handling
		if nilMap[node.Obj] then
			moveObject(node.Obj)
			return
		end

		local par = node.Parent
		if par then
			par.HasDel = true
			dirtyNodes[par] = true
		end

		local function recur(root)
			for i = 1,#root do
				local node = root[i]
				if not node.Del then
					nodes[node.Obj] = nil
					if #node > 0 then recur(node) end
				end
			end
		end
		recur(node)
		node.Del = true
		nodes[root] = nil

		if par and not updateDebounce and Explorer.IsNodeVisible(par) then
			if expanded[par] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	moveObject = function(obj)
		local node = nodes[obj]
		if not node then return end

		local oldPar = node.Parent
		local newPar = nodes[ffa(obj,"Instance")]
		if oldPar == newPar then return end

		-- Nil Handling
		if not newPar then
			if nilMap[obj] then
				newPar = nilNode
			else
				return
			end
		elseif nilMap[newPar.Obj] or newPar == nilNode then
			nilMap[obj] = true
			nilCons[obj] = nilCons[obj] or {
				connectSignal(obj.ChildAdded,addObject),
				connectSignal(obj.AncestryChanged,moveObject),
			}
		end

		if oldPar then
			local parPos = table.find(oldPar,node)
			if parPos then table.remove(oldPar,parPos) end
		end

		node.Id = nil
		node.Parent = newPar

		if sortingEnabled and expanded[newPar] and newPar.Sorted then
			local left,right = 1,#newPar
			local floor = math.floor
			local sorter = Explorer.NodeSorter
			local pos = (right == 0 and 1)

			if not pos then
				while true do
					if left >= right then
						if sorter(node,newPar[left]) then
							pos = left
						else
							pos = left+1
						end
						break
					end

					local mid = floor((left+right)/2)
					if sorter(node,newPar[mid]) then
						right = mid-1
					else
						left = mid+1
					end
				end
			end

			table.insert(newPar,pos,node)
		else
			newPar[#newPar+1] = node
			newPar.Sorted = nil
		end

		if searchFunc and searchResults[node] then
			local currentNode = node.Parent
			while currentNode and (not searchResults[currentNode] or expanded[currentNode] == 0) do
				expanded[currentNode] = true
				searchResults[currentNode] = true
				currentNode = currentNode.Parent
			end
		end

		if not updateDebounce and (Explorer.IsNodeVisible(newPar) or Explorer.IsNodeVisible(oldPar)) then
			if expanded[newPar] or expanded[oldPar] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	local ROW_H = 24
	local TB_H = UI.ToolBarHeight
	local SB_W = UI.ScrollBarWidth

	Explorer.ViewWidth = 0
	Explorer.Index = 0
	Explorer.EntryIndent = 18
	Explorer.FreeWidth = 24
	Explorer.GuiElems = {}

	Explorer.InitRenameBox = function()
		renameBox = create({
			{1,"TextBox",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,ClearTextOnFocus=false,FontFace=UI.F_SEMI,Name="RenameBox",PlaceholderColor3=UI.Colors.TextDim,Position=UDim2.new(0,26,0,2),Size=UDim2.new(0,200,0,20),Text="",TextColor3=UI.Colors.Text,TextSize=12,TextXAlignment=0,Visible=false,ZIndex=4}},
			{2,"UICorner",{CornerRadius=UDim.new(0,6),Parent={1}}},
		})
		UI.CushionStroke(renameBox, UI.Colors.AccentStroke, 0.15, 2)
		UI.Pad(renameBox, 6, 6, 0, 0)

		renameBox.Parent = Explorer.Window.GuiElems.Content.List

		renameBox.FocusLost:Connect(function()
			if not renamingNode then return end

			pcall(function() renamingNode.Obj.Name = renameBox.Text end)
			renamingNode = nil
			Explorer.Refresh()
		end)

		renameBox.Focused:Connect(function()
			renameBox.SelectionStart = 1
			renameBox.CursorPosition = #renameBox.Text + 1
		end)
	end

	Explorer.SetRenamingNode = function(node)
		renamingNode = node
		renameBox.Text = tostring(node.Obj)
		renameBox:CaptureFocus()
		Explorer.Refresh()
	end

	Explorer.SetSortingEnabled = function(val)
		sortingEnabled = val
		Settings.Explorer.Sorting = val
	end

	Explorer.UpdateView = function()
		local maxNodes = math.ceil(treeFrame.AbsoluteSize.Y / ROW_H)
		local maxX = treeFrame.AbsoluteSize.X
		local totalWidth = Explorer.ViewWidth + Explorer.FreeWidth

		scrollV.VisibleSpace = maxNodes
		scrollV.TotalSpace = #tree + 1
		scrollH.VisibleSpace = maxX
		scrollH.TotalSpace = totalWidth

		scrollV.Gui.Visible = #tree + 1 > maxNodes
		scrollH.Gui.Visible = totalWidth > maxX

		local oldSize = treeFrame.Size
		treeFrame.Size = UDim2.new(1,(scrollV.Gui.Visible and -SB_W or 0),1,(scrollH.Gui.Visible and -(TB_H + SB_W) or -TB_H))
		if oldSize ~= treeFrame.Size then
			Explorer.UpdateView()
		else
			scrollV:Update()
			scrollH:Update()

			renameBox.Size = UDim2.new(0,math.max(80, maxX-80),0,ROW_H - 4)

			if scrollV.Gui.Visible and scrollH.Gui.Visible then
				scrollV.Gui.Size = UDim2.new(0,SB_W,1,-(TB_H + SB_W))
				scrollH.Gui.Size = UDim2.new(1,-SB_W,0,SB_W)
				Explorer.Window.GuiElems.Content.ScrollCorner.Visible = true
			else
				scrollV.Gui.Size = UDim2.new(0,SB_W,1,-TB_H)
				scrollH.Gui.Size = UDim2.new(1,0,0,SB_W)
				Explorer.Window.GuiElems.Content.ScrollCorner.Visible = false
			end

			Explorer.Index = scrollV.Index
		end
	end

	Explorer.NodeSorter = function(a,b)
		if a.Del or b.Del then return false end -- Ghost node

		local aClass = a.Class
		local bClass = b.Class
		if not aClass then aClass = a.Obj.ClassName a.Class = aClass end
		if not bClass then bClass = b.Obj.ClassName b.Class = bClass end

		local aOrder = explorerOrders[aClass]
		local bOrder = explorerOrders[bClass]
		if not aOrder then aOrder = RMD.Classes[aClass] and tonumber(RMD.Classes[aClass].ExplorerOrder) or 9999 explorerOrders[aClass] = aOrder end
		if not bOrder then bOrder = RMD.Classes[bClass] and tonumber(RMD.Classes[bClass].ExplorerOrder) or 9999 explorerOrders[bClass] = bOrder end

		if aOrder ~= bOrder then
			return aOrder < bOrder
		else
			local aName,bName = a.Obj.Name,b.Obj.Name
			if aName ~= bName then
				return aName < bName
			elseif aClass ~= bClass then
				return aClass < bClass
			else
				local aId = a.Id if not aId then aId = idCounter idCounter = (idCounter+0.001)%999999999 a.Id = aId end
				local bId = b.Id if not bId then bId = idCounter idCounter = (idCounter+0.001)%999999999 b.Id = bId end
				return aId < bId
			end
		end
	end

	Explorer.Update = function()
		table.clear(tree)
		table.clear(treeDepths)
		local maxNameWidth,maxDepth,count = 0,1,1
		local nameCache = {}
		local font = Enum.Font.SourceSans
		local size = Vector2.new(math.huge,20)
		local useNameWidth = Settings.Explorer.UseNameWidth
		local tSort = table.sort
		local sortFunc = Explorer.NodeSorter
		local isSearching = (expanded == Explorer.SearchExpanded)
		local textServ = service.TextService

		local function recur(root,depth)
			if depth > maxDepth then maxDepth = depth end
			local nextDepth = depth + 1
			if sortingEnabled and not root.Sorted then
				tSort(root,sortFunc)
				root.Sorted = true
			end
			for i = 1,#root do
				local n = root[i]

				if (isSearching and not searchResults[n]) or n.Del then continue end

				if useNameWidth then
					local nameWidth = n.NameWidth
					if not nameWidth then
						local objName = n.Obj.Name
						nameWidth = nameCache[objName]
						if not nameWidth then
							nameWidth = getTextSize(textServ,objName,14,font,size).X
							nameCache[objName] = nameWidth
						end
						n.NameWidth = nameWidth
					end
					if nameWidth > maxNameWidth then
						maxNameWidth = nameWidth
					end
				end

				tree[count] = n
				treeDepths[count] = depth
				count = count + 1
				if expanded[n] and #n > 0 then
					recur(n,nextDepth)
				end
			end
		end

		recur(nodes[game],1)

		-- Nil Instances
		if env.getnilinstances then
			if not (isSearching and not searchResults[nilNode]) then
				tree[count] = nilNode
				treeDepths[count] = 1
				count = count + 1
				if expanded[nilNode] then
					recur(nilNode,2)
				end
			end
		end

		Explorer.MaxNameWidth = maxNameWidth
		Explorer.MaxDepth = maxDepth
		Explorer.ViewWidth = useNameWidth and Explorer.EntryIndent*maxDepth + maxNameWidth + 26 or Explorer.EntryIndent*maxDepth + 226
		Explorer.UpdateView()
	end

	Explorer.StartDrag = function(offX,offY)
		if Explorer.Dragging then return end
		for i,v in next, selection.List do
			local Obj = v.Obj
			if Obj.Parent == game or Obj:IsA("Player") then
				return
			end
		end
		Explorer.Dragging = true

		local dragTree = treeFrame:Clone()
		dragTree:ClearAllChildren()

		for i,v in pairs(listEntries) do
			local node = tree[i + Explorer.Index]
			if node and selection.Map[node] then
				local clone = v:Clone()
				clone.Active = false
				clone.Indent.Expand.Visible = false
				clone.Parent = dragTree
			end
		end

		local newGui = Instance.new("ScreenGui")
		newGui.DisplayOrder = Main.DisplayOrders.Menu
		dragTree.Parent = newGui
		Lib.ShowGui(newGui)

		local dragOutline = create({
			{1,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="DragSelect",Size=UDim2.new(1,0,1,0),}},
			{2,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Size=UDim2.new(1,0,0,1),ZIndex=2,}},
			{3,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),ZIndex=2,}},
			{4,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Size=UDim2.new(0,1,1,0),ZIndex=2,}},
			{5,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Position=UDim2.new(1,-1,0,0),Size=UDim2.new(0,1,1,0),ZIndex=2,}},
		})
		dragOutline.Parent = treeFrame

		local mouse = Main.Mouse or service.Players.LocalPlayer:GetMouse()
		local function move()
			local posX = mouse.X - offX
			local posY = mouse.Y - offY
			dragTree.Position = UDim2.new(0,posX,0,posY)

			for i = 1,#listEntries do
				local entry = listEntries[i]
				if Lib.CheckMouseInGui(entry) then
					dragOutline.Position = UDim2.new(0,entry.Indent.Position.X.Offset-scrollH.Index,0,entry.Position.Y.Offset)
					dragOutline.Size = UDim2.new(0,entry.Size.X.Offset-entry.Indent.Position.X.Offset,0,20)
					dragOutline.Visible = true
					return
				end
			end
			dragOutline.Visible = false
		end
		move()

		local input = service.UserInputService
		local mouseEvent,releaseEvent

		mouseEvent = input.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				move()
			end
		end)

		releaseEvent = input.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				releaseEvent:Disconnect()
				mouseEvent:Disconnect()
				newGui:Destroy()
				dragOutline:Destroy()
				Explorer.Dragging = false

				for i = 1,#listEntries do
					if Lib.CheckMouseInGui(listEntries[i]) then
						local node = tree[i + Explorer.Index]
						if node then
							if selection.Map[node] then return end
							local newPar = node.Obj
							local sList = selection.List
							for i = 1,#sList do
								local n = sList[i]
								pcall(function() n.Obj.Parent = newPar end)
							end
							Explorer.ViewNode(sList[1])
						end
						break
					end
				end
			end
		end)
	end

	local hoverInTweenInfo = UI.TI_FAST
	local hoverOutTweenInfo = UI.TI_MED

	Explorer.NewListEntry = function(index)
		local newEntry = entryTemplate:Clone()
		newEntry.Position = UDim2.new(0,0,0,ROW_H*(index-1))

		local isRenaming = false

		newEntry.InputBegan:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or selection.Map[node] or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end

			newEntry.Indent.BorderSizePixel = 0
			service.TweenService:Create(newEntry.Indent,hoverInTweenInfo,{BackgroundColor3 = UI.Colors.Surface2, BackgroundTransparency = 0}):Play()
		end)

		newEntry.InputEnded:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or selection.Map[node] or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end

			service.TweenService:Create(newEntry.Indent,hoverOutTweenInfo,{BackgroundTransparency = 1}):Play()
		end)

		newEntry.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local releaseEvent, mouseEvent

				local mouse = Main.Mouse or plr:GetMouse()
				local startX, startY

				if input.UserInputType == Enum.UserInputType.Touch then
					startX = input.Position.X
					startY = input.Position.Y
				else
					startX = mouse.X
					startY = mouse.Y
				end

				local listOffsetX = startX - treeFrame.AbsolutePosition.X
				local listOffsetY = startY - treeFrame.AbsolutePosition.Y

				releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						releaseEvent:Disconnect()
						mouseEvent:Disconnect()
					end
				end)

				mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						local currentX, currentY

						if input.UserInputType == Enum.UserInputType.Touch then
							currentX = input.Position.X
							currentY = input.Position.Y
						else
							currentX = mouse.X
							currentY = mouse.Y
						end

						local deltaX = currentX - startX
						local deltaY = currentY - startY

						if (deltaX * deltaX + deltaY * deltaY) > 25 then
							releaseEvent:Disconnect()
							mouseEvent:Disconnect()
							isRenaming = false
							Explorer.StartDrag(listOffsetX, listOffsetY)
						end
					end
				end)
			end
		end)

		newEntry.Indent.Expand.InputBegan:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end

			if input.UserInputType == Enum.UserInputType.Touch then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
			elseif input.UserInputType == Enum.UserInputType.MouseMovement then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
			end
		end)

		newEntry.Indent.Expand.InputEnded:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end

			if input.UserInputType == Enum.UserInputType.Touch then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
			elseif input.UserInputType == Enum.UserInputType.MouseMovement then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
			end
		end)

		newEntry.Indent.Expand.MouseButton1Down:Connect(function()
			local node = tree[index + Explorer.Index]
			if not node or #node == 0 then return end

			expanded[node] = not expanded[node]
			Explorer.Update()
			Explorer.Refresh()
		end)

		newEntry.Parent = treeFrame
		return newEntry
	end

	Explorer.Refresh = function()
		local maxNodes = math.max(math.ceil(treeFrame.AbsoluteSize.Y / ROW_H), 0)
		local renameNodeVisible = false
		local isa = game.IsA

		local useNameWidth = Settings.Explorer.UseNameWidth
		local textTruncate = useNameWidth and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
		local entryIndentPx = Explorer.EntryIndent
		local scrollHIdx = scrollH.Index
		local viewWidth = math.max(Explorer.ViewWidth, treeFrame.AbsoluteSize.X)
		local sMap = selection.Map
		local themeListSelection = UI.Colors.Accent
		local themeButton = UI.Colors.Surface2
		local miscIcons = Explorer.MiscIcons
		local checkMouseInGui = Lib.CheckMouseInGui

		for i = 1,maxNodes do
			local entry = listEntries[i]
			if not entry then entry = Explorer.NewListEntry(i) listEntries[i] = entry Explorer.ClickSystem:Add(entry) end

			local treeIdx = i + Explorer.Index
			local node = tree[treeIdx]
			if node then
				local obj = node.Obj
				local nodeClass = node.Class
				if not nodeClass then nodeClass = obj.ClassName node.Class = nodeClass end
				local depth = entryIndentPx * (treeDepths[treeIdx] or Explorer.NodeDepth(node))
				local indent = entry.Indent

				entry.Visible = true
				entry.Position = UDim2.new(0,-scrollHIdx,0,ROW_H*(i-1))
				entry.Size = UDim2.new(0,viewWidth,0,ROW_H)
				indent.EntryName.Text = obj.Name
				indent.Position = UDim2.new(0,depth,0,1)
				indent.Size = UDim2.new(1,-depth-6,1,-2)
				indent.EntryName.TextTruncate = textTruncate

				miscIcons:DisplayExplorerIcons(indent.Icon, nodeClass)

				if sMap[node] then
					indent.BackgroundColor3 = themeListSelection
					indent.BorderSizePixel = 0
					indent.BackgroundTransparency = 0
					indent.EntryName.TextColor3 = UI.Colors.White
				else
					indent.EntryName.TextColor3 = UI.Colors.Text
					if checkMouseInGui(entry) then
						indent.BackgroundColor3 = themeButton
						indent.BackgroundTransparency = 0
					else
						indent.BackgroundTransparency = 1
					end
				end

				if node == renamingNode then
					renameNodeVisible = true
					renameBox.Position = UDim2.new(0,depth+25-scrollHIdx,0,entry.Position.Y.Offset+2)
					renameBox.Visible = true
				end

				if #node > 0 and expanded[node] ~= 0 then
					if checkMouseInGui(indent.Expand) then
						miscIcons:DisplayByKey(indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
					else
						miscIcons:DisplayByKey(indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
					end
					indent.Expand.Visible = true
				else
					indent.Expand.Visible = false
				end
			else
				entry.Visible = false
			end
		end

		if not renameNodeVisible then
			renameBox.Visible = false
		end

		for i = maxNodes+1, #listEntries do
			Explorer.ClickSystem:Remove(listEntries[i])
			listEntries[i]:Destroy()
			listEntries[i] = nil
		end
	end

	Explorer.PerformUpdate = function(instant)
		updateDebounce = true
		Lib.FastWait(not instant and 0.1)
		if not updateDebounce then return end
		updateDebounce = false
		if not Explorer.Window:IsVisible() then return end
		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.ForceUpdate = function(norefresh)
		updateDebounce = false
		Explorer.Update()
		if not norefresh then Explorer.Refresh() end
	end

	Explorer.PerformRefresh = function()
		refreshDebounce = true
		Lib.FastWait(0.1)
		refreshDebounce = false
		if updateDebounce or not Explorer.Window:IsVisible() then return end
		Explorer.Refresh()
	end

	Explorer.IsNodeVisible = function(node)
		if not node then return end

		local curNode = node.Parent
		while curNode do
			if not expanded[curNode] then return false end
			curNode = curNode.Parent
		end
		return true
	end

	Explorer.NodeDepth = function(node)
		local depth = 0

		if node == nilNode then
			return 1
		end

		local curNode = node.Parent
		while curNode do
			if curNode == nilNode then depth = depth + 1 end
			curNode = curNode.Parent
			depth = depth + 1
		end
		return depth
	end

	Explorer.SetupConnections = function()
		if descendantAddedCon then descendantAddedCon:Disconnect() end
		if descendantRemovingCon then descendantRemovingCon:Disconnect() end
		if itemChangedCon then itemChangedCon:Disconnect() end

		if Main.Elevated then
			descendantAddedCon = game.DescendantAdded:Connect(addObject)
			descendantRemovingCon = game.DescendantRemoving:Connect(removeObject)
		else
			descendantAddedCon = game.DescendantAdded:Connect(function(obj) pcall(addObject,obj) end)
			descendantRemovingCon = game.DescendantRemoving:Connect(function(obj) pcall(removeObject,obj) end)
		end

		if Settings.Explorer.UseNameWidth then
			itemChangedCon = game.ItemChanged:Connect(function(obj,prop)
				if prop == "Parent" and nodes[obj] then
					moveObject(obj)
				elseif prop == "Name" and nodes[obj] then
					nodes[obj].NameWidth = nil
				end
			end)
		else
			itemChangedCon = game.ItemChanged:Connect(function(obj,prop)
				if prop == "Parent" and nodes[obj] then
					moveObject(obj)
				end
			end)
		end
	end

	Explorer.ViewNode = function(node)
		if not node then return end

		Explorer.MakeNodeVisible(node)
		Explorer.ForceUpdate(true)
		local visibleSpace = scrollV.VisibleSpace

		for i,v in next,tree do
			if v == node then
				local relative = i - 1
				if Explorer.Index > relative then
					scrollV.Index = relative
				elseif Explorer.Index + visibleSpace - 1 <= relative then
					scrollV.Index = relative - visibleSpace + 2
				end
			end
		end

		scrollV:Update() Explorer.Index = scrollV.Index
		Explorer.Refresh()
	end

	Explorer.ViewObj = function(obj)
		Explorer.ViewNode(nodes[obj])
	end

	Explorer.MakeNodeVisible = function(node,expandRoot)
		if not node then return end

		local hasExpanded = false

		if expandRoot and not expanded[node] then
			expanded[node] = true
			hasExpanded = true
		end

		local currentNode = node.Parent
		while currentNode do
			hasExpanded = true
			expanded[currentNode] = true
			currentNode = currentNode.Parent
		end

		if hasExpanded and not updateDebounce then
			coroutine.wrap(Explorer.PerformUpdate)(true)
		end
	end

	Explorer.ShowRightClick = function(MousePos)
		local Mouse = MousePos or Main.Mouse
		local context = Explorer.RightClickContext
		local absoluteSize = context.Gui.AbsoluteSize
		context.MaxHeight = (absoluteSize.Y <= 600 and (absoluteSize.Y - 40)) or nil
		context:Clear()

		local sList = selection.List
		local sMap = selection.Map
		local emptyClipboard = #clipboard == 0
		local presentClasses = {}
		local apiClasses = API.Classes

		for i = 1, #sList do
			local node = sList[i]
			local class = node.Class
			local obj = node.Obj

			if not presentClasses.isViableDecompileScript then
				presentClasses.isViableDecompileScript = env.isViableDecompileScript(obj)
			end
			if not class then
				class = obj.ClassName
				node.Class = class
			end

			local curClass = apiClasses[class]
			while curClass and not presentClasses[curClass.Name] do
				presentClasses[curClass.Name] = true
				curClass = curClass.Superclass
			end
		end

		context:AddRegistered("CUT")
		context:AddRegistered("COPY")
		context:AddRegistered("PASTE", emptyClipboard)
		context:AddRegistered("DUPLICATE")
		context:AddRegistered("DELETE")
		context:AddRegistered("DELETE_CHILDREN", #sList ~= 1)
		context:AddRegistered("RENAME", #sList ~= 1)

		context:AddDivider()
		context:AddRegistered("GROUP")
		context:AddRegistered("UNGROUP")
		context:AddRegistered("SELECT_CHILDREN")
		context:AddRegistered("JUMP_TO_PARENT")
		context:AddRegistered("EXPAND_ALL")
		context:AddRegistered("COLLAPSE_ALL")

		context:AddDivider()

		if expanded == Explorer.SearchExpanded then context:AddRegistered("CLEAR_SEARCH_AND_JUMP_TO") end
		if env.setclipboard then context:AddRegistered("COPY_PATH") end
		context:AddRegistered("INSERT_OBJECT")
		context:AddRegistered("SAVE_INST")
		-- context:AddRegistered("CALL_FUNCTION")
		-- context:AddRegistered("VIEW_CONNECTIONS")
		-- context:AddRegistered("GET_REFERENCES")
		context:AddRegistered("COPY_API_PAGE")

		context:QueueDivider()

		if presentClasses["BasePart"] or presentClasses["Model"] then
			context:AddRegistered("TELEPORT_TO")
			context:AddRegistered("VIEW_OBJECT")
			context:AddRegistered("3DVIEW_MODEL")
		end
		if presentClasses["Tween"] then context:AddRegistered("PLAY_TWEEN") end
		if presentClasses["Animation"] then
			context:AddRegistered("LOAD_ANIMATION")
			context:AddRegistered("STOP_ANIMATION")
		end

		if presentClasses["TouchTransmitter"] then context:AddRegistered("FIRE_TOUCHTRANSMITTER", firetouchinterest == nil) end
		if presentClasses["ClickDetector"] then context:AddRegistered("FIRE_CLICKDETECTOR", fireclickdetector == nil) end
		if presentClasses["ProximityPrompt"] then context:AddRegistered("FIRE_PROXIMITYPROMPT", fireproximityprompt == nil) end
		
		
		local hasBlockableRemote = presentClasses["RemoteEvent"]
			or presentClasses["RemoteFunction"]
			or presentClasses["UnreliableRemoteEvent"]
			or presentClasses["BindableEvent"]
			or presentClasses["BindableFunction"]
		if hasBlockableRemote then
			context:AddRegistered("BLOCK_REMOTE", env.hookmetamethod == nil)
			context:AddRegistered("UNBLOCK_REMOTE", env.hookmetamethod == nil)
		end
		
		
		
		if presentClasses["Player"] then context:AddRegistered("SELECT_CHARACTER")context:AddRegistered("VIEW_PLAYER") end
		if presentClasses["Players"] then
			context:AddRegistered("SELECT_LOCAL_PLAYER")
			context:AddRegistered("SELECT_ALL_CHARACTERS")
		end

		if presentClasses["LuaSourceContainer"] then
			context:AddRegistered("VIEW_SCRIPT", not presentClasses.isViableDecompileScript or env.decompile == nil)
			context:AddRegistered("DUMP_FUNCTIONS", not presentClasses.isViableDecompileScript or env.getupvalues == nil or env.getconstants == nil)
			context:AddRegistered("SAVE_SCRIPT", not presentClasses.isViableDecompileScript or env.decompile == nil or env.writefile == nil)
			context:AddRegistered("SAVE_BYTECODE", not presentClasses.isViableDecompileScript or env.getscriptbytecode == nil or env.writefile == nil)

		end

		if sMap[nilNode] then
			context:AddRegistered("REFRESH_NIL")
			context:AddRegistered("HIDE_NIL")
		end

		Explorer.LastRightClickX, Explorer.LastRightClickY = Mouse.X, Mouse.Y
		context:Show(Mouse.X, Mouse.Y)
	end

	Explorer.InitRightClick = function()
		local context = Lib.ContextMenu.new()

		context:Register("CUT",{Name = "Cut", IconMap = Explorer.MiscIcons, Icon = "Cut", DisabledIcon = "Cut_Disabled", Shortcut = "Ctrl+X", OnClick = function()
			local destroy,clone = game.Destroy,game.Clone
			local sList,newClipboard = selection.List,{}
			local count = 1
			for i = 1,#sList do
				local inst = sList[i].Obj
				local s,cloned = pcall(clone,inst)
				if s and cloned then
					newClipboard[count] = cloned
					count = count + 1
				end
				pcall(destroy,inst)
			end
			clipboard = newClipboard
			selection:Clear()
		end})

		context:Register("COPY",{Name = "Copy", IconMap = Explorer.MiscIcons, Icon = "Copy", DisabledIcon = "Copy_Disabled", Shortcut = "Ctrl+C", OnClick = function()
			local clone = game.Clone
			local sList,newClipboard = selection.List,{}
			local count = 1
			for i = 1,#sList do
				local inst = sList[i].Obj
				local s,cloned = pcall(clone,inst)
				if s and cloned then
					newClipboard[count] = cloned
					count = count + 1
				end
			end
			clipboard = newClipboard
		end})

		context:Register("PASTE",{Name = "Paste Into", IconMap = Explorer.MiscIcons, Icon = "Paste", DisabledIcon = "Paste_Disabled", Shortcut = "Ctrl+Shift+V", OnClick = function()
			local sList = selection.List
			local newSelection = {}
			local count = 1
			for i = 1,#sList do
				local node = sList[i]
				local inst = node.Obj
				Explorer.MakeNodeVisible(node,true)
				for c = 1,#clipboard do
					local cloned = clipboard[c]:Clone()
					if cloned then
						cloned.Parent = inst
						local clonedNode = nodes[cloned]
						if clonedNode then newSelection[count] = clonedNode count = count + 1 end
					end
				end
			end
			selection:SetTable(newSelection)

			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		context:Register("DUPLICATE",{Name = "Duplicate", IconMap = Explorer.MiscIcons, Icon = "Copy", DisabledIcon = "Copy_Disabled", Shortcut = "Ctrl+D", OnClick = function()
			local clone = game.Clone
			local sList = selection.List
			local newSelection = {}
			local count = 1
			for i = 1,#sList do
				local node = sList[i]
				local inst = node.Obj
				local instPar = node.Parent and node.Parent.Obj
				Explorer.MakeNodeVisible(node)
				local s,cloned = pcall(clone,inst)
				if s and cloned then
					cloned.Parent = instPar
					local clonedNode = nodes[cloned]
					if clonedNode then newSelection[count] = clonedNode count = count + 1 end
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		context:Register("DELETE",{Name = "Delete", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Delete_Disabled", Shortcut = "Del", OnClick = function()
			local destroy = game.Destroy
			local sList = selection.List
			for i = 1,#sList do
				pcall(destroy,sList[i].Obj)
			end
			selection:Clear()
		end})
		
		context:Register("DELETE_CHILDREN",{Name = "Delete Children", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Delete_Disabled", Shortcut = "Shift+Del", OnClick = function()
			local sList = selection.List
			for i = 1,#sList do
				pcall(sList[i].Obj.ClearAllChildren,sList[i].Obj)
			end
			selection:Clear()
		end})
		context:Register("RENAME",{Name = "Rename", IconMap = Explorer.MiscIcons, Icon = "Rename", DisabledIcon = "Rename_Disabled", Shortcut = "F2", OnClick = function()
			local sList = selection.List
			if sList[1] then
				Explorer.SetRenamingNode(sList[1])
			end
		end})

		context:Register("GROUP",{Name = "Group", IconMap = Explorer.MiscIcons, Icon = "Group", DisabledIcon = "Group_Disabled", Shortcut = "Ctrl+G", OnClick = function()
			local sList = selection.List
			if #sList == 0 then return end

			local model = Instance.new("Model",sList[#sList].Obj.Parent)
			for i = 1,#sList do
				pcall(function() sList[i].Obj.Parent = model end)
			end

			if nodes[model] then
				selection:Set(nodes[model])
				Explorer.ViewNode(nodes[model])
			end
		end})

		context:Register("UNGROUP",{Name = "Ungroup", IconMap = Explorer.MiscIcons, Icon = "Ungroup", DisabledIcon = "Ungroup_Disabled", Shortcut = "Ctrl+U", OnClick = function()
			local newSelection = {}
			local count = 1
			local isa = game.IsA

			local function ungroup(node)
				local par = node.Parent.Obj
				local ch = {}
				local chCount = 1

				for i = 1,#node do
					local n = node[i]
					newSelection[count] = n
					ch[chCount] = n
					count = count + 1
					chCount = chCount + 1
				end

				for i = 1,#ch do
					pcall(function() ch[i].Obj.Parent = par end)
				end

				node.Obj:Destroy()
			end

			for i,v in next,selection.List do
				if isa(v.Obj,"Model") then
					ungroup(v)
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		context:Register("SELECT_CHILDREN",{Name = "Select Children", IconMap = Explorer.MiscIcons, Icon = "SelectChildren", DisabledIcon = "SelectChildren_Disabled", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				local node = sList[i]
				for ind = 1,#node do
					local cNode = node[ind]
					if ind == 1 then Explorer.MakeNodeVisible(cNode) end

					newSelection[count] = cNode
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("JUMP_TO_PARENT",{Name = "Jump to Parent", IconMap = Explorer.MiscIcons, Icon = "JumpToParent", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				local node = sList[i]
				if node.Parent then
					newSelection[count] = node.Parent
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("TELEPORT_TO",{Name = "Teleport To", IconMap = Explorer.MiscIcons, Icon = "TeleportTo", OnClick = function()
			local sList = selection.List
			local plrRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

			if not plrRP then return end

			local offset = Settings.Explorer.TeleportToOffset or Vector3.new(0,0,0)

			for _,node in next, sList do
				local Obj = node.Obj
				local targetPos

				if Obj:IsA("BasePart") then
					targetPos = Obj.Position
				elseif Obj:IsA("Model") then
					if Obj.PrimaryPart then
						targetPos = Obj.PrimaryPart.Position
					else
						local part = Obj:FindFirstChildWhichIsA("BasePart", true)
						if part then
							targetPos = part.Position
						else
							local ok, pivot = pcall(function() return Obj:GetPivot() end)
							if ok and pivot then
								targetPos = pivot.Position
							end
						end
					end
				end

				if targetPos then
					plrRP.CFrame = CFrame.new(targetPos + offset)
					break
				end
			end
		end})

		context:Register("PLAY_TWEEN",{Name = "Play Tween", IconMap = Explorer.MiscIcons, Icon = "Play", OnClick = function()
			local sList = selection.List

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Tween") then Obj:Play() end
			end
		end})

		local OldAnimation
		context:Register("LOAD_ANIMATION",{Name = "Load Animation", IconMap = Explorer.MiscIcons, Icon = "Play", OnClick = function()
			local sList = selection.List

			local Humanoid = plr.Character and plr.Character:FindFirstChild("Humanoid")
			if not Humanoid then return end

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Animation") then
					if OldAnimation then OldAnimation:Stop() end
					OldAnimation = Humanoid:LoadAnimation(Obj)
					OldAnimation:Play()
					break
				end
			end
		end})

		context:Register("STOP_ANIMATION",{Name = "Stop Animation", IconMap = Explorer.MiscIcons, Icon = "Pause", OnClick = function()
			local sList = selection.List

			local Humanoid = plr.Character and plr.Character:FindFirstChild("Humanoid")
			if not Humanoid then return end

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Animation") then
					if OldAnimation then OldAnimation:Stop() end
					Humanoid:LoadAnimation(Obj):Stop()
					break
				end
			end
		end})

		context:Register("EXPAND_ALL",{Name = "Expand All", OnClick = function()
			local sList = selection.List

			local function expand(node)
				expanded[node] = true
				for i = 1,#node do
					if #node[i] > 0 then
						expand(node[i])
					end
				end
			end

			for i = 1,#sList do
				expand(sList[i])
			end

			Explorer.ForceUpdate()
		end})

		context:Register("COLLAPSE_ALL",{Name = "Collapse All", OnClick = function()
			local sList = selection.List

			local function expand(node)
				expanded[node] = nil
				for i = 1,#node do
					if #node[i] > 0 then
						expand(node[i])
					end
				end
			end

			for i = 1,#sList do
				expand(sList[i])
			end

			Explorer.ForceUpdate()
		end})

		context:Register("CLEAR_SEARCH_AND_JUMP_TO",{Name = "Clear Search and Jump to", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				newSelection[count] = sList[i]
				count = count + 1
			end

			selection:SetTable(newSelection)
			Explorer.ClearSearch()
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		-- this code is very bad but im lazy and it works so cope
		local clth = function(str)
			if str:sub(1, 28) == "game:GetService(\"Workspace\")" then str = str:gsub("game:GetService%(\"Workspace\"%)", "workspace", 1) end
			if str:sub(1, 27 + #plr.Name) == "game:GetService(\"Players\")." .. plr.Name then str = str:gsub("game:GetService%(\"Players\"%)." .. plr.Name, "game:GetService(\"Players\").LocalPlayer", 1) end
			return str
		end

		context:Register("COPY_PATH",{Name = "Copy Path", IconMap = Explorer.LegacyClassIcons, Icon = 50, OnClick = function()
			local sList = selection.List
			if #sList == 1 then
				env.setclipboard(clth(Explorer.GetInstancePath(sList[1].Obj)))
			elseif #sList > 1 then
				local resList = {"{"}
				local count = 2
				for i = 1,#sList do
					local path = "\t"..clth(Explorer.GetInstancePath(sList[i].Obj))..","
					if #path > 0 then
						resList[count] = path
						count = count+1
					end
				end
				resList[count] = "}"
				env.setclipboard(table.concat(resList,"\n"))
			end
		end})

		context:Register("INSERT_OBJECT",{Name = "Insert Object", IconMap = Explorer.MiscIcons, Icon = "InsertObject", OnClick = function()
			if not Explorer.InsertObjectContext then
				Explorer.InitInsertObject()
			end
			local mouse = Main.Mouse
			local x,y = Explorer.LastRightClickX or mouse.X, Explorer.LastRightClickY or mouse.Y
			Explorer.InsertObjectContext:Show(x,y)
		end})

		--[[context:Register("CALL_FUNCTION",{Name = "Call Function", IconMap = Explorer.ClassIcons, Icon = 66, OnClick = function()

		end})

		context:Register("GET_REFERENCES",{Name = "Get Lua References", IconMap = Explorer.ClassIcons, Icon = 34, OnClick = function()

		end})]]

		context:Register("SAVE_INST",{Name = "Save to File", IconMap = Explorer.MiscIcons, Icon = "Save", OnClick = function()
			local sList = selection.List
			if #sList == 1 then
				Lib.SaveAsPrompt("Place_"..game.PlaceId.."_"..sList[1].Obj.ClassName.."_"..env.parsefile(sList[1].Obj.Name).."_"..os.time(), function(filename)
					local ok, err = pcall(env.saveinstance, sList[1].Obj, filename, {
						Decompile = true,
						RemovePlayerCharacters = false
					})
					if not ok then warn("[DarkDex] Save failed: " .. tostring(err)) end
				end)
			elseif #sList > 1 then
				for i = 1,#sList do
					local targetObj = sList[i].Obj
					Lib.SaveAsPrompt("Place_"..game.PlaceId.."_"..targetObj.ClassName.."_"..env.parsefile(targetObj.Name).."_"..os.time(), function(filename)
						local ok, err = pcall(env.saveinstance, targetObj, filename, {
							Decompile = true,
							RemovePlayerCharacters = false
						})
						if not ok then warn("[DarkDex] Save failed: " .. tostring(err)) end
					end)
					
					task.wait(0.1)
				end
			end
		end})

        --[[context:Register("VIEW_CONNECTIONS",{Name = "View Connections", OnClick = function()
            
        end})]]
		local ClassFire = {
			RemoteEvent = "FireServer",
			RemoteFunction = "InvokeServer",
			UnreliableRemoteEvent = "FireServer",
			BindableEvent = "Fire",
			BindableFunction = "Invoke",
		}
		local remoteBlockHookInstalled = false
		local function ensureRemoteBlockHook()
			if remoteBlockHookInstalled or not env.hookmetamethod then return end
			remoteBlockHookInstalled = true
			local oldNamecall
			oldNamecall = env.hookmetamethod((oldgame or game), "__namecall", function(self, ...)
				local blockedMethod = remote_blocklist[self]
				if blockedMethod and getnamecallmethod() == blockedMethod then
					return nil
				end
				return oldNamecall(self, ...)
			end)
		end
		context:Register("BLOCK_REMOTE",{Name = "Block From Firing", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Empty", OnClick = function()
			if not env.hookmetamethod then return end
			ensureRemoteBlockHook()
			local sList = selection.List
			for _, list in ipairs(sList) do
				local obj = list.Obj
				local functionToHook = ClassFire[obj.ClassName]
				if functionToHook and not remote_blocklist[obj] then
					remote_blocklist[obj] = functionToHook
					if Settings.RemoteBlockWriteAttribute then
						pcall(function() obj:SetAttribute("IsBlocked", true) end)
					end
				end
			end
		end})
		
		context:Register("UNBLOCK_REMOTE",{Name = "Unblock", IconMap = Explorer.MiscIcons, Icon = "Play", DisabledIcon = "Empty", OnClick = function()
			local sList = selection.List
			for _, list in ipairs(sList) do
				local obj = list.Obj
				if remote_blocklist[obj] then
					remote_blocklist[obj] = nil
					if Settings.RemoteBlockWriteAttribute then
						pcall(function() obj:SetAttribute("IsBlocked", false) end)
					end
				end
			end
		end})

		context:Register("COPY_API_PAGE",{Name = "Copy Roblox API Page URL", IconMap = Explorer.MiscIcons, Icon = "Reference", OnClick = function()
			local sList = selection.List
			if #sList == 1 and env.setclipboard then
				env.setclipboard(
					"https://create.roblox.com/docs/reference/engine/classes/"..sList[1].Obj.ClassName
				)
			end
		end})

		context:Register("3DVIEW_MODEL",{Name = "3D Preview Object", IconMap = Explorer.LegacyClassIcons, Icon = 54, OnClick = function()
			local sList = selection.List
			local isa = game.IsA
			
			if #sList == 1 then
				if isa(sList[1].Obj,"BasePart") or isa(sList[1].Obj,"Model") then
					ModelViewer.ViewModel(sList[1].Obj)
					return
				end
			end
		end})
		
		context:Register("VIEW_OBJECT",{Name = "View Object (Right click to reset)", IconMap = Explorer.LegacyClassIcons, Icon = 5, OnClick = function()
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]

				if isa(node.Obj,"BasePart") or isa(node.Obj,"Model") then
					workspace.CurrentCamera.CameraSubject = node.Obj
					break
				end
			end
		end, OnRightClick = function()
			workspace.CurrentCamera.CameraSubject = plr.Character
		end})

		context:Register("VIEW_SCRIPT",{Name = "View Script", IconMap = Explorer.MiscIcons, Icon = "ViewScript", DisabledIcon = "Empty", OnClick = function()
			local scr = selection.List[1] and selection.List[1].Obj
			if scr then ScriptViewer.ViewScript(scr) end
		end})
		context:Register("DUMP_FUNCTIONS",{Name = "Dump Functions", IconMap = Explorer.MiscIcons, Icon = "SelectChildren", DisabledIcon = "Empty", OnClick = function()
			local scr = selection.List[1] and selection.List[1].Obj
			if scr then ScriptViewer.DumpFunctions(scr) end
		end})

		context:Register("FIRE_TOUCHTRANSMITTER",{Name = "Fire TouchTransmitter", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("TouchTransmitter") then firetouchinterest(hrp, v.Obj.Parent, 0) end end
		end})

		context:Register("FIRE_CLICKDETECTOR",{Name = "Fire ClickDetector", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("ClickDetector") then fireclickdetector(v.Obj) end end
		end})

		context:Register("FIRE_PROXIMITYPROMPT",{Name = "Fire ProximityPrompt", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("ProximityPrompt") then fireproximityprompt(v.Obj) end end
		end})

		context:Register("SAVE_SCRIPT",{Name = "Save Script", IconMap = Explorer.MiscIcons, Icon = "Save", DisabledIcon = "Empty", OnClick = function()
			for _, v in next, selection.List do
				if v.Obj:IsA("LuaSourceContainer") and env.isViableDecompileScript(v.Obj) then
					local success, source = pcall(env.decompile, v.Obj)
					if not success or not source then source = ("-- DEX - %s failed to decompile %s"):format(tostring(Main.Executor or "Executor"), v.Obj.ClassName) end
					local fileName = ("%s_%s_%i_Source.txt"):format(env.parsefile(v.Obj.Name), v.Obj.ClassName, game.PlaceId)
					Lib.SaveAsPrompt(fileName, source)
					
					task.wait(0.2)
				end
			end
		end})

		context:Register("SAVE_BYTECODE",{Name = "Save Script Bytecode", IconMap = Explorer.MiscIcons, Icon = "Save", DisabledIcon = "Empty", OnClick = function()
			for _, v in next, selection.List do
				if v.Obj:IsA("LuaSourceContainer") and env.isViableDecompileScript(v.Obj) then
					local success, bytecode = pcall(env.getscriptbytecode, v.Obj)
					if success and type(bytecode) == "string" then
						local fileName = ("%s_%s_%i_Bytecode.txt"):format(env.parsefile(v.Obj.Name), v.Obj.ClassName, game.PlaceId)
						--env.writefile(fileName, bytecode)
						Lib.SaveAsPrompt(fileName, bytecode)
						task.wait(0.2)
					end
				end
			end
		end})

		context:Register("SELECT_CHARACTER",{Name = "Select Character", IconMap = Explorer.LegacyClassIcons, Icon = 9, OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]
				if isa(node.Obj,"Player") and nodes[node.Obj.Character] then
					newSelection[count] = nodes[node.Obj.Character]
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("VIEW_PLAYER",{Name = "View Player", IconMap = Explorer.LegacyClassIcons, Icon = 5, OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]
				local Obj = node.Obj
				if Obj:IsA("Player") and Obj.Character then
					workspace.CurrentCamera.CameraSubject = Obj.Character
					break
				end
			end
		end})

		context:Register("SELECT_LOCAL_PLAYER",{Name = "Select Local Player", IconMap = Explorer.LegacyClassIcons, Icon = 9, OnClick = function()
			pcall(function() if nodes[plr] then selection:Set(nodes[plr]) Explorer.ViewNode(nodes[plr]) end end)
		end})

		context:Register("SELECT_ALL_CHARACTERS",{Name = "Select All Characters", IconMap = Explorer.LegacyClassIcons, Icon = 2, OnClick = function()
			local newSelection = {}
			local sList = selection.List

			for i,v in next, service.Players:GetPlayers() do
				if v.Character and nodes[v.Character] then
					if i == 1 then Explorer.MakeNodeVisible(nodes[v.Character]) end
					table.insert(newSelection, nodes[v.Character])
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("REFRESH_NIL",{Name = "Refresh Nil Instances", OnClick = function()
			Explorer.RefreshNilInstances()
		end})

		context:Register("HIDE_NIL",{Name = "Hide Nil Instances", OnClick = function()
			Explorer.HideNilInstances()
		end})

		Explorer.RightClickContext = context
	end

	Explorer.HideNilInstances = function()
		table.clear(nilMap)

		local disconnectCon = Instance.new("Folder").ChildAdded:Connect(function() end).Disconnect
		for i,v in next,nilCons do
			disconnectCon(v[1])
			disconnectCon(v[2])
		end
		table.clear(nilCons)

		for i = 1,#nilNode do
			coroutine.wrap(removeObject)(nilNode[i].Obj)
		end

		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.RefreshNilInstances = function()
		if not env.getnilinstances then return end

		local nilInsts = env.getnilinstances()
		local game = game
		local getDescs = game.GetDescendants
		--local newNilMap = {}
		--local newNilRoots = {}
		--local nilRoots = Explorer.NilRoots
		--local connect = game.DescendantAdded.Connect
		--local disconnect
		--if not nilRoots then nilRoots = {} Explorer.NilRoots = nilRoots end

		for i = 1,#nilInsts do
			local obj = nilInsts[i]
			if obj ~= game then
				nilMap[obj] = true
				--newNilRoots[obj] = true

				local descs = getDescs(obj)
				for j = 1,#descs do
					nilMap[descs[j]] = true
				end
			end
		end

		-- Remove unmapped nil nodes
		--[[for i = 1,#nilNode do
			local node = nilNode[i]
			if not newNilMap[node.Obj] then
				nilMap[node.Obj] = nil
				coroutine.wrap(removeObject)(node)
			end
		end]]

		--nilMap = newNilMap

		for i = 1,#nilInsts do
			local obj = nilInsts[i]
			local node = nodes[obj]
			if not node then coroutine.wrap(addObject)(obj) end
		end

		--[[
		-- Remove old root connections
		for obj in next,nilRoots do
			if not newNilRoots[obj] then
				if not disconnect then disconnect = obj[1].Disconnect end
				disconnect(obj[1])
				disconnect(obj[2])
			end
		end
		
		for obj in next,newNilRoots do
			if not nilRoots[obj] then
				nilRoots[obj] = {
					connect(obj.DescendantAdded,addObject),
					connect(obj.DescendantRemoving,removeObject)
				}
			end
		end]]

		--nilMap = newNilMap
		--Explorer.NilRoots = newNilRoots

		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.GetInstancePath = function(obj)
		local ffc = game.FindFirstChild
		local getCh = game.GetChildren
		local path = ""
		local curObj = obj
		local ts = tostring
		local match = string.match
		local gsub = string.gsub
		local tableFind = table.find
		local useGetCh = Settings.Explorer.CopyPathUseGetChildren
		local formatLuaString = Lib.FormatLuaString

		while curObj do
			if curObj == game then
				path = "game"..path
				break
			end

			local className = curObj.ClassName
			local curName = ts(curObj)
			local indexName
			if match(curName,"^[%a_][%w_]*$") then
				indexName = "."..curName
			else
				local cleanName = formatLuaString(curName)
				indexName = '["'..cleanName..'"]'
			end

			local parObj = curObj.Parent
			if parObj then
				local fc = ffc(parObj,curName)
				if useGetCh and fc and fc ~= curObj then
					local parCh = getCh(parObj)
					local fcInd = tableFind(parCh,curObj)
					indexName = ":GetChildren()["..fcInd.."]"
				elseif parObj == game and API.Classes[className] and API.Classes[className].Tags.Service then
					indexName = ':GetService("'..className..'")'
				end
			elseif parObj == nil then
				local getnil = "local getNil = function(name, class) for _, v in next, getnilinstances() do if v.ClassName == class and v.Name == name then return v end end end"
				local gotnil = "\n\ngetNil(\"%s\", \"%s\")"
				indexName = getnil .. gotnil:format(curObj.Name, className)
			end

			path = indexName..path
			curObj = parObj
		end

		return path
	end

	Explorer.DefaultProps = {
		["BasePart"] = {
			Position = function(Obj)
				local Player = service.Players.LocalPlayer
				if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
					Obj.Position = (Player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -10)).p
				end
				return Obj.Position
			end,
			Anchored = true
		},
		["GuiObject"] = {
			Position = function(Obj) return (Obj.Parent:IsA("ScreenGui") and UDim2.new(0.5, 0, 0.5, 0)) or Obj.Position end,
			Active = true
		}
	}

	Explorer.InitInsertObject = function()
		local context = Lib.ContextMenu.new()
		context.SearchEnabled = true
		context.MaxHeight = 400
		context:ApplyTheme({
			ContentColor = Settings.Theme.Main2,
			OutlineColor = Settings.Theme.Outline1,
			DividerColor = Settings.Theme.Outline1,
			TextColor = Settings.Theme.Text,
			HighlightColor = Settings.Theme.ButtonHover
		})

		local classes = {}
		for i,class in next,API.Classes do
			local tags = class.Tags
			if not tags.NotCreatable and not tags.Service then
				local rmdEntry = RMD.Classes[class.Name]
				classes[#classes+1] = {class,rmdEntry and rmdEntry.ClassCategory or "Uncategorized"}
			end
		end
		table.sort(classes,function(a,b)
			if a[2] ~= b[2] then
				return a[2] < b[2]
			else
				return a[1].Name < b[1].Name
			end
		end)

		local function defaultProps(obj)
			for class, props in pairs(Explorer.DefaultProps) do
				if obj:IsA(class) then
					for prop, value in pairs(props) do
						obj[prop] = (type(value) == "function" and value(obj)) or value
					end
				end
			end
		end

		local function onClick(className)
			local sList = selection.List
			local instNew = Instance.new
			for i = 1,#sList do
				local node = sList[i]
				local obj = node.Obj
				Explorer.MakeNodeVisible(node, true)
				local success, obj = pcall(instNew, className, obj)
				if success and obj then defaultProps(obj) end
			end
		end

		local lastCategory = ""
		for i = 1,#classes do
			local class = classes[i][1]
			local rmdEntry = RMD.Classes[class.Name]
			local iconInd = rmdEntry and tonumber(rmdEntry.ExplorerImageIndex) or 0
			local category = classes[i][2]

			if lastCategory ~= category then
				context:AddDivider(category)
				lastCategory = category
			end
			
			local icon
			if iconData then
				icon = iconData.Icons[class.Name] or iconData.Icons.Placeholder
			else
				icon = iconInd
			end
			context:Add({Name = class.Name, IconMap = Explorer.ClassIcons, Icon = icon, OnClick = onClick})
		end

		Explorer.InsertObjectContext = context
	end
	
	--[[
		Headers, Setups, Predicate, ObjectDefs
	]]
	Explorer.SearchFilters = { -- TODO: Use data table (so we can disable some if funcs don't exist)
		Comparison = {
			["isa"] = function(argString)
				local lower = string.lower
				local find = string.find
				local classQuery = string.split(argString)[1]
				if not classQuery then return end
				classQuery = lower(classQuery)

				local className
				for class,_ in pairs(API.Classes) do
					local cName = lower(class)
					if cName == classQuery then
						className = class
						break
					elseif find(cName,classQuery,1,true) then
						className = class
					end
				end
				if not className then return end

				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'"..className.."')"
				}
			end,
			["remotes"] = function(argString)
				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'RemoteEvent') or isa(obj,'RemoteFunction') or isa(obj,'UnreliableRemoteEvent')"
				}
			end,
			["bindables"] = function(argString)
				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'BindableEvent') or isa(obj,'BindableFunction')"
				}
			end,
			["rad"] = function(argString)
				local num = tonumber(argString)
				if not num then return end

				if not service.Players.LocalPlayer.Character or not service.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") or not service.Players.LocalPlayer.Character.HumanoidRootPart:IsA("BasePart") then return end

				return {
					Headers = {"local isa = game.IsA", "local hrp = service.Players.LocalPlayer.Character.HumanoidRootPart"},
					Setups = {"local hrpPos = hrp.Position"},
					ObjectDefs = {"local isBasePart = isa(obj,'BasePart')"},
					Predicate = "(isBasePart and (obj.Position-hrpPos).Magnitude <= "..num..")"
				}
			end,
		},
		Specific = {
			["players"] = function()
				return function() return service.Players:GetPlayers() end
			end,
			["loadedmodules"] = function()
				return env.getloadedmodules
			end,
		},
		Default = function(argString,caseSensitive)
			local cleanString = argString:gsub("\"","\\\""):gsub("\n","\\n")
			if caseSensitive then
				return {
					Headers = {"local find = string.find"},
					ObjectDefs = {"local objName = tostring(obj)"},
					Predicate = "find(objName,\"" .. cleanString .. "\",1,true)"
				}
			else
				return {
					Headers = {"local lower = string.lower","local find = string.find","local tostring = tostring"},
					ObjectDefs = {"local lowerName = lower(tostring(obj))"},
					Predicate = "find(lowerName,\"" .. cleanString:lower() .. "\",1,true)"
				}
			end
		end,
		SpecificDefault = function(n)
			return {
				Headers = {},
				ObjectDefs = {"local isSpec"..n.." = specResults["..n.."][node]"},
				Predicate = "isSpec"..n
			}
		end,
	}

	Explorer.BuildSearchFunc = function(query)
		local specFilterList,specMap = {},{}
		local finalPredicate = ""
		local rep = string.rep
		local formatQuery = query:gsub("\\.","  "):gsub('".-"',function(str) return rep(" ",#str) end)
		local headers = {}
		local objectDefs = {}
		local setups = {}
		local find = string.find
		local sub = string.sub
		local lower = string.lower
		local match = string.match
		local ops = {
			["("] = "(",
			[")"] = ")",
			["||"] = " or ",
			["&&"] = " and "
		}
		local filterCount = 0
		local compFilters = Explorer.SearchFilters.Comparison
		local specFilters = Explorer.SearchFilters.Specific
		local init = 1
		local lastOp = nil

		local function processFilter(dat)
			if dat.Headers then
				local t = dat.Headers
				for i = 1,#t do
					headers[t[i]] = true
				end
			end

			if dat.ObjectDefs then
				local t = dat.ObjectDefs
				for i = 1,#t do
					objectDefs[t[i]] = true
				end
			end

			if dat.Setups then
				local t = dat.Setups
				for i = 1,#t do
					setups[t[i]] = true
				end
			end

			finalPredicate = finalPredicate..dat.Predicate
		end

		local found = {}
		local foundData = {}
		local find = string.find
		local sub = string.sub

		local function findAll(str,pattern)
			local count = #found+1
			local init = 1
			local sz = #pattern
			local x,y,extra = find(str,pattern,init,true)
			while x do
				found[count] = x
				foundData[x] = {sz,pattern}

				count = count+1
				init = y+1
				x,y,extra = find(str,pattern,init,true)
			end
		end
		local start = tick()
		findAll(formatQuery,'&&')
		findAll(formatQuery,"||")
		findAll(formatQuery,"(")
		findAll(formatQuery,")")
		table.sort(found)
		table.insert(found,#formatQuery+1)

		local function inQuotes(str)
			local len = #str
			if sub(str,1,1) == '"' and sub(str,len,len) == '"' then
				return sub(str,2,len-1)
			end
		end

		for i = 1,#found do
			local nextInd = found[i]
			local nextData = foundData[nextInd] or {1}
			local op = ops[nextData[2]]
			local term = sub(query,init,nextInd-1)
			term = match(term,"^%s*(.-)%s*$") or "" -- Trim

			if #term > 0 then
				if sub(term,1,1) == "!" then
					term = sub(term,2)
					finalPredicate = finalPredicate.."not "
				end

				local qTerm = inQuotes(term)
				if qTerm then
					processFilter(Explorer.SearchFilters.Default(qTerm,true))
				else
					local x,y = find(term,"%S+")
					if x then
						local first = sub(term,x,y)
						local specifier = sub(first,1,1) == "/" and lower(sub(first,2))
						local compFunc = specifier and compFilters[specifier]
						local specFunc = specifier and specFilters[specifier]

						if compFunc then
							local argStr = sub(term,y+2)
							local ret = compFunc(inQuotes(argStr) or argStr)
							if ret then
								processFilter(ret)
							else
								finalPredicate = finalPredicate.."false"
							end
						elseif specFunc then
							local argStr = sub(term,y+2)
							local ret = specFunc(inQuotes(argStr) or argStr)
							if ret then
								if not specMap[term] then
									specFilterList[#specFilterList + 1] = ret
									specMap[term] = #specFilterList
								end
								processFilter(Explorer.SearchFilters.SpecificDefault(specMap[term]))
							else
								finalPredicate = finalPredicate.."false"
							end
						else
							processFilter(Explorer.SearchFilters.Default(term))
						end
					end
				end				
			end

			if op then
				finalPredicate = finalPredicate..op
				if op == "(" and (#term > 0 or lastOp == ")") then -- Handle bracket glitch
					return
				else
					lastOp = op
				end
			end
			init = nextInd+nextData[1]
		end

		local finalSetups = ""
		local finalHeaders = ""
		local finalObjectDefs = ""

		for setup,_ in next,setups do finalSetups = finalSetups..setup.."\n" end
		for header,_ in next,headers do finalHeaders = finalHeaders..header.."\n" end
		for oDef,_ in next,objectDefs do finalObjectDefs = finalObjectDefs..oDef.."\n" end

		local template = [==[
local searchResults = searchResults
local nodes = nodes
local expandTable = Explorer.SearchExpanded
local specResults = specResults
local service = service

%s
local function search(root)	
%s
	
	local expandedpar = false
	for i = 1,#root do
		local node = root[i]
		local obj = node.Obj
		
%s
		
		if %s then
			expandTable[node] = 0
			searchResults[node] = true
			if not expandedpar then
				local parnode = node.Parent
				while parnode and (not searchResults[parnode] or expandTable[parnode] == 0) do
					expandTable[parnode] = true
					searchResults[parnode] = true
					parnode = parnode.Parent
				end
				expandedpar = true
			end
		end
		
		if #node > 0 then search(node) end
	end
end
return search]==]

		local funcStr = template:format(finalHeaders,finalSetups,finalObjectDefs,finalPredicate)
		local s,func = pcall(loadstring,funcStr)
		if not s or not func then return nil,specFilterList end

		local env = setmetatable({["searchResults"] = searchResults, ["nodes"] = nodes, ["Explorer"] = Explorer, ["specResults"] = specResults,
			["service"] = service},{__index = getfenv()})
		setfenv(func,env)

		return func(),specFilterList
	end

	Explorer.DoSearch = function(query)
		table.clear(Explorer.SearchExpanded)
		table.clear(searchResults)
		expanded = (#query == 0 and Explorer.Expanded or Explorer.SearchExpanded)
		searchFunc = nil

		if #query > 0 then	
			local expandTable = Explorer.SearchExpanded
			local specFilters

			local lower = string.lower
			local find = string.find
			local tostring = tostring

			local lowerQuery = lower(query)

			local function defaultSearch(root)
				local expandedpar = false
				for i = 1,#root do
					local node = root[i]
					local obj = node.Obj

					if find(lower(tostring(obj)),lowerQuery,1,true) then
						expandTable[node] = 0
						searchResults[node] = true
						if not expandedpar then
							local parnode = node.Parent
							while parnode and (not searchResults[parnode] or expandTable[parnode] == 0) do
								expanded[parnode] = true
								searchResults[parnode] = true
								parnode = parnode.Parent
							end
							expandedpar = true
						end
					end

					if #node > 0 then defaultSearch(node) end
				end
			end

			if Main.Elevated then
				local start = tick()
				searchFunc,specFilters = Explorer.BuildSearchFunc(query)
				--print("BUILD SEARCH",tick()-start)
			else
				searchFunc = defaultSearch
			end

			if specFilters then
				table.clear(specResults)
				for i = 1,#specFilters do -- Specific search filers that returns list of matches
					local resMap = {}
					specResults[i] = resMap
					local objs = specFilters[i]()
					for c = 1,#objs do
						local node = nodes[objs[c]]
						if node then
							resMap[node] = true
						end
					end
				end
			end

			if searchFunc then
				local start = tick()
				searchFunc(nodes[game])
				searchFunc(nilNode)
				--warn(tick()-start)
			end
		end

		Explorer.ForceUpdate()
	end

	Explorer.ClearSearch = function()
		Explorer.GuiElems.SearchBar.Text = ""
		expanded = Explorer.Expanded
		searchFunc = nil
	end

	Explorer.InitSearch = function()
		local searchFrame = Explorer.GuiElems.ToolBar.SearchFrame
		local searchBox = searchFrame.SearchBox
		Explorer.GuiElems.SearchBar = searchBox

		Lib.ViewportTextBox.convert(searchBox)

		searchBox.FocusLost:Connect(function()
			Explorer.DoSearch(searchBox.Text)
		end)

		if searchFrame:FindFirstChild("Reset") then
			searchFrame.Reset.MouseButton1Click:Connect(function()
				if searchBox.Text ~= "" then
					Explorer.ClearSearch()
					Explorer.ForceUpdate()
				end
			end)
		end
	end

	Explorer.InitEntryTemplate = function()
		entryTemplate = create({
			{1,"TextButton",{AutoButtonColor=false,BackgroundTransparency=1,BorderSizePixel=0,FontFace=UI.F_SEMI,Name="Entry",Position=UDim2.new(0,0,0,0),Size=UDim2.new(0,250,0,ROW_H),Text="",TextSize=12,}},
			{2,"Frame",{BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Name="Indent",Parent={1},Position=UDim2.new(0,18,0,1),Size=UDim2.new(1,-24,1,-2),}},
			{7,"UICorner",{CornerRadius=UDim.new(0,6),Parent={2},}},
			{3,"TextLabel",{BackgroundTransparency=1,FontFace=UI.F_SEMI,Name="EntryName",Parent={2},Position=UDim2.new(0,26,0,0),Size=UDim2.new(1,-30,1,0),Text="Workspace",TextColor3=UI.Colors.Text,TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=0,}},
			{4,"TextButton",{AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,ClipsDescendants=true,Font=3,Name="Expand",Parent={2},Position=UDim2.new(0,-19,0.5,0),Size=UDim2.new(0,18,0,18),Text="",TextSize=14,}},
			{5,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Image="rbxassetid://5642383285",ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={4},Position=UDim2.new(0.5,0,0.5,0),ScaleType=4,Size=UDim2.new(0,14,0,14),}},
			{6,"ImageLabel",{AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,ImageRectOffset=Vector2.new(304,0),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={2},Position=UDim2.new(0,5,0.5,0),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
		})

		local sys = Lib.ClickSystem.new()
		sys.AllowedButtons = {1,2}
		sys.OnDown:Connect(function(item,combo,button)
			local ind = table.find(listEntries,item)
			if not ind then return end
			local node = tree[ind + Explorer.Index]
			if not node then return end

			local entry = listEntries[ind]

			if button == 1 then
				if combo == 2 then
					if node.Obj:IsA("LuaSourceContainer") then
						ScriptViewer.ViewScript(node.Obj)
					elseif #node > 0 and expanded[node] ~= 0 then
						expanded[node] = not expanded[node]
						Explorer.Update()
					end
				end

				if Properties.SelectObject(node.Obj) then
					sys.IsRenaming = false
					return
				end

				sys.IsRenaming = selection.Map[node]

				if Lib.IsShiftDown() then
					if not selection.Piviot then return end

					local fromIndex = table.find(tree,selection.Piviot)
					local toIndex = table.find(tree,node)
					if not fromIndex or not toIndex then return end
					fromIndex,toIndex = math.min(fromIndex,toIndex),math.max(fromIndex,toIndex)

					local sList = selection.List
					for i = #sList,1,-1 do
						local elem = sList[i]
						if selection.ShiftSet[elem] then
							selection.Map[elem] = nil
							table.remove(sList,i)
						end
					end
					selection.ShiftSet = {}
					for i = fromIndex,toIndex do
						local elem = tree[i]
						if not selection.Map[elem] then
							selection.ShiftSet[elem] = true
							selection.Map[elem] = true
							sList[#sList+1] = elem
						end
					end
					selection.Changed:Fire()
				elseif Lib.IsCtrlDown() then
					selection.ShiftSet = {}
					if selection.Map[node] then selection:Remove(node) else selection:Add(node) end
					selection.Piviot = node
					sys.IsRenaming = false
				elseif not selection.Map[node] then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
				end
			elseif button == 2 then
				if Properties.SelectObject(node.Obj) then
					return
				end

				if not Lib.IsCtrlDown() and not selection.Map[node] then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
					Explorer.Refresh()
				end
			end

			Explorer.Refresh()
		end)

		sys.OnRelease:Connect(function(item,combo,button,position)
			local ind = table.find(listEntries,item)
			if not ind then return end
			local node = tree[ind + Explorer.Index]
			if not node then return end

			if button == 1 then
				if selection.Map[node] and not Lib.IsShiftDown() and not Lib.IsCtrlDown() then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
					Explorer.Refresh()
				end

				local id = sys.ClickId
				Lib.FastWait(sys.ComboTime)
				if combo == 1 and id == sys.ClickId and sys.IsRenaming and selection.Map[node] then
					Explorer.SetRenamingNode(node)
				end
			elseif button == 2 then
				Explorer.ShowRightClick(position)
			end
		end)
		Explorer.ClickSystem = sys
	end

	Explorer.InitDelCleaner = function()
		task.spawn(function()
			while true do
				if next(dirtyNodes) ~= nil then
					local processed = false
					local batch = {}
					local count = 0
					for node in next, dirtyNodes do
						count += 1
						batch[count] = node
						dirtyNodes[node] = nil
					end

					for idx = 1, count do
						local node = batch[idx]
						if node.HasDel then
							local delInd
							for i = 1, #node do
								if node[i].Del then
									delInd = i
									break
								end
							end
							if delInd then
								for i = delInd + 1, #node do
									local cn = node[i]
									if not cn.Del then
										node[delInd] = cn
										delInd += 1
									end
								end
								for i = delInd, #node do
									node[i] = nil
								end
							end
							node.HasDel = false
							processed = true
							if (idx % 64) == 0 then task.wait() end
						end
					end

					if processed and not refreshDebounce then
						Explorer.PerformRefresh()
					end
				end
				task.wait(0.5)
			end
		end)
	end

	Explorer.UpdateSelectionVisuals = function()
		local holder = Explorer.SelectionVisualsHolder
		local isa = game.IsA
		local clone = game.Clone
		if not holder then
			holder = Instance.new("ScreenGui")
			holder.Name = "ExplorerSelections"
			holder.DisplayOrder = Main.DisplayOrders.Core
			Lib.ShowGui(holder)
			Explorer.SelectionVisualsHolder = holder
			Explorer.SelectionVisualCons = {}

			local guiTemplate = create({
				{1,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Size=UDim2.new(0,100,0,100),}},
				{2,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,0,-1),Size=UDim2.new(1,2,0,1),}},
				{3,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,1,0),Size=UDim2.new(1,2,0,1),}},
				{4,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,0,0),Size=UDim2.new(0,1,1,0),}},
				{5,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BorderSizePixel=0,Parent={1},Position=UDim2.new(1,0,0,0),Size=UDim2.new(0,1,1,0),}},
			})
			Explorer.SelectionVisualGui = guiTemplate

			local boxTemplate = Instance.new("SelectionBox")
			boxTemplate.LineThickness = 0.03
			boxTemplate.Color3 = Color3.fromRGB(0, 170, 255)
			Explorer.SelectionVisualBox = boxTemplate
		end
		holder:ClearAllChildren()

		-- Updates theme
		for i,v in pairs(Explorer.SelectionVisualGui:GetChildren()) do
			v.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		end

		local attachCons = Explorer.SelectionVisualCons
		for i = 1,#attachCons do
			attachCons[i].Destroy()
		end
		table.clear(attachCons)

		local partEnabled = Settings.Explorer.PartSelectionBox
		local guiEnabled = Settings.Explorer.GuiSelectionBox
		if not partEnabled and not guiEnabled then return end

		local svg = Explorer.SelectionVisualGui
		local svb = Explorer.SelectionVisualBox
		local attachTo = Lib.AttachTo
		local sList = selection.List
		local count = 1
		local boxCount = 0
		local workspaceNode = nodes[workspace]
		for i = 1,#sList do
			if boxCount > 1000 then break end
			local node = sList[i]
			local obj = node.Obj

			if node ~= workspaceNode then
				if isa(obj,"GuiObject") and guiEnabled then
					local newVisual = clone(svg)
					attachCons[count] = attachTo(newVisual,{Target = obj, Resize = true})
					count = count + 1
					newVisual.Parent = holder
					boxCount = boxCount + 1
				elseif isa(obj,"PVInstance") and partEnabled then
					local newBox = clone(svb)
					newBox.Adornee = obj
					newBox.Parent = holder
					boxCount = boxCount + 1
				end
			end
		end
	end

	Explorer.Init = function()
		Explorer.LegacyClassIcons = Lib.IconMap.newLinear("rbxasset://textures/ClassImages.PNG", 16,16)
		
		if Settings.ClassIcon ~= nil and Settings.ClassIcon ~= "Old" then
			iconData = Lib.IconMap.getIconDataFromName(Settings.ClassIcon)
			
			Explorer.ClassIcons = Lib.IconMap.new("rbxassetid://"..tostring(iconData.MapId), iconData.IconSize * iconData.Witdh, iconData.IconSize * iconData.Height,iconData.IconSize,iconData.IconSize)
			-- move every value dict 1 behind because SetDict starts at 0 not 1 lol
			local fixed = {}
			for i,v in pairs(iconData.Icons) do
				fixed[i] = v - 1
			end
			
			iconData.Icons = fixed
			Explorer.ClassIcons:SetDict(fixed)
		else
			Explorer.ClassIcons = Lib.IconMap.newLinear("rbxasset://textures/ClassImages.PNG", 16,16)
		end
		
		Explorer.MiscIcons = Main.MiscIcons

		clipboard = {}

		selection = Lib.Set.new()
		selection.ShiftSet = {}
		selection.Changed:Connect(Properties.ShowExplorerProps)
		Explorer.Selection = selection

		Explorer.InitRightClick()
		-- InsertObjectContext is lazy-initialized on first use to speed up startup
		Explorer.SetSortingEnabled(Settings.Explorer.Sorting)
		Explorer.Expanded = setmetatable({},{__mode = "k"})
		Explorer.SearchExpanded = setmetatable({},{__mode = "k"})
		expanded = Explorer.Expanded

		nilNode.Obj.Name = "Nil Instances"
		nilNode.Locked = true

		local explorerItems = create({
			{1,"Folder",{Name="ExplorerItems",}},
			{2,"Frame",{BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,Name="ToolBar",Parent={1},Size=UDim2.new(1,0,0,TB_H),}},
			{3,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Name="SearchFrame",Parent={2},Position=UDim2.new(0,8,0,6),Size=UDim2.new(1,-16,0,24),}},
			{4,"TextBox",{BackgroundTransparency=1,ClearTextOnFocus=false,FontFace=UI.F_MED,Name="SearchBox",Parent={3},PlaceholderColor3=UI.Colors.TextDim,PlaceholderText="Search workspace...",Position=UDim2.new(0,10,0,0),Size=UDim2.new(1,-34,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=12,TextXAlignment=0,}},
			{5,"UICorner",{CornerRadius=UDim.new(0,8),Parent={3},}},
			{7,"TextButton",{AutoButtonColor=false,AnchorPoint=Vector2.new(1,0.5),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Reset",Parent={3},Position=UDim2.new(1,-5,0.5,0),Size=UDim2.new(0,18,0,18),Text="",TextColor3=UI.Colors.TextMuted,TextSize=14,}},
			{8,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Image="rbxassetid://5034718129",ImageColor3=UI.Colors.TextDim,Parent={7},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,14,0,14),}},
			{9,"TextButton",{AutoButtonColor=false,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Refresh",Parent={2},Position=UDim2.new(1,-20,0,1),Size=UDim2.new(0,18,0,18),Text="",TextColor3=UI.Colors.Text,TextSize=14,Visible=false,}},
			{10,"ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://5642310344",Parent={9},Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,12,0,12),}},
			{11,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Name="ScrollCorner",Parent={1},Position=UDim2.new(1,-SB_W,1,-SB_W),Size=UDim2.new(0,SB_W,0,SB_W),Visible=false,}},
			{12,"Frame",{BackgroundTransparency=1,ClipsDescendants=true,Name="List",Parent={1},Position=UDim2.new(0,0,0,TB_H),Size=UDim2.new(1,0,1,-TB_H),}}
		})
		UI.BindFocusWell(explorerItems.ToolBar.SearchFrame, explorerItems.ToolBar.SearchFrame.SearchBox)

		toolBar = explorerItems.ToolBar
		treeFrame = explorerItems.List

		Explorer.GuiElems.ToolBar = toolBar
		Explorer.GuiElems.TreeFrame = treeFrame

		scrollV = Lib.ScrollBar.new()		
		scrollV.WheelIncrement = 3
		scrollV.Gui.Position = UDim2.new(1,-SB_W,0,TB_H)
		scrollV:SetScrollFrame(treeFrame)
		scrollV.Scrolled:Connect(function()
			Explorer.Index = scrollV.Index
			Explorer.Refresh()
		end)

		scrollH = Lib.ScrollBar.new(true)
		scrollH.Increment = 5
		scrollH.WheelIncrement = Explorer.EntryIndent
		scrollH.Gui.Position = UDim2.new(0,0,1,-SB_W)
		scrollH.Scrolled:Connect(function()
			Explorer.Refresh()
		end)

		local window = Lib.Window.new()
		Explorer.Window = window
		window:SetTitle("Explorer")

		Explorer.InitEntryTemplate()
		toolBar.Parent = window.GuiElems.Content
		treeFrame.Parent = window.GuiElems.Content
		explorerItems.ScrollCorner.Parent = window.GuiElems.Content
		scrollV.Gui.Parent = window.GuiElems.Content
		scrollH.Gui.Parent = window.GuiElems.Content

		-- Init stuff that requires the window
		Explorer.InitRenameBox()
		Explorer.InitSearch()
		Explorer.InitDelCleaner()
		selection.Changed:Connect(Explorer.UpdateSelectionVisuals)

		-- Window events
		window.GuiElems.Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Explorer.Active then
				Explorer.UpdateView()
				Explorer.Refresh()
			end
		end)
		window.OnActivate:Connect(function()
			Explorer.Active = true
			Explorer.UpdateView()
			Explorer.Update()
			Explorer.Refresh()
		end)
		window.OnRestore:Connect(function()
			Explorer.Active = true
			Explorer.UpdateView()
			Explorer.Update()
			Explorer.Refresh()
		end)
		window.OnDeactivate:Connect(function() Explorer.Active = false end)
		window.OnMinimize:Connect(function() Explorer.Active = false end)

		-- Settings
		autoUpdateSearch = Settings.Explorer.AutoUpdateSearch

		-- Fill in nodes
		nodes[game] = {Obj = game}
		expanded[nodes[game]] = true

		-- Nil Instances
		if env.getnilinstances then
			nodes[nilNode.Obj] = nilNode
		end

		Explorer.SetupConnections()

		local insts = getDescendants(game)
		if Main.Elevated then
			for i = 1,#insts do
				local obj = insts[i]
				local par = nodes[ffa(obj,"Instance")]
				if not par then continue end
				local newNode = {
					Obj = obj,
					Parent = par,
				}
				nodes[obj] = newNode
				par[#par+1] = newNode
			end
		else
			for i = 1,#insts do
				local obj = insts[i]
				local s,parObj = pcall(ffa,obj,"Instance")
				local par = nodes[parObj]
				if not par then continue end
				local newNode = {
					Obj = obj,
					Parent = par,
				}
				nodes[obj] = newNode
				par[#par+1] = newNode
			end
		end

		Explorer.Active = true
	end

	return Explorer
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["Lib"] = function()
--[[
	Lib Module
	
	Container for functions and classes
]]

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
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
	Notebook = Apps.Notebook
end

local function main()
	local Lib = {}

	local renderStepped = service.RunService.RenderStepped
	local signalWait = renderStepped.wait
	local PH = newproxy() -- Placeholder, must be replaced in constructor
	local SIGNAL = newproxy()

	-- Usually for classes that work with a Roblox Object
	local function initObj(props,mt)
		local type = type
		local function copy(t)
			local res = {}
			for i,v in pairs(t) do
				if v == SIGNAL then
					res[i] = Lib.Signal.new()
				elseif type(v) == "table" then
					res[i] = copy(v)
				else
					res[i] = v
				end
			end		
			return res
		end

		local newObj = copy(props)
		return setmetatable(newObj,mt)
	end

	local function getGuiMT(props,funcs)
		return {__index = function(self,ind) if not props[ind] then return funcs[ind] or self.Gui[ind] end end,
		__newindex = function(self,ind,val) if not props[ind] then self.Gui[ind] = val else rawset(self,ind,val) end end}
	end

	-- Functions

	Lib.FormatLuaString = (function()
		local string = string
		local gsub = string.gsub
		local format = string.format
		local char = string.char
		local cleanTable = {['"'] = '\\"', ['\\'] = '\\\\'}
		for i = 0,31 do
			cleanTable[char(i)] = "\\"..format("%03d",i)
		end
		for i = 127,255 do
			cleanTable[char(i)] = "\\"..format("%03d",i)
		end

		return function(str)
			return gsub(str,"[\"\\\0-\31\127-\255]",cleanTable)
		end
	end)()

	Lib.CheckMouseInGui = function(gui)
		if gui == nil then return false end
		local mouse = Main.Mouse
		local guiPosition = gui.AbsolutePosition
		local guiSize = gui.AbsoluteSize	

		return mouse.X >= guiPosition.X and mouse.X < guiPosition.X + guiSize.X and mouse.Y >= guiPosition.Y and mouse.Y < guiPosition.Y + guiSize.Y
	end

	Lib.IsShiftDown = function()
		return service.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or service.UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	end

	Lib.IsCtrlDown = function()
		return service.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or service.UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	end

	Lib.CreateArrow = function(size,num,dir)
		local max = num
		local arrowFrame = createSimple("Frame",{
			BackgroundTransparency = 1,
			Name = "Arrow",
			Size = UDim2.new(0,size,0,size)
		})
		if dir == "up" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-(i-1),0,math.floor(size/2)+i-math.floor(max/2)-1),
					Size = UDim2.new(0,i+(i-1),0,1),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "down" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-(i-1),0,math.floor(size/2)-i+math.floor(max/2)+1),
					Size = UDim2.new(0,i+(i-1),0,1),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "left" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)+i-math.floor(max/2)-1,0,math.floor(size/2)-(i-1)),
					Size = UDim2.new(0,1,0,i+(i-1)),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "right" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-i+math.floor(max/2)+1,0,math.floor(size/2)-(i-1)),
					Size = UDim2.new(0,1,0,i+(i-1)),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		end
		error("r u ok")
	end

	Lib.ParseXML = (function()
		local func = function()
			-- Only exists to parse RMD
			-- from https://github.com/jonathanpoelen/xmlparser

			local string, print, pairs = string, print, pairs

			-- http://lua-users.org/wiki/StringTrim
			local trim = function(s)
				local from = s:match"^%s*()"
				return from > #s and "" or s:match(".*%S", from)
			end

			local gtchar = string.byte('>', 1)
			local slashchar = string.byte('/', 1)
			local D = string.byte('D', 1)
			local E = string.byte('E', 1)

			function parse(s, evalEntities)
				-- remove comments
				s = s:gsub('<!%-%-(.-)%-%->', '')

				local entities, tentities = {}

				if evalEntities then
					local pos = s:find('<[_%w]')
					if pos then
						s:sub(1, pos):gsub('<!ENTITY%s+([_%w]+)%s+(.)(.-)%2', function(name, q, entity)
							entities[#entities+1] = {name=name, value=entity}
						end)
						tentities = createEntityTable(entities)
						s = replaceEntities(s:sub(pos), tentities)
					end
				end

				local t, l = {}, {}

				local addtext = function(txt)
					txt = txt:match'^%s*(.*%S)' or ''
					if #txt ~= 0 then
						t[#t+1] = {text=txt}
					end		
				end

				s:gsub('<([?!/]?)([-:_%w]+)%s*(/?>?)([^<]*)', function(type, name, closed, txt)
					-- open
					if #type == 0 then
						local a = {}
						if #closed == 0 then
							local len = 0
							for all,aname,_,value,starttxt in string.gmatch(txt, "(.-([-_%w]+)%s*=%s*(.)(.-)%3%s*(/?>?))") do
								len = len + #all
								a[aname] = value
								if #starttxt ~= 0 then
									txt = txt:sub(len+1)
									closed = starttxt
									break
								end
							end
						end
						t[#t+1] = {tag=name, attrs=a, children={}}

						if closed:byte(1) ~= slashchar then
							l[#l+1] = t
							t = t[#t].children
						end

						addtext(txt)
						-- close
					elseif '/' == type then
						t = l[#l]
						l[#l] = nil

						addtext(txt)
						-- ENTITY
					elseif '!' == type then
						if E == name:byte(1) then
							txt:gsub('([_%w]+)%s+(.)(.-)%2', function(name, q, entity)
								entities[#entities+1] = {name=name, value=entity}
							end, 1)
						end
						-- elseif '?' == type then
						--	 print('?	' .. name .. ' // ' .. attrs .. '$$')
						-- elseif '-' == type then
						--	 print('comment	' .. name .. ' // ' .. attrs .. '$$')
						-- else
						--	 print('o	' .. #p .. ' // ' .. name .. ' // ' .. attrs .. '$$')
					end
				end)

				return {children=t, entities=entities, tentities=tentities}
			end

			function parseText(txt)
				return parse(txt)
			end

			function defaultEntityTable()
				return { quot='"', apos='\'', lt='<', gt='>', amp='&', tab='\t', nbsp=' ', }
			end

			function replaceEntities(s, entities)
				return s:gsub('&([^;]+);', entities)
			end

			function createEntityTable(docEntities, resultEntities)
				entities = resultEntities or defaultEntityTable()
				for _,e in pairs(docEntities) do
					e.value = replaceEntities(e.value, entities)
					entities[e.name] = e.value
				end
				return entities
			end

			return parseText
		end
		local newEnv = setmetatable({},{__index = getfenv()})
		setfenv(func,newEnv)
		return func()
	end)()

	Lib.FastWait = function(s)
		if not s then return signalWait(renderStepped) end
		return task.wait(s)
	end

	Lib.ButtonAnim = function(button,data)
		local holding = false
		local disabled = false
		local mode = data and data.Mode or 1
		local control = {}

		if mode == 2 then
			local lerpTo = data.LerpTo or Color3.new(0,0,0)
			local delta = data.LerpDelta or 0.2
			control.StartColor = data.StartColor or button.BackgroundColor3
			control.PressColor = data.PressColor or control.StartColor:lerp(lerpTo,delta)
			control.HoverColor = data.HoverColor or control.StartColor:lerp(control.PressColor,0.6)
			control.OutlineColor = data.OutlineColor
		end

		button.InputBegan:Connect(function(input)
			if disabled then return end

			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				if not holding then
					if mode == 1 then
						UI.Tween(button, { BackgroundTransparency = 0.25 }, UI.TI_FAST)
					elseif mode == 2 then
						UI.Tween(button, { BackgroundColor3 = control.HoverColor }, UI.TI_FAST)
					end
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				holding = true
				if mode == 1 then
					UI.Tween(button, { BackgroundTransparency = 0 }, UI.TI_FAST)
				elseif mode == 2 then
					UI.Tween(button, { BackgroundColor3 = control.PressColor }, UI.TI_FAST)
					if control.OutlineColor then button.BorderColor3 = control.PressColor end
				end
			end
		end)

		button.InputEnded:Connect(function(input)
			if disabled then return end

			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				if not holding then
					if mode == 1 then
						UI.Tween(button, { BackgroundTransparency = 1 }, UI.TI_MED)
					elseif mode == 2 then
						UI.Tween(button, { BackgroundColor3 = control.StartColor }, UI.TI_MED)
					end
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				holding = false
				if mode == 1 then
					UI.Tween(button, { BackgroundTransparency = Lib.CheckMouseInGui(button) and 0.25 or 1 }, UI.TI_FAST)
				elseif mode == 2 then
					UI.Tween(button, { BackgroundColor3 = Lib.CheckMouseInGui(button) and control.HoverColor or control.StartColor }, UI.TI_FAST)
					if control.OutlineColor then button.BorderColor3 = control.OutlineColor end
				end
			end
		end)

		control.Disable = function()
			disabled = true
			holding = false

			if mode == 1 then
				button.BackgroundTransparency = 1
			elseif mode == 2 then
				button.BackgroundColor3 = control.StartColor
			end
		end

		control.Enable = function()
			disabled = false
		end

		return control
	end

	Lib.FindAndRemove = function(t,item)
		local pos = table.find(t,item)
		if pos then table.remove(t,pos) end
	end

	Lib.AttachTo = function(obj,data)
		local target,posOffX,posOffY,sizeOffX,sizeOffY,resize,con
		local disabled = false

		local function update()
			if not obj or not target then return end

			local targetPos = target.AbsolutePosition
			local targetSize = target.AbsoluteSize
			obj.Position = UDim2.new(0,targetPos.X + posOffX,0,targetPos.Y + posOffY)
			if resize then obj.Size = UDim2.new(0,targetSize.X + sizeOffX,0,targetSize.Y + sizeOffY) end
		end

		local function setup(o,data)
			obj = o
			data = data or {}
			target = data.Target
			posOffX = data.PosOffX or 0
			posOffY = data.PosOffY or 0
			sizeOffX = data.SizeOffX or 0
			sizeOffY = data.SizeOffY or 0
			resize = data.Resize or false

			if con then con:Disconnect() con = nil end
			if target then
				con = target.Changed:Connect(function(prop)
					if not disabled and (prop == "AbsolutePosition" or prop == "AbsoluteSize") then
						update()
					end
				end)
			end

			update()
		end
		setup(obj,data)

		return {
			SetData = function(obj,data)
				setup(obj,data)
			end,
			Enable = function()
				disabled = false
				update()
			end,
			Disable = function()
				disabled = true
			end,
			Destroy = function()
				if con then
					con:Disconnect()
					con = nil
				end
			end,
		}
	end

	Lib.ProtectedGuis = {}

	Lib.ShowGui = Main.SecureGui

	Lib.ColorToBytes = function(col)
		local round = math.round
		return string.format("%d, %d, %d",round(col.r*255),round(col.g*255),round(col.b*255))
	end

	Lib.ReadFile = function(filename)
		if not env.readfile then return end

		local s,contents = pcall(env.readfile,filename)
		if s and contents then return contents end
	end

	Lib.DeferFunc = function(f,...)
		signalWait(renderStepped)
		return f(...)
	end

	Lib.LoadCustomAsset = function(filepath)
		if not env.getcustomasset or not env.isfile or not env.isfile(filepath) then return end

		return env.getcustomasset(filepath)
	end

	Lib.FetchCustomAsset = function(url,filepath)
		if not env.writefile then return end

		local s,data = pcall(Main.HttpGet,url)
		if not s or not data then return end

		env.writefile(filepath,data)
		return Lib.LoadCustomAsset(filepath)
	end
	
	local currentfilename, currentextension, currentclickhandler
	currentclickhandler = function() end
	Lib.SaveAsPrompt = function(filename, codeToSave, ext)		
		local win = ScriptViewer.SaveAsWindow
		if not win then
			win = Lib.Window.new()
			win.Alignable = false
			win.Resizable = false
			win:SetTitle("Save As")
			win:SetSize(340,136)

			local saveButton = Lib.Button.new()
			local nameLabel = Lib.Label.new()
			nameLabel.Text = "File Name"
			nameLabel.Position = UDim2.new(0,12,0,12)
			nameLabel.Size = UDim2.new(1,-24,0,16)
			nameLabel.TextSize = 11
			nameLabel.TextColor3 = UI.Colors.TextMuted
			win:Add(nameLabel)

			local nameBox = Lib.ViewportTextBox.new()
			nameBox.Position = UDim2.new(0,12,0,32)
			nameBox.Size = UDim2.new(1,-24,0,28)
			win:Add(nameBox,"NameBox")

			nameBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
				saveButton:SetDisabled(#nameBox:GetText() == 0)
			end)

			local errorLabel = Lib.Label.new()
			errorLabel.Text = ""
			errorLabel.Position = UDim2.new(0,12,0,62)
			errorLabel.Size = UDim2.new(1,-24,0,16)
			errorLabel.TextSize = 11
			errorLabel.TextColor3 = UI.Colors.Danger
			win.ErrorLabel = errorLabel
			win:Add(errorLabel,"Error")

			local cancelButton = Lib.Button.new()
			cancelButton.AnchorPoint = Vector2.new(1,1)
			cancelButton.Text = "Cancel"
			cancelButton.Position = UDim2.new(1,-12,1,-10)
			cancelButton.Size = UDim2.new(0.5,-16,0,28)
			cancelButton.OnClick:Connect(function()
				win:Close()
			end)
			win:Add(cancelButton)

			saveButton.Text = "Save"
			saveButton.AnchorPoint = Vector2.new(0,1)
			saveButton.Position = UDim2.new(0,12,1,-10)
			saveButton.Size = UDim2.new(0.5,-16,0,28)
			saveButton.Gui.BackgroundColor3 = UI.Colors.Accent
			saveButton.Anim.StartColor = UI.Colors.Accent
			saveButton.Anim.HoverColor = UI.Colors.AccentHover
			saveButton.Anim.PressColor = UI.Colors.AccentPress
			saveButton.OnClick:Connect(function()
				currentclickhandler()
			end)

			win:Add(saveButton,"SaveButton")

			ScriptViewer.SaveAsWindow = win
		end

		currentclickhandler = function()
			if type(codeToSave) == "string" then
				filename = (win.Elements.NameBox.TextBox.Text ~= "" and win.Elements.NameBox.TextBox.Text) or filename
				currentextension = ext or filename:match("%.([^%.]+)$") or "txt"
				filename = filename:gsub("%.[^.]+$", "") .. "." .. currentextension

				local codeText = codeToSave or ""
				if env.writefile then
					local s, msg = pcall(env.writefile, filename, codeText)
					if not s then
						win.Elements.Error.Text = "Error: " .. msg
						task.spawn(error, msg)
						task.wait(1)
					end
				else
					win.Elements.Error.Text = "Your executor does not support 'writefile'"
					task.wait(1)
				end
			elseif type(codeToSave) == "function" then
				filename = (win.Elements.NameBox.TextBox.Text ~= "" and win.Elements.NameBox.TextBox.Text) or filename
				currentextension = ext or filename:match("%.([^%.]+)$") or "txt"
				filename = filename:gsub("%.[^.]+$", "") .. "." .. currentextension

				local s, msg = pcall(codeToSave,filename) -- callback
				if not s then
					win.Elements.Error.Text = "Error: " .. msg
					task.spawn(error, msg)
					Lib.FastWait(1)
				end
			end
			win:Close()
		end

		win:SetTitle("Save As")
		win.Elements.Error.Text = ""
		win.Elements.NameBox:SetText(filename or "")
		
		win.Elements.SaveButton:SetDisabled(#win.Elements.NameBox:GetText() == 0)
		
		win:Show()
	end

	-- Classes

	Lib.Signal = (function()
		local funcs = {}

		local disconnect = function(con)
			local pos = table.find(con.Signal.Connections,con)
			if pos then table.remove(con.Signal.Connections,pos) end
		end

		funcs.Connect = function(self,func)
			if type(func) ~= "function" then error("Attempt to connect a non-function") end		
			local con = {
				Signal = self,
				Func = func,
				Disconnect = disconnect
			}
			self.Connections[#self.Connections+1] = con
			return con
		end

		local function signalErrHandler(e)
			warn(tostring(e) .. "\n" .. debug.traceback())
		end

		funcs.Fire = function(self,...)
			local cons = self.Connections
			for i = 1, #cons do
				local v = cons[i]
				if v then
					xpcall(coroutine.wrap(v.Func), signalErrHandler, ...)
				end
			end
		end

		local mt = {
			__index = funcs,
			__tostring = function(self)
				return "Signal: " .. tostring(#self.Connections) .. " Connections"
			end
		}

		local function new()
			local obj = {}
			obj.Connections = {}

			return setmetatable(obj,mt)
		end

		return {new = new}
	end)()

	Lib.Set = (function()
		local funcs = {}

		funcs.Add = function(self,obj)
			if self.Map[obj] then return end

			local list = self.List
			list[#list+1] = obj
			self.Map[obj] = true
			self.Changed:Fire()
		end

		funcs.AddTable = function(self,t)
			local changed
			local list,map = self.List,self.Map
			for i = 1,#t do
				local elem = t[i]
				if not map[elem] then
					list[#list+1] = elem
					map[elem] = true
					changed = true
				end
			end
			if changed then self.Changed:Fire() end
		end

		funcs.Remove = function(self,obj)
			if not self.Map[obj] then return end

			local list = self.List
			local pos = table.find(list,obj)
			if pos then table.remove(list,pos) end
			self.Map[obj] = nil
			self.Changed:Fire()
		end

		funcs.RemoveTable = function(self,t)
			local changed
			local list,map = self.List,self.Map
			local removeSet = {}
			for i = 1,#t do
				local elem = t[i]
				map[elem] = nil
				removeSet[elem] = true
			end

			for i = #list,1,-1 do
				local elem = list[i]
				if removeSet[elem] then
					table.remove(list,i)
					changed = true
				end
			end
			if changed then self.Changed:Fire() end
		end

		funcs.Set = function(self,obj)
			if #self.List == 1 and self.List[1] == obj then return end

			self.List = {obj}
			self.Map = {[obj] = true}
			self.Changed:Fire()
		end

		funcs.SetTable = function(self,t)
			local newList,newMap = {},{}
			self.List,self.Map = newList,newMap
			table.move(t,1,#t,1,newList)
			for i = 1,#t do
				newMap[t[i]] = true
			end
			self.Changed:Fire()
		end

		funcs.Clear = function(self)
			if #self.List == 0 then return end
			self.List = {}
			self.Map = {}
			self.Changed:Fire()
		end

		local mt = {__index = funcs}

		local function new()
			local obj = setmetatable({
				List = {},
				Map = {},
				Changed = Lib.Signal.new()
			},mt)

			return obj
		end

		return {new = new}
	end)()
	
	Lib.IconMap = (function()
		local funcs = {}
		local IconList = {
			Old = {
				MapId = 483448923,
				IconSize = 16,
				Witdh = 16,
				Height = 16,
				Icons = {
					["Accessory"] = 32;
					["Accoutrement"] = 32;
					["AdService"] = 73;
					["Animation"] = 60;
					["AnimationController"] = 60;
					["AnimationTrack"] = 60;
					["Animator"] = 60;
					["ArcHandles"] = 56;
					["AssetService"] = 72;
					["Attachment"] = 34;
					["Backpack"] = 20;
					["BadgeService"] = 75;
					["BallSocketConstraint"] = 89;
					["BillboardGui"] = 64;
					["BinaryStringValue"] = 4;
					["BindableEvent"] = 67;
					["BindableFunction"] = 66;
					["BlockMesh"] = 8;
					["BloomEffect"] = 90;
					["BlurEffect"] = 90;
					["BodyAngularVelocity"] = 14;
					["BodyForce"] = 14;
					["BodyGyro"] = 14;
					["BodyPosition"] = 14;
					["BodyThrust"] = 14;
					["BodyVelocity"] = 14;
					["BoolValue"] = 4;
					["BoxHandleAdornment"] = 54;
					["BrickColorValue"] = 4;
					["Camera"] = 5;
					["CFrameValue"] = 4;
					["CharacterMesh"] = 60;
					["Chat"] = 33;
					["ClickDetector"] = 41;
					["CollectionService"] = 30;
					["Color3Value"] = 4;
					["ColorCorrectionEffect"] = 90;
					["ConeHandleAdornment"] = 54;
					["Configuration"] = 58;
					["ContentProvider"] = 72;
					["ContextActionService"] = 41;
					["CoreGui"] = 46;
					["CoreScript"] = 18;
					["CornerWedgePart"] = 1;
					["CustomEvent"] = 4;
					["CustomEventReceiver"] = 4;
					["CylinderHandleAdornment"] = 54;
					["CylinderMesh"] = 8;
					["CylindricalConstraint"] = 89;
					["Debris"] = 30;
					["Decal"] = 7;
					["Dialog"] = 62;
					["DialogChoice"] = 63;
					["DoubleConstrainedValue"] = 4;
					["Explosion"] = 36;
					["FileMesh"] = 8;
					["Fire"] = 61;
					["Flag"] = 38;
					["FlagStand"] = 39;
					["FloorWire"] = 4;
					["Folder"] = 70;
					["ForceField"] = 37;
					["Frame"] = 48;
					["GamePassService"] = 19;
					["Glue"] = 34;
					["GuiButton"] = 52;
					["GuiMain"] = 47;
					["GuiService"] = 47;
					["Handles"] = 53;
					["HapticService"] = 84;
					["Hat"] = 45;
					["HingeConstraint"] = 89;
					["Hint"] = 33;
					["HopperBin"] = 22;
					["HttpService"] = 76;
					["Humanoid"] = 9;
					["ImageButton"] = 52;
					["ImageLabel"] = 49;
					["InsertService"] = 72;
					["IntConstrainedValue"] = 4;
					["IntValue"] = 4;
					["JointInstance"] = 34;
					["JointsService"] = 34;
					["Keyframe"] = 60;
					["KeyframeSequence"] = 60;
					["KeyframeSequenceProvider"] = 60;
					["Lighting"] = 13;
					["LineHandleAdornment"] = 54;
					["LocalScript"] = 18;
					["LogService"] = 87;
					["MarketplaceService"] = 46;
					["Message"] = 33;
					["Model"] = 2;
					["ModuleScript"] = 71;
					["Motor"] = 34;
					["Motor6D"] = 34;
					["MoveToConstraint"] = 89;
					["NegateOperation"] = 78;
					["NetworkClient"] = 16;
					["NetworkReplicator"] = 29;
					["NetworkServer"] = 15;
					["NumberValue"] = 4;
					["ObjectValue"] = 4;
					["Pants"] = 44;
					["ParallelRampPart"] = 1;
					["Part"] = 1;
					["ParticleEmitter"] = 69;
					["PartPairLasso"] = 57;
					["PathfindingService"] = 37;
					["Platform"] = 35;
					["Player"] = 12;
					["PlayerGui"] = 46;
					["Players"] = 21;
					["PlayerScripts"] = 82;
					["PointLight"] = 13;
					["PointsService"] = 83;
					["Pose"] = 60;
					["PrismaticConstraint"] = 89;
					["PrismPart"] = 1;
					["PyramidPart"] = 1;
					["RayValue"] = 4;
					["ReflectionMetadata"] = 86;
					["ReflectionMetadataCallbacks"] = 86;
					["ReflectionMetadataClass"] = 86;
					["ReflectionMetadataClasses"] = 86;
					["ReflectionMetadataEnum"] = 86;
					["ReflectionMetadataEnumItem"] = 86;
					["ReflectionMetadataEnums"] = 86;
					["ReflectionMetadataEvents"] = 86;
					["ReflectionMetadataFunctions"] = 86;
					["ReflectionMetadataMember"] = 86;
					["ReflectionMetadataProperties"] = 86;
					["ReflectionMetadataYieldFunctions"] = 86;
					["RemoteEvent"] = 80;
					["RemoteFunction"] = 79;
					["ReplicatedFirst"] = 72;
					["ReplicatedStorage"] = 72;
					["RightAngleRampPart"] = 1;
					["RocketPropulsion"] = 14;
					["RodConstraint"] = 89;
					["RopeConstraint"] = 89;
					["Rotate"] = 34;
					["RotateP"] = 34;
					["RotateV"] = 34;
					["RunService"] = 66;
					["ScreenGui"] = 47;
					["Script"] = 6;
					["ScrollingFrame"] = 48;
					["Seat"] = 35;
					["Selection"] = 55;
					["SelectionBox"] = 54;
					["SelectionPartLasso"] = 57;
					["SelectionPointLasso"] = 57;
					["SelectionSphere"] = 54;
					["ServerScriptService"] = 0;
					["ServerStorage"] = 74;
					["Shirt"] = 43;
					["ShirtGraphic"] = 40;
					["SkateboardPlatform"] = 35;
					["Sky"] = 28;
					["SlidingBallConstraint"] = 89;
					["Smoke"] = 59;
					["Snap"] = 34;
					["Sound"] = 11;
					["SoundService"] = 31;
					["Sparkles"] = 42;
					["SpawnLocation"] = 25;
					["SpecialMesh"] = 8;
					["SphereHandleAdornment"] = 54;
					["SpotLight"] = 13;
					["SpringConstraint"] = 89;
					["StarterCharacterScripts"] = 82;
					["StarterGear"] = 20;
					["StarterGui"] = 46;
					["StarterPack"] = 20;
					["StarterPlayer"] = 88;
					["StarterPlayerScripts"] = 82;
					["Status"] = 2;
					["StringValue"] = 4;
					["SunRaysEffect"] = 90;
					["SurfaceGui"] = 64;
					["SurfaceLight"] = 13;
					["SurfaceSelection"] = 55;
					["Team"] = 24;
					["Teams"] = 23;
					["TeleportService"] = 81;
					["Terrain"] = 65;
					["TerrainRegion"] = 65;
					["TestService"] = 68;
					["TextBox"] = 51;
					["TextButton"] = 51;
					["TextLabel"] = 50;
					["Texture"] = 10;
					["TextureTrail"] = 4;
					["Tool"] = 17;
					["TouchTransmitter"] = 37;
					["TrussPart"] = 1;
					["UnionOperation"] = 77;
					["UserInputService"] = 84;
					["Vector3Value"] = 4;
					["VehicleSeat"] = 35;
					["VelocityMotor"] = 34;
					["WedgePart"] = 1;
					["Weld"] = 34;
					["Workspace"] = 19;

				}
			},
			Vanilla3 = {
				MapId = (114851699900089),
				IconSize = 32,
				Witdh = 25,
				Height = 25,
				Icons = {
					Accessory = 1,
					Accoutrement = 2,
					Actor = 3,
					AdGui = 4,
					AdPortal = 5,
					AdService = 6,
					AdvancedDragger = 7,
					AirController = 8,
					AlignOrientation = 9,
					AlignPosition = 10,
					AnalysticsService = 11,
					AnalysticsSettings = 12,
					AnalyticsService = 13,
					AngularVelocity = 14,
					Animation = 15,
					AnimationClip = 16,
					AnimationClipProvider = 17,
					AnimationController = 18,
					AnimationFromVideoCreatorService = 19,
					AnimationFromVideoCreatorStudioService = 20,
					AnimationRigData = 21,
					AnimationStreamTrack = 22,
					AnimationTrack = 23,
					Animator = 24,
					AppStorageService = 25,
					AppUpdateService = 26,
					ArcHandles = 27,
					AssetCounterService = 28,
					AssetDeliveryProxy = 29,
					AssetImportService = 30,
					AssetImportSession = 31,
					AssetManagerService = 32,
					AssetService = 33,
					AssetSoundEffect = 34,
					Atmosphere = 35,
					Attachment = 36,
					AvatarEditorService = 37,
					AvatarImportService = 38,
					Backpack = 39,
					BackpackItem = 40,
					BadgeService = 41,
					BallSocketConstraint = 42,
					BasePart = 43,
					BasePlayerGui = 44,
					BaseScript = 45,
					BaseWrap = 46,
					Beam = 47,
					BevelMesh = 48,
					BillboardGui = 49,
					BinaryStringValue = 50,
					BindableEvent = 51,
					BindableFunction = 52,
					BlockMesh = 53,
					BloomEffect = 54,
					BlurEffect = 55,
					BodyAngularVelocity = 56,
					BodyColors = 57,
					BodyForce = 58,
					BodyGyro = 59,
					BodyMover = 60,
					BodyPosition = 61,
					BodyThrust = 62,
					BodyVelocity = 63,
					Bone = 64,
					BoolValue = 65,
					BoxHandleAdornment = 66,
					Breakpoint = 67,
					BreakpointManager = 68,
					BrickColorValue = 69,
					BrowserService = 70,
					BubbleChatConfiguration = 71,
					BulkImportService = 72,
					CacheableContentProvider = 73,
					CalloutService = 74,
					Camera = 75,
					CanvasGroup = 76,
					CatalogPages = 77,
					CFrameValue = 78,
					ChangeHistoryService = 79,
					ChannelSelectorSoundEffect = 80,
					CharacterAppearance = 81,
					CharacterMesh = 82,
					Chat = 83,
					ChatInputBarConfiguration = 84,
					ChatWindowConfiguration = 85,
					ChorusSoundEffect = 86,
					ClickDetector = 87,
					ClientReplicator = 88,
					ClimbController = 89,
					Clothing = 90,
					Clouds = 91,
					ClusterPacketCache = 92,
					CollectionService = 93,
					Color3Value = 94,
					ColorCorrectionEffect = 95,
					CommandInstance = 96,
					CommandService = 97,
					CompressorSoundEffect = 98,
					ConeHandleAdornment = 99,
					Configuration = 100,
					ConfigureServerService = 101,
					Constraint = 102,
					ContentProvider = 103,
					ContextActionService = 104,
					Controller = 105,
					ControllerBase = 106,
					ControllerManager = 107,
					ControllerService = 108,
					CookiesService = 109,
					CoreGui = 110,
					CorePackages = 111,
					CoreScript = 112,
					CoreScriptSyncService = 113,
					CornerWedgePart = 114,
					CrossDMScriptChangeListener = 115,
					CSGDictionaryService = 116,
					CurveAnimation = 117,
					CustomEvent = 118,
					CustomEventReceiver = 119,
					CustomSoundEffect = 120,
					CylinderHandleAdornment = 121,
					CylinderMesh = 122,
					CylindricalConstraint = 123,
					DataModel = 124,
					DataModelMesh = 125,
					DataModelPatchService = 126,
					DataModelSession = 127,
					DataStore = 128,
					DataStoreIncrementOptions = 129,
					DataStoreInfo = 130,
					DataStoreKey = 131,
					DataStoreKeyInfo = 132,
					DataStoreKeyPages = 133,
					DataStoreListingPages = 134,
					DataStoreObjectVersionInfo = 135,
					DataStoreOptions = 136,
					DataStorePages = 137,
					DataStoreService = 138,
					DataStoreSetOptions = 139,
					DataStoreVersionPages = 140,
					Debris = 141,
					DebuggablePluginWatcher = 142,
					DebuggerBreakpoint = 143,
					DebuggerConnection = 144,
					DebuggerConnectionManager = 145,
					DebuggerLuaResponse = 146,
					DebuggerManager = 147,
					DebuggerUIService = 148,
					DebuggerVariable = 149,
					DebuggerWatch = 150,
					DebugSettings = 151,
					Decal = 152,
					DepthOfFieldEffect = 153,
					DeviceIdService = 154,
					Dialog = 155,
					DialogChoice = 156,
					DistortionSoundEffect = 157,
					DockWidgetPluginGui = 158,
					DoubleConstrainedValue = 159,
					DraftsService = 160,
					Dragger = 161,
					DraggerService = 162,
					DynamicRotate = 163,
					EchoSoundEffect = 164,
					EmotesPages = 165,
					EqualizerSoundEffect = 166,
					EulerRotationCurve = 167,
					EventIngestService = 168,
					Explosion = 169,
					FaceAnimatorService = 170,
					FaceControls = 171,
					FaceInstance = 172,
					FacialAnimationRecordingService = 173,
					FacialAnimationStreamingService = 174,
					Feature = 175,
					File = 176,
					FileMesh = 177,
					Fire = 178,
					Flag = 179,
					FlagStand = 180,
					FlagStandService = 181,
					FlangeSoundEffect = 182,
					FloatCurve = 183,
					FloorWire = 184,
					FlyweightService = 185,
					Folder = 186,
					ForceField = 187,
					FormFactorPart = 188,
					Frame = 189,
					FriendPages = 190,
					FriendService = 191,
					FunctionalTest = 192,
					GamepadService = 193,
					GamePassService = 194,
					GameSettings = 195,
					GenericSettings = 196,
					Geometry = 197,
					GetTextBoundsParams = 198,
					GlobalDataStore = 199,
					GlobalSettings = 200,
					Glue = 201,
					GoogleAnalyticsConfiguration = 202,
					GroundController = 203,
					GroupService = 204,
					GuiBase = 205,
					GuiBase2d = 206,
					GuiBase3d = 207,
					GuiButton = 208,
					GuidRegistryService = 209,
					GuiLabel = 210,
					GuiMain = 211,
					GuiObject = 212,
					GuiService = 213,
					HandleAdornment = 214,
					Handles = 215,
					HandlesBase = 216,
					HapticService = 217,
					Hat = 218,
					HeightmapImporterService = 219,
					HiddenSurfaceRemovalAsset = 220,
					Highlight = 221,
					HingeConstraint = 222,
					Hint = 223,
					Hole = 224,
					Hopper = 225,
					HopperBin = 226,
					HSRDataContentProvider = 227,
					HttpRbxApiService = 228,
					HttpRequest = 229,
					HttpService = 230,
					Humanoid = 231,
					HumanoidController = 232,
					HumanoidDescription = 233,
					IKControl = 234,
					ILegacyStudioBridge = 235,
					ImageButton = 236,
					ImageHandleAdornment = 237,
					ImageLabel = 238,
					ImporterAnimationSettings = 239,
					ImporterBaseSettings = 240,
					ImporterFacsSettings = 241,
					ImporterGroupSettings = 242,
					ImporterJointSettings = 243,
					ImporterMaterialSettings = 244,
					ImporterMeshSettings = 245,
					ImporterRootSettings = 246,
					IncrementalPatchBuilder = 247,
					InputObject = 248,
					InsertService = 249,
					Instance = 250,
					InstanceAdornment = 251,
					IntConstrainedValue = 252,
					IntValue = 253,
					InventoryPages = 254,
					IXPService = 255,
					JointInstance = 256,
					JointsService = 257,
					KeyboardService = 258,
					Keyframe = 259,
					KeyframeMarker = 260,
					KeyframeSequence = 261,
					KeyframeSequenceProvider = 262,
					LanguageService = 263,
					LayerCollector = 264,
					LegacyStudioBridge = 265,
					Light = 266,
					Lighting = 267,
					LinearVelocity = 268,
					LineForce = 269,
					LineHandleAdornment = 270,
					LocalDebuggerConnection = 271,
					LocalizationService = 272,
					LocalizationTable = 273,
					LocalScript = 274,
					LocalStorageService = 275,
					LodDataEntity = 276,
					LodDataService = 277,
					LoginService = 278,
					LogService = 279,
					LSPFileSyncService = 280,
					LuaSettings = 281,
					LuaSourceContainer = 282,
					LuauScriptAnalyzerService = 283,
					LuaWebService = 284,
					ManualGlue = 285,
					ManualSurfaceJointInstance = 286,
					ManualWeld = 287,
					MarkerCurve = 288,
					MarketplaceService = 289,
					MaterialService = 290,
					MaterialVariant = 291,
					MemoryStoreQueue = 292,
					MemoryStoreService = 293,
					MemoryStoreSortedMap = 294,
					MemStorageConnection = 295,
					MemStorageService = 296,
					MeshContentProvider = 297,
					MeshPart = 298,
					Message = 299,
					MessageBusConnection = 300,
					MessageBusService = 301,
					MessagingService = 302,
					MetaBreakpoint = 303,
					MetaBreakpointContext = 304,
					MetaBreakpointManager = 305,
					Model = 306,
					ModuleScript = 307,
					Motor = 308,
					Motor6D = 309,
					MotorFeature = 310,
					Mouse = 311,
					MouseService = 312,
					MultipleDocumentInterfaceInstance = 313,
					NegateOperation = 314,
					NetworkClient = 315,
					NetworkMarker = 316,
					NetworkPeer = 317,
					NetworkReplicator = 318,
					NetworkServer = 319,
					NetworkSettings = 320,
					NoCollisionConstraint = 321,
					NonReplicatedCSGDictionaryService = 322,
					NotificationService = 323,
					NumberPose = 324,
					NumberValue = 325,
					ObjectValue = 326,
					OrderedDataStore = 327,
					OutfitPages = 328,
					PackageLink = 329,
					PackageService = 330,
					PackageUIService = 331,
					Pages = 332,
					Pants = 333,
					ParabolaAdornment = 334,
					Part = 335,
					PartAdornment = 336,
					ParticleEmitter = 337,
					PartOperation = 338,
					PartOperationAsset = 339,
					PatchMapping = 340,
					Path = 341,
					PathfindingLink = 342,
					PathfindingModifier = 343,
					PathfindingService = 344,
					PausedState = 345,
					PausedStateBreakpoint = 346,
					PausedStateException = 347,
					PermissionsService = 348,
					PhysicsService = 349,
					PhysicsSettings = 350,
					PitchShiftSoundEffect = 351,
					Plane = 352,
					PlaneConstraint = 353,
					Platform = 354,
					Player = 355,
					PlayerEmulatorService = 356,
					PlayerGui = 357,
					PlayerMouse = 358,
					Players = 359,
					PlayerScripts = 360,
					Plugin = 361,
					PluginAction = 362,
					PluginDebugService = 363,
					PluginDragEvent = 364,
					PluginGui = 365,
					PluginGuiService = 366,
					PluginManagementService = 367,
					PluginManager = 368,
					PluginManagerInterface = 369,
					PluginMenu = 370,
					PluginMouse = 371,
					PluginPolicyService = 372,
					PluginToolbar = 373,
					PluginToolbarButton = 374,
					PointLight = 375,
					PointsService = 376,
					PolicyService = 377,
					Pose = 378,
					PoseBase = 379,
					PostEffect = 380,
					PrismaticConstraint = 381,
					ProcessInstancePhysicsService = 382,
					ProximityPrompt = 383,
					ProximityPromptService = 384,
					PublishService = 385,
					PVAdornment = 386,
					PVInstance = 387,
					QWidgetPluginGui = 388,
					RayValue = 389,
					RbxAnalyticsService = 390,
					ReflectionMetadata = 391,
					ReflectionMetadataCallbacks = 392,
					ReflectionMetadataClass = 393,
					ReflectionMetadataClasses = 394,
					ReflectionMetadataEnum = 395,
					ReflectionMetadataEnumItem = 396,
					ReflectionMetadataEnums = 397,
					ReflectionMetadataEvents = 398,
					ReflectionMetadataFunctions = 399,
					ReflectionMetadataItem = 400,
					ReflectionMetadataMember = 401,
					ReflectionMetadataProperties = 402,
					ReflectionMetadataYieldFunctions = 403,
					RemoteDebuggerServer = 404,
					RemoteEvent = 405,
					RemoteFunction = 406,
					RenderingTest = 407,
					RenderSettings = 408,
					ReplicatedFirst = 409,
					ReplicatedStorage = 410,
					ReverbSoundEffect = 411,
					RigidConstraint = 412,
					RobloxPluginGuiService = 413,
					RobloxReplicatedStorage = 414,
					RocketPropulsion = 415,
					RodConstraint = 416,
					RopeConstraint = 417,
					Rotate = 418,
					RotateP = 419,
					RotateV = 420,
					RotationCurve = 421,
					RtMessagingService = 422,
					RunningAverageItemDouble = 423,
					RunningAverageItemInt = 424,
					RunningAverageTimeIntervalItem = 425,
					RunService = 426,
					RuntimeScriptService = 427,
					ScreenGui = 428,
					ScreenshotHud = 429,
					Script = 430,
					ScriptChangeService = 431,
					ScriptCloneWatcher = 432,
					ScriptCloneWatcherHelper = 433,
					ScriptContext = 434,
					ScriptDebugger = 435,
					ScriptDocument = 436,
					ScriptEditorService = 437,
					ScriptRegistrationService = 438,
					ScriptService = 439,
					ScrollingFrame = 440,
					Seat = 441,
					Selection = 442,
					SelectionBox = 443,
					SelectionLasso = 444,
					SelectionPartLasso = 445,
					SelectionPointLasso = 446,
					SelectionSphere = 447,
					ServerReplicator = 448,
					ServerScriptService = 449,
					ServerStorage = 450,
					ServiceProvider = 451,
					SessionService = 452,
					Shirt = 453,
					ShirtGraphic = 454,
					SkateboardController = 455,
					SkateboardPlatform = 456,
					Skin = 457,
					Sky = 458,
					SlidingBallConstraint = 459,
					Smoke = 460,
					Snap = 461,
					SnippetService = 462,
					SocialService = 463,
					SolidModelContentProvider = 464,
					Sound = 465,
					SoundEffect = 466,
					SoundGroup = 467,
					SoundService = 468,
					Sparkles = 469,
					SpawnerService = 470,
					SpawnLocation = 471,
					Speaker = 472,
					SpecialMesh = 473,
					SphereHandleAdornment = 474,
					SpotLight = 475,
					SpringConstraint = 476,
					StackFrame = 477,
					StandalonePluginScripts = 478,
					StandardPages = 479,
					StarterCharacterScripts = 480,
					StarterGear = 481,
					StarterGui = 482,
					StarterPack = 483,
					StarterPlayer = 484,
					StarterPlayerScripts = 485,
					Stats = 486,
					StatsItem = 487,
					Status = 488,
					StopWatchReporter = 489,
					StringValue = 490,
					Studio = 491,
					StudioAssetService = 492,
					StudioData = 493,
					StudioDeviceEmulatorService = 494,
					StudioHighDpiService = 495,
					StudioPublishService = 496,
					StudioScriptDebugEventListener = 497,
					StudioService = 498,
					StudioTheme = 499,
					SunRaysEffect = 500,
					SurfaceAppearance = 501,
					SurfaceGui = 502,
					SurfaceGuiBase = 503,
					SurfaceLight = 504,
					SurfaceSelection = 505,
					SwimController = 506,
					TaskScheduler = 507,
					Team = 508,
					TeamCreateService = 509,
					Teams = 510,
					TeleportAsyncResult = 511,
					TeleportOptions = 512,
					TeleportService = 513,
					TemporaryCageMeshProvider = 514,
					TemporaryScriptService = 515,
					Terrain = 516,
					TerrainDetail = 517,
					TerrainRegion = 518,
					TestService = 519,
					TextBox = 520,
					TextBoxService = 521,
					TextButton = 522,
					TextChannel = 523,
					TextChatCommand = 524,
					TextChatConfigurations = 525,
					TextChatMessage = 526,
					TextChatMessageProperties = 527,
					TextChatService = 528,
					TextFilterResult = 529,
					TextLabel = 530,
					TextService = 531,
					TextSource = 532,
					Texture = 533,
					ThirdPartyUserService = 534,
					ThreadState = 535,
					TimerService = 536,
					ToastNotificationService = 537,
					Tool = 538,
					ToolboxService = 539,
					Torque = 540,
					TorsionSpringConstraint = 541,
					TotalCountTimeIntervalItem = 542,
					TouchInputService = 543,
					TouchTransmitter = 544,
					TracerService = 545,
					TrackerStreamAnimation = 546,
					Trail = 547,
					Translator = 548,
					TremoloSoundEffect = 549,
					TriangleMeshPart = 550,
					TrussPart = 551,
					Tween = 552,
					TweenBase = 553,
					TweenService = 554,
					UGCValidationService = 555,
					UIAspectRatioConstraint = 556,
					UIBase = 557,
					UIComponent = 558,
					UIConstraint = 559,
					UICorner = 560,
					UIGradient = 561,
					UIGridLayout = 562,
					UIGridStyleLayout = 563,
					UILayout = 564,
					UIListLayout = 565,
					UIPadding = 566,
					UIPageLayout = 567,
					UIScale = 568,
					UISizeConstraint = 569,
					UIStroke = 570,
					UITableLayout = 571,
					UITextSizeConstraint = 572,
					UnionOperation = 573,
					UniversalConstraint = 574,
					UnvalidatedAssetService = 575,
					UserGameSettings = 576,
					UserInputService = 577,
					UserService = 578,
					UserSettings = 579,
					UserStorageService = 580,
					ValueBase = 581,
					Vector3Curve = 582,
					Vector3Value = 583,
					VectorForce = 584,
					VehicleController = 585,
					VehicleSeat = 586,
					VelocityMotor = 587,
					VersionControlService = 588,
					VideoCaptureService = 589,
					VideoFrame = 590,
					ViewportFrame = 591,
					VirtualInputManager = 592,
					VirtualUser = 593,
					VisibilityService = 594,
					Visit = 595,
					VoiceChannel = 596,
					VoiceChatInternal = 597,
					VoiceChatService = 598,
					VoiceSource = 599,
					VRService = 600,
					WedgePart = 601,
					Weld = 602,
					WeldConstraint = 603,
					WireframeHandleAdornment = 604,
					Workspace = 605,
					WorldModel = 606,
					WorldRoot = 607,
					WrapLayer = 608,
					WrapTarget = 609,

				}
			},
			NewDark = {
				MapId = 135148380892747,
				Icons = {
					Accessory = 1,
					Actor = 2,
					AdGui = 3,
					AdPortal = 4,
					AirController = 5,
					AlignOrientation = 6,
					AlignPosition = 7,
					AngularVelocity = 8,
					Animation = 9,
					AnimationConstraint = 10,
					AnimationController = 11,
					AnimationFromVideoCreatorService = 12,
					Animator = 13,
					ArcHandles = 14,
					Atmosphere = 15,
					Attachment = 16,
					AudioAnalyzer = 17,
					AudioChannelMixer = 18,
					AudioChannelSplitter = 19,
					AudioChorus = 20,
					AudioCompressor = 21,
					AudioDeviceInput = 22,
					AudioDeviceOutput = 23,
					AudioDistortion = 24,
					AudioEcho = 25,
					AudioEmitter = 26,
					AudioEqualizer = 27,
					AudioFader = 28,
					AudioFilter = 29,
					AudioFlanger = 30,
					AudioGate = 31,
					AudioLimiter = 32,
					AudioListener = 33,
					AudioPitchShifter = 34,
					AudioPlayer = 35,
					AudioRecorder = 36,
					AudioReverb = 37,
					AudioTextToSpeech = 38,
					AuroraScript = 39,
					AvatarEditorService = 40,
					AvatarSettings = 41,
					Backpack = 42,
					BallSocketConstraint = 43,
					BasePlate = 44,
					Beam = 45,
					BillboardGui = 46,
					BindableEvent = 47,
					BindableFunction = 48,
					BlockMesh = 49,
					BloomEffect = 50,
					BlurEffect = 51,
					BodyAngularVelocity = 52,
					BodyColors = 53,
					BodyForce = 54,
					BodyGyro = 55,
					BodyPosition = 56,
					BodyThrust = 57,
					BodyVelocity = 58,
					Bone = 59,
					BoolValue = 60,
					BoxHandleAdornment = 61,
					Breakpoint = 62,
					BrickColorValue = 63,
					BubbleChatConfiguration = 64,
					Buggaroo = 65,
					Camera = 66,
					CanvasGroup = 67,
					CFrameValue = 68,
					ChannelTabsConfiguration = 69,
					CharacterControllerManager = 70,
					CharacterMesh = 71,
					Chat = 72,
					ChatInputBarConfiguration = 73,
					ChatWindowConfiguration = 74,
					ChorusSoundEffect = 75,
					Class = 76,
					Cleanup = 77,
					ClickDetector = 78,
					ClientReplicator = 79,
					ClimbController = 80,
					Clouds = 81,
					Color = 82,
					ColorCorrectionEffect = 83,
					CompressorSoundEffect = 84,
					ConeHandleAdornment = 85,
					Configuration = 86,
					Constant = 87,
					Constructor = 88,
					Controller = 89,
					CoreGui = 90,
					CornerWedgePart = 91,
					CylinderHandleAdornment = 92,
					CylindricalConstraint = 93,
					Decal = 94,
					DepthOfFieldEffect = 95,
					Dialog = 96,
					DialogChoice = 97,
					DistortionSoundEffect = 98,
					DragDetector = 99,
					EchoSoundEffect = 100,
					EditableImage = 101,
					EditableMesh = 102,
					Enum = 103,
					EnumMember = 104,
					EqualizerSoundEffect = 105,
					Event = 106,
					Explosion = 107,
					FaceControls = 108,
					Field = 109,
					File = 110,
					Fire = 111,
					FlangeSoundEffect = 112,
					Folder = 113,
					ForceField = 114,
					Frame = 115,
					Function = 116,
					GameSettings = 117,
					GroundController = 118,
					Handles = 119,
					HapticEffect = 120,
					HapticService = 121,
					HeightmapImporterService = 122,
					Highlight = 123,
					HingeConstraint = 124,
					Humanoid = 125,
					HumanoidDescription = 126,
					IKControl = 127,
					ImageButton = 128,
					ImageHandleAdornment = 129,
					ImageLabel = 130,
					InputAction = 131,
					InputBinding = 132,
					InputContext = 133,
					Interface = 134,
					IntersectOperation = 135,
					Keyword = 136,
					Lighting = 137,
					LinearVelocity = 138,
					LineForce = 139,
					LineHandleAdornment = 140,
					LocalFile = 141,
					LocalizationService = 142,
					LocalizationTable = 143,
					LocalScript = 144,
					MaterialService = 145,
					MaterialVariant = 146,
					MemoryStoreService = 147,
					MeshPart = 148,
					Meshparts = 149,
					MessagingService = 150,
					Method = 151,
					Model = 152,
					Modelgroups = 153,
					Module = 154,
					ModuleScript = 155,
					Motor6D = 156,
					NegateOperation = 157,
					NetworkClient = 158,
					NoCollisionConstraint = 159,
					Operator = 160,
					PackageLink = 161,
					Pants = 162,
					Part = 163,
					ParticleEmitter = 164,
					Path2D = 165,
					PathfindingLink = 166,
					PathfindingModifier = 167,
					PathfindingService = 168,
					PitchShiftSoundEffect = 169,
					Place = 170,
					Placeholder = 171,
					Plane = 172,
					PlaneConstraint = 173,
					Player = 174,
					Players = 175,
					PluginGuiService = 176,
					PointLight = 177,
					PrismaticConstraint = 178,
					Property = 179,
					ProximityPrompt = 180,
					PublishService = 181,
					Reference = 182,
					RemoteEvent = 183,
					RemoteFunction = 184,
					RenderingTest = 185,
					ReplicatedFirst = 186,
					ReplicatedScriptService = 187,
					ReplicatedStorage = 188,
					ReverbSoundEffect = 189,
					RigidConstraint = 190,
					RobloxPluginGuiService = 191,
					RocketPropulsion = 192,
					RodConstraint = 193,
					RopeConstraint = 194,
					Rotate = 195,
					ScreenGui = 196,
					Script = 197,
					ScrollingFrame = 198,
					Seat = 199,
					Selected_Workspace = 200,
					SelectionBox = 201,
					SelectionSphere = 202,
					ServerScriptService = 203,
					ServerStorage = 204,
					Service = 205,
					Shirt = 206,
					ShirtGraphic = 207,
					SkinnedMeshPart = 208,
					Sky = 209,
					Smoke = 210,
					Snap = 211,
					Snippet = 212,
					SocialService = 213,
					Sound = 214,
					SoundEffect = 215,
					SoundGroup = 216,
					SoundService = 217,
					Sparkles = 218,
					SpawnLocation = 219,
					SpecialMesh = 220,
					SphereHandleAdornment = 221,
					SpotLight = 222,
					SpringConstraint = 223,
					StandalonePluginScripts = 224,
					StarterCharacterScripts = 225,
					StarterGui = 226,
					StarterPack = 227,
					StarterPlayer = 228,
					StarterPlayerScripts = 229,
					Struct = 230,
					StyleDerive = 231,
					StyleLink = 232,
					StyleRule = 233,
					StyleSheet = 234,
					SunRaysEffect = 235,
					SurfaceAppearance = 236,
					SurfaceGui = 237,
					SurfaceLight = 238,
					SurfaceSelection = 239,
					SwimController = 240,
					TaskScheduler = 241,
					Team = 242,
					Teams = 243,
					Terrain = 244,
					TerrainDetail = 245,
					TestService = 246,
					TextBox = 247,
					TextBoxService = 248,
					TextButton = 249,
					TextChannel = 250,
					TextChatCommand = 251,
					TextChatService = 252,
					TextLabel = 253,
					TextString = 254,
					Texture = 255,
					Tool = 256,
					Torque = 257,
					TorsionSpringConstraint = 258,
					Trail = 259,
					TremoloSoundEffect = 260,
					TrussPart = 261,
					TypeParameter = 262,
					UGCValidationService = 263,
					UIAspectRatioConstraint = 264,
					UICorner = 265,
					UIDragDetector = 266,
					UIFlexItem = 267,
					UIGradient = 268,
					UIGridLayout = 269,
					UIListLayout = 270,
					UIPadding = 271,
					UIPageLayout = 272,
					UIScale = 273,
					UISizeConstraint = 274,
					UIStroke = 275,
					UITableLayout = 276,
					UITextSizeConstraint = 277,
					UnionOperation = 278,
					Unit = 279,
					UniversalConstraint = 280,
					UnreliableRemoteEvent = 281,
					UpdateAvailable = 282,
					UserService = 283,
					Value = 284,
					Variable = 285,
					VectorForce = 286,
					VehicleSeat = 287,
					VideoDisplay = 288,
					VideoFrame = 289,
					VideoPlayer = 290,
					ViewportFrame = 291,
					VirtualUser = 292,
					VoiceChannel = 293,
					Voicechat = 294,
					VoiceChatService = 295,
					VRService = 296,
					WedgePart = 297,
					Weld = 298,
					WeldConstraint = 299,
					Wire = 300,
					WireframeHandleAdornment = 301,
					Workspace = 302,
					WorldModel = 303,
					WrapDeformer = 304,
					WrapLayer = 305,
					WrapTarget = 306,
					
					Color3Value = 284,
					IntValue = 284,
					NumberValue = 284,
					ObjectValue = 284,
					RayValue = 284,
					StringValue = 284,
					Vector3Value = 284,
				},
				IconSize = 32,
				Witdh = 18,
				Height = 18,
			},
			NewLight = {
				MapId = "",
				Icons = {
					Class = "rbxasset://studio_svg_textures/Shared/InsertableObjects/Light/Standard/",
				},
				IconSize = 16,
				Witdh = 18,
				Height = 18,
			}
		}
		if Settings.ClassIcon and IconList[Settings.ClassIcon] then
			funcs.ExplorerIcons = {
				["MapId"] = IconList[Settings.ClassIcon].MapId,
				["Icons"] = IconList[Settings.ClassIcon].Icons,
				["IconSize"] = IconList[Settings.ClassIcon].IconSize,
				["Witdh"] = IconList[Settings.ClassIcon].Witdh,
				["Height"] = IconList[Settings.ClassIcon].Height}
		else
			funcs.ExplorerIcons = { ["MapId"] = IconList.Old.MapId, ["Icons"] = IconList.Old.Icons, ["IconSize"] = IconList.Old.IconSize }
		end
		
		

		funcs.GetLabel = function(self)
			local label = Instance.new("ImageLabel")
			self:SetupLabel(label)
			return label
		end

		funcs.SetupLabel = function(self,obj)
			obj.BackgroundTransparency = 1
			obj.ImageRectOffset = Vector2.new(0, 0)
			obj.ImageRectSize = Vector2.new(self.IconSizeX, self.IconSizeY)
			obj.ScaleType = Enum.ScaleType.Crop
			obj.Size = UDim2.new(0, self.IconSizeX, 0, self.IconSizeY)
		end

		funcs.Display = function(self,obj,index)
			obj.Image = self.MapId
			obj.ImageRectSize = Vector2.new(self.IconSizeX, self.IconSizeY)
			if not self.NumX then
				obj.ImageRectOffset = Vector2.new(self.IconSizeX*index, 0)
			else
				obj.ImageRectOffset = Vector2.new(self.IconSizeX*(index % self.NumX), self.IconSizeY*math.floor(index / self.NumX))
			end
		end

		funcs.DisplayByKey = function(self, obj, key)
			if self.IndexDict[key] then
				self:Display(obj, self.IndexDict[key])
			else
				local rmdEntry = RMD.Classes[obj.ClassName]
				Explorer.ClassIcons:Display(obj, rmdEntry and rmdEntry.ExplorerImageIndex or 0)
			end
		end

		funcs.IconDehash = function(self, _id)
			return math.floor(_id / 14 % 14), math.floor(_id % 14)
		end
		
		local explorerIconRectCache = {}
		local explorerIconThemeCache = nil
		local explorerIconSizeVec = nil
		local explorerIconOffset16 = UDim2.fromOffset(16, 16)

		funcs.GetExplorerIcon = function(self, obj, index)
			local theme = Settings.ClassIcon
			if explorerIconThemeCache ~= theme then
				table.clear(explorerIconRectCache)
				explorerIconThemeCache = theme
				local sz = funcs.ExplorerIcons and funcs.ExplorerIcons.IconSize or 16
				explorerIconSizeVec = Vector2.new(sz, sz)
			end

			if theme == "Vanilla3" then
				local cached = explorerIconRectCache[index]
				if not cached then
					local idx = (self.ExplorerIcons.Icons[index] or 250) - 1
					local h = funcs.ExplorerIcons.Height
					local sz = funcs.ExplorerIcons.IconSize
					cached = Vector2.new(sz * (idx % h), sz * math.floor(idx / h))
					explorerIconRectCache[index] = cached
				end
				obj.Size = explorerIconOffset16
				obj.ImageRectOffset = cached
				obj.ImageRectSize = explorerIconSizeVec
			elseif theme == "NewLight" or theme == "NewDark" then
				local cached = explorerIconRectCache[index]
				if not cached then
					local icons = self.ExplorerIcons.Icons
					local rawIdx = icons[index]
					if not rawIdx then
						local apiCls = API and API.Classes and API.Classes[index]
						local isService = apiCls and apiCls.Tags and apiCls.Tags.Service
						rawIdx = (isService and icons.Service) or icons.Placeholder or 1
					end
					local idx = rawIdx - 1
					local h = funcs.ExplorerIcons.Height
					local sz = funcs.ExplorerIcons.IconSize
					cached = Vector2.new(sz * (idx % h), sz * math.floor(idx / h))
					explorerIconRectCache[index] = cached
				end
				obj.Size = explorerIconOffset16
				obj.ImageRectOffset = cached
				obj.ImageRectSize = explorerIconSizeVec
			else
				local cached = explorerIconRectCache[index]
				if not cached then
					local idx = (self.ExplorerIcons.Icons[index] or 0)
					local row, col = self:IconDehash(idx)
					local sz = funcs.ExplorerIcons.IconSize
					local pad, border = 2, 1
					cached = {
						UDim2.new(-col - (pad * (col + 1) + border) / sz, 0, -row - (pad * (row + 1) + border) / sz, 0),
						UDim2.new(256 / sz, 0, 256 / sz, 0)
					}
					explorerIconRectCache[index] = cached
				end
				obj.Position = cached[1]
				obj.Size = cached[2]
			end
		end

		local iconLabelCache = setmetatable({}, { __mode = "k" })
		funcs.DisplayExplorerIcons = function(self, Frame, index)
			local obj = iconLabelCache[Frame]
			if not obj or obj.Parent ~= Frame then
				obj = Frame:FindFirstChild("IconMap")
				if not obj then
					Frame.ClipsDescendants = true
					obj = Instance.new("ImageLabel")
					obj.BackgroundTransparency = 1
					obj.Image = "rbxassetid://" .. tostring(self.ExplorerIcons.MapId)
					obj.Name = "IconMap"
					obj.Parent = Frame
				end
				iconLabelCache[Frame] = obj
			end
			self:GetExplorerIcon(obj, index)
		end

		funcs.SetDict = function(self,dict)
			self.IndexDict = dict
		end

		local mt = {}
		mt.__index = funcs

		local function new(mapId,mapSizeX,mapSizeY,iconSizeX,iconSizeY)
			local obj = setmetatable({
				MapId = mapId,
				MapSizeX = mapSizeX,
				MapSizeY = mapSizeY,
				IconSizeX = iconSizeX,
				IconSizeY = iconSizeY,
				NumX = mapSizeX/iconSizeX,
				IndexDict = {}
			}, mt)
			return obj
		end

		local function newLinear(mapId,iconSizeX,iconSizeY)
			local obj = setmetatable({
				MapId = mapId,
				IconSizeX = iconSizeX,
				IconSizeY = iconSizeY,
				IndexDict = {}
			},mt)
			return obj
		end
		
		local function getIconDataFromName(name)
			return IconList[name] or error("Name not found")
		end

		return {new = new, newLinear = newLinear, getIconDataFromName = getIconDataFromName}
	end)()

	Lib.ScrollBar = (function()
		local funcs = {}
		local user = service.UserInputService
		local mouse = plr:GetMouse()
		local checkMouseInGui = Lib.CheckMouseInGui
		local createArrow = Lib.CreateArrow

		local function drawThumb(self)
			local total = self.TotalSpace
			local visible = self.VisibleSpace
			local index = self.Index
			local scrollThumb = self.GuiElems.ScrollThumb
			local scrollThumbFrame = self.GuiElems.ScrollThumbFrame

			if not (self:CanScrollUp()	or self:CanScrollDown()) then
				scrollThumb.Visible = false
			else
				scrollThumb.Visible = true
			end

			if self.Horizontal then
				scrollThumb.Size = UDim2.new(visible/total,0,0,6)
				if scrollThumb.AbsoluteSize.X < 24 then
					scrollThumb.Size = UDim2.new(0,24,0,6)
				end
				local fs = math.max(1, scrollThumbFrame.AbsoluteSize.X)
				local bs = scrollThumb.AbsoluteSize.X
				scrollThumb.Position = UDim2.new(self:GetScrollPercent()*(fs-bs)/fs,0,0.5,-3)
			else
				scrollThumb.Size = UDim2.new(0,6,visible/total,0)
				if scrollThumb.AbsoluteSize.Y < 24 then
					scrollThumb.Size = UDim2.new(0,6,0,24)
				end
				local fs = math.max(1, scrollThumbFrame.AbsoluteSize.Y)
				local bs = scrollThumb.AbsoluteSize.Y
				scrollThumb.Position = UDim2.new(0.5,-3,self:GetScrollPercent()*(fs-bs)/fs,0)
			end
		end

		local function createFrame(self)
			local sbW = UI.ScrollBarWidth
			local newFrame = createSimple("Frame",{Style=0,Active=true,AnchorPoint=Vector2.new(0,0),BackgroundColor3=UI.Colors.Surface0,BackgroundTransparency=0.4,BorderSizePixel=0,ClipsDescendants=false,Draggable=false,Position=UDim2.new(1,-sbW,0,0),Rotation=0,Selectable=false,Size=UDim2.new(0,sbW,1,0),SizeConstraint=0,Visible=true,ZIndex=1,Name="ScrollBar",})
			local button1, button2

			-- Keep invisible Up/Down/Left/Right stubs for backwards compatibility with callers referencing scrollbar.Gui.Up
			if self.Horizontal then
				newFrame.Size = UDim2.new(1,0,0,sbW)
				button1 = createSimple("ImageButton",{Parent = newFrame, Name = "Left", Size = UDim2.new(0,0,0,0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false})
				createSimple("Frame",{Name="Arrow",BackgroundTransparency=1,Parent=button1})
				button2 = createSimple("ImageButton",{Parent = newFrame, Name = "Right", Size = UDim2.new(0,0,0,0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false})
				createSimple("Frame",{Name="Arrow",BackgroundTransparency=1,Parent=button2})
			else
				newFrame.Size = UDim2.new(0,sbW,1,0)
				button1 = createSimple("ImageButton",{Parent = newFrame, Name = "Up", Size = UDim2.new(0,0,0,0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false})
				createSimple("Frame",{Name="Arrow",BackgroundTransparency=1,Parent=button1})
				button2 = createSimple("ImageButton",{Parent = newFrame, Name = "Down", Size = UDim2.new(0,0,0,0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false})
				createSimple("Frame",{Name="Arrow",BackgroundTransparency=1,Parent=button2})
			end

			local scrollThumbFrame = createSimple("ImageButton", {
				BackgroundTransparency = 1,
				Parent = newFrame
			})
			if self.Horizontal then
				scrollThumbFrame.Position = UDim2.new(0,4,0,0)
				scrollThumbFrame.Size = UDim2.new(1,-8,1,0)
			else
				scrollThumbFrame.Position = UDim2.new(0,0,0,4)
				scrollThumbFrame.Size = UDim2.new(1,0,1,-8)
			end

			local scrollThumb = createSimple("Frame", {
				BackgroundColor3 = UI.Colors.Surface3,
				BackgroundTransparency = 0.1,
				BorderSizePixel = 0,
				Parent = scrollThumbFrame
			})
			UI.Corner(scrollThumb, 99)

			local markerFrame = createSimple("Frame", {
				BackgroundTransparency = 1,
				Name = "Markers",
				Size = UDim2.new(1, 0, 1, 0),
				Parent = scrollThumbFrame
			})

			local buttonPress = false
			local thumbPress = false
			local thumbFramePress = false

			local function handleButtonPress(button, scrollDirection)
				if self:CanScroll(scrollDirection) then
					button.BackgroundTransparency = 0.5
					self:ScrollToDirection(scrollDirection)
					self.Scrolled:Fire()
					local buttonTick = tick()
					local releaseEvent
					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							button.BackgroundTransparency = checkMouseInGui(button) and 0.8 or 1
							buttonPress = false
						end
					end)
					while buttonPress do
						if tick() - buttonTick >= 0.25 and self:CanScroll(scrollDirection) then
							self:ScrollToDirection(scrollDirection)
							self.Scrolled:Fire()
						end
						task.wait()
					end
				end
			end

			button1.MouseButton1Down:Connect(function(input)
				buttonPress = true
				handleButtonPress(button1, "Up")
			end)

			button1.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					button1.BackgroundTransparency = 1
				end
			end)

			button2.MouseButton1Down:Connect(function(input)
				buttonPress = true
				handleButtonPress(button2, "Down")
			end)

			button2.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					button2.BackgroundTransparency = 1
				end
			end)

			scrollThumb.MouseEnter:Connect(function()
				if not thumbPress then
					UI.Tween(scrollThumb, { BackgroundColor3 = self.ThumbSelectColor or UI.Colors.Accent, BackgroundTransparency = 0 }, UI.TI_FAST)
				end
			end)
			scrollThumb.MouseLeave:Connect(function()
				if not thumbPress then
					UI.Tween(scrollThumb, { BackgroundColor3 = self.ThumbColor or UI.Colors.Surface3, BackgroundTransparency = 0.1 }, UI.TI_MED)
				end
			end)

			scrollThumb.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					local dir = self.Horizontal and "X" or "Y"
					local lastThumbPos = nil
					thumbPress = true
					UI.Tween(scrollThumb, { BackgroundColor3 = UI.Colors.Accent, BackgroundTransparency = 0 }, UI.TI_FAST)
					local mouseOffset = mouse[dir] - scrollThumb.AbsolutePosition[dir]
					local releaseEvent
					local mouseEvent

					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							if mouseEvent then mouseEvent:Disconnect() end
							thumbPress = false
							UI.Tween(scrollThumb, { BackgroundColor3 = self.ThumbColor or UI.Colors.Surface3, BackgroundTransparency = 0.1 }, UI.TI_MED)
						end
					end)

					mouseEvent = user.InputChanged:Connect(function(input)
						if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and thumbPress then
							local thumbFrameSize = math.max(1, scrollThumbFrame.AbsoluteSize[dir] - scrollThumb.AbsoluteSize[dir])
							local pos = mouse[dir] - scrollThumbFrame.AbsolutePosition[dir] - mouseOffset
							if pos > thumbFrameSize then pos = thumbFrameSize
							elseif pos < 0 then pos = 0 end
							if lastThumbPos ~= pos then
								lastThumbPos = pos
								self:ScrollTo(math.floor(0.5 + pos / thumbFrameSize * (self.TotalSpace - self.VisibleSpace)))
							end
						end
					end)
				end
			end)

			scrollThumbFrame.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not checkMouseInGui(scrollThumb) then
					local dir = self.Horizontal and "X" or "Y"
					local scrollDir = (mouse[dir] >= scrollThumb.AbsolutePosition[dir] + scrollThumb.AbsoluteSize[dir]) and 1 or 0
					local function doTick()
						local scrollSize = self.VisibleSpace - 1
						if scrollDir == 0 and mouse[dir] < scrollThumb.AbsolutePosition[dir] then
							self:ScrollTo(self.Index - scrollSize)
						elseif scrollDir == 1 and mouse[dir] >= scrollThumb.AbsolutePosition[dir] + scrollThumb.AbsoluteSize[dir] then
							self:ScrollTo(self.Index + scrollSize)
						end
					end

					thumbPress = false
					thumbFramePress = true
					doTick()
					local thumbFrameTick = tick()
					local releaseEvent
					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							thumbFramePress = false
						end
					end)

					while thumbFramePress do
						if tick() - thumbFrameTick >= 0.3 and checkMouseInGui(scrollThumbFrame) then
							doTick()
						end
						task.wait()
					end
				end
			end)

			newFrame.MouseWheelForward:Connect(function()
				self:ScrollTo(self.Index - self.WheelIncrement)
			end)

			newFrame.MouseWheelBackward:Connect(function()
				self:ScrollTo(self.Index + self.WheelIncrement)
			end)

			self.GuiElems.ScrollThumb = scrollThumb
			self.GuiElems.ScrollThumbFrame = scrollThumbFrame
			self.GuiElems.Button1 = button1
			self.GuiElems.Button2 = button2
			self.GuiElems.MarkerFrame = markerFrame

			return newFrame
		end

		funcs.Update = function(self,nocallback)
			local total = self.TotalSpace
			local visible = self.VisibleSpace
			local index = self.Index
			local button1 = self.GuiElems.Button1
			local button2 = self.GuiElems.Button2

			self.Index = math.clamp(self.Index, 0, math.max(0, total - visible))

			if self.LastTotalSpace ~= self.TotalSpace then
				self.LastTotalSpace = self.TotalSpace
				self:UpdateMarkers()
			end

			if self:CanScrollUp() then
				for i,v in pairs(button1.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0
				end
			else
				button1.BackgroundTransparency = 1
				for i,v in pairs(button1.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0.5
				end
			end
			if self:CanScrollDown() then
				for i,v in pairs(button2.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0
				end
			else
				button2.BackgroundTransparency = 1
				for i,v in pairs(button2.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0.5
				end
			end

			drawThumb(self)
		end

		funcs.UpdateMarkers = function(self)
			local markerFrame = self.GuiElems.MarkerFrame
			markerFrame:ClearAllChildren()

			for i,v in pairs(self.Markers) do
				if i < self.TotalSpace then
					createSimple("Frame", {
						BackgroundTransparency = 0,
						BackgroundColor3 = v,
						BorderSizePixel = 0,
						Position = self.Horizontal and UDim2.new(i/self.TotalSpace,0,1,-6) or UDim2.new(1,-6,i/self.TotalSpace,0),
						Size = self.Horizontal and UDim2.new(0,1,0,6) or UDim2.new(0,6,0,1),
						Name = "Marker"..tostring(i),
						Parent = markerFrame
					})
				end
			end
		end

		funcs.AddMarker = function(self,ind,color)
			self.Markers[ind] = color or Color3.new(0,0,0)
		end
		funcs.ScrollTo = function(self, ind, nocallback)
			self.Index = ind
			self:Update()
			if not nocallback then
				self.Scrolled:Fire()
			end
		end
		funcs.ScrollUp = function(self)
			self.Index = self.Index - self.Increment
			self:Update()
		end
		funcs.CanScroll = function(self, direction)
			if direction == "Up" then
				return self:CanScrollUp()
			elseif direction == "Down" then
				return self:CanScrollDown()
			end
			return false
		end
		funcs.ScrollDown = function(self)
			self.Index = self.Index + self.Increment
			self:Update()
		end
		funcs.CanScrollUp = function(self)
			return self.Index > 0
		end
		funcs.CanScrollDown = function(self)
			return self.Index + self.VisibleSpace < self.TotalSpace
		end
		funcs.GetScrollPercent = function(self)
			return self.Index/(self.TotalSpace-self.VisibleSpace)
		end
		funcs.SetScrollPercent = function(self,perc)
			self.Index = math.floor(perc*(self.TotalSpace-self.VisibleSpace))
			self:Update()
		end
		funcs.ScrollToDirection = function(self, Direaction)
			if Direaction == "Up" then
				self:ScrollUp()
			elseif Direaction == "Down" then
				self:ScrollDown()
			end
		end

		funcs.Texture = function(self,data)
			self.ThumbColor = data.ThumbColor or Color3.new(0,0,0)
			self.ThumbSelectColor = data.ThumbSelectColor or Color3.new(0,0,0)
			self.GuiElems.ScrollThumb.BackgroundColor3 = data.ThumbColor or Color3.new(0,0,0)
			self.Gui.BackgroundColor3 = data.FrameColor or Color3.new(0,0,0)
			self.GuiElems.Button1.BackgroundColor3 = data.ButtonColor or Color3.new(0,0,0)
			self.GuiElems.Button2.BackgroundColor3 = data.ButtonColor or Color3.new(0,0,0)
			for i,v in pairs(self.GuiElems.Button1.Arrow:GetChildren()) do
				v.BackgroundColor3 = data.ArrowColor or Color3.new(0,0,0)
			end
			for i,v in pairs(self.GuiElems.Button2.Arrow:GetChildren()) do
				v.BackgroundColor3 = data.ArrowColor or Color3.new(0,0,0)
			end
		end

		funcs.SetScrollFrame = function(self,frame)
			if self.ScrollUpEvent then self.ScrollUpEvent:Disconnect() self.ScrollUpEvent = nil end
			if self.ScrollDownEvent then self.ScrollDownEvent:Disconnect() self.ScrollDownEvent = nil end
			self.ScrollUpEvent = frame.MouseWheelForward:Connect(function() self:ScrollTo(self.Index - self.WheelIncrement) end)
			self.ScrollDownEvent = frame.MouseWheelBackward:Connect(function() self:ScrollTo(self.Index + self.WheelIncrement) end)
		end

		local mt = {}
		mt.__index = funcs

		local function new(hor)
			local obj = setmetatable({
				Index = 0,
				VisibleSpace = 0,
				TotalSpace = 0,
				Increment = 1,
				WheelIncrement = 1,
				Markers = {},
				GuiElems = {},
				Horizontal = hor,
				LastTotalSpace = 0,
				Scrolled = Lib.Signal.new()
			},mt)
			obj.Gui = createFrame(obj)
			obj:Texture({
				ThumbColor = UI.Colors.SurfaceHover,
				ThumbSelectColor = UI.Colors.Accent,
				ArrowColor = UI.Colors.TextMuted,
				FrameColor = UI.Colors.Surface0,
				ButtonColor = UI.Colors.Surface2
			})
			return obj
		end

		return {new = new}
	end)()

	Lib.Window = (function()
		local funcs = {}
		local static = {MinWidth = 200, FreeWidth = 200}
		local mouse = plr:GetMouse()
		local sidesGui,alignIndicator
		local visibleWindows = {}
		local leftSide = {Width = 380, Windows = {}, ResizeCons = {}, Hidden = true}
		local rightSide = {Width = 380, Windows = {}, ResizeCons = {}, Hidden = true}

		local displayOrderStart
		local sideDisplayOrder
		local TOP_H = UI.TopBarHeight
		local sideTweenInfo = UI.TI_SMOOTH
		local tweens = {}
		local isA = game.IsA

		local theme = {
			MainColor1 = UI.Colors.Surface2,
			MainColor2 = UI.Colors.Accent,
			Button = UI.Colors.Surface0
		}

		local function stopTweens()
			for i = 1,#tweens do
				tweens[i]:Cancel()
			end
			tweens = {}
		end

		local function resizeHook(self,resizer,dir)
			local pressing = false
			
			local guiMain = self.GuiElems.Main
			
			resizer.MouseEnter:Connect(function() resizer.BackgroundTransparency = 0.5 end)
			resizer.MouseButton1Down:Connect(function() pressing = true resizer.BackgroundTransparency = 0.5 end)
			resizer.MouseButton1Up:Connect(function() pressing = false resizer.BackgroundTransparency = 1 end)
			
			
			
			resizer.InputBegan:Connect(function(input)
				if not self.Dragging and not self.Resizing and self.Resizable and self.ResizableInternal and pressing then
					local isH = dir:find("[WE]") and true
					local isV = dir:find("[NS]") and true
					local signX = dir:find("W",1,true) and -1 or 1
					local signY = dir:find("N",1,true) and -1 or 1

					if self.Minimized and isV then return end
					
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						
						local releaseEvent, mouseEvent

						local offX = input.Position.X - resizer.AbsolutePosition.X
						local offY = input.Position.Y - resizer.AbsolutePosition.Y

						self.Resizing = resizer
						
						releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								if mouseEvent then mouseEvent:Disconnect() end
								self.Resizing = false
								resizer.BackgroundTransparency = 1
							end
						end)

						mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
							if self.Resizable and self.ResizableInternal and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
								self:StopTweens()
								local deltaX = input.Position.X - resizer.AbsolutePosition.X - offX
								local deltaY = input.Position.Y - resizer.AbsolutePosition.Y - offY

								if guiMain.AbsoluteSize.X + deltaX * signX < self.MinX then deltaX = signX * (self.MinX - guiMain.AbsoluteSize.X) end
								if guiMain.AbsoluteSize.Y + deltaY * signY < self.MinY then deltaY = signY * (self.MinY - guiMain.AbsoluteSize.Y) end
								if signY < 0 and guiMain.AbsolutePosition.Y + deltaY < 0 then deltaY = -guiMain.AbsolutePosition.Y end

								guiMain.Position = guiMain.Position + UDim2.new(0, (signX < 0 and deltaX or 0), 0, (signY < 0 and deltaY or 0))
								self.SizeX = self.SizeX + (isH and deltaX * signX or 0)
								self.SizeY = self.SizeY + (isV and deltaY * signY or 0)
								guiMain.Size = UDim2.new(0, self.SizeX, 0, self.Minimized and TOP_H or self.SizeY)
							end
						end)
					end
				end
			end)

			resizer.InputEnded:Connect(function(input)
				--if input.UserInputType == Enum.UserInputType.Touch and Main.AllowDraggableOnMobile == false then return end
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and self.Resizing ~= resizer then
					resizer.BackgroundTransparency = 1
				end
			end)
		end

		local updateWindows

		local function moveToTop(window)
			local found = table.find(visibleWindows,window)
			if found then
				table.remove(visibleWindows,found)
				table.insert(visibleWindows,1,window)
				updateWindows()
			end
		end

		local function sideHasRoom(side,neededSize)
			local maxY = sidesGui.AbsoluteSize.Y - (math.max(0,#side.Windows - 1) * 4)
			local inc = 0
			for i,v in pairs(side.Windows) do
				inc = inc + (v.MinY or 100)
				if inc > maxY - neededSize then return false end
			end

			return true
		end

		local function getSideInsertPos(side,curY)
			local pos = #side.Windows + 1
			local range = {0,sidesGui.AbsoluteSize.Y}

			for i,v in pairs(side.Windows) do
				local midPos = v.PosY + v.SizeY/2
				if curY <= midPos then
					pos = i
					range[2] = midPos
					break
				else
					range[1] = midPos
				end
			end

			return pos,range
		end

		local function focusInput(self,obj)
			if isA(obj,"GuiButton") then
				obj.MouseButton1Down:Connect(function()
					moveToTop(self)
				end)
			elseif isA(obj,"TextBox") then
				obj.Focused:Connect(function()
					moveToTop(self)
				end)
			end
		end

		local createGui = function(self)
			local gui = create({
				{1,"ScreenGui",{Name="Window",ZIndexBehavior=Enum.ZIndexBehavior.Sibling,}},
				{2,"Frame",{Active=true,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Main",Parent={1},Position=UDim2.new(0.4,0,0.4,0),Size=UDim2.new(0,320,0,320),}},
				{100,"Frame",{BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,ClipsDescendants=true,Name="Wrapper",Parent={2},Size=UDim2.new(1,0,1,0),ZIndex=2,}},
				{9,"UICorner",{CornerRadius=UDim.new(0,12),Name="WrapperCorner",Parent={100},}},
				{3,"Frame",{BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,Name="Content",Parent={100},Position=UDim2.new(0,0,0,TOP_H),Size=UDim2.new(1,0,1,-TOP_H),ClipsDescendants=true,ZIndex=2,}},
				{4,"Frame",{BackgroundColor3=UI.Colors.Divider,BackgroundTransparency=0.5,BorderSizePixel=0,Name="Line",Parent={3},Size=UDim2.new(1,0,0,1),ZIndex=10,}},
				{5,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface2,BorderSizePixel=0,Name="TopBar",Parent={100},Size=UDim2.new(1,0,0,TOP_H),Text="",ZIndex=5,}},
				{6,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,FontFace=UI.F_EXTRA,Name="Title",Parent={5},Position=UDim2.new(0,12,0,0),Size=UDim2.new(1,-72,1,0),Text="Window",TextColor3=UI.Colors.Text,TextSize=13,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=0,ZIndex=6,}},
				{7,"TextButton",{AutoButtonColor=false,AnchorPoint=Vector2.new(1,0.5),BackgroundColor3=UI.Colors.DangerSoft,BackgroundTransparency=1,BorderSizePixel=0,FontFace=UI.F_BOLD,Name="Close",Parent={5},Position=UDim2.new(1,-6,0.5,0),Size=UDim2.new(0,22,0,22),Text="",TextColor3=UI.Colors.Text,TextSize=13,ZIndex=6,}},
				{8,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5054663650",ImageColor3=UI.Colors.TextMuted,Parent={7},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,10,0,10),ZIndex=7,}},
				{101,"UICorner",{CornerRadius=UDim.new(0,6),Parent={7},}},
				{10,"TextButton",{AutoButtonColor=false,AnchorPoint=Vector2.new(1,0.5),BackgroundColor3=UI.Colors.Surface3,BackgroundTransparency=1,BorderSizePixel=0,FontFace=UI.F_BOLD,Name="Minimize",Parent={5},Position=UDim2.new(1,-32,0.5,0),Size=UDim2.new(0,22,0,22),Text="",TextColor3=UI.Colors.Text,TextSize=13,ZIndex=6,}},
				{11,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034768003",ImageColor3=UI.Colors.TextMuted,Parent={10},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,11,0,11),ZIndex=7,}},
				{12,"UICorner",{CornerRadius=UDim.new(0,6),Parent={10},}},
				{13,"ImageLabel",{BackgroundTransparency=1,BorderSizePixel=0,Image="",Name="Outlines",Parent={2},Size=UDim2.new(1,0,1,0),ImageTransparency=1,Visible=false,ZIndex=1,}},
				{14,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="ResizeControls",Parent={2},Position=UDim2.new(0,-5,0,-5),Size=UDim2.new(1,10,1,10),ZIndex=35,}},
				{15,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="North",Parent={14},Position=UDim2.new(0,8,0,0),Size=UDim2.new(1,-16,0,5),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{16,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="South",Parent={14},Position=UDim2.new(0,8,1,-5),Size=UDim2.new(1,-16,0,5),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{17,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="NorthEast",Parent={14},Position=UDim2.new(1,-8,0,0),Size=UDim2.new(0,8,0,8),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{18,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="East",Parent={14},Position=UDim2.new(1,-5,0,8),Size=UDim2.new(0,5,1,-16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{19,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="West",Parent={14},Position=UDim2.new(0,0,0,8),Size=UDim2.new(0,5,1,-16),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{20,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SouthEast",Parent={14},Position=UDim2.new(1,-8,1,-8),Size=UDim2.new(0,8,0,8),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{21,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="NorthWest",Parent={14},Size=UDim2.new(0,8,0,8),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{22,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SouthWest",Parent={14},Position=UDim2.new(0,0,1,-8),Size=UDim2.new(0,8,0,8),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
			})

			local guiMain = gui.Main
			local guiWrapper = guiMain.Wrapper
			local guiTopBar = guiWrapper.TopBar
			local guiResizeControls = guiMain.ResizeControls

			-- Subtle topbar tonal gradient + airtight 3px machined bezel on floating shell
			local tbGrad = Instance.new("UIGradient")
			tbGrad.Rotation = 90
			tbGrad.Color = ColorSequence.new(UI.Colors.ShellTop, UI.Colors.Surface2)
			tbGrad.Parent = guiTopBar
			UI.OnThemeChanged(function()
				if tbGrad and tbGrad.Parent then
					tbGrad.Color = ColorSequence.new(UI.Colors.ShellTop, UI.Colors.Surface2)
				end
			end)

			local bezelFrame, bezelStroke, bezelCorner = UI.AttachBezel(guiMain, 12, 3, 25)
			UI.RegisterGui(gui)

			self.GuiElems.Main = guiMain
			self.GuiElems.Wrapper = guiWrapper
			self.GuiElems.WrapperCorner = guiWrapper.WrapperCorner
			self.GuiElems.Bezel = bezelFrame
			self.GuiElems.BezelStroke = bezelStroke
			self.GuiElems.BezelCorner = bezelCorner
			self.GuiElems.TopBar = guiTopBar
			self.GuiElems.Content = guiWrapper.Content
			self.GuiElems.Line = guiWrapper.Content.Line
			self.GuiElems.Outlines = guiMain.Outlines
			self.GuiElems.Title = guiTopBar.Title
			self.GuiElems.Close = guiTopBar.Close
			self.GuiElems.Minimize = guiTopBar.Minimize
			self.GuiElems.ResizeControls = guiResizeControls
			self.ContentPane = guiWrapper.Content

			-- Subtle icon brighten on Close / Minimize hover
			guiTopBar.Close.MouseEnter:Connect(function()
				UI.Tween(guiTopBar.Close.ImageLabel, { ImageColor3 = UI.Colors.DangerHover }, UI.TI_FAST)
			end)
			guiTopBar.Close.MouseLeave:Connect(function()
				UI.Tween(guiTopBar.Close.ImageLabel, { ImageColor3 = UI.Colors.TextMuted }, UI.TI_FAST)
			end)
			guiTopBar.Minimize.MouseEnter:Connect(function()
				UI.Tween(guiTopBar.Minimize.ImageLabel, { ImageColor3 = UI.Colors.Text }, UI.TI_FAST)
			end)
			guiTopBar.Minimize.MouseLeave:Connect(function()
				UI.Tween(guiTopBar.Minimize.ImageLabel, { ImageColor3 = UI.Colors.TextMuted }, UI.TI_FAST)
			end)
			
			local ButtonDown = false
			guiTopBar.MouseButton1Down:Connect(function() ButtonDown = true end)
			guiTopBar.MouseButton1Up:Connect(function() ButtonDown = false end)

			if Settings.Window.TitleOnMiddle then
				self.GuiElems.Title.TextXAlignment = 2
				self.GuiElems.Title.Position = UDim2.new(0,30,0,0)
				self.GuiElems.Title.Size = UDim2.new(1,-60,1,0)
			end

			self.GuiElems.Content.BackgroundTransparency = 0


			guiTopBar.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if self.Draggable then
						local releaseEvent, mouseEvent

						local maxX = sidesGui.AbsoluteSize.X
						local initX = guiMain.AbsolutePosition.X
						local initY = guiMain.AbsolutePosition.Y
						local offX = input.Position.X - initX
						local offY = input.Position.Y - initY

						local alignInsertPos, alignInsertSide

						guiDragging = true

						releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								if mouseEvent then mouseEvent:Disconnect() end
								guiDragging = false
								alignIndicator.Parent = nil
								if alignInsertSide then
									local targetSide = (alignInsertSide == "left" and leftSide) or (alignInsertSide == "right" and rightSide)
									self:AlignTo(targetSide, alignInsertPos)
								end
							end
						end)

						mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
							if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and self.Draggable and not self.Closed and ButtonDown then
								if self.Aligned then
									if leftSide.Resizing or rightSide.Resizing then return end
									local posX, posY = input.Position.X - offX, input.Position.Y - offY
									local delta = math.sqrt((posX - initX)^2 + (posY - initY)^2)
									if delta >= 5 then
										self:SetAligned(false)
									end
								else
									local inputX, inputY = input.Position.X, input.Position.Y
									local posX, posY = inputX - offX, inputY - offY
									if posY < 0 then posY = 0 end
									guiMain.Position = UDim2.new(0, posX, 0, posY)

									if self.Resizable and self.Alignable then
										if inputX < 25 then
											if sideHasRoom(leftSide, self.MinY or 100) then
												local insertPos, range = getSideInsertPos(leftSide, inputY)
												alignIndicator.Indicator.Position = UDim2.new(0, -15, 0, range[1])
												alignIndicator.Indicator.Size = UDim2.new(0, 40, 0, range[2] - range[1])
												Lib.ShowGui(alignIndicator)
												alignInsertPos = insertPos
												alignInsertSide = "left"
												return
											end
										elseif inputX >= maxX - 25 then
											if sideHasRoom(rightSide, self.MinY or 100) then
												local insertPos, range = getSideInsertPos(rightSide, inputY)
												alignIndicator.Indicator.Position = UDim2.new(0, maxX - 25, 0, range[1])
												alignIndicator.Indicator.Size = UDim2.new(0, 40, 0, range[2] - range[1])
												Lib.ShowGui(alignIndicator)
												alignInsertPos = insertPos
												alignInsertSide = "right"
												return
											end
										end
									end
									alignIndicator.Parent = nil
									alignInsertPos = nil
									alignInsertSide = nil
								end
							end
						end)
					end
				end
			end)

			guiTopBar.Close.MouseButton1Click:Connect(function()
				if self.Closed then return end
				self:Close()
			end)

			guiTopBar.Minimize.MouseButton1Click:Connect(function()
				if self.Closed then return end
				if self.Aligned then
					self:SetAligned(false)
				else
					self:SetMinimized()
				end
			end)

			guiTopBar.Minimize.MouseButton2Click:Connect(function()
				if self.Closed then return end
				if not self.Aligned then
					self:SetMinimized(nil,2)
					guiTopBar.Minimize.BackgroundTransparency = 1
				end
			end)

			guiMain.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch and not self.Aligned and not self.Closed then
					moveToTop(self)
				end
			end)

			guiMain:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
				local absPos = guiMain.AbsolutePosition
				self.PosX = absPos.X
				self.PosY = absPos.Y
			end)

			resizeHook(self,guiResizeControls.North,"N")
			resizeHook(self,guiResizeControls.NorthEast,"NE")
			resizeHook(self,guiResizeControls.East,"E")
			resizeHook(self,guiResizeControls.SouthEast,"SE")
			resizeHook(self,guiResizeControls.South,"S")
			resizeHook(self,guiResizeControls.SouthWest,"SW")
			resizeHook(self,guiResizeControls.West,"W")
			resizeHook(self,guiResizeControls.NorthWest,"NW")

			guiMain.Size = UDim2.new(0,self.SizeX,0,self.SizeY)

			gui.DescendantAdded:Connect(function(obj) focusInput(self,obj) end)
			local descs = gui:GetDescendants()
			for i = 1,#descs do
				focusInput(self,descs[i])
			end

			self.MinimizeAnim = Lib.ButtonAnim(guiTopBar.Minimize)
			self.CloseAnim = Lib.ButtonAnim(guiTopBar.Close)

			return gui
		end

		local function updateSideFrames(noTween)
			stopTweens()
			leftSide.Frame.Size = UDim2.new(0,leftSide.Width,1,0)
			rightSide.Frame.Size = UDim2.new(0,rightSide.Width,1,0)
			leftSide.Frame.Resizer.Position = UDim2.new(0,leftSide.Width,0,0)
			rightSide.Frame.Resizer.Position = UDim2.new(0,-5,0,0)

			--leftSide.Frame.Visible = (#leftSide.Windows > 0)
			--rightSide.Frame.Visible = (#rightSide.Windows > 0)

			--[[if #leftSide.Windows > 0 and leftSide.Frame.Position == UDim2.new(0,-leftSide.Width-5,0,0) then
				leftSide.Frame:TweenPosition(UDim2.new(0,0,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)
			elseif #leftSide.Windows == 0 and leftSide.Frame.Position == UDim2.new(0,0,0,0) then
				leftSide.Frame:TweenPosition(UDim2.new(0,-leftSide.Width-5,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)
			end
			local rightTweenPos = (#rightSide.Windows == 0 and UDim2.new(1,5,0,0) or UDim2.new(1,-rightSide.Width,0,0))
			rightSide.Frame:TweenPosition(rightTweenPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)]]
			local leftHidden = #leftSide.Windows == 0 or leftSide.Hidden
			local rightHidden = #rightSide.Windows == 0 or rightSide.Hidden
			local leftPos = (leftHidden and UDim2.new(0,-leftSide.Width-10,0,0) or UDim2.new(0,0,0,0))
			local rightPos = (rightHidden and UDim2.new(1,10,0,0) or UDim2.new(1,-rightSide.Width,0,0))

			sidesGui.LeftToggle.Text = leftHidden and ">" or "<"
			sidesGui.RightToggle.Text = rightHidden and "<" or ">"

			if not noTween then
				local function insertTween(...)
					local tween = service.TweenService:Create(...)
					tweens[#tweens+1] = tween
					tween:Play()
				end
				insertTween(leftSide.Frame,sideTweenInfo,{Position = leftPos})
				insertTween(rightSide.Frame,sideTweenInfo,{Position = rightPos})
				insertTween(sidesGui.LeftToggle,sideTweenInfo,{Position = UDim2.new(0,#leftSide.Windows == 0 and -24 or 4,0,-40)})
				insertTween(sidesGui.RightToggle,sideTweenInfo,{Position = UDim2.new(1,#rightSide.Windows == 0 and 4 or -24,0,-40)})
			else
				leftSide.Frame.Position = leftPos
				rightSide.Frame.Position = rightPos
				sidesGui.LeftToggle.Position = UDim2.new(0,#leftSide.Windows == 0 and -24 or 4,0,-40)
				sidesGui.RightToggle.Position = UDim2.new(1,#rightSide.Windows == 0 and 4 or -24,0,-40)
			end
		end

		local function getSideFramePos(side)
			local leftHidden = #leftSide.Windows == 0 or leftSide.Hidden
			local rightHidden = #rightSide.Windows == 0 or rightSide.Hidden
			if side == leftSide then
				return (leftHidden and UDim2.new(0,-leftSide.Width-10,0,0) or UDim2.new(0,0,0,0))
			else
				return (rightHidden and UDim2.new(1,10,0,0) or UDim2.new(1,-rightSide.Width,0,0))
			end
		end

		local function sideResized(side)
			local currentPos = 0
			local sideFramePos = getSideFramePos(side)
			for i,v in pairs(side.Windows) do
				v.SizeX = side.Width
				v.GuiElems.Main.Size = UDim2.new(0,side.Width,0,v.SizeY)
				v.GuiElems.Main.Position = UDim2.new(sideFramePos.X.Scale,sideFramePos.X.Offset,0,currentPos)
				currentPos = currentPos + v.SizeY+4
			end
		end

		local function sideResizerHook(resizer,dir,side,pos)
			local pressing = false
			
			local mouse = Main.Mouse
			local windows = side.Windows

			resizer.MouseEnter:Connect(function() resizer.BackgroundColor3 = theme.MainColor2 end)
			resizer.MouseButton1Down:Connect(function() pressing = true resizer.BackgroundColor3 = theme.MainColor2 end)
			resizer.MouseButton1Up:Connect(function() pressing = false resizer.BackgroundColor3 = theme.Button end)


			resizer.InputBegan:Connect(function(input)
				if not side.Resizing and pressing then
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						resizer.BackgroundColor3 = theme.MainColor2
					end 
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent,mouseEvent

						local offX = mouse.X - resizer.AbsolutePosition.X
						local offY = mouse.Y - resizer.AbsolutePosition.Y

						side.Resizing = resizer
						resizer.BackgroundColor3 = theme.MainColor2

						releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								mouseEvent:Disconnect()
								side.Resizing = false
								resizer.BackgroundColor3 = theme.Button
							end
						end)

						mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
							if not resizer.Parent then
								releaseEvent:Disconnect()
								mouseEvent:Disconnect()
								side.Resizing = false
								return
							end
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								if dir == "V" then
									local delta = input.Position.Y - resizer.AbsolutePosition.Y - offY

									if delta > 0 then
										local neededSize = delta
										for i = pos+1,#windows do
											local window = windows[i]
											local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
											neededSize = neededSize - (window.SizeY - newSize)
											window.SizeY = newSize
										end
										windows[pos].SizeY = windows[pos].SizeY + math.max(0,delta-neededSize)
									else
										local neededSize = -delta
										for i = pos,1,-1 do
											local window = windows[i]
											local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
											neededSize = neededSize - (window.SizeY - newSize)
											window.SizeY = newSize
										end
										windows[pos+1].SizeY = windows[pos+1].SizeY + math.max(0,-delta-neededSize)
									end

									updateSideFrames()
									sideResized(side)
								elseif dir == "H" then
									local maxWidth = math.max(300,sidesGui.AbsoluteSize.X-static.FreeWidth)
									local otherSide = (side == leftSide and rightSide or leftSide)
									local delta = input.Position.X - resizer.AbsolutePosition.X - offX
									delta = (side == leftSide and delta or -delta)

									local proposedSize = math.max(static.MinWidth,side.Width + delta)
									if proposedSize + otherSide.Width <= maxWidth then
										side.Width = proposedSize
									else
										local newOtherSize = maxWidth - proposedSize
										if newOtherSize >= static.MinWidth then
											side.Width = proposedSize
											otherSide.Width = newOtherSize
										else
											side.Width = maxWidth - static.MinWidth
											otherSide.Width = static.MinWidth
										end
									end

									updateSideFrames(true)
									sideResized(side)
									sideResized(otherSide)
								end
							end
						end)
					end
				end
			end)

			resizer.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch and side.Resizing ~= resizer then
					resizer.BackgroundColor3 = theme.Button
				end
			end)
		end

		local function renderSide(side,noTween) -- TODO: Use existing resizers
			local currentPos = 0
			local sideFramePos = getSideFramePos(side)
			local template = side.WindowResizer:Clone()
			for i,v in pairs(side.ResizeCons) do v:Disconnect() end
			for i,v in pairs(side.Frame:GetChildren()) do if v.Name == "WindowResizer" then v:Destroy() end end
			side.ResizeCons = {}
			side.Resizing = nil

			for i,v in pairs(side.Windows) do
				v.SidePos = i
				local isEnd = i == #side.Windows
				local size = UDim2.new(0,side.Width,0,v.SizeY)
				local pos = UDim2.new(sideFramePos.X.Scale,sideFramePos.X.Offset,0,currentPos)
				Lib.ShowGui(v.Gui)
				--v.GuiElems.Main:TweenSizeAndPosition(size,pos,Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)
				if noTween then
					v.GuiElems.Main.Size = size
					v.GuiElems.Main.Position = pos
				else
					local tween = service.TweenService:Create(v.GuiElems.Main,sideTweenInfo,{Size = size, Position = pos})
					tweens[#tweens+1] = tween
					tween:Play()
				end
				currentPos = currentPos + v.SizeY+4

				if not isEnd then
					local newTemplate = template:Clone()
					newTemplate.Position = UDim2.new(1,-side.Width,0,currentPos-4)
					side.ResizeCons[#side.ResizeCons+1] = v.Gui.Main:GetPropertyChangedSignal("Size"):Connect(function()
						newTemplate.Position = UDim2.new(1,-side.Width,0, v.GuiElems.Main.Position.Y.Offset + v.GuiElems.Main.Size.Y.Offset)
					end)
					side.ResizeCons[#side.ResizeCons+1] = v.Gui.Main:GetPropertyChangedSignal("Position"):Connect(function()
						newTemplate.Position = UDim2.new(1,-side.Width,0, v.GuiElems.Main.Position.Y.Offset + v.GuiElems.Main.Size.Y.Offset)
					end)
					sideResizerHook(newTemplate,"V",side,i)
					newTemplate.Parent = side.Frame
				end
			end

			--side.Frame.Back.Position = UDim2.new(0,0,0,0)
			--side.Frame.Back.Size = UDim2.new(0,side.Width,1,0)
		end

		local function updateSide(side,noTween)
			local oldHeight = 0
			local currentPos = 0
			local neededSize = 0
			local windows = side.Windows
			local height = sidesGui.AbsoluteSize.Y - (math.max(0,#windows - 1) * 4)

			for i,v in pairs(windows) do oldHeight = oldHeight + v.SizeY end
			for i,v in pairs(windows) do
				if i == #windows then
					v.SizeY = height-currentPos
					neededSize = math.max(0,(v.MinY or 100)-v.SizeY)
				else
					v.SizeY = math.max(math.floor(v.SizeY/oldHeight*height),v.MinY or 100)
				end
				currentPos = currentPos + v.SizeY
			end

			if neededSize > 0 then
				for i = #windows-1,1,-1 do
					local window = windows[i]
					local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
					neededSize = neededSize - (window.SizeY - newSize)
					window.SizeY = newSize
				end
				local lastWindow = windows[#windows]
				lastWindow.SizeY = (lastWindow.MinY or 100)-neededSize
			end
			renderSide(side,noTween)
		end

		updateWindows = function(noTween)
			updateSideFrames(noTween)
			updateSide(leftSide,noTween)
			updateSide(rightSide,noTween)
			local count = 0
			for i = #visibleWindows,1,-1 do
				visibleWindows[i].Gui.DisplayOrder = displayOrderStart + count
				Lib.ShowGui(visibleWindows[i].Gui)
				count = count + 1
			end

			--[[local leftTweenPos = (#leftSide.Windows == 0 and UDim2.new(0,-leftSide.Width-5,0,0) or UDim2.new(0,0,0,0))
			leftSide.Frame:TweenPosition(leftTweenPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)
			local rightTweenPos = (#rightSide.Windows == 0 and UDim2.new(1,5,0,0) or UDim2.new(1,-rightSide.Width,0,0))
			rightSide.Frame:TweenPosition(rightTweenPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)]]
		end

		funcs.SetMinimized = function(self,set,mode)
			local oldVal = self.Minimized
			local newVal
			if set == nil then newVal = not self.Minimized else newVal = set end
			self.Minimized = newVal
			if not mode then mode = 1 end

			local resizeControls = self.GuiElems.ResizeControls
			local minimizeControls = {"North","NorthEast","NorthWest","South","SouthEast","SouthWest"}
			for i = 1,#minimizeControls do
				local control = resizeControls:FindFirstChild(minimizeControls[i])
				if control then control.Visible = not newVal end
			end

			if mode == 1 or mode == 2 then
				self:StopTweens()
				if mode == 1 then
					self.GuiElems.Main:TweenSize(UDim2.new(0,self.SizeX,0,newVal and TOP_H or self.SizeY),Enum.EasingDirection.Out,Enum.EasingStyle.Quint,0.22,true)
				else
					local maxY = sidesGui.AbsoluteSize.Y
					local newPos = UDim2.new(0,self.PosX,0,newVal and math.min(maxY-TOP_H,self.PosY + self.SizeY - TOP_H) or math.max(0,self.PosY - self.SizeY + TOP_H))

					self.GuiElems.Main:TweenPosition(newPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quint,0.22,true)
					self.GuiElems.Main:TweenSize(UDim2.new(0,self.SizeX,0,newVal and TOP_H or self.SizeY),Enum.EasingDirection.Out,Enum.EasingStyle.Quint,0.22,true)
				end
				self.GuiElems.Minimize.ImageLabel.Image = newVal and "rbxassetid://5060023708" or "rbxassetid://5034768003"
			end

			if oldVal ~= newVal then
				if newVal then
					self.OnMinimize:Fire()
				else
					self.OnRestore:Fire()
				end
			end
		end

		funcs.Resize = function(self,sizeX,sizeY)
			self.SizeX = sizeX or self.SizeX
			self.SizeY = sizeY or self.SizeY
			self.GuiElems.Main.Size = UDim2.new(0,self.SizeX,0,self.SizeY)
		end

		funcs.SetSize = funcs.Resize

		funcs.SetTitle = function(self,title)
			self.GuiElems.Title.Text = title
		end

		funcs.SetResizable = function(self,val)
			self.Resizable = val
			self.GuiElems.ResizeControls.Visible = self.Resizable and self.ResizableInternal
		end

		funcs.SetResizableInternal = function(self,val)
			self.ResizableInternal = val
			self.GuiElems.ResizeControls.Visible = self.Resizable and self.ResizableInternal
		end

		funcs.SetAligned = function(self,val)
			self.Aligned = val
			self:SetResizableInternal(not val)
			self.GuiElems.Main.Active = not val
			self.GuiElems.Outlines.Visible = false
			if self.GuiElems.Bezel then
				self.GuiElems.Bezel.Visible = not val
			end
			if self.GuiElems.WrapperCorner then
				self.GuiElems.WrapperCorner.CornerRadius = UDim.new(0, val and 0 or 12)
			end
			if not val then
				for i,v in pairs(leftSide.Windows) do if v == self then table.remove(leftSide.Windows,i) break end end
				for i,v in pairs(rightSide.Windows) do if v == self then table.remove(rightSide.Windows,i) break end end
				if not table.find(visibleWindows,self) then table.insert(visibleWindows,1,self) end
				self.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5034768003"
				self.Side = nil
				updateWindows()
			else
				self:SetMinimized(false,3)
				for i,v in pairs(visibleWindows) do if v == self then table.remove(visibleWindows,i) break end end
				self.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5448127505"
			end
		end

		funcs.Add = function(self,obj,name)
			if type(obj) == "table" and obj.Gui and obj.Gui:IsA("GuiObject") then
				obj.Gui.Parent = self.ContentPane
			else
				obj.Parent = self.ContentPane
			end
			if name then self.Elements[name] = obj end
		end

		funcs.GetElement = function(self,obj,name)
			return self.Elements[name]
		end

		funcs.AlignTo = function(self,side,pos,size,silent)
			if table.find(side.Windows,self) or self.Closed then return end

			size = size or self.SizeY
			if size > 0 and size <= 1 then
				local totalSideHeight = 0
				for i,v in pairs(side.Windows) do totalSideHeight = totalSideHeight + v.SizeY end
				self.SizeY = (totalSideHeight > 0 and totalSideHeight * size * 2) or size
			else
				self.SizeY = (size > 0 and size or 100)
			end

			self:SetAligned(true)
			self.Side = side
			self.SizeX = side.Width
			self.Gui.DisplayOrder = sideDisplayOrder + 1
			for i,v in pairs(side.Windows) do v.Gui.DisplayOrder = sideDisplayOrder end
			pos = math.min(#side.Windows+1, pos or 1)
			self.SidePos = pos
			table.insert(side.Windows, pos, self)

			if not silent then
				side.Hidden = false
			end
			updateWindows(silent)
		end

		funcs.Close = function(self)
			self.Closed = true
			self:SetResizableInternal(false)

			Lib.FindAndRemove(leftSide.Windows,self)
			Lib.FindAndRemove(rightSide.Windows,self)
			Lib.FindAndRemove(visibleWindows,self)

			self.MinimizeAnim.Disable()
			self.CloseAnim.Disable()
			self.ClosedSide = self.Side
			self.Side = nil
			self.OnDeactivate:Fire()

			if not self.Aligned then
				self:StopTweens()
				local ti = UI.TI_MED

				local closeTime = tick()
				self.LastClose = closeTime

				self:DoTween(self.GuiElems.Main,ti,{Size = UDim2.new(0,self.SizeX,0,TOP_H)})
				self:DoTween(self.GuiElems.Title,ti,{TextTransparency = 1})
				self:DoTween(self.GuiElems.Minimize.ImageLabel,ti,{ImageTransparency = 1})
				self:DoTween(self.GuiElems.Close.ImageLabel,ti,{ImageTransparency = 1})
				self:DoTween(self.GuiElems.TopBar,ti,{BackgroundTransparency = 1})
				if self.GuiElems.BezelStroke then
					self:DoTween(self.GuiElems.BezelStroke,ti,{Transparency = 1})
				end
				Lib.FastWait(0.18)
				if closeTime ~= self.LastClose then return end
			end

			self.Aligned = false
			self.Gui.Parent = nil
			updateWindows(true)
		end
		
		funcs.Destroy = function(self)
			self.Closed = true
			self:SetResizableInternal(false)

			Lib.FindAndRemove(leftSide.Windows,self)
			Lib.FindAndRemove(rightSide.Windows,self)
			Lib.FindAndRemove(visibleWindows,self)

			self.MinimizeAnim.Disable()
			self.CloseAnim.Disable()
			self.ClosedSide = self.Side
			self.Side = nil
			self.OnDeactivate:Fire()

			if not self.Aligned then
				self:StopTweens()
				local ti = UI.TI_MED

				local closeTime = tick()
				self.LastClose = closeTime

				self:DoTween(self.GuiElems.Main,ti,{Size = UDim2.new(0,self.SizeX,0,TOP_H)})
				self:DoTween(self.GuiElems.Title,ti,{TextTransparency = 1})
				self:DoTween(self.GuiElems.Minimize.ImageLabel,ti,{ImageTransparency = 1})
				self:DoTween(self.GuiElems.Close.ImageLabel,ti,{ImageTransparency = 1})
				self:DoTween(self.GuiElems.TopBar,ti,{BackgroundTransparency = 1})
				if self.GuiElems.BezelStroke then
					self:DoTween(self.GuiElems.BezelStroke,ti,{Transparency = 1})
				end
				Lib.FastWait(0.18)
				if closeTime ~= self.LastClose then return end
			end

			self.Aligned = false
			updateWindows(true)
			self.Gui:Destroy()
		end

		funcs.Hide = funcs.Close

		funcs.IsVisible = function(self)
			return not self.Closed and ((self.Side and not self.Side.Hidden) or not self.Side)
		end

		funcs.IsContentVisible = function(self)
			return self:IsVisible() and not self.Minimized
		end

		funcs.Focus = function(self)
			moveToTop(self)
		end

		funcs.MoveInBoundary = function(self)
			local posX,posY = self.PosX,self.PosY
			local maxX,maxY = sidesGui.AbsoluteSize.X,sidesGui.AbsoluteSize.Y
			posX = math.min(posX,maxX-self.SizeX)
			posY = math.min(posY,maxY-TOP_H)
			self.GuiElems.Main.Position = UDim2.new(0,posX,0,posY)
		end

		funcs.DoTween = function(self,...)
			local tween = service.TweenService:Create(...)
			self.Tweens[#self.Tweens+1] = tween
			tween:Play()
		end

		funcs.StopTweens = function(self)
			for i,v in pairs(self.Tweens) do
				v:Cancel()
			end
			self.Tweens = {}
		end

		funcs.Show = function(self,data)
			return static.ShowWindow(self,data)
		end

		funcs.ShowAndFocus = function(self,data)
			static.ShowWindow(self,data)
			service.RunService.RenderStepped:wait()
			self:Focus()
		end

		static.ShowWindow = function(window,data)
			data = data or {}
			local align = data.Align
			local pos = data.Pos
			local size = data.Size
			local targetSide = (align == "left" and leftSide) or (align == "right" and rightSide)

			if not window.Closed then
				if not window.Aligned then
					window:SetMinimized(false)
				elseif window.Side and not data.Silent then
					static.SetSideVisible(window.Side,true)
				end
				return
			end

			window.Closed = false
			window.LastClose = tick()
			window.GuiElems.Title.TextTransparency = 0
			window.GuiElems.Minimize.ImageLabel.ImageTransparency = 0
			window.GuiElems.Close.ImageLabel.ImageTransparency = 0
			window.GuiElems.TopBar.BackgroundTransparency = 0
			window.GuiElems.Outlines.Visible = false
			if window.GuiElems.Bezel then
				window.GuiElems.Bezel.Visible = not align
				if window.GuiElems.BezelStroke then
					window.GuiElems.BezelStroke.Transparency = 0.16
				end
			end
			window.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5034768003"
			window.GuiElems.Main.Active = true
			window:SetMinimized(false,3)
			window:SetResizableInternal(true)
			window.MinimizeAnim.Enable()
			window.CloseAnim.Enable()

			if align then
				window:AlignTo(targetSide,pos,size,data.Silent)
			else
				if align == nil and window.ClosedSide then -- Regular open
					window:AlignTo(window.ClosedSide,window.SidePos,size,true)
					static.SetSideVisible(window.ClosedSide,true)
				else
					if table.find(visibleWindows,window) then return end

					if window.GuiElems.WrapperCorner then
						window.GuiElems.WrapperCorner.CornerRadius = UDim.new(0, 12)
					end
					window.SizeY = size or window.SizeY
					window.GuiElems.Main.Size = UDim2.new(0,window.SizeX,0,TOP_H)
					window:StopTweens()
					window:DoTween(window.GuiElems.Main,UI.TI_SMOOTH,{Size = UDim2.new(0,window.SizeX,0,window.SizeY)})

					table.insert(visibleWindows,1,window)
					updateWindows()
				end
			end

			window.ClosedSide = nil
			window.OnActivate:Fire()
		end

		static.ToggleSide = function(name)
			local side = (name == "left" and leftSide or rightSide)
			side.Hidden = not side.Hidden
			for i,v in pairs(side.Windows) do
				if side.Hidden then
					v.OnDeactivate:Fire()
				else
					v.OnActivate:Fire()
				end
			end
			updateWindows()
		end

		static.SetSideVisible = function(s,vis)
			local side = (type(s) == "table" and s) or (s == "left" and leftSide or rightSide)
			side.Hidden = not vis
			for i,v in pairs(side.Windows) do
				if side.Hidden then
					v.OnDeactivate:Fire()
				else
					v.OnActivate:Fire()
				end
			end
			updateWindows()
		end

		static.Init = function()
			displayOrderStart = Main.DisplayOrders.Window
			sideDisplayOrder = Main.DisplayOrders.SideWindow

			sidesGui = Instance.new("ScreenGui")
			sidesGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			local leftFrame = create({
				{1,"Frame",{Active=true,Name="LeftSide",BackgroundColor3=UI.Colors.Surface0,BackgroundTransparency=1,BorderSizePixel=0,}},
				{2,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Font=3,Name="Resizer",Parent={1},Size=UDim2.new(0,5,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,BackgroundTransparency=0.85,}},
				{3,"Frame",{BackgroundColor3=UI.Colors.BezelMid,BorderSizePixel=0,Name="Line",Parent={2},Position=UDim2.new(0,0,0,0),Size=UDim2.new(0,2,1,0),BackgroundTransparency=0.25,}},
				{4,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Font=3,Name="WindowResizer",Parent={1},Position=UDim2.new(1,-300,0,0),Size=UDim2.new(1,0,0,4),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,BackgroundTransparency=0,}},
				{5,"Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=UI.Colors.BezelMid,BorderSizePixel=0,Name="Line",Parent={4},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,36,0,2),BackgroundTransparency=0.25,}},
				{6,"UICorner",{CornerRadius=UDim.new(1,0),Parent={5},}},
			})
			leftSide.Frame = leftFrame
			leftFrame.Position = UDim2.new(0,-leftSide.Width-10,0,0)
			leftSide.WindowResizer = leftFrame.WindowResizer
			leftFrame.WindowResizer.Parent = nil
			leftFrame.Parent = sidesGui

			local rightFrame = create({
				{1,"Frame",{Active=true,Name="RightSide",BackgroundColor3=UI.Colors.Surface0,BackgroundTransparency=1,BorderSizePixel=0,}},
				{2,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Font=3,Name="Resizer",Parent={1},Size=UDim2.new(0,5,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,BackgroundTransparency=0.85,}},
				{3,"Frame",{BackgroundColor3=UI.Colors.BezelMid,BorderSizePixel=0,Name="Line",Parent={2},Position=UDim2.new(0,3,0,0),Size=UDim2.new(0,2,1,0),BackgroundTransparency=0.25,}},
				{4,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Font=3,Name="WindowResizer",Parent={1},Position=UDim2.new(1,-300,0,0),Size=UDim2.new(1,0,0,4),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,BackgroundTransparency=0,}},
				{5,"Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=UI.Colors.BezelMid,BorderSizePixel=0,Name="Line",Parent={4},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,36,0,2),BackgroundTransparency=0.25,}},
				{6,"UICorner",{CornerRadius=UDim.new(1,0),Parent={5},}},
			})
			rightSide.Frame = rightFrame
			rightFrame.Position = UDim2.new(1,10,0,0)
			rightSide.WindowResizer = rightFrame.WindowResizer
			rightFrame.WindowResizer.Parent = nil
			rightFrame.Parent = sidesGui

			sideResizerHook(leftFrame.Resizer,"H",leftSide)
			sideResizerHook(rightFrame.Resizer,"H",rightSide)

			alignIndicator = Instance.new("ScreenGui")
			alignIndicator.DisplayOrder = Main.DisplayOrders.Core
			local indicator = Instance.new("Frame",alignIndicator)
			indicator.BackgroundColor3 = UI.Colors.Accent
			indicator.BorderSizePixel = 0
			indicator.BackgroundTransparency = 0.72
			indicator.Name = "Indicator"
			local corner = Instance.new("UICorner",indicator)
			corner.CornerRadius = UDim.new(0,12)

			local leftToggle = create({
				{1,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface2,BorderSizePixel=0,FontFace=UI.F_EXTRA,Name="LeftToggle",Position=UDim2.new(0,4,0,-40),Size=UDim2.new(0,22,0,34),Text="<",TextColor3=UI.Colors.Text,TextSize=13,}},
				{2,"UICorner",{CornerRadius=UDim.new(0,8),Parent={1},}},
			})
			UI.CushionStroke(leftToggle, UI.Colors.BezelTop, 0.45, 2)
			local rightToggle = leftToggle:Clone()
			rightToggle.Name = "RightToggle"
			rightToggle.Position = UDim2.new(1,-26,0,-40)
			UI.BindSurface(leftToggle, UI.Colors.Surface2, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)
			UI.BindSurface(rightToggle, UI.Colors.Surface2, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)

			leftToggle.MouseButton1Click:Connect(function()
				static.ToggleSide("left")
			end)

			rightToggle.MouseButton1Click:Connect(function()
				static.ToggleSide("right")
			end)

			leftToggle.Parent = sidesGui
			rightToggle.Parent = sidesGui

			sidesGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				local maxWidth = math.max(300,sidesGui.AbsoluteSize.X-static.FreeWidth)
				leftSide.Width = math.max(static.MinWidth,math.min(leftSide.Width,maxWidth-rightSide.Width))
				rightSide.Width = math.max(static.MinWidth,math.min(rightSide.Width,maxWidth-leftSide.Width))
				for i = 1,#visibleWindows do
					visibleWindows[i]:MoveInBoundary()
				end
				updateWindows(true)
			end)

			sidesGui.DisplayOrder = sideDisplayOrder - 1
			Lib.ShowGui(sidesGui)
			updateSideFrames()
		end

		local mt = {__index = funcs}
		static.new = function()
			local obj = setmetatable({
				Minimized = false,
				Dragging = false,
				Resizing = false,
				Aligned = false,
				Draggable = true,
				Resizable = true,
				ResizableInternal = true,
				Alignable = true,
				Closed = true,
				SizeX = 300,
				SizeY = 300,
				MinX = 200,
				MinY = 200,
				PosX = 0,
				PosY = 0,
				GuiElems = {},
				Tweens = {},
				Elements = {},
				OnActivate = Lib.Signal.new(),
				OnDeactivate = Lib.Signal.new(),
				OnMinimize = Lib.Signal.new(),
				OnRestore = Lib.Signal.new()
			},mt)
			obj.Gui = createGui(obj)
			return obj
		end

		return static
	end)()

	Lib.ContextMenu = (function()
		local funcs = {}
		local mouse

		local function createGui(self)
			local contextGui = create({
				{1,"ScreenGui",{DisplayOrder=1000000,Name="Context",ZIndexBehavior=Enum.ZIndexBehavior.Sibling,}},
				{2,"Frame",{Active=true,BackgroundColor3=UI.Colors.Surface2,BorderSizePixel=0,Name="Main",Parent={1},Position=UDim2.new(0.5,-105,0.5,-150),Size=UDim2.new(0,210,0,100),ZIndex=2,}},
				{3,"UICorner",{CornerRadius=UDim.new(0,10),Parent={2},}},
				{4,"Frame",{BackgroundColor3=UI.Colors.Surface2,BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,Name="Container",Parent={2},Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,}},
				{5,"UICorner",{CornerRadius=UDim.new(0,10),Parent={4},}},
				{6,"ScrollingFrame",{Active=true,BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,0),Name="List",Parent={4},Position=UDim2.new(0,4,0,4),ScrollBarImageColor3=UI.Colors.SurfaceHover,ScrollBarThickness=4,Size=UDim2.new(1,-8,1,-8),VerticalScrollBarInset=1,ZIndex=4,}},
				{7,"UIListLayout",{Padding=UDim.new(0,2),Parent={6},SortOrder=2,}},
				{8,"Frame",{BackgroundTransparency=1,BorderSizePixel=0,Name="SearchFrame",Parent={4},Size=UDim2.new(1,0,0,34),Visible=false,ZIndex=5,}},
				{9,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Name="SearchContainer",Parent={8},Position=UDim2.new(0,6,0,5),Size=UDim2.new(1,-12,0,24),ZIndex=6,}},
				{10,"TextBox",{BackgroundTransparency=1,FontFace=UI.F_MED,Name="SearchBox",Parent={9},PlaceholderColor3=UI.Colors.TextDim,PlaceholderText="Search...",Position=UDim2.new(0,8,0,0),Size=UDim2.new(1,-16,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=12,TextXAlignment=0,ZIndex=7,}},
				{11,"UICorner",{CornerRadius=UDim.new(0,7),Parent={9},}},
				{12,"Frame",{BackgroundColor3=UI.Colors.Divider,BackgroundTransparency=0.5,BorderSizePixel=0,Name="Line",Parent={8},Position=UDim2.new(0,6,1,-1),Size=UDim2.new(1,-12,0,1),ZIndex=6,}},
				{13,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.AccentSoft,BackgroundTransparency=1,BorderSizePixel=0,FontFace=UI.F_SEMI,Name="Entry",Parent={1},Size=UDim2.new(1,0,0,26),Text="",TextSize=13,Visible=false,ZIndex=5,}},
				{14,"TextLabel",{BackgroundTransparency=1,BorderSizePixel=0,FontFace=UI.F_SEMI,Name="EntryName",Parent={13},Position=UDim2.new(0,28,0,0),Size=UDim2.new(1,-34,1,0),Text="Duplicate",TextColor3=UI.Colors.Text,TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=0,ZIndex=6,}},
				{15,"TextLabel",{BackgroundTransparency=1,FontFace=UI.M_MED,Name="Shortcut",Parent={13},Position=UDim2.new(0,28,0,0),Size=UDim2.new(1,-36,1,0),Text="Ctrl+D",TextColor3=UI.Colors.TextDim,TextSize=11,TextXAlignment=1,ZIndex=6,}},
				{16,"ImageLabel",{AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,ImageRectOffset=Vector2.new(304,0),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={13},Position=UDim2.new(0,6,0.5,0),ScaleType=4,Size=UDim2.new(0,16,0,16),ZIndex=6,}},
				{17,"UICorner",{CornerRadius=UDim.new(0,6),Parent={13},}},
				{18,"Frame",{BackgroundTransparency=1,BorderSizePixel=0,Name="Divider",Parent={1},Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,0,9),Visible=false,ZIndex=5,}},
				{19,"Frame",{BackgroundColor3=UI.Colors.Divider,BackgroundTransparency=0.5,BorderSizePixel=0,Name="Line",Parent={18},Position=UDim2.new(0,6,0.5,0),Size=UDim2.new(1,-12,0,1),ZIndex=6,}},
				{20,"TextLabel",{AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,BorderSizePixel=0,FontFace=UI.F_BOLD,Name="DividerName",Parent={18},Position=UDim2.new(0,6,0.5,0),Size=UDim2.new(1,-12,1,0),Text="Objects",TextColor3=UI.Colors.TextDim,TextSize=11,TextXAlignment=0,Visible=false,ZIndex=6,}}
			})

			UI.AttachBezel(contextGui.Main, 10, 2.5, 25)
			UI.BindFocusWell(contextGui.Main.Container.SearchFrame.SearchContainer, contextGui.Main.Container.SearchFrame.SearchContainer.SearchBox)

			self.GuiElems.Main = contextGui.Main
			self.GuiElems.List = contextGui.Main.Container.List
			self.GuiElems.Entry = contextGui.Entry
			self.GuiElems.Divider = contextGui.Divider
			self.GuiElems.SearchFrame = contextGui.Main.Container.SearchFrame
			self.GuiElems.SearchBar = self.GuiElems.SearchFrame.SearchContainer.SearchBox
			Lib.ViewportTextBox.convert(self.GuiElems.SearchBar)

			self.GuiElems.SearchBar:GetPropertyChangedSignal("Text"):Connect(function()
				local lower,find = string.lower,string.find
				local searchText = lower(self.GuiElems.SearchBar.Text)
				local items = self.Items
				local map = self.ItemToEntryMap

				if searchText ~= "" then
					local results = {}
					local count = 1
					for i = 1,#items do
						local item = items[i]
						local entry = map[item]
						if entry then
							if not item.Divider and find(lower(item.Name),searchText,1,true) then
								results[count] = item
								count = count + 1
							else
								entry.Visible = false
							end
						end
					end
					table.sort(results,function(a,b) return a.Name < b.Name end)
					for i = 1,#results do
						local entry = map[results[i]]
						entry.LayoutOrder = i
						entry.Visible = true
					end
				else
					for i = 1,#items do
						local entry = map[items[i]]
						if entry then entry.LayoutOrder = i entry.Visible = true end
					end
				end

				local toSize = self.GuiElems.List.UIListLayout.AbsoluteContentSize.Y + 6
				self.GuiElems.List.CanvasSize = UDim2.new(0,0,0,toSize-6)
			end)

			return contextGui
		end

		funcs.Add = function(self,item)
			local newItem = {
				Name = item.Name or "Item",
				Icon = item.Icon or "",
				Shortcut = item.Shortcut or "",
				OnClick = item.OnClick,
				OnHover = item.OnHover,
				Disabled = item.Disabled or false,
				DisabledIcon = item.DisabledIcon or item.Icon or "",
				IconMap = item.IconMap,
				OnRightClick = item.OnRightClick
			}

			if self.QueuedDivider then
				local text = self.QueuedDividerText and #self.QueuedDividerText > 0 and self.QueuedDividerText
				self:AddDivider(text)
			end
			self.Items[#self.Items+1] = newItem
			self.Updated = nil
		end

		funcs.AddRegistered = function(self,name,disabled)
			if not self.Registered[name] then error(name.." is not registered") end

			if self.QueuedDivider then
				local text = self.QueuedDividerText and #self.QueuedDividerText > 0 and self.QueuedDividerText
				self:AddDivider(text)
			end
			self.Registered[name].Disabled = disabled
			self.Items[#self.Items+1] = self.Registered[name]
			self.Updated = nil
		end

		funcs.Register = function(self,name,item)
			self.Registered[name] = {
				Name = item.Name or "Item",
				Icon = item.Icon or "",
				Shortcut = item.Shortcut or "",
				OnClick = item.OnClick,
				OnHover = item.OnHover,
				DisabledIcon = item.DisabledIcon or "",
				IconMap = item.IconMap,
				OnRightClick = item.OnRightClick
			}
		end

		funcs.UnRegister = function(self,name)
			self.Registered[name] = nil
		end

		funcs.AddDivider = function(self,text)
			self.QueuedDivider = false
			local textWidth = text and service.TextService:GetTextSize(text,14,Enum.Font.SourceSans,Vector2.new(999999999,20)).X or nil
			table.insert(self.Items,{Divider = true, Text = text, TextSize = textWidth and textWidth+4})
			self.Updated = nil
		end

		funcs.QueueDivider = function(self,text)
			self.QueuedDivider = true
			self.QueuedDividerText = text or ""
		end

		funcs.Clear = function(self)
			self.Items = {}
			self.Updated = nil
		end

		funcs.Refresh = function(self)
			for i,v in pairs(self.GuiElems.List:GetChildren()) do
				if not v:IsA("UIListLayout") then
					v:Destroy()
				end
			end
			local map = {}
			self.ItemToEntryMap = map

			local dividerFrame = self.GuiElems.Divider
			local contextList = self.GuiElems.List
			local entryFrame = self.GuiElems.Entry
			local items = self.Items

			for i = 1,#items do
				local item = items[i]
				if item.Divider then
					local newDivider = dividerFrame:Clone()
					newDivider.Line.BackgroundColor3 = self.Theme.DividerColor
					if item.Text then
						newDivider.Size = UDim2.new(1,0,0,20)
						newDivider.Line.Position = UDim2.new(0,item.TextSize,0.5,0)
						newDivider.Line.Size = UDim2.new(1,-item.TextSize,0,1)
						newDivider.DividerName.TextColor3 = self.Theme.TextColor
						newDivider.DividerName.Text = item.Text
						newDivider.DividerName.Visible = true
					end
					newDivider.Visible = true
					map[item] = newDivider
					newDivider.Parent = contextList
				else
					local newEntry = entryFrame:Clone()
					newEntry.BackgroundColor3 = self.Theme.HighlightColor
					newEntry.EntryName.TextColor3 = self.Theme.TextColor
					newEntry.EntryName.Text = item.Name
					newEntry.Shortcut.Text = item.Shortcut
					if item.Disabled then
						newEntry.EntryName.TextColor3 = Color3.new(150/255,150/255,150/255)
						newEntry.Shortcut.TextColor3 = Color3.new(150/255,150/255,150/255)
					end

					if self.Iconless then
						newEntry.EntryName.Position = UDim2.new(0,8,0,0)
						newEntry.EntryName.Size = UDim2.new(1,-16,1,0)
						newEntry.Icon.Visible = false
					else			
						local iconIndex
						if item.Disabled and item.DisabledIcon then
							iconIndex = item.DisabledIcon
						elseif item.Icon then
							iconIndex =  item.Icon
						end
						
						-- Explorer.MiscIcons:DisplayExplorerIcons(newEntry.Icon, iconIndex)
						if item.IconMap then
							if type(iconIndex) == "number" then
								item.IconMap:Display(newEntry.Icon, iconIndex)
							elseif type(iconIndex) == "string" then
								item.IconMap:DisplayByKey(newEntry.Icon, iconIndex)
							end
						elseif type(iconIndex) == "string" then
							newEntry.Icon.Image = iconIndex
						end
					end

					if not item.Disabled then
						if item.OnClick then
							newEntry.MouseButton1Click:Connect(function()
								item.OnClick(item.Name)
								if not item.NoHide then
									self:Hide()
								end
							end)
						end

						if item.OnRightClick then
							newEntry.MouseButton2Click:Connect(function()
								item.OnRightClick(item.Name)
								if not item.NoHide then
									self:Hide()
								end
							end)
						end
					end

					newEntry.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							UI.Tween(newEntry, { BackgroundTransparency = 0 }, UI.TI_FAST)
						end
					end)

					newEntry.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							UI.Tween(newEntry, { BackgroundTransparency = 1 }, UI.TI_FAST)
						end
					end)

					newEntry.Visible = true
					map[item] = newEntry
					newEntry.Parent = contextList
				end
			end
			self.Updated = true
		end

		funcs.Show = function(self,x,y)
			local elems = self.GuiElems
			elems.SearchFrame.Visible = self.SearchEnabled
			elems.List.Position = UDim2.new(0,4,0,4 + (self.SearchEnabled and 34 or 0))
			elems.List.Size = UDim2.new(1,-8,1,-8 - (self.SearchEnabled and 34 or 0))
			if self.SearchEnabled and self.ClearSearchOnShow then elems.SearchBar.Text = "" end
			self.GuiElems.List.CanvasPosition = Vector2.new(0,0)

			if not self.Updated then
				self:Refresh()
			end

			-- Vars
			local reverseY = false
			local x,y = x or mouse.X, y or mouse.Y
			local maxX,maxY = mouse.ViewSizeX,mouse.ViewSizeY

			-- Position and show
			if x + self.Width > maxX then
				x = self.ReverseX and x - self.Width or maxX - self.Width
			end
			elems.Main.Position = UDim2.new(0,x,0,y)
			elems.Main.Size = UDim2.new(0,self.Width,0,0)
			self.Gui.DisplayOrder = Main.DisplayOrders.Menu
			Lib.ShowGui(self.Gui)

			-- Size adjustment
			local extraSearch = self.SearchEnabled and 34 or 0
			local toSize = elems.List.UIListLayout.AbsoluteContentSize.Y + 10 + extraSearch
			if self.MaxHeight and toSize > self.MaxHeight then
				elems.List.CanvasSize = UDim2.new(0,0,0,elems.List.UIListLayout.AbsoluteContentSize.Y + 4)
				toSize = self.MaxHeight
			else
				elems.List.CanvasSize = UDim2.new(0,0,0,0)
			end
			if y + toSize > maxY then reverseY = true end

			-- Close event
			local closable
			if self.CloseEvent then self.CloseEvent:Disconnect() end
			self.CloseEvent = service.UserInputService.InputBegan:Connect(function(input)
				if not closable then return end

				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if not Lib.CheckMouseInGui(elems.Main) then
						self.CloseEvent:Disconnect()
						self:Hide()
					end
				end
			end)

			-- Resize
			if reverseY then
				elems.Main.Position = UDim2.new(0,x,0,y-(self.ReverseYOffset or 0))
				local newY = y - toSize - (self.ReverseYOffset or 0)
				y = newY >= 0 and newY or 0
				elems.Main:TweenSizeAndPosition(UDim2.new(0,self.Width,0,toSize),UDim2.new(0,x,0,y),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.2,true)
			else
				elems.Main:TweenSize(UDim2.new(0,self.Width,0,toSize),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.2,true)
			end

			-- Close debounce
			Lib.FastWait()
			if self.SearchEnabled and self.FocusSearchOnShow then elems.SearchBar:CaptureFocus() end
			closable = true
		end

		funcs.Hide = function(self)
			if self.CloseEvent then
				self.CloseEvent:Disconnect()
				self.CloseEvent = nil
			end
			self.Gui.Parent = nil
		end

		funcs.ApplyTheme = function(self,data)
			local theme = self.Theme
			theme.ContentColor = data.ContentColor or UI.Colors.Surface2
			theme.OutlineColor = data.OutlineColor or UI.Colors.Surface2
			theme.DividerColor = data.DividerColor or UI.Colors.Divider
			theme.TextColor = data.TextColor or UI.Colors.Text
			theme.HighlightColor = data.HighlightColor or UI.Colors.AccentSoft

			self.GuiElems.Main.BackgroundColor3 = theme.ContentColor
			self.GuiElems.Main.Container.BackgroundColor3 = theme.ContentColor
		end

		local mt = {__index = funcs}
		local function new()
			if not mouse then mouse = Main.Mouse or service.Players.LocalPlayer:GetMouse() end

			local obj = setmetatable({
				Width = 200,
				MaxHeight = nil,
				Iconless = false,
				SearchEnabled = false,
				ClearSearchOnShow = true,
				FocusSearchOnShow = true,
				Updated = false,
				QueuedDivider = false,
				QueuedDividerText = "",
				Items = {},
				Registered = {},
				GuiElems = {},
				Theme = {}
			},mt)
			obj.Gui = createGui(obj)
			obj:ApplyTheme({})
			return obj
		end

		return {new = new}
	end)()

	Lib.CodeFrame = (function()
		local funcs = {}

		local typeMap = {
			[1] = "String",
			[2] = "String",
			[3] = "String",
			[4] = "Comment",
			[5] = "Operator",
			[6] = "Number",
			[7] = "Keyword",
			[8] = "BuiltIn",
			[9] = "LocalMethod",
			[10] = "LocalProperty",
			[11] = "Nil",
			[12] = "Bool",
			[13] = "Function",
			[14] = "Local",
			[15] = "Self",
			[16] = "FunctionName",
			[17] = "Bracket"
		}

		local specialKeywordsTypes = {
			["nil"] = 11,
			["true"] = 12,
			["false"] = 12,
			["function"] = 13,
			["local"] = 14,
			["self"] = 15
		}

		local keywords = {
			["and"] = true,
			["break"] = true, 
			["do"] = true,
			["else"] = true,
			["elseif"] = true,
			["end"] = true,
			["false"] = true,
			["for"] = true,
			["function"] = true,
			["if"] = true,
			["in"] = true,
			["local"] = true,
			["nil"] = true,
			["not"] = true,
			["or"] = true,
			["repeat"] = true,
			["return"] = true,
			["then"] = true,
			["true"] = true,
			["until"] = true,
			["while"] = true,
			["plugin"] = true
		}

		local builtIns = {
			["delay"] = true,
			["elapsedTime"] = true,
			["require"] = true,
			["spawn"] = true,
			["tick"] = true,
			["time"] = true,
			["typeof"] = true,
			["UserSettings"] = true,
			["wait"] = true,
			["warn"] = true,
			["game"] = true,
			["shared"] = true,
			["script"] = true,
			["workspace"] = true,
			["assert"] = true,
			["collectgarbage"] = true,
			["error"] = true,
			["getfenv"] = true,
			["getmetatable"] = true,
			["ipairs"] = true,
			["loadstring"] = true,
			["newproxy"] = true,
			["next"] = true,
			["pairs"] = true,
			["pcall"] = true,
			["print"] = true,
			["rawequal"] = true,
			["rawget"] = true,
			["rawset"] = true,
			["select"] = true,
			["setfenv"] = true,
			["setmetatable"] = true,
			["tonumber"] = true,
			["tostring"] = true,
			["type"] = true,
			["unpack"] = true,
			["xpcall"] = true,
			["_G"] = true,
			["_VERSION"] = true,
			["coroutine"] = true,
			["debug"] = true,
			["math"] = true,
			["os"] = true,
			["string"] = true,
			["table"] = true,
			["bit32"] = true,
			["utf8"] = true,
			["Axes"] = true,
			["BrickColor"] = true,
			["CFrame"] = true,
			["Color3"] = true,
			["ColorSequence"] = true,
			["ColorSequenceKeypoint"] = true,
			["DockWidgetPluginGuiInfo"] = true,
			["Enum"] = true,
			["Faces"] = true,
			["Instance"] = true,
			["NumberRange"] = true,
			["NumberSequence"] = true,
			["NumberSequenceKeypoint"] = true,
			["PathWaypoint"] = true,
			["PhysicalProperties"] = true,
			["Random"] = true,
			["Ray"] = true,
			["Rect"] = true,
			["Region3"] = true,
			["Region3int16"] = true,
			["TweenInfo"] = true,
			["UDim"] = true,
			["UDim2"] = true,
			["Vector2"] = true,
			["Vector2int16"] = true,
			["Vector3"] = true,
			["Vector3int16"] = true,

			["getgenv"] = true,
			["getrenv"] = true,
			["getsenv"] = true,
			["getgc"] = true,
			["getreg"] = true,
			["filtergc"] = true,
			["saveinstance"] = true,
			["decompile"] = true,
			["syn"] = true,
			["getupvalue"] = true,
			["getupvalues"] = true,
			["setupvalue"] = true,
			["getstack"] = true,
			["setstack"] = true,
			["getconstants"] = true,
			["getconstant"] = true,
			["setconstant"] = true,
			["getproto"] = true,
			["getprotos"] = true,
			["checkcaller"] = true,
			["clonefunction"] = true,
			["cloneref"] = true,
			["getfunctionhash"] = true,
			["gethwid"] = true,
			["hookfunction"] = true,
			["hookmetamethod"] = true,
			["iscclosure"] = true,
			["islclosure"] = true,
			["newcclosure"] = true,
			["isexecutorclosure"] = true,
			["restorefunction"] = true,
			["crypt"] = true,
			["Drawing"] = true,

		}

		local builtInInited = false

		local richReplace = {
			["'"] = "&apos;",
			["\""] = "&quot;",
			["<"] = "&lt;",
			[">"] = "&gt;",
			["&"] = "&amp;"
		}

		local tabSub = "\205"
		local tabReplacement = (" %s%s "):format(tabSub,tabSub)

		local tabJumps = {
			[("[^%s] %s"):format(tabSub,tabSub)] = 0,
			[(" %s%s"):format(tabSub,tabSub)] = -1,
			[("%s%s "):format(tabSub,tabSub)] = 2,
			[("%s [^%s]"):format(tabSub,tabSub)] = 1,
		}

		local tweenService = service.TweenService
		local lineTweens = {}

		local function initBuiltIn()
			local env = getfenv()
			local type = type
			local tostring = tostring
			for name,_ in next,builtIns do
				local envVal = env[name]
				if type(envVal) == "table" then
					local items = {}
					for i,v in next,envVal do
						items[i] = true
					end
					builtIns[name] = items
				end
			end

			local enumEntries = {}
			local enums = Enum:GetEnums()
			for i = 1,#enums do
				enumEntries[tostring(enums[i])] = true
			end
			builtIns["Enum"] = enumEntries

			builtInInited = true
		end

		local function setupEditBox(obj)
			local editBox = obj.GuiElems.EditBox

			editBox.Focused:Connect(function()
				obj:ConnectEditBoxEvent()
				obj.Editing = true
			end)

			editBox.FocusLost:Connect(function()
				obj:DisconnectEditBoxEvent()
				obj.Editing = false
			end)

			editBox:GetPropertyChangedSignal("Text"):Connect(function()
				local text = editBox.Text
				if #text == 0 or obj.EditBoxCopying then return end
				editBox.Text = ""
				obj:AppendText(text)
			end)
		end

		local function setupMouseSelection(obj)
			local mouse = plr:GetMouse()
			local codeFrame = obj.GuiElems.LinesFrame
			local lines = obj.Lines

			codeFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					local fontSizeX,fontSizeY = math.ceil(obj.FontSize/2),obj.FontSize

					local relX = mouse.X - codeFrame.AbsolutePosition.X
					local relY = mouse.Y - codeFrame.AbsolutePosition.Y
					local selX = math.round(relX / fontSizeX) + obj.ViewX
					local selY = math.floor(relY / fontSizeY) + obj.ViewY
					local releaseEvent,mouseEvent,scrollEvent
					local scrollPowerV,scrollPowerH = 0,0
					selY = math.min(#lines-1,selY)
					local relativeLine = lines[selY+1] or ""
					selX = math.min(#relativeLine, selX + obj:TabAdjust(selX,selY))

					obj.SelectionRange = {{-1,-1},{-1,-1}}
					obj:MoveCursor(selX,selY)
					obj.FloatCursorX = selX

					local function updateSelection()
						local relX = mouse.X - codeFrame.AbsolutePosition.X
						local relY = mouse.Y - codeFrame.AbsolutePosition.Y
						local sel2X = math.max(0,math.round(relX / fontSizeX) + obj.ViewX)
						local sel2Y = math.max(0,math.floor(relY / fontSizeY) + obj.ViewY)

						sel2Y = math.min(#lines-1,sel2Y)
						local relativeLine = lines[sel2Y+1] or ""
						sel2X = math.min(#relativeLine, sel2X + obj:TabAdjust(sel2X,sel2Y))

						if sel2Y < selY or (sel2Y == selY and sel2X < selX) then
							obj.SelectionRange = {{sel2X,sel2Y},{selX,selY}}
						else						
							obj.SelectionRange = {{selX,selY},{sel2X,sel2Y}}
						end

						obj:MoveCursor(sel2X,sel2Y)
						obj.FloatCursorX = sel2X
						obj:Refresh()
					end

					releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							mouseEvent:Disconnect()
							scrollEvent:Disconnect()
							obj:SetCopyableSelection()
							--updateSelection()
						end
					end)

					mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							local upDelta = mouse.Y - codeFrame.AbsolutePosition.Y
							local downDelta = mouse.Y - codeFrame.AbsolutePosition.Y - codeFrame.AbsoluteSize.Y
							local leftDelta = mouse.X - codeFrame.AbsolutePosition.X
							local rightDelta = mouse.X - codeFrame.AbsolutePosition.X - codeFrame.AbsoluteSize.X
							scrollPowerV = 0
							scrollPowerH = 0
							if downDelta > 0 then
								scrollPowerV = math.floor(downDelta*0.05) + 1
							elseif upDelta < 0 then
								scrollPowerV = math.ceil(upDelta*0.05) - 1
							end
							if rightDelta > 0 then
								scrollPowerH = math.floor(rightDelta*0.05) + 1
							elseif leftDelta < 0 then
								scrollPowerH = math.ceil(leftDelta*0.05) - 1
							end
							updateSelection()
						end
					end)

					scrollEvent = game:GetService("RunService").RenderStepped:Connect(function()
						if scrollPowerV ~= 0 or scrollPowerH ~= 0 then
							obj:ScrollDelta(scrollPowerH,scrollPowerV)
							updateSelection()
						end
					end)

					obj:Refresh()
				end
			end)
		end

		local function makeFrame(obj)
			local frame = create({
				{1,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Position=UDim2.new(0.5,-300,0.5,-200),Size=UDim2.new(0,600,0,400),}},
			})

			-- transparency override intentionally disabled; frame stays opaque

			local elems = {}

			local linesFrame = Instance.new("Frame")
			linesFrame.Name = "Lines"
			linesFrame.BackgroundTransparency = 1
			linesFrame.Size = UDim2.new(1,0,1,0)
			linesFrame.ClipsDescendants = true
			linesFrame.Parent = frame

			local lineNumbersLabel = Instance.new("TextLabel")
			lineNumbersLabel.Name = "LineNumbers"
			lineNumbersLabel.BackgroundTransparency = 1
			lineNumbersLabel.Font = Enum.Font.Code
			lineNumbersLabel.TextXAlignment = Enum.TextXAlignment.Right
			lineNumbersLabel.TextYAlignment = Enum.TextYAlignment.Top
			lineNumbersLabel.ClipsDescendants = true
			lineNumbersLabel.RichText = true
			lineNumbersLabel.Parent = frame

			local cursor = Instance.new("Frame")
			cursor.Name = "Cursor"
			cursor.BackgroundColor3 = Color3.fromRGB(220,220,220)
			cursor.BorderSizePixel = 0
			cursor.Parent = frame

			local editBox = Instance.new("TextBox")
			editBox.Name = "EditBox"
			editBox.MultiLine = true
			editBox.Visible = false
			editBox.Parent = frame

			lineTweens.Invis = tweenService:Create(cursor,TweenInfo.new(0.4,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundTransparency = 1})
			lineTweens.Vis = tweenService:Create(cursor,TweenInfo.new(0.2,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundTransparency = 0})

			elems.LinesFrame = linesFrame
			elems.LineNumbersLabel = lineNumbersLabel
			elems.Cursor = cursor
			elems.EditBox = editBox
			elems.ScrollCorner = create({{1,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Name="ScrollCorner",Position=UDim2.new(1,-10,1,-10),Size=UDim2.new(0,10,0,10),Visible=false,}}})

			elems.ScrollCorner.Parent = frame
			linesFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					obj:SetEditing(true,input)
				end
			end)

			obj.Frame = frame
			obj.Gui = frame
			obj.GuiElems = elems
			setupEditBox(obj)
			setupMouseSelection(obj)

			return frame
		end

		funcs.GetSelectionText = function(self)
			if not self:IsValidRange() then return "" end

			local selectionRange = self.SelectionRange
			local selX,selY = selectionRange[1][1], selectionRange[1][2]
			local sel2X,sel2Y = selectionRange[2][1], selectionRange[2][2]
			local deltaLines = sel2Y-selY
			local lines = self.Lines

			if not lines[selY+1] or not lines[sel2Y+1] then return "" end

			if deltaLines == 0 then
				return self:ConvertText(lines[selY+1]:sub(selX+1,sel2X), false)
			end

			local leftSub = lines[selY+1]:sub(selX+1)
			local rightSub = lines[sel2Y+1]:sub(1,sel2X)

			local result = leftSub.."\n" 
			for i = selY+1,sel2Y-1 do
				result = result..lines[i+1].."\n"
			end
			result = result..rightSub

			return self:ConvertText(result,false)
		end

		funcs.SetCopyableSelection = function(self)
			local text = self:GetSelectionText()
			local editBox = self.GuiElems.EditBox

			self.EditBoxCopying = true
			editBox.Text = text
			editBox.SelectionStart = 1
			editBox.CursorPosition = #editBox.Text + 1
			self.EditBoxCopying = false
		end

		funcs.ConnectEditBoxEvent = function(self)
			if self.EditBoxEvent then
				self.EditBoxEvent:Disconnect()
			end

			self.EditBoxEvent = service.UserInputService.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

				local keycodes = Enum.KeyCode
				local keycode = input.KeyCode

				local function setupMove(key,func)
					local endCon,finished
					endCon = service.UserInputService.InputEnded:Connect(function(input)
						if input.KeyCode ~= key then return end
						endCon:Disconnect()
						finished = true
					end)
					func()
					Lib.FastWait(0.5)
					while not finished do func() Lib.FastWait(0.03) end
				end

				if keycode == keycodes.Down then
					setupMove(keycodes.Down,function()
						self.CursorX = self.FloatCursorX
						self.CursorY = self.CursorY + 1
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Up then
					setupMove(keycodes.Up,function()
						self.CursorX = self.FloatCursorX
						self.CursorY = self.CursorY - 1
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Left then
					setupMove(keycodes.Left,function()
						local line = self.Lines[self.CursorY+1] or ""
						self.CursorX = self.CursorX - 1 - (line:sub(self.CursorX-3,self.CursorX) == tabReplacement and 3 or 0)
						if self.CursorX < 0 then
							self.CursorY = self.CursorY - 1
							local line2 = self.Lines[self.CursorY+1] or ""
							self.CursorX = #line2
						end
						self.FloatCursorX = self.CursorX
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Right then
					setupMove(keycodes.Right,function()
						local line = self.Lines[self.CursorY+1] or ""
						self.CursorX = self.CursorX + 1 + (line:sub(self.CursorX+1,self.CursorX+4) == tabReplacement and 3 or 0)
						if self.CursorX > #line then
							self.CursorY = self.CursorY + 1
							self.CursorX = 0
						end
						self.FloatCursorX = self.CursorX
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Backspace then
					setupMove(keycodes.Backspace,function()
						local startRange,endRange
						if self:IsValidRange() then
							startRange = self.SelectionRange[1]
							endRange = self.SelectionRange[2]
						else
							endRange = {self.CursorX,self.CursorY}
						end

						if not startRange then
							local line = self.Lines[self.CursorY+1] or ""
							self.CursorX = self.CursorX - 1 - (line:sub(self.CursorX-3,self.CursorX) == tabReplacement and 3 or 0)
							if self.CursorX < 0 then
								self.CursorY = self.CursorY - 1
								local line2 = self.Lines[self.CursorY+1] or ""
								self.CursorX = #line2
							end
							self.FloatCursorX = self.CursorX
							self:UpdateCursor()

							startRange = startRange or {self.CursorX,self.CursorY}
						end

						self:DeleteRange({startRange,endRange},false,true)
						self:ResetSelection(true)
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Delete then
					setupMove(keycodes.Delete,function()
						local startRange,endRange
						if self:IsValidRange() then
							startRange = self.SelectionRange[1]
							endRange = self.SelectionRange[2]
						else
							startRange = {self.CursorX,self.CursorY}
						end

						if not endRange then
							local line = self.Lines[self.CursorY+1] or ""
							local endCursorX = self.CursorX + 1 + (line:sub(self.CursorX+1,self.CursorX+4) == tabReplacement and 3 or 0)
							local endCursorY = self.CursorY
							if endCursorX > #line then
								endCursorY = endCursorY + 1
								endCursorX = 0
							end
							self:UpdateCursor()

							endRange = endRange or {endCursorX,endCursorY}
						end

						self:DeleteRange({startRange,endRange},false,true)
						self:ResetSelection(true)
						self:JumpToCursor()
					end)
				elseif service.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
					if keycode == keycodes.A then
						self.SelectionRange = {{0,0},{#self.Lines[#self.Lines],#self.Lines-1}}
						self:SetCopyableSelection()
						self:Refresh()
					end
				end
			end)
		end

		funcs.DisconnectEditBoxEvent = function(self)
			if self.EditBoxEvent then
				self.EditBoxEvent:Disconnect()
			end
		end

		funcs.ResetSelection = function(self,norefresh)
			self.SelectionRange = {{-1,-1},{-1,-1}}
			if not norefresh then self:Refresh() end
		end

		funcs.IsValidRange = function(self,range)
			local selectionRange = range or self.SelectionRange
			local selX,selY = selectionRange[1][1], selectionRange[1][2]
			local sel2X,sel2Y = selectionRange[2][1], selectionRange[2][2]

			if selX == -1 or (selX == sel2X and selY == sel2Y) then return false end

			return true
		end

		funcs.DeleteRange = function(self,range,noprocess,updatemouse)
			range = range or self.SelectionRange
			if not self:IsValidRange(range) then return end

			local lines = self.Lines
			local selX,selY = range[1][1], range[1][2]
			local sel2X,sel2Y = range[2][1], range[2][2]
			local deltaLines = sel2Y-selY

			if not lines[selY+1] or not lines[sel2Y+1] then return end

			local leftSub = lines[selY+1]:sub(1,selX)
			local rightSub = lines[sel2Y+1]:sub(sel2X+1)
			lines[selY+1] = leftSub..rightSub

			local remove = table.remove
			for i = 1,deltaLines do
				remove(lines,selY+2)
			end

			if range == self.SelectionRange then self.SelectionRange = {{-1,-1},{-1,-1}} end
			if updatemouse then
				self.CursorX = selX
				self.CursorY = selY
				self:UpdateCursor()
			end

			if not noprocess then
				self:ProcessTextChange()
			end
		end

		funcs.AppendText = function(self,text)
			self:DeleteRange(nil,true,true)
			local lines,cursorX,cursorY = self.Lines,self.CursorX,self.CursorY
			local line = lines[cursorY+1]
			local before = line:sub(1,cursorX)
			local after = line:sub(cursorX+1)

			text = text:gsub("\r\n","\n")
			text = self:ConvertText(text,true) -- Tab Convert

			local textLines = text:split("\n")
			local insert = table.insert

			for i = 1,#textLines do
				local linePos = cursorY+i
				if i > 1 then insert(lines,linePos,"") end

				local textLine = textLines[i]
				local newBefore = (i == 1 and before or "")
				local newAfter = (i == #textLines and after or "")

				lines[linePos] = newBefore..textLine..newAfter
			end

			if #textLines > 1 then cursorX = 0 end

			self:ProcessTextChange()
			self.CursorX = cursorX + #textLines[#textLines]
			self.CursorY = cursorY + #textLines-1
			self:UpdateCursor()
		end

		funcs.ScrollDelta = function(self,x,y)
			self.ScrollV:ScrollTo(self.ScrollV.Index + y)
			self.ScrollH:ScrollTo(self.ScrollH.Index + x)
		end

		-- x and y starts at 0
		funcs.TabAdjust = function(self,x,y)
			local lines = self.Lines
			local line = lines[y+1]
			x=x+1

			if line then
				local left = line:sub(x-1,x-1)
				local middle = line:sub(x,x)
				local right = line:sub(x+1,x+1)
				local selRange = (#left > 0 and left or " ") .. (#middle > 0 and middle or " ") .. (#right > 0 and right or " ")

				for i,v in pairs(tabJumps) do
					if selRange:find(i) then
						return v
					end
				end
			end
			return 0
		end

		funcs.SetEditing = function(self,on,input)			
			self:UpdateCursor(input)

			if on then
				if self.Editable then
					self.GuiElems.EditBox.Text = ""
					self.GuiElems.EditBox:CaptureFocus()
				end
			else
				self.GuiElems.EditBox:ReleaseFocus()
			end
		end

		funcs.CursorAnim = function(self,on)
			local cursor = self.GuiElems.Cursor
			local animTime = tick()
			self.LastAnimTime = animTime

			if not on then return end

			lineTweens.Invis:Cancel()
			lineTweens.Vis:Cancel()
			cursor.BackgroundTransparency = 0

			coroutine.wrap(function()
				while self.Editable do
					Lib.FastWait(0.5)
					if self.LastAnimTime ~= animTime then return end
					lineTweens.Invis:Play()
					Lib.FastWait(0.4)
					if self.LastAnimTime ~= animTime then return end
					lineTweens.Vis:Play()
					Lib.FastWait(0.2)
				end
			end)()
		end

		funcs.MoveCursor = function(self,x,y)
			self.CursorX = x
			self.CursorY = y
			self:UpdateCursor()
			self:JumpToCursor()
		end

		funcs.JumpToCursor = function(self)
			self:Refresh()
		end

		funcs.UpdateCursor = function(self,input)
			local linesFrame = self.GuiElems.LinesFrame
			local cursor = self.GuiElems.Cursor			
			local hSize = math.max(0,linesFrame.AbsoluteSize.X)
			local vSize = math.max(0,linesFrame.AbsoluteSize.Y)
			local maxLines = math.ceil(vSize / self.FontSize)
			local maxCols = math.ceil(hSize / math.ceil(self.FontSize/2))
			local viewX,viewY = self.ViewX,self.ViewY
			local totalLinesStr = tostring(#self.Lines)
			local fontWidth = math.ceil(self.FontSize / 2)
			local linesOffset = #totalLinesStr*fontWidth + 4*fontWidth

			if input then
				local linesFrame = self.GuiElems.LinesFrame
				local frameX,frameY = linesFrame.AbsolutePosition.X,linesFrame.AbsolutePosition.Y
				local mouseX,mouseY = input.Position.X,input.Position.Y
				local fontSizeX,fontSizeY = math.ceil(self.FontSize/2),self.FontSize

				self.CursorX = self.ViewX + math.round((mouseX - frameX) / fontSizeX)
				self.CursorY = self.ViewY + math.floor((mouseY - frameY) / fontSizeY)
			end

			local cursorX,cursorY = self.CursorX,self.CursorY

			local line = self.Lines[cursorY+1] or ""
			if cursorX > #line then cursorX = #line
			elseif cursorX < 0 then cursorX = 0 end

			if cursorY >= #self.Lines then
				cursorY = math.max(0,#self.Lines-1)
			elseif cursorY < 0 then
				cursorY = 0
			end

			cursorX = cursorX + self:TabAdjust(cursorX,cursorY)

			-- Update modified
			self.CursorX = cursorX
			self.CursorY = cursorY

			local cursorVisible = (cursorX >= viewX) and (cursorY >= viewY) and (cursorX <= viewX + maxCols) and (cursorY <= viewY + maxLines)
			if cursorVisible then
				local offX = (cursorX - viewX)
				local offY = (cursorY - viewY)
				cursor.Position = UDim2.new(0,linesOffset + offX*math.ceil(self.FontSize/2) - 1,0,offY*self.FontSize)
				cursor.Size = UDim2.new(0,1,0,self.FontSize+2)
				cursor.Visible = true
				self:CursorAnim(true)
			else
				cursor.Visible = false
			end
		end

		funcs.MapNewLines = function(self)
			local newLines = {}
			local count = 1
			local text = self.Text
			local find = string.find
			local init = 1

			local pos = find(text,"\n",init,true)
			while pos do
				newLines[count] = pos
				count = count + 1
				init = pos + 1
				pos = find(text,"\n",init,true)
			end

			self.NewLines = newLines
		end

		funcs.PreHighlight = function(self)
			local start = tick()
			local text = self.Text:gsub("\\\\","  ")
			--print("BACKSLASH SUB",tick()-start)
			local textLen = #text
			local found = {}
			local foundMap = {}
			local extras = {}
			local find = string.find
			local sub = string.sub
			self.ColoredLines = {}

			local function findAll(str,pattern,typ,raw)
				local count = #found+1
				local init = 1
				local x,y,extra = find(str,pattern,init,raw)
				while x do
					found[count] = x
					foundMap[x] = typ
					if extra then
						extras[x] = extra
					end

					count = count+1
					init = y+1
					x,y,extra = find(str,pattern,init,raw)
				end
			end
			local start = tick()
			findAll(text,'"',1,true)
			findAll(text,"'",2,true)
			findAll(text,"%[(=*)%[",3)
			findAll(text,"--",4,true)
			table.sort(found)

			local newLines = self.NewLines
			local curLine = 0
			local lineTableCount = 1
			local lineStart = 0
			local lineEnd = 0
			local lastEnding = 0
			local foundHighlights = {}

			for i = 1,#found do
				local pos = found[i]
				if pos <= lastEnding then continue end

				local ending = pos
				local typ = foundMap[pos]
				local function isEscaped(idx)
					local bs = 0
					local k = idx - 1
					while k >= 1 and sub(text, k, k) == "\\" do
						bs += 1
						k -= 1
					end
					return (bs % 2) == 1
				end
				if typ == 1 then
					ending = find(text,'"',pos+1,true)
					while ending and isEscaped(ending) do
						ending = find(text,'"',ending+1,true)
					end
					if not ending then ending = textLen end
				elseif typ == 2 then
					ending = find(text,"'",pos+1,true)
					while ending and isEscaped(ending) do
						ending = find(text,"'",ending+1,true)
					end
					if not ending then ending = textLen end
				elseif typ == 3 then
					_,ending = find(text,"]"..extras[pos].."]",pos+1,true)
					if not ending then ending = textLen end
				elseif typ == 4 then
					local ahead = foundMap[pos+2]

					if ahead == 3 then
						_,ending = find(text,"]"..extras[pos+2].."]",pos+1,true)
						if not ending then ending = textLen end
					else
						ending = find(text,"\n",pos+1,true) or textLen
					end
				end

				while pos > lineEnd do
					curLine = curLine + 1
					--lineTableCount = 1
					lineEnd = newLines[curLine] or textLen+1
				end
				while true do
					local lineTable = foundHighlights[curLine]
					if not lineTable then lineTable = {} foundHighlights[curLine] = lineTable end
					lineTable[pos] = {typ,ending}
					--lineTableCount = lineTableCount + 1

					if ending > lineEnd then
						curLine = curLine + 1
						lineEnd = newLines[curLine] or textLen+1
					else
						break
					end
				end

				lastEnding = ending
				--if i < 200 then print(curLine) end
			end
			self.PreHighlights = foundHighlights
			--print(tick()-start)
			--print(#found,curLine)
		end

		funcs.HighlightLine = function(self,line)
			local cached = self.ColoredLines[line]
			if cached then return cached end

			local sub = string.sub
			local find = string.find
			local match = string.match
			local highlights = {}
			local preHighlights = self.PreHighlights[line] or {}
			local lineText = self.Lines[line] or ""
			local lineLen = #lineText
			local lastEnding = 0
			local currentType = 0
			local lastWord = nil
			local wordBeginsDotted = false
			local funcStatus = 0
			local lineStart = self.NewLines[line-1] or 0

			local preHighlightMap = {}
			for pos,data in next,preHighlights do
				local relativePos = pos-lineStart
				if relativePos < 1 then
					currentType = data[1]
					lastEnding = data[2] - lineStart
					--warn(pos,data[2])
				else
					preHighlightMap[relativePos] = {data[1],data[2]-lineStart}
				end
			end

			for col = 1,#lineText do
				if col <= lastEnding then highlights[col] = currentType continue end

				local pre = preHighlightMap[col]
				if pre then
					currentType = pre[1]
					lastEnding = pre[2]
					highlights[col] = currentType
					wordBeginsDotted = false
					lastWord = nil
					funcStatus = 0
				else
					local char = sub(lineText,col,col)
					if find(char,"[%a_]") then
						local word = match(lineText,"[%a%d_]+",col)
						local wordType = (keywords[word] and 7) or (builtIns[word] and 8)

						lastEnding = col+#word-1

						if wordType ~= 7 then
							if wordBeginsDotted then
								local prevBuiltIn = lastWord and builtIns[lastWord]
								wordType = (prevBuiltIn and type(prevBuiltIn) == "table" and prevBuiltIn[word] and 8) or 10
							end

							if wordType ~= 8 then
								local x,y,br = find(lineText,"^%s*([%({\"'])",lastEnding+1)
								if x then
									wordType = (funcStatus > 0 and br == "(" and 16) or 9
									funcStatus = 0
								end
							end
						else
							wordType = specialKeywordsTypes[word] or wordType
							funcStatus = (word == "function" and 1 or 0)
						end

						lastWord = word
						wordBeginsDotted = false
						if funcStatus > 0 then funcStatus = 1 end

						if wordType then
							currentType = wordType
							highlights[col] = currentType
						else
							currentType = nil
						end
					elseif find(char,"%p") then
						local isDot = (char == ".")
						local isNum = isDot and find(sub(lineText,col+1,col+1),"%d")
						highlights[col] = (isNum and 6 or 5)

						if not isNum then
							local dotStr = isDot and match(lineText,"%.%.?%.?",col)
							if dotStr and #dotStr > 1 then
								currentType = 5
								lastEnding = col+#dotStr-1
								wordBeginsDotted = false
								lastWord = nil
								funcStatus = 0
							else
								if isDot then
									if wordBeginsDotted then
										lastWord = nil
									else
										wordBeginsDotted = true
									end
								else
									wordBeginsDotted = false
									lastWord = nil
								end

								funcStatus = ((isDot or char == ":") and funcStatus == 1 and 2) or 0
							end
						end
					elseif find(char,"%d") then
						local _,endPos = find(lineText,"%x+",col)
						local endPart = sub(lineText,endPos,endPos+1)
						if (endPart == "e+" or endPart == "e-") and find(sub(lineText,endPos+2,endPos+2),"%d") then
							endPos = endPos + 1
						end
						currentType = 6
						lastEnding = endPos
						highlights[col] = 6
						wordBeginsDotted = false
						lastWord = nil
						funcStatus = 0
					else
						highlights[col] = currentType
						local _,endPos = find(lineText,"%s+",col)
						if endPos then
							lastEnding = endPos
						end
					end
				end
			end

			self.ColoredLines[line] = highlights
			return highlights
		end

		funcs.Refresh = function(self)
			local start = tick()

			local linesFrame = self.Frame.Lines
			local hSize = math.max(0,linesFrame.AbsoluteSize.X)
			local vSize = math.max(0,linesFrame.AbsoluteSize.Y)
			local maxLines = math.ceil(vSize / self.FontSize)
			local maxCols = math.ceil(hSize / math.ceil(self.FontSize/2))
			local gsub = string.gsub
			local sub = string.sub

			local viewX,viewY = self.ViewX,self.ViewY

			local lineNumberStr = ""

			for row = 1,maxLines do
				local lineFrame = self.LineFrames[row]
				if not lineFrame then
					lineFrame = Instance.new("Frame")
					lineFrame.Name = "Line"
					lineFrame.Position = UDim2.new(0,0,0,(row-1)*self.FontSize)
					lineFrame.Size = UDim2.new(1,0,0,self.FontSize)
					lineFrame.BorderSizePixel = 0
					lineFrame.BackgroundTransparency = 1

					local selectionHighlight = Instance.new("Frame")
					selectionHighlight.Name = "SelectionHighlight"
					selectionHighlight.BorderSizePixel = 0
					selectionHighlight.BackgroundColor3 = Settings.Theme.Syntax.SelectionBack
					selectionHighlight.Parent = lineFrame

					local label = Instance.new("TextLabel")
					label.Name = "Label"
					label.BackgroundTransparency = 1
					label.Font = Enum.Font.Code
					label.TextSize = self.FontSize
					label.Size = UDim2.new(1,0,0,self.FontSize)
					label.RichText = true
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextColor3 = self.Colors.Text
					label.ZIndex = 2
					label.Parent = lineFrame

					lineFrame.Parent = linesFrame
					self.LineFrames[row] = lineFrame
				end

				local relaY = viewY + row
				local lineText = self.Lines[relaY] or ""
				local resText = ""
				local highlights = self:HighlightLine(relaY)
				local colStart = viewX + 1

				local richTemplates = self.RichTemplates
				local textTemplate = richTemplates.Text
				local selectionTemplate = richTemplates.Selection
				local curType = highlights[colStart]
				local curTemplate = richTemplates[typeMap[curType]] or textTemplate

				-- Selection Highlight
				local selectionRange = self.SelectionRange
				local selPos1 = selectionRange[1]
				local selPos2 = selectionRange[2]
				local selRow,selColumn = selPos1[2],selPos1[1]
				local sel2Row,sel2Column = selPos2[2],selPos2[1]
				local selRelaX,selRelaY = viewX,relaY-1

				if selRelaY >= selPos1[2] and selRelaY <= selPos2[2] then
					local fontSizeX = math.ceil(self.FontSize/2)
					local posX = (selRelaY == selPos1[2] and selPos1[1] or 0) - viewX
					local sizeX = (selRelaY == selPos2[2] and selPos2[1]-posX-viewX or maxCols+viewX)

					lineFrame.SelectionHighlight.Position = UDim2.new(0,posX*fontSizeX,0,0)
					lineFrame.SelectionHighlight.Size = UDim2.new(0,sizeX*fontSizeX,1,0)
					lineFrame.SelectionHighlight.Visible = true
				else
					lineFrame.SelectionHighlight.Visible = false
				end

				-- Selection Text Color for first char
				local inSelection = selRelaY >= selRow and selRelaY <= sel2Row and (selRelaY == selRow and viewX >= selColumn or selRelaY ~= selRow) and (selRelaY == sel2Row and viewX < sel2Column or selRelaY ~= sel2Row)
				if inSelection then
					curType = -999
					curTemplate = selectionTemplate
				end

				for col = 2,maxCols do
					local relaX = viewX + col
					local selRelaX = relaX-1
					local posType = highlights[relaX]

					-- Selection Text Color
					local inSelection = selRelaY >= selRow and selRelaY <= sel2Row and (selRelaY == selRow and selRelaX >= selColumn or selRelaY ~= selRow) and (selRelaY == sel2Row and selRelaX < sel2Column or selRelaY ~= sel2Row)
					if inSelection then
						posType = -999
					end

					if posType ~= curType then
						local template = (inSelection and selectionTemplate) or richTemplates[typeMap[posType]] or textTemplate

						if template ~= curTemplate then
							local nextText = gsub(sub(lineText,colStart,relaX-1),"['\"<>&]",richReplace)
							resText = resText .. (curTemplate ~= textTemplate and (curTemplate .. nextText .. "</font>") or nextText)
							colStart = relaX
							curTemplate = template
						end
						curType = posType
					end
				end

				local lastText = gsub(sub(lineText,colStart,viewX+maxCols),"['\"<>&]",richReplace)
				--warn("SUB",colStart,viewX+maxCols-1)
				if #lastText > 0 then
					resText = resText .. (curTemplate ~= textTemplate and (curTemplate .. lastText .. "</font>") or lastText)
				end

				if self.Lines[relaY] then

					-- REMOVED LINE HIGHLIGHT DUE TO BUG OFFSET
					lineNumberStr = lineNumberStr .. (relaY == self.CursorY and ("<b>"..relaY.."</b>\n") or relaY .. "\n")
					--lineNumberStr = lineNumberStr .. (relaY == self.CursorY and (relaY.."\n") or relaY .. "\n")
				end

				lineFrame.Label.Text = resText
			end

			for i = maxLines+1,#self.LineFrames do
				self.LineFrames[i]:Destroy()
				self.LineFrames[i] = nil
			end

			self.Frame.LineNumbers.Text = lineNumberStr
			self:UpdateCursor()

			--print("REFRESH TIME",tick()-start)
		end

		funcs.UpdateView = function(self)
			local totalLinesStr = tostring(#self.Lines)
			local fontWidth = math.ceil(self.FontSize / 2)
			local linesOffset = #totalLinesStr*fontWidth + 4*fontWidth

			local linesFrame = self.Frame.Lines
			local hSize = linesFrame.AbsoluteSize.X
			local vSize = linesFrame.AbsoluteSize.Y
			local maxLines = math.ceil(vSize / self.FontSize)
			local totalWidth = self.MaxTextCols*fontWidth
			local scrollV = self.ScrollV
			local scrollH = self.ScrollH

			scrollV.VisibleSpace = maxLines
			scrollV.TotalSpace = #self.Lines + 1
			scrollH.VisibleSpace = math.ceil(hSize/fontWidth)
			scrollH.TotalSpace = self.MaxTextCols + 1

			scrollV.Gui.Visible = #self.Lines + 1 > maxLines
			scrollH.Gui.Visible = totalWidth > hSize

			local oldOffsets = self.FrameOffsets
			self.FrameOffsets = Vector2.new(scrollV.Gui.Visible and -10 or 0, scrollH.Gui.Visible and -10 or 0)
			if oldOffsets ~= self.FrameOffsets then
				self:UpdateView()
			else
				scrollV:ScrollTo(self.ViewY,true)
				scrollH:ScrollTo(self.ViewX,true)

				if scrollV.Gui.Visible and scrollH.Gui.Visible then
					scrollV.Gui.Size = UDim2.new(0,10,1,-10)
					scrollH.Gui.Size = UDim2.new(1,-10,0,10)
					self.GuiElems.ScrollCorner.Visible = true
				else
					scrollV.Gui.Size = UDim2.new(0,10,1,0)
					scrollH.Gui.Size = UDim2.new(1,0,0,10)
					self.GuiElems.ScrollCorner.Visible = false
				end

				self.ViewY = scrollV.Index
				self.ViewX = scrollH.Index
				self.Frame.Lines.Position = UDim2.new(0,linesOffset,0,0)
				self.Frame.Lines.Size = UDim2.new(1,-linesOffset+oldOffsets.X,1,oldOffsets.Y)
				self.Frame.LineNumbers.Position = UDim2.new(0,fontWidth,0,0)
				self.Frame.LineNumbers.Size = UDim2.new(0,#totalLinesStr*fontWidth,1,oldOffsets.Y)
				self.Frame.LineNumbers.TextSize = self.FontSize
			end
		end

		funcs.ProcessTextChange = function(self)
			local maxCols = 0
			local lines = self.Lines

			for i = 1,#lines do
				local lineLen = #lines[i]
				if lineLen > maxCols then
					maxCols = lineLen
				end
			end

			self.MaxTextCols = maxCols
			self:UpdateView()	
			self.Text = table.concat(self.Lines,"\n")
			self:MapNewLines()
			self:PreHighlight()
			self:Refresh()
			--self.TextChanged:Fire()
		end

		funcs.ConvertText = function(self,text,toEditor)
			if toEditor then
				--return text:gsub("\t",(" %s%s "):format(tabSub,tabSub))
				return text:gsub("\t","    ") -- Fixed unknown unicode showing when pressing TAB
			else
				return text:gsub((" %s%s "):format(tabSub,tabSub),"\t")
			end
		end

		funcs.GetText = function(self) -- TODO: better (use new tab format)
			local source = table.concat(self.Lines,"\n")
			return self:ConvertText(source,false) -- Tab Convert
		end

		funcs.SetText = function(self,txt)
			txt = self:ConvertText(txt,true) -- Tab Convert
			local lines = self.Lines
			table.clear(lines)
			local count = 1

			for line in txt:gmatch("([^\n\r]*)[\n\r]?") do
				local len = #line
				lines[count] = line
				count = count + 1
			end

			self:ProcessTextChange()
		end

		funcs.MakeRichTemplates = function(self)
			local floor = math.floor
			local templates = {}

			for name,color in pairs(self.Colors) do
				templates[name] = ('<font color="rgb(%s,%s,%s)">'):format(floor(color.r*255),floor(color.g*255),floor(color.b*255))
			end

			self.RichTemplates = templates
		end

		funcs.ApplyTheme = function(self)
			local colors = Settings.Theme.Syntax
			self.Colors = colors
			self.Frame.LineNumbers.TextColor3 = colors.Text
			self.Frame.BackgroundColor3 = colors.Background
		end

		local mt = {__index = funcs}

		local function new()
			if not builtInInited then initBuiltIn() end

			local scrollV = Lib.ScrollBar.new()
			local scrollH = Lib.ScrollBar.new(true)
			scrollH.Gui.Position = UDim2.new(0,0,1,-10)
			local obj = setmetatable({
				FontSize = 16,
				ViewX = 0,
				ViewY = 0,
				Colors = Settings.Theme.Syntax,
				ColoredLines = {},
				Lines = {""},
				LineFrames = {},
				Editable = true,
				Editing = false,
				CursorX = 0,
				CursorY = 0,
				FloatCursorX = 0,
				Text = "",
				PreHighlights = {},
				SelectionRange = {{-1,-1},{-1,-1}},
				NewLines = {},
				FrameOffsets = Vector2.new(0,0),
				MaxTextCols = 0,
				ScrollV = scrollV,
				ScrollH = scrollH
			},mt)

			scrollV.WheelIncrement = 3
			scrollH.Increment = 2
			scrollH.WheelIncrement = 7

			scrollV.Scrolled:Connect(function()
				obj.ViewY = scrollV.Index
				obj:Refresh()
			end)

			scrollH.Scrolled:Connect(function()
				obj.ViewX = scrollH.Index
				obj:Refresh()
			end)

			makeFrame(obj)
			obj:MakeRichTemplates()
			obj:ApplyTheme()
			scrollV:SetScrollFrame(obj.Frame.Lines)
			scrollV.Gui.Parent = obj.Frame
			scrollH.Gui.Parent = obj.Frame

			obj:UpdateView()
			obj.Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				obj:UpdateView()
				obj:Refresh()
			end)

			return obj
		end

		return {new = new}
	end)()

	Lib.Checkbox = (function()
		local funcs = {}

		local function initGui(self, frame)
			local checkbox = frame or create({
				{1,"ImageButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface0,BackgroundTransparency=0,BorderSizePixel=0,Name="Checkbox",Position=UDim2.new(0,4,0.5,-9),Size=UDim2.new(0,18,0,18),}},
				{2,"UICorner",{CornerRadius=UDim.new(0,6),Parent={1},}},
				{3,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Image="rbxassetid://6401617475",ImageColor3=UI.Colors.White,ImageTransparency=1,Name="checkmark2",Parent={1},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,11,0,11),Visible=true,ZIndex=2,}},
				{4,"Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=UI.Colors.TextMuted,BorderSizePixel=0,Name="middle",Parent={1},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,8,0,2),Visible=false,ZIndex=2,}},
				{5,"UICorner",{CornerRadius=UDim.new(1,0),Parent={4},}},
			})

			local stroke = UI.CushionStroke(checkbox, UI.Colors.BezelMid, 0.35, 2)

			self.Gui = checkbox
			self.GuiElems = {
				Outline = checkbox,
				Filler = checkbox,
				Stroke = stroke,
				Checkmark2 = checkbox:FindFirstChild("checkmark2"),
				Middle = checkbox:FindFirstChild("middle"),
			}

			checkbox.MouseEnter:Connect(function()
				if self.Disabled then return end
				if self.Toggled then
					UI.Tween(checkbox, { BackgroundColor3 = UI.Colors.AccentHover }, UI.TI_FAST)
				else
					UI.Tween(stroke, { Color = UI.Colors.AccentStroke, Transparency = 0.25 }, UI.TI_FAST)
				end
			end)

			checkbox.MouseLeave:Connect(function()
				if self.Disabled then return end
				self:Paint(true)
			end)

			checkbox.MouseButton1Up:Connect(function()
				if Lib.CheckMouseInGui(checkbox) then
					if not self.Disabled then
						self:SetState(not self.Toggled, true)
					else
						self:Paint(false)
					end
					self.OnInput:Fire()
				end
			end)

			self:Paint(false)
		end

		funcs.Paint = function(self, anim)
			local elems = self.GuiElems
			local box = self.Gui
			local stroke = elems.Stroke
			local check = elems.Checkmark2
			local mid = elems.Middle

			local targetBg, targetStrokeCol, targetStrokeTrans, checkTrans, showMid
			if self.Disabled then
				targetBg = self.Toggled and UI.Colors.Surface3 or UI.Colors.Surface0
				targetStrokeCol = UI.Colors.Divider
				targetStrokeTrans = 0.55
				checkTrans = self.Toggled and 0.45 or 1
				showMid = (self.Toggled == nil)
			elseif self.Toggled then
				targetBg = UI.Colors.Accent
				targetStrokeCol = UI.Colors.Accent
				targetStrokeTrans = 0.15
				checkTrans = 0
				showMid = false
			else
				targetBg = UI.Colors.Surface0
				targetStrokeCol = UI.Colors.BezelMid
				targetStrokeTrans = 0.35
				checkTrans = 1
				showMid = (self.Toggled == nil)
			end

			if mid then mid.Visible = showMid end
			if anim then
				UI.Tween(box, { BackgroundColor3 = targetBg }, UI.TI_FAST)
				if stroke then UI.Tween(stroke, { Color = targetStrokeCol, Transparency = targetStrokeTrans }, UI.TI_FAST) end
				if check then
					check.Visible = true
					UI.Tween(check, { ImageTransparency = checkTrans }, UI.TI_FAST)
				end
			else
				box.BackgroundColor3 = targetBg
				if stroke then stroke.Color = targetStrokeCol stroke.Transparency = targetStrokeTrans end
				if check then
					check.Visible = (checkTrans < 1)
					check.ImageTransparency = checkTrans
				end
			end
		end

		funcs.SetState = function(self, val, anim)
			self.Toggled = val
			self:Paint(anim)
		end

		local mt = {__index = funcs}

		local function new(style)
			local obj = setmetatable({
				Toggled = false,
				Disabled = false,
				OnInput = Lib.Signal.new(),
				Style = style or 0,
				Colors = {
					Background = UI.Colors.Surface0,
					Primary = UI.Colors.Accent,
					Secondary = UI.Colors.BezelMid,
					Disabled = UI.Colors.Surface3,
					DisabledBackground = UI.Colors.Surface0,
					DisabledCheck = UI.Colors.TextDim
				}
			}, mt)
			initGui(obj)
			return obj
		end

		local function fromFrame(frame)
			local obj = setmetatable({
				Toggled = false,
				Disabled = false,
				OnInput = Lib.Signal.new(),
				Style = 0,
				Colors = {
					Background = UI.Colors.Surface0,
					Primary = UI.Colors.Accent,
					Secondary = UI.Colors.BezelMid,
					Disabled = UI.Colors.Surface3,
					DisabledBackground = UI.Colors.Surface0,
				}
			}, mt)
			initGui(obj, frame)
			return obj
		end

		return {new = new, fromFrame = fromFrame}
	end)()

	Lib.BrickColorPicker = (function()
		local funcs = {}
		local paletteCount = 0
		local mouse = service.Players.LocalPlayer:GetMouse()
		local hexStartX = 4
		local hexSizeX = 27
		local hexTriangleStart = 1
		local hexTriangleSize = 8

		local bottomColors = {
			Color3.fromRGB(17,17,17),
			Color3.fromRGB(99,95,98),
			Color3.fromRGB(163,162,165),
			Color3.fromRGB(205,205,205),
			Color3.fromRGB(223,223,222),
			Color3.fromRGB(237,234,234),
			Color3.fromRGB(27,42,53),
			Color3.fromRGB(91,93,105),
			Color3.fromRGB(159,161,172),
			Color3.fromRGB(202,203,209),
			Color3.fromRGB(231,231,236),
			Color3.fromRGB(248,248,248)
		}

		local function isMouseInHexagon(hex, touchPos)
			local relativeX = touchPos.X - hex.AbsolutePosition.X
			local relativeY = touchPos.Y - hex.AbsolutePosition.Y
			if relativeX >= hexStartX and relativeX < hexStartX + hexSizeX then
				relativeX = relativeX - 4
				local relativeWidth = (13 - math.min(relativeX, 26 - relativeX)) / 13
				if relativeY >= hexTriangleStart + hexTriangleSize * relativeWidth and relativeY < hex.AbsoluteSize.Y - hexTriangleStart - hexTriangleSize * relativeWidth then
					return true
				end
			end
			return false
		end

		local function hexInput(self, hex, color)
			hex.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if isMouseInHexagon(hex, input.Position) then
						self.OnSelect:Fire(color)
						self:Close()
					end
				end
			end)

			hex.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					if isMouseInHexagon(hex, input.Position) then
						self.OnPreview:Fire(color)
					end
				end
			end)
		end

		local function createGui(self)
			local gui = create({
				{1,"ScreenGui",{Name="BrickColor",}},
				{2,"Frame",{Active=true,BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,Parent={1},Position=UDim2.new(0.4,0,0.4,0),Size=UDim2.new(0,337,0,384),}},
				{3,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface3,BorderSizePixel=0,FontFace=UI.F_BOLD,Name="MoreColors",Parent={2},Position=UDim2.new(0,8,1,-34),Size=UDim2.new(1,-16,0,26),Text="More Colors",TextColor3=UI.Colors.Text,TextSize=12,}},
				{4,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Image="rbxassetid://1281023007",ImageColor3=Color3.new(0.33333334326744,0.33333334326744,0.49803924560547),Name="Hex",Parent={2},Size=UDim2.new(0,35,0,35),Visible=false,}},
			})
			local colorFrame = gui.Frame
			UI.Corner(colorFrame, 10)
			UI.AttachBezel(colorFrame, 10, 2.5, 25)
			UI.Corner(colorFrame.MoreColors, 7)
			UI.BindSurface(colorFrame.MoreColors, UI.Colors.Surface3, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)
			local hex = colorFrame.Hex

			for row = 1,13 do
				local columns = math.min(row,14-row)+6
				for column = 1,columns do
					local nextColor = BrickColor.palette(paletteCount).Color
					local newHex = hex:Clone()
					newHex.Position = UDim2.new(0, (column-1)*25-(columns-7)*13+3*26 + 1, 0, (row-1)*23 + 4)
					newHex.ImageColor3 = nextColor
					newHex.Visible = true
					hexInput(self,newHex,nextColor)
					newHex.Parent = colorFrame
					paletteCount = paletteCount + 1
				end
			end

			for column = 1,12 do
				local nextColor = bottomColors[column]
				local newHex = hex:Clone()
				newHex.Position = UDim2.new(0, (column-1)*25-(12-7)*13+3*26 + 3, 0, 308)
				newHex.ImageColor3 = nextColor
				newHex.Visible = true
				hexInput(self,newHex,nextColor)
				newHex.Parent = colorFrame
				paletteCount = paletteCount + 1
			end

			colorFrame.MoreColors.MouseButton1Click:Connect(function()
				self.OnMoreColors:Fire()
				self:Close()
			end)

			self.Gui = gui
		end

		funcs.SetMoreColorsVisible = function(self,vis)
			local colorFrame = self.Gui.Frame
			colorFrame.Size = UDim2.new(0,337,0,380 - (not vis and 33 or 0))
			colorFrame.MoreColors.Visible = vis
		end

		funcs.Show = function(self,x,y,prevColor)
			self.PrevColor = prevColor or self.PrevColor

			local reverseY = false

			local x,y = x or mouse.X, y or mouse.Y
			local maxX,maxY = mouse.ViewSizeX,mouse.ViewSizeY
			Lib.ShowGui(self.Gui)
			local sizeX,sizeY = self.Gui.Frame.AbsoluteSize.X,self.Gui.Frame.AbsoluteSize.Y

			if x + sizeX > maxX then x = self.ReverseX and x - sizeX or maxX - sizeX end
			if y + sizeY > maxY then reverseY = true end

			local closable = false
			if self.CloseEvent then self.CloseEvent:Disconnect() end

			self.CloseEvent = service.UserInputService.InputBegan:Connect(function(input)
				if not closable or (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) then
					return
				end

				if not Lib.CheckMouseInGui(self.Gui.Frame) then
					self.CloseEvent:Disconnect()
					self:Close()
				end
			end)


			if reverseY then
				local newY = y - sizeY - (self.ReverseYOffset or 0)
				y = newY >= 0 and newY or 0
			end

			self.Gui.Frame.Position = UDim2.new(0,x,0,y)

			Lib.FastWait()
			closable = true
		end

		funcs.Close = function(self)
			self.Gui.Parent = nil
			self.OnCancel:Fire()
		end

		local mt = {__index = funcs}

		local function new()
			local obj = setmetatable({
				OnPreview = Lib.Signal.new(),
				OnSelect = Lib.Signal.new(),
				OnCancel = Lib.Signal.new(),
				OnMoreColors = Lib.Signal.new(),
				PrevColor = Color3.new(0,0,0)
			}, mt)
			createGui(obj)
			return obj
		end

		return {new = new}
	end)()

	Lib.ColorPicker = (function() -- TODO: Convert to newer class model
		local funcs = {}

		local function new()
			local newMt = setmetatable({},{})

			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="BasicColors",Parent={1},Position=UDim2.new(0,5,0,5),Size=UDim2.new(0,180,0,200),}},
				{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={2},Position=UDim2.new(0,0,0,-5),Size=UDim2.new(1,0,0,26),Text="Basic Colors",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{4,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Blue",Parent={1},Position=UDim2.new(1,-63,0,255),Size=UDim2.new(0,52,0,16),}},
				{5,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={4},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{6,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={5},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={6},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{8,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={7},Size=UDim2.new(0,16,0,8),}},
				{9,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{10,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{11,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{12,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={6},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{13,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={12},Size=UDim2.new(0,16,0,8),}},
				{14,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{15,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{16,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{17,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={4},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Blue:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{18,"Frame",{BackgroundColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,ClipsDescendants=true,Name="ColorSpaceFrame",Parent={1},Position=UDim2.new(1,-261,0,4),Size=UDim2.new(0,222,0,202),}},
				{19,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),BorderSizePixel=0,Image="rbxassetid://1072518406",Name="ColorSpace",Parent={18},Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,220,0,200),}},
				{20,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Scope",Parent={19},Position=UDim2.new(0,210,0,190),Size=UDim2.new(0,20,0,20),}},
				{21,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Name="Line",Parent={20},Position=UDim2.new(0,9,0,0),Size=UDim2.new(0,2,0,20),}},
				{22,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Name="Line",Parent={20},Position=UDim2.new(0,0,0,9),Size=UDim2.new(0,20,0,2),}},
				{23,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="CustomColors",Parent={1},Position=UDim2.new(0,5,0,210),Size=UDim2.new(0,180,0,90),}},
				{24,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={23},Size=UDim2.new(1,0,0,20),Text="Custom Colors (RC = Set)",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{25,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Green",Parent={1},Position=UDim2.new(1,-63,0,233),Size=UDim2.new(0,52,0,16),}},
				{26,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={25},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{27,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={26},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{28,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={27},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{29,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={28},Size=UDim2.new(0,16,0,8),}},
				{30,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{31,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{32,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{33,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={27},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{34,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={33},Size=UDim2.new(0,16,0,8),}},
				{35,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{36,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{37,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{38,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={25},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Green:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{39,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Hue",Parent={1},Position=UDim2.new(1,-180,0,211),Size=UDim2.new(0,52,0,16),}},
				{40,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={39},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{41,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={40},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{42,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={41},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{43,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={42},Size=UDim2.new(0,16,0,8),}},
				{44,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{45,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{46,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{47,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={41},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{48,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={47},Size=UDim2.new(0,16,0,8),}},
				{49,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{50,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{51,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{52,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={39},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Hue:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{53,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Name="Preview",Parent={1},Position=UDim2.new(1,-260,0,211),Size=UDim2.new(0,35,1,-245),}},
				{54,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Red",Parent={1},Position=UDim2.new(1,-63,0,211),Size=UDim2.new(0,52,0,16),}},
				{55,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={54},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{56,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={55},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{57,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={56},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{58,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={57},Size=UDim2.new(0,16,0,8),}},
				{59,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{60,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{61,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{62,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={56},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{63,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={62},Size=UDim2.new(0,16,0,8),}},
				{64,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{65,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{66,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{67,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={54},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Red:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{68,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Sat",Parent={1},Position=UDim2.new(1,-180,0,233),Size=UDim2.new(0,52,0,16),}},
				{69,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={68},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{70,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={69},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{71,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={70},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{72,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={71},Size=UDim2.new(0,16,0,8),}},
				{73,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{74,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{75,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{76,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={70},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{77,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={76},Size=UDim2.new(0,16,0,8),}},
				{78,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{79,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{80,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{81,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={68},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Sat:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{82,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Val",Parent={1},Position=UDim2.new(1,-180,0,255),Size=UDim2.new(0,52,0,16),}},
				{83,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={82},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="255",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{84,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={83},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{85,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={84},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{86,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={85},Size=UDim2.new(0,16,0,8),}},
				{87,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{88,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{89,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{90,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={84},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{91,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={90},Size=UDim2.new(0,16,0,8),}},
				{92,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{93,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{94,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{95,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={82},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Val:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{96,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Cancel",Parent={1},Position=UDim2.new(1,-105,1,-28),Size=UDim2.new(0,100,0,25),Text="Cancel",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{97,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Ok",Parent={1},Position=UDim2.new(1,-210,1,-28),Size=UDim2.new(0,100,0,25),Text="OK",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{98,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Image="rbxassetid://1072518502",Name="ColorStrip",Parent={1},Position=UDim2.new(1,-30,0,5),Size=UDim2.new(0,13,0,200),}},
				{99,"Frame",{BackgroundColor3=Color3.new(0.3137255012989,0.3137255012989,0.3137255012989),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={1},Position=UDim2.new(1,-16,0,1),Size=UDim2.new(0,5,0,208),}},
				{100,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={99},Position=UDim2.new(0,-2,0,-4),Size=UDim2.new(0,8,0,16),}},
				{101,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,2,0,8),Size=UDim2.new(0,1,0,1),}},
				{102,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,3,0,7),Size=UDim2.new(0,1,0,3),}},
				{103,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,4,0,6),Size=UDim2.new(0,1,0,5),}},
				{104,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,5,0,5),Size=UDim2.new(0,1,0,7),}},
				{105,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,6,0,4),Size=UDim2.new(0,1,0,9),}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window.Alignable = false
			window:SetTitle("Color Picker")
			window:Resize(456, 356)
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			UI.Corner(window.GuiElems.Content.Ok, 7)
			window.GuiElems.Content.Ok.BorderSizePixel = 0
			window.GuiElems.Content.Ok.BackgroundColor3 = UI.Colors.Accent
			window.GuiElems.Content.Ok.FontFace = UI.F_BOLD
			window.GuiElems.Content.Ok.TextColor3 = UI.Colors.TextBright
			window.GuiElems.Content.Ok.TextSize = 12
			UI.Corner(window.GuiElems.Content.Cancel, 7)
			window.GuiElems.Content.Cancel.BorderSizePixel = 0
			window.GuiElems.Content.Cancel.BackgroundColor3 = UI.Colors.Surface3
			window.GuiElems.Content.Cancel.FontFace = UI.F_BOLD
			window.GuiElems.Content.Cancel.TextColor3 = UI.Colors.Text
			window.GuiElems.Content.Cancel.TextSize = 12
			newMt.Window = window
			newMt.Gui = window.Gui
			local pickerGui = window.Gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local colorSpace = pickerFrame.ColorSpaceFrame.ColorSpace
			local colorStrip = pickerFrame.ColorStrip
			local previewFrame = pickerFrame.Preview
			local basicColorsFrame = pickerFrame.BasicColors
			local customColorsFrame = pickerFrame.CustomColors
			local okButton = pickerFrame.Ok
			local cancelButton = pickerFrame.Cancel
			local closeButton = pickerTopBar.Close

			local colorScope = colorSpace.Scope
			local colorArrow = pickerFrame.ArrowFrame.Arrow

			local hueInput = pickerFrame.Hue.Input
			local satInput = pickerFrame.Sat.Input
			local valInput = pickerFrame.Val.Input

			local redInput = pickerFrame.Red.Input
			local greenInput = pickerFrame.Green.Input
			local blueInput = pickerFrame.Blue.Input

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			local hue,sat,val = 0,0,1
			local red,green,blue = 1,1,1
			local chosenColor = Color3.new(0,0,0)

			local basicColors = {Color3.new(0,0,0),Color3.new(0.66666668653488,0,0),Color3.new(0,0.33333334326744,0),Color3.new(0.66666668653488,0.33333334326744,0),Color3.new(0,0.66666668653488,0),Color3.new(0.66666668653488,0.66666668653488,0),Color3.new(0,1,0),Color3.new(0.66666668653488,1,0),Color3.new(0,0,0.49803924560547),Color3.new(0.66666668653488,0,0.49803924560547),Color3.new(0,0.33333334326744,0.49803924560547),Color3.new(0.66666668653488,0.33333334326744,0.49803924560547),Color3.new(0,0.66666668653488,0.49803924560547),Color3.new(0.66666668653488,0.66666668653488,0.49803924560547),Color3.new(0,1,0.49803924560547),Color3.new(0.66666668653488,1,0.49803924560547),Color3.new(0,0,1),Color3.new(0.66666668653488,0,1),Color3.new(0,0.33333334326744,1),Color3.new(0.66666668653488,0.33333334326744,1),Color3.new(0,0.66666668653488,1),Color3.new(0.66666668653488,0.66666668653488,1),Color3.new(0,1,1),Color3.new(0.66666668653488,1,1),Color3.new(0.33333334326744,0,0),Color3.new(1,0,0),Color3.new(0.33333334326744,0.33333334326744,0),Color3.new(1,0.33333334326744,0),Color3.new(0.33333334326744,0.66666668653488,0),Color3.new(1,0.66666668653488,0),Color3.new(0.33333334326744,1,0),Color3.new(1,1,0),Color3.new(0.33333334326744,0,0.49803924560547),Color3.new(1,0,0.49803924560547),Color3.new(0.33333334326744,0.33333334326744,0.49803924560547),Color3.new(1,0.33333334326744,0.49803924560547),Color3.new(0.33333334326744,0.66666668653488,0.49803924560547),Color3.new(1,0.66666668653488,0.49803924560547),Color3.new(0.33333334326744,1,0.49803924560547),Color3.new(1,1,0.49803924560547),Color3.new(0.33333334326744,0,1),Color3.new(1,0,1),Color3.new(0.33333334326744,0.33333334326744,1),Color3.new(1,0.33333334326744,1),Color3.new(0.33333334326744,0.66666668653488,1),Color3.new(1,0.66666668653488,1),Color3.new(0.33333334326744,1,1),Color3.new(1,1,1)}
			local customColors = {}

			local function updateColor(noupdate)
				local relativeX, relativeY, relativeStripY = 219 - hue * 219, 199 - sat * 199, 199 - val * 199
				local hsvColor = Color3.fromHSV(hue, sat, val)

				if noupdate == 2 or not noupdate then
					hueInput.Text = tostring(math.ceil(359 * hue))
					satInput.Text = tostring(math.ceil(255 * sat))
					valInput.Text = tostring(math.floor(255 * val))
				end
				if noupdate == 1 or not noupdate then
					redInput.Text = tostring(math.floor(255 * red))
					greenInput.Text = tostring(math.floor(255 * green))
					blueInput.Text = tostring(math.floor(255 * blue))
				end

				chosenColor = Color3.new(red, green, blue)
				colorScope.Position = UDim2.new(0, (relativeX - 9), 0, (relativeY - 9))
				colorStrip.ImageColor3 = Color3.fromHSV(hue, sat, 1)
				colorArrow.Position = UDim2.new(0, -2, 0, (relativeStripY - 4))
				previewFrame.BackgroundColor3 = chosenColor

				newMt.Color = chosenColor
				newMt.OnPreview:Fire(chosenColor)
			end

			local function handleInputBegan(input, updateFunc)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					while user:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
						updateFunc()task.wait()
					end
				end
			end

			local function colorSpaceInput()
				local relativeX = mouse.X - colorSpace.AbsolutePosition.X
				local relativeY = mouse.Y - colorSpace.AbsolutePosition.Y

				if relativeX < 0 then relativeX = 0 elseif relativeX > 219 then relativeX = 219 end
				if relativeY < 0 then relativeY = 0 elseif relativeY > 199 then relativeY = 199 end

				hue = (219 - relativeX) / 219
				sat = (199 - relativeY) / 199

				local hsvColor = Color3.fromHSV(hue, sat, val)
				red, green, blue = hsvColor.R, hsvColor.G, hsvColor.B
				updateColor()
			end

			local function colorStripInput()
				local relativeY = mouse.Y - colorStrip.AbsolutePosition.Y

				if relativeY < 0 then relativeY = 0 elseif relativeY > 199 then relativeY = 199 end	

				val = (199 - relativeY) / 199

				local hsvColor = Color3.fromHSV(hue, sat, val)
				red, green, blue = hsvColor.R, hsvColor.G, hsvColor.B
				updateColor()
			end

			colorSpace.InputBegan:Connect(function(input) handleInputBegan(input, colorSpaceInput) end)
			colorStrip.InputBegan:Connect(function(input) handleInputBegan(input, colorStripInput) end)

			local function hookButtons(frame, func)
				frame.ArrowFrame.Up.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent, runEvent
						local startTime = tick()
						local pressing = true
						local startNum = tonumber(frame.Text)

						if not startNum then return end

						releaseEvent = user.InputEnded:Connect(function(endInput)
							if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								pressing = false
							end
						end)

						startNum = startNum + 1
						func(startNum)
						while pressing do
							if tick() - startTime > 0.3 then
								startNum = startNum + 1
								func(startNum)
								startTime = tick()
							end
							task.wait(0.1)
						end
					end
				end)

				frame.ArrowFrame.Down.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent, runEvent
						local startTime = tick()
						local pressing = true
						local startNum = tonumber(frame.Text)

						if not startNum then return end

						releaseEvent = user.InputEnded:Connect(function(endInput)
							if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								pressing = false
							end
						end)

						startNum = startNum - 1
						func(startNum)
						while pressing do
							if tick() - startTime > 0.3 then
								startNum = startNum - 1
								func(startNum)
								startTime = tick()
							end
							task.wait(0.1)
						end
					end
				end)
			end

			--[[local function UpdateBox(TextBox, Value, IsHSV, ...)
				local number = tonumber(TextBox.Text)
				if number then
					number = math.clamp(math.floor(number), 0, Value) / Value
					local HSV = Color3.fromHSV(func(number))
					red, green, blue = HSV.R, HSV.G, HSV.B
					
					TextBox.Text = tostring(number):sub(4)
					updateColor(IsHSV)
				end
			end]]

			local function updateHue(str)
				local num = tonumber(str)
				if num then
					hue = math.clamp(math.floor(num),0,359)/359
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b

					hueInput.Text = tostring(hue*359)
					updateColor(1)
				end
			end
			hueInput.FocusLost:Connect(function() updateHue(hueInput.Text) end) hookButtons(hueInput, hueInput)

			local function updateSat(str)
				local num = tonumber(str)
				if num then
					sat = math.clamp(math.floor(num),0,255)/255
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
					satInput.Text = tostring(sat*255)
					updateColor(1)
				end
			end
			satInput.FocusLost:Connect(function() updateSat(satInput.Text) end) hookButtons(satInput,updateSat)

			local function updateVal(str)
				local num = tonumber(str)
				if num then
					val = math.clamp(math.floor(num),0,255)/255
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
					valInput.Text = tostring(val*255)
					updateColor(1)
				end
			end
			valInput.FocusLost:Connect(function() updateVal(valInput.Text) end) hookButtons(valInput,updateVal)

			local function updateRed(str)
				local num = tonumber(str)
				if num then
					red = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					redInput.Text = tostring(red*255)
					updateColor(2)
				end
			end
			redInput.FocusLost:Connect(function() updateRed(redInput.Text) end) hookButtons(redInput,updateRed)

			local function updateGreen(str)
				local num = tonumber(str)
				if num then
					green = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					greenInput.Text = tostring(green*255)
					updateColor(2)
				end
			end
			greenInput.FocusLost:Connect(function() updateGreen(greenInput.Text) end) hookButtons(greenInput,updateGreen)

			local function updateBlue(str)
				local num = tonumber(str)
				if num then
					blue = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					blueInput.Text = tostring(blue*255)
					updateColor(2)
				end
			end
			blueInput.FocusLost:Connect(function() updateBlue(blueInput.Text) end) hookButtons(blueInput,updateBlue)

			local colorChoice = Instance.new("TextButton")
			colorChoice.Name = "Choice"
			colorChoice.Size = UDim2.new(0,25,0,18)
			colorChoice.BorderColor3 = Color3.fromRGB(55,55,55)
			colorChoice.Text = ""
			colorChoice.AutoButtonColor = false

			local row = 0
			local column = 0
			for i,v in pairs(basicColors) do
				local newColor = colorChoice:Clone()
				newColor.BackgroundColor3 = v
				newColor.Position = UDim2.new(0,1 + 30*column,0,21 + 23*row)

				newColor.MouseButton1Click:Connect(function()
					red,green,blue = v.r,v.g,v.b
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					updateColor()
				end)

				newColor.Parent = basicColorsFrame
				column = column + 1
				if column == 6 then row = row + 1 column = 0 end
			end

			row = 0
			column = 0
			for i = 1,12 do
				local color = customColors[i] or Color3.new(0,0,0)
				local newColor = colorChoice:Clone()
				newColor.BackgroundColor3 = color
				newColor.Position = UDim2.new(0,1 + 30*column,0,20 + 23*row)

				newColor.MouseButton1Click:Connect(function()
					local curColor = customColors[i] or Color3.new(0,0,0)
					red,green,blue = curColor.r,curColor.g,curColor.b
					hue,sat,val = Color3.toHSV(curColor)
					updateColor()
				end)

				newColor.MouseButton2Click:Connect(function()
					customColors[i] = chosenColor
					newColor.BackgroundColor3 = chosenColor
				end)

				newColor.Parent = customColorsFrame
				column = column + 1
				if column == 6 then row = row + 1 column = 0 end
			end

			okButton.MouseButton1Click:Connect(function() newMt.OnSelect:Fire(chosenColor) window:Close() end)
			okButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then okButton.BackgroundTransparency = 0.4 end end)
			okButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then okButton.BackgroundTransparency = 0 end end)


			cancelButton.MouseButton1Click:Connect(function() newMt.OnCancel:Fire() window:Close() end)
			cancelButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then cancelButton.BackgroundTransparency = 0.4 end end)
			cancelButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then cancelButton.BackgroundTransparency = 0 end end)

			updateColor()

			newMt.SetColor = function(self,color)
				red,green,blue = color.r,color.g,color.b
				hue,sat,val = Color3.toHSV(color)
				updateColor()
			end

			newMt.Show = function(self)
				self.Window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.NumberSequenceEditor = (function()
		local function new() -- TODO: Convert to newer class model
			local newMt = setmetatable({},{})
			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Time",Parent={1},Position=UDim2.new(0,40,0,210),Size=UDim2.new(0,60,0,20),}},
				{3,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),ClipsDescendants=true,Font=3,Name="Input",Parent={2},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{4,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={2},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Time",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{5,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Close",Parent={1},Position=UDim2.new(1,-90,0,210),Size=UDim2.new(0,80,0,20),Text="Close",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{6,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Reset",Parent={1},Position=UDim2.new(1,-180,0,210),Size=UDim2.new(0,80,0,20),Text="Reset",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Delete",Parent={1},Position=UDim2.new(0,380,0,210),Size=UDim2.new(0,80,0,20),Text="Delete",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{8,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Name="NumberLineOutlines",Parent={1},Position=UDim2.new(0,10,0,20),Size=UDim2.new(1,-20,0,170),}},
				{9,"Frame",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Name="NumberLine",Parent={1},Position=UDim2.new(0,10,0,20),Size=UDim2.new(1,-20,0,170),}},
				{10,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Value",Parent={1},Position=UDim2.new(0,170,0,210),Size=UDim2.new(0,60,0,20),}},
				{11,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={10},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Value",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{12,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),ClipsDescendants=true,Font=3,Name="Input",Parent={10},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{13,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Envelope",Parent={1},Position=UDim2.new(0,300,0,210),Size=UDim2.new(0,60,0,20),}},
				{14,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),ClipsDescendants=true,Font=3,Name="Input",Parent={13},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{15,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={13},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Envelope",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window:Resize(680, 286)
			window:SetTitle("NumberSequence Editor")
			newMt.Window = window
			newMt.Gui = window.Gui
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			local gui = window.Gui
			local pickerGui = gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local numberLine = pickerFrame.NumberLine
			local numberLineOutlines = pickerFrame.NumberLineOutlines
			local timeBox = pickerFrame.Time.Input
			local valueBox = pickerFrame.Value.Input
			local envelopeBox = pickerFrame.Envelope.Input
			local deleteButton = pickerFrame.Delete
			local resetButton = pickerFrame.Reset
			local closeButton = pickerFrame.Close
			local topClose = pickerTopBar.Close

			local points = {{1,0,3},{8,0.05,1},{5,0.6,2},{4,0.7,4},{6,1,4}}
			local lines = {}
			local eLines = {}
			local beginPoint = points[1]
			local endPoint = points[#points]
			local currentlySelected = nil
			local currentPoint = nil
			local resetSequence = nil

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			for i = 2,10 do
				local newLine = Instance.new("Frame")
				newLine.BackgroundTransparency = 0.5
				newLine.BackgroundColor3 = Color3.new(96/255,96/255,96/255)
				newLine.BorderSizePixel = 0
				newLine.Size = UDim2.new(0,1,1,0)
				newLine.Position = UDim2.new((i-1)/(11-1),0,0,0)
				newLine.Parent = numberLineOutlines
			end

			for i = 2,4 do
				local newLine = Instance.new("Frame")
				newLine.BackgroundTransparency = 0.5
				newLine.BackgroundColor3 = Color3.new(96/255,96/255,96/255)
				newLine.BorderSizePixel = 0
				newLine.Size = UDim2.new(1,0,0,1)
				newLine.Position = UDim2.new(0,0,(i-1)/(5-1),0)
				newLine.Parent = numberLineOutlines
			end

			local lineTemp = Instance.new("Frame")
			lineTemp.BackgroundColor3 = Color3.new(0,0,0)
			lineTemp.BorderSizePixel = 0
			lineTemp.Size = UDim2.new(0,1,0,1)

			local sequenceLine = Instance.new("Frame")
			sequenceLine.BackgroundColor3 = Color3.new(0,0,0)
			sequenceLine.BorderSizePixel = 0
			sequenceLine.Size = UDim2.new(0,1,0,0)

			for i = 1,numberLine.AbsoluteSize.X do
				local line = sequenceLine:Clone()
				eLines[i] = line
				line.Name = "E"..tostring(i)
				line.BackgroundTransparency = 0.5
				line.BackgroundColor3 = Color3.new(199/255,44/255,28/255)
				line.Position = UDim2.new(0,i-1,0,0)
				line.Parent = numberLine
			end

			for i = 1,numberLine.AbsoluteSize.X do
				local line = sequenceLine:Clone()
				lines[i] = line
				line.Name = tostring(i)
				line.Position = UDim2.new(0,i-1,0,0)
				line.Parent = numberLine
			end

			local envelopeDrag = Instance.new("Frame")
			envelopeDrag.BackgroundTransparency = 1
			envelopeDrag.BackgroundColor3 = Color3.new(0,0,0)
			envelopeDrag.BorderSizePixel = 0
			envelopeDrag.Size = UDim2.new(0,7,0,20)
			envelopeDrag.Visible = false
			envelopeDrag.ZIndex = 2
			local envelopeDragLine = Instance.new("Frame",envelopeDrag)
			envelopeDragLine.Name = "Line"
			envelopeDragLine.BackgroundColor3 = Color3.new(0,0,0)
			envelopeDragLine.BorderSizePixel = 0
			envelopeDragLine.Position = UDim2.new(0,3,0,0)
			envelopeDragLine.Size = UDim2.new(0,1,0,20)
			envelopeDragLine.ZIndex = 2

			local envelopeDragTop,envelopeDragBottom = envelopeDrag:Clone(),envelopeDrag:Clone()
			envelopeDragTop.Parent = numberLine
			envelopeDragBottom.Parent = numberLine

			local function buildSequence()
				local newPoints = {}
				for i,v in pairs(points) do
					table.insert(newPoints,NumberSequenceKeypoint.new(v[2],v[1],v[3]))
				end
				newMt.Sequence = NumberSequence.new(newPoints)
				newMt.OnSelect:Fire(newMt.Sequence)
			end

			local function round(num,places)
				local multi = 10^places
				return math.floor(num*multi + 0.5)/multi
			end

			local function updateInputs(point)
				if point then
					currentPoint = point
					local rawT,rawV,rawE = point[2],point[1],point[3]
					timeBox.Text = round(rawT,(rawT < 0.01 and 5) or (rawT < 0.1 and 4) or 3)
					valueBox.Text = round(rawV,(rawV < 0.01 and 5) or (rawV < 0.1 and 4) or (rawV < 1 and 3) or 2)
					envelopeBox.Text = round(rawE,(rawE < 0.01 and 5) or (rawE < 0.1 and 4) or (rawV < 1 and 3) or 2)

					local envelopeDistance = numberLine.AbsoluteSize.Y*(point[3]/10)
					envelopeDragTop.Position = UDim2.new(0,point[4].Position.X.Offset-1,0,point[4].Position.Y.Offset-envelopeDistance-17)
					envelopeDragTop.Visible = true
					envelopeDragBottom.Position = UDim2.new(0,point[4].Position.X.Offset-1,0,point[4].Position.Y.Offset+envelopeDistance+2)
					envelopeDragBottom.Visible = true
				end
			end

			envelopeDragTop.InputBegan:Connect(function(input)
				if (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) or not currentPoint or Lib.CheckMouseInGui(currentPoint[4].Select) then return end

				local mouseEvent, releaseEvent
				local maxSize = numberLine.AbsoluteSize.Y
				local mouseDelta = math.abs(envelopeDragTop.AbsolutePosition.Y - mouse.Y)

				envelopeDragTop.Line.Position = UDim2.new(0, 2, 0, 0)
				envelopeDragTop.Line.Size = UDim2.new(0, 3, 0, 20)

				releaseEvent = user.InputEnded:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
					mouseEvent:Disconnect()
					releaseEvent:Disconnect()
					envelopeDragTop.Line.Position = UDim2.new(0, 3, 0, 0)
					envelopeDragTop.Line.Size = UDim2.new(0, 1, 0, 20)
				end)

				mouseEvent = user.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						local topDiff = (currentPoint[4].AbsolutePosition.Y + 2) - (mouse.Y - mouseDelta) - 19
						local newEnvelope = 10 * (math.max(topDiff, 0) / maxSize)
						local maxEnvelope = math.min(currentPoint[1], 10 - currentPoint[1])
						currentPoint[3] = math.min(newEnvelope, maxEnvelope)
						newMt:Redraw()
						buildSequence()
						updateInputs(currentPoint)
					end
				end)
			end)

			envelopeDragBottom.InputBegan:Connect(function(input)
				if (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) or not currentPoint or Lib.CheckMouseInGui(currentPoint[4].Select) then return end

				local mouseEvent, releaseEvent
				local maxSize = numberLine.AbsoluteSize.Y
				local mouseDelta = math.abs(envelopeDragBottom.AbsolutePosition.Y - mouse.Y)

				envelopeDragBottom.Line.Position = UDim2.new(0, 2, 0, 0)
				envelopeDragBottom.Line.Size = UDim2.new(0, 3, 0, 20)

				releaseEvent = user.InputEnded:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
					mouseEvent:Disconnect()
					releaseEvent:Disconnect()
					envelopeDragBottom.Line.Position = UDim2.new(0, 3, 0, 0)
					envelopeDragBottom.Line.Size = UDim2.new(0, 1, 0, 20)
				end)

				mouseEvent = user.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						local bottomDiff = (mouse.Y + (20 - mouseDelta)) - (currentPoint[4].AbsolutePosition.Y + 2) - 19
						local newEnvelope = 10 * (math.max(bottomDiff, 0) / maxSize)
						local maxEnvelope = math.min(currentPoint[1], 10 - currentPoint[1])
						currentPoint[3] = math.min(newEnvelope, maxEnvelope)
						newMt:Redraw()
						buildSequence()
						updateInputs(currentPoint)
					end
				end)
			end)

			local function placePoint(point)
				local newPoint = Instance.new("Frame")
				newPoint.Name = "Point"
				newPoint.BorderSizePixel = 0
				newPoint.Size = UDim2.new(0,5,0,5)
				newPoint.Position = UDim2.new(0,math.floor((numberLine.AbsoluteSize.X-1) * point[2])-2,0,numberLine.AbsoluteSize.Y*(10-point[1])/10-2)
				newPoint.BackgroundColor3 = Color3.new(0,0,0)

				local newSelect = Instance.new("Frame")
				newSelect.Name = "Select"
				newSelect.BackgroundTransparency = 1
				newSelect.BackgroundColor3 = Color3.new(199/255,44/255,28/255)
				newSelect.Position = UDim2.new(0,-2,0,-2)
				newSelect.Size = UDim2.new(0,9,0,9)
				newSelect.Parent = newPoint

				newPoint.Parent = numberLine


				newSelect.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						for i, v in pairs(points) do 
							v[4].Select.BackgroundTransparency = 1 
						end

						newSelect.BackgroundTransparency = 0
						updateInputs(point)
					end

					if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not currentlySelected then
						currentPoint = point
						local mouseEvent, releaseEvent
						currentlySelected = true
						newSelect.BackgroundColor3 = Color3.new(249/255, 191/255, 59/255)

						local oldEnvelope = point[3]

						releaseEvent = user.InputEnded:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then	return end

							mouseEvent:Disconnect()
							releaseEvent:Disconnect()
							currentlySelected = nil
							newSelect.BackgroundColor3 = Color3.new(199/255, 44/255, 28/255)
						end)

						mouseEvent = user.InputChanged:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								local maxX = numberLine.AbsoluteSize.X - 1
								local relativeX = (input.Position.X - numberLine.AbsolutePosition.X)
								if relativeX < 0 then relativeX = 0 end
								if relativeX > maxX then relativeX = maxX end

								local maxY = numberLine.AbsoluteSize.Y - 1
								local relativeY = (input.Position.Y - numberLine.AbsolutePosition.Y)
								if relativeY < 0 then relativeY = 0 end
								if relativeY > maxY then relativeY = maxY end

								if point ~= beginPoint and point ~= endPoint then
									point[2] = relativeX / maxX
								end

								point[1] = 10 - (relativeY / maxY) * 10
								local maxEnvelope = math.min(point[1], 10 - point[1])
								point[3] = math.min(oldEnvelope, maxEnvelope)
								newMt:Redraw()
								updateInputs(point)

								for i, v in pairs(points) do 
									v[4].Select.BackgroundTransparency = 1 
								end

								newSelect.BackgroundTransparency = 0
								buildSequence()
							end
						end)
					end
				end)

				return newPoint
			end

			local function placePoints()
				for i,v in pairs(points) do
					v[4] = placePoint(v)
				end
			end

			local function redraw(self)
				local numberLineSize = numberLine.AbsoluteSize
				table.sort(points,function(a,b) return a[2] < b[2] end)
				for i,v in pairs(points) do
					v[4].Position = UDim2.new(0,math.floor((numberLineSize.X-1) * v[2])-2,0,(numberLineSize.Y-1)*(10-v[1])/10-2)
				end
				lines[1].Size = UDim2.new(0,1,0,0)
				for i = 1,#points-1 do
					local fromPoint = points[i]
					local toPoint = points[i+1]
					local deltaY = toPoint[4].Position.Y.Offset-fromPoint[4].Position.Y.Offset
					local deltaX = toPoint[4].Position.X.Offset-fromPoint[4].Position.X.Offset
					local slope = deltaY/deltaX

					local fromEnvelope = fromPoint[3]
					local nextEnvelope = toPoint[3]

					local currentRise = math.abs(slope)
					local totalRise = 0
					local maxRise = math.abs(toPoint[4].Position.Y.Offset-fromPoint[4].Position.Y.Offset)

					for lineCount = math.min(fromPoint[4].Position.X.Offset+1,toPoint[4].Position.X.Offset),toPoint[4].Position.X.Offset do
						if deltaX == 0 and deltaY == 0 then return end
						local riseNow = math.floor(currentRise)
						local line = lines[lineCount+3]
						if line then
							if totalRise+riseNow > maxRise then riseNow = maxRise-totalRise end
							if math.sign(slope) == -1 then
								line.Position = UDim2.new(0,lineCount+2,0,fromPoint[4].Position.Y.Offset + -(totalRise+riseNow)+2)
							else
								line.Position = UDim2.new(0,lineCount+2,0,fromPoint[4].Position.Y.Offset + totalRise+2)
							end
							line.Size = UDim2.new(0,1,0,math.max(riseNow,1))
						end
						totalRise = totalRise + riseNow
						currentRise = currentRise - riseNow + math.abs(slope)

						local envPercent = (lineCount-fromPoint[4].Position.X.Offset)/(toPoint[4].Position.X.Offset-fromPoint[4].Position.X.Offset)
						local envLerp = fromEnvelope+(nextEnvelope-fromEnvelope)*envPercent
						local relativeSize = (envLerp/10)*numberLineSize.Y						

						local line = eLines[lineCount + 3]
						if line then
							line.Position = UDim2.new(0,lineCount+2,0,lines[lineCount+3].Position.Y.Offset-math.floor(relativeSize))
							line.Size = UDim2.new(0,1,0,math.floor(relativeSize*2))
						end
					end
				end
			end
			newMt.Redraw = redraw



			local function loadSequence(self,seq)
				resetSequence = seq
				for i,v in pairs(points) do if v[4] then v[4]:Destroy() end end
				points = {}
				for i,v in pairs(seq.Keypoints) do
					local maxEnvelope = math.min(v.Value,10-v.Value)
					local newPoint = {v.Value,v.Time,math.min(v.Envelope,maxEnvelope)}
					newPoint[4] = placePoint(newPoint)
					table.insert(points,newPoint)
				end
				beginPoint = points[1]
				endPoint = points[#points]
				currentlySelected = nil
				redraw()
				envelopeDragTop.Visible = false
				envelopeDragBottom.Visible = false
			end
			newMt.SetSequence = loadSequence

			timeBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(timeBox.Text)
				if point and num and point ~= beginPoint and point ~= endPoint then
					num = math.clamp(num,0,1)
					point[2] = num
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			valueBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(valueBox.Text)
				if point and num then
					local oldEnvelope = point[3]
					num = math.clamp(num,0,10)
					point[1] = num
					local maxEnvelope = math.min(point[1],10-point[1])
					point[3] = math.min(oldEnvelope,maxEnvelope)
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			envelopeBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(envelopeBox.Text)
				if point and num then
					num = math.clamp(num,0,5)
					local maxEnvelope = math.min(point[1],10-point[1])
					point[3] = math.min(num,maxEnvelope)
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			local function buttonAnimations(button,inverse)
				button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 0.5 or 0.4) end end)
				button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 1 or 0) end end)
			end

			numberLine.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and #points < 20 then

					if Lib.CheckMouseInGui(envelopeDragTop) or Lib.CheckMouseInGui(envelopeDragBottom) then return end

					for i, v in pairs(points) do
						if Lib.CheckMouseInGui(v[4].Select) then
							return
						end
					end

					local maxX = numberLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - numberLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxX then relativeX = maxX end

					local maxY = numberLine.AbsoluteSize.Y - 1
					local relativeY = (input.Position.Y - numberLine.AbsolutePosition.Y)
					if relativeY < 0 then relativeY = 0 end
					if relativeY > maxY then relativeY = maxY end

					local raw = relativeX / maxX
					local newPoint = {10 - (relativeY / maxY) * 10, raw, 0}
					newPoint[4] = placePoint(newPoint)
					table.insert(points, newPoint)
					redraw()
					buildSequence()
				end
			end)

			deleteButton.MouseButton1Click:Connect(function()
				if currentPoint and currentPoint ~= beginPoint and currentPoint ~= endPoint then
					for i,v in pairs(points) do
						if v == currentPoint then
							v[4]:Destroy()
							table.remove(points,i)
							break
						end
					end
					currentlySelected = nil
					redraw()
					buildSequence()
					updateInputs(points[1])
				end
			end)

			resetButton.MouseButton1Click:Connect(function()
				if resetSequence then
					newMt:SetSequence(resetSequence)
					buildSequence()
				end
			end)

			closeButton.MouseButton1Click:Connect(function()
				window:Close()
			end)

			buttonAnimations(deleteButton)
			buttonAnimations(resetButton)
			buttonAnimations(closeButton)

			placePoints()
			redraw()

			newMt.Show = function(self)
				window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.ColorSequenceEditor = (function() -- TODO: Convert to newer class model
		local function new()
			local newMt = setmetatable({},{})
			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()
			newMt.OnPickColor = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Name="ColorLine",Parent={1},Position=UDim2.new(0,10,0,5),Size=UDim2.new(1,-20,0,70),}},
				{3,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Gradient",Parent={2},Size=UDim2.new(1,0,1,0),}},
				{4,"UIGradient",{Parent={3},}},
				{5,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Arrows",Parent={1},Position=UDim2.new(0,1,0,73),Size=UDim2.new(1,-2,0,16),}},
				{6,"Frame",{BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.5,BorderSizePixel=0,Name="Cursor",Parent={1},Position=UDim2.new(0,10,0,0),Size=UDim2.new(0,1,0,80),}},
				{7,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Time",Parent={1},Position=UDim2.new(0,40,0,95),Size=UDim2.new(0,100,0,20),}},
				{8,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),ClipsDescendants=true,Font=3,Name="Input",Parent={7},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,98,0,20),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{9,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={7},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Time",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{10,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Name="ColorBox",Parent={1},Position=UDim2.new(0,220,0,95),Size=UDim2.new(0,20,0,20),}},
				{11,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={10},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Color",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{12,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,Font=3,Name="Close",Parent={1},Position=UDim2.new(1,-90,0,95),Size=UDim2.new(0,80,0,20),Text="Close",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{13,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,Font=3,Name="Reset",Parent={1},Position=UDim2.new(1,-180,0,95),Size=UDim2.new(0,80,0,20),Text="Reset",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{14,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,Font=3,Name="Delete",Parent={1},Position=UDim2.new(0,280,0,95),Size=UDim2.new(0,80,0,20),Text="Delete",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{15,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={1},Size=UDim2.new(0,16,0,16),Visible=false,}},
				{16,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,2),}},
				{17,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,7,0,5),Size=UDim2.new(0,3,0,2),}},
				{18,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,6,0,7),Size=UDim2.new(0,5,0,2),}},
				{19,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,5,0,9),Size=UDim2.new(0,7,0,2),}},
				{20,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,4,0,11),Size=UDim2.new(0,9,0,2),}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window:Resize(650, 168)
			window:SetTitle("ColorSequence Editor")
			newMt.Window = window
			newMt.Gui = window.Gui
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			local gui = window.Gui
			local pickerGui = gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local colorLine = pickerFrame.ColorLine
			local gradient = colorLine.Gradient.UIGradient
			local arrowFrame = pickerFrame.Arrows
			local arrow = pickerFrame.Arrow
			local cursor = pickerFrame.Cursor
			local timeBox = pickerFrame.Time.Input
			local colorBox = pickerFrame.ColorBox
			local deleteButton = pickerFrame.Delete
			local resetButton = pickerFrame.Reset
			local closeButton = pickerFrame.Close
			local topClose = pickerTopBar.Close

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			local colors = {{Color3.new(1,0,1),0},{Color3.new(0.2,0.9,0.2),0.2},{Color3.new(0.4,0.5,0.9),0.7},{Color3.new(0.6,1,1),1}}
			local resetSequence = nil

			local beginPoint = colors[1]
			local endPoint = colors[#colors]

			local currentlySelected = nil
			local currentPoint = nil

			local sequenceLine = Instance.new("Frame")
			sequenceLine.BorderSizePixel = 0
			sequenceLine.Size = UDim2.new(0,1,1,0)

			newMt.Sequence = ColorSequence.new(Color3.new(1,1,1))
			local function buildSequence(noupdate)
				local newPoints = {}
				table.sort(colors,function(a,b) return a[2] < b[2] end)
				for i,v in pairs(colors) do
					table.insert(newPoints,ColorSequenceKeypoint.new(v[2],v[1]))
				end
				newMt.Sequence = ColorSequence.new(newPoints)
				if not noupdate then newMt.OnSelect:Fire(newMt.Sequence) end
			end

			local function round(num,places)
				local multi = 10^places
				return math.floor(num*multi + 0.5)/multi
			end

			local function updateInputs(point)
				if point then
					currentPoint = point
					local raw = point[2]
					timeBox.Text = round(raw,(raw < 0.01 and 5) or (raw < 0.1 and 4) or 3)
					colorBox.BackgroundColor3 = point[1]
				end
			end

			local function placeArrow(ind,point)
				local newArrow = arrow:Clone()
				newArrow.Position = UDim2.new(0,ind-1,0,0)
				newArrow.Visible = true
				newArrow.Parent = arrowFrame

				newArrow.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						cursor.Visible = true
						cursor.Position = UDim2.new(0, 9 + newArrow.Position.X.Offset, 0, 0)
					end

					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						updateInputs(point)
						if point == beginPoint or point == endPoint or currentlySelected then return end

						local mouseEvent, releaseEvent
						currentlySelected = true

						releaseEvent = user.InputEnded:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
							mouseEvent:Disconnect()
							releaseEvent:Disconnect()
							currentlySelected = nil
							cursor.Visible = false
						end)

						mouseEvent = user.InputChanged:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								local maxSize = colorLine.AbsoluteSize.X - 1
								local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
								if relativeX < 0 then relativeX = 0 end
								if relativeX > maxSize then relativeX = maxSize end
								local raw = relativeX / maxSize
								point[2] = relativeX / maxSize
								updateInputs(point)
								cursor.Visible = true
								cursor.Position = UDim2.new(0, 9 + newArrow.Position.X.Offset, 0, 0)
								buildSequence()
								newMt:Redraw()
							end
						end)
					end
				end)

				newArrow.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						cursor.Visible = false
					end
				end)



				return newArrow
			end

			local function placeArrows()
				for i,v in pairs(colors) do
					v[3] = placeArrow(math.floor((colorLine.AbsoluteSize.X-1) * v[2]) + 1,v)
				end
			end

			local function redraw(self)
				gradient.Color = newMt.Sequence or ColorSequence.new(Color3.new(1,1,1))

				for i = 2,#colors do
					local nextColor = colors[i]
					local endPos = math.floor((colorLine.AbsoluteSize.X-1) * nextColor[2]) + 1
					nextColor[3].Position = UDim2.new(0,endPos,0,0)
				end		
			end
			newMt.Redraw = redraw

			local function loadSequence(self,seq)
				resetSequence = seq
				for i,v in pairs(colors) do if v[3] then v[3]:Destroy() end end
				colors = {}
				currentlySelected = nil
				for i,v in pairs(seq.Keypoints) do
					local newPoint = {v.Value,v.Time}
					newPoint[3] = placeArrow(v.Time,newPoint)
					table.insert(colors,newPoint)
				end
				beginPoint = colors[1]
				endPoint = colors[#colors]
				currentlySelected = nil
				updateInputs(colors[1])
				buildSequence(true)
				redraw()
			end
			newMt.SetSequence = loadSequence

			local function buttonAnimations(button,inverse)
				button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 0.5 or 0.4) end end)
				button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 1 or 0) end end)
			end

			colorLine.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and #colors < 20 then
					local maxSize = colorLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxSize then relativeX = maxSize end

					local raw = relativeX / maxSize
					local fromColor = nil
					local toColor = nil
					for i, col in pairs(colors) do
						if col[2] >= raw then
							fromColor = colors[math.max(i - 1, 1)]
							toColor = colors[i]
							break
						end
					end
					local lerpColor = fromColor[1]:lerp(toColor[1], (raw - fromColor[2]) / (toColor[2] - fromColor[2]))
					local newPoint = {lerpColor, raw}
					newPoint[3] = placeArrow(newPoint[2], newPoint)
					table.insert(colors, newPoint)
					updateInputs(newPoint)
					buildSequence()
					redraw()
				end
			end)

			colorLine.InputChanged:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local maxSize = colorLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxSize then relativeX = maxSize end
					cursor.Visible = true
					cursor.Position = UDim2.new(0, 10 + relativeX, 0, 0)
				end
			end)

			colorLine.InputEnded:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local inArrow = false
					for i, v in pairs(colors) do
						if Lib.CheckMouseInGui(v[3]) then
							inArrow = v[3]
						end
					end
					cursor.Visible = inArrow and true or false
					if inArrow then cursor.Position = UDim2.new(0, 9 + inArrow.Position.X.Offset, 0, 0) end
				end
			end)

			timeBox:GetPropertyChangedSignal("Text"):Connect(function()
				local point = currentPoint
				local num = tonumber(timeBox.Text)
				if point and num and point ~= beginPoint and point ~= endPoint then
					num = math.clamp(num,0,1)
					point[2] = num
					buildSequence()
					redraw()
				end
			end)

			colorBox.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					local editor = newMt.ColorPicker
					if not editor then
						editor = Lib.ColorPicker.new()
						editor.Window:SetTitle("ColorSequence Color Picker")

						editor.OnSelect:Connect(function(col)
							if currentPoint then
								currentPoint[1] = col
							end
							buildSequence()
							redraw()
						end)

						newMt.ColorPicker = editor
					end

					editor.Window:ShowAndFocus()
				end
			end)

			deleteButton.MouseButton1Click:Connect(function()
				if currentPoint and currentPoint ~= beginPoint and currentPoint ~= endPoint then
					for i,v in pairs(colors) do
						if v == currentPoint then
							v[3]:Destroy()
							table.remove(colors,i)
							break
						end
					end
					currentlySelected = nil
					updateInputs(colors[1])
					buildSequence()
					redraw()
				end
			end)

			resetButton.MouseButton1Click:Connect(function()
				if resetSequence then
					newMt:SetSequence(resetSequence)
				end
			end)

			closeButton.MouseButton1Click:Connect(function()
				window:Close()
			end)

			topClose.MouseButton1Click:Connect(function()
				window:Close()
			end)

			buttonAnimations(deleteButton)
			buttonAnimations(resetButton)
			buttonAnimations(closeButton)

			placeArrows()
			redraw()

			newMt.Show = function(self)
				window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.ViewportTextBox = (function()
		local textService = service.TextService

		local props = {
			OffsetX = 0,
			TextBox = PH,
			CursorPos = -1,
			Gui = PH,
			View = PH
		}
		local funcs = {}
		funcs.Update = function(self)
			local cursorPos = self.CursorPos or -1
			local text = self.TextBox.Text
			if text == "" then self.TextBox.Position = UDim2.new(0,0,0,0) return end
			if cursorPos == -1 then return end

			local cursorText = text:sub(1,cursorPos-1)
			local pos = nil
			local leftEnd = -self.TextBox.Position.X.Offset
			local rightEnd = leftEnd + self.View.AbsoluteSize.X

			local font = self.TextBox.Font
			if font == Enum.Font.Unknown then font = Enum.Font.GothamMedium end
			local totalTextSize = textService:GetTextSize(text,self.TextBox.TextSize,font,Vector2.new(999999999,100)).X
			local cursorTextSize = textService:GetTextSize(cursorText,self.TextBox.TextSize,font,Vector2.new(999999999,100)).X

			if cursorTextSize > rightEnd then
				pos = math.max(-1,cursorTextSize - self.View.AbsoluteSize.X + 2)
			elseif cursorTextSize < leftEnd then
				pos = math.max(-1,cursorTextSize-2)
			elseif totalTextSize < rightEnd then
				pos = math.max(-1,totalTextSize - self.View.AbsoluteSize.X + 2)
			end

			if pos then
				self.TextBox.Position = UDim2.new(0,-pos,0,0)
				self.TextBox.Size = UDim2.new(1,pos,1,0)
			end
		end

		funcs.GetText = function(self)
			return self.TextBox.Text
		end

		funcs.SetText = function(self,text)
			self.TextBox.Text = text
		end

		local mt = getGuiMT(props,funcs)

		local function convert(textbox)
			local obj = initObj(props,mt)

			local view = Instance.new("Frame")
			view.BackgroundTransparency = textbox.BackgroundTransparency
			view.BackgroundColor3 = textbox.BackgroundColor3
			view.BorderSizePixel = textbox.BorderSizePixel
			view.BorderColor3 = textbox.BorderColor3
			view.Position = textbox.Position
			view.Size = textbox.Size
			view.ClipsDescendants = true
			view.Name = textbox.Name
			textbox.BackgroundTransparency = 1
			textbox.Position = UDim2.new(0,0,0,0)
			textbox.Size = UDim2.new(1,0,1,0)
			textbox.TextXAlignment = Enum.TextXAlignment.Left
			textbox.Name = "Input"

			obj.TextBox = textbox
			obj.View = view
			obj.Gui = view

			textbox.Changed:Connect(function(prop)
				if prop == "Text" or prop == "CursorPosition" or prop == "AbsoluteSize" then
					local cursorPos = obj.TextBox.CursorPosition
					if cursorPos ~= -1 then obj.CursorPos = cursorPos end
					obj:Update()
				end
			end)

			obj:Update()

			view.Parent = textbox.Parent
			textbox.Parent = view

			return obj
		end

		local function new()
			local textBox = Instance.new("TextBox")
			textBox.Active = true
			textBox.Size = UDim2.new(0,120,0,28)
			textBox.BackgroundColor3 = UI.Colors.Surface0
			textBox.BorderSizePixel = 0
			textBox.ClearTextOnFocus = false
			textBox.TextColor3 = UI.Colors.Text
			textBox.PlaceholderColor3 = UI.Colors.TextDim
			textBox.FontFace = UI.F_MED
			textBox.TextSize = 13
			textBox.Text = ""
			local obj = convert(textBox)
			UI.Corner(obj.View, 8)
			UI.Pad(obj.View, 8, 8, 0, 0)
			UI.BindFocusWell(obj.View, textBox)
			return obj
		end

		return {new = new, convert = convert}
	end)()

	Lib.Label = (function()
		local props,funcs = {},{}

		local mt = getGuiMT(props,funcs)

		local function new()
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.TextColor3 = UI.Colors.Text
			label.TextTransparency = 0
			label.Size = UDim2.new(0,100,0,20)
			label.FontFace = UI.F_SEMI
			label.TextSize = 13

			local obj = setmetatable({
				Gui = label
			},mt)
			return obj
		end

		return {new = new}
	end)()

	Lib.Frame = (function()
		local props,funcs = {},{}

		local mt = getGuiMT(props,funcs)

		local function new()
			local fr = Instance.new("Frame")
			fr.BackgroundColor3 = UI.Colors.Surface2
			fr.BorderSizePixel = 0
			fr.Size = UDim2.new(0,50,0,50)
			UI.Corner(fr, 8)

			local obj = setmetatable({
				Gui = fr
			},mt)
			return obj
		end

		return {new = new}
	end)()

	Lib.Button = (function()
		local props = {
			Gui = PH,
			Anim = PH,
			Disabled = false,
			OnClick = SIGNAL,
			OnDown = SIGNAL,
			OnUp = SIGNAL,
			AllowedButtons = {1}
		}
		local funcs = {}
		local tableFind = table.find

		funcs.Trigger = function(self,event,button)
			if not self.Disabled and tableFind(self.AllowedButtons,button) then
				self["On"..event]:Fire(button)
			end
		end

		funcs.SetDisabled = function(self,dis)
			self.Disabled = dis

			if dis then
				self.Anim:Disable()
				self.Gui.TextTransparency = 0.5
			else
				self.Anim.Enable()
				self.Gui.TextTransparency = 0
			end
		end

		local mt = getGuiMT(props,funcs)

		local function new()
			local b = Instance.new("TextButton")
			b.AutoButtonColor = false
			b.TextColor3 = UI.Colors.Text
			b.TextTransparency = 0
			b.Size = UDim2.new(0,100,0,26)
			b.FontFace = UI.F_BOLD
			b.TextSize = 13
			b.BackgroundColor3 = UI.Colors.Surface3
			b.BorderSizePixel = 0
			UI.Corner(b, 8)

			local obj = initObj(props,mt)
			obj.Gui = b
			obj.Anim = Lib.ButtonAnim(b,{Mode = 2, StartColor = UI.Colors.Surface3, HoverColor = UI.Colors.SurfaceHover, PressColor = UI.Colors.SurfacePress})

			b.MouseButton1Click:Connect(function() obj:Trigger("Click",1) end)
			b.MouseButton1Down:Connect(function() obj:Trigger("Down",1) end)
			b.MouseButton1Up:Connect(function() obj:Trigger("Up",1) end)

			b.MouseButton2Click:Connect(function() obj:Trigger("Click",2) end)
			b.MouseButton2Down:Connect(function() obj:Trigger("Down",2) end)
			b.MouseButton2Up:Connect(function() obj:Trigger("Up",2) end)

			return obj
		end

		return {new = new}
	end)()

	Lib.DropDown = (function()
		local props = {
			Gui = PH,
			Anim = PH,
			Context = PH,
			Selected = PH,
			Disabled = false,
			CanBeEmpty = true,
			Options = {},
			GuiElems = {},
			OnSelect = SIGNAL
		}
		local funcs = {}

		funcs.Update = function(self)
			local options = self.Options

			if #options > 0 then
				if not self.Selected then
					if not self.CanBeEmpty then
						self.Selected = options[1]
						self.GuiElems.Label.Text = options[1]
					else
						self.GuiElems.Label.Text = "- Select -"
					end
				else
					self.GuiElems.Label.Text = self.Selected
				end
			else
				self.GuiElems.Label.Text = "- Select -"
			end
		end

		funcs.ShowOptions = function(self)
			local context = self.Context

			context.Width = self.Gui.AbsoluteSize.X
			context.ReverseYOffset = self.Gui.AbsoluteSize.Y
			context:Show(self.Gui.AbsolutePosition.X, self.Gui.AbsolutePosition.Y + context.ReverseYOffset)
		end

		funcs.SetOptions = function(self,opts)
			self.Options = opts

			local context = self.Context
			local options = self.Options
			context:Clear()

			local onClick = function(option) self.Selected = option self.OnSelect:Fire(option) self:Update() end

			if self.CanBeEmpty then
				context:Add({Name = "- Select -", OnClick = function() self.Selected = nil self.OnSelect:Fire(nil) self:Update() end})
			end

			for i = 1,#options do
				context:Add({Name = options[i], OnClick = onClick})
			end

			self:Update()
		end

		funcs.SetSelected = function(self,opt)
			self.Selected = type(opt) == "number" and self.Options[opt] or opt
			self:Update()
		end

		local mt = getGuiMT(props,funcs)

		local function new()
			local f = Instance.new("TextButton")
			f.AutoButtonColor = false
			f.Text = ""
			f.Size = UDim2.new(0,120,0,28)
			f.BackgroundColor3 = UI.Colors.Surface0
			f.BorderSizePixel = 0
			UI.Corner(f, 8)
			UI.CushionStroke(f, UI.Colors.BezelMid, 0.65, 2)

			local label = Lib.Label.new()
			label.Position = UDim2.new(0,8,0,0)
			label.Size = UDim2.new(1,-26,1,0)
			label.TextTruncate = Enum.TextTruncate.AtEnd
			label.Parent = f
			local arrow = create({
				{1,"Frame",{AnchorPoint=Vector2.new(1,0.5),BackgroundTransparency=1,Name="EnumArrow",Position=UDim2.new(1,-6,0.5,0),Size=UDim2.new(0,14,0,14),}},
				{2,"TextLabel",{BackgroundTransparency=1,FontFace=UI.F_BOLD,Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Text="v",TextColor3=UI.Colors.TextMuted,TextSize=11,Parent={1},}},
			})
			arrow.Parent = f

			local obj = initObj(props,mt)
			obj.Gui = f
			obj.Anim = Lib.ButtonAnim(f,{Mode = 2, StartColor = UI.Colors.Surface0, HoverColor = UI.Colors.Surface2, PressColor = UI.Colors.SurfacePress})
			obj.Context = Lib.ContextMenu.new()
			obj.Context.Iconless = true
			obj.Context.MaxHeight = 200
			obj.Selected = nil
			obj.GuiElems = {Label = label}
			f.MouseButton1Down:Connect(function() obj:ShowOptions() end)
			obj:Update()
			return obj
		end

		return {new = new}
	end)()

	Lib.ClickSystem = (function()
		local props = {
			LastItem = PH,
			OnDown = SIGNAL,
			OnRelease = SIGNAL,
			AllowedButtons = {1},
			Combo = 0,
			MaxCombo = 2,
			ComboTime = 0.5,
			Items = {},
			ItemCons = {},
			ClickId = -1,
			LastButton = ""
		}
		local funcs = {}
		local tostring = tostring

		local disconnect = function(con)
			local pos = table.find(con.Signal.Connections,con)
			if pos then table.remove(con.Signal.Connections,pos) end
		end

		funcs.Trigger = function(self, item, button, X, Y)
			if table.find(self.AllowedButtons, button) then
				if self.LastButton ~= button or self.LastItem ~= item or self.Combo == self.MaxCombo or tick() - self.ClickId > self.ComboTime then
					self.Combo = 0
					self.LastButton = button
					self.LastItem = item
				end

				self.Combo = self.Combo + 1
				self.ClickId = tick()

				local upCon
				if button == 1 then
					task.spawn(function()
						if self.InputDown then
							self.InputDown = false
						else
							self.InputDown = tick()

							upCon = item.MouseButton1Up:Once(function()
								self.InputDown = false
							end)

							while self.InputDown and not Explorer.Dragging do
								if (tick() - self.InputDown) >= 0.4 then
									self.InputDown = false
									if upCon then upCon:Disconnect() upCon = nil end
									self["OnRelease"]:Fire(item, self.Combo, 2, Vector2.new(X, Y))
									break
								end
								task.wait(0.05)
							end
						end
					end)
				end

				local release
				release = service.UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType["MouseButton" .. button] then
						release:Disconnect()
						if upCon then upCon:Disconnect() upCon = nil end
						if button == 1 then self.InputDown = false end
						if Lib.CheckMouseInGui(item) and self.LastButton == button and self.LastItem == item then
							self["OnRelease"]:Fire(item,self.Combo,button)
						end
					end
				end)

				self["OnDown"]:Fire(item,self.Combo,button)
			end
		end

		funcs.Add = function(self,item)
			if table.find(self.Items,item) then return end

			local cons = {}
			cons[1] = item.MouseButton1Down:Connect(function(X, Y) self:Trigger(item, 1, X, Y) end)
			cons[2] = item.MouseButton2Down:Connect(function(X, Y) self:Trigger(item, 2, X, Y) end)

			self.ItemCons[item] = cons
			self.Items[#self.Items+1] = item
		end

		funcs.Remove = function(self,item)
			local ind = table.find(self.Items,item)
			if not ind then return end

			for i,v in pairs(self.ItemCons[item]) do
				v:Disconnect()
			end
			self.ItemCons[item] = nil
			table.remove(self.Items,ind)
		end

		local mt = {__index = funcs}

		local function new()
			local obj = initObj(props,mt)

			return obj
		end

		return {new = new}
	end)()

	return Lib
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["ModelViewer"] = function()
--[[
	Model Viewer App Module
	
	A model viewer :3
]]

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, ModelViewer, Notebook -- Major Apps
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
	Notebook = Apps.Notebook
end

local function getPath(obj)
	if obj.Parent == nil then
		return "Nil parented"
	else
		return Explorer.GetInstancePath(obj)
	end
end

local function main()
	local RunService = service.RunService
	local UserInputService = service.UserInputService
	
	local ModelViewer = {
		EnableInputCamera = true,
		IsViewing = false,
		AutoRefresh = false,
		ZoomMultiplier = 2,
		AutoRotate = true,
		RotationSpeed = 0.01,
		RefreshRate = 30 -- hertz
	}
	
	local window, viewportFrame, pathLabel, settingsButton
	local model, camera, originalModel
	local renderCon
	local refreshToken = 0
	local startRenderLoop

	local function stopRenderLoop()
		if renderCon then
			renderCon:Disconnect()
			renderCon = nil
		end
	end
	
	ModelViewer.StopViewModel = function(updating)
		if updating then
			local existing = viewportFrame:FindFirstChildOfClass("Model")
			if existing then existing:Destroy() end
			model = nil
		else
			refreshToken += 1
			stopRenderLoop()
			camera = nil
			model = nil
			viewportFrame:ClearAllChildren()
			
			ModelViewer.IsViewing = false
			window:SetTitle("3D Preview")
			pathLabel.Gui.Text = ""
		end
	end

	ModelViewer.ViewModel = function(item, updating)
		if not item then return end
		ModelViewer.StopViewModel(updating)
		
		if item ~= workspace and not item:IsA("Terrain") then
			if item:IsA("BasePart") and not item:IsA("Model") then
				local prevArch = item.Archivable
				item.Archivable = true
				local clone = item:Clone()
				item.Archivable = prevArch
				if not clone then return end

				model = Instance.new("Model")
				model.Parent = viewportFrame
				clone.Parent = model
				model.PrimaryPart = clone
				model:PivotTo(CFrame.new(0, 0, 0))
			elseif item:IsA("Model") then
				if #item:GetChildren() == 0 then return end
				local prevArch = item.Archivable
				item.Archivable = true
				model = item:Clone()
				item.Archivable = prevArch
				if not model then return end
				model.Parent = viewportFrame

				-- fallback
				if not model.PrimaryPart then
					local found = false
					for _, child in ipairs(model:GetDescendants()) do
						if child:IsA("BasePart") then
							model.PrimaryPart = child
							model:PivotTo(CFrame.new(0, 0, 0))
							found = true
							break
						end
					end
					if not found then
						model:Destroy()
						model = nil
						return
					end
				end
			else
				return
			end
		else
			return
		end
		
		originalModel = item
		
		if ModelViewer.AutoRefresh and not updating then
			refreshToken += 1
			local myToken = refreshToken
			task.spawn(function()
				while myToken == refreshToken and model and ModelViewer.AutoRefresh and originalModel and originalModel.Parent do
					ModelViewer.ViewModel(originalModel, true)
					task.wait(1 / math.max(ModelViewer.RefreshRate, 1))
				end
			end)
		end
		
		if not updating then
			camera = Instance.new("Camera")
			viewportFrame.CurrentCamera = camera

			camera.Parent = viewportFrame
			camera.FieldOfView = 60
			
			window:SetTitle(item.Name.." - 3D Preview")
			pathLabel.Gui.Text = "path: " .. getPath(originalModel)
			window:Show()
			ModelViewer.IsViewing = true
			if startRenderLoop then startRenderLoop() end
		end
	end

	ModelViewer.Init = function()
		window = Lib.Window.new()
		window:SetTitle("3D Preview")
		window:Resize(380,260)
		ModelViewer.Window = window
		
		local well = Instance.new("Frame", window.GuiElems.Content)
		well.BackgroundColor3 = UI.Colors.Surface0
		well.BorderSizePixel = 0
		well.ClipsDescendants = true
		well.Position = UDim2.new(0, 8, 0, 8)
		well.Size = UDim2.new(1, -16, 1, -38)
		UI.Corner(well, 10)

		viewportFrame = Instance.new("ViewportFrame")
		viewportFrame.Parent = well
		viewportFrame.BackgroundTransparency = 1
		viewportFrame.Size = UDim2.new(1, 0, 1, 0)
		
		pathLabel = Lib.Label.new()
		pathLabel.Gui.Parent = window.GuiElems.Content
		pathLabel.Gui.AnchorPoint = Vector2.new(0, 1)
		pathLabel.Gui.FontFace = UI.M_MED
		pathLabel.Gui.Text = "Right-click a Model/Part in Explorer → 3D Preview"
		pathLabel.Gui.TextSize = 11
		pathLabel.Gui.TextColor3 = UI.Colors.TextMuted
		pathLabel.Gui.TextTransparency = 0
		pathLabel.Gui.TextTruncate = Enum.TextTruncate.AtEnd
		pathLabel.Gui.Position = UDim2.new(0, 10, 1, -6)
		pathLabel.Gui.Size = UDim2.new(1, -20, 0, 18)
		pathLabel.Gui.BackgroundTransparency = 1
		
		settingsButton = Instance.new("ImageButton", well)
		settingsButton.AutoButtonColor = false
		settingsButton.AnchorPoint = Vector2.new(1, 0)
		settingsButton.BackgroundColor3 = UI.Colors.Surface2
		settingsButton.BackgroundTransparency = 0.2
		settingsButton.BorderSizePixel = 0
		settingsButton.Size = UDim2.new(0, 24, 0, 24)
		settingsButton.Position = UDim2.new(1, -8, 0, 8)
		settingsButton.Image = "rbxassetid://6578871732"
		settingsButton.ImageColor3 = UI.Colors.TextMuted
		settingsButton.ScaleType = Enum.ScaleType.Fit
		UI.Corner(settingsButton, 7)
		UI.Pad(settingsButton, 4, 4, 4, 4)
		UI.BindSurface(settingsButton, UI.Colors.Surface2, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)

		local rotationX, rotationY = -15, 0
		local distance = 10
		local dragging = false
		local hovering = false
		local lastpos = Vector2.zero

		viewportFrame.InputBegan:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				lastpos = input.Position
			elseif input.KeyCode == Enum.KeyCode.LeftShift then
				ModelViewer.ZoomMultiplier = 10
			end
		end)
		

		viewportFrame.MouseEnter:Connect(function()
			hovering = true
		end)
		viewportFrame.MouseLeave:Connect(function()
			hovering = false
		end)

		viewportFrame.InputEnded:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			elseif input.KeyCode == Enum.KeyCode.LeftShift then
				ModelViewer.ZoomMultiplier = 2
			end
		end)

		viewportFrame.InputChanged:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - lastpos
				lastpos = input.Position

				rotationY -= delta.X * 0.01
				rotationX -= delta.Y * 0.01
				rotationX = math.clamp(rotationX, -math.pi/2 + 0.1, math.pi/2 - 0.1)
			end

			if input.UserInputType == Enum.UserInputType.MouseWheel and hovering then
				distance = math.clamp(distance - (input.Position.Z * ModelViewer.ZoomMultiplier), 0.1, math.huge)
			end
		end)

		startRenderLoop = function()
			if renderCon then return end
			renderCon = RunService.RenderStepped:Connect(function(dt)
				if not camera or not model or not window:IsContentVisible() then return end
				local primary = model.PrimaryPart
				if not primary or not primary.Parent then return end

				if not dragging and ModelViewer.AutoRotate then
					rotationY += ModelViewer.RotationSpeed * (dt * 60)
				end

				local center = primary.Position
				local offset = CFrame.new(0, 0, distance)
				local rotation = CFrame.Angles(0, rotationY, 0) * CFrame.Angles(rotationX, 0, 0)
				local camCF = CFrame.new(center) * rotation * offset
				camera.CFrame = CFrame.lookAt(camCF.Position, center)
			end)
		end

		window.OnDeactivate:Connect(stopRenderLoop)
		window.OnMinimize:Connect(stopRenderLoop)
		window.OnActivate:Connect(function()
			if ModelViewer.IsViewing and camera and model then startRenderLoop() end
		end)
		window.OnRestore:Connect(function()
			if ModelViewer.IsViewing and camera and model then startRenderLoop() end
		end)
		
		-- context stuffs
		local context = Lib.ContextMenu.new()
		
		local absoluteSize = context.Gui.AbsoluteSize
		context.MaxHeight = (absoluteSize.Y <= 600 and (absoluteSize.Y - 40)) or nil

		-- Registers
		context:Register("STOP",{Name = "Stop Viewing", OnClick = function()
			ModelViewer.StopViewModel()
		end})
		context:Register("EXIT",{Name = "Exit", OnClick = function()
			ModelViewer.StopViewModel()
			context:Hide()
			window:Hide()
		end})
		context:Register("COPY_PATH",{Name = "Copy Path", OnClick = function()
			if model and env.setclipboard then
				env.setclipboard(getPath(originalModel))
			end
		end})
		context:Register("REFRESH",{Name = "Refresh", OnClick = function()
			if originalModel then
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("ENABLE_AUTO_REFRESH",{Name = "Enable Auto Refresh", OnClick = function()
			if originalModel then
				ModelViewer.AutoRefresh = true
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("DISABLE_AUTO_REFRESH",{Name = "Disable Auto Refresh", OnClick = function()
			if originalModel then
				ModelViewer.AutoRefresh = false
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("SAVE_INST",{Name = "Save to File", OnClick = function()
			if model then
				Lib.SaveAsPrompt("Place_"..game.PlaceId.."_"..originalModel.Name.."_"..os.time(), function(filename)
					window:SetTitle(originalModel.Name.." - Model Viewer - Saving")	
					
					local success, result = pcall(env.saveinstance,
					originalModel, filename,
						{
							Decompile = true,
							RemovePlayerCharacters = false
						}
					)
					
					if success then
						window:SetTitle(originalModel.Name.." - Model Viewer - Saved")
						context:Hide()
						task.wait(5)
						if model then
							window:SetTitle(originalModel.Name.." - Model Viewer")
						end
					else
						window:SetTitle(originalModel.Name.." - Model Viewer - Error")
						warn("Error while saving model: "..result)
						context:Hide()
						task.wait(5)
						if model then
							window:SetTitle(originalModel.Name.." - Model Viewer")
						end
					end
				end)
			end
		end})
		
		context:Register("ENABLE_AUTO_ROTATE",{Name = "Enable Auto Rotate", OnClick = function()
			ModelViewer.AutoRotate = true
			
		end})
		context:Register("DISABLE_AUTO_ROTATE",{Name = "Disable Auto Rotate", OnClick = function()
			ModelViewer.AutoRotate = false
		end})
		context:Register("LOCK_CAM",{Name = "Lock Camera", OnClick = function()
			ModelViewer.EnableInputCamera = false
		end})
		context:Register("UNLOCK_CAM",{Name = "Unlock Camera", OnClick = function()
			ModelViewer.EnableInputCamera = true
		end})
		
		context:Register("ZOOM_IN",{Name = "Zoom In", OnClick = function()
			distance = math.clamp(distance - (ModelViewer.ZoomMultiplier * 2), 2, math.huge)
		end})
		
		context:Register("ZOOM_OUT",{Name = "Zoom Out", OnClick = function()
			distance = math.clamp(distance + (ModelViewer.ZoomMultiplier * 2), 2, math.huge)
		end})
		
		local function ShowContext()
			context:Clear()

			context:AddRegistered("STOP", not ModelViewer.IsViewing)	
			context:AddRegistered("REFRESH", not ModelViewer.IsViewing)
			context:AddRegistered("COPY_PATH", not ModelViewer.IsViewing)
			context:AddRegistered("SAVE_INST", not ModelViewer.IsViewing)
			context:AddDivider()
			
			if env.isonmobile then
				context:AddRegistered("ZOOM_IN")
				context:AddRegistered("ZOOM_OUT")
				context:AddDivider()
			end

			if ModelViewer.AutoRotate then
				context:AddRegistered("DISABLE_AUTO_ROTATE")
			else
				context:AddRegistered("ENABLE_AUTO_ROTATE")
			end
			if ModelViewer.AutoRefresh then
				context:AddRegistered("DISABLE_AUTO_REFRESH")
			else
				context:AddRegistered("ENABLE_AUTO_REFRESH")
			end
			if ModelViewer.EnableInputCamera then
				context:AddRegistered("LOCK_CAM")
			else
				context:AddRegistered("UNLOCK_CAM")
			end

			context:AddDivider()

			context:AddRegistered("EXIT")

			context:Show()
		end
		
		local function HideContext()
			context:Hide()
		end
		
		viewportFrame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				ShowContext()
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not Lib.CheckMouseInGui(context.GuiElems.Main) then
				HideContext()
			end
		end)
		settingsButton.MouseButton1Click:Connect(function()
			ShowContext()
		end)
	end

	return ModelViewer
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["Properties"] = function()
--[[
	Properties App Module
	
	The main properties interface
]]

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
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
	Notebook = Apps.Notebook
end

local function main()
	local Properties = {}

	local window, toolBar, propsFrame
	local scrollV, scrollH
	local categoryOrder
	local props,viewList,expanded,indexableProps,propEntries,autoUpdateObjs = {},{},{},{},{},{}
	local inputBox,inputTextBox,inputProp
	local checkboxes,propCons = {},{}
	local dirtyPropEntries = {}
	local dirtyFlushScheduled = false
	local table,string = table,string
	local getPropChangedSignal = game.GetPropertyChangedSignal
	local getAttributeChangedSignal = game.GetAttributeChangedSignal
	local isa = game.IsA
	local getAttribute = game.GetAttribute
	local setAttribute = game.SetAttribute
	local function indexProp(o, k)
		return o[k]
	end
	local function scheduleDisplayProp(prop, entryIndex)
		dirtyPropEntries[entryIndex] = prop
		if not dirtyFlushScheduled then
			dirtyFlushScheduled = true
			task.defer(function()
				dirtyFlushScheduled = false
				for idx, p in pairs(dirtyPropEntries) do
					dirtyPropEntries[idx] = nil
					if propEntries[idx] and viewList[idx + Properties.Index] == p then
						Properties.DisplayProp(p, idx)
					end
				end
			end)
		end
	end

	local ROW_H = 26
	local TB_H = UI.ToolBarHeight
	local SB_W = UI.ScrollBarWidth

	Properties.GuiElems = {}
	Properties.Index = 0
	Properties.ViewWidth = 0
	Properties.MinInputWidth = 100
	Properties.EntryIndent = 16
	Properties.EntryOffset = 8
	Properties.NameWidthCache = {}
	Properties.SubPropCache = {}
	Properties.ClassLists = {}
	Properties.SearchText = ""

	Properties.AddAttributeProp = {Category = "Attributes", Class = "", Name = "", SpecialRow = "AddAttribute", Tags = {}}
	Properties.SoundPreviewProp = {Category = "Data", ValueType = {Name = "SoundPlayer"}, Class = "Sound", Name = "Preview", Tags = {}}

	Properties.IgnoreProps = {
		["DataModel"] = {
			["PrivateServerId"] = true,
			["PrivateServerOwnerId"] = true,
			["VIPServerId"] = true,
			["VIPServerOwnerId"] = true
		}
	}

	Properties.ExpandableTypes = {
		["Vector2"] = true,
		["Vector3"] = true,
		["UDim"] = true,
		["UDim2"] = true,
		["CFrame"] = true,
		["Rect"] = true,
		["PhysicalProperties"] = true,
		["Ray"] = true,
		["NumberRange"] = true,
		["Faces"] = true,
		["Axes"] = true,
	}

	Properties.ExpandableProps = {
		["Sound.SoundId"] = true
	}

	Properties.CollapsedCategories = {
		["Surface Inputs"] = true,
		["Surface"] = true
	}

	Properties.ConflictSubProps = {
		["Vector2"] = {"X","Y"},
		["Vector3"] = {"X","Y","Z"},
		["UDim"] = {"Scale","Offset"},
		["UDim2"] = {"X","X.Scale","X.Offset","Y","Y.Scale","Y.Offset"},
		["CFrame"] = {"Position","Position.X","Position.Y","Position.Z",
			"RightVector","RightVector.X","RightVector.Y","RightVector.Z",
			"UpVector","UpVector.X","UpVector.Y","UpVector.Z",
			"LookVector","LookVector.X","LookVector.Y","LookVector.Z"},
		["Rect"] = {"Min.X","Min.Y","Max.X","Max.Y"},
		["PhysicalProperties"] = {"Density","Elasticity","ElasticityWeight","Friction","FrictionWeight"},
		["Ray"] = {"Origin","Origin.X","Origin.Y","Origin.Z","Direction","Direction.X","Direction.Y","Direction.Z"},
		["NumberRange"] = {"Min","Max"},
		["Faces"] = {"Back","Bottom","Front","Left","Right","Top"},
		["Axes"] = {"X","Y","Z"}
	}
	local conflictSubPropPaths = {}
	for tName, list in pairs(Properties.ConflictSubProps) do
		local paths = table.create(#list)
		for i = 1, #list do
			paths[i] = string.split(list[i], ".")
		end
		conflictSubPropPaths[tName] = paths
	end

	Properties.ConflictIgnore = {
		["BasePart"] = {
			["ResizableFaces"] = true
		}
	}

	Properties.RoundableTypes = {
		["float"] = true,
		["double"] = true,
		["Color3"] = true,
		["UDim"] = true,
		["UDim2"] = true,
		["Vector2"] = true,
		["Vector3"] = true,
		["NumberRange"] = true,
		["Rect"] = true,
		["NumberSequence"] = true,
		["ColorSequence"] = true,
		["Ray"] = true,
		["CFrame"] = true
	}

	Properties.TypeNameConvert = {
		["number"] = "double",
		["boolean"] = "bool"
	}

	Properties.ToNumberTypes = {
		["int"] = true,
		["int64"] = true,
		["float"] = true,
		["double"] = true
	}

	Properties.DefaultPropValue = {
		string = "",
		bool = false,
		double = 0,
		UDim = UDim.new(0,0),
		UDim2 = UDim2.new(0,0,0,0),
		BrickColor = BrickColor.new("Medium stone grey"),
		Color3 = Color3.new(1,1,1),
		Vector2 = Vector2.new(0,0),
		Vector3 = Vector3.new(0,0,0),
		NumberSequence = NumberSequence.new(1),
		ColorSequence = ColorSequence.new(Color3.new(1,1,1)),
		NumberRange = NumberRange.new(0),
		Rect = Rect.new(0,0,0,0)
	}

	Properties.AllowedAttributeTypes = {"string","boolean","number","UDim","UDim2","BrickColor","Color3","Vector2","Vector3","NumberSequence","ColorSequence","NumberRange","Rect"}

	Properties.StringToValue = function(prop,str)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		if typeName == "string" or typeName == "Content" then
			return str
		elseif Properties.ToNumberTypes[typeName] then
			return tonumber(str)
		elseif typeName == "Vector2" then
			local vals = str:split(",")
			local x,y = tonumber(vals[1]),tonumber(vals[2])
			if x and y and #vals >= 2 then return Vector2.new(x,y) end
		elseif typeName == "Vector3" then
			local vals = str:split(",")
			local x,y,z = tonumber(vals[1]),tonumber(vals[2]),tonumber(vals[3])
			if x and y and z and #vals >= 3 then return Vector3.new(x,y,z) end
		elseif typeName == "UDim" then
			local vals = str:split(",")
			local scale,offset = tonumber(vals[1]),tonumber(vals[2])
			if scale and offset and #vals >= 2 then return UDim.new(scale,offset) end
		elseif typeName == "UDim2" then
			local vals = str:gsub("[{}]",""):split(",")
			local xScale,xOffset,yScale,yOffset = tonumber(vals[1]),tonumber(vals[2]),tonumber(vals[3]),tonumber(vals[4])
			if xScale and xOffset and yScale and yOffset and #vals >= 4 then return UDim2.new(xScale,xOffset,yScale,yOffset) end
		elseif typeName == "CFrame" then
			local vals = str:split(",")
			local s,result = pcall(CFrame.new,unpack(vals))
			if s and #vals >= 12 then return result end
		elseif typeName == "Rect" then
			local vals = str:split(",")
			local s,result = pcall(Rect.new,unpack(vals))
			if s and #vals >= 4 then return result end
		elseif typeName == "Ray" then
			local vals = str:gsub("[{}]",""):split(",")
			local s,origin = pcall(Vector3.new,unpack(vals,1,3))
			local s2,direction = pcall(Vector3.new,unpack(vals,4,6))
			if s and s2 and #vals >= 6 then return Ray.new(origin,direction) end
		elseif typeName == "NumberRange" then
			local vals = str:split(",")
			local s,result = pcall(NumberRange.new,unpack(vals))
			if s and #vals >= 1 then return result end
		elseif typeName == "Color3" then
			local vals = str:gsub("[{}]",""):split(",")
			local s,result = pcall(Color3.fromRGB,unpack(vals))
			if s and #vals >= 3 then return result end
		end

		return nil
	end

	Properties.ValueToString = function(prop,val)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		if typeName == "Color3" then
			return Lib.ColorToBytes(val)
		elseif typeName == "NumberRange" then
			return val.Min..", "..val.Max
		end

		return tostring(val)
	end

	Properties.GetIndexableProps = function(obj,classData)
		if not Main.Elevated then
			if not pcall(indexProp, obj, "ClassName") then return nil end
		end

		local ignoreProps = Properties.IgnoreProps[classData.Name] or {}

		local result = {}
		local count = 1
		local props = classData.Properties
		for i = 1,#props do
			local prop = props[i]
			if not ignoreProps[prop.Name] then
				local s = pcall(indexProp, obj, prop.Name)
				if s then
					result[count] = prop
					count = count + 1
				end
			end
		end

		return result
	end

	Properties.FindFirstObjWhichIsA = function(class)
		local classList = Properties.ClassLists[class] or {}
		if classList and #classList > 0 then
			return classList[1]
		end

		return nil
	end

	Properties.ComputeConflicts = function(p)
		local maxConflictCheck = Settings.Properties.MaxConflictCheck
		local sList = Explorer.Selection.List
		local classLists = Properties.ClassLists
		local stringSplit = string.split
		local t_clear = table.clear
		local conflictIgnore = Properties.ConflictIgnore
		local conflictMap = {}
		local propList = p and {p} or props

		if p then
			local gName = p.Class.."."..p.Name
			autoUpdateObjs[gName] = nil
			local subProps = Properties.ConflictSubProps[p.ValueType.Name] or {}
			for i = 1,#subProps do
				autoUpdateObjs[gName.."."..subProps[i]] = nil
			end
		else
			table.clear(autoUpdateObjs)
		end

		if #sList > 0 then
			for i = 1,#propList do
				local prop = propList[i]
				local propName,propClass = prop.Name,prop.Class
				local typeData = prop.RootType or prop.ValueType
				local typeName = typeData.Name
				local attributeName = prop.AttributeName
				local gName = propClass.."."..propName

				local checked = 0
				local subProps = Properties.ConflictSubProps[typeName] or {}
				local subPropPaths = conflictSubPropPaths[typeName]
				local subPropCount = #subProps
				local toCheck = subPropCount + 1
				local conflictsFound = 0
				local ignored = conflictIgnore[propClass] and conflictIgnore[propClass][propName]
				local truthyCheck = (typeName == "PhysicalProperties")
				local isAttribute = prop.IsAttribute
				local isMultiType = prop.MultiType

				t_clear(conflictMap)

				if not isMultiType then
					local firstVal,firstObj,firstSet
					local classList = classLists[prop.Class] or {}
					for c = 1,#classList do
						local obj = classList[c]
						if not firstSet then
							if isAttribute then
								firstVal = getAttribute(obj,attributeName)
								if firstVal ~= nil then
									firstObj = obj
									firstSet = true
								end
							else
								local okRead, valRead = pcall(indexProp, obj, propName)
								if okRead then
									firstVal = valRead
									firstObj = obj
									firstSet = true
								end
							end
							if ignored then break end
						else
							local propVal,skip
							if isAttribute then
								propVal = getAttribute(obj,attributeName)
								if propVal == nil then skip = true end
							else
								local okRead, valRead = pcall(indexProp, obj, propName)
								if okRead then
									propVal = valRead
								else
									skip = true
								end
							end

							if not skip then
								if not conflictMap[1] then
									if truthyCheck then
										if (firstVal and true or false) ~= (propVal and true or false) then
											conflictMap[1] = true
											conflictsFound = conflictsFound + 1
										end
									elseif firstVal ~= propVal then
										conflictMap[1] = true
										conflictsFound = conflictsFound + 1
									end
								end

								if subPropCount > 0 then
									for sPropInd = 1,subPropCount do
										local indexes = subPropPaths[sPropInd]

										local firstValSub = firstVal
										local propValSub = propVal

										for j = 1,#indexes do
											if not firstValSub or not propValSub then break end -- PhysicalProperties
											local indexName = indexes[j]
											firstValSub = firstValSub[indexName]
											propValSub = propValSub[indexName]
										end

										local mapInd = sPropInd + 1
										if not conflictMap[mapInd] and firstValSub ~= propValSub then
											conflictMap[mapInd] = true
											conflictsFound = conflictsFound + 1
										end
									end
								end

								if conflictsFound == toCheck then break end
							end
						end

						checked = checked + 1
						if checked == maxConflictCheck then break end
					end

					if not conflictMap[1] then autoUpdateObjs[gName] = firstObj end
					for sPropInd = 1,subPropCount do
						if not conflictMap[sPropInd+1] then
							autoUpdateObjs[gName.."."..subProps[sPropInd]] = firstObj
						end
					end
				end
			end
		end

		if p then
			Properties.Refresh()
		end
	end

	-- Fetches the properties to be displayed based on the explorer selection
	Properties.ShowExplorerProps = function()
		local maxConflictCheck = Settings.Properties.MaxConflictCheck
		local sList = Explorer.Selection.List
		local foundClasses = {}
		local propCount = 1
		local elevated = Main.Elevated
		local showDeprecated,showHidden = Settings.Properties.ShowDeprecated,Settings.Properties.ShowHidden
		local Classes = API.Classes
		local classLists = {}
		local lower = string.lower
		local RMDCustomOrders = RMD.PropertyOrders
		local getAttributes = game.GetAttributes
		local maxAttrs = Settings.Properties.MaxAttributes
		local showingAttrs = Settings.Properties.ShowAttributes
		local foundAttrs = {}
		local attrCount = 0
		local typeof = typeof
		local typeNameConvert = Properties.TypeNameConvert

		table.clear(props)

		for i = 1,#sList do
			local node = sList[i]
			local obj = node.Obj
			local class = node.Class
			if not class then class = obj.ClassName node.Class = class end

			local apiClass = Classes[class]
			while apiClass do
				local APIClassName = apiClass.Name
				if not foundClasses[APIClassName] then
					local apiProps = indexableProps[APIClassName]
					if not apiProps then apiProps = Properties.GetIndexableProps(obj,apiClass) indexableProps[APIClassName] = apiProps end

					for i = 1,#apiProps do
						local prop = apiProps[i]
						local tags = prop.Tags
						if (not tags.Deprecated or showDeprecated) and (not tags.Hidden or showHidden) then
							props[propCount] = prop
							propCount = propCount + 1
						end
					end
					foundClasses[APIClassName] = true
				end

				local classList = classLists[APIClassName]
				if not classList then classList = {} classLists[APIClassName] = classList end
				classList[#classList+1] = obj

				apiClass = apiClass.Superclass
			end

			if showingAttrs and attrCount < maxAttrs then
				local attrs = getAttributes(obj)
				for name,val in pairs(attrs) do
					local typ = typeof(val)
					if not foundAttrs[name] then
						local category = (typ == "Instance" and "Class") or (typ == "EnumItem" and "Enum") or "Other"
						local valType = {Name = typeNameConvert[typ] or typ, Category = category}
						local attrProp = {IsAttribute = true, Name = "ATTR_"..name, AttributeName = name, DisplayName = name, Class = "Instance", ValueType = valType, Category = "Attributes", Tags = {}}
						props[propCount] = attrProp
						propCount = propCount + 1
						attrCount = attrCount + 1
						foundAttrs[name] = {typ,attrProp}
						if attrCount == maxAttrs then break end
					elseif foundAttrs[name][1] ~= typ then
						foundAttrs[name][2].MultiType = true
						foundAttrs[name][2].Tags.ReadOnly = true
						foundAttrs[name][2].ValueType = {Name = "string"}
					end
				end
			end
		end

		table.sort(props,function(a,b)
			if a.Category ~= b.Category then
				return (categoryOrder[a.Category] or 9999) < (categoryOrder[b.Category] or 9999)
			else
				local aOrder = (RMDCustomOrders[a.Class] and RMDCustomOrders[a.Class][a.Name]) or 9999999
				local bOrder = (RMDCustomOrders[b.Class] and RMDCustomOrders[b.Class][b.Name]) or 9999999
				if aOrder ~= bOrder then
					return aOrder < bOrder
				else
					local aLower = a._LowerName or lower(a.Name)
					local bLower = b._LowerName or lower(b.Name)
					return aLower < bLower
				end
			end
		end)

		-- Find conflicts and get auto-update instances
		Properties.ClassLists = classLists
		Properties.ComputeConflicts()
		--warn("CONFLICT",tick()-start)
		if #props > 0 then
			props[#props+1] = Properties.AddAttributeProp
		end

		Properties.Update()
		Properties.Refresh()
	end

	Properties.UpdateView = function()
		local maxEntries = math.floor(propsFrame.AbsoluteSize.Y / ROW_H)
		local maxX = propsFrame.AbsoluteSize.X
		local scaleType = Settings.Properties.ScaleType
		local totalWidth = scaleType == 1 and maxX or (Properties.ViewWidth + Properties.MinInputWidth)

		scrollV.VisibleSpace = maxEntries
		scrollV.TotalSpace = #viewList + 1
		scrollH.VisibleSpace = maxX
		scrollH.TotalSpace = totalWidth

		scrollV.Gui.Visible = #viewList + 1 > maxEntries
		scrollH.Gui.Visible = (scaleType == 0) and (totalWidth > maxX)

		local oldSize = propsFrame.Size
		propsFrame.Size = UDim2.new(1,(scrollV.Gui.Visible and -SB_W or 0),1,(scrollH.Gui.Visible and -(TB_H + SB_W) or -TB_H))
		if oldSize ~= propsFrame.Size then
			Properties.UpdateView()
		else
			scrollV:Update()
			scrollH:Update()

			if scrollV.Gui.Visible and scrollH.Gui.Visible then
				scrollV.Gui.Size = UDim2.new(0,SB_W,1,-(TB_H + SB_W))
				scrollH.Gui.Size = UDim2.new(1,-SB_W,0,SB_W)
				Properties.Window.GuiElems.Content.ScrollCorner.Visible = true
			else
				scrollV.Gui.Size = UDim2.new(0,SB_W,1,-TB_H)
				scrollH.Gui.Size = UDim2.new(1,0,0,SB_W)
				Properties.Window.GuiElems.Content.ScrollCorner.Visible = false
			end

			Properties.Index = scrollV.Index
		end
	end

	Properties.MakeSubProp = function(prop,subName,valueType,displayName)
		local subProp = {}
		for i,v in pairs(prop) do
			subProp[i] = v
		end
		subProp.RootType = subProp.RootType or subProp.ValueType
		subProp.ValueType = valueType
		subProp.SubName = subProp.SubName and (subProp.SubName..subName) or subName
		subProp.DisplayName = displayName

		return subProp
	end

	Properties.GetExpandedProps = function(prop)
		if not prop.IsAttribute then
			local cached = Properties.SubPropCache[prop]
			if cached then return cached end
		end

		local result = {}
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local makeSubProp = Properties.MakeSubProp

		if typeName == "Vector2" then
			result[1] = makeSubProp(prop,".X",{Name = "float"})
			result[2] = makeSubProp(prop,".Y",{Name = "float"})
		elseif typeName == "Vector3" then
			result[1] = makeSubProp(prop,".X",{Name = "float"})
			result[2] = makeSubProp(prop,".Y",{Name = "float"})
			result[3] = makeSubProp(prop,".Z",{Name = "float"})
		elseif typeName == "CFrame" then
			result[1] = makeSubProp(prop,".Position",{Name = "Vector3"})
			result[2] = makeSubProp(prop,".RightVector",{Name = "Vector3"})
			result[3] = makeSubProp(prop,".UpVector",{Name = "Vector3"})
			result[4] = makeSubProp(prop,".LookVector",{Name = "Vector3"})
		elseif typeName == "UDim" then
			result[1] = makeSubProp(prop,".Scale",{Name = "float"})
			result[2] = makeSubProp(prop,".Offset",{Name = "int"})
		elseif typeName == "UDim2" then
			result[1] = makeSubProp(prop,".X",{Name = "UDim"})
			result[2] = makeSubProp(prop,".Y",{Name = "UDim"})
		elseif typeName == "Rect" then
			result[1] = makeSubProp(prop,".Min.X",{Name = "float"},"X0")
			result[2] = makeSubProp(prop,".Min.Y",{Name = "float"},"Y0")
			result[3] = makeSubProp(prop,".Max.X",{Name = "float"},"X1")
			result[4] = makeSubProp(prop,".Max.Y",{Name = "float"},"Y1")
		elseif typeName == "PhysicalProperties" then
			result[1] = makeSubProp(prop,".Density",{Name = "float"})
			result[2] = makeSubProp(prop,".Elasticity",{Name = "float"})
			result[3] = makeSubProp(prop,".ElasticityWeight",{Name = "float"})
			result[4] = makeSubProp(prop,".Friction",{Name = "float"})
			result[5] = makeSubProp(prop,".FrictionWeight",{Name = "float"})
		elseif typeName == "Ray" then
			result[1] = makeSubProp(prop,".Origin",{Name = "Vector3"})
			result[2] = makeSubProp(prop,".Direction",{Name = "Vector3"})
		elseif typeName == "NumberRange" then
			result[1] = makeSubProp(prop,".Min",{Name = "float"})
			result[2] = makeSubProp(prop,".Max",{Name = "float"})
		elseif typeName == "Faces" then
			result[1] = makeSubProp(prop,".Back",{Name = "bool"})
			result[2] = makeSubProp(prop,".Bottom",{Name = "bool"})
			result[3] = makeSubProp(prop,".Front",{Name = "bool"})
			result[4] = makeSubProp(prop,".Left",{Name = "bool"})
			result[5] = makeSubProp(prop,".Right",{Name = "bool"})
			result[6] = makeSubProp(prop,".Top",{Name = "bool"})
		elseif typeName == "Axes" then
			result[1] = makeSubProp(prop,".X",{Name = "bool"})
			result[2] = makeSubProp(prop,".Y",{Name = "bool"})
			result[3] = makeSubProp(prop,".Z",{Name = "bool"})
		end

		if prop.Name == "SoundId" and prop.Class == "Sound" then
			result[1] = Properties.SoundPreviewProp
		end

		if not prop.IsAttribute then
			Properties.SubPropCache[prop] = result
		end

		return result
	end

	Properties.Update = function()
		table.clear(viewList)

		local nameWidthCache = Properties.NameWidthCache
		local lastCategory
		local count = 1
		local maxWidth,maxDepth = 0,1

		local textServ = service.TextService
		local getTextSize = textServ.GetTextSize
		local font = Enum.Font.SourceSans
		local size = Vector2.new(math.huge,20)
		local stringSplit = string.split
		local entryIndent = Properties.EntryIndent
		local isFirstScaleType = Settings.Properties.ScaleType == 0
		local find,lower = string.find,string.lower
		local searchText = (#Properties.SearchText > 0 and lower(Properties.SearchText))

		local function recur(props,depth)
			for i = 1,#props do
				local prop = props[i]
				local propName = prop.Name
				local subName = prop.SubName
				local category = prop.Category

				local visible
				if searchText and depth == 1 then
					if find(lower(propName),searchText,1,true) then
						visible = true
					end
				else
					visible = true
				end

				if visible and lastCategory ~= category then
					viewList[count] = {CategoryName = category}
					count = count + 1
					lastCategory = category
				end

				if (expanded["CAT_"..category] and visible) or prop.SpecialRow then
					if depth > 1 then prop.Depth = depth if depth > maxDepth then maxDepth = depth end end

					if isFirstScaleType then
						local nameArr = subName and stringSplit(subName,".")
						local displayName = prop.DisplayName or (nameArr and nameArr[#nameArr]) or propName

						local nameWidth = nameWidthCache[displayName]
						if not nameWidth then nameWidth = getTextSize(textServ,displayName,14,font,size).X nameWidthCache[displayName] = nameWidth end

						local totalWidth = nameWidth + entryIndent*depth
						if totalWidth > maxWidth then
							maxWidth = totalWidth
						end
					end

					viewList[count] = prop
					count = count + 1

					local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
					if expanded[fullName] then
						local nextDepth = depth+1
						local expandedProps = Properties.GetExpandedProps(prop)
						if #expandedProps > 0 then
							recur(expandedProps,nextDepth)
						end
					end
				end
			end
		end
		recur(props,1)

		inputProp = nil
		Properties.ViewWidth = maxWidth + 9 + Properties.EntryOffset
		Properties.UpdateView()
	end

	Properties.NewPropEntry = function(index)
		local newEntry = Properties.EntryTemplate:Clone()
		local nameFrame = newEntry.NameFrame
		local valueFrame = newEntry.ValueFrame
		local newCheckbox = Lib.Checkbox.new(1)
		newCheckbox.Gui.Position = UDim2.new(0,6,0.5,-9)
		newCheckbox.Gui.Parent = valueFrame
		newCheckbox.OnInput:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			if prop.ValueType.Name == "PhysicalProperties" then
				Properties.SetProp(prop,newCheckbox.Toggled and true or nil)
			else
				Properties.SetProp(prop,newCheckbox.Toggled)
			end
		end)
		checkboxes[index] = newCheckbox

		local iconFrame = Main.MiscIcons:GetLabel()
		iconFrame.Position = UDim2.new(0,2,0.5,-8)
		iconFrame.Parent = newEntry.ValueFrame.RightButton

		newEntry.Position = UDim2.new(0,0,0,ROW_H*(index-1))

		nameFrame.Expand.InputBegan:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

			Main.MiscIcons:DisplayByKey(newEntry.NameFrame.Expand.Icon, expanded[fullName] and "Collapse_Over" or "Expand_Over")
		end)

		nameFrame.Expand.InputEnded:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

			Main.MiscIcons:DisplayByKey(newEntry.NameFrame.Expand.Icon, expanded[fullName] and "Collapse" or "Expand")
		end)

		nameFrame.Expand.MouseButton1Down:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")
			if not prop.CategoryName and not Properties.ExpandableTypes[prop.ValueType and prop.ValueType.Name] and not Properties.ExpandableProps[fullName] then return end

			expanded[fullName] = not expanded[fullName]
			Properties.Update()
			Properties.Refresh()
		end)

		nameFrame.PropName.InputBegan:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement and not nameFrame.PropName.TextFits then
				local fullNameFrame = Properties.FullNameFrame	
				local nameArr = string.split(prop.Class.."."..prop.Name..(prop.SubName or ""),".")
				local dispName = prop.DisplayName or nameArr[#nameArr]
				local sizeX = service.TextService:GetTextSize(dispName,14,Enum.Font.SourceSans,Vector2.new(math.huge,20)).X

				fullNameFrame.TextLabel.Text = dispName
				--fullNameFrame.Position = UDim2.new(0,Properties.EntryIndent*(prop.Depth or 1) + Properties.EntryOffset,0,23*(index-1))
				fullNameFrame.Size = UDim2.new(0,sizeX + 4,0,22)
				fullNameFrame.Visible = true
				Properties.FullNameFrameIndex = index
				Properties.FullNameFrameAttach.SetData(fullNameFrame, {Target = nameFrame})
				Properties.FullNameFrameAttach.Enable()
			end
		end)

		nameFrame.PropName.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement and Properties.FullNameFrameIndex == index then
				Properties.FullNameFrame.Visible = false
				Properties.FullNameFrameAttach.Disable()
			end
		end)

		valueFrame.ValueBox.MouseButton1Down:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.SetInputProp(prop,index)
		end)

		valueFrame.ColorButton.MouseButton1Down:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.SetInputProp(prop,index,"color")
		end)

		valueFrame.RightButton.MouseButton1Click:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
			local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))

			if fullName == inputFullName and inputProp.ValueType.Category == "Class" then
				inputProp = nil
				Properties.SetProp(prop,nil)
			else
				Properties.SetInputProp(prop,index,"right")
			end
		end)

		nameFrame.ToggleAttributes.MouseButton1Click:Connect(function()
			Settings.Properties.ShowAttributes = not Settings.Properties.ShowAttributes
			Properties.ShowExplorerProps()
		end)

		newEntry.RowButton.MouseButton1Click:Connect(function()
			Properties.DisplayAddAttributeWindow()
		end)

		newEntry.EditAttributeButton.MouseButton1Down:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.DisplayAttributeContext(prop)
		end)

		valueFrame.SoundPreview.ControlButton.MouseButton1Click:Connect(function()
			if Properties.PreviewSound and Properties.PreviewSound.Playing then
				Properties.SetSoundPreview(false)
			else
				local soundObj = Properties.FindFirstObjWhichIsA("Sound")
				if soundObj then Properties.SetSoundPreview(soundObj) end
			end
		end)

		valueFrame.SoundPreview.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

			local releaseEvent,mouseEvent
			releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
				releaseEvent:Disconnect()
				mouseEvent:Disconnect()
			end)

			local timeLine = newEntry.ValueFrame.SoundPreview.TimeLine
			local soundObj = Properties.FindFirstObjWhichIsA("Sound")
			if soundObj then Properties.SetSoundPreview(soundObj,true) end

			local function update(input)
				local sound = Properties.PreviewSound
				if not sound or sound.TimeLength == 0 then return end

				local mouseX = input.Position.X
				local timeLineSize = timeLine.AbsoluteSize
				local relaX = mouseX - timeLine.AbsolutePosition.X

				if timeLineSize.X <= 1 then return end
				if relaX < 0 then relaX = 0 elseif relaX >= timeLineSize.X then relaX = timeLineSize.X-1 end

				local perc = (relaX/(timeLineSize.X-1))
				sound.TimePosition = perc*sound.TimeLength
				timeLine.Slider.Position = UDim2.new(perc,-4,0,-8)
			end
			update(input)

			mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement then
					update(input)
				end
			end)
		end)

		newEntry.Parent = propsFrame

		return {
			Gui = newEntry,
			GuiElems = {
				NameFrame = nameFrame,
				ValueFrame = valueFrame,
				PropName = nameFrame.PropName,
				ValueBox = valueFrame.ValueBox,
				Expand = nameFrame.Expand,
				ColorButton = valueFrame.ColorButton,
				ColorPreview = valueFrame.ColorButton.ColorPreview,
				Gradient = valueFrame.ColorButton.ColorPreview.UIGradient,
				EnumArrow = valueFrame.EnumArrow,
				Checkbox = valueFrame.Checkbox,
				RightButton = valueFrame.RightButton,
				RightButtonIcon = iconFrame,
				RowButton = newEntry.RowButton,
				EditAttributeButton = newEntry.EditAttributeButton,
				ToggleAttributes = nameFrame.ToggleAttributes,
				SoundPreview = valueFrame.SoundPreview,
				SoundPreviewSlider = valueFrame.SoundPreview.TimeLine.Slider
			}
		}
	end

	Properties.GetSoundPreviewEntry = function()
		for i = 1,#viewList do
			if viewList[i] == Properties.SoundPreviewProp then
				return propEntries[i - Properties.Index]
			end
		end
	end

	Properties.SetSoundPreview = function(soundObj,noplay)
		local sound = Properties.PreviewSound
		if not sound then
			sound = Instance.new("Sound")
			sound.Name = "Preview"
			sound.Paused:Connect(function()
				local entry = Properties.GetSoundPreviewEntry()
				if entry then Main.MiscIcons:DisplayByKey(entry.GuiElems.SoundPreview.ControlButton.Icon, "Play") end
			end)
			sound.Resumed:Connect(function() Properties.Refresh() end)
			sound.Ended:Connect(function()
				local entry = Properties.GetSoundPreviewEntry()
				if entry then entry.GuiElems.SoundPreviewSlider.Position = UDim2.new(0,-4,0,-8) end
				Properties.Refresh()
			end)
			sound.Parent = window.Gui
			Properties.PreviewSound = sound
		end

		if not soundObj then
			sound:Pause()
		else
			local newId = sound.SoundId ~= soundObj.SoundId
			sound.SoundId = soundObj.SoundId
			sound.PlaybackSpeed = soundObj.PlaybackSpeed
			sound.Volume = soundObj.Volume
			if newId then sound.TimePosition = 0 end
			if not noplay then sound:Resume() end

			coroutine.wrap(function()
				local previewTime = tick()
				Properties.SoundPreviewTime = previewTime
				while previewTime == Properties.SoundPreviewTime and sound.Playing do
					local entry = Properties.GetSoundPreviewEntry()
					if entry then
						local tl = sound.TimeLength
						local perc = sound.TimePosition/(tl == 0 and 1 or tl)
						entry.GuiElems.SoundPreviewSlider.Position = UDim2.new(perc,-4,0,-8)
					end
					Lib.FastWait()
				end
			end)()
			Properties.Refresh()
		end
	end

	Properties.DisplayAttributeContext = function(prop)
		local context = Properties.AttributeContext
		if not context then
			context = Lib.ContextMenu.new()
			context.Iconless = true
			context.Width = 80
			Properties.AttributeContext = context
		end
		context:Clear()

		context:Add({Name = "Edit", OnClick = function()
			Properties.DisplayAddAttributeWindow(prop)
		end})
		context:Add({Name = "Delete", OnClick = function()
			Properties.SetProp(prop,nil,true)
			Properties.ShowExplorerProps()
		end})

		context:Show()
	end

	Properties.DisplayAddAttributeWindow = function(editAttr)
		local win = Properties.AddAttributeWindow
		if not win then
			win = Lib.Window.new()
			win.Alignable = false
			win.Resizable = false
			win:SetTitle("Add Attribute")
			win:SetSize(280, 178)

			local saveButton = Lib.Button.new()
			local nameLabel = Lib.Label.new()
			nameLabel.Text = "Name"
			nameLabel.Position = UDim2.new(0,14,0,14)
			nameLabel.Size = UDim2.new(0,56,0,26)
			win:Add(nameLabel)

			local nameBox = Lib.ViewportTextBox.new()
			nameBox.Position = UDim2.new(0,74,0,14)
			nameBox.Size = UDim2.new(1,-88,0,26)
			win:Add(nameBox,"NameBox")
			nameBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
				saveButton:SetDisabled(#nameBox:GetText() == 0)
			end)

			local typeLabel = Lib.Label.new()
			typeLabel.Text = "Type"
			typeLabel.Position = UDim2.new(0,14,0,48)
			typeLabel.Size = UDim2.new(0,56,0,26)
			win:Add(typeLabel)

			local typeChooser = Lib.DropDown.new()
			typeChooser.CanBeEmpty = false
			typeChooser.Position = UDim2.new(0,74,0,48)
			typeChooser.Size = UDim2.new(1,-88,0,26)
			typeChooser:SetOptions(Properties.AllowedAttributeTypes)
			win:Add(typeChooser,"TypeChooser")

			local errorLabel = Lib.Label.new()
			errorLabel.Text = ""
			errorLabel.Position = UDim2.new(0,14,1,-62)
			errorLabel.Size = UDim2.new(1,-28,0,18)
			errorLabel.TextColor3 = UI.Colors.Danger
			win.ErrorLabel = errorLabel
			win:Add(errorLabel,"Error")

			local cancelButton = Lib.Button.new()
			cancelButton.Text = "Cancel"
			cancelButton.Position = UDim2.new(1,-128,1,-38)
			cancelButton.Size = UDim2.new(0,114,0,28)
			cancelButton.OnClick:Connect(function()
				win:Close()
			end)
			win:Add(cancelButton)

			saveButton.Text = "Save"
			saveButton.Position = UDim2.new(0,14,1,-38)
			saveButton.Size = UDim2.new(0,114,0,28)
			saveButton.Gui.BackgroundColor3 = UI.Colors.Accent
			saveButton.Gui.TextColor3 = UI.Colors.TextBright
			saveButton.OnClick:Connect(function()
				local name = nameBox:GetText()
				if #name > 100 then
					errorLabel.Text = "Error: Name over 100 chars"
					return
				elseif name:sub(1,3) == "RBX" then
					errorLabel.Text = "Error: Name begins with 'RBX'"
					return
				end

				local typ = typeChooser.Selected
				local valType = {Name = Properties.TypeNameConvert[typ] or typ, Category = "DataType"}
				local attrProp = {IsAttribute = true, Name = "ATTR_"..name, AttributeName = name, DisplayName = name, Class = "Instance", ValueType = valType, Category = "Attributes", Tags = {}}

				Settings.Properties.ShowAttributes = true
				Properties.SetProp(attrProp,Properties.DefaultPropValue[valType.Name],true,Properties.EditingAttribute)
				Properties.ShowExplorerProps()
				win:Close()
			end)
			win:Add(saveButton,"SaveButton")

			Properties.AddAttributeWindow = win
		end

		Properties.EditingAttribute = editAttr
		win:SetTitle(editAttr and "Edit Attribute "..editAttr.AttributeName or "Add Attribute")
		win.Elements.Error.Text = ""
		win.Elements.NameBox:SetText("")
		win.Elements.SaveButton:SetDisabled(true)
		win.Elements.TypeChooser:SetSelected(1)
		win:Show()
	end

	Properties.IsTextEditable = function(prop)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		return typeName ~= "bool" and typeData.Category ~= "Enum" and typeData.Category ~= "Class" and typeName ~= "BrickColor"
	end

	Properties.DisplayEnumDropdown = function(entryIndex)
		local context = Properties.EnumContext
		if not context then
			context = Lib.ContextMenu.new()
			context.Iconless = true
			context.MaxHeight = 200
			context.ReverseYOffset = 22
			Properties.EnumContext = context
			Properties.EnumDropdown = context
		end

		if not inputProp or inputProp.ValueType.Category ~= "Enum" then return end
		local prop = inputProp

		local entry = propEntries[entryIndex]
		local valueFrame = entry.GuiElems.ValueFrame

		local enum = Enum[prop.ValueType.Name]
		if not enum then return end

		local sorted = {}
		for name,enum in next,enum:GetEnumItems() do
			sorted[#sorted+1] = enum
		end
		table.sort(sorted,function(a,b) return a.Name < b.Name end)

		context:Clear()

		local function onClick(name)
			if prop ~= inputProp then return end

			local enumItem = enum[name]
			inputProp = nil
			Properties.SetProp(prop,enumItem)
		end

		for i = 1,#sorted do
			local enumItem = sorted[i]
			context:Add({Name = enumItem.Name, OnClick = onClick})
		end

		context.Width = valueFrame.AbsoluteSize.X
		context:Show(valueFrame.AbsolutePosition.X, valueFrame.AbsolutePosition.Y + 22)
	end

	Properties.DisplayBrickColorEditor = function(prop,entryIndex,col)
		local editor = Properties.BrickColorEditor
		if not editor then
			editor = Lib.BrickColorPicker.new()
			editor.Gui.DisplayOrder = Main.DisplayOrders.Menu
			editor.ReverseYOffset = 22

			editor.OnSelect:Connect(function(col)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "BrickColor" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,BrickColor.new(col))
			end)

			editor.OnMoreColors:Connect(function() -- TODO: Special Case BasePart.BrickColor to BasePart.Color
				editor:Close()
				local colProp
				for i,v in pairs(API.Classes.BasePart.Properties) do
					if v.Name == "Color" then
						colProp = v
						break
					end
				end
				Properties.DisplayColorEditor(colProp,editor.SavedColor.Color)
			end)

			Properties.BrickColorEditor = editor
		end

		local entry = propEntries[entryIndex]
		local valueFrame = entry.GuiElems.ValueFrame

		editor.CurrentProp = prop
		editor.SavedColor = col
		if prop and prop.Class == "BasePart" and prop.Name == "BrickColor" then
			editor:SetMoreColorsVisible(true)
		else
			editor:SetMoreColorsVisible(false)
		end
		editor:Show(valueFrame.AbsolutePosition.X, valueFrame.AbsolutePosition.Y + 22)
	end

	Properties.DisplayColorEditor = function(prop,col)
		local editor = Properties.ColorEditor
		if not editor then
			editor = Lib.ColorPicker.new()

			editor.OnSelect:Connect(function(col)
				if not editor.CurrentProp then return end
				local typeName = editor.CurrentProp.ValueType.Name
				if typeName ~= "Color3" and typeName ~= "BrickColor" then return end

				local colVal = (typeName == "Color3" and col or BrickColor.new(col))

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,colVal)
			end)

			Properties.ColorEditor = editor
		end

		editor.CurrentProp = prop
		if col then
			editor:SetColor(col)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetColor(firstVal) end
		end
		editor:Show()
	end

	Properties.DisplayNumberSequenceEditor = function(prop,seq)
		local editor = Properties.NumberSequenceEditor
		if not editor then
			editor = Lib.NumberSequenceEditor.new()

			editor.OnSelect:Connect(function(val)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "NumberSequence" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,val)
			end)

			Properties.NumberSequenceEditor = editor
		end

		editor.CurrentProp = prop
		if seq then
			editor:SetSequence(seq)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetSequence(firstVal) end
		end
		editor:Show()
	end

	Properties.DisplayColorSequenceEditor = function(prop,seq)
		local editor = Properties.ColorSequenceEditor
		if not editor then
			editor = Lib.ColorSequenceEditor.new()

			editor.OnSelect:Connect(function(val)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "ColorSequence" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,val)
			end)

			Properties.ColorSequenceEditor = editor
		end

		editor.CurrentProp = prop
		if seq then
			editor:SetSequence(seq)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetSequence(firstVal) end
		end
		editor:Show()
	end

	Properties.GetFirstPropVal = function(prop)
		local first = Properties.FindFirstObjWhichIsA(prop.Class)
		if first then
			return Properties.GetPropVal(prop,first)
		end
	end

	Properties.GetPropVal = function(prop,obj)
		if prop.MultiType then return "<Multiple Types>" end
		if not obj then return end

		local propVal
		if prop.IsAttribute then
			propVal = getAttribute(obj,prop.AttributeName)
			if propVal == nil then return nil end

			local typ = typeof(propVal)
			local currentType = Properties.TypeNameConvert[typ] or typ
			if prop.RootType then
				if prop.RootType.Name ~= currentType then
					return nil
				end
			elseif prop.ValueType.Name ~= currentType then
				return nil
			end
		else
			local okRead, valRead = pcall(indexProp, obj, prop.Name)
			if not okRead then return nil end
			propVal = valRead
		end
		if prop.SubName then
			local indexes = prop._SubIndexes
			if not indexes then
				indexes = string.split(prop.SubName,".")
				prop._SubIndexes = indexes
			end
			for i = 1,#indexes do
				local indexName = indexes[i]
				if #indexName > 0 and propVal then
					propVal = propVal[indexName]
				end
			end
		end

		return propVal
	end

	Properties.SelectObject = function(obj)
		if inputProp and inputProp.ValueType.Category == "Class" then
			local prop = inputProp
			inputProp = nil

			if isa(obj,prop.ValueType.Name) then
				Properties.SetProp(prop,obj)
			else
				Properties.Refresh()
			end

			return true
		end

		return false
	end

	Properties.DisplayProp = function(prop,entryIndex)
		local propName = prop.Name
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local tags = prop.Tags
		local gName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local propObj = autoUpdateObjs[gName]
		local entryData = propEntries[entryIndex]
		local UDim2 = UDim2

		local guiElems = entryData.GuiElems
		local valueFrame = guiElems.ValueFrame
		local valueBox = guiElems.ValueBox
		local colorButton = guiElems.ColorButton
		local colorPreview = guiElems.ColorPreview
		local gradient = guiElems.Gradient
		local enumArrow = guiElems.EnumArrow
		local checkbox = guiElems.Checkbox
		local rightButton = guiElems.RightButton
		local soundPreview = guiElems.SoundPreview

		local propVal = Properties.GetPropVal(prop,propObj)
		local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))

		local offset = 8
		local endOffset = 10

		-- Offsetting the ValueBox for ValueType specific buttons
		if (typeName == "Color3" or typeName == "BrickColor" or typeName == "ColorSequence") then
			colorButton.Visible = true
			enumArrow.Visible = false
			if propVal then
				gradient.Color = (typeName == "Color3" and ColorSequence.new(propVal)) or (typeName == "BrickColor" and ColorSequence.new(propVal.Color)) or propVal
			else
				gradient.Color = ColorSequence.new(Color3.new(1,1,1))
			end
			colorPreview.BorderColor3 = (typeName == "ColorSequence" and Color3.new(1,1,1) or Color3.new(0,0,0))
			offset = 28
			endOffset = 34 + (typeName == "ColorSequence" and 22 or 0)
		elseif typeData.Category == "Enum" then
			colorButton.Visible = false
			enumArrow.Visible = not prop.Tags.ReadOnly
			endOffset = 28
		elseif (gName == inputFullName and typeData.Category == "Class") or typeName == "NumberSequence" then
			colorButton.Visible = false
			enumArrow.Visible = false
			endOffset = 32
		else
			colorButton.Visible = false
			enumArrow.Visible = false
		end

		valueBox.Position = UDim2.new(0,offset,0,0)
		valueBox.Size = UDim2.new(1,-endOffset,1,0)

		-- Right button
		if inputFullName == gName and typeData.Category == "Class" then
			Main.MiscIcons:DisplayByKey(guiElems.RightButtonIcon, "Delete")
			guiElems.RightButtonIcon.Visible = true
			rightButton.Text = ""
			rightButton.Visible = true
		elseif typeName == "NumberSequence" or typeName == "ColorSequence" then
			guiElems.RightButtonIcon.Visible = false
			rightButton.Text = "..."
			rightButton.Visible = true
		else
			rightButton.Visible = false
		end

		-- Displays the correct ValueBox for the ValueType, and sets it to the prop value
		if typeName == "bool" or typeName == "PhysicalProperties" then
			valueBox.Visible = false
			checkbox.Visible = true
			soundPreview.Visible = false
			checkboxes[entryIndex].Disabled = tags.ReadOnly
			if typeName == "PhysicalProperties" and autoUpdateObjs[gName] then
				checkboxes[entryIndex]:SetState(propVal and true or false)
			else
				checkboxes[entryIndex]:SetState(propVal)
			end
		elseif typeName == "SoundPlayer" then
			valueBox.Visible = false
			checkbox.Visible = false
			soundPreview.Visible = true
			local playing = Properties.PreviewSound and Properties.PreviewSound.Playing
			Main.MiscIcons:DisplayByKey(soundPreview.ControlButton.Icon, playing and "Pause" or "Play")
		else
			valueBox.Visible = true
			checkbox.Visible = false
			soundPreview.Visible = false

			if propVal ~= nil then
				if typeName == "Color3" then
					valueBox.Text = "["..Lib.ColorToBytes(propVal).."]"
				elseif typeData.Category == "Enum" then
					valueBox.Text = propVal.Name
				elseif Properties.RoundableTypes[typeName] and Settings.Properties.NumberRounding then
					local roundDigits = Settings.Properties.NumberRounding
					local fmt = "%." .. tostring(roundDigits) .. "f"
					local rawStr = Properties.ValueToString(prop,propVal)
					valueBox.Text = rawStr:gsub("-?%d+%.%d+",function(num)
						return tostring(tonumber(fmt:format(num)))
					end)
				else
					valueBox.Text = Properties.ValueToString(prop,propVal)
				end
			else
				valueBox.Text = ""
			end

			valueBox.TextColor3 = tags.ReadOnly and UI.Colors.TextMuted or UI.Colors.Text
		end
	end

	Properties.Refresh = function()
		local maxEntries = math.max(math.floor(propsFrame.AbsoluteSize.Y / ROW_H),0)	
		local maxX = propsFrame.AbsoluteSize.X
		local valueWidth = math.max(Properties.MinInputWidth,maxX-Properties.ViewWidth)
		local inputPropVisible = false
		local isa = game.IsA
		local UDim2 = UDim2
		local stringSplit = string.split
		local scaleType = Settings.Properties.ScaleType
		local NAME_SPLIT = 0.44

		-- Clear connections
		for i = 1,#propCons do
			propCons[i]:Disconnect()
		end
		table.clear(propCons)

		-- Hide full name viewer
		Properties.FullNameFrame.Visible = false
		Properties.FullNameFrameAttach.Disable()

		for i = 1,maxEntries do
			local entryData = propEntries[i]
			if not propEntries[i] then entryData = Properties.NewPropEntry(i) propEntries[i] = entryData end

			local entry = entryData.Gui
			local guiElems = entryData.GuiElems
			local nameFrame = guiElems.NameFrame
			local propNameLabel = guiElems.PropName
			local valueFrame = guiElems.ValueFrame
			local expand = guiElems.Expand
			local valueBox = guiElems.ValueBox
			local propNameBox = guiElems.PropName
			local rightButton = guiElems.RightButton
			local editAttributeButton = guiElems.EditAttributeButton
			local toggleAttributes = guiElems.ToggleAttributes

			local prop = viewList[i + Properties.Index]
			if prop then
				local entryXOffset = (scaleType == 0 and scrollH.Index or 0)
				entry.Visible = true
				entry.Position = UDim2.new(0,-entryXOffset,0,ROW_H*(i-1))
				entry.Size = UDim2.new(scaleType == 0 and 0 or 1, scaleType == 0 and Properties.ViewWidth + valueWidth or 0,0,ROW_H)

				if prop.SpecialRow then
					if prop.SpecialRow == "AddAttribute" then
						nameFrame.Visible = false
						valueFrame.Visible = false
						guiElems.RowButton.Visible = true
						entry.BackgroundColor3 = UI.Colors.Surface1
					end
				else
					-- Revert special row stuff
					nameFrame.Visible = true
					guiElems.RowButton.Visible = false

					local depth = Properties.EntryIndent*(prop.Depth or 1)
					local leftOffset = depth + Properties.EntryOffset
					nameFrame.Position = UDim2.new(0,leftOffset,0,0)
					propNameLabel.Size = UDim2.new(1,-8,1,0)

					local gName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

					if prop.CategoryName then
						entry.BackgroundColor3 = UI.Colors.Surface2
						valueFrame.Visible = false

						propNameBox.Text = prop.CategoryName
						propNameBox.FontFace = UI.F_BOLD
						propNameBox.TextSize = 12
						expand.Visible = true
						propNameBox.TextColor3 = UI.Colors.Text
						nameFrame.BackgroundTransparency = 1
						nameFrame.Size = UDim2.new(1,-leftOffset,1,0)
						editAttributeButton.Visible = false

						local showingAttrs = Settings.Properties.ShowAttributes
						toggleAttributes.Position = UDim2.new(1,-96,0,0)
						toggleAttributes.Text = (showingAttrs and "Attributes: ON" or "Attributes: OFF")
						toggleAttributes.TextColor3 = showingAttrs and UI.Colors.Accent or UI.Colors.TextMuted
						toggleAttributes.Visible = (prop.CategoryName == "Attributes")
					else
						local propName = prop.Name
						local typeData = prop.ValueType
						local typeName = typeData.Name
						local tags = prop.Tags
						local propObj = autoUpdateObjs[gName]

						local attributeOffset = (prop.IsAttribute and 24 or 0)
						editAttributeButton.Visible = (prop.IsAttribute and not prop.RootType)
						toggleAttributes.Visible = false

						-- Moving around the frames
						if scaleType == 0 then
							nameFrame.Size = UDim2.new(0,Properties.ViewWidth - leftOffset - 1,1,0)
							valueFrame.Position = UDim2.new(0,Properties.ViewWidth,0,0)
							valueFrame.Size = UDim2.new(0,valueWidth - attributeOffset,1,0)
						else
							nameFrame.Size = UDim2.new(NAME_SPLIT,-leftOffset - 2,1,0)
							valueFrame.Position = UDim2.new(NAME_SPLIT,0,0,0)
							valueFrame.Size = UDim2.new(1 - NAME_SPLIT,-attributeOffset,1,0)
						end

						local nameArr = stringSplit(gName,".")
						propNameBox.Text = prop.DisplayName or nameArr[#nameArr]
						propNameBox.FontFace = UI.F_SEMI
						propNameBox.TextSize = 12
						entry.BackgroundColor3 = ((i % 2) == 0) and UI.Colors.Surface1Alt or UI.Colors.Surface1
						valueFrame.Visible = true

						expand.Visible = typeData.Category == "DataType" and Properties.ExpandableTypes[typeName] or Properties.ExpandableProps[gName]
						propNameBox.TextColor3 = tags.ReadOnly and UI.Colors.TextMuted or UI.Colors.Text

						-- Display property value
						Properties.DisplayProp(prop,i)
						if propObj then
							if prop.IsAttribute then
								local okSig, sig = pcall(getAttributeChangedSignal, propObj, prop.AttributeName)
								if okSig and sig then
									propCons[#propCons+1] = sig:Connect(function()
										scheduleDisplayProp(prop,i)
									end)
								end
							else
								local okSig, sig = pcall(getPropChangedSignal, propObj, propName)
								if okSig and sig then
									propCons[#propCons+1] = sig:Connect(function()
										scheduleDisplayProp(prop,i)
									end)
								end
							end
						end

						-- Position and resize Input Box
						local beforeVisible = valueBox.Visible
						local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))
						if gName == inputFullName then
							nameFrame.BackgroundColor3 = UI.Colors.AccentSoft
							nameFrame.BackgroundTransparency = 0
							if typeData.Category == "Class" or typeData.Category == "Enum" or typeName == "BrickColor" then
								valueFrame.BackgroundColor3 = UI.Colors.Surface0
								valueFrame.BackgroundTransparency = 0
								valueBox.Visible = true
							else
								inputPropVisible = true
								local scale = (scaleType == 0 and 0 or NAME_SPLIT)
								local offset = (scaleType == 0 and Properties.ViewWidth-scrollH.Index or 4)
								local endOffset = 6

								if typeName == "Color3" or typeName == "ColorSequence" then
									offset = offset + 24
								end

								if typeName == "NumberSequence" or typeName == "ColorSequence" then
									endOffset = 26
								end

								inputBox.Position = UDim2.new(scale,offset,0,entry.Position.Y.Offset + 2)
								inputBox.Size = UDim2.new(1-scale,-offset-endOffset-attributeOffset,0,ROW_H - 4)
								inputBox.Visible = true
								valueBox.Visible = false
							end
						else
							nameFrame.BackgroundColor3 = UI.Colors.Surface2
							nameFrame.BackgroundTransparency = 1
							valueFrame.BackgroundColor3 = UI.Colors.Surface2
							valueFrame.BackgroundTransparency = 1
							valueBox.Visible = beforeVisible
						end
					end

					-- Expand
					if prop.CategoryName or Properties.ExpandableTypes[prop.ValueType and prop.ValueType.Name] or Properties.ExpandableProps[gName] then
						if Lib.CheckMouseInGui(expand) then
							Main.MiscIcons:DisplayByKey(expand.Icon, expanded[gName] and "Collapse_Over" or "Expand_Over")
						else
							Main.MiscIcons:DisplayByKey(expand.Icon, expanded[gName] and "Collapse" or "Expand")
						end
						expand.Visible = true
					else
						expand.Visible = false
					end
				end
				entry.Visible = true
			else
				entry.Visible = false
			end
		end

		if not inputPropVisible then
			inputBox.Visible = false
		end

		for i = maxEntries+1,#propEntries do
			propEntries[i].Gui:Destroy()
			propEntries[i] = nil
			checkboxes[i] = nil
		end
	end

	Properties.SetProp = function(prop,val,noupdate,prevAttribute)
		local sList = Explorer.Selection.List
		local propName = prop.Name
		local subName = prop.SubName
		local propClass = prop.Class
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local attributeName = prop.AttributeName
		local rootTypeData = prop.RootType
		local rootTypeName = rootTypeData and rootTypeData.Name
		local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local Vector3 = Vector3

		for i = 1,#sList do
			local node = sList[i]
			local obj = node.Obj

			if isa(obj,propClass) then
				pcall(function()
					local setVal = val
					local root
					if prop.IsAttribute then
						root = getAttribute(obj,attributeName)
					else
						root = obj[propName]
					end

					if prevAttribute then
						if prevAttribute.ValueType.Name == typeName then
							setVal = getAttribute(obj,prevAttribute.AttributeName) or setVal
						end
						setAttribute(obj,prevAttribute.AttributeName,nil)
					end

					if rootTypeName then
						if rootTypeName == "Vector2" then
							setVal = Vector2.new((subName == ".X" and setVal) or root.X, (subName == ".Y" and setVal) or root.Y)
						elseif rootTypeName == "Vector3" then
							setVal = Vector3.new((subName == ".X" and setVal) or root.X, (subName == ".Y" and setVal) or root.Y, (subName == ".Z" and setVal) or root.Z)
						elseif rootTypeName == "UDim" then
							setVal = UDim.new((subName == ".Scale" and setVal) or root.Scale, (subName == ".Offset" and setVal) or root.Offset)
						elseif rootTypeName == "UDim2" then
							local rootX,rootY = root.X,root.Y
							local X_UDim = (subName == ".X" and setVal) or UDim.new((subName == ".X.Scale" and setVal) or rootX.Scale, (subName == ".X.Offset" and setVal) or rootX.Offset)
							local Y_UDim = (subName == ".Y" and setVal) or UDim.new((subName == ".Y.Scale" and setVal) or rootY.Scale, (subName == ".Y.Offset" and setVal) or rootY.Offset)
							setVal = UDim2.new(X_UDim,Y_UDim)
						elseif rootTypeName == "CFrame" then
							local rootPos,rootRight,rootUp,rootLook = root.Position,root.RightVector,root.UpVector,root.LookVector
							local pos = (subName == ".Position" and setVal) or Vector3.new((subName == ".Position.X" and setVal) or rootPos.X, (subName == ".Position.Y" and setVal) or rootPos.Y, (subName == ".Position.Z" and setVal) or rootPos.Z)
							local rightV = (subName == ".RightVector" and setVal) or Vector3.new((subName == ".RightVector.X" and setVal) or rootRight.X, (subName == ".RightVector.Y" and setVal) or rootRight.Y, (subName == ".RightVector.Z" and setVal) or rootRight.Z)
							local upV = (subName == ".UpVector" and setVal) or Vector3.new((subName == ".UpVector.X" and setVal) or rootUp.X, (subName == ".UpVector.Y" and setVal) or rootUp.Y, (subName == ".UpVector.Z" and setVal) or rootUp.Z)
							local lookV = (subName == ".LookVector" and setVal) or Vector3.new((subName == ".LookVector.X" and setVal) or rootLook.X, (subName == ".LookVector.Y" and setVal) or rootLook.Y, (subName == ".LookVector.Z" and setVal) or rootLook.Z)
							setVal = CFrame.fromMatrix(pos,rightV,upV,-lookV)
						elseif rootTypeName == "Rect" then
							local rootMin,rootMax = root.Min,root.Max
							local min = Vector2.new((subName == ".Min.X" and setVal) or rootMin.X, (subName == ".Min.Y" and setVal) or rootMin.Y)
							local max = Vector2.new((subName == ".Max.X" and setVal) or rootMax.X, (subName == ".Max.Y" and setVal) or rootMax.Y)
							setVal = Rect.new(min,max)
						elseif rootTypeName == "PhysicalProperties" then
							local rootProps = PhysicalProperties.new(obj.Material)
							local density = (subName == ".Density" and setVal) or (root and root.Density) or rootProps.Density
							local friction = (subName == ".Friction" and setVal) or (root and root.Friction) or rootProps.Friction
							local elasticity = (subName == ".Elasticity" and setVal) or (root and root.Elasticity) or rootProps.Elasticity
							local frictionWeight = (subName == ".FrictionWeight" and setVal) or (root and root.FrictionWeight) or rootProps.FrictionWeight
							local elasticityWeight = (subName == ".ElasticityWeight" and setVal) or (root and root.ElasticityWeight) or rootProps.ElasticityWeight
							setVal = PhysicalProperties.new(density,friction,elasticity,frictionWeight,elasticityWeight)
						elseif rootTypeName == "Ray" then
							local rootOrigin,rootDirection = root.Origin,root.Direction
							local origin = (subName == ".Origin" and setVal) or Vector3.new((subName == ".Origin.X" and setVal) or rootOrigin.X, (subName == ".Origin.Y" and setVal) or rootOrigin.Y, (subName == ".Origin.Z" and setVal) or rootOrigin.Z)
							local direction = (subName == ".Direction" and setVal) or Vector3.new((subName == ".Direction.X" and setVal) or rootDirection.X, (subName == ".Direction.Y" and setVal) or rootDirection.Y, (subName == ".Direction.Z" and setVal) or rootDirection.Z)
							setVal = Ray.new(origin,direction)
						elseif rootTypeName == "Faces" then
							local faces = {}
							local faceList = {"Back","Bottom","Front","Left","Right","Top"}
							for _,face in pairs(faceList) do
								local val
								if subName == "."..face then
									val = setVal
								else
									val = root[face]
								end
								if val then faces[#faces+1] = Enum.NormalId[face] end
							end
							setVal = Faces.new(unpack(faces))
						elseif rootTypeName == "Axes" then
							local axes = {}
							local axesList = {"X","Y","Z"}
							for _,axe in pairs(axesList) do
								local val
								if subName == "."..axe then
									val = setVal
								else
									val = root[axe]
								end
								if val then axes[#axes+1] = Enum.Axis[axe] end
							end
							setVal = Axes.new(unpack(axes))
						elseif rootTypeName == "NumberRange" then
							setVal = NumberRange.new(subName == ".Min" and setVal or root.Min, subName == ".Max" and setVal or root.Max)
						end
					end

					if typeName == "PhysicalProperties" and setVal then
						setVal = root or PhysicalProperties.new(obj.Material)
					end

					if prop.IsAttribute then
						setAttribute(obj,attributeName,setVal)
					else
						obj[propName] = setVal
					end
				end)
			end
		end

		if not noupdate then
			Properties.ComputeConflicts(prop)
		end
	end

	Properties.InitInputBox = function()
		inputBox = create({
			{1,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Name="InputBox",Size=UDim2.new(0,200,0,ROW_H - 4),Visible=false,ZIndex=4,}},
			{2,"UICorner",{CornerRadius=UDim.new(0,6),Parent={1},}},
			{3,"TextBox",{BackgroundTransparency=1,BorderSizePixel=0,ClearTextOnFocus=false,FontFace=UI.M_MED,Parent={1},PlaceholderColor3=UI.Colors.TextDim,Position=UDim2.new(0,6,0,0),Size=UDim2.new(1,-12,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=12,TextXAlignment=0,ZIndex=5,}},
		})
		UI.CushionStroke(inputBox, UI.Colors.AccentStroke, 0.15, 2)
		inputTextBox = inputBox.TextBox
		inputBox.Parent = Properties.Window.GuiElems.Content.List

		inputTextBox.FocusLost:Connect(function()
			if not inputProp then return end

			local prop = inputProp
			inputProp = nil
			local val = Properties.StringToValue(prop,inputTextBox.Text)
			if val then Properties.SetProp(prop,val) else Properties.Refresh() end
		end)

		inputTextBox.Focused:Connect(function()
			inputTextBox.SelectionStart = 1
			inputTextBox.CursorPosition = #inputTextBox.Text + 1
		end)

		Lib.ViewportTextBox.convert(inputTextBox)
	end

	Properties.SetInputProp = function(prop,entryIndex,special)
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local propObj = autoUpdateObjs[fullName]
		local propVal = Properties.GetPropVal(prop,propObj)

		if prop.Tags.ReadOnly then return end

		inputProp = prop
		if special then
			if special == "color" then
				if typeName == "Color3" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorEditor(prop,propVal)
				elseif typeName == "BrickColor" then
					Properties.DisplayBrickColorEditor(prop,entryIndex,propVal)
				elseif typeName == "ColorSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorSequenceEditor(prop,propVal)
				end
			elseif special == "right" then
				if typeName == "NumberSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayNumberSequenceEditor(prop,propVal)
				elseif typeName == "ColorSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorSequenceEditor(prop,propVal)
				end
			end
		else
			if Properties.IsTextEditable(prop) then
				inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
				inputTextBox:CaptureFocus()
			elseif typeData.Category == "Enum" then
				Properties.DisplayEnumDropdown(entryIndex)
			elseif typeName == "BrickColor" then
				Properties.DisplayBrickColorEditor(prop,entryIndex,propVal)
			end
		end
		Properties.Refresh()
	end

	Properties.InitSearch = function()
		local searchFrame = Properties.GuiElems.ToolBar.SearchFrame
		local searchBox = searchFrame.SearchBox

		Lib.ViewportTextBox.convert(searchBox)

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			Properties.SearchText = searchBox.Text
			Properties.Update()
			Properties.Refresh()
		end)

		if searchFrame:FindFirstChild("Reset") then
			searchFrame.Reset.MouseButton1Click:Connect(function()
				if searchBox.Text ~= "" then
					searchBox.Text = ""
				end
			end)
		end
	end

	Properties.InitEntryStuff = function()
		Properties.EntryTemplate = create({
			{1,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,ClipsDescendants=true,FontFace=UI.F_SEMI,Name="Entry",Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0,ROW_H),Text="",TextSize=12,}},
			{28,"Frame",{BackgroundColor3=UI.Colors.Divider,BackgroundTransparency=0.68,BorderSizePixel=0,Name="BottomHairline",Parent={1},Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),}},
			{2,"Frame",{BackgroundColor3=UI.Colors.AccentSoft,BackgroundTransparency=1,BorderSizePixel=0,Name="NameFrame",Parent={1},Position=UDim2.new(0,20,0,0),Size=UDim2.new(0.44,-22,1,0),}},
			{29,"UICorner",{CornerRadius=UDim.new(0,5),Parent={2},}},
			{3,"TextLabel",{BackgroundTransparency=1,FontFace=UI.F_SEMI,Name="PropName",Parent={2},Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-8,1,0),Text="Anchored",TextColor3=UI.Colors.Text,TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=0,}},
			{4,"TextButton",{AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,ClipsDescendants=true,Font=3,Name="Expand",Parent={2},Position=UDim2.new(0,-20,0.5,0),Size=UDim2.new(0,18,0,18),Text="",TextSize=14,Visible=false,}},
			{5,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Image="rbxassetid://5642383285",ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={4},Position=UDim2.new(0.5,0,0.5,0),ScaleType=4,Size=UDim2.new(0,14,0,14),}},
			{6,"TextButton",{BackgroundTransparency=1,BorderSizePixel=0,FontFace=UI.F_BOLD,Name="ToggleAttributes",Parent={2},Position=UDim2.new(1,-96,0,0),Size=UDim2.new(0,90,1,0),Text="Attributes: ON",TextColor3=UI.Colors.Accent,TextSize=11,TextXAlignment=1,Visible=false,}},
			{7,"Frame",{BackgroundColor3=UI.Colors.Surface0,BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,Name="ValueFrame",Parent={1},Position=UDim2.new(0.44,0,0,0),Size=UDim2.new(0.56,0,1,0),}},
			{8,"Frame",{BackgroundColor3=UI.Colors.Divider,BackgroundTransparency=0.55,BorderSizePixel=0,Name="Line",Parent={7},Position=UDim2.new(0,0,0,4),Size=UDim2.new(0,1,1,-8),}},
			{9,"TextButton",{BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="ColorButton",Parent={7},Position=UDim2.new(0,4,0,0),Size=UDim2.new(0,22,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=14,Visible=false,}},
			{10,"Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="ColorPreview",Parent={9},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,14,0,14),}},
			{30,"UICorner",{CornerRadius=UDim.new(0,4),Parent={10},}},
			{11,"UIGradient",{Parent={10},}},
			{12,"Frame",{AnchorPoint=Vector2.new(1,0.5),BackgroundTransparency=1,Name="EnumArrow",Parent={7},Position=UDim2.new(1,-6,0.5,0),Size=UDim2.new(0,14,0,14),Visible=false,}},
			{13,"TextLabel",{BackgroundTransparency=1,FontFace=UI.F_BOLD,Size=UDim2.new(1,0,1,0),Text="v",TextColor3=UI.Colors.TextMuted,TextSize=11,Parent={12},}},
			{16,"TextButton",{BackgroundTransparency=1,FontFace=UI.M_MED,Name="ValueBox",Parent={7},Position=UDim2.new(0,8,0,0),Size=UDim2.new(1,-12,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=0,}},
			{17,"TextButton",{AnchorPoint=Vector2.new(1,0.5),BackgroundColor3=UI.Colors.Surface3,BackgroundTransparency=0.35,BorderSizePixel=0,FontFace=UI.F_BOLD,Name="RightButton",Parent={7},Position=UDim2.new(1,-4,0.5,0),Size=UDim2.new(0,20,0,18),Text="...",TextColor3=UI.Colors.Text,TextSize=11,Visible=false,}},
			{31,"UICorner",{CornerRadius=UDim.new(0,5),Parent={17},}},
			{18,"TextButton",{BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SettingsButton",Parent={7},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=14,Visible=false,}},
			{19,"Frame",{BackgroundTransparency=1,Name="SoundPreview",Parent={7},Size=UDim2.new(1,0,1,0),Visible=false,}},
			{20,"TextButton",{BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="ControlButton",Parent={19},Size=UDim2.new(0,22,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=14,}},
			{21,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Image="rbxassetid://5642383285",ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={20},Position=UDim2.new(0.5,0,0.5,0),ScaleType=4,Size=UDim2.new(0,14,0,14),}},
			{22,"Frame",{BackgroundColor3=UI.Colors.Surface3,BorderSizePixel=0,Name="TimeLine",Parent={19},Position=UDim2.new(0,26,0.5,-2),Size=UDim2.new(1,-34,0,4),}},
			{32,"UICorner",{CornerRadius=UDim.new(1,0),Parent={22},}},
			{23,"Frame",{BackgroundColor3=UI.Colors.Accent,BorderSizePixel=0,Name="Slider",Parent={22},Position=UDim2.new(0,-4,0,-5),Size=UDim2.new(0,8,0,14),}},
			{33,"UICorner",{CornerRadius=UDim.new(1,0),Parent={23},}},
			{24,"TextButton",{AnchorPoint=Vector2.new(1,0.5),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="EditAttributeButton",Parent={1},Position=UDim2.new(1,-4,0.5,0),Size=UDim2.new(0,20,0,20),Text="",TextColor3=UI.Colors.Text,TextSize=14,}},
			{25,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Image="rbxassetid://5034718180",ImageColor3=UI.Colors.TextMuted,Name="Icon",Parent={24},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,14,0,14),}},
			{26,"TextButton",{AutoButtonColor=false,AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=UI.Colors.Surface3,BorderSizePixel=0,FontFace=UI.F_BOLD,Name="RowButton",Parent={1},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(1,-16,0,20),Text="+ Add Attribute",TextColor3=UI.Colors.Text,TextSize=12,Visible=false,}},
			{34,"UICorner",{CornerRadius=UDim.new(0,6),Parent={26},}},
		})

		local fullNameFrame = Lib.Frame.new()
		fullNameFrame.Gui.BackgroundColor3 = UI.Colors.Surface2
		UI.CushionStroke(fullNameFrame.Gui, UI.Colors.BezelTop, 0.4, 2)
		local label = Lib.Label.new()
		label.Parent = fullNameFrame.Gui
		label.Position = UDim2.new(0,6,0,0)
		label.Size = UDim2.new(1,-12,1,0)
		label.TextSize = 12
		fullNameFrame.Visible = false
		fullNameFrame.Parent = window.Gui

		Properties.FullNameFrame = fullNameFrame
		Properties.FullNameFrameAttach = Lib.AttachTo(fullNameFrame)
	end

	Properties.Init = function()
		local guiItems = create({
			{1,"Folder",{Name="Items",}},
			{2,"Frame",{BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,Name="ToolBar",Parent={1},Size=UDim2.new(1,0,0,TB_H),}},
			{3,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Name="SearchFrame",Parent={2},Position=UDim2.new(0,8,0,6),Size=UDim2.new(1,-16,0,24),}},
			{4,"TextBox",{BackgroundTransparency=1,ClearTextOnFocus=false,FontFace=UI.F_MED,Name="SearchBox",Parent={3},PlaceholderColor3=UI.Colors.TextDim,PlaceholderText="Search properties...",Position=UDim2.new(0,10,0,0),Size=UDim2.new(1,-34,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=12,TextXAlignment=0,}},
			{5,"UICorner",{CornerRadius=UDim.new(0,8),Parent={3},}},
			{6,"TextButton",{AutoButtonColor=false,AnchorPoint=Vector2.new(1,0.5),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Reset",Parent={3},Position=UDim2.new(1,-5,0.5,0),Size=UDim2.new(0,18,0,18),Text="",TextColor3=UI.Colors.TextMuted,TextSize=14,}},
			{7,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Image="rbxassetid://5034718129",ImageColor3=UI.Colors.TextDim,Parent={6},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,14,0,14),}},
			{8,"TextButton",{AutoButtonColor=false,BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Refresh",Parent={2},Position=UDim2.new(1,-20,0,1),Size=UDim2.new(0,18,0,18),Text="",TextColor3=UI.Colors.Text,TextSize=14,Visible=false,}},
			{9,"ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://5642310344",Parent={8},Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,12,0,12),}},
			{10,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Name="ScrollCorner",Parent={1},Position=UDim2.new(1,-SB_W,1,-SB_W),Size=UDim2.new(0,SB_W,0,SB_W),Visible=false,}},
			{11,"Frame",{BackgroundTransparency=1,ClipsDescendants=true,Name="List",Parent={1},Position=UDim2.new(0,0,0,TB_H),Size=UDim2.new(1,0,1,-TB_H),}},
		})
		UI.BindFocusWell(guiItems.ToolBar.SearchFrame, guiItems.ToolBar.SearchFrame.SearchBox)

		-- Vars
		categoryOrder =  API.CategoryOrder
		for category,_ in next,categoryOrder do
			if not Properties.CollapsedCategories[category] then
				expanded["CAT_"..category] = true
			end
		end
		expanded["Sound.SoundId"] = true

		-- Init window
		window = Lib.Window.new()
		Properties.Window = window
		window:SetTitle("Properties")

		toolBar = guiItems.ToolBar
		propsFrame = guiItems.List

		Properties.GuiElems.ToolBar = toolBar
		Properties.GuiElems.PropsFrame = propsFrame

		Properties.InitEntryStuff()

		-- Window events
		window.GuiElems.Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Properties.Window:IsContentVisible() then
				Properties.UpdateView()
				Properties.Refresh()
			end
		end)
		window.OnActivate:Connect(function()
			Properties.UpdateView()
			Properties.Update()
			Properties.Refresh()
		end)
		window.OnRestore:Connect(function()
			Properties.UpdateView()
			Properties.Update()
			Properties.Refresh()
		end)

		-- Init scrollbars
		scrollV = Lib.ScrollBar.new()		
		scrollV.WheelIncrement = 3
		scrollV.Gui.Position = UDim2.new(1,-SB_W,0,TB_H)
		scrollV:SetScrollFrame(propsFrame)
		scrollV.Scrolled:Connect(function()
			Properties.Index = scrollV.Index
			Properties.Refresh()
		end)

		scrollH = Lib.ScrollBar.new(true)
		scrollH.Increment = 5
		scrollH.WheelIncrement = 20
		scrollH.Gui.Position = UDim2.new(0,0,1,-SB_W)
		scrollH.Scrolled:Connect(function()
			Properties.Refresh()
		end)

		-- Setup Gui
		toolBar.Parent = window.GuiElems.Content
		propsFrame.Parent = window.GuiElems.Content
		guiItems.ScrollCorner.Parent = window.GuiElems.Content
		scrollV.Gui.Parent = window.GuiElems.Content
		scrollH.Gui.Parent = window.GuiElems.Content
		Properties.InitInputBox()
		Properties.InitSearch()

		Lib.DeferFunc(function()
			Properties.UpdateView()
			Properties.Refresh()
		end)
	end

	return Properties
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["SaveInstance"] = function()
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
end,
["ScriptViewer"] = function()
--[[
	Script Viewer App Module
	
	A script viewer that is basically a notepad
]]
-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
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
	Notebook = Apps.Notebook
end

local executorName = "Unknown"
local executorVersion = "???"
if identifyexecutor then
	local ok, name, ver = pcall(identifyexecutor)
	if ok then
		executorName = tostring(name or "Unknown")
		executorVersion = tostring(ver or "???")
	end
elseif game:GetService("RunService"):IsStudio() then
	executorName = "Studio"
	executorVersion = tostring(version())
end

local function getPath(obj)
	if obj.Parent == nil then
		return "Nil parented"
	else
		return Explorer.GetInstancePath(obj)
	end
end

local function main()
	local ScriptViewer = {}
	local window, codeFrame
	
	local execute, clear, dumpbtn
	
	local PreviousScr = nil
	
	ScriptViewer.DumpFunctions = function(scr)
		-- thanks King.Kevin#6025
		local getgc = env.getgc or getgc or get_gc_objects
		local getupvalues = env.getupvalues or (debug and debug.getupvalues) or getupvalues or getupvals
		local getconstants = env.getconstants or (debug and debug.getconstants) or getconstants or getconsts
		local getinfo = (debug and debug.getinfo) or getinfo
		local debugInfo = debug and debug.info
		local isCClosure = iscclosure or (env.islclosure and function(f) return not env.islclosure(f) end)

		if not getgc then return end

		local original = ("\n-- // Function Dumper made by King.Kevin\n-- // Script Path: %s\n\n--[["):format(getPath(scr))
		local dumpParts = { original }
		local partCount = 1
		local functions, data_base = {}, {}

		function functions:add_to_dump(str, indentation, new_line)
			if new_line == nil then new_line = true end
			partCount += 1
			dumpParts[partCount] = ("%s%s%s"):format(string.rep("\t\t", math.max(0, indentation)), tostring(str), new_line and "\n" or "")
		end

		function functions:get_function_name(func)
			if getinfo then
				local ok, info = pcall(getinfo, func)
				if ok and type(info) == "table" and info.name and info.name ~= "" then
					return info.name
				end
			elseif debugInfo then
				local ok, n = pcall(debugInfo, func, "n")
				if ok and type(n) == "string" and n ~= "" then
					return n
				end
			end
			return "Unknown Name"
		end

		function functions:dump_table(input, indent, index)
			indent = indent < 0 and 0 or indent
			functions:add_to_dump(("%s [%s] %s"):format(tostring(index), tostring(typeof(input)), tostring(input)), indent - 1)
			local count = 0
			for k, value in pairs(input) do
				count += 1
				if type(value) == "function" then
					functions:add_to_dump(("%d [function] = %s"):format(count, functions:get_function_name(value)), indent)
				elseif type(value) == "table" then
					if not data_base[value] then
						data_base[value] = true
						functions:add_to_dump(("%d [table]:"):format(count), indent)
						functions:dump_table(value, indent + 1, k)
					else
						functions:add_to_dump(("%d [table] (Recursive table detected)"):format(count), indent)
					end
				else
					functions:add_to_dump(("%d [%s] = %s"):format(count, tostring(typeof(value)), tostring(value)), indent)
				end
			end
		end

		function functions:dump_function(input, indent)
			local fnName = functions:get_function_name(input)
			functions:add_to_dump(("\nFunction Dump: %s"):format(fnName), indent)
			if getupvalues then
				local okUp, upvals = pcall(getupvalues, input)
				if okUp and type(upvals) == "table" then
					functions:add_to_dump(("\nFunction Upvalues: %s"):format(fnName), indent)
					for index, upvalue in pairs(upvals) do
						if type(upvalue) == "function" then
							functions:add_to_dump(("%d [function] = %s"):format(index, functions:get_function_name(upvalue)), indent + 1)
						elseif type(upvalue) == "table" then
							if not data_base[upvalue] then
								data_base[upvalue] = true
								functions:add_to_dump(("%d [table]:"):format(index), indent + 1)
								functions:dump_table(upvalue, indent + 2, index)
							else
								functions:add_to_dump(("%d [table] (Recursive table detected)"):format(index), indent + 1)
							end
						else
							functions:add_to_dump(("%d [%s] = %s"):format(index, tostring(typeof(upvalue)), tostring(upvalue)), indent + 1)
						end
					end
				end
			end
			if getconstants then
				local okConst, consts = pcall(getconstants, input)
				if okConst and type(consts) == "table" then
					functions:add_to_dump(("\nFunction Constants: %s"):format(fnName), indent)
					for index, constant in pairs(consts) do
						if type(constant) == "function" then
							functions:add_to_dump(("%d [function] = %s"):format(index, functions:get_function_name(constant)), indent + 1)
						elseif type(constant) == "table" then
							if not data_base[constant] then
								data_base[constant] = true
								functions:add_to_dump(("%d [table]:"):format(index), indent + 1)
								functions:dump_table(constant, indent + 2, index)
							else
								functions:add_to_dump(("%d [table] (Recursive table detected)"):format(index), indent + 1)
							end
						else
							functions:add_to_dump(("%d [%s] = %s"):format(index, tostring(typeof(constant)), tostring(constant)), indent + 1)
						end
					end
				end
			end
		end

		local sep = "\n" .. string.rep("=", 100)
		for _, fn in pairs(getgc()) do
			if type(fn) == "function" and (not isCClosure or not isCClosure(fn)) then
				local okEnv, fenv = pcall(getfenv, fn)
				if okEnv and type(fenv) == "table" and rawget(fenv, "script") == scr then
					functions:dump_function(fn, 0)
					functions:add_to_dump(sep, 0, false)
				end
			end
		end

		local source = codeFrame:GetText()
		if partCount > 1 then
			source = source .. table.concat(dumpParts) .. "]]"
		end
		codeFrame:SetText(source)
		window:Show()
	end

	ScriptViewer.Init = function()
		window = Lib.Window.new()
		window:SetTitle("Notepad")
		window:Resize(560,420)
		ScriptViewer.Window = window

		local topBar = Instance.new("Frame", window.GuiElems.Content)
		topBar.BackgroundColor3 = UI.Colors.Surface1
		topBar.BorderSizePixel = 0
		topBar.Position = UDim2.new(0, 0, 0, 0)
		topBar.Size = UDim2.new(1, 0, 0, 36)
		UI.Pad(topBar, 8, 8, 6, 6)

		local topLayout = Instance.new("UIListLayout", topBar)
		topLayout.FillDirection = Enum.FillDirection.Horizontal
		topLayout.Padding = UDim.new(0, 6)
		topLayout.SortOrder = Enum.SortOrder.LayoutOrder

		local function makeTopBtn(text, enabled, order)
			local b = Instance.new("TextButton", topBar)
			b.AutoButtonColor = false
			b.BorderSizePixel = 0
			b.BackgroundColor3 = enabled and UI.Colors.Surface3 or UI.Colors.Surface2
			b.Size = UDim2.new(0.333, -4, 1, 0)
			b.FontFace = UI.F_BOLD
			b.TextSize = 12
			b.Text = text
			b.TextColor3 = enabled and UI.Colors.Text or UI.Colors.TextDim
			b.Interactable = enabled
			b.LayoutOrder = order
			UI.Corner(b, 7)
			if enabled then
				UI.BindSurface(b, UI.Colors.Surface3, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)
			end
			return b
		end

		local copy = makeTopBtn("Copy to Clipboard", env.setclipboard ~= nil, 1)
		copy.MouseButton1Click:Connect(function()
			if not env.setclipboard then return end
			local source = codeFrame:GetText()
			env.setclipboard(source)
		end)

		local save = makeTopBtn("Save to File", env.writefile ~= nil, 2)
		save.MouseButton1Click:Connect(function()
			local source = codeFrame:GetText()
			local filename = "Place_"..game.PlaceId.."_Script_"..os.time()..".txt"
			Lib.SaveAsPrompt(filename,source)
		end)

		dumpbtn = makeTopBtn("Dump Functions", env.getgc ~= nil, 3)
		dumpbtn.MouseButton1Click:Connect(function()
			if PreviousScr ~= nil then
				pcall(ScriptViewer.DumpFunctions, PreviousScr)
			end
		end)

		local editorWell = Instance.new("Frame", window.GuiElems.Content)
		editorWell.BackgroundColor3 = UI.Colors.Surface0
		editorWell.BorderSizePixel = 0
		editorWell.ClipsDescendants = true
		editorWell.Position = UDim2.new(0, 8, 0, 38)
		editorWell.Size = UDim2.new(1, -16, 1, -86)
		UI.Corner(editorWell, 8)

		codeFrame = Lib.CodeFrame.new()
		codeFrame.Frame.Position = UDim2.new(0,0,0,0)
		codeFrame.Frame.Size = UDim2.new(1,0,1,0)
		codeFrame.Frame.Parent = editorWell

		-- Bottom action bar
		local bottomBar = Instance.new("Frame", window.GuiElems.Content)
		bottomBar.BackgroundColor3 = UI.Colors.Surface1
		bottomBar.BorderSizePixel = 0
		bottomBar.Position = UDim2.new(0, 0, 1, -44)
		bottomBar.Size = UDim2.new(1, 0, 0, 44)

		execute = Instance.new("TextButton", bottomBar)
		execute.AutoButtonColor = false
		execute.BorderSizePixel = 0
		execute.BackgroundColor3 = env.loadstring and UI.Colors.Success or UI.Colors.Surface2
		execute.Size = UDim2.new(1, -96, 0, 30)
		execute.Position = UDim2.new(0, 8, 0, 7)
		execute.FontFace = UI.F_BOLD
		execute.TextSize = 13
		execute.Text = "Execute"
		execute.TextColor3 = env.loadstring and UI.Colors.White or UI.Colors.TextDim
		execute.Interactable = env.loadstring ~= nil
		UI.Corner(execute, 8)
		if env.loadstring then
			UI.BindSurface(execute, UI.Colors.Success, UI.Colors.SuccessHover, UI.Colors.SuccessPress)
		end

		execute.MouseButton1Click:Connect(function()
			if not env.loadstring then return end
			local source = codeFrame:GetText()
			local fn, compileErr = env.loadstring(source)
			if not fn then
				warn("[Notepad] Compile error: " .. tostring(compileErr))
				return
			end
			local ok, runtimeErr = pcall(fn)
			if not ok then
				warn("[Notepad] Runtime error: " .. tostring(runtimeErr))
			end
		end)

		clear = Instance.new("TextButton", bottomBar)
		clear.AutoButtonColor = false
		clear.BorderSizePixel = 0
		clear.BackgroundColor3 = UI.Colors.Surface3
		clear.Size = UDim2.new(0, 72, 0, 30)
		clear.Position = UDim2.new(1, -80, 0, 7)
		clear.FontFace = UI.F_BOLD
		clear.TextSize = 12
		clear.Text = "Clear"
		clear.TextColor3 = UI.Colors.Text
		UI.Corner(clear, 8)
		UI.BindSurface(clear, UI.Colors.Surface3, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)

		clear.MouseButton1Click:Connect(function()
			codeFrame:SetText("")
		end)
	end
	
	ScriptViewer.ViewScript = function(scr)
		local oldtick = tick()
		local s,source = pcall(env.decompile or function() end,scr)

		if not s or not source then
			local errReason = (not s and source) and tostring(source) or "Unknown"
			PreviousScr = nil
			dumpbtn.TextColor3 = Color3.new(0.5,0.5,0.5)
			source = "-- Unable to view source.\n"
			source = source .. "-- Script Path: "..getPath(scr).."\n"
			if not env.isViableDecompileScript(scr) then
				source = source .. "-- Reason: The script is not running on client. (attempt to decompile ServerScript or 'Script' with RunContext Server)\n"
			elseif not env.decompile then
				source = source .. "-- Reason: Your executor does not support decompiler. (missing 'decompile' function)\n"
			else
				source = source .. "-- Reason: " .. errReason .. "\n"
			end
			source = source .. "-- Executor: "..executorName.." ("..executorVersion..")"
		else
			PreviousScr = scr
			dumpbtn.TextColor3 = Color3.new(1,1,1)

			local decompiled = source

			source = "-- Script Path: "..getPath(scr).."\n"
			source = source .. "-- Took "..tostring(math.floor( (tick() - oldtick) * 100) / 100).."s to decompile.\n"
			source = source .. "-- Executor: "..executorName.." ("..executorVersion..")\n\n"

			source = source .. decompiled

			oldtick = nil
			decompiled = nil
		end

		codeFrame:SetText(source)
		window:Show()
	end

	return ScriptViewer
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
}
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

Main = (function()
	local Main = {}

	Main.ModuleList = {"Explorer","Properties","ScriptViewer","Console","SaveInstance","ModelViewer"}
	Main.Elevated = false
	Main.AllowDraggableOnMobile = true
	Main.MissingEnv = {}
	Main.Version = "2.1"
	Main.Mouse = plr:GetMouse()
	Main.AppControls = {}
	Main.Apps = Apps
	Main.MenuApps = {}
	Main.GitRepoName = "unknown"

	Main.DisplayOrders = {
		SideWindow = 8,
		Window = 10,
		Menu = 100000,
		Core = 101000
	}
	
	Main.GetRandomString = function()
		local output = ""
		for i = 2, 25 do
			output = output .. string.char(math.random(1,250))
		end
		
		return output
	end
	
	Main.SecureGui = function(gui)
		UI.RegisterGui(gui)
		--warn("Secured: "..gui.Name)
		gui.Name = Main.GetRandomString()
		-- service already using cloneref
		if gethui then
			gui.Parent = gethui()
		elseif syn and syn.protect_gui then
			syn.protect_gui(gui)
			gui.Parent = service.CoreGui
		elseif protect_gui then
			protect_gui(gui)
			gui.Parent = service.CoreGui
		elseif protectgui then
			protectgui(gui)
			gui.Parent = service.CoreGui
		else
			if Main.Elevated then
				gui.Parent = service.CoreGui
			else
				gui.Parent = service.Players.LocalPlayer:WaitForChild("PlayerGui")
			end
		end
	end

	Main.GetInitDeps = function()
		return {
			Main = Main,
			Lib = Lib,
			Apps = Apps,
			Settings = Settings,

			API = API,
			RMD = RMD,
			env = env,
			service = service,
			plr = plr,
			create = create,
			createSimple = createSimple
		}
	end

	Main.HttpGet = function(url, nocache)
		local ok, res = pcall(function()
			return oldgame:HttpGet(url, nocache)
		end)
		if ok and type(res) == "string" then
			return res
		end

		local ok2, res2 = pcall(function()
			return game:HttpGet(url, nocache)
		end)
		if ok2 and type(res2) == "string" then
			return res2
		end

		local req = env.request or (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
		if req then
			local ok3, resp = pcall(req, { Url = url, Method = "GET" })
			if ok3 and type(resp) == "table" and type(resp.Body) == "string" and (not resp.StatusCode or (resp.StatusCode >= 200 and resp.StatusCode < 300)) then
				return resp.Body
			end
		end

		error("HttpGet failed for " .. tostring(url) .. ": " .. tostring(res))
	end

	Main.Error = function(str)
		local msg = "DEX ERROR: " .. tostring(str)
		warn(msg)
		if rconsoleprint then
			pcall(rconsoleprint, msg .. "\n")
		end
		error(msg, 2)
	end

	Main.LoadModule = function(name)
		if Main.Elevated then -- If you don't have filesystem api then ur outta luck tbh
			local control

			if EmbeddedModules then -- Offline Modules
				control = EmbeddedModules[name]()

				-- TODO: Remove when open source
				if gethsfuncs then
					control = _G.moduleData
				end

				if not control then Main.Error("Missing Embedded Module: "..name) end
			elseif _G.DebugLoadModel then -- Load Debug Model File
				local model = Main.DebugModel
				if not model then model = oldgame:GetObjects(getsynasset("AfterModules.rbxm"))[1] end

				control = loadstring(model.Modules[name].Source)()
				print("Locally Loaded Module",name,control)
			else
				-- Get hash data
				local hashs = Main.ModuleHashData
				if not hashs then
					local s,hashDataStr = pcall(oldgame.HttpGet, game, "https://api.github.com/repos/"..Main.GitRepoName.."/ModuleHashs.dat")
					if not s then Main.Error("Failed to get module hashs") end

					local s,hashData = pcall(service.HttpService.JSONDecode,service.HttpService,hashDataStr)
					if not s then Main.Error("Failed to decode module hash JSON") end

					hashs = hashData
					Main.ModuleHashData = hashs
				end

				-- Check if local copy exists with matching hashs
				local hashfunc = (syn and syn.crypt.hash) or function() return "" end
				local filePath = "dex/ModuleCache/"..name..".lua"
				local s,moduleStr = pcall(env.readfile,filePath)

				if s and hashfunc(moduleStr) == hashs[name] then
					control = loadstring(moduleStr)()
				else
					-- Download and cache
					local s,moduleStr = pcall(oldgame.HttpGet, game, "https://api.github.com/repos/"..Main.GitRepoName.."/Modules/"..name..".lua")
					if not s then Main.Error("Failed to get external module data of "..name) end

					env.writefile(filePath,moduleStr)
					control = loadstring(moduleStr)()
				end
			end

			Main.AppControls[name] = control
			control.InitDeps(Main.GetInitDeps())

			local moduleData = control.Main()
			Apps[name] = moduleData
			return moduleData
		else
			local module = script:WaitForChild("Modules"):WaitForChild(name,2)
			if not module then Main.Error("CANNOT FIND MODULE "..name) end

			local control = require(module)
			Main.AppControls[name] = control
			control.InitDeps(Main.GetInitDeps())

			local moduleData = control.Main()
			Apps[name] = moduleData
			return moduleData
		end
	end

	Main.LoadModules = function()
		for i,v in pairs(Main.ModuleList) do
			local s,e = pcall(Main.LoadModule,v)
			if not s then
				Main.Error("FAILED LOADING " .. v .. " CAUSE " .. e)
			end
		end

		-- Init Major Apps and define them in modules
		Explorer = Apps.Explorer
		Properties = Apps.Properties
		ScriptViewer = Apps.ScriptViewer
		Console = Apps.Console
		SaveInstance = Apps.SaveInstance
		ModelViewer = Apps.ModelViewer
		Notebook = Apps.Notebook
		
		--SecretServicePanel = Apps.SecretServicePanel
		local appTable = {
			Explorer = Explorer,
			Properties = Properties,
			ScriptViewer = ScriptViewer,
			Console = Console,
			SaveInstance = SaveInstance,
			ModelViewer = ModelViewer,
			Notebook = Notebook,
			
			--SecretServicePanel = SecretServicePanel,
		}

		Main.AppControls.Lib.InitAfterMain(appTable)
		for i,v in pairs(Main.ModuleList) do
			local control = Main.AppControls[v]
			if control then
				control.InitAfterMain(appTable)
			end
		end
	end

	Main.InitEnv = function()
		setmetatable(env,{__newindex = function(self,name,func)
			if not func then Main.MissingEnv[#Main.MissingEnv+1] = name return end
			rawset(self,name,func)
		end})

		env.isonmobile = game:GetService("UserInputService").TouchEnabled
		
		env.loadstring = (pcall(loadstring,"local a = 1") and loadstring) or (game:GetService("RunService"):IsStudio() and script.Modules:FindFirstChild("Loadstring") and require(script.Modules:FindFirstChild("Loadstring")))

		-- file
		env.isfile = isfile
		env.isfolder = isfolder
		env.readfile = readfile
		env.writefile = writefile
		env.appendfile = appendfile
		env.makefolder = makefolder
		env.listfiles = listfiles
		env.loadfile = loadfile
		env.request = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
		env.saveinstance = saveinstance or (function()
			if service.RunService:IsStudio() then
				return function() error("Cannot run in Roblox Studio!") end
			end

			local synsaveinstance
			local function wrappedsaveinstance(obj, filepath, options)
				if not synsaveinstance then
					local repoUrl = "https://raw.githubusercontent.com/luau/SynSaveInstance/main/saveinstance.luau"
					local body = Main.HttpGet(repoUrl, true)
					local loader, compileErr = loadstring(body, "saveinstance")
					if not loader then
						error("Failed to compile SynSaveInstance: " .. tostring(compileErr))
					end
					synsaveinstance = loader()
				end

				local opts = {}
				if type(options) == "table" then
					for k, v in pairs(options) do
						opts[k] = v
					end
				end
				opts["FilePath"] = filepath
				opts["Object"] = obj
				return synsaveinstance(opts)
			end

			if getgenv then
				pcall(function() getgenv().saveinstance = wrappedsaveinstance end)
			end
			return wrappedsaveinstance
		end)()
		
		env.parsefile = function(name)
			return tostring(name):gsub("[*\\/:?\"<>|]+", ""):sub(1, 175)
		end

		-- debug
		env.getupvalues = debug.getupvalues or getupvalues or getupvals
		env.getconstants = debug.getconstants or getconstants or getconsts
		env.islclosure = islclosure or is_l_closure
		env.checkcaller = checkcaller
		env.getreg = getreg
		env.getgc = getgc
		
		-- hooks
		env.hookfunction = hookfunction
		env.hookmetamethod = hookmetamethod

		-- other
		env.getscriptbytecode = getscriptbytecode
		env.setfflag = setfflag
		env.protectgui = protect_gui or (syn and syn.protect_gui)
		env.gethui = gethui
		env.setclipboard = setclipboard
		env.getnilinstances = getnilinstances or get_nil_instances
		env.getloadedmodules = getloadedmodules
		
		env.isViableDecompileScript = function(obj)
			if obj:IsA("ModuleScript") then
				return true
			elseif obj:IsA("LocalScript") and (obj.RunContext == Enum.RunContext.Client or obj.RunContext == Enum.RunContext.Legacy) then
				return true
			elseif obj:IsA("Script") and obj.RunContext == Enum.RunContext.Client then
				return true
			end
			return false
		end
		env.decompile = decompile or (function()
			-- by lovrewe
			if not env.getscriptbytecode or not env.request then return end

			local API = "http://api.plusgiant5.com"

			local last_call = 0

			local request = env.request

			local function call(konstantType, scriptPath)
				local success, bytecode = pcall(env.getscriptbytecode, scriptPath)

				if (not success) then
					return `-- Failed to get script bytecode, error:\n\n--[[\n{bytecode}\n--]]`
				end

				local time_elapsed = os.clock() - last_call
				if time_elapsed <= .5 then
					task.wait(.5 - time_elapsed)
				end

				local reqOk, httpResult = pcall(request, {
					Url = API .. konstantType,
					Body = bytecode,
					Method = "POST",
					Headers = {
						["Content-Type"] = "text/plain"
					}
				})

				last_call = os.clock()

				if not reqOk or type(httpResult) ~= "table" then
					return `-- Error occurred while requesting Konstant API, error:\n\n--[[\n{tostring(httpResult)}\n--]]`
				end

				if (httpResult.StatusCode ~= 200) then
					return `-- Error occurred while requesting Konstant API, error:\n\n--[[\n{httpResult.Body}\n--]]`
				else
					return httpResult.Body
				end
			end

			local function decompile(scriptPath)
				return call("/konstant/decompile", scriptPath)
			end

			if getgenv then
				pcall(function() getgenv().decompile = decompile end)
			end
			
			env.decompile = decompile
			return decompile
		end)()

		if identifyexecutor then
			Main.Executor = identifyexecutor()
		end

		Main.GuiHolder = Main.Elevated and service.CoreGui or plr:FindFirstChildOfClass("PlayerGui")

		setmetatable(env,nil)
	end

	Main.IncompatibleTest = function()
		--[[local function incompatibleMessage(reason, tolerated)
			local msg = Instance.new("ScreenGui")
			msg.IgnoreGuiInset = true
			local t = Instance.new("TextLabel",msg)
			t.BackgroundColor3 = Color3.fromRGB(50,50,50)
			t.Position = UDim2.new(0,0,0,0)
			t.Size = UDim2.new(1,0,1,0)
			t.TextColor3 = Color3.new(1,1,1)
			t.TextWrapped = true
			t.TextScaled = true
			t.Text = "\n\n\n\n\n\n\n\nHello Skidsploit user,\nZinnia, Perfectus and the Secret Service does not approve of Dex being used on your skidsploit.\nPlease consider getting something better.\n\nIncompatible Reason: "..reason.."\n\n\n\n\n\n\n\n"
			
			-- This sound wont work!!!
			local sound = Instance.new("Sound",msg)
			sound.SoundId = "rbxassetid://175964948"
			sound.Volume = 1
			sound.Looped = true
			sound.Playing = true
			
			if not tolerated then
				Lib.ShowGui(msg)
				
				if os and os.execute then pcall(os.execute,'explorer "https://weao.xyz"') end
				if pcall(game.GetService, game,"MessageBusService") and game:GetService("MessageBusService").Publish then pcall(game:GetService("MessageBusService").Publish, game:GetService("MessageBusService"), game:GetService("MessageBusService"):GetMessageId("Linking", "openURLRequest"), {url = 'explorer "https://weao.xyz"'}) end
			else
				warn(msg)
			end			
		end
		
																																													local yummy, evilList = "\105\100\101\110\116\105\102\121\101\120\101\99\117\116\111\114", { "\120\101\110\111", "\115\111\108\97\114\97", "\119\97\118\101" }
																																													if ggv and ggv()[yummy] then local wow = ggv()[yummy] if table.find(evilList, string.lower(wow)) then incompatibleMessage("\83\72\73\84\84\89\32\69\88\69\67\85\84\79\82") end end
																																													
		local t = {}
		t[1] = t
		local x = unpack(t) or incompatibleMessage("WRAPPER FAILED TO CYCLIC #1")
		if x[1] ~= t then incompatibleMessage("WRAPPER FAILED TO CYCLIC #2") end
		
		if game ~= workspace.Parent then
			incompatibleMessage("WRAPPER NO CACHE (game ≠ workspace.Parent)", true)
			game = workspace.Parent
		end
		
		if Main.Elevated and not loadstring("for i = 1,1 do continue end") then incompatibleMessage("CAN'T CONTINUE OR NO LOADSTRING")end
		
		local obj = newproxy(true)
		local mt = getmetatable(obj)
		mt.__index = function() incompatibleMessage("CAN'T NAMECALL (__index triggered instead of __namecall)") end
		mt.__namecall = function() end
		obj:No()
		
		local fEnv = setmetatable({zin = 5},{__index = getfenv()})
		local caller = function(f) f() end
		setfenv(caller,fEnv)
		caller(function() if not getfenv(2).zin then incompatibleMessage("RERU WILL BE FILING A LAWSUIT AGAINST YOU SOON") end end)
		
		local second = false
		coroutine.wrap(function() local start = tick() wait(5) if tick() - start < 0.1 or not second then incompatibleMessage("SKIDDED YIELDING") end end)()
		second = true]]
	end
	
	local function serialize(val)
		local t = typeof(val)
		if t == "Color3" then
			return { R = val.R, G = val.G, B = val.B }
		elseif t == "Vector3" then
			return { _type = "Vector3", X = val.X, Y = val.Y, Z = val.Z }
		elseif t == "number" and (val == math.huge or val == -math.huge or val ~= val) then
			return nil
		else
			return val
		end
	end
	
	local function deserialize(val)
		if typeof(val) == "table" then
			if val._type == "Vector3" and val.X and val.Y and val.Z then
				return Vector3.new(val.X, val.Y, val.Z)
			elseif val.R and val.G and val.B then
				return Color3.new(val.R, val.G, val.B)
			else
				return val
			end
		else
			return val
		end
	end
	
	Main.ExportSettings = function()
		local rawData = Settings or DefaultSettings

		local function recur(tbl)
			local newTbl = {}
			for i, v in pairs(tbl) do
				if typeof(v) == "table" then
					newTbl[i] = recur(v)
				else
					newTbl[i] = serialize(v)
				end
			end
			return newTbl
		end

		-- serialize color3 sebelum encode
		local serializedData = recur(rawData)

		local s, json = pcall(service.HttpService.JSONEncode, service.HttpService, serializedData)
		if s and json then
			return json
		end
	end


	--warn(Main.ExportSettings())

	Main.SaveSettings = function()
		if not env.writefile then return false end
		local json = Main.ExportSettings()
		if not json then return false end
		local ok, err = pcall(env.writefile, "DexSettings.json", json)
		return ok, err
	end

	Main.LoadSettings = function()
		local s, data = pcall(env.readfile or error, "DexSettings.json")
		if s and data and data ~= "" then
			local s, decoded = pcall(service.HttpService.JSONDecode, service.HttpService, data)
			if s and decoded then

				local function recur(tbl)
					local newTbl = {}
					for i, v in pairs(tbl) do
						if typeof(v) == "table" then
							newTbl[i] = deserialize(recur(v))
						else
							newTbl[i] = deserialize(v)
						end
					end
					return newTbl
				end

				local deserializedData = recur(decoded)
				local isOldTheme = deserializedData.UIThemeVersion ~= DefaultSettings.UIThemeVersion
				local function mergeSettings(target, source)
					for k, v in pairs(source) do
						if isOldTheme and k == "Theme" then
							continue
						end
						if type(v) == "table" and type(target[k]) == "table" and typeof(target[k]) == "table" then
							mergeSettings(target[k], v)
						else
							target[k] = v
						end
					end
				end
				mergeSettings(Settings, deserializedData)
				if isOldTheme then
					Settings.Properties.ScaleType = DefaultSettings.Properties.ScaleType
					Settings.UIThemeVersion = DefaultSettings.UIThemeVersion
					pcall(Main.SaveSettings)
				end
				if Settings.UITheme and UI.Themes[Settings.UITheme] then
					UI.ApplyTheme(Settings.UITheme, Settings)
				end

			else
				warn("failed to decode settings json")
			end
		else
			Main.ResetSettings()
		end
	end

	
	

	Main.ResetSettings = function()
		local function recur(t,res)
			for set,val in pairs(t) do
				if type(val) == "table" and val._Recurse then
					if type(res[set]) ~= "table" then
						res[set] = {}
					end
					recur(val,res[set])
				else
					res[set] = val
				end
			end
			return res
		end
		recur(DefaultSettings,Settings)
	end

	Main.FetchAPI = function(callbackiflong, callbackiftoolong, XD, preFetchedRaw)
		local downloaded = false
		local api,rawAPI = nil, preFetchedRaw
		if Main.Elevated then
			if not rawAPI and Main.LocalDepsUpToDate() then
				local localAPI = Lib.ReadFile("dex/rbx_api.dat")
				if localAPI then 
					rawAPI = localAPI
				else
					Main.DepsVersionData[1] = ""
				end
			end
			if not rawAPI then
				task.spawn(function()
					task.wait(10)
					if not downloaded and callbackiflong then callbackiflong() end

					task.wait(20) -- 30
					if not downloaded and callbackiftoolong then callbackiftoolong() end

					task.wait(30) -- 60
					if not downloaded and XD then XD() end
				end)
				rawAPI = Main.HttpGet("https://raw.githubusercontent.com/CloneTrooper1019/Roblox-Client-Tracker/roblox/API-Dump.json")
			end
		else
			if script:FindFirstChild("API") then
				rawAPI = require(script.API)
			else
				error("NO API EXISTS")
			end
		end
		downloaded = true
		
		Main.RawAPI = rawAPI
		api = service.HttpService:JSONDecode(rawAPI)

		local classes,enums = {},{}
		local categoryOrder,seenCategories = {},{}
		local lower = string.lower

		local function insertAbove(t,item,aboveItem)
			local findPos = table.find(t,item)
			if not findPos then return end
			table.remove(t,findPos)

			local pos = table.find(t,aboveItem)
			if not pos then return end
			table.insert(t,pos,item)
		end

		for _,class in pairs(api.Classes) do
			local classProps, classFuncs, classEvents, classTags = {}, {}, {}, {}
			local newClass = {
				Name = class.Name,
				Superclass = class.Superclass,
				Properties = classProps,
				Functions = classFuncs,
				Events = classEvents,
				Callbacks = {},
				Tags = classTags,
			}

			if class.Tags then
				for _,tag in pairs(class.Tags) do classTags[tag] = true end
			end
			for _,member in pairs(class.Members) do
				local memberTags = {}
				if member.Tags then
					for _,tag in pairs(member.Tags) do memberTags[tag] = true end
				end
				local newMember = {
					Name = member.Name,
					_LowerName = lower(member.Name),
					Class = class.Name,
					Security = member.Security,
					Tags = memberTags,
				}

				local mType = member.MemberType
				if mType == "Property" then
					local propCategory = member.Category or "Other"
					propCategory = propCategory:match("^%s*(.-)%s*$")
					if not seenCategories[propCategory] then
						categoryOrder[#categoryOrder+1] = propCategory
						seenCategories[propCategory] = true
					end
					newMember.ValueType = member.ValueType
					newMember.Category = propCategory
					newMember.Serialization = member.Serialization
					classProps[#classProps+1] = newMember
				elseif mType == "Function" then
					local params = {}
					newMember.Parameters = params
					newMember.ReturnType = member.ReturnType.Name
					for _,param in pairs(member.Parameters) do
						params[#params+1] = {Name = param.Name, Type = param.Type.Name}
					end
					classFuncs[#classFuncs+1] = newMember
				elseif mType == "Event" then
					local params = {}
					newMember.Parameters = params
					for _,param in pairs(member.Parameters) do
						params[#params+1] = {Name = param.Name, Type = param.Type.Name}
					end
					classEvents[#classEvents+1] = newMember
				end
			end

			classes[class.Name] = newClass
		end

		for _,class in pairs(classes) do
			class.Superclass = classes[class.Superclass]
		end

		for _,enum in pairs(api.Enums) do
			local enumItems, enumTags = {}, {}
			local newEnum = {
				Name = enum.Name,
				Items = enumItems,
				Tags = enumTags,
			}

			if enum.Tags then
				for _,tag in pairs(enum.Tags) do enumTags[tag] = true end
			end
			for _,item in pairs(enum.Items) do
				enumItems[#enumItems+1] = {Name = item.Name, Value = item.Value}
			end

			enums[enum.Name] = newEnum
		end

		local memberCache = {}
		local function getMember(class,member)
			if not classes[class] or not classes[class][member] then return end
			local cacheKey = class .. "\0" .. member
			local cached = memberCache[cacheKey]
			if cached then return cached end

			local result = {}
			local currentClass = classes[class]
			while currentClass do
				local list = currentClass[member]
				for i = 1, #list do
					result[#result+1] = list[i]
				end
				currentClass = currentClass.Superclass
			end

			table.sort(result,function(a,b) return a.Name < b.Name end)
			memberCache[cacheKey] = result
			return result
		end

		insertAbove(categoryOrder,"Behavior","Tuning")
		insertAbove(categoryOrder,"Appearance","Data")
		insertAbove(categoryOrder,"Attachments","Axes")
		insertAbove(categoryOrder,"Cylinder","Slider")
		insertAbove(categoryOrder,"Localization","Jump Settings")
		insertAbove(categoryOrder,"Surface","Motion")
		insertAbove(categoryOrder,"Surface Inputs","Surface")
		insertAbove(categoryOrder,"Part","Surface Inputs")
		insertAbove(categoryOrder,"Assembly","Surface Inputs")
		insertAbove(categoryOrder,"Character","Controls")
		categoryOrder[#categoryOrder+1] = "Unscriptable"
		categoryOrder[#categoryOrder+1] = "Attributes"

		local categoryOrderMap = {}
		for i = 1,#categoryOrder do
			categoryOrderMap[categoryOrder[i]] = i
		end

		return {
			Classes = classes,
			Enums = enums,
			CategoryOrder = categoryOrderMap,
			GetMember = getMember
		}
	end

	Main.FetchRMD = function(preFetchedRaw)
		local rawXML = preFetchedRaw
		if Main.Elevated then
			if not rawXML and Main.LocalDepsUpToDate() then
				local localRMD = Lib.ReadFile("dex/rbx_rmd.dat")
				if localRMD then 
					rawXML = localRMD
				else
					Main.DepsVersionData[1] = ""
				end
			end
			rawXML = rawXML or Main.HttpGet("https://raw.githubusercontent.com/CloneTrooper1019/Roblox-Client-Tracker/roblox/ReflectionMetadata.xml")
		else
			if script:FindFirstChild("RMD") then
				rawXML = require(script.RMD)
			else
				error("NO RMD EXISTS")
			end
		end
		Main.RawRMD = rawXML
		local parsed = Lib.ParseXML(rawXML)
		local classList = parsed.children[1].children[1].children
		local enumList = parsed.children[1].children[2].children
		local propertyOrders = {}

		local classes,enums = {},{}
		for _,class in pairs(classList) do
			local className = ""
			for _,child in pairs(class.children) do
				if child.tag == "Properties" then
					local data = {Properties = {}, Functions = {}}
					local props = child.children
					for _,prop in pairs(props) do
						local name = prop.attrs.name
						name = name:sub(1,1):upper()..name:sub(2)
						data[name] = prop.children[1].text
					end
					className = data.Name
					classes[className] = data
				elseif child.attrs.class == "ReflectionMetadataProperties" then
					local members = child.children
					for _,member in pairs(members) do
						if member.attrs.class == "ReflectionMetadataMember" then
							local data = {}
							if member.children[1].tag == "Properties" then
								local props = member.children[1].children
								for _,prop in pairs(props) do
									if prop.attrs then
										local name = prop.attrs.name
										name = name:sub(1,1):upper()..name:sub(2)
										data[name] = prop.children[1].text
									end
								end
								if data.PropertyOrder then
									local orders = propertyOrders[className]
									if not orders then orders = {} propertyOrders[className] = orders end
									orders[data.Name] = tonumber(data.PropertyOrder)
								end
								classes[className].Properties[data.Name] = data
							end
						end
					end
				elseif child.attrs.class == "ReflectionMetadataFunctions" then
					local members = child.children
					for _,member in pairs(members) do
						if member.attrs.class == "ReflectionMetadataMember" then
							local data = {}
							if member.children[1].tag == "Properties" then
								local props = member.children[1].children
								for _,prop in pairs(props) do
									if prop.attrs then
										local name = prop.attrs.name
										name = name:sub(1,1):upper()..name:sub(2)
										data[name] = prop.children[1].text
									end
								end
								classes[className].Functions[data.Name] = data
							end
						end
					end
				end
			end
		end

		for _,enum in pairs(enumList) do
			local enumName = ""
			for _,child in pairs(enum.children) do
				if child.tag == "Properties" then
					local data = {Items = {}}
					local props = child.children
					for _,prop in pairs(props) do
						local name = prop.attrs.name
						name = name:sub(1,1):upper()..name:sub(2)
						data[name] = prop.children[1].text
					end
					enumName = data.Name
					enums[enumName] = data
				elseif child.attrs.class == "ReflectionMetadataEnumItem" then
					local data = {}
					if child.children[1].tag == "Properties" then
						local props = child.children[1].children
						for _,prop in pairs(props) do
							local name = prop.attrs.name
							name = name:sub(1,1):upper()..name:sub(2)
							data[name] = prop.children[1].text
						end
						enums[enumName].Items[data.Name] = data
					end
				end
			end
		end

		return {Classes = classes, Enums = enums, PropertyOrders = propertyOrders}
	end

	Main.ShowGui = Main.SecureGui

	Main.CreateIntro = function(initStatus)
		local gui = create({
			{1,"ScreenGui",{Name="Intro",ZIndexBehavior=Enum.ZIndexBehavior.Sibling,}},
			{2,"Frame",{Active=true,BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,Name="Main",Parent={1},Position=UDim2.new(0.5,-180,0.5,-98),Size=UDim2.new(0,360,0,196),ZIndex=2,}},
			{100,"UICorner",{CornerRadius=UDim.new(0,14),Parent={2},}},
			{3,"Frame",{BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,ClipsDescendants=true,Name="Holder",Parent={2},Size=UDim2.new(1,0,1,0),ZIndex=3,}},
			{102,"UICorner",{CornerRadius=UDim.new(0,14),Parent={3},}},
			{4,"UIGradient",{Parent={3},Rotation=135,Color=ColorSequence.new(UI.Colors.ShellTop,UI.Colors.ShellBot),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1,0),NumberSequenceKeypoint.new(1,1,0),}),}},
			{5,"TextLabel",{BackgroundTransparency=1,FontFace=UI.F_EXTRA,Name="Title",Parent={3},Position=UDim2.new(0,-160,0,22),Size=UDim2.new(0,160,0,46),Text="Dex",TextColor3=UI.Colors.Text,TextSize=40,TextTransparency=1,TextXAlignment=0,ZIndex=5,}},
			{6,"TextLabel",{BackgroundTransparency=1,FontFace=UI.F_SEMI,Name="Desc",Parent={3},Position=UDim2.new(0,-220,0,68),Size=UDim2.new(0,240,0,20),Text="Obsidian Debugging Suite",TextColor3=UI.Colors.TextMuted,TextSize=14,TextTransparency=1,TextXAlignment=0,ZIndex=5,}},
			{7,"TextLabel",{BackgroundTransparency=1,FontFace=UI.F_SEMI,Name="StatusText",Parent={3},Position=UDim2.new(0,0,0,114),Size=UDim2.new(1,0,0,18),Text="Fetching API",TextColor3=UI.Colors.TextMuted,TextSize=12,TextTransparency=1,TextXAlignment=2,ZIndex=5,}},
			{8,"Frame",{BackgroundColor3=UI.Colors.Surface0,BorderSizePixel=0,Name="ProgressBar",Parent={3},Position=UDim2.new(0.5,-70,0,144),Size=UDim2.new(0,0,0,5),ZIndex=5,}},
			{103,"UICorner",{CornerRadius=UDim.new(1,0),Parent={8},}},
			{9,"Frame",{BackgroundColor3=UI.Colors.Accent,BorderSizePixel=0,Name="Bar",Parent={8},Size=UDim2.new(0,0,1,0),ZIndex=6,}},
			{104,"UICorner",{CornerRadius=UDim.new(1,0),Parent={9},}},
			{10,"ImageLabel",{BackgroundTransparency=1,Image="",ImageTransparency=1,Parent={8},Size=UDim2.new(1,0,1,0),}},
			{11,"TextLabel",{BackgroundTransparency=1,FontFace=UI.F_MED,Name="Creator",Parent={2},Position=UDim2.new(1,-148,1,-24),Size=UDim2.new(0,136,0,16),Text="Developed by Perfectus.",TextColor3=UI.Colors.TextDim,TextSize=11,TextXAlignment=1,ZIndex=6,}},
			{12,"UIGradient",{Parent={11},Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1,0),NumberSequenceKeypoint.new(1,1,0),}),}},
			{13,"TextLabel",{BackgroundTransparency=1,FontFace=UI.M_BOLD,Name="Version",Parent={2},Position=UDim2.new(1,-148,1,-42),Size=UDim2.new(0,136,0,16),Text="v"..Main.Version,TextColor3=UI.Colors.Accent,TextSize=12,TextXAlignment=1,ZIndex=6,}},
			{14,"UIGradient",{Parent={13},Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1,0),NumberSequenceKeypoint.new(1,1,0),}),}},
			{15,"ImageLabel",{BackgroundTransparency=1,BorderSizePixel=0,Image="",Name="Outlines",Parent={2},Size=UDim2.new(1,0,1,0),ImageTransparency=1,Visible=false,}},
			{16,"UIGradient",{Parent={15},Rotation=-30,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1,0),NumberSequenceKeypoint.new(1,1,0),}),}},
			{17,"UIGradient",{Parent={2},Rotation=135,Color=ColorSequence.new(UI.Colors.ShellTop,UI.Colors.ShellBot),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1,0),NumberSequenceKeypoint.new(1,1,0),}),}},
			{18,"UIDragDetector", {Parent={2}}}
		})
		UI.AttachBezel(gui.Main, 14, 3, 25)
		Main.ShowGui(gui)
		local backGradient = gui.Main.UIGradient
		local outlinesGradient = gui.Main.Outlines.UIGradient
		local holderGradient = gui.Main.Holder.UIGradient
		local titleText = gui.Main.Holder.Title
		local descText = gui.Main.Holder.Desc
		local versionText = gui.Main.Version
		local versionGradient = versionText.UIGradient
		local creatorText = gui.Main.Creator
		local creatorGradient = creatorText.UIGradient
		local statusText = gui.Main.Holder.StatusText
		local progressBar = gui.Main.Holder.ProgressBar
		local tweenS = service.TweenService

		local renderStepped = service.RunService.RenderStepped
		local signalWait = renderStepped.wait
		local fastwait = function(s)
			if not s then return signalWait(renderStepped) end
			return task.wait(s)
		end

		local isClosed = false
		statusText.Text = initStatus

		local function tweenNumber(n,ti,func,stopOnClose)
			local tweenVal = Instance.new("IntValue")
			tweenVal.Value = 0
			tweenVal.Changed:Connect(function(v)
				if gui.Parent and (not stopOnClose or not isClosed) then
					func(v)
				end
			end)
			local tween = tweenS:Create(tweenVal,ti,{Value = n})
			tween:Play()
			tween.Completed:Connect(function()
				tweenVal:Destroy()
			end)
		end

		local ti = TweenInfo.new(0.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		local progressTI = TweenInfo.new(0.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)

		-- Run intro reveal animation asynchronously so it doesn't stall DarkDex startup for 1.55s
		task.spawn(function()
			tweenNumber(100,ti,function(val)
				val = val/200
				local start = NumberSequenceKeypoint.new(0,0)
				local a1 = NumberSequenceKeypoint.new(val,0)
				local a2 = NumberSequenceKeypoint.new(math.min(0.5,val+math.min(0.05,val)),1)
				if a1.Time == a2.Time then a2 = a1 end
				local b1 = NumberSequenceKeypoint.new(1-val,0)
				local b2 = NumberSequenceKeypoint.new(math.max(0.5,1-val-math.min(0.05,val)),1)
				if b1.Time == b2.Time then b2 = b1 end
				local goal = NumberSequenceKeypoint.new(1,0)
				backGradient.Transparency = NumberSequence.new({start,a1,a2,b2,b1,goal})
				outlinesGradient.Transparency = NumberSequence.new({start,a1,a2,b2,b1,goal})
			end, true)

			fastwait(0.35)
			if isClosed or not gui.Parent then return end

			tweenNumber(100,ti,function(val)
				val = val/166.66
				local start = NumberSequenceKeypoint.new(0,0)
				local a1 = NumberSequenceKeypoint.new(val,0)
				local a2 = NumberSequenceKeypoint.new(val+0.01,1)
				local goal = NumberSequenceKeypoint.new(1,1)
				holderGradient.Transparency = NumberSequence.new({start,a1,a2,goal})
			end, true)

			tweenS:Create(titleText,ti,{Position = UDim2.new(0,20,0,20), TextTransparency = 0}):Play()
			tweenS:Create(descText,ti,{Position = UDim2.new(0,20,0,66), TextTransparency = 0}):Play()

			local function rightTextTransparency(obj)
				tweenNumber(100,ti,function(val)
					val = val/100
					local a1 = NumberSequenceKeypoint.new(1-val,0)
					local a2 = NumberSequenceKeypoint.new(math.max(0,1-val-0.01),1)
					if a1.Time == a2.Time then a2 = a1 end
					local start = NumberSequenceKeypoint.new(0,a1 == a2 and 0 or 1)
					local goal = NumberSequenceKeypoint.new(1,0)
					obj.Transparency = NumberSequence.new({start,a2,a1,goal})
				end, true)
			end
			rightTextTransparency(versionGradient)
			rightTextTransparency(creatorGradient)

			fastwait(0.35)
			if isClosed or not gui.Parent then return end

			tweenS:Create(statusText,progressTI,{Position = UDim2.new(0,0,0,118), TextTransparency = 0}):Play()
			tweenS:Create(progressBar,progressTI,{Position = UDim2.new(0.5,-70,0,144), Size = UDim2.new(0,140,0,5)}):Play()
		end)

		local function setProgress(text,n)
			if isClosed or not gui.Parent then return end
			statusText.Text = text
			tweenS:Create(progressBar.Bar,progressTI,{Size = UDim2.new(n,0,1,0)}):Play()
		end

		local function close()
			if isClosed or not gui.Parent then return end
			isClosed = true
			tweenS:Create(titleText,progressTI,{TextTransparency = 1}):Play()
			tweenS:Create(descText,progressTI,{TextTransparency = 1}):Play()
			tweenS:Create(versionText,progressTI,{TextTransparency = 1}):Play()
			tweenS:Create(creatorText,progressTI,{TextTransparency = 1}):Play()
			tweenS:Create(statusText,progressTI,{TextTransparency = 1}):Play()
			tweenS:Create(progressBar,progressTI,{BackgroundTransparency = 1}):Play()
			tweenS:Create(progressBar.Bar,progressTI,{BackgroundTransparency = 1}):Play()
			tweenS:Create(progressBar.ImageLabel,progressTI,{ImageTransparency = 1}):Play()

			tweenNumber(100,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.In),function(val)
				val = val/250
				local start = NumberSequenceKeypoint.new(0,0)
				local a1 = NumberSequenceKeypoint.new(0.6+val,0)
				local a2 = NumberSequenceKeypoint.new(math.min(1,0.601+val),1)
				if a1.Time == a2.Time then a2 = a1 end
				local goal = NumberSequenceKeypoint.new(1,a1 == a2 and 0 or 1)
				holderGradient.Transparency = NumberSequence.new({start,a1,a2,goal})
			end)

			fastwait(0.4)
			if not gui.Parent then return end
			gui.Main.BackgroundTransparency = 1
			outlinesGradient.Rotation = 30

			tweenNumber(100,ti,function(val)
				val = val/100
				local start = NumberSequenceKeypoint.new(0,1)
				local a1 = NumberSequenceKeypoint.new(val,1)
				local a2 = NumberSequenceKeypoint.new(math.min(1,val+math.min(0.05,val)),0)
				if a1.Time == a2.Time then a2 = a1 end
				local goal = NumberSequenceKeypoint.new(1,a1 == a2 and 1 or 0)
				outlinesGradient.Transparency = NumberSequence.new({start,a1,a2,goal})
				holderGradient.Transparency = NumberSequence.new({start,a1,a2,goal})
			end)

			fastwait(0.45)
			gui:Destroy()
		end

		return {SetProgress = setProgress, Close = close, Object = gui}
	end

	Main.CreateApp = function(data)
		if Main.MenuApps[data.Name] then return end -- TODO: Handle conflict
		local control = {}

		local app = Main.AppTemplate:Clone()

		local iconIndex = data.Icon
		if data.IconMap and iconIndex then
			if type(iconIndex) == "number" then
				data.IconMap:Display(app.Main.Icon,iconIndex)
			elseif type(iconIndex) == "string" then
				data.IconMap:DisplayByKey(app.Main.Icon,iconIndex)
			end
		elseif type(iconIndex) == "string" then
			app.Main.Icon.Image = iconIndex
		else
			app.Main.Icon.Image = ""
		end

		local appTweenInfo = UI.TI_FAST
		local activeDot = app.Main:FindFirstChild("ActiveDot")

		local function updateState()
			local isHover = Lib.CheckMouseInGui(app.Main)
			local targetTrans = data.Open and 0 or (isHover and 0 or 0.35)
			local targetColor = data.Open and UI.Colors.AccentSoft or (isHover and UI.Colors.SurfaceHover or UI.Colors.Surface2)
			service.TweenService:Create(app.Main,appTweenInfo,{BackgroundTransparency = targetTrans, BackgroundColor3 = targetColor}):Play()
			if activeDot then
				service.TweenService:Create(activeDot,appTweenInfo,{BackgroundTransparency = data.Open and 0 or 1}):Play()
			end
		end

		local function enable(silent)
			if data.Open then return end
			data.Open = true
			updateState()
			if not silent then
				if data.Window then data.Window:Show() end
				if data.OnClick then data.OnClick(data.Open) end
			end
		end

		local function disable(silent)
			if not data.Open then return end
			data.Open = false
			updateState()
			if not silent then
				if data.Window then data.Window:Hide() end
				if data.OnClick then data.OnClick(data.Open) end
			end
		end

		updateState()
		UI.OnThemeChanged(updateState)

		app.Main.Size = UDim2.new(1,0,1,0)
		app.Main.AppName.Text = data.Name

		app.Main.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local targetCol = data.Open and UI.Colors.Accent or UI.Colors.SurfaceHover
				service.TweenService:Create(app.Main,appTweenInfo,{BackgroundTransparency = 0, BackgroundColor3 = targetCol}):Play()
			end
		end)


		app.Main.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				updateState()
			end
		end)

		app.Main.MouseButton1Click:Connect(function()
			if data.Open then disable() else enable() end
		end)

		local window = data.Window
		if window then
			window.OnActivate:Connect(function() enable(true) end)
			window.OnDeactivate:Connect(function() disable(true) end)
		end

		app.Visible = true
		app.Parent = Main.AppsContainer
		local rows = math.max(1, Main.AppsContainerGrid.AbsoluteCellCount.Y)
		Main.AppsFrame.CanvasSize = UDim2.new(0,0,0,rows * 82 + 16)

		control.Enable = enable
		control.Disable = disable
		Main.MenuApps[data.Name] = control
		return control
	end

	Main.SetMainGuiOpen = function(val)
		Main.MainGuiOpen = val

		local openBtn = Main.MainGui.OpenButton
		openBtn.Text = val and "Close" or "Dex"
		local dot = openBtn:FindFirstChild("StatusDot")
		if dot then
			UI.Tween(dot, { BackgroundColor3 = val and UI.Colors.Gold or UI.Colors.Accent }, UI.TI_FAST)
		end
		if val then openBtn.MainFrame.Visible = true end
		openBtn.MainFrame:TweenSize(
			val and UDim2.new(0,286,0,286) or UDim2.new(0,0,0,0),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quint,
			0.22,
			true
		)

		if Main.MainGuiMouseEvent then Main.MainGuiMouseEvent:Disconnect() end

		if not val then
			local startTime = tick()
			Main.MainGuiCloseTime = startTime
			coroutine.wrap(function()
				Lib.FastWait(0.22)
				if not Main.MainGuiOpen and startTime == Main.MainGuiCloseTime then Main.MainGui.OpenButton.MainFrame.Visible = false end
			end)()
		else
			Main.MainGuiMouseEvent = service.UserInputService.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not Lib.CheckMouseInGui(Main.MainGui.OpenButton) and not Lib.CheckMouseInGui(Main.MainGui.OpenButton.MainFrame) then
					Main.SetMainGuiOpen(false)
				end
			end)
		end
	end

	Main.AI = (function()
		local AI = {}
		local httpService = service.HttpService
		AI.History = {}
		AI.Running = false
		AI.MessageBubbles = {}
		AI.ChatMessages = nil
		AI.InputBox = nil
		AI.SendButton = nil
		AI.StatusLabel = nil
		AI.Window = nil
		AI.ModelDropdown = nil
		AI.ApiKeyBox = nil
		AI.SessionCancelled = false

		local ThemeText = UI.Colors.Text
		local ThemeSubtle = UI.Colors.TextMuted
		local ThemeAccent = UI.Colors.Accent
		local ThemeUserBg = UI.Colors.Accent
		local ThemeBotBg = UI.Colors.Surface2
		local ThemeToolBg = UI.Colors.Surface0
		local ThemeBg = UI.Colors.Surface1
		local ThemeInputBg = UI.Colors.Surface0

		local Models = {
			{Id = "gemini-3.6-flash", Label = "Gemini 3.6 Flash (High Thinking)"},
			{Id = "gemini-3.5-flash-lite", Label = "Gemini 3.5 Flash Lite (Fast)"},
		}

		local function getPath(inst)
			if not inst then return "nil" end
			local parts = {}
			local cur = inst
			local safety = 0
			while cur and cur ~= game and safety < 40 do
				table.insert(parts, 1, cur.Name)
				cur = cur.Parent
				safety = safety + 1
			end
			if cur == game then
				return "game." .. table.concat(parts, ".")
			end
			return table.concat(parts, ".")
		end

		local function resolvePath(path)
			if not path or path == "" then return nil, "empty path" end
			if path == "game" then return game, nil end
			local start = 1
			local cur = game
			if path:sub(1,5) == "game." then
				start = 6
			elseif path:sub(1,10) == "workspace." then
				cur = workspace
				start = 11
			elseif path == "workspace" then
				return workspace, nil
			end
			local trimmed = path:sub(start)
			for seg in string.gmatch(trimmed, "([^%.]+)") do
				local ok, next = pcall(function() return cur:FindFirstChild(seg) end)
				if not ok or not next then
					if cur == game then
						local ok2, srv = pcall(function() return game:GetService(seg) end)
						if ok2 and srv then
							cur = srv
						else
							return nil, "could not find '" .. seg .. "' under " .. tostring(cur)
						end
					else
						return nil, "could not find '" .. seg .. "' under " .. tostring(cur)
					end
				else
					cur = next
				end
			end
			return cur, nil
		end

		local function safeSerialize(val)
			local t = typeof(val)
			if t == "Instance" then return getPath(val) end
			if t == "CFrame" then
				local x,y,z,r00,r01,r02,r10,r11,r12,r20,r21,r22 = val:GetComponents()
				return string.format("CFrame(%.3f, %.3f, %.3f | rot: %.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f)",
					x,y,z,r00,r01,r02,r10,r11,r12,r20,r21,r22)
			end
			if t == "Vector3" then return string.format("Vector3(%.3f, %.3f, %.3f)", val.X, val.Y, val.Z) end
			if t == "Vector2" then return string.format("Vector2(%.3f, %.3f)", val.X, val.Y) end
			if t == "Color3" then return string.format("Color3(%.3f, %.3f, %.3f)", val.R, val.G, val.B) end
			if t == "UDim2" then return string.format("UDim2(%.3f,%d,%.3f,%d)", val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset) end
			if t == "UDim" then return string.format("UDim(%.3f,%d)", val.Scale, val.Offset) end
			if t == "EnumItem" then return "Enum." .. tostring(val.EnumType) .. "." .. val.Name end
			if t == "boolean" or t == "number" or t == "string" then return val end
			if t == "table" then return val end
			return tostring(val)
		end

		local tools = {}

		tools.list_children = {
			description = "List the direct children of an instance at the given path. Returns names, class names, and whether each child has its own children. Use this to explore the workspace tree progressively.",
			parameters = {
				type = "object",
				properties = {
					path = {type = "string", description = "Instance path like 'game.Workspace' or 'game.Players.PlayerName'."},
					limit = {type = "integer", description = "Maximum children to return (default 100)."}
				},
				required = {"path"}
			},
			run = function(args)
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				local limit = args.limit or 100
				local children = inst:GetChildren()
				local result = {path = getPath(inst), class = inst.ClassName, count = #children, children = {}}
				for i = 1, math.min(#children, limit) do
					local c = children[i]
					table.insert(result.children, {
						name = c.Name,
						class = c.ClassName,
						has_children = #c:GetChildren() > 0,
						path = getPath(c),
					})
				end
				if #children > limit then result.truncated = true end
				return result
			end
		}

		tools.get_properties = {
			description = "Get all readable properties of an instance at the given path. Handles CFrame, Vector3, Color3 etc. by returning serialized strings.",
			parameters = {
				type = "object",
				properties = {
					path = {type = "string"},
					property_names = {type = "array", items = {type = "string"}, description = "Optional filter for specific property names."}
				},
				required = {"path"}
			},
			run = function(args)
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				local filter
				if args.property_names then filter = {} for _,n in ipairs(args.property_names) do filter[n] = true end end
				local result = {path = getPath(inst), class = inst.ClassName, properties = {}}
				local common = {"Name","ClassName","Parent","Archivable","Position","Size","CFrame","Anchored","CanCollide","Transparency","Color","Material","BrickColor","Orientation","Rotation","Velocity","Reflectance","CastShadow","Massless","Locked","Value","Text","TextColor3","BackgroundColor3","Visible","Enabled","Disabled","Source","Playing","SoundId","Volume","TimePosition","IsPlaying","AutoRotate","MaxForce","MaxTorque","Torque","Force","Attachment0","Attachment1"}
				for _, name in ipairs(common) do
					if not filter or filter[name] then
						local ok, val = pcall(function() return inst[name] end)
						if ok and val ~= nil then result.properties[name] = safeSerialize(val) end
					end
				end
				if filter then
					for k, _ in pairs(filter) do
						if result.properties[k] == nil then
							local ok, val = pcall(function() return inst[k] end)
							if ok and val ~= nil then result.properties[k] = safeSerialize(val) end
						end
					end
				end
				return result
			end
		}

		tools.get_attributes = {
			description = "Get all attributes of an instance.",
			parameters = {
				type = "object",
				properties = {path = {type = "string"}},
				required = {"path"}
			},
			run = function(args)
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				local attrs = inst:GetAttributes()
				local result = {path = getPath(inst), attributes = {}}
				for k, v in pairs(attrs) do result.attributes[k] = safeSerialize(v) end
				return result
			end
		}

		tools.get_cframe = {
			description = "Get CFrame components (position + rotation) of a BasePart or Model. Also returns bounding box for models.",
			parameters = {
				type = "object",
				properties = {path = {type = "string"}},
				required = {"path"}
			},
			run = function(args)
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				if inst:IsA("BasePart") then
					return {path = getPath(inst), cframe = safeSerialize(inst.CFrame), position = safeSerialize(inst.Position), size = safeSerialize(inst.Size)}
				elseif inst:IsA("Model") then
					local ok, pivot = pcall(function() return inst:GetPivot() end)
					local ok2, cf, sz = pcall(function() return inst:GetBoundingBox() end)
					return {
						path = getPath(inst),
						pivot = ok and safeSerialize(pivot) or nil,
						bounding_box_cf = ok2 and safeSerialize(cf) or nil,
						bounding_box_size = ok2 and safeSerialize(sz) or nil,
					}
				end
				return {error = "instance is neither BasePart nor Model"}
			end
		}

		tools.get_script_source = {
			description = "Get the source code of a LuaSourceContainer (LocalScript/ModuleScript/Script) via decompile if source isn't directly readable.",
			parameters = {
				type = "object",
				properties = {path = {type = "string"}},
				required = {"path"}
			},
			run = function(args)
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				if not inst:IsA("LuaSourceContainer") then return {error = "not a script"} end
				local src
				local ok, s = pcall(function() return inst.Source end)
				if ok and s and s ~= "" then src = s end
				if not src and env.decompile then
					local ok2, out = pcall(env.decompile, inst)
					if ok2 then src = out end
				end
				if not src then return {error = "could not read source (decompiler unavailable)"} end
				if #src > 40000 then src = src:sub(1, 40000) .. "\n-- [truncated at 40k chars]" end
				return {path = getPath(inst), class = inst.ClassName, source = src}
			end
		}

		tools.open_script_in_notepad = {
			description = "Open a script's source in the Notepad app for the user to inspect.",
			parameters = {
				type = "object",
				properties = {path = {type = "string"}},
				required = {"path"}
			},
			run = function(args)
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				if not inst:IsA("LuaSourceContainer") then return {error = "not a script"} end
				if ScriptViewer and ScriptViewer.ViewScript then
					pcall(ScriptViewer.ViewScript, inst)
					return {opened = true, path = getPath(inst)}
				end
				return {error = "notepad unavailable"}
			end
		}

		tools.copy_path = {
			description = "Copy the full path of an instance to the user's clipboard.",
			parameters = {
				type = "object",
				properties = {path = {type = "string"}},
				required = {"path"}
			},
			run = function(args)
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				local p = getPath(inst)
				if env.setclipboard then pcall(env.setclipboard, p) end
				return {copied = p}
			end
		}

		tools.search = {
			description = "Search the entire DataModel for instances whose Name matches the query (case-insensitive substring). Returns up to `limit` results.",
			parameters = {
				type = "object",
				properties = {
					query = {type = "string"},
					class_filter = {type = "string", description = "Optional class name to filter results."},
					limit = {type = "integer"}
				},
				required = {"query"}
			},
			run = function(args)
				local q = string.lower(args.query or "")
				local limit = args.limit or 30
				local out = {}
				local visited = 0
				local function scan(root)
					if #out >= limit then return end
					local children = root:GetChildren()
					for i = 1, #children do
						if #out >= limit then return end
						local c = children[i]
						visited += 1
						if (visited % 2500) == 0 then task.wait() end
						if string.find(string.lower(c.Name), q, 1, true) then
							if not args.class_filter or c.ClassName == args.class_filter then
								out[#out + 1] = {name = c.Name, class = c.ClassName, path = getPath(c)}
							end
						end
						pcall(scan, c)
					end
				end
				scan(game)
				return {query = args.query, results = out, count = #out}
			end
		}

		tools.get_selected = {
			description = "Get the currently selected instances in the Dark Dex Explorer (what the user has clicked on).",
			run = function()
				if not selection or not selection.List then return {selected = {}, count = 0} end
				local out = {selected = {}}
				for _, node in ipairs(selection.List) do
					if node.Obj then
						table.insert(out.selected, {name = node.Obj.Name, class = node.Obj.ClassName, path = getPath(node.Obj)})
					end
				end
				out.count = #out.selected
				return out
			end
		}

		tools.select_instance = {
			description = "Select an instance in the Dark Dex Explorer (highlights the row and reveals it in the tree).",
			parameters = {
				type = "object",
				properties = {path = {type = "string"}},
				required = {"path"}
			},
			run = function(args)
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				if selection and nodes and nodes[inst] and Explorer and Explorer.ViewNode then
					selection:Set(nodes[inst])
					pcall(Explorer.ViewNode, nodes[inst])
					return {selected = getPath(inst)}
				end
				return {error = "explorer not ready or instance not in tree"}
			end
		}

		tools.get_game_info = {
			description = "Get metadata about the currently running Roblox place: PlaceId, GameId (universe id), JobId (server id), place name, description, creator, current player count, workspace stats.",
			run = function()
				local info = {}
				info.place_id = game.PlaceId
				info.game_id = game.GameId
				local okJob, job = pcall(function() return game.JobId end)
				info.job_id = okJob and job or nil
				local okPlaceVersion, pv = pcall(function() return game.PlaceVersion end)
				info.place_version = okPlaceVersion and pv or nil
				local okPlayers, players = pcall(function() return service.Players:GetPlayers() end)
				if okPlayers then
					info.player_count = #players
					info.players = {}
					for _, p in ipairs(players) do
						table.insert(info.players, {name = p.Name, display_name = p.DisplayName, user_id = p.UserId})
					end
				end
				local okMp, product = pcall(function()
					return service.MarketplaceService:GetProductInfo(game.PlaceId)
				end)
				if okMp and product then
					info.name = product.Name
					info.description = product.Description
					info.creator = product.Creator and product.Creator.Name or nil
					info.creator_id = product.Creator and product.Creator.Id or nil
					info.creator_type = product.Creator and product.Creator.CreatorType or nil
					info.price = product.PriceInRobux
					info.icon_image_id = product.IconImageAssetId
				elseif env.request and game.GameId and game.GameId ~= 0 then
					local hOk, resp = pcall(env.request, {
						Url = "https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId),
						Method = "GET",
					})
					if hOk and type(resp) == "table" and resp.StatusCode == 200 and type(resp.Body) == "string" then
						local jOk, decoded = pcall(httpService.JSONDecode, httpService, resp.Body)
						local entry = jOk and type(decoded) == "table" and type(decoded.data) == "table" and decoded.data[1]
						if type(entry) == "table" then
							info.name = entry.name
							info.description = entry.description
							info.creator = entry.creator and entry.creator.name or nil
							info.creator_id = entry.creator and entry.creator.id or nil
							info.creator_type = entry.creator and entry.creator.type or nil
							info.price = entry.price
						end
					end
				end
				local okWs, wsCount = pcall(function() return #workspace:GetChildren() end)
				if okWs then info.workspace_child_count = wsCount end
				local okWs2, wsDescCount = pcall(function() return #workspace:GetDescendants() end)
				if okWs2 then info.workspace_descendant_count = wsDescCount end
				return info
			end
		}

		tools.get_local_player = {
			description = "Get information about the local player: name, display name, user id, team, and character path if spawned.",
			run = function()
				local out = {}
				if not plr then return {error = "local player unavailable"} end
				out.name = plr.Name
				out.display_name = plr.DisplayName
				out.user_id = plr.UserId
				out.membership_type = tostring(plr.MembershipType)
				local okTeam, team = pcall(function() return plr.Team end)
				out.team = okTeam and team and team.Name or nil
				if plr.Character then
					out.character_path = getPath(plr.Character)
					local hum = plr.Character:FindFirstChildWhichIsA("Humanoid")
					if hum then
						out.health = hum.Health
						out.max_health = hum.MaxHealth
						out.walk_speed = hum.WalkSpeed
						out.jump_power = hum.JumpPower
					end
					local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
					if hrp then out.position = safeSerialize(hrp.Position) end
				end
				return out
			end
		}

		tools.execute_script = {
			description = "Execute a Lua script in the game environment using loadstring. Returns the output (print captures) or error. Use this to manipulate instances, fire remotes, change properties, teleport, etc. Be careful with destructive operations. REQUIRES AllowExecuteScript setting to be enabled.",
			parameters = {
				type = "object",
				properties = {
					code = {type = "string", description = "Lua code to execute."}
				},
				required = {"code"}
			},
			run = function(args)
				if not Settings.AI.AllowExecuteScript then
					return {error = "Execute Script is disabled. Enable it in AI Settings."}
				end
				if not args.code or args.code == "" then return {error = "no code provided"} end
				local output = {}
				local fakeEnv = setmetatable({
					print = function(...)
						local parts = {}
						for i = 1, select("#", ...) do
							parts[i] = tostring(select(i, ...))
						end
						table.insert(output, table.concat(parts, "\t"))
					end,
					warn = function(...)
						local parts = {}
						for i = 1, select("#", ...) do
							parts[i] = tostring(select(i, ...))
						end
						table.insert(output, "[warn] " .. table.concat(parts, "\t"))
					end,
				}, {__index = getfenv()})
				local fn, compileErr = loadstring(args.code)
				if not fn then
					return {error = "compile error: " .. tostring(compileErr)}
				end
				setfenv(fn, fakeEnv)
				local ok, runtimeErr = pcall(fn)
				if not ok then
					return {error = "runtime error: " .. tostring(runtimeErr), output = output}
				end
				return {success = true, output = output}
			end
		}

		tools.fire_remote = {
			description = "Fire a RemoteEvent or invoke a RemoteFunction at the given path with optional arguments. REQUIRES AllowFireRemote setting to be enabled.",
			parameters = {
				type = "object",
				properties = {
					path = {type = "string", description = "Instance path to the RemoteEvent or RemoteFunction."},
					args = {type = "array", items = {type = "string"}, description = "Arguments to pass (strings, numbers, booleans)."}
				},
				required = {"path"}
			},
			run = function(args)
				if not Settings.AI.AllowFireRemote then
					return {error = "Fire Remote is disabled. Enable it in AI Settings."}
				end
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				if inst:IsA("RemoteEvent") then
					local ok, fireErr = pcall(function() inst:FireServer(unpack(args.args or {})) end)
					if not ok then return {error = tostring(fireErr)} end
					return {fired = true, path = getPath(inst), type = "RemoteEvent"}
				elseif inst:IsA("RemoteFunction") then
					local ok, result = pcall(function() return inst:InvokeServer(unpack(args.args or {})) end)
					if not ok then return {error = tostring(result)} end
					return {invoked = true, path = getPath(inst), type = "RemoteFunction", result = tostring(result)}
				end
				return {error = "instance is not a RemoteEvent or RemoteFunction"}
			end
		}

		tools.read_console = {
			description = "Read the latest output from the in-game console/output log. Returns recent messages (print, warn, error).",
			parameters = {
				type = "object",
				properties = {
					limit = {type = "integer", description = "Maximum number of recent messages to return (default 30)."}
				},
				required = {}
			},
			run = function(args)
				local limit = args.limit or 30
				local messages = {}
				if Console and Console.Logs then
					local startIdx = math.max(1, #Console.Logs - limit + 1)
					for i = startIdx, #Console.Logs do
						local log = Console.Logs[i]
						if log then
							table.insert(messages, {type = log.Type or "info", message = tostring(log.Message or log.Text or log)})
						end
					end
				elseif service.LogService then
					local ok, logs = pcall(function() return service.LogService:GetLogHistory() end)
					if ok and logs then
						local startIdx = math.max(1, #logs - limit + 1)
						for i = startIdx, #logs do
							local entry = logs[i]
							table.insert(messages, {type = tostring(entry.messageType), message = entry.message, timestamp = entry.timestamp})
						end
					end
				end
				return {count = #messages, messages = messages}
			end
		}

		tools.set_property = {
			description = "Set a property on an instance. REQUIRES AllowSetProperty setting to be enabled.",
			parameters = {
				type = "object",
				properties = {
					path = {type = "string", description = "Instance path."},
					property = {type = "string", description = "Property name to set."},
					value = {type = "string", description = "Value to set (string, number, boolean). For Vector3 use format 'x,y,z', for Color3 use 'r,g,b' with 0-1 range."}
				},
				required = {"path", "property", "value"}
			},
			run = function(args)
				if not Settings.AI.AllowSetProperty then
					return {error = "Set Property is disabled. Enable it in AI Settings."}
				end
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				local val = args.value
				-- Parse string values into proper types
				if type(val) == "string" then
					if tonumber(val) then
						val = tonumber(val)
					elseif val == "true" then val = true
					elseif val == "false" then val = false
					elseif val:match("^[%d%.%-]+,[%d%.%-]+,[%d%.%-]+$") then
						local parts = string.split(val, ",")
						val = Vector3.new(tonumber(parts[1]) or 0, tonumber(parts[2]) or 0, tonumber(parts[3]) or 0)
					end
				elseif type(val) == "table" then
					if val.x and val.y and val.z then
						val = Vector3.new(val.x, val.y, val.z)
					elseif val.r and val.g and val.b then
						val = Color3.new(val.r, val.g, val.b)
					end
				end
				local ok, setErr = pcall(function() inst[args.property] = val end)
				if not ok then return {error = tostring(setErr)} end
				return {success = true, path = getPath(inst), property = args.property, new_value = tostring(val)}
			end
		}

		tools.clone_instance = {
			description = "Clone an instance and parent it to a target. REQUIRES AllowModifyInstances setting to be enabled.",
			parameters = {
				type = "object",
				properties = {
					path = {type = "string", description = "Instance path to clone."},
					parent_path = {type = "string", description = "Path to parent the clone into (optional, defaults to same parent)."}
				},
				required = {"path"}
			},
			run = function(args)
				if not Settings.AI.AllowModifyInstances then
					return {error = "Modify Instances is disabled. Enable it in AI Settings."}
				end
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				local parent = inst.Parent
				if args.parent_path then
					local p, pErr = resolvePath(args.parent_path)
					if pErr then return {error = "parent: " .. pErr} end
					parent = p
				end
				local ok, clone = pcall(function()
					local c = inst:Clone()
					c.Parent = parent
					return c
				end)
				if not ok then return {error = tostring(clone)} end
				return {success = true, cloned = getPath(clone), parent = getPath(parent)}
			end
		}

		tools.destroy_instance = {
			description = "Destroy an instance permanently. REQUIRES AllowModifyInstances setting to be enabled.",
			parameters = {
				type = "object",
				properties = {
					path = {type = "string", description = "Instance path to destroy."}
				},
				required = {"path"}
			},
			run = function(args)
				if not Settings.AI.AllowModifyInstances then
					return {error = "Modify Instances is disabled. Enable it in AI Settings."}
				end
				local inst, err = resolvePath(args.path)
				if err then return {error = err} end
				local path = getPath(inst)
				local ok, dErr = pcall(function() inst:Destroy() end)
				if not ok then return {error = tostring(dErr)} end
				return {success = true, destroyed = path}
			end
		}

		tools.teleport_player = {
			description = "Teleport the local player's character to a position (Vector3) or to another instance's position. REQUIRES AllowTeleport setting to be enabled.",
			parameters = {
				type = "object",
				properties = {
					position = {type = "string", description = "Target position as 'x,y,z' format (e.g. '100,50,200')."},
					target_path = {type = "string", description = "Instance path to teleport to (uses its Position or CFrame)."}
				},
				required = {}
			},
			run = function(args)
				if not Settings.AI.AllowTeleport then
					return {error = "Teleport is disabled. Enable it in AI Settings."}
				end
				if not plr.Character then return {error = "no character"} end
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
				if not hrp then return {error = "no HumanoidRootPart"} end
				local targetCF
				if args.target_path then
					local inst, err = resolvePath(args.target_path)
					if err then return {error = err} end
					if inst:IsA("BasePart") then
						targetCF = inst.CFrame
					elseif inst:IsA("Model") then
						local ok, pivot = pcall(function() return inst:GetPivot() end)
						if ok then targetCF = pivot else return {error = "cannot get model pivot"} end
					else
						return {error = "target is not a BasePart or Model"}
					end
				elseif args.position then
					local p = args.position
					local x, y, z = 0, 0, 0
					if type(p) == "string" then
						local parts = string.split(p, ",")
						x = tonumber(parts[1]) or 0
						y = tonumber(parts[2]) or 0
						z = tonumber(parts[3]) or 0
					elseif type(p) == "table" then
						x = p.x or p[1] or 0
						y = p.y or p[2] or 0
						z = p.z or p[3] or 0
					end
					targetCF = CFrame.new(x, y, z)
				else
					return {error = "provide position or target_path"}
				end
				local ok, tpErr = pcall(function() hrp.CFrame = targetCF end)
				if not ok then return {error = tostring(tpErr)} end
				return {success = true, teleported_to = tostring(targetCF.Position)}
			end
		}

		AI.Tools = tools

		local cachedToolDecls
		local function buildToolDeclarations()
			if cachedToolDecls then return cachedToolDecls end
			local decls = {}
			for name, tool in pairs(tools) do
				local decl = {name = name, description = tool.description}
				local params = tool.parameters
				if params and params.properties and next(params.properties) ~= nil then
					decl.parameters = params
				end
				decls[#decls + 1] = decl
			end
			cachedToolDecls = {{function_declarations = decls}}
			return cachedToolDecls
		end

		local SystemPrompt = [[You are Dex Copilot, an AI assistant embedded inside Dark Dex — an in-game Roblox debugging/exploration tool similar to Roblox Studio's Explorer/Properties/Console. The user runs Dark Dex to inspect the currently running Roblox place at runtime.

You have tools to explore the DataModel (workspace, services, players, GUIs, scripts, etc.) and to query game metadata. Prefer calling tools over guessing. Chain tool calls when you need more information — the user does not have to confirm each call. When you are done gathering context, produce a concise, well-formatted response.

Available tools include:
- list_children, get_properties, get_attributes, get_cframe: inspect instances progressively
- search: name-based DataModel search
- get_script_source, open_script_in_notepad: read or reveal script code
- copy_path, select_instance, get_selected: interact with the Dark Dex Explorer selection
- get_game_info: PlaceId, GameId, place name/description, creator, player list, workspace stats
- get_local_player: local player details (character path, health, walk speed, position)

Guidelines:
- Do NOT try to dump the entire tree with a single call. Use list_children progressively from `game`, expanding into services the user is asking about.
- When the user asks for properties, prefer get_properties with property_names filter to keep responses small.
- For scripts, use get_script_source. If the source is likely large, tell the user and offer to open it in Notepad via open_script_in_notepad.
- Use get_selected first when the user says "this" or "selected" without specifying a path.
- When copying a path, also print it in your reply.
- Reply in the same language as the user (Turkish or English). Keep responses tight; don't repeat tool results verbatim, summarize them.
- Your responses are rendered with markdown: **bold**, *italic*, `inline code`, and fenced ```code blocks``` all work. Use them to make output readable but don't over-format.]]

		local function callGemini(model, contents, apiKey)
			local url = "https://generativelanguage.googleapis.com/v1beta/models/" .. model .. ":generateContent?key=" .. apiKey
			local body = {
				contents = contents,
				systemInstruction = {parts = {{text = SystemPrompt}}},
				tools = buildToolDeclarations(),
				generationConfig = {
					maxOutputTokens = Settings.AI.MaxOutputTokens or 32768,
					temperature = 0.4,
					thinkingConfig = {thinkingBudget = Settings.AI.ThinkingLevel == "high" and -1 or 0},
				},
			}
			local jsonBody = httpService:JSONEncode(body)
			if not env.request then
				return nil, "executor does not expose an HTTP request function"
			end
			local ok, resp = pcall(env.request, {
				Url = url,
				Method = "POST",
				Headers = {["Content-Type"] = "application/json"},
				Body = jsonBody,
			})
			if not ok then return nil, "request failed: " .. tostring(resp) end
			if resp.StatusCode and resp.StatusCode >= 400 then
				return nil, "HTTP " .. tostring(resp.StatusCode) .. ": " .. tostring(resp.Body):sub(1,400), resp.StatusCode
			end
			local decodeOk, decoded = pcall(function() return httpService:JSONDecode(resp.Body) end)
			if not decodeOk then return nil, "invalid JSON response" end
			if decoded.error then return nil, "API error: " .. tostring(decoded.error.message or "unknown"), tonumber(decoded.error.code) end
			return decoded
		end

		local function xmlEscape(s)
			s = s:gsub("&","&amp;")
			s = s:gsub("<","&lt;")
			s = s:gsub(">","&gt;")
			return s
		end

		local function markdownToRich(text)
			if not text then return "" end
			text = tostring(text)
			-- Extract code blocks first with placeholders to protect them from other substitutions
			local codeBlocks = {}
			text = text:gsub("```(%w*)\n?(.-)```", function(_, code)
				local idx = #codeBlocks + 1
				codeBlocks[idx] = code
				return "\0BLOCK" .. idx .. "\0"
			end)
			local inlineCodes = {}
			text = text:gsub("`([^`\n]+)`", function(code)
				local idx = #inlineCodes + 1
				inlineCodes[idx] = code
				return "\0INLINE" .. idx .. "\0"
			end)
			-- Escape XML in the remaining prose
			text = xmlEscape(text)
			-- Bold: **text**
			text = text:gsub("%*%*(.-)%*%*", "<b>%1</b>")
			-- Italic: *text* (single) — but avoid matching leftover ** already handled
			text = text:gsub("%*([^%*\n]+)%*", "<i>%1</i>")
			-- Headings-ish: ##, ###  → just bold + slightly larger
			text = text:gsub("###%s(.-)\n", "<b>%1</b>\n")
			text = text:gsub("##%s(.-)\n", "<b>%1</b>\n")
			-- Restore inline codes
			text = text:gsub("\0INLINE(%d+)\0", function(idx)
				local raw = inlineCodes[tonumber(idx)] or ""
				return '<font face="RobotoMono" color="rgb(220,220,230)">' .. xmlEscape(raw) .. '</font>'
			end)
			-- Restore code blocks
			text = text:gsub("\0BLOCK(%d+)\0", function(idx)
				local raw = codeBlocks[tonumber(idx)] or ""
				return '<font face="RobotoMono" color="rgb(220,220,230)">' .. xmlEscape(raw) .. '</font>'
			end)
			return text
		end

		local function addBubble(kind, text)
			if not AI.ChatMessages then return end
			local frame = Instance.new("Frame")
			frame.BackgroundTransparency = 1
			frame.Size = UDim2.new(1,-16,0,0)
			frame.AutomaticSize = Enum.AutomaticSize.Y
			frame.LayoutOrder = #AI.MessageBubbles + 1
			frame.Parent = AI.ChatMessages

			local pad = Instance.new("UIPadding", frame)
			pad.PaddingTop = UDim.new(0,4)
			pad.PaddingBottom = UDim.new(0,4)

			local bubble = Instance.new("Frame")
			bubble.BorderSizePixel = 0
			bubble.AutomaticSize = Enum.AutomaticSize.Y
			bubble.Size = UDim2.new(0.9,0,0,0)
			bubble.Parent = frame

			local corner = Instance.new("UICorner", bubble)
			corner.CornerRadius = UDim.new(0,10)

			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.FontFace = UI.F_MED
			label.TextSize = 13
			label.TextWrapped = true
			label.RichText = true
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.TextYAlignment = Enum.TextYAlignment.Top
			label.AutomaticSize = Enum.AutomaticSize.Y
			label.Size = UDim2.new(1,-20,0,0)
			label.Position = UDim2.new(0,10,0,8)
			if kind == "bot" then
				label.Text = markdownToRich(text or "")
			else
				label.Text = xmlEscape(text or "")
			end
			label.TextColor3 = ThemeText
			label.Parent = bubble

			local bLabelPad = Instance.new("UIPadding", label)
			bLabelPad.PaddingBottom = UDim.new(0,8)

			if kind == "user" then
				bubble.BackgroundColor3 = ThemeUserBg
				bubble.AnchorPoint = Vector2.new(1,0)
				bubble.Position = UDim2.new(1,0,0,0)
				label.TextColor3 = UI.Colors.TextBright
			elseif kind == "tool" then
				bubble.BackgroundColor3 = ThemeToolBg
				bubble.Size = UDim2.new(1,0,0,0)
				label.FontFace = UI.M_MED
				label.TextSize = 12
				label.TextColor3 = ThemeSubtle
			else
				bubble.BackgroundColor3 = ThemeBotBg
				bubble.Size = UDim2.new(0.95,0,0,0)
				UI.CushionStroke(bubble, UI.Colors.BezelMid, 0.55, 1.5)

				-- Action buttons (Copy) under bot messages
				local actionsFrame = Instance.new("Frame", bubble)
				actionsFrame.BackgroundTransparency = 1
				actionsFrame.Size = UDim2.new(1,-20,0,22)
				actionsFrame.Position = UDim2.new(0,10,1,-26)
				actionsFrame.AutomaticSize = Enum.AutomaticSize.None
				actionsFrame.LayoutOrder = 999

				local actLayout = Instance.new("UIListLayout", actionsFrame)
				actLayout.FillDirection = Enum.FillDirection.Horizontal
				actLayout.Padding = UDim.new(0,6)
				actLayout.VerticalAlignment = Enum.VerticalAlignment.Center

				-- Copy button
				local copyBtn = Instance.new("TextButton", actionsFrame)
				copyBtn.BackgroundColor3 = UI.Colors.Surface3
				copyBtn.BackgroundTransparency = 0.35
				copyBtn.BorderSizePixel = 0
				copyBtn.FontFace = UI.F_BOLD
				copyBtn.TextSize = 11
				copyBtn.TextColor3 = ThemeSubtle
				copyBtn.Size = UDim2.new(0,52,0,20)
				copyBtn.Text = "Copy"
				copyBtn.AutoButtonColor = false
				UI.Corner(copyBtn, 5)
				UI.BindSurface(copyBtn, UI.Colors.Surface3, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)
				copyBtn.MouseButton1Click:Connect(function()
					if env.setclipboard then
						pcall(env.setclipboard, text or "")
						copyBtn.Text = "Copied"
						copyBtn.TextColor3 = UI.Colors.Success
						task.delay(1.5, function()
							if copyBtn.Parent then
								copyBtn.Text = "Copy"
								copyBtn.TextColor3 = ThemeSubtle
							end
						end)
					end
				end)

				-- Adjust label padding to make room for actions
				bLabelPad.PaddingBottom = UDim.new(0,32)
			end

			table.insert(AI.MessageBubbles, {frame = frame, label = label, kind = kind})
			task.spawn(function()
				task.wait()
				if AI.ChatMessages then
					AI.ChatMessages.CanvasPosition = Vector2.new(0, AI.ChatMessages.AbsoluteCanvasSize.Y)
				end
			end)
			return label
		end

		local function setStatus(text)
			if AI.StatusLabel then AI.StatusLabel.Text = text or "" end
		end

		local function getApiKeys()
			local keys = {}
			local multiRaw = Settings.AI.ApiKeys or ""
			for line in multiRaw:gmatch("[^\n]+") do
				local k = line:match("^%s*(.-)%s*$")
				if k and k ~= "" then table.insert(keys, k) end
			end
			local singleKey = Settings.AI.ApiKey or ""
			if singleKey ~= "" then
				local found = false
				for _, k in ipairs(keys) do if k == singleKey then found = true break end end
				if not found then table.insert(keys, 1, singleKey) end
			end
			return keys
		end

		local function addToolBubble(toolName, argsText)
			if not AI.ChatMessages then return end
			local frame = Instance.new("Frame")
			frame.BackgroundTransparency = 1
			frame.Size = UDim2.new(1,-16,0,0)
			frame.AutomaticSize = Enum.AutomaticSize.Y
			frame.LayoutOrder = #AI.MessageBubbles + 1
			frame.ClipsDescendants = true
			frame.Parent = AI.ChatMessages

			local collapsed = true
			local headerHeight = 26

			local header = Instance.new("TextButton", frame)
			header.BackgroundColor3 = ThemeToolBg
			header.BorderSizePixel = 0
			header.FontFace = UI.M_SEMI
			header.TextSize = 11
			header.TextColor3 = ThemeSubtle
			header.TextXAlignment = Enum.TextXAlignment.Left
			header.AutoButtonColor = false
			header.Size = UDim2.new(1,0,0,headerHeight)
			header.Text = "  >  " .. toolName
			header.TextTruncate = Enum.TextTruncate.AtEnd
			UI.Corner(header, 6)
			UI.BindSurface(header, ThemeToolBg, UI.Colors.Surface2, UI.Colors.SurfacePress)

			local detail = Instance.new("TextLabel", frame)
			detail.BackgroundColor3 = ThemeToolBg
			detail.BorderSizePixel = 0
			detail.FontFace = UI.M_MED
			detail.TextSize = 11
			detail.TextColor3 = ThemeSubtle
			detail.TextXAlignment = Enum.TextXAlignment.Left
			detail.TextYAlignment = Enum.TextYAlignment.Top
			detail.TextWrapped = true
			detail.RichText = true
			detail.Text = argsText
			detail.AutomaticSize = Enum.AutomaticSize.Y
			detail.Size = UDim2.new(1,0,0,0)
			detail.Position = UDim2.new(0,0,0,headerHeight+4)
			detail.Visible = false
			UI.Corner(detail, 6)
			UI.Pad(detail, 8, 8, 6, 6)

			frame.Size = UDim2.new(1,-8,0,headerHeight)

			header.MouseButton1Click:Connect(function()
				collapsed = not collapsed
				if collapsed then
					header.Text = "  >  " .. toolName
					detail.Visible = false
					frame.AutomaticSize = Enum.AutomaticSize.None
					frame.Size = UDim2.new(1,-8,0,headerHeight)
				else
					header.Text = "  v  " .. toolName
					detail.Visible = true
					frame.AutomaticSize = Enum.AutomaticSize.Y
				end
			end)

			table.insert(AI.MessageBubbles, {frame = frame, kind = "tool"})
			task.spawn(function()
				task.wait()
				if AI.ChatMessages then
					AI.ChatMessages.CanvasPosition = Vector2.new(0, AI.ChatMessages.AbsoluteCanvasSize.Y)
				end
			end)
		end

		function AI.RunAgentLoop(userMessage)
			if AI.Running then return end
			AI.Running = true
			AI.SessionCancelled = false
			setStatus("Thinking...")
			AI.UpdateSendButton()

			local apiKeys = getApiKeys()
			if #apiKeys == 0 then
				addBubble("bot", "⚠ Please set your Gemini API key in the Settings panel (⚙ button).")
				AI.Running = false
				setStatus("")
				AI.UpdateSendButton()
				return
			end

			local model = Settings.AI.Model or "gemini-3.6-flash"

			table.insert(AI.History, {role = "user", parts = {{text = userMessage}}})

			local iterations = 0
			local maxIter = math.huge -- unlimited iterations
			while iterations < maxIter and not AI.SessionCancelled do
				iterations = iterations + 1

				-- Try each key, rotate on quota errors
				local decoded, err, statusCode
				local allFailed = true
				for _, key in ipairs(apiKeys) do
					if AI.SessionCancelled then break end
					decoded, err, statusCode = callGemini(model, AI.History, key)
					if decoded then
						allFailed = false
						break
					elseif statusCode == 429 and #apiKeys > 1 then
						-- quota error, try next key silently
						decoded = nil
					else
						allFailed = true
						break
					end
				end

				if AI.SessionCancelled then break end

				if not decoded then
					-- Only show error if all keys failed or single key
					if allFailed then
						addBubble("bot", "⚠ " .. tostring(err))
					end
					break
				end

				local cand = decoded.candidates and decoded.candidates[1]
				if not cand or not cand.content or not cand.content.parts then
					addBubble("bot", "⚠ Empty response from Gemini.")
					break
				end
				local parts = cand.content.parts
				local functionCalls = {}
				local textOut = {}
				for _, part in ipairs(parts) do
					if part.functionCall then
						table.insert(functionCalls, part.functionCall)
					elseif part.text then
						table.insert(textOut, part.text)
					end
				end
				table.insert(AI.History, {role = "model", parts = parts})

				for _, p in ipairs(parts) do
					if p.functionCall and p.functionCall.args and next(p.functionCall.args) == nil then
						p.functionCall.args = nil
					end
				end

				if #textOut > 0 then
					addBubble("bot", table.concat(textOut, "\n"))
				end

				if #functionCalls == 0 then break end

				local respParts = {}
				for _, fc in ipairs(functionCalls) do
					if AI.SessionCancelled then break end
					local tool = tools[fc.name]
					addToolBubble(fc.name, httpService:JSONEncode(fc.args or {}):sub(1,200))
					setStatus("Calling tool: " .. fc.name)
					local result
					if not tool then
						result = {error = "unknown tool: " .. tostring(fc.name)}
					else
						local ok, out = pcall(tool.run, fc.args or {})
						if ok then result = out else result = {error = tostring(out)} end
					end
					table.insert(respParts, {functionResponse = {name = fc.name, response = {content = result}}})
				end
				if AI.SessionCancelled then break end
				table.insert(AI.History, {role = "user", parts = respParts})
				setStatus("Thinking...")
			end

			if iterations >= maxIter and not AI.SessionCancelled then
				addBubble("bot", "⚠ Reached max iterations (" .. maxIter .. "). Ask me to continue if you want more.")
			end

			AI.Running = false
			setStatus("")
			AI.UpdateSendButton()
		end

		function AI.Send()
			if AI.Running then
				-- Stop the running session
				AI.SessionCancelled = true
				return
			end
			if not AI.InputBox then return end
			local text = AI.InputBox.Text
			if not text or text == "" then return end
			AI.InputBox.Text = ""
			addBubble("user", text)
			task.spawn(AI.RunAgentLoop, text)
		end

		function AI.UpdateSendButton()
			if not AI.SendButton then return end
			if AI.Running then
				AI.SendButton.Text = "Stop"
				UI.Tween(AI.SendButton, {BackgroundColor3 = UI.Colors.Danger}, 0.14)
			else
				AI.SendButton.Text = "Send"
				UI.Tween(AI.SendButton, {BackgroundColor3 = ThemeAccent}, 0.14)
			end
		end

		function AI.Clear()
			AI.History = {}
			if AI.ChatMessages then
				for _, child in ipairs(AI.ChatMessages:GetChildren()) do
					if child:IsA("Frame") then child:Destroy() end
				end
			end
			AI.MessageBubbles = {}
		end

		function AI.Init()
			local window = Lib.Window.new()
			window:SetTitle("AI Copilot")
			window:Resize(440, 540)
			AI.Window = window

			local content = window.GuiElems.Content
			content.BackgroundColor3 = ThemeBg

			-- Top action bar
			local settingsBar = Instance.new("Frame")
			settingsBar.BackgroundColor3 = UI.Colors.Surface1
			settingsBar.BorderSizePixel = 0
			settingsBar.Size = UDim2.new(1,0,0,38)
			settingsBar.Parent = content

			local barDivider = Instance.new("Frame", settingsBar)
			barDivider.BackgroundColor3 = UI.Colors.Divider
			barDivider.BackgroundTransparency = 0.55
			barDivider.BorderSizePixel = 0
			barDivider.Position = UDim2.new(0,0,1,-1)
			barDivider.Size = UDim2.new(1,0,0,1)

			-- Settings button
			local settingsBtn = Instance.new("TextButton", settingsBar)
			settingsBtn.BackgroundColor3 = UI.Colors.Surface2
			settingsBtn.BorderSizePixel = 0
			settingsBtn.FontFace = UI.F_BOLD
			settingsBtn.TextSize = 11
			settingsBtn.TextColor3 = ThemeText
			settingsBtn.Position = UDim2.new(0,10,0,6)
			settingsBtn.Size = UDim2.new(0,72,0,26)
			settingsBtn.AutoButtonColor = false
			settingsBtn.Text = "Settings"
			UI.Corner(settingsBtn, 7)
			UI.BindSurface(settingsBtn, UI.Colors.Surface2, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)

			-- Key count label
			local keyCountLabel = Instance.new("TextLabel", settingsBar)
			keyCountLabel.BackgroundTransparency = 1
			keyCountLabel.FontFace = UI.M_SEMI
			keyCountLabel.TextSize = 11
			keyCountLabel.TextColor3 = ThemeSubtle
			keyCountLabel.TextXAlignment = Enum.TextXAlignment.Left
			keyCountLabel.Position = UDim2.new(0,90,0,0)
			keyCountLabel.Size = UDim2.new(0,76,1,0)
			local function refreshKeyCount()
				local keys = getApiKeys()
				if #keys > 0 then
					keyCountLabel.Text = #keys .. " key" .. (#keys > 1 and "s" or "")
					keyCountLabel.TextColor3 = UI.Colors.Success
				else
					keyCountLabel.Text = "No keys"
					keyCountLabel.TextColor3 = UI.Colors.TextDim
				end
			end
			refreshKeyCount()

			-- Clear chat button
			local clearBtn = Instance.new("TextButton", settingsBar)
			clearBtn.BackgroundColor3 = UI.Colors.Surface2
			clearBtn.BorderSizePixel = 0
			clearBtn.FontFace = UI.F_BOLD
			clearBtn.TextSize = 11
			clearBtn.TextColor3 = ThemeSubtle
			clearBtn.Position = UDim2.new(0,170,0,6)
			clearBtn.Size = UDim2.new(0,74,0,26)
			clearBtn.AutoButtonColor = false
			clearBtn.Text = "Clear"
			UI.Corner(clearBtn, 7)
			UI.BindSurface(clearBtn, UI.Colors.Surface2, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)
			clearBtn.MouseButton1Click:Connect(AI.Clear)

			local statusLabel = Instance.new("TextLabel", settingsBar)
			statusLabel.BackgroundTransparency = 1
			statusLabel.FontFace = UI.F_SEMI
			statusLabel.TextSize = 11
			statusLabel.TextColor3 = ThemeAccent
			statusLabel.TextXAlignment = Enum.TextXAlignment.Right
			statusLabel.Position = UDim2.new(0,250,0,0)
			statusLabel.Size = UDim2.new(1,-260,1,0)
			statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
			statusLabel.Text = ""
			AI.StatusLabel = statusLabel

			-- ===== SETTINGS POPUP =====
			local settingsPopup = Instance.new("Frame")
			settingsPopup.BackgroundColor3 = UI.Colors.Surface1
			settingsPopup.BorderSizePixel = 0
			settingsPopup.Size = UDim2.new(1,-20,1,-50)
			settingsPopup.Position = UDim2.new(0,10,0,42)
			settingsPopup.Visible = false
			settingsPopup.ZIndex = 10
			settingsPopup.ClipsDescendants = true
			settingsPopup.Parent = content
			UI.Corner(settingsPopup, 10)
			UI.AttachBezel(settingsPopup, 10, 2.5, 25)

			-- Popup header
			local popTitle = Instance.new("TextLabel", settingsPopup)
			popTitle.BackgroundTransparency = 1
			popTitle.FontFace = UI.F_EXTRA
			popTitle.TextSize = 13
			popTitle.TextColor3 = UI.Colors.TextBright
			popTitle.Position = UDim2.new(0,14,0,10)
			popTitle.Size = UDim2.new(1,-52,0,22)
			popTitle.TextXAlignment = Enum.TextXAlignment.Left
			popTitle.Text = "AI Settings"
			popTitle.ZIndex = 11

			local closePopBtn = Instance.new("TextButton", settingsPopup)
			closePopBtn.BackgroundColor3 = UI.Colors.Surface2
			closePopBtn.BorderSizePixel = 0
			closePopBtn.FontFace = UI.F_BOLD
			closePopBtn.TextSize = 12
			closePopBtn.TextColor3 = ThemeSubtle
			closePopBtn.AutoButtonColor = false
			closePopBtn.Position = UDim2.new(1,-34,0,9)
			closePopBtn.Size = UDim2.new(0,24,0,24)
			closePopBtn.Text = "x"
			closePopBtn.ZIndex = 11
			UI.Corner(closePopBtn, 6)
			UI.BindSurface(closePopBtn, UI.Colors.Surface2, UI.Colors.Danger, UI.Colors.DangerHover)
			closePopBtn.MouseButton1Click:Connect(function()
				settingsPopup.Visible = false
			end)

			-- Scrollable body so settings never clip on smaller window sizes
			local popScroll = Instance.new("ScrollingFrame", settingsPopup)
			popScroll.BackgroundTransparency = 1
			popScroll.BorderSizePixel = 0
			popScroll.Position = UDim2.new(0,0,0,38)
			popScroll.Size = UDim2.new(1,0,1,-86)
			popScroll.CanvasSize = UDim2.new(0,0,0,350)
			popScroll.ScrollBarThickness = 4
			popScroll.ScrollBarImageColor3 = UI.Colors.BezelTop
			popScroll.ZIndex = 11

			-- Model selection
			local modelLbl = Instance.new("TextLabel", popScroll)
			modelLbl.BackgroundTransparency = 1
			modelLbl.FontFace = UI.F_BOLD
			modelLbl.TextSize = 11
			modelLbl.TextColor3 = ThemeSubtle
			modelLbl.TextXAlignment = Enum.TextXAlignment.Left
			modelLbl.Position = UDim2.new(0,14,0,4)
			modelLbl.Size = UDim2.new(1,-28,0,16)
			modelLbl.Text = "MODEL"
			modelLbl.ZIndex = 12

			local modelButton = Instance.new("TextButton", popScroll)
			modelButton.BackgroundColor3 = UI.Colors.Surface2
			modelButton.BorderSizePixel = 0
			modelButton.FontFace = UI.F_SEMI
			modelButton.TextSize = 12
			modelButton.TextColor3 = ThemeText
			modelButton.TextXAlignment = Enum.TextXAlignment.Left
			modelButton.Position = UDim2.new(0,14,0,22)
			modelButton.Size = UDim2.new(1,-28,0,28)
			modelButton.AutoButtonColor = false
			modelButton.ZIndex = 12
			UI.Corner(modelButton, 7)
			UI.Pad(modelButton, 10, 10, 0, 0)
			UI.BindSurface(modelButton, UI.Colors.Surface2, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)

			local function refreshModelLabel()
				local id = Settings.AI.Model
				for _, m in ipairs(Models) do if m.Id == id then modelButton.Text = m.Label return end end
				modelButton.Text = id
			end
			refreshModelLabel()

			modelButton.MouseButton1Click:Connect(function()
				local idx = 1
				for i, m in ipairs(Models) do if m.Id == Settings.AI.Model then idx = i break end end
				local nextM = Models[(idx % #Models) + 1]
				Settings.AI.Model = nextM.Id
				refreshModelLabel()
			end)

			-- API Keys label
			local keysLbl = Instance.new("TextLabel", popScroll)
			keysLbl.BackgroundTransparency = 1
			keysLbl.FontFace = UI.F_BOLD
			keysLbl.TextSize = 11
			keysLbl.TextColor3 = ThemeSubtle
			keysLbl.TextXAlignment = Enum.TextXAlignment.Left
			keysLbl.Position = UDim2.new(0,14,0,60)
			keysLbl.Size = UDim2.new(1,-28,0,16)
			keysLbl.Text = "API KEYS (one per line)"
			keysLbl.ZIndex = 12

			local keysWell = Instance.new("Frame", popScroll)
			keysWell.BackgroundColor3 = ThemeInputBg
			keysWell.BorderSizePixel = 0
			keysWell.Position = UDim2.new(0,14,0,78)
			keysWell.Size = UDim2.new(1,-28,0,110)
			keysWell.ZIndex = 12
			UI.Corner(keysWell, 8)

			local keysBox = Instance.new("TextBox", keysWell)
			keysBox.BackgroundTransparency = 1
			keysBox.BorderSizePixel = 0
			keysBox.FontFace = UI.M_MED
			keysBox.TextSize = 11
			keysBox.TextColor3 = ThemeText
			keysBox.PlaceholderText = "Paste Gemini API keys here..."
			keysBox.PlaceholderColor3 = UI.Colors.TextDim
			keysBox.TextXAlignment = Enum.TextXAlignment.Left
			keysBox.TextYAlignment = Enum.TextYAlignment.Top
			keysBox.ClearTextOnFocus = false
			keysBox.MultiLine = true
			keysBox.TextWrapped = true
			keysBox.Size = UDim2.new(1,0,1,0)
			keysBox.ZIndex = 13
			UI.Pad(keysBox, 10, 10, 8, 8)
			UI.BindFocusWell(keysWell, keysBox)

			-- Preload existing keys
			local existingKeys = Settings.AI.ApiKeys or ""
			if existingKeys == "" and Settings.AI.ApiKey and Settings.AI.ApiKey ~= "" then
				existingKeys = Settings.AI.ApiKey
			end
			keysBox.Text = existingKeys

			-- Security toggles
			local toggleY = 200
			local toggles = {
				{key = "AllowExecuteScript", label = "Allow AI Execute Script"},
				{key = "AllowFireRemote", label = "Allow AI Fire Remote"},
				{key = "AllowSetProperty", label = "Allow AI Set Property"},
				{key = "AllowModifyInstances", label = "Allow AI Clone/Destroy"},
				{key = "AllowTeleport", label = "Allow AI Teleport"},
			}
			local toggleButtons = {}
			for idx, tog in ipairs(toggles) do
				local yPos = toggleY + (idx-1) * 28

				local togBtn = Instance.new("TextButton", popScroll)
				togBtn.BackgroundColor3 = Settings.AI[tog.key] and UI.Colors.Accent or UI.Colors.Surface0
				togBtn.BorderSizePixel = 0
				togBtn.FontFace = UI.F_EXTRA
				togBtn.TextSize = 11
				togBtn.TextColor3 = UI.Colors.TextBright
				togBtn.Size = UDim2.new(0,18,0,18)
				togBtn.Position = UDim2.new(0,14,0,yPos)
				togBtn.Text = Settings.AI[tog.key] and "✓" or ""
				togBtn.AutoButtonColor = false
				togBtn.ZIndex = 12
				UI.Corner(togBtn, 5)
				local tStroke = UI.CushionStroke(togBtn, Settings.AI[tog.key] and UI.Colors.AccentStroke or UI.Colors.BezelMid, Settings.AI[tog.key] and 0.25 or 0.45, 1.5)

				local togLabel = Instance.new("TextLabel", popScroll)
				togLabel.BackgroundTransparency = 1
				togLabel.FontFace = UI.F_SEMI
				togLabel.TextSize = 12
				togLabel.TextColor3 = ThemeText
				togLabel.TextXAlignment = Enum.TextXAlignment.Left
				togLabel.Position = UDim2.new(0,40,0,yPos)
				togLabel.Size = UDim2.new(1,-54,0,18)
				togLabel.Text = tog.label
				togLabel.ZIndex = 12

				togBtn.MouseButton1Click:Connect(function()
					Settings.AI[tog.key] = not Settings.AI[tog.key]
					local on = Settings.AI[tog.key]
					UI.Tween(togBtn, {BackgroundColor3 = on and UI.Colors.Accent or UI.Colors.Surface0}, 0.14)
					UI.Tween(tStroke, {Color = on and UI.Colors.AccentStroke or UI.Colors.BezelMid, Transparency = on and 0.25 or 0.45}, 0.14)
					togBtn.Text = on and "✓" or ""
				end)

				toggleButtons[tog.key] = togBtn
			end

			-- Fixed bottom Save button in popup
			local saveBtn = Instance.new("TextButton", settingsPopup)
			saveBtn.BackgroundColor3 = ThemeAccent
			saveBtn.BorderSizePixel = 0
			saveBtn.FontFace = UI.F_BOLD
			saveBtn.TextSize = 12
			saveBtn.TextColor3 = UI.Colors.TextBright
			saveBtn.Text = "Save Settings"
			saveBtn.AutoButtonColor = false
			saveBtn.Position = UDim2.new(0,14,1,-40)
			saveBtn.Size = UDim2.new(1,-28,0,30)
			saveBtn.ZIndex = 12
			UI.Corner(saveBtn, 8)
			UI.BindSurface(saveBtn, UI.Colors.Accent, UI.Colors.AccentHover, UI.Colors.AccentPress)

			saveBtn.MouseButton1Click:Connect(function()
				local rawText = keysBox.Text or ""
				Settings.AI.ApiKeys = rawText
				local firstKey = ""
				for line in rawText:gmatch("[^\n]+") do
					local k = line:match("^%s*(.-)%s*$")
					if k and k ~= "" then firstKey = k break end
				end
				Settings.AI.ApiKey = firstKey
				if Main.SaveSettings then pcall(Main.SaveSettings) end
				refreshKeyCount()
				settingsPopup.Visible = false
			end)

			-- Open settings popup
			settingsBtn.MouseButton1Click:Connect(function()
				settingsPopup.Visible = not settingsPopup.Visible
				if settingsPopup.Visible then
					local existKeys = Settings.AI.ApiKeys or ""
					if existKeys == "" and Settings.AI.ApiKey and Settings.AI.ApiKey ~= "" then
						existKeys = Settings.AI.ApiKey
					end
					keysBox.Text = existKeys
					refreshModelLabel()
				end
			end)

			-- Chat area
			local chatFrame = Instance.new("ScrollingFrame")
			chatFrame.BackgroundTransparency = 1
			chatFrame.BorderSizePixel = 0
			chatFrame.Position = UDim2.new(0,0,0,38)
			chatFrame.Size = UDim2.new(1,0,1,-(38 + 52))
			chatFrame.CanvasSize = UDim2.new(0,0,0,0)
			chatFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
			chatFrame.ScrollBarThickness = 4
			chatFrame.ScrollBarImageColor3 = UI.Colors.BezelTop
			chatFrame.Parent = content
			local layout = Instance.new("UIListLayout", chatFrame)
			layout.Padding = UDim.new(0,8)
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			UI.Pad(chatFrame, 10, 10, 10, 10)
			AI.ChatMessages = chatFrame

			-- Input area
			local INPUT_MIN_H = 34
			local INPUT_MAX_H = 104
			local INPUT_BAR_PAD = 18

			local inputBar = Instance.new("Frame")
			inputBar.BackgroundColor3 = UI.Colors.Surface1
			inputBar.BorderSizePixel = 0
			inputBar.Position = UDim2.new(0,0,1,-(INPUT_MIN_H + INPUT_BAR_PAD))
			inputBar.Size = UDim2.new(1,0,0,INPUT_MIN_H + INPUT_BAR_PAD)
			inputBar.Parent = content

			local inBarDivider = Instance.new("Frame", inputBar)
			inBarDivider.BackgroundColor3 = UI.Colors.Divider
			inBarDivider.BackgroundTransparency = 0.55
			inBarDivider.BorderSizePixel = 0
			inBarDivider.Size = UDim2.new(1,0,0,1)

			local inputBox = Instance.new("TextBox", inputBar)
			inputBox.BackgroundColor3 = ThemeInputBg
			inputBox.BorderSizePixel = 0
			inputBox.FontFace = UI.F_MED
			inputBox.TextSize = 13
			inputBox.TextColor3 = ThemeText
			inputBox.PlaceholderText = "Ask about workspace, scripts, properties..."
			inputBox.PlaceholderColor3 = UI.Colors.TextDim
			inputBox.TextXAlignment = Enum.TextXAlignment.Left
			inputBox.TextYAlignment = Enum.TextYAlignment.Top
			inputBox.ClearTextOnFocus = false
			inputBox.MultiLine = true
			inputBox.TextWrapped = true
			inputBox.Position = UDim2.new(0,10,0,9)
			inputBox.Size = UDim2.new(1,-92,0,INPUT_MIN_H)
			inputBox.AutomaticSize = Enum.AutomaticSize.Y
			inputBox.Text = ""
			UI.Corner(inputBox, 8)
			UI.Pad(inputBox, 10, 10, 8, 8)
			UI.BindFocusWell(inputBox, inputBox)
			local ibSizeConstraint = Instance.new("UISizeConstraint", inputBox)
			ibSizeConstraint.MinSize = Vector2.new(0, INPUT_MIN_H)
			ibSizeConstraint.MaxSize = Vector2.new(math.huge, INPUT_MAX_H)
			AI.InputBox = inputBox

			local function updateInputBarSize()
				local boxH = math.clamp(inputBox.AbsoluteSize.Y, INPUT_MIN_H, INPUT_MAX_H)
				local barH = boxH + INPUT_BAR_PAD
				inputBar.Size = UDim2.new(1,0,0,barH)
				inputBar.Position = UDim2.new(0,0,1,-barH)
				chatFrame.Size = UDim2.new(1,0,1,-(38 + barH))
				if AI.SendButton then
					AI.SendButton.Position = UDim2.new(1,-74,0, math.floor((barH - 32)/2))
				end
			end
			inputBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateInputBarSize)
			inputBox:GetPropertyChangedSignal("Text"):Connect(function()
				task.defer(updateInputBarSize)
			end)

			local sendBtn = Instance.new("TextButton", inputBar)
			sendBtn.BackgroundColor3 = ThemeAccent
			sendBtn.BorderSizePixel = 0
			sendBtn.FontFace = UI.F_BOLD
			sendBtn.TextSize = 12
			sendBtn.TextColor3 = UI.Colors.TextBright
			sendBtn.Text = "Send"
			sendBtn.AutoButtonColor = false
			sendBtn.Position = UDim2.new(1,-74,0,10)
			sendBtn.Size = UDim2.new(0,64,0,32)
			UI.Corner(sendBtn, 8)
			sendBtn.MouseEnter:Connect(function()
				UI.Tween(sendBtn, {BackgroundColor3 = AI.Running and UI.Colors.DangerHover or UI.Colors.AccentHover}, 0.12)
			end)
			sendBtn.MouseLeave:Connect(function()
				UI.Tween(sendBtn, {BackgroundColor3 = AI.Running and UI.Colors.Danger or ThemeAccent}, 0.14)
			end)
			sendBtn.MouseButton1Click:Connect(AI.Send)
			AI.SendButton = sendBtn

			-- Shift+Enter = new line, Enter = send
			service.UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if not inputBox:IsFocused() then return end
				if input.KeyCode == Enum.KeyCode.Return and not service.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and not service.UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then
					task.defer(function()
						local txt = inputBox.Text
						if txt:sub(-1) == "\n" then
							inputBox.Text = txt:sub(1, -2)
						end
						AI.Send()
					end)
				end
			end)

			addBubble("bot", "Hi — I'm your Dex Copilot. Open Settings to add your Gemini API key(s) and ask me anything about this game's DataModel.")
		end

		return AI
	end)()

	-- ===== SCRIPT EXECUTOR MODULE =====
	Main.ScriptExec = (function()
		local Executor = {}

		function Executor.Init()
			local window = Lib.Window.new()
			window:SetTitle("Script Executor")
			window:Resize(440, 320)
			Executor.Window = window

			local content = window.GuiElems.Content
			content.BackgroundColor3 = UI.Colors.Surface1

			-- Recessed Code well
			local codeWell = Instance.new("Frame", content)
			codeWell.BackgroundColor3 = UI.Colors.Surface0
			codeWell.BorderSizePixel = 0
			codeWell.ClipsDescendants = true
			codeWell.Position = UDim2.new(0, 10, 0, 10)
			codeWell.Size = UDim2.new(1, -20, 1, -60)
			UI.Corner(codeWell, 10)

			local codeBox = Instance.new("TextBox", codeWell)
			codeBox.BackgroundTransparency = 1
			codeBox.BorderSizePixel = 0
			codeBox.FontFace = UI.M_SEMI
			codeBox.TextSize = 13
			codeBox.TextColor3 = UI.Colors.Text
			codeBox.PlaceholderText = "-- Write Luau code here..."
			codeBox.PlaceholderColor3 = UI.Colors.TextDim
			codeBox.TextXAlignment = Enum.TextXAlignment.Left
			codeBox.TextYAlignment = Enum.TextYAlignment.Top
			codeBox.ClearTextOnFocus = false
			codeBox.MultiLine = true
			codeBox.TextWrapped = true
			codeBox.Position = UDim2.new(0, 0, 0, 0)
			codeBox.Size = UDim2.new(1, 0, 1, 0)
			codeBox.Text = ""
			UI.Pad(codeBox, 12, 12, 10, 10)
			UI.BindFocusWell(codeWell, codeBox)
			Executor.CodeBox = codeBox

			-- Execute button (Emerald CTA)
			local execBtn = Instance.new("TextButton", content)
			execBtn.BackgroundColor3 = UI.Colors.Success
			execBtn.BorderSizePixel = 0
			execBtn.FontFace = UI.F_BOLD
			execBtn.TextSize = 13
			execBtn.TextColor3 = UI.Colors.White
			execBtn.Text = "Execute"
			execBtn.AutoButtonColor = false
			execBtn.Position = UDim2.new(0, 10, 1, -40)
			execBtn.Size = UDim2.new(1, -96, 0, 30)
			UI.Corner(execBtn, 8)
			UI.BindSurface(execBtn, UI.Colors.Success, UI.Colors.SuccessHover, UI.Colors.SuccessPress)

			execBtn.MouseButton1Click:Connect(function()
				local code = codeBox.Text
				if not code or code == "" then return end
				local fn, err = loadstring(code)
				if not fn then
					warn("[Executor] Compile error: " .. tostring(err))
					return
				end
				local ok, runtimeErr = pcall(fn)
				if not ok then
					warn("[Executor] Runtime error: " .. tostring(runtimeErr))
				end
			end)

			-- Clear button
			local clearBtn = Instance.new("TextButton", content)
			clearBtn.BackgroundColor3 = UI.Colors.Surface3
			clearBtn.BorderSizePixel = 0
			clearBtn.FontFace = UI.F_BOLD
			clearBtn.TextSize = 12
			clearBtn.TextColor3 = UI.Colors.Text
			clearBtn.Text = "Clear"
			clearBtn.AutoButtonColor = false
			clearBtn.Position = UDim2.new(1, -78, 1, -40)
			clearBtn.Size = UDim2.new(0, 68, 0, 30)
			UI.Corner(clearBtn, 8)
			UI.BindSurface(clearBtn, UI.Colors.Surface3, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)
			clearBtn.MouseButton1Click:Connect(function()
				codeBox.Text = ""
			end)
		end

		return Executor
	end)()
	-- DarkDex MCP Bridge Client (WebSocket + HTTP Long-Poll Fallback)
	Main.MCP = (function()
		local MCP = {}
		local HttpService = service.HttpService

		MCP.Connected = false
		MCP.Transport = "none" -- "ws" | "http" | "none"
		MCP.StatusText = "Disconnected"
		MCP.RequestCount = 0
		MCP.LastError = ""
		MCP.ClientId = nil
		MCP.StatusListeners = {}

		local running = false
		local loopGeneration = 0
		local activeWs = nil

		MCP.Presets = {
			ReadOnly = {
				Inspect = true, Decompile = true, Execute = false,
				Modify = false, Remotes = false, UIAuto = false, Files = false,
			},
			Developer = {
				Inspect = true, Decompile = true, Execute = true,
				Modify = true, Remotes = false, UIAuto = true, Files = false,
			},
			FullAccess = {
				Inspect = true, Decompile = true, Execute = true,
				Modify = true, Remotes = true, UIAuto = true, Files = true,
			},
		}

		local function notifyStatus()
			for i = 1, #MCP.StatusListeners do
				pcall(MCP.StatusListeners[i], MCP.Connected, MCP.StatusText, MCP.Transport, MCP.RequestCount)
			end
		end

		function MCP.OnStatusChanged(fn)
			table.insert(MCP.StatusListeners, fn)
		end

		local function setStatus(connected, text, transport)
			MCP.Connected = connected
			MCP.StatusText = text
			if transport ~= nil then MCP.Transport = transport end
			notifyStatus()
		end

		function MCP.ApplyPreset(presetName)
			local preset = MCP.Presets[presetName]
			if not preset then return end
			Settings.MCP.Preset = presetName
			for k, v in pairs(preset) do
				Settings.MCP.Permissions[k] = v
			end
			if Main.SaveSettings then pcall(Main.SaveSettings) end
			notifyStatus()
		end

		function MCP.DetectPreset()
			local p = Settings.MCP.Permissions
			for name, tbl in pairs(MCP.Presets) do
				local match = true
				for k, v in pairs(tbl) do
					if (p[k] and true or false) ~= v then
						match = false
						break
					end
				end
				if match then
					Settings.MCP.Preset = name
					return name
				end
			end
			Settings.MCP.Preset = "Custom"
			return "Custom"
		end

		local function hasPerm(permKey)
			if not Settings.MCP or not Settings.MCP.Enabled then
				return false, "MCP Bridge is disabled in DarkDex Settings."
			end
			if not permKey then return true end
			local perms = Settings.MCP.Permissions
			if perms and perms[permKey] then return true end
			return false, "Permission denied: '" .. tostring(permKey) .. "' is disabled in DarkDex Settings -> MCP Bridge (Current preset: " .. tostring(Settings.MCP.Preset or "Custom") .. ")."
		end

		-- Safe Roblox -> JSON serializer
		local function getInstPath(inst)
			if not inst then return "nil" end
			local parts = {}
			local cur = inst
			local safety = 0
			while cur and cur ~= game and safety < 50 do
				table.insert(parts, 1, cur.Name)
				cur = cur.Parent
				safety = safety + 1
			end
			if cur == game then
				return "game." .. table.concat(parts, ".")
			end
			return table.concat(parts, ".")
		end

		local function resolvePath(path)
			if not path or path == "" then return nil, "empty path" end
			if path == "game" then return game, nil end
			if path == "workspace" or path == "Workspace" then return workspace, nil end
			local cur = game
			local rest = path
			if rest:sub(1, 5) == "game." then
				rest = rest:sub(6)
			elseif rest:sub(1, 10) == "workspace." then
				cur = workspace
				rest = rest:sub(11)
			elseif rest:sub(1, 10) == "Workspace." then
				cur = workspace
				rest = rest:sub(11)
			end
			for seg in string.gmatch(rest, "([^%.]+)") do
				local ok, child = pcall(function() return cur:FindFirstChild(seg) end)
				if ok and child then
					cur = child
				elseif cur == game then
					local ok2, srv = pcall(function() return game:GetService(seg) end)
					if ok2 and srv then
						cur = srv
					else
						return nil, "not found: '" .. seg .. "' under " .. getInstPath(cur)
					end
				else
					return nil, "not found: '" .. seg .. "' under " .. getInstPath(cur)
				end
			end
			return cur, nil
		end

		local function serialize(val, depth)
			depth = depth or 0
			if depth > 5 then return tostring(val) end
			local t = typeof(val)
			if t == "nil" or t == "boolean" or t == "number" then
				if t == "number" and (val ~= val or val == math.huge or val == -math.huge) then
					return tostring(val)
				end
				return val
			elseif t == "string" then
				if #val > 8000 then return val:sub(1, 8000) .. "...(truncated)" end
				return val
			elseif t == "Instance" then
				return { _type = "Instance", className = val.ClassName, name = val.Name, path = getInstPath(val) }
			elseif t == "Vector3" then
				return { _type = "Vector3", x = val.X, y = val.Y, z = val.Z }
			elseif t == "Vector2" then
				return { _type = "Vector2", x = val.X, y = val.Y }
			elseif t == "CFrame" then
				local p = val.Position
				local rx, ry, rz = val:ToEulerAnglesXYZ()
				return { _type = "CFrame", x = p.X, y = p.Y, z = p.Z, rx = math.deg(rx), ry = math.deg(ry), rz = math.deg(rz) }
			elseif t == "Color3" then
				return { _type = "Color3", r = math.floor(val.R * 255 + 0.5), g = math.floor(val.G * 255 + 0.5), b = math.floor(val.B * 255 + 0.5) }
			elseif t == "BrickColor" then
				return { _type = "BrickColor", name = val.Name }
			elseif t == "UDim" then
				return { _type = "UDim", scale = val.Scale, offset = val.Offset }
			elseif t == "UDim2" then
				return { _type = "UDim2", xs = val.X.Scale, xo = val.X.Offset, ys = val.Y.Scale, yo = val.Y.Offset }
			elseif t == "EnumItem" then
				return tostring(val)
			elseif t == "NumberRange" then
				return { _type = "NumberRange", min = val.Min, max = val.Max }
			elseif t == "Rect" then
				return { _type = "Rect", minX = val.Min.X, minY = val.Min.Y, maxX = val.Max.X, maxY = val.Max.Y }
			elseif t == "table" then
				local isArr = true
				local count = 0
				for k in pairs(val) do
					count = count + 1
					if type(k) ~= "number" or k < 1 or k > count + 4 or math.floor(k) ~= k then
						isArr = false
					end
					if count > 200 then break end
				end
				local out = {}
				if isArr then
					local n = math.min(#val, 200)
					for i = 1, n do
						out[i] = serialize(val[i], depth + 1)
					end
				else
					local c = 0
					for k, v in pairs(val) do
						c = c + 1
						if c > 200 then out["_truncated"] = true break end
						out[tostring(k)] = serialize(v, depth + 1)
					end
				end
				return out
			end
			return tostring(val)
		end

		local function parseValue(raw, targetType)
			if type(raw) == "table" then
				local ty = raw._type or targetType
				if ty == "Vector3" or (raw.x ~= nil and raw.y ~= nil and raw.z ~= nil and raw.rx == nil) then
					return Vector3.new(tonumber(raw.x) or 0, tonumber(raw.y) or 0, tonumber(raw.z) or 0)
				elseif ty == "Vector2" or (raw.x ~= nil and raw.y ~= nil and raw.z == nil) then
					return Vector2.new(tonumber(raw.x) or 0, tonumber(raw.y) or 0)
				elseif ty == "Color3" or (raw.r ~= nil and raw.g ~= nil and raw.b ~= nil) then
					local r, g, b = tonumber(raw.r) or 0, tonumber(raw.g) or 0, tonumber(raw.b) or 0
					if r > 1 or g > 1 or b > 1 then return Color3.fromRGB(r, g, b) end
					return Color3.new(r, g, b)
				elseif ty == "UDim2" or (raw.xs ~= nil or raw.xo ~= nil) then
					return UDim2.new(tonumber(raw.xs) or 0, tonumber(raw.xo) or 0, tonumber(raw.ys) or 0, tonumber(raw.yo) or 0)
				elseif ty == "UDim" or (raw.scale ~= nil and raw.offset ~= nil) then
					return UDim.new(tonumber(raw.scale) or 0, tonumber(raw.offset) or 0)
				elseif ty == "CFrame" then
					local cf = CFrame.new(tonumber(raw.x) or 0, tonumber(raw.y) or 0, tonumber(raw.z) or 0)
					if raw.rx or raw.ry or raw.rz then
						cf = cf * CFrame.Angles(math.rad(tonumber(raw.rx) or 0), math.rad(tonumber(raw.ry) or 0), math.rad(tonumber(raw.rz) or 0))
					end
					return cf
				elseif ty == "BrickColor" and raw.name then
					return BrickColor.new(tostring(raw.name))
				elseif ty == "Instance" and raw.path then
					local inst = resolvePath(raw.path)
					return inst
				end
			elseif type(raw) == "string" then
				if raw:sub(1, 5) == "Enum." then
					local parts = string.split(raw, ".")
					if #parts == 3 then
						local ok, e = pcall(function() return Enum[parts[2]][parts[3]] end)
						if ok then return e end
					end
				elseif targetType == "Color3" and raw:sub(1, 1) == "#" and #raw == 7 then
					local ok, c = pcall(Color3.fromHex, raw)
					if ok then return c end
				elseif targetType == "Instance" then
					return resolvePath(raw)
				end
			end
			return raw
		end

		local function getClientMeta()
			local lp = service.Players.LocalPlayer
			local char = lp and lp.Character
			local execName = "Unknown"
			if Main.Executor then execName = tostring(Main.Executor)
			elseif env.identifyexecutor then
				local ok, n = pcall(env.identifyexecutor)
				if ok and n then execName = tostring(n) end
			end
			return {
				clientId = MCP.ClientId,
				placeId = game.PlaceId,
				universeId = game.GameId,
				jobId = game.JobId,
				username = lp and lp.Name or "Unknown",
				displayName = lp and lp.DisplayName or "Unknown",
				userId = lp and lp.UserId or 0,
				hasCharacter = char ~= nil,
				executor = execName,
				dexVersion = Main.Version,
				theme = UI.ActiveTheme,
				preset = Settings.MCP.Preset,
				permissions = Settings.MCP.Permissions,
			}
		end

		-- ===== MCP TOOL HANDLERS =====
		local toolHandlers = {}

		toolHandlers.get_game_info = {
			perm = "Inspect",
			fn = function()
				local meta = getClientMeta()
				local stats = service.Stats
				local lp = service.Players.LocalPlayer
				local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				meta.playerCount = #service.Players:GetPlayers()
				meta.position = hrp and serialize(hrp.Position) or nil
				meta.workspaceChildren = #workspace:GetChildren()
				pcall(function()
					meta.memoryMb = math.floor(stats:GetTotalMemoryUsageMb() * 10 + 0.5) / 10
				end)
				return meta
			end,
		}

		toolHandlers.get_permissions = {
			perm = nil,
			fn = function()
				return {
					enabled = Settings.MCP.Enabled,
					preset = Settings.MCP.Preset,
					permissions = Settings.MCP.Permissions,
				}
			end,
		}

		toolHandlers.get_descendants_tree = {
			perm = "Inspect",
			fn = function(args)
				local root, err = resolvePath(args.path or "game")
				if not root then return { error = err } end
				local maxDepth = math.clamp(tonumber(args.depth) or 2, 1, 8)
				local maxNodes = math.clamp(tonumber(args.maxNodes) or 250, 1, 2000)
				local classFilter = args.classFilter
				local count = 0

				local function walk(inst, d)
					count = count + 1
					local node = {
						name = inst.Name,
						className = inst.ClassName,
						path = getInstPath(inst),
					}
					local ok, kids = pcall(inst.GetChildren, inst)
					if ok and kids then
						node.childCount = #kids
						if d < maxDepth and #kids > 0 and count < maxNodes then
							local list = {}
							for i = 1, #kids do
								if count >= maxNodes then
									node.truncated = true
									break
								end
								local c = kids[i]
								if not classFilter or classFilter == "" or c:IsA(classFilter) or d + 1 < maxDepth then
									list[#list + 1] = walk(c, d + 1)
								end
							end
							node.children = list
						end
					end
					return node
				end
				return walk(root, 0)
			end,
		}

		toolHandlers.search_instances = {
			perm = "Inspect",
			fn = function(args)
				local root, err = resolvePath(args.root or "game")
				if not root then return { error = err } end
				local nameQ = args.name and string.lower(tostring(args.name)) or nil
				local classQ = args.className and tostring(args.className) or nil
				local tagQ = args.tag and tostring(args.tag) or nil
				local attrQ = args.attribute and tostring(args.attribute) or nil
				local limit = math.clamp(tonumber(args.limit) or 80, 1, 500)
				local results = {}
				local ok, descs = pcall(root.GetDescendants, root)
				if not ok then return { error = tostring(descs) } end

				for i = 1, #descs do
					local inst = descs[i]
					local match = true
					if nameQ and not string.find(string.lower(inst.Name), nameQ, 1, true) then match = false end
					if match and classQ and not inst:IsA(classQ) then match = false end
					if match and tagQ and not service.CollectionService:HasTag(inst, tagQ) then match = false end
					if match and attrQ and inst:GetAttribute(attrQ) == nil then match = false end
					if match then
						results[#results + 1] = {
							name = inst.Name,
							className = inst.ClassName,
							path = getInstPath(inst),
						}
						if #results >= limit then break end
					end
				end
				return { count = #results, results = results }
			end,
		}

		toolHandlers.get_instance_properties = {
			perm = "Inspect",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				local props = {}
				local filter = args.filter and string.lower(tostring(args.filter)) or nil
				if API and API.GetMember then
					local members = API.GetMember(inst.ClassName, "Properties") or {}
					for i = 1, #members do
						local m = members[i]
						if not m.Tags.NotScriptable and (not filter or string.find(string.lower(m.Name), filter, 1, true)) then
							local ok, val = pcall(function() return inst[m.Name] end)
							if ok then
								props[m.Name] = serialize(val, 1)
							end
						end
					end
				else
					props.Name = inst.Name
					props.ClassName = inst.ClassName
					props.Parent = inst.Parent and getInstPath(inst.Parent) or nil
				end
				local attrs = {}
				pcall(function()
					for k, v in pairs(inst:GetAttributes()) do
						attrs[k] = serialize(v, 1)
					end
				end)
				local tags = {}
				pcall(function() tags = service.CollectionService:GetTags(inst) end)
				return {
					path = getInstPath(inst),
					className = inst.ClassName,
					properties = props,
					attributes = attrs,
					tags = tags,
				}
			end,
		}

		toolHandlers.get_property = {
			perm = "Inspect",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				local prop = tostring(args.property or "")
				if args.isAttribute then
					return { path = getInstPath(inst), attribute = prop, value = serialize(inst:GetAttribute(prop), 0) }
				end
				local ok, val = pcall(function() return inst[prop] end)
				if not ok then return { error = tostring(val) } end
				return { path = getInstPath(inst), property = prop, value = serialize(val, 0) }
			end,
		}

		toolHandlers.list_players = {
			perm = "Inspect",
			fn = function()
				local out = {}
				for _, p in ipairs(service.Players:GetPlayers()) do
					local char = p.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					out[#out + 1] = {
						name = p.Name,
						displayName = p.DisplayName,
						userId = p.UserId,
						isLocal = (p == service.Players.LocalPlayer),
						team = p.Team and p.Team.Name or nil,
						hasCharacter = char ~= nil,
						position = hrp and serialize(hrp.Position) or nil,
						health = hum and hum.Health or nil,
						maxHealth = hum and hum.MaxHealth or nil,
					}
				end
				return { count = #out, players = out }
			end,
		}

		toolHandlers.get_nil_instances = {
			perm = "Inspect",
			fn = function(args)
				if not env.getnilinstances then return { error = "getnilinstances not supported by executor" } end
				local nameQ = args.name and string.lower(tostring(args.name)) or nil
				local classQ = args.className and tostring(args.className) or nil
				local limit = math.clamp(tonumber(args.limit) or 100, 1, 500)
				local ok, list = pcall(env.getnilinstances)
				if not ok then return { error = tostring(list) } end
				local out = {}
				for i = 1, #list do
					local inst = list[i]
					if typeof(inst) == "Instance" then
						local match = true
						if nameQ and not string.find(string.lower(inst.Name), nameQ, 1, true) then match = false end
						if match and classQ and not inst:IsA(classQ) then match = false end
						if match then
							out[#out + 1] = { name = inst.Name, className = inst.ClassName }
							if #out >= limit then break end
						end
					end
				end
				return { count = #out, instances = out }
			end,
		}

		toolHandlers.get_tagged = {
			perm = "Inspect",
			fn = function(args)
				local tag = tostring(args.tag or "")
				if tag == "" then return { error = "tag required" } end
				local list = service.CollectionService:GetTagged(tag)
				local limit = math.clamp(tonumber(args.limit) or 100, 1, 500)
				local out = {}
				for i = 1, math.min(#list, limit) do
					out[#out + 1] = { name = list[i].Name, className = list[i].ClassName, path = getInstPath(list[i]) }
				end
				return { tag = tag, count = #list, results = out }
			end,
		}

		toolHandlers.dump_visible_ui = {
			perm = "Inspect",
			fn = function(args)
				local lp = service.Players.LocalPlayer
				local pgui = lp and lp:FindFirstChildOfClass("PlayerGui")
				if not pgui then return { error = "PlayerGui not found" } end
				local root = pgui
				if args.path and args.path ~= "" then
					local r, err = resolvePath(args.path)
					if not r then return { error = err } end
					root = r
				end
				local limit = math.clamp(tonumber(args.limit) or 120, 1, 400)
				local out = {}
				local function visit(obj)
					if #out >= limit then return end
					if obj:IsA("ScreenGui") and not obj.Enabled then return end
					if obj:IsA("GuiObject") and not obj.Visible then return end
					if obj:IsA("TextButton") or obj:IsA("ImageButton") or obj:IsA("TextLabel") or obj:IsA("TextBox") then
						local sz = obj.AbsoluteSize
						if sz.X > 0 and sz.Y > 0 then
							local txt = (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) and obj.Text or nil
							if (txt and txt ~= "") or obj:IsA("GuiButton") or obj:IsA("TextBox") then
								out[#out + 1] = {
									className = obj.ClassName,
									name = obj.Name,
									path = getInstPath(obj),
									text = txt and txt:sub(1, 200) or nil,
									pos = { x = math.floor(obj.AbsolutePosition.X), y = math.floor(obj.AbsolutePosition.Y) },
									size = { w = math.floor(sz.X), h = math.floor(sz.Y) },
								}
							end
						end
					end
					for _, c in ipairs(obj:GetChildren()) do
						visit(c)
						if #out >= limit then break end
					end
				end
				visit(root)
				return { count = #out, elements = out }
			end,
		}

		toolHandlers.get_selected = {
			perm = "Inspect",
			fn = function()
				local out = {}
				if Explorer and Explorer.Selection and Explorer.Selection.List then
					for _, node in ipairs(Explorer.Selection.List) do
						if node.Obj then
							out[#out + 1] = { name = node.Obj.Name, className = node.Obj.ClassName, path = getInstPath(node.Obj) }
						end
					end
				end
				return { count = #out, selected = out }
			end,
		}

		toolHandlers.select_instance = {
			perm = "Inspect",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				local nodeMap = (Explorer and Explorer.Nodes) or nodes
				local sel = (Explorer and Explorer.Selection) or selection
				if nodeMap and sel then
					local node = nodeMap[inst]
					if node then
						sel:Set(node)
						if Explorer and Explorer.ViewNode then pcall(Explorer.ViewNode, node) end
						return { ok = true, path = getInstPath(inst) }
					end
				end
				return { error = "Instance not indexed in Explorer" }
			end,
		}

		toolHandlers.search_scripts = {
			perm = "Decompile",
			fn = function(args)
				local root, err = resolvePath(args.root or "game")
				if not root then return { error = err } end
				local nameQ = args.name and string.lower(tostring(args.name)) or nil
				local limit = math.clamp(tonumber(args.limit) or 100, 1, 500)
				local results = {}
				local ok, descs = pcall(root.GetDescendants, root)
				if not ok then return { error = tostring(descs) } end
				for i = 1, #descs do
					local inst = descs[i]
					if inst:IsA("LuaSourceContainer") then
						if not nameQ or string.find(string.lower(inst.Name), nameQ, 1, true) then
							results[#results + 1] = {
								name = inst.Name,
								className = inst.ClassName,
								path = getInstPath(inst),
							}
							if #results >= limit then break end
						end
					end
				end
				return { count = #results, scripts = results }
			end,
		}

		toolHandlers.get_script_content = {
			perm = "Decompile",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				if not inst:IsA("LuaSourceContainer") then return { error = "Instance is not a script: " .. inst.ClassName } end
				local src = nil
				if env.decompile then
					local ok, out = pcall(env.decompile, inst)
					if ok and type(out) == "string" then src = out end
				end
				if not src then
					local ok, s = pcall(function() return inst.Source end)
					if ok and type(s) == "string" then src = s end
				end
				if not src then return { error = "Could not decompile script (no decompiler available)" } end
				local lines = string.split(src, "\n")
				local startL = math.max(1, tonumber(args.startLine) or 1)
				local endL = math.min(#lines, tonumber(args.endLine) or math.min(#lines, startL + 399))
				local slice = {}
				for i = startL, endL do
					slice[#slice + 1] = lines[i]
				end
				return {
					path = getInstPath(inst),
					className = inst.ClassName,
					totalLines = #lines,
					startLine = startL,
					endLine = endL,
					content = table.concat(slice, "\n"),
				}
			end,
		}

		toolHandlers.script_grep = {
			perm = "Decompile",
			fn = function(args)
				local pattern = tostring(args.query or "")
				if pattern == "" then return { error = "query required" } end
				local root, err = resolvePath(args.root or "game.ReplicatedStorage")
				if not root then return { error = err } end
				local maxScripts = math.clamp(tonumber(args.maxScripts) or 25, 1, 100)
				local maxMatches = math.clamp(tonumber(args.maxMatches) or 50, 1, 200)
				local lowerQ = string.lower(pattern)
				local matches = {}
				local scanned = 0

				local ok, descs = pcall(root.GetDescendants, root)
				if not ok then return { error = tostring(descs) } end
				for i = 1, #descs do
					if scanned >= maxScripts or #matches >= maxMatches then break end
					local inst = descs[i]
					if inst:IsA("LocalScript") or inst:IsA("ModuleScript") then
						scanned = scanned + 1
						local okD, src = pcall(env.decompile or function() return "" end, inst)
						if okD and type(src) == "string" and #src > 0 then
							local lines = string.split(src, "\n")
							for ln, line in ipairs(lines) do
								if string.find(string.lower(line), lowerQ, 1, true) then
									matches[#matches + 1] = {
										path = getInstPath(inst),
										line = ln,
										text = line:sub(1, 220),
									}
									if #matches >= maxMatches then break end
								end
							end
						end
					end
				end
				return { scanned = scanned, count = #matches, matches = matches }
			end,
		}

		toolHandlers.get_script_strings = {
			perm = "Decompile",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				if not inst:IsA("LuaSourceContainer") then return { error = "Not a script" } end
				local seen = {}
				local out = {}
				local limit = math.clamp(tonumber(args.limit) or 200, 1, 1000)
				local ok, src = pcall(env.decompile or function() return "" end, inst)
				if ok and type(src) == "string" then
					for s in src:gmatch('"([^"\\]+)"') do
						if #s >= 2 and not seen[s] then
							seen[s] = true
							out[#out + 1] = s:sub(1, 200)
							if #out >= limit then break end
						end
					end
				end
				return { path = getInstPath(inst), count = #out, strings = out }
			end,
		}

		toolHandlers.open_in_notepad = {
			perm = "Decompile",
			fn = function(args)
				if not ScriptViewer or not ScriptViewer.Window then return { error = "ScriptViewer unavailable" } end
				if args.path and args.path ~= "" then
					local inst, err = resolvePath(args.path)
					if not inst then return { error = err } end
					if ScriptViewer.ViewScript then
						pcall(ScriptViewer.ViewScript, inst)
						return { ok = true, path = getInstPath(inst) }
					end
				elseif args.code then
					ScriptViewer.Window:Show()
					if ScriptViewer.CodeFrame and ScriptViewer.CodeFrame.SetText then
						ScriptViewer.CodeFrame:SetText(tostring(args.code))
					end
					return { ok = true }
				end
				return { error = "Provide path or code" }
			end,
		}

		toolHandlers.check_script = {
			perm = "Execute",
			fn = function(args)
				local code = tostring(args.code or "")
				local fn, err = loadstring(code)
				if fn then return { ok = true } end
				return { ok = false, error = tostring(err) }
			end,
		}

		toolHandlers.eval = {
			perm = "Execute",
			fn = function(args)
				local expr = tostring(args.expression or args.code or "")
				if expr == "" then return { error = "expression required" } end
				local fn, err = loadstring("return " .. expr)
				if not fn then
					fn, err = loadstring(expr)
				end
				if not fn then return { error = "syntax error: " .. tostring(err) } end
				local logs = {}
				local fenv = setmetatable({
					print = function(...)
						local parts = {}
						for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
						logs[#logs + 1] = table.concat(parts, "\t")
					end,
					warn = function(...)
						local parts = {}
						for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
						logs[#logs + 1] = "[WARN] " .. table.concat(parts, "\t")
					end,
				}, { __index = getfenv(0) })
				pcall(setfenv, fn, fenv)
				local ok, res = pcall(fn)
				if not ok then return { error = tostring(res), output = table.concat(logs, "\n") } end
				return { ok = true, value = serialize(res, 0), output = table.concat(logs, "\n") }
			end,
		}

		toolHandlers.execute = {
			perm = "Execute",
			fn = function(args)
				local code = tostring(args.code or "")
				if code == "" then return { error = "code required" } end
				local fn, err = loadstring(code)
				if not fn then return { error = "syntax error: " .. tostring(err) } end
				local logs = {}
				local fenv = setmetatable({
					print = function(...)
						local parts = {}
						for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
						logs[#logs + 1] = table.concat(parts, "\t")
					end,
					warn = function(...)
						local parts = {}
						for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
						logs[#logs + 1] = "[WARN] " .. table.concat(parts, "\t")
					end,
				}, { __index = getfenv(0) })
				pcall(setfenv, fn, fenv)
				local ok, res = pcall(fn)
				if not ok then return { error = tostring(res), output = table.concat(logs, "\n") } end
				return { ok = true, result = serialize(res, 0), output = table.concat(logs, "\n") }
			end,
		}

		toolHandlers.set_property = {
			perm = "Modify",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				local prop = tostring(args.property or "")
				if args.isAttribute then
					local val = parseValue(args.value, args.valueType)
					local ok, e = pcall(inst.SetAttribute, inst, prop, val)
					if not ok then return { error = tostring(e) } end
					return { ok = true, path = getInstPath(inst), attribute = prop }
				end
				local curType = args.valueType
				if not curType then
					local okT, curVal = pcall(function() return inst[prop] end)
					if okT and curVal ~= nil then curType = typeof(curVal) end
				end
				local val = parseValue(args.value, curType)
				local ok, e = pcall(function() inst[prop] = val end)
				if not ok then return { error = tostring(e) } end
				return { ok = true, path = getInstPath(inst), property = prop, value = serialize(inst[prop], 0) }
			end,
		}

		toolHandlers.create_instance = {
			perm = "Modify",
			fn = function(args)
				local parent, err = resolvePath(args.parent or "game.Workspace")
				if not parent then return { error = err } end
				local cls = tostring(args.className or "")
				if cls == "" then return { error = "className required" } end
				local ok, inst = pcall(Instance.new, cls)
				if not ok then return { error = tostring(inst) } end
				if type(args.properties) == "table" then
					for k, v in pairs(args.properties) do
						local okT, curVal = pcall(function() return inst[k] end)
						local pv = parseValue(v, okT and curVal ~= nil and typeof(curVal) or nil)
						pcall(function() inst[k] = pv end)
					end
				end
				if args.name then inst.Name = tostring(args.name) end
				inst.Parent = parent
				return { ok = true, path = getInstPath(inst), className = inst.ClassName }
			end,
		}

		toolHandlers.clone_instance = {
			perm = "Modify",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				local targetParent = inst.Parent
				if args.parent and args.parent ~= "" then
					local p, perr = resolvePath(args.parent)
					if not p then return { error = perr } end
					targetParent = p
				end
				local ok, cloned = pcall(inst.Clone, inst)
				if not ok or not cloned then return { error = "clone failed: " .. tostring(cloned) } end
				if args.name then cloned.Name = tostring(args.name) end
				cloned.Parent = targetParent
				return { ok = true, path = getInstPath(cloned) }
			end,
		}

		toolHandlers.destroy_instance = {
			perm = "Modify",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				local p = getInstPath(inst)
				local ok, e = pcall(inst.Destroy, inst)
				if not ok then return { error = tostring(e) } end
				return { ok = true, destroyed = p }
			end,
		}

		toolHandlers.teleport_player = {
			perm = "Modify",
			fn = function(args)
				local lp = service.Players.LocalPlayer
				local char = lp and lp.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if not hrp then return { error = "LocalPlayer has no HumanoidRootPart" } end
				local cf
				if args.targetPath and args.targetPath ~= "" then
					local inst, err = resolvePath(args.targetPath)
					if not inst then return { error = err } end
					if inst:IsA("BasePart") then cf = inst.CFrame + Vector3.new(0, 3, 0)
					elseif inst:IsA("Model") then cf = inst:GetPivot() + Vector3.new(0, 3, 0)
					else return { error = "Target must be BasePart or Model" } end
				elseif args.playerName and args.playerName ~= "" then
					local target = service.Players:FindFirstChild(tostring(args.playerName))
					local tHrp = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
					if not tHrp then return { error = "Target player character not found" } end
					cf = tHrp.CFrame + Vector3.new(0, 3, 0)
				elseif args.x ~= nil and args.y ~= nil and args.z ~= nil then
					cf = CFrame.new(tonumber(args.x), tonumber(args.y), tonumber(args.z))
				else
					return { error = "Provide x/y/z, targetPath, or playerName" }
				end
				hrp.CFrame = cf
				return { ok = true, position = serialize(hrp.Position) }
			end,
		}

		toolHandlers.list_remotes = {
			perm = "Remotes",
			fn = function(args)
				local root, err = resolvePath(args.root or "game")
				if not root then return { error = err } end
				local nameQ = args.name and string.lower(tostring(args.name)) or nil
				local limit = math.clamp(tonumber(args.limit) or 120, 1, 500)
				local out = {}
				local ok, descs = pcall(root.GetDescendants, root)
				if not ok then return { error = tostring(descs) } end
				for i = 1, #descs do
					local inst = descs[i]
					if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("UnreliableRemoteEvent") or inst:IsA("BindableEvent") or inst:IsA("BindableFunction") then
						if not nameQ or string.find(string.lower(inst.Name), nameQ, 1, true) then
							out[#out + 1] = { name = inst.Name, className = inst.ClassName, path = getInstPath(inst) }
							if #out >= limit then break end
						end
					end
				end
				return { count = #out, remotes = out }
			end,
		}

		toolHandlers.fire_remote = {
			perm = "Remotes",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				local rawArgs = type(args.args) == "table" and args.args or {}
				local parsed = {}
				for i = 1, #rawArgs do
					parsed[i] = parseValue(rawArgs[i])
				end
				if inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") then
					local ok, e = pcall(inst.FireServer, inst, table.unpack(parsed))
					if not ok then return { error = tostring(e) } end
					return { ok = true, method = "FireServer", path = getInstPath(inst) }
				elseif inst:IsA("RemoteFunction") then
					local ok, res = pcall(inst.InvokeServer, inst, table.unpack(parsed))
					if not ok then return { error = tostring(res) } end
					return { ok = true, method = "InvokeServer", path = getInstPath(inst), result = serialize(res, 0) }
				elseif inst:IsA("BindableEvent") then
					local ok, e = pcall(inst.Fire, inst, table.unpack(parsed))
					if not ok then return { error = tostring(e) } end
					return { ok = true, method = "Fire", path = getInstPath(inst) }
				elseif inst:IsA("BindableFunction") then
					local ok, res = pcall(inst.Invoke, inst, table.unpack(parsed))
					if not ok then return { error = tostring(res) } end
					return { ok = true, method = "Invoke", path = getInstPath(inst), result = serialize(res, 0) }
				end
				return { error = "Unsupported remote type: " .. inst.ClassName }
			end,
		}

		toolHandlers.remote_spy = {
			perm = "Remotes",
			fn = function(args)
				if not env.hookmetamethod or not env.getnamecallmethod then
					return { error = "hookmetamethod/getnamecallmethod not supported by executor" }
				end
				local duration = math.clamp(tonumber(args.duration) or 4, 0.5, 15)
				local filter = args.filter and string.lower(tostring(args.filter)) or nil
				local limit = math.clamp(tonumber(args.limit) or 60, 1, 200)
				local calls = {}
				local active = true

				local oldNc
				oldNc = env.hookmetamethod(game, "__namecall", function(self, ...)
					if active and #calls < limit and typeof(self) == "Instance" then
						local m = env.getnamecallmethod()
						if (m == "FireServer" or m == "InvokeServer") and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")) then
							if not filter or string.find(string.lower(self.Name), filter, 1, true) then
								local a = { ... }
								calls[#calls + 1] = {
									time = math.floor(os.clock() * 1000) / 1000,
									method = m,
									name = self.Name,
									className = self.ClassName,
									path = getInstPath(self),
									args = serialize(a, 1),
								}
							end
						end
					end
					return oldNc(self, ...)
				end)

				task.wait(duration)
				active = false
				pcall(env.hookmetamethod, game, "__namecall", oldNc)
				return { duration = duration, count = #calls, calls = calls }
			end,
		}

		toolHandlers.list_connections = {
			perm = "Remotes",
			fn = function(args)
				if not env.getconnections then return { error = "getconnections not supported by executor" } end
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				local sigName = tostring(args.signal or "")
				if sigName == "" then return { error = "signal name required (e.g. Activated, OnClientEvent)" } end
				local okS, sig = pcall(function() return inst[sigName] end)
				if not okS or not sig then return { error = "signal not found: " .. sigName } end
				local okC, conns = pcall(env.getconnections, sig)
				if not okC then return { error = tostring(conns) } end
				local out = {}
				for i, c in ipairs(conns) do
					local info = { index = i, enabled = c.Enabled }
					pcall(function()
						if c.Function and debug and debug.info then
							local src, line, name = debug.info(c.Function, "sln")
							info.source = src
							info.line = line
							info.funcName = name
						end
					end)
					out[#out + 1] = info
				end
				return { path = getInstPath(inst), signal = sigName, count = #out, connections = out }
			end,
		}

		toolHandlers.get_console_output = {
			perm = "Inspect",
			fn = function(args)
				local limit = math.clamp(tonumber(args.limit) or 60, 1, 300)
				local filter = args.filter and string.lower(tostring(args.filter)) or nil
				local history = service.LogService:GetLogHistory()
				local out = {}
				for i = math.max(1, #history - limit * 3), #history do
					local entry = history[i]
					if entry then
						local msg = tostring(entry.message or "")
						if not filter or string.find(string.lower(msg), filter, 1, true) then
							out[#out + 1] = {
								type = tostring(entry.messageType),
								timestamp = entry.timestamp,
								message = msg:sub(1, 500),
							}
						end
					end
				end
				if #out > limit then
					local trimmed = {}
					for i = #out - limit + 1, #out do trimmed[#trimmed + 1] = out[i] end
					out = trimmed
				end
				return { count = #out, lines = out }
			end,
		}

		toolHandlers.profile_frames = {
			perm = "Inspect",
			fn = function(args)
				local durationMs = math.clamp(tonumber(args.durationMs) or 1000, 200, 5000)
				local frames = 0
				local total = 0
				local worst = 0
				local slow = 0
				local conn
				conn = service.RunService.RenderStepped:Connect(function(dt)
					local ms = dt * 1000
					frames = frames + 1
					total = total + ms
					if ms > worst then worst = ms end
					if ms > 33.3 then slow = slow + 1 end
				end)
				task.wait(durationMs / 1000)
				conn:Disconnect()
				local avg = frames > 0 and (total / frames) or 0
				return {
					frames = frames,
					durationMs = durationMs,
					avgFrameMs = math.floor(avg * 100 + 0.5) / 100,
					fps = avg > 0 and math.floor(1000 / avg + 0.5) or 0,
					worstFrameMs = math.floor(worst * 100 + 0.5) / 100,
					slowFrames = slow,
				}
			end,
		}

		toolHandlers.click_button = {
			perm = "UIAuto",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				if not inst:IsA("GuiButton") then return { error = "Not a GuiButton: " .. inst.ClassName } end
				local fired = 0
				if env.firesignal then
					for _, sig in ipairs({"Activated", "MouseButton1Down", "MouseButton1Up", "MouseButton1Click"}) do
						local ok = pcall(env.firesignal, inst[sig])
						if ok then fired = fired + 1 end
					end
				elseif env.getconnections then
					for _, sig in ipairs({"Activated", "MouseButton1Click"}) do
						local ok, conns = pcall(env.getconnections, inst[sig])
						if ok and conns then
							for _, c in ipairs(conns) do pcall(c.Fire, c) fired = fired + 1 end
						end
					end
				else
					return { error = "firesignal/getconnections not available" }
				end
				return { ok = true, path = getInstPath(inst), signalsFired = fired }
			end,
		}

		toolHandlers.type_text_box = {
			perm = "UIAuto",
			fn = function(args)
				local inst, err = resolvePath(args.path)
				if not inst then return { error = err } end
				if not inst:IsA("TextBox") then return { error = "Not a TextBox: " .. inst.ClassName } end
				inst:CaptureFocus()
				inst.Text = tostring(args.text or "")
				if args.submit ~= false then
					task.wait(0.05)
					inst:ReleaseFocus(true)
				end
				return { ok = true, path = getInstPath(inst), text = inst.Text }
			end,
		}

		toolHandlers.list_files = {
			perm = "Files",
			fn = function(args)
				if not env.listfiles then return { error = "listfiles not supported" } end
				local folder = tostring(args.path or "")
				local ok, list = pcall(env.listfiles, folder)
				if not ok then return { error = tostring(list) } end
				return { path = folder, count = #list, files = list }
			end,
		}

		toolHandlers.read_file = {
			perm = "Files",
			fn = function(args)
				if not env.readfile then return { error = "readfile not supported" } end
				local p = tostring(args.path or "")
				if p == "" then return { error = "path required" } end
				local ok, content = pcall(env.readfile, p)
				if not ok then return { error = tostring(content) } end
				if #content > 60000 then content = content:sub(1, 60000) .. "\n...(truncated)" end
				return { path = p, content = content }
			end,
		}

		toolHandlers.write_file = {
			perm = "Files",
			fn = function(args)
				if not env.writefile then return { error = "writefile not supported" } end
				local p = tostring(args.path or "")
				if p == "" then return { error = "path required" } end
				local ok, e = pcall(env.writefile, p, tostring(args.content or ""))
				if not ok then return { error = tostring(e) } end
				return { ok = true, path = p }
			end,
		}

		toolHandlers.save_instance = {
			perm = "Files",
			fn = function(args)
				if not SaveInstance or not SaveInstance.Save then
					return { error = "SaveInstance module unavailable" }
				end
				task.spawn(function()
					pcall(SaveInstance.Save, args or {})
				end)
				return { ok = true, note = "SaveInstance started in background" }
			end,
		}

		-- Dispatch a single incoming bridge command
		local function dispatchCommand(msg)
			local id = msg.id
			local cmd = msg.tool or msg.cmd
			local args = type(msg.args) == "table" and msg.args or {}

			-- Verify optional AuthToken if configured
			local expectedToken = Settings.MCP and Settings.MCP.AuthToken or ""
			if expectedToken ~= "" and msg.token ~= expectedToken then
				return { id = id, ok = false, error = "Invalid MCP auth token." }
			end

			if cmd == "ping" then
				return { id = id, ok = true, result = getClientMeta() }
			end

			local handler = toolHandlers[cmd]
			if not handler then
				return { id = id, ok = false, error = "Unknown DarkDex MCP tool: " .. tostring(cmd) }
			end

			local allowed, denyReason = hasPerm(handler.perm)
			if not allowed then
				return { id = id, ok = false, error = denyReason }
			end

			MCP.RequestCount = MCP.RequestCount + 1
			notifyStatus()

			local ok, res = pcall(handler.fn, args)
			if not ok then
				return { id = id, ok = false, error = tostring(res) }
			end
			if type(res) == "table" and res.error then
				return { id = id, ok = false, error = res.error, result = res }
			end
			return { id = id, ok = true, result = res }
		end

		local function getWebSocketConnect()
			if WebSocket and WebSocket.connect then return WebSocket.connect end
			if syn and syn.websocket and syn.websocket.connect then return syn.websocket.connect end
			if websocket and websocket.connect then return websocket.connect end
			if env.WebSocket and env.WebSocket.connect then return env.WebSocket.connect end
			return nil
		end

		local function getHttpRequest()
			return env.request or request or http_request or (syn and syn.request) or (http and http.request)
		end

		local function safeJsonEncode(tbl)
			local ok, s = pcall(HttpService.JSONEncode, HttpService, tbl)
			if ok then return s end
			return HttpService:JSONEncode({ id = tbl.id, ok = false, error = "JSON encode failed" })
		end

		function MCP.Stop()
			running = false
			loopGeneration = loopGeneration + 1
			if activeWs then
				pcall(function() activeWs:Close() end)
				activeWs = nil
			end
			setStatus(false, "Disconnected", "none")
		end

		function MCP.Start()
			if not Settings.MCP or not Settings.MCP.Enabled then
				MCP.Stop()
				return
			end
			-- Cleanly stop any previous DarkDex instance's MCP bridge in the same Roblox session
			if env.getgenv then
				local okG, gv = pcall(env.getgenv)
				if okG and type(gv) == "table" then
					if type(gv.__DARKDEX_MCP_STOP) == "function" then
						pcall(gv.__DARKDEX_MCP_STOP)
					end
					gv.__DARKDEX_MCP_STOP = MCP.Stop
				end
			end
			MCP.Stop()
			running = true
			local myGen = loopGeneration
			if not MCP.ClientId then
				MCP.ClientId = "dex-" .. tostring(game.PlaceId) .. "-" .. tostring(math.random(10000, 99999))
			end

			task.spawn(function()
				local wsConnect = getWebSocketConnect()
				local httpReq = getHttpRequest()
				local failCount = 0

				while running and myGen == loopGeneration do
					if not Settings.MCP.Enabled then
						setStatus(false, "Disabled", "none")
						break
					end

					local host = (Settings.MCP.Host and Settings.MCP.Host ~= "" and Settings.MCP.Host) or "127.0.0.1"
					local port = tonumber(Settings.MCP.Port) or 17420
					local baseHttp = "http://" .. host .. ":" .. tostring(port)
					local baseWs = "ws://" .. host .. ":" .. tostring(port) .. "/dex"

					setStatus(false, "Waiting for MCP server (" .. host .. ":" .. tostring(port) .. ")", "none")

					-- 1) Primary: WebSocket transport
					local wsWorked = false
					if wsConnect then
						local okW, ws = pcall(wsConnect, baseWs)
						if okW and ws then
							wsWorked = true
							activeWs = ws
							failCount = 0
							setStatus(true, "Connected (WebSocket)", "ws")

							local closed = false
							pcall(function()
								ws:Send(safeJsonEncode({ type = "hello", meta = getClientMeta(), token = Settings.MCP.AuthToken or "" }))
							end)

							ws.OnMessage:Connect(function(raw)
								if not running or myGen ~= loopGeneration then return end
								local okD, msg = pcall(HttpService.JSONDecode, HttpService, raw)
								if not okD or type(msg) ~= "table" then return end
								if msg.type == "ping" then
									pcall(function() ws:Send(safeJsonEncode({ type = "pong", meta = getClientMeta() })) end)
									return
								end
								if msg.type == "call" then
									task.spawn(function()
										local resp = dispatchCommand(msg)
										resp.type = "reply"
										if not closed and activeWs == ws then
											pcall(function() ws:Send(safeJsonEncode(resp)) end)
										end
									end)
								end
							end)

							ws.OnClose:Connect(function()
								closed = true
							end)

							local lastHb = os.clock()
							while running and myGen == loopGeneration and not closed do
								task.wait(0.5)
								if os.clock() - lastHb >= 8 then
									lastHb = os.clock()
									local okSend = pcall(function()
										ws:Send(safeJsonEncode({ type = "heartbeat", meta = getClientMeta() }))
									end)
									if not okSend then closed = true end
								end
							end

							if activeWs == ws then activeWs = nil end
							pcall(function() ws:Close() end)
							if running and myGen == loopGeneration then
								setStatus(false, "Reconnecting...", "none")
							end
						end
					end

					-- 2) Fallback: HTTP Long-Poll transport
					if not wsWorked and httpReq and running and myGen == loopGeneration then
						local okReg, regResp = pcall(httpReq, {
							Url = baseHttp .. "/register",
							Method = "POST",
							Headers = { ["Content-Type"] = "application/json" },
							Body = safeJsonEncode({ meta = getClientMeta(), token = Settings.MCP.AuthToken or "" }),
						})
						if okReg and regResp and regResp.StatusCode == 200 then
							failCount = 0
							setStatus(true, "Connected (HTTP)", "http")
							while running and myGen == loopGeneration and Settings.MCP.Enabled do
								local okP, pollResp = pcall(httpReq, {
									Url = baseHttp .. "/poll?clientId=" .. HttpService:UrlEncode(MCP.ClientId),
									Method = "GET",
								})
								if not okP or not pollResp or (pollResp.StatusCode ~= 200 and pollResp.StatusCode ~= 204) then
									break
								end
								if pollResp.StatusCode == 200 and pollResp.Body and pollResp.Body ~= "" then
									local okD, msg = pcall(HttpService.JSONDecode, HttpService, pollResp.Body)
									if okD and type(msg) == "table" and msg.type == "call" then
										task.spawn(function()
											local resp = dispatchCommand(msg)
											resp.clientId = MCP.ClientId
											pcall(httpReq, {
												Url = baseHttp .. "/reply",
												Method = "POST",
												Headers = { ["Content-Type"] = "application/json" },
												Body = safeJsonEncode(resp),
											})
										end)
									end
								end
							end
							if running and myGen == loopGeneration then
								setStatus(false, "Reconnecting...", "none")
							end
						end
					end

					if not running or myGen ~= loopGeneration then break end
					failCount = math.min(failCount + 1, 6)
					task.wait(math.min(1.5 * failCount, 5))
				end
			end)
		end

		return MCP
	end)()
	-- DarkDex Settings Window (Theme Selector + MCP Bridge & Permissions)
	Main.SettingsUI = (function()
		local SUI = {}
		SUI.Window = nil

		function SUI.Init()
			if SUI.Window then return SUI.Window end

			local window = Lib.Window.new()
			window:SetTitle("Settings")
			window:Resize(456, 510)
			window.MinX = 410
			window.MinY = 440
			SUI.Window = window

			local content = window.GuiElems.Content
			content.BackgroundColor3 = UI.Colors.Surface1

			-- Segmented top tab bar
			local tabBar = Instance.new("Frame", content)
			tabBar.BackgroundColor3 = UI.Colors.Surface2
			tabBar.BorderSizePixel = 0
			tabBar.Size = UDim2.new(1, -24, 0, 34)
			tabBar.Position = UDim2.new(0, 12, 0, 12)
			UI.Corner(tabBar, 9)
			UI.Pad(tabBar, 4, 4, 4, 4)

			local tabLayout = Instance.new("UIListLayout", tabBar)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabLayout.Padding = UDim.new(0, 6)
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center

			local pages = {}
			local tabBtns = {}
			local activeTab = "Appearance"

			local function makeTabBtn(id, label)
				local btn = Instance.new("TextButton", tabBar)
				btn.AutoButtonColor = false
				btn.BorderSizePixel = 0
				btn.BackgroundColor3 = UI.Colors.Accent
				btn.BackgroundTransparency = 1
				btn.Size = UDim2.new(0.5, -3, 1, 0)
				btn.FontFace = UI.F_BOLD
				btn.TextSize = 12
				btn.TextColor3 = UI.Colors.TextMuted
				btn.Text = label
				UI.Corner(btn, 6)
				tabBtns[id] = btn
				return btn
			end

			local tabAppearance = makeTabBtn("Appearance", "Appearance")
			local tabMCP = makeTabBtn("MCP", "MCP Bridge")

			local function makePage(id)
				local sc = Instance.new("ScrollingFrame", content)
				sc.BackgroundTransparency = 1
				sc.BorderSizePixel = 0
				sc.Position = UDim2.new(0, 0, 0, 56)
				sc.Size = UDim2.new(1, 0, 1, -56)
				sc.CanvasSize = UDim2.new(0, 0, 0, 0)
				sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
				sc.ScrollBarThickness = 4
				sc.ScrollBarImageColor3 = UI.Colors.SurfaceHover
				sc.Visible = (id == activeTab)
				UI.Pad(sc, 14, 16, 4, 14)

				local lay = Instance.new("UIListLayout", sc)
				lay.Padding = UDim.new(0, 10)
				lay.SortOrder = Enum.SortOrder.LayoutOrder
				pages[id] = sc
				return sc
			end

			local appearancePage = makePage("Appearance")
			local mcpPage = makePage("MCP")

			local function paintTabs()
				for id, btn in pairs(tabBtns) do
					local isAct = (id == activeTab)
					UI.Tween(btn, {
						BackgroundColor3 = isAct and UI.Colors.Accent or UI.Colors.Surface3,
						BackgroundTransparency = isAct and 0 or 1,
						TextColor3 = isAct and UI.Colors.TextBright or UI.Colors.TextMuted,
					}, UI.TI_FAST)
				end
				for id, pg in pairs(pages) do
					pg.Visible = (id == activeTab)
				end
			end

			tabAppearance.MouseButton1Click:Connect(function() activeTab = "Appearance" paintTabs() end)
			tabMCP.MouseButton1Click:Connect(function() activeTab = "MCP" paintTabs() end)
			paintTabs()

			local function addSectionTitle(parent, text, order)
				local lbl = Instance.new("TextLabel", parent)
				lbl.BackgroundTransparency = 1
				lbl.LayoutOrder = order
				lbl.Size = UDim2.new(1, 0, 0, 18)
				lbl.FontFace = UI.F_BOLD
				lbl.TextSize = 11
				lbl.TextColor3 = UI.Colors.TextDim
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Text = string.upper(text)
				return lbl
			end

			local function addToggleCard(parent, title, initial, order, onChange)
				local row = Instance.new("Frame", parent)
				row.BackgroundColor3 = UI.Colors.Surface2
				row.BorderSizePixel = 0
				row.LayoutOrder = order
				row.Size = UDim2.new(1, 0, 0, 36)
				UI.Corner(row, 8)
				UI.Pad(row, 12, 12, 0, 0)

				local lbl = Instance.new("TextLabel", row)
				lbl.BackgroundTransparency = 1
				lbl.Size = UDim2.new(1, -34, 1, 0)
				lbl.FontFace = UI.F_SEMI
				lbl.TextSize = 12
				lbl.TextColor3 = UI.Colors.Text
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.Text = title

				local cb = Lib.Checkbox.new(1)
				cb.Gui.Parent = row
				cb.Gui.AnchorPoint = Vector2.new(1, 0.5)
				cb.Gui.Position = UDim2.new(1, 0, 0.5, 0)
				cb.Gui.Size = UDim2.new(0, 18, 0, 18)
				cb:SetState(initial)
				cb.OnInput:Connect(function()
					if onChange then onChange(cb.Toggled) end
				end)
				return cb, row
			end

			-- ==================== APPEARANCE PAGE ====================
			addSectionTitle(appearancePage, "Theme", 1)

			local themeGrid = Instance.new("Frame", appearancePage)
			themeGrid.BackgroundTransparency = 1
			themeGrid.LayoutOrder = 2
			themeGrid.Size = UDim2.new(1, 0, 0, 96)

			local themeGridLayout = Instance.new("UIListLayout", themeGrid)
			themeGridLayout.FillDirection = Enum.FillDirection.Horizontal
			themeGridLayout.Padding = UDim.new(0, 10)

			local themeCards = {}

			local function refreshThemeCards()
				for id, info in pairs(themeCards) do
					local selected = (UI.ActiveTheme == id)
					UI.Tween(info.stroke, {
						Color = selected and info.accent or UI.Colors.Divider,
						Transparency = selected and 0.1 or 0.55,
						Thickness = selected and 2.5 or 1.5,
					}, UI.TI_FAST)
					info.badge.Visible = selected
				end
			end

			for _, themeId in ipairs(UI.ThemeOrder) do
				local tDef = UI.Themes[themeId]
				if tDef then
					local card = Instance.new("TextButton", themeGrid)
					card.AutoButtonColor = false
					card.BorderSizePixel = 0
					card.BackgroundColor3 = tDef.Colors.Surface2
					card.Size = UDim2.new(0.5, -5, 1, 0)
					card.Text = ""
					card:SetAttribute("LockThemeColor", true)
					UI.Corner(card, 10)
					local st = UI.CushionStroke(card, tDef.Colors.Divider, 0.55, 1.5)
					st:SetAttribute("LockThemeColor", true)

					-- Mini live swatch header
					local preview = Instance.new("Frame", card)
					preview.BackgroundColor3 = tDef.Colors.Surface0
					preview.BorderSizePixel = 0
					preview.Position = UDim2.new(0, 10, 0, 10)
					preview.Size = UDim2.new(1, -20, 0, 38)
					preview:SetAttribute("LockThemeColor", true)
					UI.Corner(preview, 7)

					local pBar = Instance.new("Frame", preview)
					pBar.BackgroundColor3 = tDef.Colors.Surface2
					pBar.BorderSizePixel = 0
					pBar.Size = UDim2.new(1, 0, 0, 12)
					pBar:SetAttribute("LockThemeColor", true)
					UI.Corner(pBar, 7)

					local pAccent = Instance.new("Frame", preview)
					pAccent.BackgroundColor3 = tDef.Colors.Accent
					pAccent.BorderSizePixel = 0
					pAccent.Position = UDim2.new(0, 8, 0, 19)
					pAccent.Size = UDim2.new(0.55, 0, 0, 11)
					pAccent:SetAttribute("LockThemeColor", true)
					UI.Corner(pAccent, 4)

					local pPill = Instance.new("Frame", preview)
					pPill.BackgroundColor3 = tDef.Colors.BezelTop
					pPill.BorderSizePixel = 0
					pPill.Position = UDim2.new(0.62, 0, 0, 19)
					pPill.Size = UDim2.new(0.3, 0, 0, 11)
					pPill:SetAttribute("LockThemeColor", true)
					UI.Corner(pPill, 4)

					local tName = Instance.new("TextLabel", card)
					tName.BackgroundTransparency = 1
					tName.Position = UDim2.new(0, 10, 0, 56)
					tName.Size = UDim2.new(1, -40, 0, 18)
					tName.FontFace = UI.F_BOLD
					tName.TextSize = 12
					tName.TextColor3 = tDef.Colors.Text
					tName.TextXAlignment = Enum.TextXAlignment.Left
					tName.Text = tDef.Name
					tName:SetAttribute("LockThemeColor", true)

					local tSub = Instance.new("TextLabel", card)
					tSub.BackgroundTransparency = 1
					tSub.Position = UDim2.new(0, 10, 0, 74)
					tSub.Size = UDim2.new(1, -20, 0, 14)
					tSub.FontFace = UI.F_MED
					tSub.TextSize = 10
					tSub.TextColor3 = tDef.Colors.TextMuted
					tSub.TextXAlignment = Enum.TextXAlignment.Left
					tSub.TextTruncate = Enum.TextTruncate.AtEnd
					tSub.Text = (themeId == "ClassicBlue") and "Classic dark blue" or "Obsidian violet"
					tSub:SetAttribute("LockThemeColor", true)

					local checkBadge = Instance.new("Frame", card)
					checkBadge.BackgroundColor3 = tDef.Colors.Accent
					checkBadge.BorderSizePixel = 0
					checkBadge.AnchorPoint = Vector2.new(1, 0)
					checkBadge.Position = UDim2.new(1, -10, 0, 56)
					checkBadge.Size = UDim2.new(0, 18, 0, 18)
					checkBadge.Visible = (UI.ActiveTheme == themeId)
					checkBadge:SetAttribute("LockThemeColor", true)
					UI.Corner(checkBadge, 9)

					local checkIcon = Instance.new("ImageLabel", checkBadge)
					checkIcon.BackgroundTransparency = 1
					checkIcon.AnchorPoint = Vector2.new(0.5, 0.5)
					checkIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
					checkIcon.Size = UDim2.new(0, 10, 0, 10)
					checkIcon.Image = "rbxassetid://6401617475"
					checkIcon.ImageColor3 = Color3.new(1, 1, 1)

					themeCards[themeId] = { card = card, stroke = st, badge = checkBadge, accent = tDef.Colors.Accent }

					card.MouseButton1Click:Connect(function()
						if UI.ActiveTheme ~= themeId then
							UI.ApplyTheme(themeId, Settings)
							if Main.SaveSettings then pcall(Main.SaveSettings) end
							refreshThemeCards()
							paintTabs()
						end
					end)
				end
			end
			refreshThemeCards()

			addSectionTitle(appearancePage, "Workspace & Inspector", 3)

			addToggleCard(appearancePage, "Sort Explorer Children Alphabetically", Settings.Explorer.Sorting, 4, function(v)
				Settings.Explorer.Sorting = v
				if Main.SaveSettings then pcall(Main.SaveSettings) end
				if Explorer and Explorer.Refresh then pcall(Explorer.Refresh) end
			end)

			addToggleCard(appearancePage, "Show Attributes in Properties", Settings.Properties.ShowAttributes, 5, function(v)
				Settings.Properties.ShowAttributes = v
				if Main.SaveSettings then pcall(Main.SaveSettings) end
				if Properties and Properties.ShowExplorerProps then pcall(Properties.ShowExplorerProps) end
			end)

			addToggleCard(appearancePage, "Show Hidden Properties", Settings.Properties.ShowHidden, 6, function(v)
				Settings.Properties.ShowHidden = v
				if Main.SaveSettings then pcall(Main.SaveSettings) end
				if Properties and Properties.ShowExplorerProps then pcall(Properties.ShowExplorerProps) end
			end)

			addToggleCard(appearancePage, "Click to Rename in Explorer", Settings.Explorer.ClickToRename, 7, function(v)
				Settings.Explorer.ClickToRename = v
				if Main.SaveSettings then pcall(Main.SaveSettings) end
			end)

			-- ==================== MCP BRIDGE PAGE ====================
			addSectionTitle(mcpPage, "Connection", 1)

			-- Status Card
			local statusCard = Instance.new("Frame", mcpPage)
			statusCard.BackgroundColor3 = UI.Colors.Surface2
			statusCard.BorderSizePixel = 0
			statusCard.LayoutOrder = 2
			statusCard.Size = UDim2.new(1, 0, 0, 52)
			UI.Corner(statusCard, 9)
			UI.Pad(statusCard, 12, 12, 8, 8)

			local statusDot = Instance.new("Frame", statusCard)
			statusDot.BackgroundColor3 = UI.Colors.TextDim
			statusDot.BorderSizePixel = 0
			statusDot.AnchorPoint = Vector2.new(0, 0.5)
			statusDot.Position = UDim2.new(0, 0, 0.5, 0)
			statusDot.Size = UDim2.new(0, 9, 0, 9)
			UI.Corner(statusDot, 9)

			local statusMain = Instance.new("TextLabel", statusCard)
			statusMain.BackgroundTransparency = 1
			statusMain.Position = UDim2.new(0, 18, 0, 0)
			statusMain.Size = UDim2.new(1, -110, 0, 18)
			statusMain.FontFace = UI.F_BOLD
			statusMain.TextSize = 12
			statusMain.TextColor3 = UI.Colors.Text
			statusMain.TextXAlignment = Enum.TextXAlignment.Left
			statusMain.Text = Main.MCP.StatusText

			local statusSub = Instance.new("TextLabel", statusCard)
			statusSub.BackgroundTransparency = 1
			statusSub.Position = UDim2.new(0, 18, 0, 18)
			statusSub.Size = UDim2.new(1, -110, 0, 16)
			statusSub.FontFace = UI.M_MED
			statusSub.TextSize = 11
			statusSub.TextColor3 = UI.Colors.TextMuted
			statusSub.TextXAlignment = Enum.TextXAlignment.Left
			statusSub.Text = "Requests: 0"

			local reconnectBtn = Instance.new("TextButton", statusCard)
			reconnectBtn.AutoButtonColor = false
			reconnectBtn.BackgroundColor3 = UI.Colors.Surface3
			reconnectBtn.BorderSizePixel = 0
			reconnectBtn.AnchorPoint = Vector2.new(1, 0.5)
			reconnectBtn.Position = UDim2.new(1, 0, 0.5, 0)
			reconnectBtn.Size = UDim2.new(0, 86, 0, 28)
			reconnectBtn.FontFace = UI.F_BOLD
			reconnectBtn.TextSize = 11
			reconnectBtn.TextColor3 = UI.Colors.Text
			reconnectBtn.Text = "Reconnect"
			UI.Corner(reconnectBtn, 7)
			UI.BindSurface(reconnectBtn, UI.Colors.Surface3, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)
			reconnectBtn.MouseButton1Click:Connect(function()
				if Settings.MCP.Enabled then
					Main.MCP.Start()
				end
			end)

			local function refreshStatusUI()
				statusMain.Text = Main.MCP.StatusText
				statusSub.Text = string.format("%s:%d  |  Requests: %d", tostring(Settings.MCP.Host or "127.0.0.1"), tonumber(Settings.MCP.Port) or 17420, Main.MCP.RequestCount)
				local dotCol = Main.MCP.Connected and UI.Colors.Success or (Settings.MCP.Enabled and UI.Colors.Gold or UI.Colors.TextDim)
				UI.Tween(statusDot, { BackgroundColor3 = dotCol }, UI.TI_FAST)
			end
			refreshStatusUI()
			Main.MCP.OnStatusChanged(refreshStatusUI)

			addToggleCard(mcpPage, "Enable Local MCP Bridge", Settings.MCP.Enabled, 3, function(v)
				Settings.MCP.Enabled = v
				if Main.SaveSettings then pcall(Main.SaveSettings) end
				if v then Main.MCP.Start() else Main.MCP.Stop() end
				refreshStatusUI()
			end)

			-- Port & Token row
			local endpointRow = Instance.new("Frame", mcpPage)
			endpointRow.BackgroundColor3 = UI.Colors.Surface2
			endpointRow.BorderSizePixel = 0
			endpointRow.LayoutOrder = 4
			endpointRow.Size = UDim2.new(1, 0, 0, 38)
			UI.Corner(endpointRow, 8)
			UI.Pad(endpointRow, 12, 12, 0, 0)

			local portLbl = Instance.new("TextLabel", endpointRow)
			portLbl.BackgroundTransparency = 1
			portLbl.Size = UDim2.new(0, 36, 1, 0)
			portLbl.FontFace = UI.F_SEMI
			portLbl.TextSize = 12
			portLbl.TextColor3 = UI.Colors.TextMuted
			portLbl.TextXAlignment = Enum.TextXAlignment.Left
			portLbl.Text = "Port"

			local portWell = Instance.new("Frame", endpointRow)
			portWell.BackgroundColor3 = UI.Colors.Surface0
			portWell.BorderSizePixel = 0
			portWell.AnchorPoint = Vector2.new(0, 0.5)
			portWell.Position = UDim2.new(0, 40, 0.5, 0)
			portWell.Size = UDim2.new(0, 74, 0, 24)
			UI.Corner(portWell, 6)

			local portBox = Instance.new("TextBox", portWell)
			portBox.BackgroundTransparency = 1
			portBox.BorderSizePixel = 0
			portBox.ClearTextOnFocus = false
			portBox.FontFace = UI.M_SEMI
			portBox.TextSize = 12
			portBox.TextColor3 = UI.Colors.Text
			portBox.Size = UDim2.new(1, -10, 1, 0)
			portBox.Position = UDim2.new(0, 5, 0, 0)
			portBox.Text = tostring(Settings.MCP.Port or 17420)
			UI.BindFocusWell(portWell, portBox)
			portBox.FocusLost:Connect(function()
				local p = tonumber(portBox.Text)
				if p and p >= 1024 and p <= 65535 then
					Settings.MCP.Port = math.floor(p)
					if Main.SaveSettings then pcall(Main.SaveSettings) end
					if Settings.MCP.Enabled then Main.MCP.Start() end
				else
					portBox.Text = tostring(Settings.MCP.Port or 17420)
				end
				refreshStatusUI()
			end)

			local tokLbl = Instance.new("TextLabel", endpointRow)
			tokLbl.BackgroundTransparency = 1
			tokLbl.Position = UDim2.new(0, 126, 0, 0)
			tokLbl.Size = UDim2.new(0, 44, 1, 0)
			tokLbl.FontFace = UI.F_SEMI
			tokLbl.TextSize = 12
			tokLbl.TextColor3 = UI.Colors.TextMuted
			tokLbl.TextXAlignment = Enum.TextXAlignment.Left
			tokLbl.Text = "Token"

			local tokWell = Instance.new("Frame", endpointRow)
			tokWell.BackgroundColor3 = UI.Colors.Surface0
			tokWell.BorderSizePixel = 0
			tokWell.AnchorPoint = Vector2.new(0, 0.5)
			tokWell.Position = UDim2.new(0, 172, 0.5, 0)
			tokWell.Size = UDim2.new(1, -172, 0, 24)
			UI.Corner(tokWell, 6)

			local tokBox = Instance.new("TextBox", tokWell)
			tokBox.BackgroundTransparency = 1
			tokBox.BorderSizePixel = 0
			tokBox.ClearTextOnFocus = false
			tokBox.FontFace = UI.M_MED
			tokBox.TextSize = 11
			tokBox.TextColor3 = UI.Colors.Text
			tokBox.PlaceholderColor3 = UI.Colors.TextDim
			tokBox.PlaceholderText = "Optional secret"
			tokBox.TextXAlignment = Enum.TextXAlignment.Left
			tokBox.ClipsDescendants = true
			tokBox.Size = UDim2.new(1, -12, 1, 0)
			tokBox.Position = UDim2.new(0, 6, 0, 0)
			tokBox.Text = tostring(Settings.MCP.AuthToken or "")
			UI.BindFocusWell(tokWell, tokBox)
			tokBox.FocusLost:Connect(function()
				Settings.MCP.AuthToken = tokBox.Text or ""
				if Main.SaveSettings then pcall(Main.SaveSettings) end
			end)

			-- Agent Setup Card (Copy Install Prompt & Repo URL)
			addSectionTitle(mcpPage, "Setup", 5)

			local REPO_URL = "https://github.com/perfectusmim1/darkdex-remastered"
			local function copyText(str)
				local fn = env.setclipboard or setclipboard or toclipboard or (syn and syn.write_clipboard)
				if typeof(fn) == "function" then
					local ok = pcall(fn, str)
					return ok
				end
				return false
			end

			local function buildInstallPrompt()
				local port = tostring(tonumber(Settings.MCP.Port) or 17420)
				local tok = tostring(Settings.MCP.AuthToken or "")
				local envJson = tok ~= ""
					and string.format('{"DARKDEX_MCP_PORT": "%s", "DARKDEX_MCP_TOKEN": "%s"}', port, tok:gsub('"', '\\"'))
					or string.format('{"DARKDEX_MCP_PORT": "%s"}', port)
				return table.concat({
					"Install and configure the DarkDex Remastered MCP server on my machine so you can connect directly to my live Roblox game through DarkDex.",
					"",
					"Repository: " .. REPO_URL,
					"Zero external npm dependencies required — only Node.js >= 18.",
					"",
					"Follow these exact steps:",
					"",
					"1. Verify Node.js >= 18 is installed (`node -v`). If missing or older than 18, tell me how to install Node.js 18+ and stop.",
					"",
					"2. Choose a permanent installation directory:",
					"   - Windows: `%USERPROFILE%\\.darkdex-mcp`",
					"   - macOS / Linux: `~/.darkdex-mcp`",
					"   If that directory already exists and is a git repo, run `git pull --ff-only`.",
					"   Otherwise, clone `" .. REPO_URL .. ".git` into that directory (`git clone --depth 1 " .. REPO_URL .. ".git <INSTALL_DIR>`).",
					"   (If git is not installed, download `mcp/server.js`, `mcp/bridge.js`, `mcp/tools.js`, `mcp/install.js`, and `mcp/package.json` from the repo's `main` branch into `<INSTALL_DIR>/mcp/`.)",
					"",
					"3. Verify the MCP server works by running:",
					"   `node \"<INSTALL_DIR>/mcp/install.js\" --self-test`",
					"   Confirm output prints `Self-test PASSED: darkdex-mcp v1.0.0 (40 tools)`.",
					"",
					"4. Register the `\"darkdex\"` stdio MCP server in **your own active AI client/IDE** WITHOUT removing or overwriting any existing MCP servers:",
					"   - Do NOT guess or write into deprecated/legacy config paths. Instead, check your own client/IDE's official MCP configuration location or built-in CLI/skills/docs for THIS session's environment, and register `\"darkdex\"` there so this application actually loads it.",
					"   - Use the following stdio server definition (with the absolute resolved path to `<INSTALL_DIR>/mcp/server.js`):",
					"     * Command: `node`",
					"     * Args: `[\"<ABSOLUTE_PATH_TO_INSTALL_DIR>/mcp/server.js\"]`",
					"     * Env: `" .. envJson .. "`",
					"   - Note: Multiple AI sessions can safely run `server.js` at the same time; it automatically shares port `" .. port .. "` via its built-in localhost bridge proxy.",
					"",
					"5. Report back concisely:",
					"   - Exact config file(s) updated and the resolved path to `server.js`.",
					"   - Self-test result (tool count).",
					"   - Remind me to:",
					"     1) Reload/restart my AI client (or reload MCP servers) so the `darkdex` tools appear.",
					"     2) Execute DarkDex Remastered in Roblox:",
					"        `loadstring(game:HttpGet(\"https://raw.githubusercontent.com/perfectusmim1/darkdex-remastered/main/darkdex.lua\"))()`",
					"     3) Open the top `Dex` pill -> Gear icon (`Settings`) -> `MCP Bridge` tab to choose my permission preset (`Read-Only`, `Developer`, `Full Access`, or `Custom`) and verify the green `Connected` status.",
					"     4) Test the live link by asking the AI to run `ping` or `get_game_info`.",
				}, "\n")
			end

			local setupCard = Instance.new("Frame", mcpPage)
			setupCard.BackgroundColor3 = UI.Colors.Surface2
			setupCard.BorderSizePixel = 0
			setupCard.LayoutOrder = 6
			setupCard.Size = UDim2.new(1, 0, 0, 52)
			UI.Corner(setupCard, 9)
			UI.Pad(setupCard, 12, 12, 8, 8)

			local setupTitle = Instance.new("TextLabel", setupCard)
			setupTitle.BackgroundTransparency = 1
			setupTitle.Position = UDim2.new(0, 0, 0, 0)
			setupTitle.Size = UDim2.new(1, -170, 0, 18)
			setupTitle.FontFace = UI.F_BOLD
			setupTitle.TextSize = 12
			setupTitle.TextColor3 = UI.Colors.Text
			setupTitle.TextXAlignment = Enum.TextXAlignment.Left
			setupTitle.Text = "AI Agent Install Prompt"

			local setupSub = Instance.new("TextLabel", setupCard)
			setupSub.BackgroundTransparency = 1
			setupSub.Position = UDim2.new(0, 0, 0, 18)
			setupSub.Size = UDim2.new(1, -170, 0, 16)
			setupSub.FontFace = UI.M_MED
			setupSub.TextSize = 10
			setupSub.TextColor3 = UI.Colors.TextMuted
			setupSub.TextXAlignment = Enum.TextXAlignment.Left
			setupSub.TextTruncate = Enum.TextTruncate.AtEnd
			setupSub.Text = "github.com/perfectusmim1/darkdex-remastered"

			local copyRepoBtn = Instance.new("TextButton", setupCard)
			copyRepoBtn.Name = "CopyRepoBtn"
			copyRepoBtn.AutoButtonColor = false
			copyRepoBtn.BackgroundColor3 = UI.Colors.Surface3
			copyRepoBtn.BorderSizePixel = 0
			copyRepoBtn.AnchorPoint = Vector2.new(1, 0.5)
			copyRepoBtn.Position = UDim2.new(1, -104, 0.5, 0)
			copyRepoBtn.Size = UDim2.new(0, 58, 0, 28)
			copyRepoBtn.FontFace = UI.F_BOLD
			copyRepoBtn.TextSize = 11
			copyRepoBtn.TextColor3 = UI.Colors.Text
			copyRepoBtn.Text = "Repo"
			UI.Corner(copyRepoBtn, 7)
			UI.BindSurface(copyRepoBtn, UI.Colors.Surface3, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)

			local copyPromptBtn = Instance.new("TextButton", setupCard)
			copyPromptBtn.Name = "CopyPromptBtn"
			copyPromptBtn.AutoButtonColor = false
			copyPromptBtn.BackgroundColor3 = UI.Colors.Accent
			copyPromptBtn.BorderSizePixel = 0
			copyPromptBtn.AnchorPoint = Vector2.new(1, 0.5)
			copyPromptBtn.Position = UDim2.new(1, 0, 0.5, 0)
			copyPromptBtn.Size = UDim2.new(0, 96, 0, 28)
			copyPromptBtn.FontFace = UI.F_BOLD
			copyPromptBtn.TextSize = 11
			copyPromptBtn.TextColor3 = UI.Colors.TextBright
			copyPromptBtn.Text = "Copy Prompt"
			UI.Corner(copyPromptBtn, 7)
			UI.BindSurface(copyPromptBtn, UI.Colors.Accent, UI.Colors.AccentHover, UI.Colors.AccentPress)

			local repoCopySeq, promptCopySeq = 0, 0
			copyRepoBtn.MouseButton1Click:Connect(function()
				repoCopySeq = repoCopySeq + 1
				local seq = repoCopySeq
				local ok = copyText(REPO_URL)
				copyRepoBtn.Text = ok and "Copied" or "No Clip"
				copyRepoBtn.TextColor3 = ok and UI.Colors.Success or UI.Colors.Danger
				task.delay(1.8, function()
					if repoCopySeq == seq and copyRepoBtn.Parent then
						copyRepoBtn.Text = "Repo"
						copyRepoBtn.TextColor3 = UI.Colors.Text
					end
				end)
			end)

			copyPromptBtn.MouseButton1Click:Connect(function()
				promptCopySeq = promptCopySeq + 1
				local seq = promptCopySeq
				local ok = copyText(buildInstallPrompt())
				copyPromptBtn.Text = ok and "Copied!" or "No Clipboard"
				UI.Tween(copyPromptBtn, { BackgroundColor3 = ok and UI.Colors.Success or UI.Colors.Danger }, UI.TI_FAST)
				task.delay(1.8, function()
					if promptCopySeq == seq and copyPromptBtn.Parent then
						copyPromptBtn.Text = "Copy Prompt"
						UI.Tween(copyPromptBtn, { BackgroundColor3 = UI.Colors.Accent }, UI.TI_FAST)
					end
				end)
			end)

			-- Permission Presets
			addSectionTitle(mcpPage, "Permission Presets", 7)

			local presetBar = Instance.new("Frame", mcpPage)
			presetBar.BackgroundColor3 = UI.Colors.Surface2
			presetBar.BorderSizePixel = 0
			presetBar.LayoutOrder = 8
			presetBar.Size = UDim2.new(1, 0, 0, 34)
			UI.Corner(presetBar, 8)
			UI.Pad(presetBar, 4, 4, 4, 4)

			local presetLayout = Instance.new("UIListLayout", presetBar)
			presetLayout.FillDirection = Enum.FillDirection.Horizontal
			presetLayout.Padding = UDim.new(0, 4)

			local presetDefs = {
				{ id = "ReadOnly", label = "Read-Only" },
				{ id = "Developer", label = "Developer" },
				{ id = "FullAccess", label = "Full Access" },
				{ id = "Custom", label = "Custom" },
			}
			local presetButtons = {}
			local permCheckboxes = {}

			local function paintPresets()
				local cur = Settings.MCP.Preset or Main.MCP.DetectPreset()
				for _, def in ipairs(presetDefs) do
					local btn = presetButtons[def.id]
					if btn then
						local isSel = (cur == def.id)
						local bg = isSel and (def.id == "FullAccess" and UI.Colors.Danger or UI.Colors.Accent) or UI.Colors.Surface3
						UI.Tween(btn, {
							BackgroundColor3 = bg,
							BackgroundTransparency = isSel and 0 or 0.75,
							TextColor3 = isSel and UI.Colors.TextBright or UI.Colors.TextMuted,
						}, UI.TI_FAST)
					end
				end
				for k, cb in pairs(permCheckboxes) do
					cb:SetState(Settings.MCP.Permissions[k] and true or false, true)
				end
			end

			for _, def in ipairs(presetDefs) do
				local btn = Instance.new("TextButton", presetBar)
				btn.AutoButtonColor = false
				btn.BorderSizePixel = 0
				btn.Size = UDim2.new(0.25, -3, 1, 0)
				btn.FontFace = UI.F_BOLD
				btn.TextSize = 11
				btn.Text = def.label
				UI.Corner(btn, 6)
				presetButtons[def.id] = btn
				btn.MouseButton1Click:Connect(function()
					if def.id ~= "Custom" then
						Main.MCP.ApplyPreset(def.id)
						paintPresets()
					end
				end)
			end

			addSectionTitle(mcpPage, "Granular Permissions", 9)

			local permList = {
				{ key = "Inspect", label = "Inspect DataModel, UI & Console" },
				{ key = "Decompile", label = "Search & Decompile Scripts" },
				{ key = "Execute", label = "Evaluate & Execute Luau Code" },
				{ key = "Modify", label = "Modify Properties, Instances & Teleport" },
				{ key = "Remotes", label = "Fire Remotes & Remote Spy" },
				{ key = "UIAuto", label = "UI & Input Automation" },
				{ key = "Files", label = "Workspace Files & Save Instance" },
			}

			for idx, item in ipairs(permList) do
				local cb = addToggleCard(mcpPage, item.label, Settings.MCP.Permissions[item.key] and true or false, 9 + idx, function(v)
					Settings.MCP.Permissions[item.key] = v
					Main.MCP.DetectPreset()
					if Main.SaveSettings then pcall(Main.SaveSettings) end
					paintPresets()
				end)
				permCheckboxes[item.key] = cb
			end

			paintPresets()

			UI.OnThemeChanged(function()
				paintTabs()
				paintPresets()
				refreshThemeCards()
				for _, cb in pairs(permCheckboxes) do
					cb:Paint(false)
				end
			end)

			return window
		end

		return SUI
	end)()

	Main.CreateMainGui = function()
		local gui = create({
			{1,"ScreenGui",{IgnoreGuiInset=true,Name="MainMenu",ZIndexBehavior=Enum.ZIndexBehavior.Sibling,}},
			{2,"TextButton",{AnchorPoint=Vector2.new(0.5,0),AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface1,BorderSizePixel=0,FontFace=UI.F_EXTRA,Name="OpenButton",Parent={1},Position=UDim2.new(0.5,0,0,8),Size=UDim2.new(0,126,0,34),Text="Dex",TextColor3=UI.Colors.Text,TextSize=14,TextTransparency=0,ZIndex=5,}},
			{3,"UICorner",{CornerRadius=UDim.new(1,0),Parent={2},}},
			{102,"Frame",{AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=UI.Colors.Accent,BorderSizePixel=0,Name="StatusDot",Parent={2},Position=UDim2.new(0,16,0.5,0),Size=UDim2.new(0,7,0,7),ZIndex=6,}},
			{103,"UICorner",{CornerRadius=UDim.new(1,0),Parent={102},}},
			{4,"Frame",{AnchorPoint=Vector2.new(0.5,0),BackgroundColor3=UI.Colors.Surface1,ClipsDescendants=true,Name="MainFrame",Parent={2},Position=UDim2.new(0.5,0,1,8),Size=UDim2.new(0,286,0,286),ZIndex=4,}},
			{5,"UICorner",{CornerRadius=UDim.new(0,14),Parent={4},}},
			{6,"Frame",{BackgroundColor3=UI.Colors.Surface2,BorderSizePixel=0,Name="BottomFrame",Parent={4},Position=UDim2.new(0,0,1,-30),Size=UDim2.new(1,0,0,30),ZIndex=6,}},
			{7,"UICorner",{CornerRadius=UDim.new(0,14),Parent={6},}},
			{8,"Frame",{BackgroundColor3=UI.Colors.Surface2,BorderSizePixel=0,Name="CoverFrame",Parent={6},Size=UDim2.new(1,0,0,10),ZIndex=6,}},
			{9,"Frame",{BackgroundColor3=UI.Colors.Divider,BackgroundTransparency=0.5,BorderSizePixel=0,Name="Line",Parent={8},Position=UDim2.new(0,10,0,0),Size=UDim2.new(1,-20,0,1),ZIndex=7,}},
			{106,"TextLabel",{BackgroundTransparency=1,FontFace=UI.M_BOLD,Name="BrandVer",Parent={6},Position=UDim2.new(0,12,0,0),Size=UDim2.new(0,130,1,0),Text="DEX v"..Main.Version,TextColor3=UI.Colors.TextDim,TextSize=11,TextXAlignment=0,ZIndex=7,}},
			{10,"TextButton",{BackgroundTransparency=1,Font=3,Name="Settings",Parent={6},Position=UDim2.new(1,-56,0,3),Size=UDim2.new(0,24,0,24),Text="",TextColor3=UI.Colors.Text,TextSize=14,ZIndex=7,}},
			{11,"ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://6578871732",ImageColor3=UI.Colors.TextMuted,Name="Icon",Parent={10},Position=UDim2.new(0,4,0,4),Size=UDim2.new(0,16,0,16),ZIndex=8,}},
			{12,"TextButton",{BackgroundTransparency=1,Font=3,Name="Information",Parent={6},Position=UDim2.new(1,-30,0,3),Size=UDim2.new(0,24,0,24),Text="",TextColor3=UI.Colors.Text,TextSize=14,ZIndex=7,}},
			{13,"ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://6578933307",ImageColor3=UI.Colors.TextMuted,Name="Icon",Parent={12},Position=UDim2.new(0,4,0,4),Size=UDim2.new(0,16,0,16),ZIndex=8,}},
			{14,"ScrollingFrame",{Active=true,AnchorPoint=Vector2.new(0.5,0),BackgroundTransparency=1,BorderSizePixel=0,Name="AppsFrame",Parent={4},Position=UDim2.new(0.5,0,0,0),ScrollBarImageColor3=UI.Colors.SurfaceHover,ScrollBarThickness=4,Size=UDim2.new(0,286,0,254),ZIndex=5,}},
			{15,"Frame",{BackgroundTransparency=1,Name="Container",Parent={14},Position=UDim2.new(0,12,0,12),Size=UDim2.new(0,262,0,242),ZIndex=5,}},
			{16,"UIGridLayout",{CellSize=UDim2.new(0,82,0,74),CellPadding=UDim2.new(0,8,0,8),FillDirectionMaxCells=3,Parent={15},SortOrder=2,}},
			{17,"Frame",{BackgroundTransparency=1,Name="App",Parent={1},Size=UDim2.new(0,82,0,74),Visible=false,}},
			{18,"TextButton",{AutoButtonColor=false,BackgroundColor3=UI.Colors.Surface2,BorderSizePixel=0,FontFace=UI.F_SEMI,Name="Main",Parent={17},Size=UDim2.new(1,0,1,0),Text="",TextColor3=UI.Colors.Text,TextSize=12,BackgroundTransparency=0.35,ZIndex=6,}},
			{105,"UICorner",{CornerRadius=UDim.new(0,10),Parent={18},}},
			{107,"Frame",{AnchorPoint=Vector2.new(1,0),BackgroundColor3=UI.Colors.Accent,BackgroundTransparency=1,BorderSizePixel=0,Name="ActiveDot",Parent={18},Position=UDim2.new(1,-6,0,6),Size=UDim2.new(0,6,0,6),ZIndex=8,}},
			{108,"UICorner",{CornerRadius=UDim.new(1,0),Parent={107},}},
			{19,"ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://6579106223",ImageRectSize=Vector2.new(32,32),Name="Icon",Parent={18},Position=UDim2.new(0.5,-15,0,10),ScaleType=4,Size=UDim2.new(0,30,0,30),ZIndex=7,}},
			{20,"TextLabel",{BackgroundTransparency=1,BorderSizePixel=0,FontFace=UI.F_SEMI,Name="AppName",Parent={18},Position=UDim2.new(0,4,0,44),Size=UDim2.new(1,-8,0,26),Text="Explorer",TextColor3=UI.Colors.Text,TextSize=11,TextTruncate=1,TextWrapped=true,TextYAlignment=0,ZIndex=7,}},
		})
		UI.AttachBezel(gui.OpenButton, 99, 2.5, 10)
		UI.AttachBezel(gui.OpenButton.MainFrame, 14, 3, 20)
		UI.ShellGradient(gui.OpenButton.MainFrame)

		Main.MainGui = gui
		Main.AppsFrame = gui.OpenButton.MainFrame.AppsFrame
		Main.AppsContainer = Main.AppsFrame.Container
		Main.AppsContainerGrid = Main.AppsContainer.UIGridLayout
		Main.AppTemplate = gui.App
		Main.MainGuiOpen = false

		local openButton = gui.OpenButton
		openButton.BackgroundTransparency = 0
		openButton.MainFrame.Size = UDim2.new(0,0,0,0)
		openButton.MainFrame.Visible = false

		local pillIdleSize = UDim2.new(0,126,0,34)
		local pillHoverSize = UDim2.new(0,136,0,36)
		local pillTweenInfo = UI.TI_MED

		openButton.MouseButton1Click:Connect(function()
			Main.SetMainGuiOpen(not Main.MainGuiOpen)
		end)

		openButton.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				service.TweenService:Create(openButton,pillTweenInfo,{Size = pillHoverSize, BackgroundColor3 = UI.Colors.Surface3}):Play()
			end
		end)

		openButton.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				service.TweenService:Create(openButton,pillTweenInfo,{Size = pillIdleSize, BackgroundColor3 = UI.Colors.Surface1}):Play()
			end
		end)
		
		local infoDexIntro, isInfoCD

		-- Settings window & gear button in bottom bar
		Main.SettingsUI.Init()
		local settingsGear = openButton.MainFrame.BottomFrame.Settings
		settingsGear.Visible = true
		UI.Corner(settingsGear, 6)
		settingsGear.MouseEnter:Connect(function()
			UI.Tween(settingsGear.Icon, { ImageColor3 = UI.Colors.Accent }, UI.TI_FAST)
		end)
		settingsGear.MouseLeave:Connect(function()
			UI.Tween(settingsGear.Icon, { ImageColor3 = UI.Colors.TextMuted }, UI.TI_FAST)
		end)
		settingsGear.MouseButton1Click:Connect(function()
			Main.SetMainGuiOpen(false)
			if Main.SettingsUI.Window then
				Main.SettingsUI.Window:Show()
			end
		end)

		-- Refresh Explorer & Properties when user changes theme live
		UI.OnThemeChanged(function()
			if Explorer and Explorer.Refresh then pcall(Explorer.Refresh) end
			if Properties and Properties.Refresh then pcall(Properties.Refresh) end
			local dot = openButton:FindFirstChild("StatusDot")
			if dot then
				dot.BackgroundColor3 = Main.MainGuiOpen and UI.Colors.Gold or UI.Colors.Accent
			end
		end)

		-- Start local MCP Bridge automatically if enabled
		if Settings.MCP and Settings.MCP.Enabled and Settings.MCP.AutoConnect then
			Main.MCP.Start()
		end
		
		openButton.MainFrame.BottomFrame.Information.MouseButton1Click:Connect(function()
			local duration = 1
			local Infos = {
				"Contributors >>",
				"Toon (IY Dex and PRs)",
				"Moon (Dex)",
				"Cazan (3D Preview)",
			}
			
			if isInfoCD then return end
			isInfoCD = true
			if not infoDexIntro then
				infoDexIntro = Main.CreateIntro("Running")
				
				coroutine.wrap(function()
					while infoDexIntro do
						for i,text in Infos do
							if not infoDexIntro then break end
							infoDexIntro.SetProgress(text,(1 / #Infos) * i)
							task.wait(duration)
						end
					end
				end)()
				
				Lib.FastWait(1.5)
				isInfoCD = false
			else
				coroutine.wrap(function()
					infoDexIntro.Close()
					infoDexIntro = nil
					
					Lib.FastWait(1.5)
					isInfoCD = false
				end)()
			end
		end)

		-- Create Main Apps
		Main.CreateApp({Name = "Explorer", IconMap = Main.LargeIcons, Icon = "Explorer", Open = true, Window = Explorer.Window})

		Main.CreateApp({Name = "Properties", IconMap = Main.LargeIcons, Icon = "Properties", Open = true, Window = Properties.Window})

		local cptsOnMouseClick = nil
		Main.CreateApp({Name = "Click part to select", IconMap = Main.LargeIcons, Icon = 6, OnClick = function(callback)
			if callback then
				local mouse = Main.Mouse
				cptsOnMouseClick = mouse.Button1Down:Connect(function()
					pcall(function()
						local object = mouse.Target
						if nodes[object] then
							selection:Set(nodes[object])
							Explorer.ViewNode(nodes[object])
						end
					end)
				end)
			else if cptsOnMouseClick ~= nil then cptsOnMouseClick:Disconnect() cptsOnMouseClick = nil end end
		end})

		Main.CreateApp({Name = "Notepad", IconMap = Main.LargeIcons, Icon = "Script_Viewer", Window = ScriptViewer.Window})
		
		Main.CreateApp({Name = "Console", IconMap = Main.LargeIcons, Icon = "Output", Window = Console.Window})
		
		Main.CreateApp({Name = "Save Instance", IconMap = Main.LargeIcons, Icon = "Watcher", Window = SaveInstance.Window})
		
		Main.CreateApp({Name = "3D Viewer", IconMap = Explorer.LegacyClassIcons, Icon = 54, Window = ModelViewer.Window})

		Main.AI.Init()
		Main.CreateApp({Name = "AI Copilot", IconMap = Main.LargeIcons, Icon = "Script_Viewer", Window = Main.AI.Window})

		Main.ScriptExec.Init()
		Main.CreateApp({Name = "Executor", IconMap = Main.LargeIcons, Icon = "Output", Window = Main.ScriptExec.Window})

		--Main.CreateApp({Name = "Secret Service Panel", IconMap = Main.LargeIcons, Icon = "Output", Window = SecretServicePanel.Window})


		Lib.ShowGui(gui)
	end

	Main.SetupFilesystem = function()
		if not env.writefile or not env.makefolder then return end

		local writefile,makefolder = env.writefile,env.makefolder

		makefolder("dex")
		makefolder("dex/assets")
		makefolder("dex/saved")
		makefolder("dex/plugins")
		makefolder("dex/ModuleCache")
	end

	Main.LocalDepsUpToDate = function()
		return Main.DepsVersionData and Main.ClientVersion == Main.DepsVersionData[1]
	end

	Main.Init = function()
		Main.Elevated = pcall(function() local a = game:GetService("CoreGui"):GetFullName() end)
		
		if writefile and isfile and not isfile("DexSettings.json") then
			local exported = Main.ExportSettings()
			if exported then
				pcall(writefile, "DexSettings.json", exported)
			end
		end
		
		Main.InitEnv()
		Main.LoadSettings()
		
		Main.SetupFilesystem()

		-- Load Lib
		local intro = Main.CreateIntro("Initializing Library")
		Lib = Main.LoadModule("Lib")
		Lib.FastWait()

		-- Init other stuff
		Main.IncompatibleTest()

		-- Init icons
		Main.MiscIcons = Lib.IconMap.new("rbxassetid://6511490623",256,256,16,16)
		Main.MiscIcons:SetDict({
			Reference = 0,             Cut = 1,                         Cut_Disabled = 2,      Copy = 3,               Copy_Disabled = 4,    Paste = 5,                Paste_Disabled = 6,
			Delete = 7,                Delete_Disabled = 8,             Group = 9,             Group_Disabled = 10,    Ungroup = 11,         Ungroup_Disabled = 12,    TeleportTo = 13,
			Rename = 14,               JumpToParent = 15,               ExploreData = 16,      Save = 17,              CallFunction = 18,    CallRemote = 19,          Undo = 20,
			Undo_Disabled = 21,        Redo = 22,                       Redo_Disabled = 23,    Expand_Over = 24,       Expand = 25,          Collapse_Over = 26,       Collapse = 27,
			SelectChildren = 28,       SelectChildren_Disabled = 29,    InsertObject = 30,     ViewScript = 31,        AddStar = 32,         RemoveStar = 33,          Script_Disabled = 34,
			LocalScript_Disabled = 35, Play = 36,                       Pause = 37,            Rename_Disabled = 38,   Empty = 1000
		})
		Main.LargeIcons = Lib.IconMap.new("rbxassetid://6579106223",256,256,32,32)
		Main.LargeIcons:SetDict({
			Explorer = 0, Properties = 1, Script_Viewer = 2, Watcher = 3, Output = 4
		})
		
		--[[ Loading bypasses
		intro.SetProgress("Loading Adonis Bypass",0.1)
		pcall(Main.LoadAdonisBypass)
		
		intro.SetProgress("Loading GC Bypass",0.2)
		pcall(Main.LoadGCBypass)]]

		-- Fetch version if needed
		intro.SetProgress("Fetching Roblox Version",0.3)
		if Main.Elevated then
			local fileVer = Lib.ReadFile("dex/deps_version.dat")
			Main.ClientVersion = Version()
			if fileVer then
				Main.DepsVersionData = string.split(fileVer,"\n")
				if Main.LocalDepsUpToDate() then
					Main.RobloxVersion = Main.DepsVersionData[2]
				end
			end
			
			if not Main.RobloxVersion then
				local vOk, verBody = pcall(Main.HttpGet, "https://clientsettings.roblox.com/v2/client-version/WindowsStudio64/channel/LIVE")
				if vOk and type(verBody) == "string" then
					Main.RobloxVersion = verBody:match("(version%-[%w]+)")
				end
				Main.RobloxVersion = Main.RobloxVersion or tostring(Main.ClientVersion or "unknown")
			end
		end

		-- Fetch external deps (download API & RMD in parallel when uncached)
		intro.SetProgress("Fetching API & RMD",0.35)
		local preAPI, preRMD
		if Main.Elevated and not Main.LocalDepsUpToDate() then
			local rmdDone = false
			local rmdErr
			task.spawn(function()
				local ok, res = pcall(Main.HttpGet, "https://raw.githubusercontent.com/CloneTrooper1019/Roblox-Client-Tracker/roblox/ReflectionMetadata.xml")
				if ok then
					preRMD = res
				else
					rmdErr = res
				end
				rmdDone = true
			end)

			API = Main.FetchAPI(
				function()
					intro.SetProgress("Fetching API, Please Wait.",0.4)
				end,
				function()
					intro.SetProgress("Fetching API, Please Wait Due To Huge API File To Download.",0.45)
				end,
				function()
					intro.SetProgress("Fetching API, Still Downloading...",0.475)
				end
			)
			intro.SetProgress("Parsing RMD",0.5)
			while not rmdDone do task.wait(0.02) end
			if rmdErr and not preRMD then
				preRMD = nil
			end
			RMD = Main.FetchRMD(preRMD)
		else
			API = Main.FetchAPI(
				function()
					intro.SetProgress("Fetching API, Please Wait.",0.4)
				end,
				function()
					intro.SetProgress("Fetching API, Please Wait Due To Huge API File To Download.",0.45)
				end,
				function()
					intro.SetProgress("Fetching API, Still Downloading...",0.475)
				end
			)
			intro.SetProgress("Fetching RMD",0.5)
			RMD = Main.FetchRMD()
		end

		-- Save external deps locally if needed
		if Main.Elevated and env.writefile and not Main.LocalDepsUpToDate() then
			pcall(env.writefile, "dex/deps_version.dat", tostring(Main.ClientVersion) .. "\n" .. tostring(Main.RobloxVersion))
			pcall(env.writefile, "dex/rbx_api.dat", Main.RawAPI)
			pcall(env.writefile, "dex/rbx_rmd.dat", Main.RawRMD)
		end

		-- Load other modules
		intro.SetProgress("Loading Modules",0.75)
		Main.AppControls.Lib.InitDeps(Main.GetInitDeps()) -- Missing deps now available
		Main.LoadModules()
		Lib.FastWait()

		-- Init other modules
		intro.SetProgress("Initializing Modules",0.9)
		Explorer.Init()
		Properties.Init()
		ScriptViewer.Init()
		Console.Init()
		SaveInstance.Init()
		ModelViewer.Init()
		
		--SecretServicePanel.Init()
		
		Lib.FastWait()

		-- Done
		intro.SetProgress("Complete",1)
		coroutine.wrap(function()
			Lib.FastWait(1.25)
			intro.Close()
		end)()

		-- Init window system, create main menu, show explorer and properties
		Lib.Window.Init()
		Main.CreateMainGui()
		Explorer.Window:Show({Align = "right", Pos = 1, Size = 0.5, Silent = true})
		Properties.Window:Show({Align = "right", Pos = 2, Size = 0.5, Silent = true})
		
		Lib.DeferFunc(function() Lib.Window.ToggleSide("right") end)
	end

	return Main
end)()

-- Start
Main.Init()
