	-- ===== SCRIPT EXECUTOR MODULE =====
	Main.ScriptExec = (function()
		local Executor = {}

		function Executor.Init()
			local window = Lib.Window.new()
			window:SetTitle("Script Executor")
			window:Resize(440, 320)
			Executor.Window = window

			local content = window.GuiElems.Content
			content.BackgroundColor3 = UI.Colors.Surface1

			-- Recessed Code well
			local codeWell = Instance.new("Frame", content)
			codeWell.BackgroundColor3 = UI.Colors.Surface0
			codeWell.BorderSizePixel = 0
			codeWell.ClipsDescendants = true
			codeWell.Position = UDim2.new(0, 10, 0, 10)
			codeWell.Size = UDim2.new(1, -20, 1, -60)
			UI.Corner(codeWell, 10)

			local codeBox = Instance.new("TextBox", codeWell)
			codeBox.BackgroundTransparency = 1
			codeBox.BorderSizePixel = 0
			codeBox.FontFace = UI.M_SEMI
			codeBox.TextSize = 13
			codeBox.TextColor3 = UI.Colors.Text
			codeBox.PlaceholderText = "-- Write Luau code here..."
			codeBox.PlaceholderColor3 = UI.Colors.TextDim
			codeBox.TextXAlignment = Enum.TextXAlignment.Left
			codeBox.TextYAlignment = Enum.TextYAlignment.Top
			codeBox.ClearTextOnFocus = false
			codeBox.MultiLine = true
			codeBox.TextWrapped = true
			codeBox.Position = UDim2.new(0, 0, 0, 0)
			codeBox.Size = UDim2.new(1, 0, 1, 0)
			codeBox.Text = ""
			UI.Pad(codeBox, 12, 12, 10, 10)
			UI.BindFocusWell(codeWell, codeBox)
			Executor.CodeBox = codeBox

			-- Execute button (Emerald CTA)
			local execBtn = Instance.new("TextButton", content)
			execBtn.BackgroundColor3 = UI.Colors.Success
			execBtn.BorderSizePixel = 0
			execBtn.FontFace = UI.F_BOLD
			execBtn.TextSize = 13
			execBtn.TextColor3 = UI.Colors.White
			execBtn.Text = "Execute"
			execBtn.AutoButtonColor = false
			execBtn.Position = UDim2.new(0, 10, 1, -40)
			execBtn.Size = UDim2.new(1, -96, 0, 30)
			UI.Corner(execBtn, 8)
			UI.BindSurface(execBtn, UI.Colors.Success, UI.Colors.SuccessHover, UI.Colors.SuccessPress)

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
			clearBtn.BackgroundColor3 = UI.Colors.Surface3
			clearBtn.BorderSizePixel = 0
			clearBtn.FontFace = UI.F_BOLD
			clearBtn.TextSize = 12
			clearBtn.TextColor3 = UI.Colors.Text
			clearBtn.Text = "Clear"
			clearBtn.AutoButtonColor = false
			clearBtn.Position = UDim2.new(1, -78, 1, -40)
			clearBtn.Size = UDim2.new(0, 68, 0, 30)
			UI.Corner(clearBtn, 8)
			UI.BindSurface(clearBtn, UI.Colors.Surface3, UI.Colors.SurfaceHover, UI.Colors.SurfacePress)
			clearBtn.MouseButton1Click:Connect(function()
				codeBox.Text = ""
			end)
		end

		return Executor
	end)()
