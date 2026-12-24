local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local lp = Players.LocalPlayer

local function ui(title, h)
	local p = (gethui and gethui()) or game:GetService("CoreGui")
	local g = Instance.new("ScreenGui")
	g.Name = "svc_" .. title
	g.ResetOnSpawn = false
	if not pcall(function() g.Parent = p end) then g.Parent = lp:WaitForChild("PlayerGui") end
	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(220, h)
	f.Position = UDim2.fromOffset(20, 180)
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

local frame, btn, gui = ui("Tween Slap Farm", 104)
local on = false
local tween
local tt = slider(frame, 72, "Tween time", 0.05, 1, 0.2, function() end)

local function fireTouch(a, b)
	if not a or not b then return end
	pcall(function() a.Touched:Fire(b) end)
	local f = firetouchinterest or FireTouchInterest
	if f then pcall(f, a, b, 0); pcall(f, a, b, 1) end
end

local function getRoot(plr)
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return nil end
	if char:FindFirstChildOfClass("ForceField") then return nil end
	return hrp
end

local function inArena(hrp)
	local flag = hrp.Parent and hrp.Parent:FindFirstChild("isInArena")
	return flag and flag.Value or true
end

local function inLobby(hrp)
	if hrp.Position.Y >= 300 then return true end
	local p = OverlapParams.new()
	p.FilterDescendantsInstances = { lp.Character }
	for _, v in ipairs(workspace:GetPartBoundsInRadius(hrp.Position, 15, p)) do
		if string.find(string.lower(v.Name), "lobby") then return true end
	end
	return false
end

local function slapTarget(hrp)
	local char = lp.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then return end
	local srcs = {}
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name == "Glove" or d.Name == "Hitbox" or string.find(string.lower(d.Name), "glove")) then
			srcs[#srcs + 1] = d
		end
	end
	local body = hrp.Parent
	local parts = { hrp }
	local torso = body:FindFirstChild("UpperTorso") or body:FindFirstChild("Torso")
	if torso then parts[#parts + 1] = torso end
	for _, src in ipairs(srcs) do
		src.CanTouch = true
		local old = src.CFrame
		src.CFrame = hrp.CFrame
		for _, p in ipairs(parts) do fireTouch(src, p) end
		src.CFrame = old
	end
end

btn.MouseButton1Click:Connect(function()
	on = not on
	btn.Text = on and "ON" or "OFF"
	btn.BackgroundColor3 = on and Color3.fromRGB(45, 150, 85) or Color3.fromRGB(60, 60, 70)
	if not on and tween then tween:Cancel() end
end)
gui.Destroying:Connect(function() on = false; if tween then tween:Cancel() end end)

task.spawn(function()
	while true do
		task.wait(0.05)
		if on then
			local char = lp.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				local best, bestDist
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= lp then
						local o = getRoot(plr)
						if o and inArena(o) and not inLobby(o) then
							local d = (o.Position - hrp.Position).Magnitude
							if not bestDist or d < bestDist then best, bestDist = o, d end
						end
					end
				end
				if best and best.Parent then
					if tween then tween:Cancel() end
					tween = TweenService:Create(hrp, TweenInfo.new(tt.value, Enum.EasingStyle.Linear), { CFrame = best.CFrame * CFrame.new(0, 0, 3) })
					tween:Play()
					tween.Completed:Wait()
					if best.Parent and best.Parent:FindFirstChildOfClass("Humanoid") then
						hrp.AssemblyLinearVelocity = Vector3.zero
						slapTarget(best)
					end
				end
			end
		end
	end
end)
