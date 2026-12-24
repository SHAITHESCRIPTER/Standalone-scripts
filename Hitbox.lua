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
	f.Position = UDim2.fromOffset(250, 20)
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

local function slider(parent, y, label, min, max, def, cb)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -20, 0, 28)
	holder.Position = UDim2.fromOffset(10, y)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 12)
	lbl.BackgroundTransparency = 1
	lbl.Text = label .. " " .. def
	lbl.TextColor3 = Color3.fromRGB(185, 185, 190)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = holder
	local track = Instance.new("TextButton")
	track.Size = UDim2.new(1, 0, 0, 8)
	track.Position = UDim2.fromOffset(0, 17)
	track.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
	track.BorderSizePixel = 0
	track.Text = ""
	track.AutoButtonColor = false
	track.Parent = holder
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((def - min) / (max - min), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(80, 200, 130)
	fill.BorderSizePixel = 0
	fill.Parent = track
	local s = { value = def }
	local holding = false
	local function set(px)
		local a = math.clamp((px - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		s.value = min + a * (max - min)
		fill.Size = UDim2.new(a, 0, 1, 0)
		lbl.Text = label .. " " .. string.format("%.2f", s.value)
		cb(s.value)
	end
	track.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then holding = true; set(i.Position.X) end
	end)
	UIS.InputChanged:Connect(function(i)
		if holding and i.UserInputType == Enum.UserInputType.MouseMovement then set(i.Position.X) end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then holding = false end
	end)
	return s
end

local frame, btn, gui = ui("Hitbox Extend", 104)
local on = false
local orig = {}

local function getHb()
	local char = lp.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then return nil end
	local hb = tool:FindFirstChild("Hitbox", true)
	if hb and hb:IsA("BasePart") then return hb end
	local g = tool:FindFirstChild("Glove", true)
	if g and g:IsA("BasePart") then return g end
end

local function restore()
	for hb, d in pairs(orig) do
		if hb and hb.Parent then
			hb.Size, hb.Massless, hb.CanCollide = d.size, d.massless, d.cancollide
			hb.CanTouch, hb.Transparency = d.cantouch, d.trans
		end
	end
	orig = {}
end

local scale = slider(frame, 72, "Scale", 1, 10, 2.6, function(v)
	if on then restore(); local hb = getHb()
		if hb then
			orig[hb] = { size = hb.Size, massless = hb.Massless, cancollide = hb.CanCollide, cantouch = hb.CanTouch, trans = hb.Transparency }
			hb.CanCollide, hb.Massless, hb.CanTouch, hb.Transparency = false, true, true, 1
			hb.Size = hb.Size * v
		end
	end
end)

btn.MouseButton1Click:Connect(function()
	on = not on
	btn.Text = on and "ON" or "OFF"
	btn.BackgroundColor3 = on and Color3.fromRGB(45, 150, 85) or Color3.fromRGB(60, 60, 70)
	if not on then restore() end
end)
gui.Destroying:Connect(function() restore() end)

task.spawn(function()
	while true do
		task.wait(0.3)
		if on then
			local hb = getHb()
			if hb and not orig[hb] then
				orig[hb] = { size = hb.Size, massless = hb.Massless, cancollide = hb.CanCollide, cantouch = hb.CanTouch, trans = hb.Transparency }
				hb.CanCollide, hb.Massless, hb.CanTouch, hb.Transparency = false, true, true, 1
				hb.Size = hb.Size * scale.value
			end
		end
	end
end)
