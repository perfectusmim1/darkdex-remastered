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
		window:Resize(500,400)
		ScriptViewer.Window = window

		codeFrame = Lib.CodeFrame.new()
		codeFrame.Frame.Position = UDim2.new(0,0,0,20)
		codeFrame.Frame.Size = UDim2.new(1,0,1,-40)
		codeFrame.Frame.Parent = window.GuiElems.Content
		
		local copy = Instance.new("TextButton",window.GuiElems.Content)
		copy.BackgroundTransparency = 1
		copy.Size = UDim2.new(0.33,0,0,20)
		copy.Position = UDim2.new(0,0,0,0)
		copy.Text = "Copy to Clipboard"
		
		if env.setclipboard then
			copy.TextColor3 = Color3.new(1,1,1)
			copy.Interactable = true
		else
			copy.TextColor3 = Color3.new(0.5,0.5,0.5)
			copy.Interactable = false
		end

		copy.MouseButton1Click:Connect(function()
			if not env.setclipboard then return end
			local source = codeFrame:GetText()
			env.setclipboard(source)
		end)

		local save = Instance.new("TextButton",window.GuiElems.Content)
		save.BackgroundTransparency = 1
		save.Size = UDim2.new(0.33,0,0,20)
		save.Position = UDim2.new(0.33,0,0,0)
		save.Text = "Save to File"
		save.TextColor3 = Color3.new(1,1,1)
		
		if env.writefile then
			save.TextColor3 = Color3.new(1,1,1)
			save.Interactable = true
		else
			save.TextColor3 = Color3.new(0.5,0.5,0.5)
			--save.Interactable = false
		end

		save.MouseButton1Click:Connect(function()
			local source = codeFrame:GetText()
			local filename = "Place_"..game.PlaceId.."_Script_"..os.time()..".txt"

			Lib.SaveAsPrompt(filename,source)
			--env.writefile(filename,source)
		end)
		
		dumpbtn = Instance.new("TextButton",window.GuiElems.Content)
		dumpbtn.BackgroundTransparency = 1
		dumpbtn.Position = UDim2.new(0.7,0,0,0)
		dumpbtn.Size = UDim2.new(0.3,0,0,20)
		dumpbtn.Text = "Dump Functions"
		dumpbtn.TextColor3 = Color3.new(0.5,0.5,0.5)
		
		if env.getgc then
			dumpbtn.TextColor3 = Color3.new(1,1,1)
			dumpbtn.Interactable = true
		else
			dumpbtn.TextColor3 = Color3.new(0.5,0.5,0.5)
			dumpbtn.Interactable = false
		end

		dumpbtn.MouseButton1Click:Connect(function()
			if PreviousScr ~= nil then
				pcall(ScriptViewer.DumpFunctions, PreviousScr)
			end
		end)
		
		-- Buttons below the editor
		
		
		execute = Instance.new("TextButton",window.GuiElems.Content)
		execute.BackgroundTransparency = 1
		execute.Size = UDim2.new(0.5,0,0,20)
		execute.Position = UDim2.new(0,0,1,-20)
		execute.Text = "Execute"
		execute.TextColor3 = Color3.new(1,1,1)
		
		if env.loadstring then
			execute.TextColor3 = Color3.new(1,1,1)
			execute.Interactable = true
		else
			execute.TextColor3 = Color3.new(0.5,0.5,0.5)
			execute.Interactable = false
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

		clear = Instance.new("TextButton",window.GuiElems.Content)
		clear.BackgroundTransparency = 1
		clear.Size = UDim2.new(0.5,0,0,20)
		clear.Position = UDim2.new(0.5,0,1,-20)
		clear.Text = "Clear"
		clear.TextColor3 = Color3.new(1,1,1)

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
