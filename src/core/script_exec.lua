	-- ===== SCRIPT EXECUTOR MODULE =====
	Main.ScriptExec = (function()
		local Executor = {}

		function Executor.Init()
			local window = Lib.Window.new()
			window:SetTitle("Script Executor")
			window:Resize(400, 300)
			Executor.Window = window

			local content = window.GuiElems.Content
			content.BackgroundColor3 = Color3.fromRGB(22,22,28)

			-- Code input
			local codeBox = Instance.new("TextBox", content)
			codeBox.BackgroundColor3 = Color3.fromRGB(32,32,40)
			codeBox.BorderSizePixel = 0
			codeBox.Font = Enum.Font.Code
			codeBox.TextSize = 13
			codeBox.TextColor3 = Color3.fromRGB(220,220,230)
			codeBox.PlaceholderText = "-- Write Lua code here..."
			codeBox.PlaceholderColor3 = Color3.fromRGB(100,100,110)
			codeBox.TextXAlignment = Enum.TextXAlignment.Left
			codeBox.TextYAlignment = Enum.TextYAlignment.Top
			codeBox.ClearTextOnFocus = false
			codeBox.MultiLine = true
			codeBox.TextWrapped = true
			codeBox.Position = UDim2.new(0,8,0,8)
			codeBox.Size = UDim2.new(1,-16,1,-52)
			codeBox.Text = ""
			local cbCorner = Instance.new("UICorner", codeBox)
			cbCorner.CornerRadius = UDim.new(0,8)
			local cbPad = Instance.new("UIPadding", codeBox)
			cbPad.PaddingLeft = UDim.new(0,10)
			cbPad.PaddingRight = UDim.new(0,10)
			cbPad.PaddingTop = UDim.new(0,8)
			cbPad.PaddingBottom = UDim.new(0,8)
			Executor.CodeBox = codeBox

			-- Execute button
			local execBtn = Instance.new("TextButton", content)
			execBtn.BackgroundColor3 = Color3.fromRGB(10,132,255)
			execBtn.BorderSizePixel = 0
			execBtn.Font = Enum.Font.GothamBold
			execBtn.TextSize = 14
			execBtn.TextColor3 = Color3.new(1,1,1)
			execBtn.Text = "Execute"
			execBtn.AutoButtonColor = false
			execBtn.Position = UDim2.new(0,8,1,-38)
			execBtn.Size = UDim2.new(1,-86,0,30)
			local ebCorner = Instance.new("UICorner", execBtn)
			ebCorner.CornerRadius = UDim.new(0,8)

			execBtn.MouseButton1Click:Connect(function()
				local code = codeBox.Text
				if not code or code == "" then return end
				local fn, err = loadstring(code)
				if not fn then
					warn("[Executor] Compile error: " .. tostring(err))
					return
				end
				local ok, runtimeErr = pcall(fn)
				if not ok then
					warn("[Executor] Runtime error: " .. tostring(runtimeErr))
				end
			end)

			-- Clear button
			local clearBtn = Instance.new("TextButton", content)
			clearBtn.BackgroundColor3 = Color3.fromRGB(50,50,60)
			clearBtn.BorderSizePixel = 0
			clearBtn.Font = Enum.Font.GothamMedium
			clearBtn.TextSize = 11
			clearBtn.TextColor3 = Color3.fromRGB(180,180,190)
			clearBtn.Text = "Clear"
			clearBtn.AutoButtonColor = false
			clearBtn.Position = UDim2.new(1,-68,1,-38)
			clearBtn.Size = UDim2.new(0,60,0,30)
			local clCorner = Instance.new("UICorner", clearBtn)
			clCorner.CornerRadius = UDim.new(0,8)
			clearBtn.MouseButton1Click:Connect(function()
				codeBox.Text = ""
			end)
		end

		return Executor
	end)()
