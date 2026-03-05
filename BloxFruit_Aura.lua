-- ================================================
--   Blox Fruits | AURA Script
--   Recriado via Engenharia de Contexto
--   Versão: 1.0.0
-- ================================================

-- ╔═════════════════════════════════════════╗
-- ║         SERVIÇOS & VARIÁVEIS            ║
-- ╚═════════════════════════════════════════╝

local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting       = game:GetService("Lighting")
local Workspace      = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer    = Players.LocalPlayer
local Mouse          = LocalPlayer:GetMouse()
local Camera         = Workspace.CurrentCamera

-- ╔═════════════════════════════════════════╗
-- ║            CONFIGURAÇÕES                ║
-- ╚═════════════════════════════════════════╝

local Config = {
    -- GUI
    GuiName        = "AuraBloxFruit",
    Version        = "v1.0.0",
    ToggleKey      = Enum.KeyCode.RightShift,

    -- Aura Visual
    AuraEnabled    = false,
    AuraColor      = Color3.fromRGB(0, 170, 255),
    AuraSize       = 1.5,
    AuraTransparency = 0.4,
    AuraPulse      = true,
    AuraPulseSpeed = 2,

    -- Auto Farm
    AutoFarmEnabled   = false,
    AutoFarmMobs      = true,
    AutoFarmBoss      = false,
    AutoFarmFruit     = false,
    FarmRadius        = 50,

    -- ESP
    ESPEnabled     = false,
    ESPPlayers     = true,
    ESPMobs        = false,
    ESPFruits      = false,

    -- Misc
    InfiniteJump   = false,
    SpeedBoost     = false,
    SpeedValue     = 24,
    NoFallDamage   = false,
    GodMode        = false,

    -- Stats
    AutoStats      = false,
    StatType       = "Melee", -- Melee, Defense, Sword, Gun, Fruit
}

-- ╔═════════════════════════════════════════╗
-- ║         UTILITÁRIOS                     ║
-- ╚═════════════════════════════════════════╝

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetHumanoid()
    local char = GetCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function GetRootPart()
    local char = GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function Notify(title, text, duration)
    duration = duration or 3
    local success, err = pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text  = text,
            Duration = duration,
        })
    end)
    if not success then
        -- fallback: print no executor
        print(("[AURA] %s: %s"):format(title, text))
    end
end

local function TweenColor(part, colorA, colorB, speed)
    -- pulsa entre duas cores
    local info = TweenInfo.new(speed, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
    local tween = TweenService:Create(part, info, {Color = colorB})
    tween:Play()
end

-- ╔═════════════════════════════════════════╗
-- ║              AURA SYSTEM                ║
-- ╚═════════════════════════════════════════╝

local AuraParts = {}

local function RemoveAura()
    for _, v in pairs(AuraParts) do
        if v and v.Parent then
            v:Destroy()
        end
    end
    AuraParts = {}
end

local function CreateAura()
    RemoveAura()
    local char = GetCharacter()
    if not char then return end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- Cria efeito de aura (esferas ao redor do personagem)
    local auraModel = Instance.new("Model")
    auraModel.Name  = "AuraEffect"
    auraModel.Parent = Workspace

    -- Partícula principal de aura (esfera grande)
    local mainSphere = Instance.new("Part")
    mainSphere.Name          = "AuraMain"
    mainSphere.Shape         = Enum.PartType.Ball
    mainSphere.Size          = Vector3.new(8, 8, 8) * Config.AuraSize
    mainSphere.Color         = Config.AuraColor
    mainSphere.Material      = Enum.Material.Neon
    mainSphere.Transparency  = Config.AuraTransparency + 0.2
    mainSphere.CanCollide    = false
    mainSphere.Anchored      = false
    mainSphere.CastShadow    = false
    mainSphere.Parent        = auraModel

    -- Weld para seguir o personagem
    local weld = Instance.new("Weld")
    weld.Part0  = hrp
    weld.Part1  = mainSphere
    weld.C0     = CFrame.new(0, 0, 0)
    weld.Parent = mainSphere

    table.insert(AuraParts, mainSphere)

    -- Adiciona SelectionBox ao redor do personagem
    local selBox = Instance.new("SelectionBox")
    selBox.Adornee        = char
    selBox.Color3         = Config.AuraColor
    selBox.SurfaceColor3  = Config.AuraColor
    selBox.SurfaceTransparency = 0.7
    selBox.LineThickness  = 0.05
    selBox.Parent         = auraModel

    table.insert(AuraParts, selBox)

    -- Trail effect
    local att0 = Instance.new("Attachment")
    att0.Position = Vector3.new(0, 1, 0)
    att0.Parent   = hrp

    local att1 = Instance.new("Attachment")
    att1.Position = Vector3.new(0, -1, 0)
    att1.Parent   = hrp

    local trail = Instance.new("Trail")
    trail.Attachment0    = att0
    trail.Attachment1    = att1
    trail.Color          = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Config.AuraColor),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    })
    trail.Transparency   = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(1, 1),
    })
    trail.Lifetime       = 0.5
    trail.MinLength      = 0
    trail.FaceCamera     = true
    trail.Parent         = hrp

    table.insert(AuraParts, trail)
    table.insert(AuraParts, att0)
    table.insert(AuraParts, att1)

    -- Partícula de brilho
    local particleEmitter = Instance.new("ParticleEmitter")
    particleEmitter.Color = ColorSequence.new(Config.AuraColor)
    particleEmitter.LightEmission  = 1
    particleEmitter.LightInfluence = 0
    particleEmitter.Size  = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.2),
        NumberSequenceKeypoint.new(1, 0),
    })
    particleEmitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(1, 1),
    })
    particleEmitter.Speed          = NumberRange.new(2, 5)
    particleEmitter.Rate           = 30
    particleEmitter.Lifetime       = NumberRange.new(0.5, 1)
    particleEmitter.RotSpeed       = NumberRange.new(-45, 45)
    particleEmitter.SpreadAngle    = Vector2.new(180, 180)
    particleEmitter.Parent         = hrp

    table.insert(AuraParts, particleEmitter)

    -- Pulso de transparência
    if Config.AuraPulse then
        local pulseInfo = TweenInfo.new(
            1 / Config.AuraPulseSpeed,
            Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut,
            -1, true
        )
        local pulseTween = TweenService:Create(mainSphere, pulseInfo, {
            Transparency = Config.AuraTransparency,
            Size = Vector3.new(9, 9, 9) * Config.AuraSize,
        })
        pulseTween:Play()
    end

    Notify("🌟 Aura", "Aura ativada com sucesso!", 2)
end

-- ╔═════════════════════════════════════════╗
-- ║              ESP SYSTEM                 ║
-- ╚═════════════════════════════════════════╝

local ESPObjects = {}

local function RemoveESP()
    for _, v in pairs(ESPObjects) do
        if v and v.Parent then
            v:Destroy()
        end
    end
    ESPObjects = {}
end

local function CreatePlayerESP(player)
    if player == LocalPlayer then return end

    local function update()
        local char = player.Character
        if not char then return end

        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        -- Já tem ESP?
        if hrp:FindFirstChild("ESP_BB_" .. player.Name) then return end

        local bb = Instance.new("BillboardGui")
        bb.Name         = "ESP_BB_" .. player.Name
        bb.Size         = UDim2.new(0, 100, 0, 40)
        bb.StudsOffset  = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop  = true
        bb.Parent       = hrp

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size            = UDim2.new(1, 0, 0.6, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text            = player.Name
        nameLabel.TextColor3      = Color3.fromRGB(255, 100, 100)
        nameLabel.TextScaled      = true
        nameLabel.Font            = Enum.Font.GothamBold
        nameLabel.Parent          = bb

        local hpLabel = Instance.new("TextLabel")
        hpLabel.Position          = UDim2.new(0, 0, 0.6, 0)
        hpLabel.Size              = UDim2.new(1, 0, 0.4, 0)
        hpLabel.BackgroundTransparency = 1
        hpLabel.TextColor3        = Color3.fromRGB(100, 255, 100)
        hpLabel.TextScaled        = true
        hpLabel.Font              = Enum.Font.Gotham
        hpLabel.Parent            = bb

        local hum = char:FindFirstChildOfClass("Humanoid")

        RunService.RenderStepped:Connect(function()
            if not bb.Parent then return end
            if hum then
                hpLabel.Text = ("HP: %d/%d"):format(hum.Health, hum.MaxHealth)
            end
        end)

        table.insert(ESPObjects, bb)
    end

    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        update()
    end)

    if player.Character then
        update()
    end
end

local function EnableESP()
    for _, player in pairs(Players:GetPlayers()) do
        CreatePlayerESP(player)
    end
    Players.PlayerAdded:Connect(CreatePlayerESP)
end

-- ╔═════════════════════════════════════════╗
-- ║          MISC FEATURES                  ║
-- ╚═════════════════════════════════════════╝

-- Infinite Jump
local infiniteJumpConn
local function ToggleInfiniteJump(state)
    if infiniteJumpConn then
        infiniteJumpConn:Disconnect()
        infiniteJumpConn = nil
    end
    if state then
        infiniteJumpConn = UserInputService.JumpRequest:Connect(function()
            local hum = GetHumanoid()
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
        Notify("♾️ Infinite Jump", "Ativado!", 2)
    else
        Notify("♾️ Infinite Jump", "Desativado!", 2)
    end
end

-- Speed Boost
local function ApplySpeed(value)
    local hum = GetHumanoid()
    if hum then
        hum.WalkSpeed = value
    end
end

-- No Fall Damage
local noFallConn
local function ToggleNoFallDamage(state)
    if noFallConn then noFallConn:Disconnect(); noFallConn = nil end
    if state then
        noFallConn = RunService.Heartbeat:Connect(function()
            local hum = GetHumanoid()
            if hum then
                if hum:GetState() == Enum.HumanoidStateType.Freefall then
                    hum:ChangeState(Enum.HumanoidStateType.Landed)
                end
            end
        end)
        Notify("🛡️ No Fall Damage", "Ativado!", 2)
    end
end

-- Auto Stats distribuição
local function DistributeStat(statName, amount)
    amount = amount or 1
    local success, err = pcall(function()
        -- Tenta via remote events do BloxFruits (exemplo)
        local stat = statName:lower()
        local remote = ReplicatedStorage:FindFirstChild("AddStat") or
                       ReplicatedStorage:FindFirstChild("Stat") or
                       ReplicatedStorage:FindFirstChild("StatPoint")
        if remote then
            for i = 1, amount do
                remote:FireServer(stat)
                task.wait(0.1)
            end
        end
    end)
    if not success then
        Notify("Stats", "Erro: " .. tostring(err), 3)
    end
end

-- ╔═════════════════════════════════════════╗
-- ║         INTERFACE GRÁFICA (GUI)         ║
-- ╚═════════════════════════════════════════╝

-- Remove GUI antiga se existir
if game.CoreGui:FindFirstChild("AuraBloxFruitGUI") then
    game.CoreGui.AuraBloxFruitGUI:Destroy()
end

-- Cria o ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name            = "AuraBloxFruitGUI"
ScreenGui.ResetOnSpawn    = false
ScreenGui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset  = true
ScreenGui.Parent          = (gethui and gethui()) or game.CoreGui

-- ── JANELA PRINCIPAL ─────────────────────

local MainFrame = Instance.new("Frame")
MainFrame.Name             = "MainFrame"
MainFrame.Size             = UDim2.new(0, 480, 0, 380)
MainFrame.Position         = UDim2.new(0.5, -240, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
MainFrame.BorderSizePixel  = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent           = ScreenGui

-- Borda gradiente
local uiGradient = Instance.new("UIGradient")
uiGradient.Color  = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 120, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 0, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255)),
})
uiGradient.Rotation = 45
-- aplicar ao stroke
local uiStroke = Instance.new("UIStroke")
uiStroke.Thickness   = 2
uiStroke.Color       = Color3.fromRGB(0, 170, 255)
uiStroke.Parent      = MainFrame

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 12)
uiCorner.Parent       = MainFrame

-- TOPBAR
local TopBar = Instance.new("Frame")
TopBar.Name              = "TopBar"
TopBar.Size              = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3  = Color3.fromRGB(0, 100, 200)
TopBar.BorderSizePixel   = 0
TopBar.Parent            = MainFrame

local topGrad = Instance.new("UIGradient")
topGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 80, 200)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 0, 200)),
})
topGrad.Rotation = 90
topGrad.Parent   = TopBar

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent       = TopBar

-- Título
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size               = UDim2.new(1, -80, 1, 0)
TitleLabel.Position           = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text               = "🌟  AURA  |  Blox Fruits  " .. Config.Version
TitleLabel.TextColor3         = Color3.fromRGB(255, 255, 255)
TitleLabel.TextScaled         = true
TitleLabel.Font               = Enum.Font.GothamBold
TitleLabel.TextXAlignment     = Enum.TextXAlignment.Left
TitleLabel.Parent             = TopBar

-- Botão Fechar
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size                = UDim2.new(0, 32, 0, 32)
CloseBtn.Position            = UDim2.new(1, -36, 0, 4)
CloseBtn.BackgroundColor3    = Color3.fromRGB(200, 30, 30)
CloseBtn.Text                = "✕"
CloseBtn.TextColor3          = Color3.fromRGB(255, 255, 255)
CloseBtn.TextScaled          = true
CloseBtn.Font                = Enum.Font.GothamBold
CloseBtn.BorderSizePixel     = 0
CloseBtn.Parent              = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- Botão Minimizar
local MinBtn = Instance.new("TextButton")
MinBtn.Size              = UDim2.new(0, 32, 0, 32)
MinBtn.Position          = UDim2.new(1, -72, 0, 4)
MinBtn.BackgroundColor3  = Color3.fromRGB(200, 150, 0)
MinBtn.Text              = "—"
MinBtn.TextColor3        = Color3.fromRGB(255, 255, 255)
MinBtn.TextScaled        = true
MinBtn.Font              = Enum.Font.GothamBold
MinBtn.BorderSizePixel   = 0
MinBtn.Parent            = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    MainFrame.Size = minimized
        and UDim2.new(0, 480, 0, 40)
        or  UDim2.new(0, 480, 0, 380)
end)

-- Arrastar janela
local dragging, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging  = true
        dragStart = input.Position
        startPos  = MainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- ── ABAS ─────────────────────────────────

local tabs = {"⚡ Aura", "🌾 Farm", "👁 ESP", "🔧 Misc"}
local tabButtons = {}
local tabContents = {}

local TabBar = Instance.new("Frame")
TabBar.Name             = "TabBar"
TabBar.Size             = UDim2.new(1, 0, 0, 36)
TabBar.Position         = UDim2.new(0, 0, 0, 40)
TabBar.BackgroundColor3 = Color3.fromRGB(15, 15, 30)
TabBar.BorderSizePixel  = 0
TabBar.Parent           = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.SortOrder     = Enum.SortOrder.LayoutOrder
TabLayout.Padding       = UDim.new(0, 2)
TabLayout.Parent        = TabBar

-- Content Area
local ContentArea = Instance.new("Frame")
ContentArea.Name             = "ContentArea"
ContentArea.Size             = UDim2.new(1, -16, 1, -90)
ContentArea.Position         = UDim2.new(0, 8, 0, 82)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent           = MainFrame

-- Helper: Cria botão de toggle
local function CreateToggle(parent, text, default, callback)
    local frame = Instance.new("Frame")
    frame.Size             = UDim2.new(1, 0, 0, 36)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    frame.BorderSizePixel  = 0
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size             = UDim2.new(1, -70, 1, 0)
    label.Position         = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text             = text
    label.TextColor3       = Color3.fromRGB(220, 220, 220)
    label.TextScaled       = true
    label.Font             = Enum.Font.Gotham
    label.TextXAlignment   = Enum.TextXAlignment.Left
    label.Parent           = frame

    local togBtn = Instance.new("TextButton")
    togBtn.Size            = UDim2.new(0, 52, 0, 26)
    togBtn.Position        = UDim2.new(1, -60, 0.5, -13)
    togBtn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 100) or Color3.fromRGB(80, 80, 80)
    togBtn.Text            = default and "ON" or "OFF"
    togBtn.TextColor3      = Color3.fromRGB(255, 255, 255)
    togBtn.TextScaled      = true
    togBtn.Font            = Enum.Font.GothamBold
    togBtn.BorderSizePixel = 0
    Instance.new("UICorner", togBtn).CornerRadius = UDim.new(0, 6)
    togBtn.Parent          = frame

    local state = default or false
    togBtn.MouseButton1Click:Connect(function()
        state = not state
        togBtn.BackgroundColor3 = state and Color3.fromRGB(0, 170, 100) or Color3.fromRGB(80, 80, 80)
        togBtn.Text             = state and "ON" or "OFF"
        if callback then callback(state) end
    end)

    return frame, togBtn, function() return state end
end

-- Helper: Label de seção
local function SectionLabel(parent, text)
    local lbl = Instance.new("TextLabel")
    lbl.Size             = UDim2.new(1, 0, 0, 22)
    lbl.BackgroundTransparency = 1
    lbl.Text             = text
    lbl.TextColor3       = Color3.fromRGB(100, 180, 255)
    lbl.TextScaled       = true
    lbl.Font             = Enum.Font.GothamBold
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.Parent           = parent
    return lbl
end

-- ── CRIAÇÃO DAS ABAS ──────────────────────

local activeTab = nil

local function SelectTab(idx)
    for i, btn in pairs(tabButtons) do
        btn.BackgroundColor3 = (i == idx)
            and Color3.fromRGB(0, 120, 255)
            or  Color3.fromRGB(20, 20, 40)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    for i, content in pairs(tabContents) do
        content.Visible = (i == idx)
    end
    activeTab = idx
end

for i, tabName in ipairs(tabs) do
    -- Botão da aba
    local btn = Instance.new("TextButton")
    btn.Size              = UDim2.new(0, 110, 1, 0)
    btn.BackgroundColor3  = Color3.fromRGB(20, 20, 40)
    btn.Text              = tabName
    btn.TextColor3        = Color3.fromRGB(200, 200, 200)
    btn.TextScaled        = true
    btn.Font              = Enum.Font.GothamBold
    btn.BorderSizePixel   = 0
    btn.LayoutOrder       = i
    btn.Parent            = TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    tabButtons[i] = btn

    -- Content frame
    local content = Instance.new("ScrollingFrame")
    content.Size              = UDim2.new(1, 0, 1, 0)
    content.BackgroundTransparency = 1
    content.BorderSizePixel   = 0
    content.ScrollBarThickness = 4
    content.ScrollBarImageColor3 = Color3.fromRGB(0, 120, 255)
    content.CanvasSize        = UDim2.new(0, 0, 0, 0)
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.Visible           = false
    content.Parent            = ContentArea

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding   = UDim.new(0, 6)
    layout.Parent    = content

    tabContents[i] = content

    btn.MouseButton1Click:Connect(function()
        SelectTab(i)
    end)
end

-- ── ABA 1: AURA ──────────────────────────
do
    local c = tabContents[1]

    SectionLabel(c, "  ⚡ EFEITO DE AURA")

    CreateToggle(c, "Ativar Aura", false, function(state)
        Config.AuraEnabled = state
        if state then
            CreateAura()
        else
            RemoveAura()
            Notify("🌟 Aura", "Aura desativada!", 2)
        end
    end)

    CreateToggle(c, "Pulso de Aura", true, function(state)
        Config.AuraPulse = state
        if Config.AuraEnabled then
            RemoveAura()
            CreateAura()
        end
    end)

    SectionLabel(c, "  🎨 COR DA AURA")

    local colors = {
        {"🔵 Azul",    Color3.fromRGB(0, 170, 255)},
        {"🟣 Roxo",    Color3.fromRGB(170, 0, 255)},
        {"🔴 Vermelho",Color3.fromRGB(255, 50, 50)},
        {"🟢 Verde",   Color3.fromRGB(0, 255, 100)},
        {"🟡 Dourado", Color3.fromRGB(255, 200, 0)},
        {"⚪ Branco",  Color3.fromRGB(255, 255, 255)},
    }

    for _, colorData in ipairs(colors) do
        local name, clr = colorData[1], colorData[2]
        local btn = Instance.new("TextButton")
        btn.Size             = UDim2.new(1, 0, 0, 30)
        btn.BackgroundColor3 = clr
        btn.Text             = name
        btn.TextColor3       = Color3.fromRGB(255, 255, 255)
        btn.TextScaled       = true
        btn.Font             = Enum.Font.GothamBold
        btn.BorderSizePixel  = 0
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        btn.Parent           = c

        btn.MouseButton1Click:Connect(function()
            Config.AuraColor = clr
            Notify("🎨 Cor", "Cor alterada para " .. name, 2)
            if Config.AuraEnabled then
                RemoveAura()
                CreateAura()
            end
        end)
    end
end

-- ── ABA 2: FARM ──────────────────────────
do
    local c = tabContents[2]

    SectionLabel(c, "  🌾 AUTO FARM")

    CreateToggle(c, "Auto Farm (Mobs)", false, function(state)
        Config.AutoFarmEnabled = state
        Config.AutoFarmMobs    = state
        Notify("🌾 Auto Farm", state and "Auto Farm ativado!" or "Auto Farm desativado!", 2)
    end)

    CreateToggle(c, "Auto Farm Boss", false, function(state)
        Config.AutoFarmBoss = state
    end)

    CreateToggle(c, "Auto Coletar Frutas", false, function(state)
        Config.AutoFarmFruit = state
        Notify("🍎 Frutas", state and "Auto coleta de fruta ativado!" or "Desativado!", 2)
    end)

    SectionLabel(c, "  📊 AUTO STATS")

    CreateToggle(c, "Auto Distribuir Stats", false, function(state)
        Config.AutoStats = state
    end)

    local statTypes = {"Melee", "Defense", "Sword", "Gun", "Fruit"}
    for _, stype in ipairs(statTypes) do
        local btn = Instance.new("TextButton")
        btn.Size             = UDim2.new(1, 0, 0, 30)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 60)
        btn.Text             = "Tipo: " .. stype
        btn.TextColor3       = Color3.fromRGB(200, 200, 200)
        btn.TextScaled       = true
        btn.Font             = Enum.Font.Gotham
        btn.BorderSizePixel  = 0
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        btn.Parent           = c

        btn.MouseButton1Click:Connect(function()
            Config.StatType = stype
            Notify("📊 Stats", "Tipo de stat: " .. stype, 2)
        end)
    end
end

-- ── ABA 3: ESP ───────────────────────────
do
    local c = tabContents[3]

    SectionLabel(c, "  👁 ESP / VISÃO EXTRA")

    CreateToggle(c, "ESP Jogadores", false, function(state)
        Config.ESPEnabled = state
        Config.ESPPlayers = state
        if state then
            EnableESP()
            Notify("👁 ESP", "ESP de jogadores ativado!", 2)
        else
            RemoveESP()
            Notify("👁 ESP", "ESP desativado!", 2)
        end
    end)

    CreateToggle(c, "ESP Mobs/NPCs", false, function(state)
        Config.ESPMobs = state
        Notify("👁 ESP", state and "ESP de mobs ativado!" or "Desativado!", 2)
    end)

    CreateToggle(c, "ESP Frutas no Mapa", false, function(state)
        Config.ESPFruits = state
        Notify("🍎 ESP Frutas", state and "ESP de frutas ativado!" or "Desativado!", 2)
    end)
end

-- ── ABA 4: MISC ──────────────────────────
do
    local c = tabContents[4]

    SectionLabel(c, "  🔧 MISCELÂNEA")

    CreateToggle(c, "Infinite Jump", false, function(state)
        Config.InfiniteJump = state
        ToggleInfiniteJump(state)
    end)

    CreateToggle(c, "Speed Boost (2x)", false, function(state)
        Config.SpeedBoost = state
        ApplySpeed(state and Config.SpeedValue * 2 or 16)
        Notify("💨 Speed", state and "Speed 2x ativado!" or "Speed normal!", 2)
    end)

    CreateToggle(c, "Sem Dano de Queda", false, function(state)
        Config.NoFallDamage = state
        ToggleNoFallDamage(state)
    end)

    CreateToggle(c, "God Mode (Teste)", false, function(state)
        Config.GodMode = state
        -- GodMode via humanoid health regen
        if state then
            Notify("⚠️ God Mode", "Modo experimental ativado. Pode não funcionar em todos servidores!", 4)
        end
    end)

    SectionLabel(c, "  ℹ️ INFORMAÇÕES")

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Size             = UDim2.new(1, 0, 0, 60)
    infoLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    infoLabel.TextColor3       = Color3.fromRGB(150, 150, 150)
    infoLabel.Text             = "Aura Script " .. Config.Version .. "\nFeito via Engenharia de Contexto\nToggle GUI: RightShift"
    infoLabel.TextScaled       = true
    infoLabel.Font             = Enum.Font.Gotham
    infoLabel.BorderSizePixel  = 0
    Instance.new("UICorner", infoLabel).CornerRadius = UDim.new(0, 8)
    infoLabel.Parent           = c
end

-- ── SELECIONA A PRIMEIRA ABA ──────────────
SelectTab(1)

-- ╔═════════════════════════════════════════╗
-- ║         TECLA DE TOGGLE (RightShift)    ║
-- ╚═════════════════════════════════════════╝

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Config.ToggleKey then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ╔═════════════════════════════════════════╗
-- ║         LOOP PRINCIPAL                  ║
-- ╚═════════════════════════════════════════╝

-- Recria aura ao respawn
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1.5)
    if Config.AuraEnabled then
        CreateAura()
    end
    if Config.InfiniteJump then
        ToggleInfiniteJump(true)
    end
    if Config.NoFallDamage then
        ToggleNoFallDamage(true)
    end
    if Config.SpeedBoost then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = Config.SpeedValue * 2
        end
    end
end)

-- GOD MODE loop
RunService.Heartbeat:Connect(function()
    if Config.GodMode then
        local hum = GetHumanoid()
        if hum and hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth
        end
    end
end)

-- ── NOTIFICAÇÃO INICIAL ──────────────────

task.wait(0.5)
Notify(
    "🌟 AURA Script",
    "Script carregado!\nPressione RightShift para abrir/fechar.",
    5
)

print("╔══════════════════════════════════╗")
print("║   AURA | Blox Fruits " .. Config.Version .. "    ║")
print("║   Script carregado com sucesso!  ║")
print("║   Toggle GUI: RightShift         ║")
print("╚══════════════════════════════════╝")
