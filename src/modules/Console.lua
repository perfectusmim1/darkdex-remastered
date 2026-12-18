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
