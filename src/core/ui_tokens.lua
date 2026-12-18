-- Unified Tactile Design System ("Obsidian Foundry")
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

	UI.Colors = {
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
	}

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
		return grad
	end

	-- Zero-jitter pure color/transparency hover & press surface interaction
	function UI.BindSurface(btn, restCol, hoverCol, pressCol, opts)
		opts = opts or {}
		local hovered = false
		local pressed = false
		local restTrans = opts.restTrans
		local hoverTrans = opts.hoverTrans
		local pressTrans = opts.pressTrans

		if restCol then btn.BackgroundColor3 = restCol end
		if restTrans ~= nil then btn.BackgroundTransparency = restTrans end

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
			if not pressed then apply(hoverCol, hoverTrans, UI.TI_FAST) end
		end)
		btn.MouseLeave:Connect(function()
			hovered = false
			if not pressed then apply(restCol, restTrans, UI.TI_MED) end
		end)
		btn.MouseButton1Down:Connect(function()
			pressed = true
			apply(pressCol or hoverCol, pressTrans ~= nil and pressTrans or hoverTrans, UI.TI_FAST)
		end)
		btn.MouseButton1Up:Connect(function()
			pressed = false
			if hovered then
				apply(hoverCol, hoverTrans, UI.TI_FAST)
			else
				apply(restCol, restTrans, UI.TI_MED)
			end
		end)
	end

	-- Recessed input well with smooth focus glow stroke
	function UI.BindFocusWell(container, textBox)
		local st = UI.CushionStroke(container, UI.Colors.AccentStroke, 0.88, 2)
		textBox.Focused:Connect(function()
			UI.Tween(st, { Color = UI.Colors.AccentStroke, Transparency = 0.22 }, UI.TI_FAST)
		end)
		textBox.FocusLost:Connect(function()
			UI.Tween(st, { Color = UI.Colors.BezelMid, Transparency = 0.72 }, UI.TI_MED)
		end)
		return st
	end

	return UI
end)()
