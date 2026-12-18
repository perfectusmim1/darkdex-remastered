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

-- @include "./ai_copilot.lua"
-- @include "./script_exec.lua"
-- @include "./mcp_bridge.lua"
-- @include "./settings_ui.lua"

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
