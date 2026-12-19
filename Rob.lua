-- ========== ЧАСТЬ 1: КОНФИГ + МЕНЮ ==========
shared.Lokeii = shared.Lokeii or {}

local CONFIG = {
    AutoSlap = true,
    SlapRate = 0.08,
    AntiKnockback = true,
    AntiRagdoll = true,
    FallSaveEnabled = true,
    AutoMeteor = true,
    MeteorTpOffset = 3,
    FallTimeThreshold = 0.35,
    MinSafeY = -30,
}
shared.Lokeii.CONFIG = CONFIG

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LokeiiTEB_Menu"
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
shared.Lokeii.ScreenGui = ScreenGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 420)
MainFrame.Position = UDim2.new(0, 20, 0, 20)
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Title.Text = "  Lokeii — TEB Control"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, 0, 1, -35)
Scroll.Position = UDim2.new(0, 0, 0, 35)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 6
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 4)
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Parent = Scroll

local function addToggle(name, getter, setter)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    btn.BorderSizePixel = 0
    btn.Text = string.format("  %s: %s", name, getter() and "ВКЛ" or "ВЫКЛ")
    btn.TextColor3 = getter() and Color3.fromRGB(150, 255, 150) or Color3.fromRGB(255, 150, 150)
    btn.Font = Enum.Font.Gotham
    btn.TextScaled = true
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = Scroll
    btn.MouseButton1Click:Connect(function()
        setter(not getter())
        btn.Text = string.format("  %s: %s", name, getter() and "ВКЛ" or "ВЫКЛ")
        btn.TextColor3 = getter() and Color3.fromRGB(150, 255, 150) or Color3.fromRGB(255, 150, 150)
    end)
    return btn
end

addToggle("Авто-слап", function() return CONFIG.AutoSlap end, function(v) CONFIG.AutoSlap = v end)
addToggle("Анти-нокбэк", function() return CONFIG.AntiKnockback end, function(v) CONFIG.AntiKnockback = v end)
addToggle("Анти-рагдолл", function() return CONFIG.AntiRagdoll end, function(v) CONFIG.AntiRagdoll = v end)
addToggle("ТП-страховка", function() return CONFIG.FallSaveEnabled end, function(v) CONFIG.FallSaveEnabled = v end)
addToggle("Авто-метеор", function() return CONFIG.AutoMeteor end, function(v) CONFIG.AutoMeteor = v end)

local HpLabel = Instance.new("TextLabel")
HpLabel.Size = UDim2.new(0, 320, 0, 26)
HpLabel.Position = UDim2.new(0, 20, 0, 450)
HpLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
HpLabel.BackgroundTransparency = 0.1
HpLabel.Text = "HP: 100"
HpLabel.TextColor3 = Color3.fromRGB(255, 150, 150)
HpLabel.Font = Enum.Font.Gotham
HpLabel.TextScaled = true
HpLabel.Parent = ScreenGui

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(0, 320, 0, 26)
StatusLabel.Position = UDim2.new(0, 20, 0, 480)
StatusLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
StatusLabel.BackgroundTransparency = 0.1
StatusLabel.Text = "Статус: активен"
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextScaled = true
StatusLabel.Parent = ScreenGui

shared.Lokeii.HpLabel = HpLabel
shared.Lokeii.StatusLabel = StatusLabel

print("[Lokeii] Часть 1 загружена: конфиг + меню")
-- ========== ЧАСТЬ 2: УТИЛИТЫ ==========
shared.Lokeii = shared.Lokeii or {}

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local U = {}
U.LocalPlayer = LocalPlayer
U.Workspace = Workspace

function U.getChar()
    return LocalPlayer.Character
end

function U.getHum()
    local char = U.getChar()
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function U.getHRP()
    local char = U.getChar()
    return char and char:FindFirstChild("HumanoidRootPart") or nil
end

function U.findBoss()
    return Workspace:FindFirstChild("bobBoss")
end

function U.hasGround(hrp)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {U.getChar()}
    return Workspace:Raycast(hrp.Position, Vector3.new(0, -8, 0), params) ~= nil
end

-- Состояние
U.state = {
    safePosition = nil,
    lastGroundedTime = 0,
    bodyVel = nil,
    lastSlap = 0,
    fallSaveCooldown = 0,
    meteorCooldown = 0,
}

shared.Lokeii.U = U
print("[Lokeii] Часть 2 загружена: утилиты")
-- ========== ЧАСТЬ 3: БОЕВЫЕ ФУНКЦИИ ==========
shared.Lokeii = shared.Lokeii or {}

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CONFIG = shared.Lokeii.CONFIG
local U = shared.Lokeii.U
local state = U.state
local StatusLabel = shared.Lokeii.StatusLabel

local F = {}

function F.antiKnockback()
    if not CONFIG.AntiKnockback then return end
    local hrp = U.getHRP()
    if not hrp then return end
    if not state.bodyVel or state.bodyVel.Parent ~= hrp then
        if state.bodyVel then state.bodyVel:Destroy() end
        state.bodyVel = Instance.new("BodyVelocity")
        state.bodyVel.Name = "LokeiiAntiKB"
        state.bodyVel.MaxForce = Vector3.new(1e7, 1e7, 1e7)
        state.bodyVel.Velocity = Vector3.zero
        state.bodyVel.Parent = hrp
    end
    state.bodyVel.Velocity = Vector3.zero
end

function F.removeExternalForces()
    if not CONFIG.AntiKnockback then return end
    local char = U.getChar()
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if (v:IsA("BodyVelocity") or v:IsA("LinearVelocity") or v:IsA("VectorForce"))
            and v.Name ~= "LokeiiAntiKB" then
            v:Destroy()
        end
    end
end

function F.antiRagdoll()
    if not CONFIG.AntiRagdoll then return end
    local hum = U.getHum()
    if hum and hum:GetState() == Enum.HumanoidStateType.Ragdoll then
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

function F.autoSlap()
    if not CONFIG.AutoSlap then return end
    local now = tick()
    if now - state.lastSlap < CONFIG.SlapRate then return end
    state.lastSlap = now
    local boss = U.findBoss()
    if not boss then return end
    local ev = boss:FindFirstChild("DamageEvent")
    if ev and ev:IsA("RemoteEvent") then
        ev:FireServer()
    end
end

function F.findStuckMeteors()
    local found = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("meteor") then
            local isStuck = obj.Velocity.Magnitude < 2
            local isBlue = false
            local hl = obj:FindFirstChildOfClass("Highlight")
            if hl and hl.FillColor.B > 0.7 and hl.FillColor.R < 0.5 then
                isBlue = true
            end
            if isStuck or isBlue then
                table.insert(found, obj)
            end
        end
    end
    return found
end

function F.handleAutoMeteor()
    if not CONFIG.AutoMeteor then return end
    local now = tick()
    if now - state.meteorCooldown < 1.2 then return end

    local hrp = U.getHRP()
    if not hrp then return end
    local boss = U.findBoss()
    if not boss then return end
    local bossPart = boss:FindFirstChild("HumanoidRootPart") or boss:FindFirstChildWhichIsA("BasePart")
    if not bossPart then return end

    local meteors = F.findStuckMeteors()
    if #meteors == 0 then return end

    local nearest, minDist = nil, math.huge
    for _, m in ipairs(meteors) do
        local d = (hrp.Position - m.Position).Magnitude
        if d < minDist then
            minDist = d
            nearest = m
        end
    end
    if not nearest then return end

    local dirBossToMeteor = (nearest.Position - bossPart.Position).Unit
    local targetPos = nearest.Position - dirBossToMeteor * CONFIG.MeteorTpOffset

    hrp.CFrame = CFrame.new(targetPos, bossPart.Position)

    local char = U.getChar()
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end

    state.meteorCooldown = now
    StatusLabel.Text = "Статус: метеор → BOB"
end

function F.fallSave()
    if not CONFIG.FallSaveEnabled then return end
    local hrp = U.getHRP()
    if not hrp then return end
    local now = tick()
    if now - state.fallSaveCooldown < 0.1 then return end

    if U.hasGround(hrp) then
        state.lastGroundedTime = now
        state.safePosition = hrp.CFrame
        return
    end

    local airTime = now - state.lastGroundedTime
    if (airTime > CONFIG.FallTimeThreshold or hrp.Position.Y < CONFIG.MinSafeY)
        and state.safePosition then
        hrp.CFrame = state.safePosition
        state.fallSaveCooldown = now
        StatusLabel.Text = "Статус: ТП-страховка"
        state.lastGroundedTime = now
    end
end

shared.Lokeii.F = F
print("[Lokeii] Часть 3 загружена: боевые функции")
-- ========== ЧАСТЬ 4: ОСНОВНОЙ ЦИКЛ ==========
shared.Lokeii = shared.Lokeii or {}

local RunService = game:GetService("RunService")

local U = shared.Lokeii.U
local F = shared.Lokeii.F
local HpLabel = shared.Lokeii.HpLabel

-- Защита от повторного запуска цикла
if shared.Lokeii.loopConn then
    shared.Lokeii.loopConn:Disconnect()
end

shared.Lokeii.loopConn = RunService.Heartbeat:Connect(function()
    local hum = U.getHum()
    if hum then
        HpLabel.Text = string.format("HP: %d", math.floor(hum.Health))
    end

    F.antiKnockback()
    F.removeExternalForces()
    F.antiRagdoll()
    F.autoSlap()
    F.handleAutoMeteor()
    F.fallSave()
end)

print("[Lokeii] Часть 4 загружена: цикл запущен. TEB Control активен.")
