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
