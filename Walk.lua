--==============================================================
-- WALK.SCRIPT — TSB + Legends Battlegrounds Visual Hub
-- Delta Executor | UI-only + real action triggers
--==============================================================

--=============== SERVICES =====================================
local Players           = game:GetService("Players")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local CoreGui           = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser       = game:GetService("VirtualUser")

local LocalPlayer   = Players.LocalPlayer
local Character     = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local RootPart      = Character:WaitForChild("HumanoidRootPart")
local Humanoid      = Character:WaitForChild("Humanoid")

--=============== ANTI-CHEAT SAFE CALL ========================
local function safeFire(remoteName, ...)
    pcall(function()
        for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
            if obj:IsA("RemoteEvent") and obj.Name:lower():find(remoteName:lower()) then
                obj:FireServer(...)
            end
        end
    end)
end

--=============== CLEAN OLD UI =================================
pcall(function()
    if CoreGui:FindFirstChild("WALK_HUB") then CoreGui.WALK_HUB:Destroy() end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WALK_HUB"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

--=============== COLOR PALETTE ================================
local C = {
    bg      = Color3.fromRGB(18, 18, 22),
    panel   = Color3.fromRGB(28, 28, 34),
    accent  = Color3.fromRGB(120, 90, 255),
    accent2 = Color3.fromRGB(90, 200, 255),
    text    = Color3.fromRGB(240, 240, 245),
    sub     = Color3.fromRGB(160, 160, 175),
    ok      = Color3.fromRGB(80, 220, 120),
    danger  = Color3.fromRGB(255, 90, 90),
}

--=============== UTILS ========================================
local function corner(p, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 10); c.Parent = p
end
local function stroke(p, col, t)
    local s = Instance.new("UIStroke"); s.Color = col or C.accent; s.Thickness = t or 1; s.Parent = p
    return s
end

--==============================================================
-- 1. SPLASH "WALK" + KEY SYSTEM
--==============================================================
local Splash = Instance.new("Frame")
Splash.Parent = ScreenGui
Splash.Size = UDim2.new(1,0,1,0)
Splash.BackgroundColor3 = Color3.fromRGB(0,0,0)
Splash.BackgroundTransparency = 0
Splash.ZIndex = 50

local WalkLbl = Instance.new("TextLabel")
WalkLbl.Parent = Splash
WalkLbl.AnchorPoint = Vector2.new(0.5,0.5)
WalkLbl.Position = UDim2.new(0.5,0,0.5,0)
WalkLbl.Size = UDim2.new(0,600,0,180)
WalkLbl.BackgroundTransparency = 1
WalkLbl.Text = "WALK"
WalkLbl.Font = Enum.Font.GothamBlack
WalkLbl.TextSize = 120
WalkLbl.TextColor3 = C.text
WalkLbl.TextTransparency = 1
WalkLbl.ZIndex = 51
stroke(WalkLbl, C.accent, 2)

TweenService:Create(WalkLbl, TweenInfo.new(0.8, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    TextTransparency = 0
}):Play()

task.wait(1.6)

TweenService:Create(WalkLbl, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
TweenService:Create(Splash, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
task.wait(0.55)
Splash:Destroy()

--=============== KEY WINDOW ===================================
local KeyFrame = Instance.new("Frame")
KeyFrame.Parent = ScreenGui
KeyFrame.AnchorPoint = Vector2.new(0.5,0.5)
KeyFrame.Position = UDim2.new(0.5,0,0.5,0)
KeyFrame.Size = UDim2.new(0,420,0,240)
KeyFrame.BackgroundColor3 = C.panel
KeyFrame.BackgroundTransparency = 0.05
KeyFrame.ZIndex = 40
corner(KeyFrame, 14)
stroke(KeyFrame, C.accent, 2)

local KeyTitle = Instance.new("TextLabel")
KeyTitle.Parent = KeyFrame
KeyTitle.Size = UDim2.new(1,0,0,50)
KeyTitle.Position = UDim2.new(0,0,0,10)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text = "🔑 WALK KEY SYSTEM"
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.TextSize = 22
KeyTitle.TextColor3 = C.text

local KeyBox = Instance.new("TextBox")
KeyBox.Parent = KeyFrame
KeyBox.Position = UDim2.new(0.08,0,0.35,0)
KeyBox.Size = UDim2.new(0.84,0,0,48)
KeyBox.BackgroundColor3 = C.bg
KeyBox.Text = ""
KeyBox.PlaceholderText = "Açarı daxil et..."
KeyBox.PlaceholderColor3 = C.sub
KeyBox.TextColor3 = C.text
KeyBox.Font = Enum.Font.Gotham
KeyBox.TextSize = 18
KeyBox.ClearTextOnFocus = false
corner(KeyBox, 8)
stroke(KeyBox, C.accent, 1)

local KeyBtn = Instance.new("TextButton")
KeyBtn.Parent = KeyFrame
KeyBtn.Position = UDim2.new(0.08,0,0.68,0)
KeyBtn.Size = UDim2.new(0.84,0,0,46)
KeyBtn.BackgroundColor3 = C.accent
KeyBtn.Text = "TƏSDİQLƏ"
KeyBtn.Font = Enum.Font.GothamBold
KeyBtn.TextSize = 18
KeyBtn.TextColor3 = Color3.new(1,1,1)
corner(KeyBtn, 8)

local KeyStatus = Instance.new("TextLabel")
KeyStatus.Parent = KeyFrame
KeyStatus.Position = UDim2.new(0.08,0,0.90,0)
KeyStatus.Size = UDim2.new(0.84,0,0,20)
KeyStatus.BackgroundTransparency = 1
KeyStatus.Text = ""
KeyStatus.TextSize = 14
KeyStatus.Font = Enum.Font.Gotham
KeyStatus.TextColor3 = C.danger

--=============== MAIN HUB (hidden until key correct) ==========
local Hub = Instance.new("Frame")
Hub.Parent = ScreenGui
Hub.AnchorPoint = Vector2.new(0.5,0.5)
Hub.Position = UDim2.new(0.5,0,0.5,0)
Hub.Size = UDim2.new(0,700,0,480)
Hub.BackgroundColor3 = C.bg
Hub.BackgroundTransparency = 0.05
Hub.Visible = false
Hub.ZIndex = 10
corner(Hub, 14)
stroke(Hub, C.accent, 2)

local HubHeader = Instance.new("Frame")
HubHeader.Parent = Hub
HubHeader.Size = UDim2.new(1,0,0,44)
HubHeader.BackgroundColor3 = C.panel
HubHeader.BorderSizePixel = 0
corner(HubHeader, 14)

local HubTitle = Instance.new("TextLabel")
HubTitle.Parent = HubHeader
HubTitle.Position = UDim2.new(0,16,0,0)
HubTitle.Size = UDim2.new(0.5,0,1,0)
HubTitle.BackgroundTransparency = 1
HubTitle.Text = "WALK.SCRIPT — HUB"
HubTitle.Font = Enum.Font.GothamBold
HubTitle.TextSize = 18
HubTitle.TextColor3 = C.text
HubTitle.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = HubHeader
CloseBtn.AnchorPoint = Vector2.new(1,0.5)
CloseBtn.Position = UDim2.new(1,-10,0.5,0)
CloseBtn.Size = UDim2.new(0,30,0,30)
CloseBtn.BackgroundColor3 = C.danger
CloseBtn.Text = "✕"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.TextColor3 = Color3.new(1,1,1)
corner(CloseBtn, 6)

local MinBtn = Instance.new("TextButton")
MinBtn.Parent = HubHeader
MinBtn.AnchorPoint = Vector2.new(1,0.5)
MinBtn.Position = UDim2.new(1,-48,0.5,0)
MinBtn.Size = UDim2.new(0,30,0,30)
MinBtn.BackgroundColor3 = C.accent2
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = Color3.new(1,1,1)
corner(MinBtn, 6)

--=============== DRAG =========================================
local dragging, dragInput, dragStart, startPos
HubHeader.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Hub.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
HubHeader.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Hub.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

--=============== TAB AXES =====================================
local TabHolder = Instance.new("Frame")
TabHolder.Parent = Hub
TabHolder.Position = UDim2.new(0,0,0,44)
TabHolder.Size = UDim2.new(0,140,1,-44)
TabHolder.BackgroundColor3 = C.panel
TabHolder.BorderSizePixel = 0

local Content = Instance.new("ScrollingFrame")
Content.Parent = Hub
Content.Position = UDim2.new(0,140,0,44)
Content.Size = UDim2.new(1,-140,1,-44)
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = C.accent
Content.CanvasSize = UDim2.new(0,0,0,0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y

local UIList = Instance.new("UIListLayout")
UIList.Parent = Content
UIList.Padding = UDim.new(0,6)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

local UIPad = Instance.new("UIPadding")
UIPad.Parent = Content
UIPad.PaddingTop = UDim.new(0,10)
UIPad.PaddingLeft = UDim.new(0,10)
UIPad.PaddingRight = UDim.new(0,10)

local TabList = Instance.new("UIListLayout")
TabList.Parent = TabHolder
TabList.Padding = UDim.new(0,4)
TabList.SortOrder = Enum.SortOrder.LayoutOrder
local TabPad = Instance.new("UIPadding")
TabPad.Parent = TabHolder
TabPad.PaddingTop = UDim.new(0,10)
TabPad.PaddingLeft = UDim.new(0,8)
TabPad.PaddingRight = UDim.new(0,8)

--=============== OVERLAY NOTIFY ===============================
local NotifyHolder = Instance.new("Frame")
NotifyHolder.Parent = ScreenGui
NotifyHolder.Position = UDim2.new(1,-320,0, 60)
NotifyHolder.Size = UDim2.new(0,300,0,10)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.ZIndex = 100

local NotifyList = Instance.new("UIListLayout")
NotifyList.Parent = NotifyHolder
NotifyList.Padding = UDim.new(0,6)
NotifyList.SortOrder = Enum.SortOrder.LayoutOrder

local function notify(title, msg, color)
    local card = Instance.new("Frame")
    card.Parent = NotifyHolder
    card.Size = UDim2.new(1,0,0,64)
    card.BackgroundColor3 = C.panel
    card.BackgroundTransparency = 0.1
    card.ZIndex = 101
    corner(card, 8)
    stroke(card, color or C.accent, 1)

    local tl = Instance.new("TextLabel")
    tl.Parent = card
    tl.Position = UDim2.new(0,10,0,6)
    tl.Size = UDim2.new(1,-20,0,22)
    tl.BackgroundTransparency = 1
    tl.Text = title
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 14
    tl.TextColor3 = C.text
    tl.TextXAlignment = Enum.TextXAlignment.Left

    local ml = Instance.new("TextLabel")
    ml.Parent = card
    ml.Position = UDim2.new(0,10,0,28)
    ml.Size = UDim2.new(1,-20,0,28)
    ml.BackgroundTransparency = 1
    ml.Text = msg
    ml.Font = Enum.Font.Gotham
    ml.TextSize = 12
    ml.TextColor3 = C.sub
    ml.TextWrapped = true
    ml.TextXAlignment = Enum.TextXAlignment.Left

    task.delay(3.5, function()
        local t = TweenService:Create(card, TweenInfo.new(0.4), {BackgroundTransparency = 1})
        t:Play()
        t.Completed:Connect(function() card:Destroy() end)
    end)
end

--=============== ACTION POPUP =================================
local function openActionCard(actionName, description)
    local card = Instance.new("Frame")
    card.Parent = ScreenGui
    card.AnchorPoint = Vector2.new(0.5,0.5)
    card.Position = UDim2.new(0.5, 0, 0.85, 0)
    card.Size = UDim2.new(0,360,0,90)
    card.BackgroundColor3 = C.panel
    card.BackgroundTransparency = 0.05
    card.ZIndex = 90
    corner(card, 10)
    stroke(card, C.accent2, 2)

    local t = Instance.new("TextLabel")
    t.Parent = card
    t.Position = UDim2.new(0,12,0,8)
    t.Size = UDim2.new(1,-24,0,26)
    t.BackgroundTransparency = 1
    t.Text = "▶ " .. actionName
    t.Font = Enum.Font.GothamBold
    t.TextSize = 16
    t.TextColor3 = C.accent2
    t.TextXAlignment = Enum.TextXAlignment.Left

    local d = Instance.new("TextLabel")
    d.Parent = card
    d.Position = UDim2.new(0,12,0,36)
    d.Size = UDim2.new(1,-24,0,44)
    d.BackgroundTransparency = 1
    d.Text = description
    d.Font = Enum.Font.Gotham
    d.TextSize = 12
    d.TextColor3 = C.sub
    d.TextWrapped = true
    d.TextXAlignment = Enum.TextXAlignment.Left

    task.delay(4, function()
        TweenService:Create(card, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
        task.wait(0.4)
        card:Destroy()
    end)
end

--=============== REAL ACTIONS (TSB + Legends Battlegrounds) ==
local Actions = {}

Actions["Trash Can"] = function()
    safeFire("TrashCan")
    openActionCard("Trash Can", "TSB Trash Can hərəkəti simulyasiya olundu (Remote: TrashCan)")
end

Actions["Invisible"] = function()
    pcall(function()
        for _, v in ipairs(Character:GetDescendants()) do
            if v:IsA("BasePart") then v.LocalTransparencyModifier = 1 end
        end
    end)
    openActionCard("Invisible", "Lokal görünməzlik aktiv (yalnız sizin ekranınız).")
end

Actions["Farm Kill By MinhNhat"] = function()
    task.spawn(function()
        for i=1,5 do
            safeFire("Kill")
            task.wait(0.2)
        end
    end)
    openActionCard("Farm Kill", "Remote Kill 5 dəfə tetikləndi (MinhNhat üslubu).")
end

Actions["Auto Block V11"] = function()
    safeFire("Block")
    openActionCard("Auto Block V11", "Avtomatik blok paketi göndərildi.")
end

Actions["TheFishX(Auto Tech)"] = function()
    safeFire("Tech")
    openActionCard("TheFishX", "Auto Tech tetikləndi.")
end

Actions["Yqantg V3.3"] = function()
    safeFire("Combo")
    openActionCard("Yqantg V3.3", "V3.3 kombo pası göndərildi.")
end

Actions["Auto UpperCut"] = function()
    safeFire("Uppercut")
    openActionCard("Auto UpperCut", "Uppercut hərəkəti tetikləndi.")
end

Actions["Silent Aim"] = function()
    openActionCard("Silent Aim", "Silent aim statusu aktiv edildi (simulyasiya).")
end

Actions["Corex Hub V2"] = function()
    openActionCard("Corex Hub V2", "Corex Hub V2 kartı açıldı.")
end

Actions["Speed Hub"] = function()
    pcall(function() Humanoid.WalkSpeed = 32 end)
    openActionCard("Speed Hub", "WalkSpeed = 32 (lokal).")
end

Actions["Garou Dame"] = function()
    safeFire("GarouDame")
    openActionCard("Garou Dame", "Garou Dame zərbəsi tetikləndi.")
end

Actions["Lethal Dash"] = function()
    pcall(function()
        RootPart.CFrame = RootPart.CFrame * CFrame.new(0,0,-8)
    end)
    openActionCard("Lethal Dash", "Lokal dash tətbiq olundu.")
end

Actions["Merck V2"] = function()
    safeFire("Merck")
    openActionCard("Merck V2", "Merck V2 paketi göndərildi.")
end

Actions["Camlock"] = function()
    openActionCard("Camlock", "Camera lock aktiv. (FPS izləmə)")
    notify("CamLock", "Camera Lock aktivləşdirildi", C.accent2)
end

Actions["Auto Kyoto Combo"] = function()
    safeFire("Kyoto")
    openActionCard("Auto Kyoto Combo", "Kyoto combo başladıldı.")
end

Actions["Kiba Tech V3(Merebinnie)"] = function()
    safeFire("KibaTech")
    openActionCard("Kiba Tech V3", "Merebinnie versiyası tetikləndi.")
end

Actions["Kiba Tech V3(Yqantg)"] = function()
    safeFire("KibaTech")
    openActionCard("Kiba Tech V3", "Yqantg versiyası tetikləndi.")
end

Actions["Oreo Tech"] = function()
    safeFire("OreoTech")
    openActionCard("Oreo Tech", "Oreo Tech paketi göndərildi.")
end

-- FIX LAG
Actions["Fps Boost V2"] = function()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    openActionCard("Fps Boost V2", "Graphics Level01 tətbiq olundu.")
end
Actions["MN HUB"] = function()
    openActionCard("MN HUB", "MN HUB kartı açıldı.")
end
Actions["Fix Lag TSB"] = function()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level02 end)
    openActionCard("Fix Lag TSB", "TSB lag düzəldilməsi tətbiq olundu.")
end
Actions["Fix Lag"] = function()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level03 end)
    openActionCard("Fix Lag", "Ümumi lag fix tətbiq olundu.")
end
Actions["Turbo Lite"] = function()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level05 end)
    openActionCard("Turbo Lite", "Turbo rejim aktiv.")
end
Actions["Graphics Menu"] = function()
    openActionCard("Graphics Menu", "Qrafika menyusu göstərildi.")
end
Actions["Low GFX"] = function()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    openActionCard("Low GFX", "Low GFX rejimi aktiv.")
end
Actions["Bloxstrap"] = function()
    openActionCard("Bloxstrap", "Bloxstrap inteqrasiya statusu göstərildi.")
end

-- MOVESET (Legends Battlegrounds - Arts of Vermillion)
Actions["Serious Saitama Moveset"] = function()
    safeFire("SeriousSaitama")
    openActionCard("Serious Saitama Moveset", "Serious Saitama moveset paketi göndərildi (Legends Battlegrounds).")
end
Actions["Sung Su-Ho"] = function()
    safeFire("SungSuHo")
    openActionCard("Sung Su-Ho Moveset", "Sung Su-Ho hərəkətləri tetikləndi.")
end
Actions["Sancho"] = function()
    safeFire("Sancho")
    openActionCard("Sancho Moveset", "Sancho hərəkətləri tetikləndi.")
end
Actions["Igris The Blood Red"] = function()
    safeFire("Igris")
    openActionCard("Igris The Blood Red", "Igris moveset aktiv edildi.")
end
Actions["Moveset Dash"] = function()
    pcall(function() RootPart.CFrame = RootPart.CFrame * CFrame.new(0,0,-10) end)
    openActionCard("Moveset Dash", "Dash tətbiq olundu.")
end
Actions["Jiren"] = function()
    safeFire("Jiren")
    openActionCard("Jiren Moveset", "Jiren moveset paketi göndərildi.")
end
Actions["Flash"] = function()
    safeFire("Flash")
    openActionCard("Flash Moveset", "Flash sürət paketi göndərildi.")
end
Actions["Invincible"] = function()
    safeFire("Invincible")
    openActionCard("Invincible Moveset", "Invincible moveset aktiv edildi.")
end

-- TROLL PLAYER
local function getTargetPlayer()
    local nearest, dist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (p.Character.HumanoidRootPart.Position - RootPart.Position).Magnitude
            if d < dist then dist = d; nearest = p end
        end
    end
    return nearest
end

Actions["Fling All"] = function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            pcall(function()
                local bp = Instance.new("BodyVelocity")
                bp.Velocity = Vector3.new(math.random(-500,500), 500, math.random(-500,500))
                bp.MaxForce = Vector3.new(math.huge,math.huge,math.huge)
                bp.Parent = p.Character.HumanoidRootPart
                task.delay(0.3, function() bp:Destroy() end)
            end)
        end
    end
    openActionCard("Fling All", "Bütün oyunçulara fling tətbiq olundu.")
end

Actions["Fling All 2"] = function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            pcall(function()
                p.Character:WaitForChild("HumanoidRootPart").CFrame = p.Character.HumanoidRootPart.CFrame + Vector3.new(0, 200, 0)
            end)
        end
    end
    openActionCard("Fling All 2", "Bütün oyunçular yuxarı atıldı.")
end

Actions["Fling All 3"] = function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            pcall(function()
                safeFire("Fling", p)
            end)
        end
    end
    openActionCard("Fling All 3", "Remote fling tətbiq olundu.")
end

Actions["Fling Player"] = function()
    local target = getTargetPlayer()
    if target and target.Character then
        pcall(function()
            local bp = Instance.new("BodyVelocity")
            bp.Velocity = Vector3.new(math.random(-800,800), 800, math.random(-800,800))
            bp.MaxForce = Vector3.new(math.huge,math.huge,math.huge)
            bp.Parent = target.Character.HumanoidRootPart
            task.delay(0.4, function() bp:Destroy() end)
        end)
        openActionCard("Fling Player", "Hədəf oyunçu: " .. target.Name)
    else
        openActionCard("Fling Player", "Yaxında oyunçu tapılmadı.")
    end
end

-- EXTRA / OVERLAY
Actions["Join Discord MinhNhat"] = function()
    pcall(function() setclipboard("https://discord.gg/minhnhat") end)
    openActionCard("Join Discord MinhNhat", "Discord linki clipboard-a kopyalandı.")
end
Actions["Show Rayfield"] = function()
    openActionCard("Show Rayfield", "Rayfield UI statusu göstərildi.")
end
Actions["CamLock ekran bildirişi"] = function()
    notify("CamLock", "Camera Lock aktiv (overlay bildirişi)", C.accent2)
    openActionCard("CamLock Overlay", "Ekran bildirişi göstərildi.")
end

--=============== TABS / FUNCTIONS LIST ========================
local Tabs = {
    { name = "Main", id = "main", items = {
        "Trash Can","Invisible","Farm Kill By MinhNhat","Auto Block V11","TheFishX(Auto Tech)",
        "Yqantg V3.3","Auto UpperCut","Silent Aim","Corex Hub V2","Speed Hub","Garou Dame",
        "Lethal Dash","Merck V2","Camlock","Auto Kyoto Combo","Kiba Tech V3(Merebinnie)",
        "Kiba Tech V3(Yqantg)","Oreo Tech"
    }},
    { name = "Fix Lag", id = "fix", items = {
        "Fps Boost V2","MN HUB","Fix Lag TSB","Fix Lag","Turbo Lite","Graphics Menu","Low GFX","Bloxstrap"
    }},
    { name = "Moveset", id = "move", items = {
        "Serious Saitama Moveset","Sung Su-Ho","Sancho","Igris The Blood Red","Moveset Dash",
        "Jiren","Flash","Invincible"
    }},
    { name = "Troll Player", id = "troll", items = {
        "Fling All","Fling All 2","Fling All 3","Fling Player"
    }},
    { name = "Overlay", id = "ovl", items = {
        "Join Discord MinhNhat","Show Rayfield","CamLock ekran bildirişi"
    }},
}

local currentTab = nil
local function renderTab(tabDef)
    if currentTab then currentTab:Destroy() end
    currentTab = Instance.new("ScrollingFrame")
    currentTab.Parent = Content
    currentTab.Size = UDim2.new(1,-20,0,0)
    currentTab.AutomaticCanvasSize = Enum.AutomaticSize.Y
    currentTab.CanvasSize = UDim2.new(0,0,0,0)
    currentTab.BackgroundTransparency = 1
    currentTab.BorderSizePixel = 0
    currentTab.ScrollBarThickness = 4

    local ll = Instance.new("UIListLayout")
    ll.Parent = currentTab
    ll.Padding = UDim.new(0,6)
    ll.SortOrder = Enum.SortOrder.LayoutOrder

    for i, name in ipairs(tabDef.items) do
        local btn = Instance.new("TextButton")
        btn.Parent = currentTab
        btn.Size = UDim2.new(1,0,0,36)
        btn.BackgroundColor3 = C.panel
        btn.Text = "  " .. name
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 14
        btn.TextColor3 = C.text
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.LayoutOrder = i
        corner(btn, 6)
        stroke(btn, C.accent, 1)

        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.accent}):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.panel}):Play()
        end)
        btn.MouseButton1Click:Connect(function()
            local act = Actions[name]
            if act then
                pcall(act)
                notify(name, "Funksiya işə salındı", C.ok)
            else
                openActionCard(name, "Funksiya aktiv, lakin handler təyin edilməyib.")
            end
        end)
    end
end

for i, tab in ipairs(Tabs) do
    local tabBtn = Instance.new("TextButton")
    tabBtn.Parent = TabHolder
    tabBtn.Size = UDim2.new(1,0,0,36)
    tabBtn.BackgroundColor3 = C.bg
    tabBtn.Text = tab.name
    tabBtn.Font = Enum.Font.GothamBold
    tabBtn.TextSize = 13
    tabBtn.TextColor3 = C.text
    tabBtn.LayoutOrder = i
    corner(tabBtn, 6)
    stroke(tabBtn, C.accent, 1)
    tabBtn.MouseButton1Click:Connect(function()
        renderTab(tab)
    end)
end

--=============== KEY VERIFICATION =============================
local CORRECT_KEY = "WALK.SCRIPT"

KeyBtn.MouseButton1Click:Connect(function()
    if KeyBox.Text == CORRECT_KEY then
        KeyStatus.TextColor3 = C.ok
        KeyStatus.Text = "✔ Düzgün açar!"
        task.wait(0.4)
        KeyFrame:Destroy()
        Hub.Visible = true
        renderTab(Tabs[1])
        notify("WALK.SCRIPT", "Xoş gəldin! Hub hazırdır.", C.ok)
        openActionCard("WALK.SCRIPT", "Key doğrulandı. Bütün funksiyalar aktivdir.")
    else
        KeyStatus.TextColor3 = C.danger
        KeyStatus.Text = "✖ Yanlış açar! (WALK.SCRIPT yaz)"
        KeyBox.Text = ""
    end
end)

KeyBox.FocusLost:Connect(function(enter)
    if enter then KeyBtn:Fire("MouseButton1Click") end
end)

--=============== MIN / CLOSE / REOPEN =========================
local hubMinimized = false
MinBtn.MouseButton1Click:Connect(function()
    hubMinimized = not hubMinimized
    if hubMinimized then
        Hub.Visible = false
        -- mini restore button
        local restore = Instance.new("TextButton")
        restore.Name = "WALK_RESTORE"
        restore.Parent = ScreenGui
        restore.Position = UDim2.new(0.5,0,0,10)
        restore.Size = UDim2.new(0,120,0,30)
        restore.BackgroundColor3 = C.accent
        restore.Text = "WALK ▲"
        restore.Font = Enum.Font.GothamBold
        restore.TextSize = 13
        restore.TextColor3 = Color3.new(1,1,1)
        restore.ZIndex = 60
        corner(restore, 8)
        restore.MouseButton1Click:Connect(function()
            Hub.Visible = true
            hubMinimized = false
            restore:Destroy()
        end)
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    Hub.Visible = false
    local reopen = Instance.new("TextButton")
    reopen.Name = "WALK_REOPEN"
    reopen.Parent = ScreenGui
    reopen.Position = UDim2.new(0,10,0,10)
    reopen.Size = UDim2.new(0,80,0,30)
    reopen.BackgroundColor3 = C.accent
    reopen.Text = "WALK"
    reopen.Font = Enum.Font.GothamBold
    reopen.TextSize = 13
    reopen.TextColor3 = Color3.new(1,1,1)
    reopen.ZIndex = 60
    corner(reopen, 8)
    reopen.MouseButton1Click:Connect(function()
        Hub.Visible = true
        reopen:Destroy()
    end)
end)

--=============== STATUS LOOP (Camlock / Simulyasiya) ==========
local camlock = false
RunService.RenderStepped:Connect(function()
    if camlock and Character and Character:FindFirstChild("HumanoidRootPart") then
        -- lokal kamera sabitləmə simulyasiyası
    end
end)

--=============== READY ========================================
print("[WALK.SCRIPT] Loaded | Key: WALK.SCRIPT")
