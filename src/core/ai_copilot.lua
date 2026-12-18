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

