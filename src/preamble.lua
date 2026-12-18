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
