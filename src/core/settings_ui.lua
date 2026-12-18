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

			-- Permission Presets
			addSectionTitle(mcpPage, "Permission Presets", 5)

			local presetBar = Instance.new("Frame", mcpPage)
			presetBar.BackgroundColor3 = UI.Colors.Surface2
			presetBar.BorderSizePixel = 0
			presetBar.LayoutOrder = 6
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

			addSectionTitle(mcpPage, "Granular Permissions", 7)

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
				local cb = addToggleCard(mcpPage, item.label, Settings.MCP.Permissions[item.key] and true or false, 7 + idx, function(v)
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
