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
