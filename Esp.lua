--[[
    Universal ESP (Mobile)  •  Venice
    Floating button = menu | works with or without Drawing API
]]

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local LocalPlayer      = Players.LocalPlayer

if getgenv().VeniceESP then pcall(getgenv().VeniceESP.Unload) end

local Camera = Workspace.CurrentCamera
local USE_DRAWING = (Drawing ~= nil)
local Objects, Connections, Unloaded = {}, {}, false

local function track(c) Connections[#Connections + 1] = c return c end

local Config = {
    Enabled = true, Box = true, Name = true, Health = true, Distance = true,
    Tracer = true, Skeleton = true, HeadDot = false, TeamCheck = true,
    MaxDistance = 1000, TextSize = 14,
    BoxColor = Color3.fromRGB(255,255,255), SkeletonColor = Color3.fromRGB(255,255,255),
    TracerColor = Color3.fromRGB(255,255,255), NameColor = Color3.fromRGB(255,255,255),
    HealthColor = Color3.fromRGB(0,255,127),
}

local R15_LINKS = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local R6_LINKS = {
    {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"},
}

-- ===================== BACKEND WRAPPERS =====================
local function drawingBox(filled)
    local o = Drawing.new("Square")
    o.Center, o.Thickness, o.Filled, o.Visible = false, 1, filled, false
    return {
        rect = function(x,y,w,h) o.Position = Vector2.new(x,y) o.Size = Vector2.new(w,h) end,
        color = function(c) o.Color = c end,
        visible = function(v) o.Visible = v end,
        destroy = function() pcall(o.Remove, o) end,
    }
end

local function drawingText()
    local o = Drawing.new("Text")
    o.Center, o.Outline, o.OutlineColor, o.Visible, o.Transparency = true, true, Color3.new(0,0,0), false, 0
    return {
        pos = function(x,y) o.Position = Vector2.new(x,y) end,
        size = function(n) o.Size = n end,
        color = function(c) o.Color = c end,
        text = function(s) o.Text = s end,
        visible = function(v) o.Visible = v end,
        destroy = function() pcall(o.Remove, o) end,
    }
end

local function drawingLine()
    local o = Drawing.new("Line")
    o.Thickness, o.Visible = 1, false
    return {
        line = function(x1,y1,x2,y2) o.From = Vector2.new(x1,y1) o.To = Vector2.new(x2,y2) end,
        color = function(c) o.Color = c end,
        visible = function(v) o.Visible = v end,
        destroy = function() pcall(o.Remove, o) end,
    }
end

local function guiBox(parent, filled)
    local f = Instance.new("Frame")
    f.BorderSizePixel, f.BackgroundTransparency, f.Visible = 0, filled and 0 or 1, false
    f.Parent = parent
    local stroke
    if not filled then
        stroke = Instance.new("UIStroke", f)
        stroke.Thickness, stroke.Color = 1, Color3.new(1,1,1)
    end
    return {
        rect = function(x,y,w,h) f.Position = UDim2.fromOffset(x,y) f.Size = UDim2.fromOffset(w,h) end,
        color = function(c)
            if stroke then stroke.Color = c else f.BackgroundColor3 = c end
        end,
        visible = function(v) f.Visible = v end,
        destroy = function() f:Destroy() end,
    }
end

local function guiText(parent)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency, t.TextStrokeTransparency = 1, 0
    t.TextStrokeColor3, t.Font, t.TextColor3 = Color3.new(0,0,0), Enum.Font.Gotham, Color3.new(1,1,1)
    t.TextSize, t.Visible = 14, false
    t.AnchorPoint = Vector2.new(0.5, 1)
    t.Parent = parent
    return {
        pos = function(x,y) t.Position = UDim2.fromOffset(x,y) end,
        size = function(n) t.TextSize = n end,
        color = function(c) t.TextColor3 = c end,
        text = function(s) t.Text = s end,
        visible = function(v) t.Visible = v end,
        destroy = function() t:Destroy() end,
    }
end

local function guiLine(parent)
    local f = Instance.new("Frame")
    f.AnchorPoint, f.BorderSizePixel, f.Visible = Vector2.new(0.5,0.5), 0, false
    f.Parent = parent
    return {
        line = function(x1,y1,x2,y2)
            local dx, dy = x2-x1, y2-y1
            f.Size = UDim2.fromOffset(math.sqrt(dx*dx+dy*dy), 1)
            f.Position = UDim2.fromOffset((x1+x2)/2, (y1+y2)/2)
            f.Rotation = math.deg(math.atan2(dy, dx))
        end,
        color = function(c) f.BackgroundColor3 = c end,
        visible = function(v) f.Visible = v end,
        destroy = function() f:Destroy() end,
    }
end

local function headDot(parent)
    if USE_DRAWING then
        local o = Drawing.new("Circle")
        o.Filled, o.Radius, o.Thickness, o.Visible = true, 3, 1, false
        return {
            pos = function(x,y) o.Position = Vector2.new(x,y) end,
            color = function(c) o.Color = c end,
            visible = function(v) o.Visible = v end,
            destroy = function() pcall(o.Remove, o) end,
        }
    end
    local f = Instance.new("Frame")
    f.AnchorPoint, f.Size, f.BorderSizePixel, f.Visible = Vector2.new(0.5,0.5), UDim2.fromOffset(5,5), 0, false
    f.BackgroundColor3 = Color3.new(1,1,1)
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(1,0)
    return {
        pos = function(x,y) f.Position = UDim2.fromOffset(x,y) end,
        color = function(c) f.BackgroundColor3 = c end,
        visible = function(v) f.Visible = v end,
        destroy = function() f:Destroy() end,
    }
end

-- GUI fallback container
local EspGui, EspHolder
if not USE_DRAWING then
    EspGui = Instance.new("ScreenGui")
    EspGui.Name, EspGui.ResetOnSpawn, EspGui.IgnoreGuiInset, EspGui.DisplayOrder = "VeniceESPWorld", false, true, 5
    pcall(function() EspGui.Parent = game:GetService("CoreGui") end)
    if not EspGui.Parent then EspGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
    EspHolder = Instance.new("Frame")
    EspHolder.Size, EspHolder.BackgroundTransparency, EspHolder.BorderSizePixel = UDim2.fromScale(1,1), 1, 0
    EspHolder.Parent = EspGui
end

local function parent() return EspHolder end
local function box(f) if USE_DRAWING then return drawingBox(f) else return guiBox(EspHolder, f) end end
local function text() if USE_DRAWING then return drawingText() else return guiText(EspHolder) end end
local function line() if USE_DRAWING then return drawingLine() else return guiLine(EspHolder) end end
local function dot() return headDot(EspHolder) end

-- ===================== RENDER =====================
local function createObjects()
    local o = {
        outline = box(false), box = box(false), name = text(), dist = text(),
        hpBg = box(true), hpFill = box(true), tracer = line(), headDot = dot(), skeleton = {},
    }
    for i = 1, #R15_LINKS do o.skeleton[i] = line() end
    return o
end

local function hideAll(o)
    for k, v in pairs(o) do
        if k == "skeleton" then for _, l in ipairs(v) do l.visible(false) end
        elseif v then v.visible(false) end
    end
end

local function destroyAll(o)
    for k, v in pairs(o) do
        if k == "skeleton" then for _, l in ipairs(v) do l.destroy() end
        elseif v then v.destroy() end
    end
end

local function updateSkeleton(o, char, links)
    local used = 0
    for _, link in ipairs(links) do
        used = used + 1
        local l = o.skeleton[used]
        local a, b = char:FindFirstChild(link[1]), char:FindFirstChild(link[2])
        if a and b and Config.Skeleton then
            local sa, va = Camera:WorldToViewportPoint(a.Position)
            local sb, vb = Camera:WorldToViewportPoint(b.Position)
            if va and vb then
                l.line(sa.X, sa.Y, sb.X, sb.Y) l.color(Config.SkeletonColor) l.visible(true)
            else l.visible(false) end
        else l.visible(false) end
    end
    for i = used + 1, #o.skeleton do o.skeleton[i].visible(false) end
end

local function renderPlayer(player)
    local o = Objects[player]
    if not o then return end
    local char = player.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    local head = char and char:FindFirstChild("Head")
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))

    local show = Config.Enabled and char and hum and head and root and hum.Health > 0 and player ~= LocalPlayer
    if show and Config.TeamCheck and LocalPlayer.Team and player.Team == LocalPlayer.Team then show = false end
    local dist = 0
    if show then
        dist = (root.Position - Camera.CFrame.Position).Magnitude
        if dist > Config.MaxDistance then show = false end
    end
    if not show then hideAll(o) return end

    local hs, hv = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.75, 0))
    local rs, rv = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 2.6, 0))
    if not hv or not rv then hideAll(o) return end
    local h = rs.Y - hs.Y
    if h <= 0 then hideAll(o) return end
    local w, x, y = h / 1.9, hs.X - (h / 1.9) / 2, hs.Y

    if Config.Box then
        o.outline.rect(x-1, y-1, w+2, h+2) o.outline.color(Color3.new(0,0,0)) o.outline.visible(true)
        o.box.rect(x, y, w, h) o.box.color(Config.BoxColor) o.box.visible(true)
    else o.box.visible(false) o.outline.visible(false) end

    if Config.Name then
        o.name.pos(hs.X, y - 4) o.name.size(Config.TextSize) o.name.color(Config.NameColor)
        o.name.text(player.Name) o.name.visible(true)
    else o.name.visible(false) end

    if Config.Distance then
        o.dist.pos(hs.X, rs.Y + 4 + Config.TextSize) o.dist.size(Config.TextSize)
        o.dist.text(("%d studs"):format(dist)) o.dist.visible(true)
    else o.dist.visible(false) end

    if Config.Health then
        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        o.hpBg.rect(x+w+4, y, 3, h) o.hpBg.color(Color3.new(0,0,0)) o.hpBg.visible(true)
        o.hpFill.rect(x+w+4, y + h*(1-pct), 3, h*pct)
        o.hpFill.color(Config.HealthColor:Lerp(Color3.fromRGB(255,40,40), 1-pct)) o.hpFill.visible(true)
    else o.hpBg.visible(false) o.hpFill.visible(false) end

    if Config.Tracer then
        o.tracer.line(Camera.ViewportSize.X/2, Camera.ViewportSize.Y, hs.X, rs.Y)
        o.tracer.color(Config.TracerColor) o.tracer.visible(true)
    else o.tracer.visible(false) end

    if Config.HeadDot then o.headDot.pos(hs.X, hs.Y) o.headDot.visible(true)
    else o.headDot.visible(false) end

    updateSkeleton(o, char, char:FindFirstChild("UpperTorso") and R15_LINKS or R6_LINKS)
end

local function addPlayer(p) if not Objects[p] then Objects[p] = createObjects() end end
local function removePlayer(p) if Objects[p] then destroyAll(Objects[p]) Objects[p] = nil end end

for _, p in ipairs(Players:GetPlayers()) do addPlayer(p) end
track(Players.PlayerAdded:Connect(addPlayer))
track(Players.PlayerRemoving:Connect(removePlayer))
track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if Workspace.CurrentCamera then Camera = Workspace.CurrentCamera end
end))
track(RunService.RenderStepped:Connect(function()
    if Unloaded then return end
    for p in pairs(Objects) do pcall(renderPlayer, p) end
end))

-- ===================== MOBILE UI =====================
local ACCENT = Color3.fromRGB(120, 90, 255)

local Gui = Instance.new("ScreenGui")
Gui.Name, Gui.ResetOnSpawn, Gui.IgnoreGuiInset, Gui.DisplayOrder = "VeniceESPUI", false, true, 1000
pcall(function() Gui.Parent = game:GetService("CoreGui") end)
if not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- floating launcher
local Fab = Instance.new("TextButton")
Fab.Size, Fab.AnchorPoint = UDim2.fromOffset(52, 52), Vector2.new(1, 1)
Fab.Position, Fab.BackgroundColor3, Fab.BorderSizePixel = UDim2.new(1, -18, 1, -140), ACCENT, 0
Fab.Text, Fab.Font, Fab.TextSize, Fab.TextColor3 = "ESP", Enum.Font.GothamBold, 13, Color3.new(1,1,1)
Fab.AutoButtonColor = false
Fab.Parent = Gui
Instance.new("UICorner", Fab).CornerRadius = UDim.new(1, 0)

local Panel = Instance.new("Frame")
Panel.Size, Panel.Position, Panel.BackgroundColor3, Panel.BorderSizePixel = UDim2.fromOffset(268, 420), UDim2.new(1, -286, 1, -212), Color3.fromRGB(22,22,26), 0
Panel.Visible, Panel.Active = false, true
Panel.Parent = Gui
Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 10)
local ps = Instance.new("UIStroke", Panel) ps.Color, ps.Thickness, ps.Transparency = ACCENT, 1, 0.4

local Head = Instance.new("TextLabel")
Head.Size, Head.BackgroundColor3, Head.BorderSizePixel = UDim2.new(1,0,0,40), Color3.fromRGB(30,30,36), 0
Head.Text, Head.Font, Head.TextSize, Head.TextColor3 = "  ESP  •  Venice", Enum.Font.GothamBold, 13, Color3.new(1,1,1)
Head.TextXAlignment = Enum.TextXAlignment.Left
Head.Parent = Panel
Instance.new("UICorner", Head).CornerRadius = UDim.new(0, 10)

local Close = Instance.new("TextButton")
Close.Size, Close.Position, Close.AnchorPoint = UDim2.fromOffset(40,40), UDim2.new(1,-6,0,0), Vector2.new(1,0)
Close.BackgroundTransparency, Close.Text, Close.Font, Close.TextSize = 1, "✕", Enum.Font.GothamBold, 15
Close.TextColor3 = Color3.fromRGB(200,200,210)
Close.Parent = Head

Fab.MouseButton1Click:Connect(function() Panel.Visible = not Panel.Visible end)
Close.MouseButton1Click:Connect(function() Panel.Visible = false end)

-- drag panel by header (touch + mouse)
do
    local dragging, start, origin
    Head.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, start, origin = true, i.Position, Panel.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - start
            Panel.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size, Scroll.Position = UDim2.new(1,0,1,-40), UDim2.new(0,0,0,40)
Scroll.BackgroundTransparency, Scroll.BorderSizePixel, Scroll.ScrollBarThickness = 1, 0, 4
Scroll.CanvasSize, Scroll.AutomaticCanvasSize = UDim2.new(0,0,0,0), Enum.AutomaticSize.Y
Scroll.ScrollBarImageColor3 = ACCENT
Scroll.Parent = Panel

local Layout = Instance.new("UIListLayout")
Layout.Padding, Layout.SortOrder = UDim.new(0, 6), Enum.SortOrder.LayoutOrder
Layout.Parent = Scroll

local pad = Instance.new("UIPadding")
pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0,10), UDim.new(0,10), UDim.new(0,6), UDim.new(0,10)
pad.Parent = Scroll

local function addToggle(key, label)
    local row = Instance.new("TextButton")
    row.Size, row.BackgroundColor3, row.BorderSizePixel = UDim2.new(1,0,0,38), Color3.fromRGB(28,28,34), 0
    row.Text, row.AutoButtonColor = "", false
    row.Parent = Scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,6)

    local tick = Instance.new("Frame")
    tick.Size, tick.Position, tick.BorderSizePixel = UDim2.fromOffset(16,16), UDim2.new(0,10,0.5,-8), 0
    tick.BackgroundColor3 = Config[key] and ACCENT or Color3.fromRGB(55,55,64)
    tick.Parent = row
    Instance.new("UICorner", tick).CornerRadius = UDim.new(0,4)

    local txt = Instance.new("TextLabel")
    txt.Size, txt.Position, txt.BackgroundTransparency = UDim2.new(1,-40,1,0), UDim2.new(0,36,0,0), 1
    txt.Text, txt.Font, txt.TextSize, txt.TextColor3 = label, Enum.Font.Gotham, 13, Color3.fromRGB(215,215,225)
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.Parent = row

    row.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        tick.BackgroundColor3 = Config[key] and ACCENT or Color3.fromRGB(55,55,64)
    end)
end

local function addSlider(key, label, min, max)
    local row = Instance.new("Frame")
    row.Size, row.BackgroundColor3, row.BorderSizePixel = UDim2.new(1,0,0,52), Color3.fromRGB(28,28,34), 0
    row.Parent = Scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,6)

    local txt = Instance.new("TextLabel")
    txt.Size, txt.Position, txt.BackgroundTransparency = UDim2.new(1,-20,0,26), UDim2.new(0,10,0,0), 1
    txt.Font, txt.TextSize, txt.TextColor3, txt.TextXAlignment = Enum.Font.Gotham, 12, Color3.fromRGB(200,200,210), Enum.TextXAlignment.Left
    txt.Text = ("%s: %d"):format(label, Config[key])
    txt.Parent = row

    local track = Instance.new("Frame")
    track.Size, track.Position, track.BackgroundColor3, track.BorderSizePixel = UDim2.new(1,-20,0,6), UDim2.new(0,10,0,34), Color3.fromRGB(50,50,58), 0
    track.Parent = row
    Instance.new("UICorner", track).CornerRadius = UDim.new(1,0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale((Config[key]-min)/(max-min), 1)
    fill.BackgroundColor3, fill.BorderSizePixel = ACCENT, 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)

    local function apply(input)
        local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max - min) * rel + 0.5)
        Config[key] = v
        fill.Size = UDim2.fromScale(rel, 1)
        txt.Text = ("%s: %d"):format(label, v)
    end

    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            apply(i)
            local conn
            conn = UserInputService.InputChanged:Connect(function(m)
                if m.UserInputType == Enum.UserInputType.Touch or m.UserInputType == Enum.UserInputType.MouseMovement then apply(m) end
            end)
            UserInputService.InputEnded:Connect(function(m)
                if m.UserInputType == Enum.UserInputType.Touch or m.UserInputType == Enum.UserInputType.MouseButton1 then
                    if conn then conn:Disconnect() end
                end
            end)
        end
    end)
end

addToggle("Enabled", "ESP Enabled")
addToggle("Box", "Box")
addToggle("Name", "Name")
addToggle("Health", "Health Bar")
addToggle("Distance", "Distance")
addToggle("Tracer", "Tracer")
addToggle("Skeleton", "Skeleton")
addToggle("HeadDot", "Head Dot")
addToggle("TeamCheck", "Team Check")
addSlider("MaxDistance", "Max Distance", 50, 5000)
addSlider("TextSize", "Text Size", 10, 24)

local UnloadBtn = Instance.new("TextButton")
UnloadBtn.Size, UnloadBtn.BackgroundColor3, UnloadBtn.BorderSizePixel = UDim2.new(1,0,0,36), Color3.fromRGB(60,32,32), 0
UnloadBtn.Text, UnloadBtn.Font, UnloadBtn.TextSize, UnloadBtn.TextColor3 = "Unload ESP", Enum.Font.GothamBold, 12, Color3.fromRGB(255,180,180)
UnloadBtn.Parent = Scroll
Instance.new("UICorner", UnloadBtn).CornerRadius = UDim.new(0,6)

-- ===================== UNLOAD =====================
local function Unload()
    if Unloaded then return end
    Unloaded = true
    for _, c in ipairs(Connections) do pcall(c.Disconnect, c) end
    for p in pairs(Objects) do removePlayer(p) end
    pcall(function() Gui:Destroy() end)
    pcall(function() if EspGui then EspGui:Destroy() end end)
    getgenv().VeniceESP = nil
end
UnloadBtn.MouseButton1Click:Connect(Unload)
getgenv().VeniceESP = { Unload = Unload }
