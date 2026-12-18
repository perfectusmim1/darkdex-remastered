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
