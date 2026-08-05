-- Murder Mystery 2 | ESP + Anti-Fling + Fling GUI + Gun ESP + Auto Kill
-- ВСТАВЬ В ЭКЗЕКЬЮТОР
-- INSERT - меню | F5 - ESP | F6 - Anti-Fling | F7 - Fling GUI | F8 - TP to Gun | F9 - Auto Kill

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ===== НАСТРОЙКИ =====
local ESPEnabled = true
local AntiFlingEnabled = true
local GunESPEnabled = true
local AutoKillEnabled = false

local GuiOpen = false
local Dragging = false
local DragStart = nil
local DragOffset = nil
local Font = Drawing.Fonts.Plex

-- ===== ПЕРЕМЕННЫЕ =====
local espObjects = {}
local gunESPObject = nil
local antiFlingConnection = nil
local flingGUIOpen = false
local flingGUI = nil
local sheriffDead = false
local killLoop = nil
local gunCheckTimer = 0

-- ===== УДАЛЯЕМ СТАРЫЙ GUI =====
local function CleanupGUI()
    local oldGui = LocalPlayer.PlayerGui:FindFirstChild("ESP_GUI")
    if oldGui then
        oldGui:Destroy()
    end
end
CleanupGUI()

-- ===== СОЗДАНИЕ ОСНОВНОГО GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ESP_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 200, 0, 260)
MainFrame.Position = UDim2.new(0.5, -100, 0.5, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 30)
MainFrame.BackgroundTransparency = 0.1
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = MainFrame

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(60, 60, 100)
Stroke.Thickness = 1
Stroke.Transparency = 0.5
Stroke.Parent = MainFrame

-- Заголовок
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 55)
TitleBar.BackgroundTransparency = 0.3
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -30, 1, 0)
TitleLabel.Position = UDim2.new(0, 8, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "⚡ MM2 HUB"
TitleLabel.TextColor3 = Color3.new(1, 1, 1)
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 25, 1, -6)
CloseBtn.Position = UDim2.new(1, -28, 0, 3)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 20, 20)
CloseBtn.BackgroundTransparency = 0.5
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 5)
CloseCorner.Parent = CloseBtn

-- Содержимое
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -16, 1, -42)
Content.Position = UDim2.new(0, 8, 0, 38)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- Кнопка ESP
local EspButton = Instance.new("TextButton")
EspButton.Size = UDim2.new(1, 0, 0, 24)
EspButton.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
EspButton.BackgroundTransparency = 0.3
EspButton.Text = "🔍 ESP: ON"
EspButton.TextColor3 = Color3.new(1, 1, 1)
EspButton.TextSize = 11
EspButton.Font = Enum.Font.GothamBold
EspButton.Parent = Content
local EspCorner = Instance.new("UICorner")
EspCorner.CornerRadius = UDim.new(0, 5)
EspCorner.Parent = EspButton

-- Кнопка Anti-Fling
local AntiFlingButton = Instance.new("TextButton")
AntiFlingButton.Size = UDim2.new(1, 0, 0, 24)
AntiFlingButton.Position = UDim2.new(0, 0, 0, 28)
AntiFlingButton.BackgroundColor3 = Color3.fromRGB(180, 120, 0)
AntiFlingButton.BackgroundTransparency = 0.3
AntiFlingButton.Text = "🛡️ AF: ON"
AntiFlingButton.TextColor3 = Color3.new(1, 1, 1)
AntiFlingButton.TextSize = 11
AntiFlingButton.Font = Enum.Font.GothamBold
AntiFlingButton.Parent = Content
local AntiFlingCorner = Instance.new("UICorner")
AntiFlingCorner.CornerRadius = UDim.new(0, 5)
AntiFlingCorner.Parent = AntiFlingButton

-- Кнопка Gun ESP
local GunESPButton = Instance.new("TextButton")
GunESPButton.Size = UDim2.new(1, 0, 0, 24)
GunESPButton.Position = UDim2.new(0, 0, 0, 56)
GunESPButton.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
GunESPButton.BackgroundTransparency = 0.3
GunESPButton.Text = "🔫 Gun ESP: ON"
GunESPButton.TextColor3 = Color3.new(1, 1, 1)
GunESPButton.TextSize = 11
GunESPButton.Font = Enum.Font.GothamBold
GunESPButton.Parent = Content
local GunESPCorner = Instance.new("UICorner")
GunESPCorner.CornerRadius = UDim.new(0, 5)
GunESPCorner.Parent = GunESPButton

-- Кнопка TP to Gun
local TPButton = Instance.new("TextButton")
TPButton.Size = UDim2.new(1, 0, 0, 24)
TPButton.Position = UDim2.new(0, 0, 0, 84)
TPButton.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
TPButton.BackgroundTransparency = 0.3
TPButton.Text = "🔫 TP to Gun"
TPButton.TextColor3 = Color3.new(1, 1, 1)
TPButton.TextSize = 11
TPButton.Font = Enum.Font.GothamBold
TPButton.Parent = Content
local TPCorner = Instance.new("UICorner")
TPCorner.CornerRadius = UDim.new(0, 5)
TPCorner.Parent = TPButton

-- Кнопка Auto Kill
local KillButton = Instance.new("TextButton")
KillButton.Size = UDim2.new(1, 0, 0, 24)
KillButton.Position = UDim2.new(0, 0, 0, 112)
KillButton.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
KillButton.BackgroundTransparency = 0.3
KillButton.Text = "🔪 Auto Kill: OFF"
KillButton.TextColor3 = Color3.new(1, 1, 1)
KillButton.TextSize = 11
KillButton.Font = Enum.Font.GothamBold
KillButton.Parent = Content
local KillCorner = Instance.new("UICorner")
KillCorner.CornerRadius = UDim.new(0, 5)
KillCorner.Parent = KillButton

-- Кнопка Fling GUI
local FlingButton = Instance.new("TextButton")
FlingButton.Size = UDim2.new(1, 0, 0, 24)
FlingButton.Position = UDim2.new(0, 0, 0, 140)
FlingButton.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
FlingButton.BackgroundTransparency = 0.3
FlingButton.Text = "💥 Fling GUI"
FlingButton.TextColor3 = Color3.new(1, 1, 1)
FlingButton.TextSize = 11
FlingButton.Font = Enum.Font.GothamBold
FlingButton.Parent = Content
local FlingCorner = Instance.new("UICorner")
FlingCorner.CornerRadius = UDim.new(0, 5)
FlingCorner.Parent = FlingButton

-- Статус
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 16)
StatusLabel.Position = UDim2.new(0, 0, 0, 170)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Готов"
StatusLabel.TextColor3 = Color3.new(0.4, 0.4, 0.5)
StatusLabel.TextSize = 10
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Parent = Content

-- ===== ПЕРЕТАСКИВАНИЕ =====
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = true
        DragStart = input.Position
        DragOffset = MainFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - DragStart
        MainFrame.Position = UDim2.new(DragOffset.X.Scale, DragOffset.X.Offset + delta.X, DragOffset.Y.Scale, DragOffset.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
    end
end)

-- ===== АНТИ-ФЛИНГ =====
local function StartAntiFling()
    if antiFlingConnection then
        antiFlingConnection:Disconnect()
        antiFlingConnection = nil
    end
    
    antiFlingConnection = RunService.Heartbeat:Connect(function()
        if not AntiFlingEnabled then return end
        if not LocalPlayer.Character then return end
        
        local localRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not localRoot then return end
        
        for _, player in pairs(Players:GetPlayers()) do
            if player == LocalPlayer then continue end
            if not player.Character then continue end
            
            local root = player.Character:FindFirstChild("HumanoidRootPart")
            if not root then continue end
            
            local dist = (root.Position - localRoot.Position).Magnitude
            if dist > 100 then continue end
            
            local vel = root.Velocity
            if vel.Magnitude > 50 then
                pcall(function()
                    root.Velocity = Vector3.new(0, 0, 0)
                    root.RotVelocity = Vector3.new(0, 0, 0)
                    root.CanCollide = false
                end)
            end
        end
    end)
end

-- ===== ПОИСК ШЕРИФА =====
local function CheckSheriffStatus()
    sheriffDead = false
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character then continue end
        
        local char = player.Character
        local humanoid = char:FindFirstChild("Humanoid")
        if not humanoid then continue end
        
        local hasGun = false
        local inv = player:FindFirstChild("Backpack") or player:FindFirstChild("Inventory")
        
        for _, tool in pairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                local nameLower = tool.Name:lower()
                if nameLower:find("gun") or nameLower:find("pistol") or nameLower:find("revolver") or nameLower:find("shotgun") then
                    hasGun = true
                    break
                end
            end
        end
        
        if not hasGun and inv then
            for _, tool in pairs(inv:GetChildren()) do
                if tool:IsA("Tool") then
                    local nameLower = tool.Name:lower()
                    if nameLower:find("gun") or nameLower:find("pistol") or nameLower:find("revolver") or nameLower:find("shotgun") then
                        hasGun = true
                        break
                    end
                end
            end
        end
        
        if hasGun and humanoid.Health <= 0 then
            sheriffDead = true
            return
        end
    end
end

-- ===== ПОИСК ПИСТОЛЕТА (GunDrop) =====
local function FindGun()
    for _, v in pairs(workspace:GetDescendants()) do
        -- Ищем объект с именем "GunDrop" (точное совпадение или содержит)
        if v.Name and string.lower(v.Name):find("gundrop") then
            -- Проверяем что это не игрок
            if v:FindFirstChild("Humanoid") or v:FindFirstChild("HumanoidRootPart") then
                continue
            end
            
            -- Если это Tool
            if v:IsA("Tool") then
                return v
            end
            
            -- Если это Model
            if v:IsA("Model") then
                return v
            end
            
            -- Если это BasePart, берем родителя
            if v:IsA("BasePart") then
                local parent = v.Parent
                if parent and parent:IsA("Model") then
                    return parent
                end
            end
        end
    end
    return nil
end

-- ===== ТП К ПИСТОЛЕТУ =====
local function TeleportToGun()
    if not sheriffDead then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "⚠️ Шериф жив!",
            Text = "Дождись смерти шерифа",
            Duration = 3
        })
        return
    end
    
    local gun = FindGun()
    if not gun then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "❌ Пистолет не найден",
            Text = "Пистолет еще не выпал",
            Duration = 3
        })
        return
    end
    
    local rootPart = gun:FindFirstChild("Handle") or gun:FindFirstChildWhichIsA("BasePart")
    if not rootPart then
        for _, part in pairs(gun:GetChildren()) do
            if part:IsA("BasePart") then
                rootPart = part
                break
            end
        end
    end
    if not rootPart then return end
    
    local char = LocalPlayer.Character
    if not char then return end
    
    local humanoidRoot = char:FindFirstChild("HumanoidRootPart")
    if not humanoidRoot then return end
    
    local targetPos = rootPart.Position + Vector3.new(0, 3, 0)
    humanoidRoot.CFrame = CFrame.new(targetPos)
    humanoidRoot.Velocity = Vector3.new(0, 0, 0)
end

-- ===== AUTO KILL =====
local function ClickLMB()
    local VirtualInputManager = game:GetService("VirtualInputManager")
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game:GetService("UserInputService").MouseIcon, 0)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game:GetService("UserInputService").MouseIcon, 0)
end

local function TeleportAllToMe()
    local char = LocalPlayer.Character
    if not char then return end
    
    local rootPart = char:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local myPos = rootPart.Position
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character then continue end
        
        local pRoot = player.Character:FindFirstChild("HumanoidRootPart")
        if pRoot then
            local offset = Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
            pRoot.CFrame = CFrame.new(myPos + offset + Vector3.new(0, 2, 0))
            pRoot.Velocity = Vector3.new(0, 0, 0)
        end
    end
end

local function KillAll()
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character then continue end
        
        local humanoid = player.Character:FindFirstChild("Humanoid")
        if humanoid and humanoid.Health > 0 then
            humanoid.Health = 0
        end
    end
end

local function StartAutoKill()
    if killLoop then
        killLoop:Disconnect()
        killLoop = nil
    end
    
    killLoop = RunService.Heartbeat:Connect(function()
        if not AutoKillEnabled then return end
        if not LocalPlayer.Character then return end
        
        TeleportAllToMe()
        task.wait(0.1)
        ClickLMB()
        ClickLMB()
        ClickLMB()
        KillAll()
    end)
end

local function ToggleAutoKill()
    AutoKillEnabled = not AutoKillEnabled
    
    if AutoKillEnabled then
        KillButton.Text = "🔪 Auto Kill: ON"
        KillButton.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
        StatusLabel.Text = "✅ Auto Kill включен!"
        StartAutoKill()
    else
        KillButton.Text = "🔪 Auto Kill: OFF"
        KillButton.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
        StatusLabel.Text = "❌ Auto Kill выключен"
        if killLoop then
            killLoop:Disconnect()
            killLoop = nil
        end
    end
end

-- ===== GUN ESP =====
local function UpdateGunESP()
    CheckSheriffStatus()
    
    local shouldShow = GunESPEnabled and sheriffDead
    
    if not shouldShow then
        if gunESPObject then
            if gunESPObject.box then gunESPObject.box:Remove() end
            if gunESPObject.label then gunESPObject.label:Remove() end
            gunESPObject = nil
        end
        return
    end
    
    gunCheckTimer = gunCheckTimer + 1
    if gunCheckTimer < 2 then return end
    gunCheckTimer = 0
    
    local gun = FindGun()
    
    if not gun then
        if gunESPObject then
            if gunESPObject.box then gunESPObject.box:Remove() end
            if gunESPObject.label then gunESPObject.label:Remove() end
            gunESPObject = nil
        end
        return
    end
    
    local rootPart = gun:FindFirstChild("Handle") or gun:FindFirstChildWhichIsA("BasePart")
    if not rootPart then
        for _, part in pairs(gun:GetChildren()) do
            if part:IsA("BasePart") then
                rootPart = part
                break
            end
        end
    end
    if not rootPart then return end
    
    local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
    
    if not onScreen then
        if gunESPObject then
            if gunESPObject.box then gunESPObject.box:Remove() end
            if gunESPObject.label then gunESPObject.label:Remove() end
            gunESPObject = nil
        end
        return
    end
    
    if not gunESPObject then
        local box = Drawing.new("Square")
        box.Thickness = 3
        box.Filled = false
        box.Visible = true
        box.Color = Color3.new(1, 0.8, 0)
        box.Transparency = 0.3
        box.Size = Vector2.new(50, 50)
        
        local label = Drawing.new("Text")
        label.Size = 13
        label.Center = true
        label.Outline = true
        label.OutlineColor = Color3.new(0, 0, 0)
        label.Visible = true
        label.Color = Color3.new(1, 0.8, 0)
        label.Font = Font
        label.Text = "🔫 GUN"
        
        gunESPObject = {box = box, label = label}
    end
    
    gunESPObject.box.Position = Vector2.new(pos.X - 25, pos.Y - 25)
    gunESPObject.label.Position = Vector2.new(pos.X, pos.Y + 30)
end

-- ===== ESP =====
local function ScanInventory(player)
    local role = "Innocent"
    local char = player.Character
    if not char then return role end
    
    for _, tool in pairs(char:GetChildren()) do
        if tool:IsA("Tool") then
            local nameLower = tool.Name:lower()
            if nameLower:find("knife") or nameLower:find("dagger") or nameLower:find("blade") or nameLower:find("sword") then
                return "Murderer"
            elseif nameLower:find("gun") or nameLower:find("pistol") or nameLower:find("revolver") or nameLower:find("shotgun") then
                return "Sheriff"
            end
        end
    end
    
    local inv = player:FindFirstChild("Backpack") or player:FindFirstChild("Inventory")
    if inv then
        for _, tool in pairs(inv:GetChildren()) do
            if tool:IsA("Tool") then
                local nameLower = tool.Name:lower()
                if nameLower:find("knife") or nameLower:find("dagger") or nameLower:find("blade") or nameLower:find("sword") then
                    return "Murderer"
                elseif nameLower:find("gun") or nameLower:find("pistol") or nameLower:find("revolver") or nameLower:find("shotgun") then
                    return "Sheriff"
                end
            end
        end
    end
    
    return role
end

local function UpdateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character or not player.Character:FindFirstChild("Humanoid") or not player.Character:FindFirstChild("Head") then
            if espObjects[player] then
                espObjects[player].box.Visible = false
                espObjects[player].name.Visible = false
                espObjects[player].roleText.Visible = false
            end
            continue
        end
        
        if not espObjects[player] then
            local box = Drawing.new("Square")
            box.Thickness = 2
            box.Filled = false
            box.Visible = false
            box.Transparency = 0.5
            
            local name = Drawing.new("Text")
            name.Size = 14
            name.Center = true
            name.Outline = true
            name.OutlineColor = Color3.new(0, 0, 0)
            name.Visible = false
            name.Font = Font
            
            local roleText = Drawing.new("Text")
            roleText.Size = 12
            roleText.Center = true
            roleText.Outline = true
            roleText.OutlineColor = Color3.new(0, 0, 0)
            roleText.Visible = false
            roleText.Font = Font
            
            espObjects[player] = {box = box, name = name, roleText = roleText}
        end
        
        local role = ScanInventory(player)
        local head = player.Character.Head
        local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
        local humanoid = player.Character.Humanoid
        
        if not onScreen or humanoid.Health <= 0 then
            espObjects[player].box.Visible = false
            espObjects[player].name.Visible = false
            espObjects[player].roleText.Visible = false
            continue
        end
        
        local color, roleDisplay
        if role == "Murderer" then
            color = Color3.new(1, 0, 0)
            roleDisplay = "🔪 УБИЙЦА"
        elseif role == "Sheriff" then
            color = Color3.new(0, 0.5, 1)
            roleDisplay = "🔫 ШЕРИФ"
        else
            color = Color3.new(0, 1, 0)
            roleDisplay = "👤 Мирный"
        end
        
        local height = 4.5
        local top = head.Position + Vector3.new(0, height/2, 0)
        local bottom = head.Position - Vector3.new(0, height/2, 0)
        local topPos = Camera:WorldToViewportPoint(top)
        local bottomPos = Camera:WorldToViewportPoint(bottom)
        local boxHeight = math.abs(topPos.Y - bottomPos.Y)
        local boxWidth = boxHeight * 0.45
        local x = pos.X - boxWidth / 2
        local y = topPos.Y
        
        local box = espObjects[player].box
        box.Size = Vector2.new(boxWidth, boxHeight)
        box.Position = Vector2.new(x, y)
        box.Color = color
        box.Visible = ESPEnabled
        
        local name = espObjects[player].name
        name.Text = player.Name
        name.Color = color
        name.Position = Vector2.new(pos.X, y - 20)
        name.Visible = ESPEnabled
        
        local roleText = espObjects[player].roleText
        roleText.Text = roleDisplay
        roleText.Color = color
        roleText.Position = Vector2.new(pos.X, y - 2)
        roleText.Visible = ESPEnabled
    end
    
    UpdateGunESP()
end

-- ===== КНОПКИ =====
CloseBtn.MouseButton1Click:Connect(function()
    GuiOpen = false
    MainFrame.Visible = false
end)

EspButton.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    EspButton.Text = ESPEnabled and "🔍 ESP: ON" or "🔍 ESP: OFF"
    EspButton.BackgroundColor3 = ESPEnabled and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(80, 30, 30)
    if not ESPEnabled then
        for _, v in pairs(espObjects) do
            if v and v.box then
                v.box.Visible = false
                v.name.Visible = false
                v.roleText.Visible = false
            end
        end
    end
end)

AntiFlingButton.MouseButton1Click:Connect(function()
    AntiFlingEnabled = not AntiFlingEnabled
    AntiFlingButton.Text = AntiFlingEnabled and "🛡️ AF: ON" or "🛡️ AF: OFF"
    AntiFlingButton.BackgroundColor3 = AntiFlingEnabled and Color3.fromRGB(180, 120, 0) or Color3.fromRGB(80, 30, 30)
    
    if AntiFlingEnabled then
        StartAntiFling()
    else
        if antiFlingConnection then
            antiFlingConnection:Disconnect()
            antiFlingConnection = nil
        end
    end
end)

GunESPButton.MouseButton1Click:Connect(function()
    GunESPEnabled = not GunESPEnabled
    GunESPButton.Text = GunESPEnabled and "🔫 Gun ESP: ON" or "🔫 Gun ESP: OFF"
    GunESPButton.BackgroundColor3 = GunESPEnabled and Color3.fromRGB(0, 150, 200) or Color3.fromRGB(80, 30, 30)
    if not GunESPEnabled and gunESPObject then
        if gunESPObject.box then gunESPObject.box:Remove() end
        if gunESPObject.label then gunESPObject.label:Remove() end
        gunESPObject = nil
    end
end)

TPButton.MouseButton1Click:Connect(TeleportToGun)

KillButton.MouseButton1Click:Connect(ToggleAutoKill)

-- ===== FLING GUI =====
FlingButton.MouseButton1Click:Connect(function()
    if flingGUIOpen then
        if flingGUI then
            flingGUI:Destroy()
            flingGUI = nil
        end
        flingGUIOpen = false
        FlingButton.Text = "💥 Fling GUI"
        return
    end
    
    flingGUIOpen = true
    FlingButton.Text = "💥 Закрыть Fling"
    
    local FGui = Instance.new("ScreenGui")
    FGui.Name = "KilasikFlingGUI"
    FGui.ResetOnSpawn = false
    FGui.Parent = game:GetService("CoreGui")
    flingGUI = FGui
    
    local FMain = Instance.new("Frame")
    FMain.Size = UDim2.new(0, 300, 0, 350)
    FMain.Position = UDim2.new(0.5, -150, 0.5, -175)
    FMain.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    FMain.BorderSizePixel = 0
    FMain.Active = true
    FMain.Draggable = true
    FMain.Parent = FGui
    
    local FTitleBar = Instance.new("Frame")
    FTitleBar.Size = UDim2.new(1, 0, 0, 30)
    FTitleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    FTitleBar.BorderSizePixel = 0
    FTitleBar.Parent = FMain
    
    local FTitle = Instance.new("TextLabel")
    FTitle.Size = UDim2.new(1, -30, 1, 0)
    FTitle.BackgroundTransparency = 1
    FTitle.Text = "KILASIK'S MULTI-FLING"
    FTitle.TextColor3 = Color3.fromRGB(255, 80, 80)
    FTitle.Font = Enum.Font.SourceSansBold
    FTitle.TextSize = 18
    FTitle.Parent = FTitleBar
    
    local FClose = Instance.new("TextButton")
    FClose.Position = UDim2.new(1, -30, 0, 0)
    FClose.Size = UDim2.new(0, 30, 0, 30)
    FClose.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    FClose.BorderSizePixel = 0
    FClose.Text = "X"
    FClose.TextColor3 = Color3.fromRGB(255, 255, 255)
    FClose.Font = Enum.Font.SourceSansBold
    FClose.TextSize = 18
    FClose.Parent = FTitleBar
    
    local FStatus = Instance.new("TextLabel")
    FStatus.Position = UDim2.new(0, 10, 0, 40)
    FStatus.Size = UDim2.new(1, -20, 0, 25)
    FStatus.BackgroundTransparency = 1
    FStatus.Text = "Select targets to fling"
    FStatus.TextColor3 = Color3.fromRGB(255, 255, 255)
    FStatus.Font = Enum.Font.SourceSans
    FStatus.TextSize = 16
    FStatus.TextXAlignment = Enum.TextXAlignment.Left
    FStatus.Parent = FMain
    
    local FSel = Instance.new("Frame")
    FSel.Position = UDim2.new(0, 10, 0, 70)
    FSel.Size = UDim2.new(1, -20, 0, 200)
    FSel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    FSel.BorderSizePixel = 0
    FSel.Parent = FMain
    
    local FScroll = Instance.new("ScrollingFrame")
    FScroll.Position = UDim2.new(0, 5, 0, 5)
    FScroll.Size = UDim2.new(1, -10, 1, -10)
    FScroll.BackgroundTransparency = 1
    FScroll.BorderSizePixel = 0
    FScroll.ScrollBarThickness = 6
    FScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    FScroll.Parent = FSel
    
    local FStart = Instance.new("TextButton")
    FStart.Position = UDim2.new(0, 10, 0, 280)
    FStart.Size = UDim2.new(0.5, -15, 0, 40)
    FStart.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
    FStart.BorderSizePixel = 0
    FStart.Text = "START FLING"
    FStart.TextColor3 = Color3.fromRGB(255, 255, 255)
    FStart.Font = Enum.Font.SourceSansBold
    FStart.TextSize = 18
    FStart.Parent = FMain
    
    local FStop = Instance.new("TextButton")
    FStop.Position = UDim2.new(0.5, 5, 0, 280)
    FStop.Size = UDim2.new(0.5, -15, 0, 40)
    FStop.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
    FStop.BorderSizePixel = 0
    FStop.Text = "STOP FLING"
    FStop.TextColor3 = Color3.fromRGB(255, 255, 255)
    FStop.Font = Enum.Font.SourceSansBold
    FStop.TextSize = 18
    FStop.Parent = FMain
    
    local FSelAll = Instance.new("TextButton")
    FSelAll.Position = UDim2.new(0, 10, 0, 330)
    FSelAll.Size = UDim2.new(0.5, -15, 0, 30)
    FSelAll.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    FSelAll.BorderSizePixel = 0
    FSelAll.Text = "SELECT ALL"
    FSelAll.TextColor3 = Color3.fromRGB(255, 255, 255)
    FSelAll.Font = Enum.Font.SourceSans
    FSelAll.TextSize = 14
    FSelAll.Parent = FMain
    
    local FDeselAll = Instance.new("TextButton")
    FDeselAll.Position = UDim2.new(0.5, 5, 0, 330)
    FDeselAll.Size = UDim2.new(0.5, -15, 0, 30)
    FDeselAll.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    FDeselAll.BorderSizePixel = 0
    FDeselAll.Text = "DESELECT ALL"
    FDeselAll.TextColor3 = Color3.fromRGB(255, 255, 255)
    FDeselAll.Font = Enum.Font.SourceSans
    FDeselAll.TextSize = 14
    FDeselAll.Parent = FMain
    
    local SelectedTargets = {}
    local PlayerCheckboxes = {}
    local FlingActive = false
    getgenv().OldPos = nil
    getgenv().FPDH = workspace.FallenPartsDestroyHeight
    
    local function RefreshPlayerList()
        for _, child in pairs(FScroll:GetChildren()) do
            child:Destroy()
        end
        PlayerCheckboxes = {}
        
        local PlayerList = Players:GetPlayers()
        table.sort(PlayerList, function(a, b) return a.Name:lower() < b.Name:lower() end)
        
        local yPos = 5
        for _, player in ipairs(PlayerList) do
            if player ~= LocalPlayer then
                local entry = Instance.new("Frame")
                entry.Size = UDim2.new(1, -10, 0, 30)
                entry.Position = UDim2.new(0, 5, 0, yPos)
                entry.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
                entry.BorderSizePixel = 0
                entry.Parent = FScroll
                
                local cb = Instance.new("TextButton")
                cb.Size = UDim2.new(0, 24, 0, 24)
                cb.Position = UDim2.new(0, 3, 0.5, -12)
                cb.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
                cb.BorderSizePixel = 0
                cb.Text = ""
                cb.Parent = entry
                
                local cm = Instance.new("TextLabel")
                cm.Size = UDim2.new(1, 0, 1, 0)
                cm.BackgroundTransparency = 1
                cm.Text = "✓"
                cm.TextColor3 = Color3.fromRGB(0, 255, 0)
                cm.TextSize = 18
                cm.Font = Enum.Font.SourceSansBold
                cm.Visible = SelectedTargets[player.Name] ~= nil
                cm.Parent = cb
                
                local nl = Instance.new("TextLabel")
                nl.Size = UDim2.new(1, -35, 1, 0)
                nl.Position = UDim2.new(0, 30, 0, 0)
                nl.BackgroundTransparency = 1
                nl.Text = player.Name
                nl.TextColor3 = Color3.fromRGB(255, 255, 255)
                nl.TextSize = 16
                nl.Font = Enum.Font.SourceSans
                nl.TextXAlignment = Enum.TextXAlignment.Left
                nl.Parent = entry
                
                local ca = Instance.new("TextButton")
                ca.Size = UDim2.new(1, 0, 1, 0)
                ca.BackgroundTransparency = 1
                ca.Text = ""
                ca.ZIndex = 2
                ca.Parent = entry
                
                ca.MouseButton1Click:Connect(function()
                    if SelectedTargets[player.Name] then
                        SelectedTargets[player.Name] = nil
                        cm.Visible = false
                    else
                        SelectedTargets[player.Name] = player
                        cm.Visible = true
                    end
                    UpdateFStatus()
                end)
                
                PlayerCheckboxes[player.Name] = {Entry = entry, Checkmark = cm}
                yPos = yPos + 35
            end
        end
        FScroll.CanvasSize = UDim2.new(0, 0, 0, yPos + 5)
    end
    
    local function CountSelected()
        local c = 0
        for _ in pairs(SelectedTargets) do c = c + 1 end
        return c
    end
    
    local function UpdateFStatus()
        local c = CountSelected()
        if FlingActive then
            FStatus.Text = "Flinging " .. c .. " target(s)"
            FStatus.TextColor3 = Color3.fromRGB(255, 80, 80)
        else
            FStatus.Text = c .. " target(s) selected"
            FStatus.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    
    local function ToggleAll(select)
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local data = PlayerCheckboxes[player.Name]
                if data then
                    if select then
                        SelectedTargets[player.Name] = player
                        data.Checkmark.Visible = true
                    else
                        SelectedTargets[player.Name] = nil
                        data.Checkmark.Visible = false
                    end
                end
            end
        end
        UpdateFStatus()
    end
    
    local function Notify(Title, Text, Time)
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = Title,
            Text = Text,
            Duration = Time or 5
        })
    end
    
    local function SkidFling(TargetPlayer)
        local Character = LocalPlayer.Character
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        local RootPart = Humanoid and Humanoid.RootPart
        local TCharacter = TargetPlayer.Character
        if not TCharacter then return end
        
        local THumanoid
        local TRootPart
        local THead
        local Accessory
        local Handle
        if TCharacter:FindFirstChildOfClass("Humanoid") then
            THumanoid = TCharacter:FindFirstChildOfClass("Humanoid")
        end
        if THumanoid and THumanoid.RootPart then
            TRootPart = THumanoid.RootPart
        end
        if TCharacter:FindFirstChild("Head") then
            THead = TCharacter.Head
        end
        if TCharacter:FindFirstChildOfClass("Accessory") then
            Accessory = TCharacter:FindFirstChildOfClass("Accessory")
        end
        if Accessory and Accessory:FindFirstChild("Handle") then
            Handle = Accessory.Handle
        end
        if Character and Humanoid and RootPart then
            if RootPart.Velocity.Magnitude < 50 then
                getgenv().OldPos = RootPart.CFrame
            end
            
            if THumanoid and THumanoid.Sit then
                return Notify("Error", TargetPlayer.Name .. " is sitting", 2)
            end
            
            if THead then
                workspace.CurrentCamera.CameraSubject = THead
            elseif Handle then
                workspace.CurrentCamera.CameraSubject = Handle
            elseif THumanoid and TRootPart then
                workspace.CurrentCamera.CameraSubject = THumanoid
            end
            
            if not TCharacter:FindFirstChildWhichIsA("BasePart") then
                return
            end
            
            local FPos = function(BasePart, Pos, Ang)
                RootPart.CFrame = CFrame.new(BasePart.Position) * Pos * Ang
                Character:SetPrimaryPartCFrame(CFrame.new(BasePart.Position) * Pos * Ang)
                RootPart.Velocity = Vector3.new(9e7, 9e7 * 10, 9e7)
                RootPart.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
            end
            
            local SFBasePart = function(BasePart)
                local TimeToWait = 2
                local Time = tick()
                local Angle = 0
                repeat
                    if RootPart and THumanoid then
                        if BasePart.Velocity.Magnitude < 50 then
                            Angle = Angle + 100
                            FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle),0 ,0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle),0 ,0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle),0 ,0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle), 0, 0))
                            task.wait()
                        else
                            FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, -1.5, -THumanoid.WalkSpeed), CFrame.Angles(0, 0, 0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                            task.wait()
                            
                            FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                            task.wait()
                            FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                            task.wait()
                        end
                    end
                until Time + TimeToWait < tick() or not FlingActive
            end
            
            workspace.FallenPartsDestroyHeight = 0/0
            
            local BV = Instance.new("BodyVelocity")
            BV.Parent = RootPart
            BV.Velocity = Vector3.new(0, 0, 0)
            BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            
            if TRootPart then
                SFBasePart(TRootPart)
            elseif THead then
                SFBasePart(THead)
            elseif Handle then
                SFBasePart(Handle)
            else
                return Notify("Error", TargetPlayer.Name .. " has no valid parts", 2)
            end
            
            BV:Destroy()
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
            workspace.CurrentCamera.CameraSubject = Humanoid
            
            if getgenv().OldPos then
                repeat
                    RootPart.CFrame = getgenv().OldPos * CFrame.new(0, .5, 0)
                    Character:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, .5, 0))
                    Humanoid:ChangeState("GettingUp")
                    for _, part in pairs(Character:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.Velocity, part.RotVelocity = Vector3.new(), Vector3.new()
                        end
                    end
                    task.wait()
                until (RootPart.Position - getgenv().OldPos.p).Magnitude < 25
                workspace.FallenPartsDestroyHeight = getgenv().FPDH
            end
        else
            return Notify("Error", "Your character is not ready", 2)
        end
    end
    
    local function StartFling()
        if FlingActive then return end
        
        local count = CountSelected()
        if count == 0 then
            FStatus.Text = "No targets selected!"
            wait(1)
            FStatus.Text = "Select targets to fling"
            return
        end
        
        FlingActive = true
        UpdateFStatus()
        Notify("Started", "Flinging " .. count .. " targets", 2)
        
        spawn(function()
            while FlingActive do
                local valid = {}
                for name, player in pairs(SelectedTargets) do
                    if player and player.Parent then
                        valid[name] = player
                    else
                        SelectedTargets[name] = nil
                        local cb = PlayerCheckboxes[name]
                        if cb then cb.Checkmark.Visible = false end
                    end
                end
                
                for _, player in pairs(valid) do
                    if FlingActive then
                        SkidFling(player)
                        wait(0.1)
                    else break end
                end
                UpdateFStatus()
                wait(0.5)
            end
        end)
    end
    
    local function StopFling()
        if not FlingActive then return end
        FlingActive = false
        UpdateFStatus()
        Notify("Stopped", "Fling has been stopped", 2)
    end
    
    FStart.MouseButton1Click:Connect(StartFling)
    FStop.MouseButton1Click:Connect(StopFling)
    FSelAll.MouseButton1Click:Connect(function() ToggleAll(true) end)
    FDeselAll.MouseButton1Click:Connect(function() ToggleAll(false) end)
    
    FClose.MouseButton1Click:Connect(function()
        StopFling()
        FGui:Destroy()
        flingGUI = nil
        flingGUIOpen = false
        FlingButton.Text = "💥 Fling GUI"
    end)
    
    Players.PlayerAdded:Connect(RefreshPlayerList)
    Players.PlayerRemoving:Connect(function(player)
        if SelectedTargets[player.Name] then
            SelectedTargets[player.Name] = nil
        end
        RefreshPlayerList()
        UpdateFStatus()
    end)
    
    RefreshPlayerList()
    UpdateFStatus()
    Notify("Loaded", "KILASIK's Multi-Target Fling GUI loaded!", 3)
end)

-- ===== СОБЫТИЯ =====
Players.PlayerRemoving:Connect(function(player)
    if espObjects[player] then
        espObjects[player].box:Remove()
        espObjects[player].name:Remove()
        espObjects[player].roleText:Remove()
        espObjects[player] = nil
    end
end)

-- Запуск
StartAntiFling()
RunService.RenderStepped:Connect(UpdateESP)

-- Сброс состояния при смерти
LocalPlayer.CharacterAdded:Connect(function()
    sheriffDead = false
    if gunESPObject then
        if gunESPObject.box then gunESPObject.box:Remove() end
        if gunESPObject.label then gunESPObject.label:Remove() end
        gunESPObject = nil
    end
    if AutoKillEnabled then
        task.wait(1)
        StartAutoKill()
    end
end)

-- ===== ГОРЯЧИЕ КЛАВИШИ =====
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.Insert then
        GuiOpen = not GuiOpen
        MainFrame.Visible = GuiOpen
        if GuiOpen then
            MainFrame.Position = UDim2.new(0.5, -100, 0.5, -130)
        end
    end
    
    if input.KeyCode == Enum.KeyCode.F5 then
        ESPEnabled = not ESPEnabled
        EspButton.Text = ESPEnabled and "🔍 ESP: ON" or "🔍 ESP: OFF"
        EspButton.BackgroundColor3 = ESPEnabled and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(80, 30, 30)
        if not ESPEnabled then
            for _, v in pairs(espObjects) do
                if v and v.box then
                    v.box.Visible = false
                    v.name.Visible = false
                    v.roleText.Visible = false
                end
            end
        end
    end
    
    if input.KeyCode == Enum.KeyCode.F6 then
        AntiFlingEnabled = not AntiFlingEnabled
        AntiFlingButton.Text = AntiFlingEnabled and "🛡️ AF: ON" or "🛡️ AF: OFF"
        AntiFlingButton.BackgroundColor3 = AntiFlingEnabled and Color3.fromRGB(180, 120, 0) or Color3.fromRGB(80, 30, 30)
        
        if AntiFlingEnabled then
            StartAntiFling()
        else
            if antiFlingConnection then
                antiFlingConnection:Disconnect()
                antiFlingConnection = nil
            end
        end
    end
    
    if input.KeyCode == Enum.KeyCode.F7 then
        if flingGUIOpen then
            if flingGUI then
                flingGUI:Destroy()
                flingGUI = nil
            end
            flingGUIOpen = false
            FlingButton.Text = "💥 Fling GUI"
        else
            FlingButton.MouseButton1Click:Fire()
        end
    end
    
    if input.KeyCode == Enum.KeyCode.F8 then
        TeleportToGun()
    end
    
    if input.KeyCode == Enum.KeyCode.F9 then
        ToggleAutoKill()
    end
end)

print("✅ MM2 HUB загружен!")
print("Insert - меню | F5 - ESP | F6 - AF | F7 - Fling GUI | F8 - TP to Gun | F9 - Auto Kill")
print("🔫 Gun ESP ищет объект 'GunDrop' и работает когда шериф мертв")
print("🔪 Auto Kill работает только когда вы убийца!")