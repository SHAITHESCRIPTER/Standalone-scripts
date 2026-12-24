local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer

local function ui(title, h)
	local p = (gethui and gethui()) or game:GetService("CoreGui")
	local g = Instance.new("ScreenGui")
	g.Name = "svc_" .. title
	g.ResetOnSpawn = false
	if not pcall(function() g.Parent = p end) then g.Parent = lp:WaitForChild("PlayerGui") end
	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(220, h)
	f.Position = UDim2.fromOffset(480, 20)
	f.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
	f.BorderSizePixel = 0
	f.Active = true
	f.Parent = g
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 26)
	bar.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
	bar.BorderSizePixel = 0
	bar.Parent = f
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 8)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -40, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = title
	lbl.TextColor3 = Color3.fromRGB(225, 225, 230)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = bar
	local x = Instance.new("TextButton")
	x.Size = UDim2.fromOffset(20, 20)
	x.Position = UDim2.new(1, -24, 0, 3)
	x.BackgroundTransparency = 1
	x.Text = "X"
	x.TextColor3 = Color3.fromRGB(200, 200, 205)
	x.Font = Enum.Font.GothamBold
	x.TextSize = 12
	x.Parent = bar
	x.MouseButton1Click:Connect(function() g:Destroy() end)
	local dragging, start, sPos
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, start, sPos = true, i.Position, f.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			f.Position = UDim2.fromOffset(sPos.X.Offset + (i.Position.X - start.X), sPos.Y.Offset + (i.Position.Y - start.Y))
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 30)
	btn.Position = UDim2.fromOffset(10, 34)
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	btn.BorderSizePixel = 0
	btn.Text = "OFF"
	btn.TextColor3 = Color3.fromRGB(230, 230, 235)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Parent = f
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	return f, btn, g
end

local frame, btn, gui = ui("Anti Knockback", 76)
local on = false

btn.MouseButton1Click:Connect(function()
	on = not on
	btn.Text = on and "ON" or "OFF"
	btn.BackgroundColor3 = on and Color3.fromRGB(45, 150, 85) or Color3.fromRGB(60, 60, 70)
end)
gui.Destroying:Connect(function() on = false end)

task.spawn(function()
	while true do
		task.wait()
		local char = lp.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			if on then
				local rag = char:FindFirstChild("Ragdolled")
				if rag and rag.Value then
					hrp.Anchored = true
					hrp.AssemblyLinearVelocity = Vector3.zero
				else
					hrp.Anchored = false
				end
			elseif hrp.Anchored then
				hrp.Anchored = false
			end
		end
	end
end) 
