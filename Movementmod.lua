--[[
    Fly  •  Venice  (IY-style)
    F = toggle (PC) | floating button = toggle (mobile)
    Space / jump button = up   |   Shift / ▼ = down
]]

local Players     = game:GetService("Players")
local UIS         = game:GetService("UserInputService")
local RunService  = game:GetService("RunService")
local Workspace   = game:GetService("Workspace")
local LP          = Players.LocalPlayer

if getgenv().VeniceFly then pcall(getgenv().VeniceFly.off) end

local Camera   = Workspace.CurrentCamera
local flying   = false
local speed    = 50
local up, down = false, false
local bv, gyro, hum, root, char
local touched  = {}
local conns    = {}

local Controls
pcall(function()
    Controls = require(LP.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
end)

local function moveVec()
    if Controls then
        local ok, v = pcall(function() return Controls:GetMoveVector() end)
        if ok and v then return v end
    end
    return hum and hum.MoveDirection or Vector3.zero
end

local function setCollide(state)
    if not char then return end
    if state then
        for p in pairs(touched) do
            if p.Parent then p.CanCollide = true end
        end
        touched = {}
    else
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                touched[p] = true
                p.CanCollide = false
            end
        end
    end
end

local function on()
    if flying then return end
    char = LP.Character
    if not char then return end
    hum  = char:FindFirstChildOfClass("Humanoid")
    root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end

    flying = true
    hum.PlatformStand = true
    hum.WalkSpeed = 0
    setCollide(false)

    bv = Instance.new("BodyVelocity")
    bv.MaxForce, bv.P, bv.Velocity = Vector3.new(1e6,1e6,1e6), 1250, Vector3.zero
    bv.Parent = root

    gyro = Instance.new("BodyGyro")
    gyro.MaxTorque, gyro.P, gyro.D = Vector3.new(1e6,1e6,1e6), 3000, 100
    gyro.CFrame = root.CFrame
    gyro.Parent = root

    conns[#conns+1] = RunService.RenderStepped:Connect(function()
        if not flying then return end
        if not root or not root.Parent then return getgenv().VeniceFly.off() end

        local mv = moveVec()
        local dir = Camera.CFrame.LookVector * -mv.Z + Camera.CFrame.RightVector * mv.X
        if dir.Magnitude > 0 then dir = dir.Unit end

        local v = dir * speed
        if up then v += Vector3.new(0, speed, 0) end
        if down then v -= Vector3.new(0, speed, 0) end

        bv.Velocity = v
        gyro.CFrame = root.CFrame
    end)
end

local function off()
    if not flying then return end
    flying, up, down = false, false, false

    if bv then bv:Destroy() bv = nil end
    if gyro then gyro:Destroy() gyro = nil end
    if hum then
        hum.PlatformStand = false
        hum.WalkSpeed = 16
    end
    setCollide(true)
    for _, c in ipairs(conns) do pcall(c.Disconnect, c) end
    conns = {}
end

local function toggle() if flying then off() else on() end end
getgenv().VeniceFly = { on = on, off = off, toggle = toggle, setSpeed = function(n) speed = n end }

-- keyboard
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.F then toggle() end
    if not flying then return end
    if i.KeyCode == Enum.KeyCode.Space then up = true end
    if i.KeyCode == Enum.KeyCode.LeftShift then down = true end
end)
UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.Space then up = false end
    if i.KeyCode == Enum.KeyCode.LeftShift then down = false end
end)

-- respawn safety
LP.CharacterAdded:Connect(function() if flying then off() end end)

-- ================= mobile =================
local Gui = Instance.new("ScreenGui")
Gui.Name, Gui.ResetOnSpawn, Gui.IgnoreGuiInset, Gui.DisplayOrder = "VeniceFly", false, true, 1000
pcall(function() Gui.Parent = game:GetService("CoreGui") end)
if not Gui.Parent then Gui.Parent = LP:WaitForChild("PlayerGui") end

local Fab = Instance.new("TextButton")
Fab.Size, Fab.AnchorPoint = UDim2.fromOffset(54,54), Vector2.new(1,1)
Fab.Position, Fab.BackgroundColor3, Fab.BorderSizePixel = UDim2.new(1,-18,1,-80), Color3.fromRGB(120,90,255), 0
Fab.Text, Fab.Font, Fab.TextSize, Fab.TextColor3 = "FLY", Enum.Font.GothamBold, 12, Color3.new(1,1,1)
Fab.AutoButtonColor = false
Fab.Parent = Gui
Instance.new("UICorner", Fab).CornerRadius = UDim.new(1,0)

Fab.MouseButton1Click:Connect(toggle)

local DownBtn = Instance.new("TextButton")
DownBtn.Size, DownBtn.AnchorPoint = UDim2.fromOffset(54,54), Vector2.new(1,1)
DownBtn.Position, DownBtn.BackgroundColor3, DownBtn.BorderSizePixel = UDim2.new(1,-80,1,-80), Color3.fromRGB(120,90,255), 0
DownBtn.Text, DownBtn.Font, DownBtn.TextSize, DownBtn.TextColor3 = "▼", Enum.Font.GothamBold, 20, Color3.new(1,1,1)
DownBtn.AutoButtonColor = false
DownBtn.Visible = false
DownBtn.Parent = Gui
Instance.new("UICorner", DownBtn).CornerRadius = UDim.new(1,0)

DownBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then down = true end
end)
DownBtn.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then down = false end
end)

-- jump button = ascend, re-bound each spawn
local function hookJump()
    local tg = LP.PlayerGui:WaitForChild("TouchGui", 10)
    local frame = tg and tg:FindFirstChild("TouchControlFrame")
    local jump = frame and frame:FindFirstChild("JumpButton")
    if not jump then return end
    jump.InputBegan:Connect(function(i)
        if flying and i.UserInputType == Enum.UserInputType.Touch then up = true end
    end)
    jump.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then up = false end
    end)
end
task.spawn(hookJump)
LP.CharacterAdded:Connect(function() task.wait(1) hookJump() end)

RunService.RenderStepped:Connect(function()
    DownBtn.Visible = flying
    Fab.BackgroundColor3 = flying and Color3.fromRGB(70,190,120) or Color3.fromRGB(120,90,255)
end)
