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
	f.Position = UDim2.fromOffset(480, 320)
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

local frame, btn, gui = ui("Player ESP", 100)
local on = false

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -20, 0, 26)
info.Position = UDim2.fromOffset(10, 70)
info.BackgroundTransparency = 1
info.Text = "tracked: 0"
info.TextColor3 = Color3.fromRGB(160, 160, 165)
info.Font = Enum.Font.Gotham
info.TextSize = 11
info.TextXAlignment = Enum.TextXAlignment.Left
info.Parent = frame

local function clean(plr)
	local char = plr.Character
	if not char then return end
	local hl = char:FindFirstChild("svc_esp")
	if hl then hl:Destroy() end
	local bb = char:FindFirstChild("svc_esp_bb", true)
	if bb then bb:Destroy() end
end

local function apply(plr)
	if plr == lp or not on then return end
	local char = plr.Character
	local head = char and char:FindFirstChild("Head")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not head or not hrp or char:FindFirstChild("svc_esp") then return end
	local hl = Instance.new("Highlight")
	hl.Name = "svc_esp"
	hl.FillColor = Color3.fromRGB(70, 190, 120)
	hl.FillTransparency = 0.65
	hl.OutlineColor = Color3.fromRGB(140, 255, 175)
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = char
	local bb = Instance.new("BillboardGui")
	bb.Name = "svc_esp_bb"
	bb.Size = UDim2.fromOffset(140, 34)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Parent = head
	local tl = Instance.new("TextLabel")
	tl.Name = "txt"
	tl.Size = UDim2.new(1, 0, 1, 0)
	tl.BackgroundTransparency = 1
	tl.TextColor3 = Color3.fromRGB(200, 255, 215)
	tl.Font = Enum.Font.GothamBold
	tl.TextSize = 12
	tl.TextStrokeTransparency = 0.4
	tl.Text = plr.Name
	tl.Parent = bb
end

local function wipe()
	for _, plr in ipairs(Players:GetPlayers()) do clean(plr) end
	info.Text = "tracked: 0"
end

btn.MouseButton1Click:Connect(function()
	on = not on
	btn.Text = on and "ON" or "OFF"
	btn.BackgroundColor3 = on and Color3.fromRGB(45, 150, 85) or Color3.fromRGB(60, 60, 70)
	if on then
		for _, plr in ipairs(Players:GetPlayers()) do apply(plr) end
	else
		wipe()
	end
end)
gui.Destroying:Connect(function() on = false; wipe() end)

local conns = {}
local function hook(plr)
	conns[plr] = plr.CharacterAdded:Connect(function()
		task.wait(0.5)
		apply(plr)
	end)
end
for _, plr in ipairs(Players:GetPlayers()) do hook(plr) end
Players.PlayerAdded:Connect(hook)
Players.PlayerRemoving:Connect(function(plr)
	local c = conns[plr]
	if c then c:Disconnect(); conns[plr] = nil end
end)

task.spawn(function()
	while true do
		task.wait(0.3)
		if on then
			local char = lp.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local n = 0
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= lp then
					apply(plr)
					local th = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
					local bb = plr.Character and plr.Character:FindFirstChild("svc_esp_bb", true)
					local txt = bb and bb:FindFirstChild("txt")
					if txt and th and hrp then
						local hum = plr.Character:FindFirstChildOfClass("Humanoid")
						local hp = hum and math.floor(hum.Health) or 0
						txt.Text = plr.Name .. "  [" .. hp .. "]  " .. math.floor((hrp.Position - th.Position).Magnitude) .. "m"
						n += 1
					end
				end
			end
			info.Text = "tracked: " .. n
		end
	end
end)
