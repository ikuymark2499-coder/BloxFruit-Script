-- ==============================================
-- BLOX FRUITS AUTO FARM V3 - COMPLETE THAI VERSION
-- รวมทุกฟีเจอร์: มอนระดับสูง + ภาษาไทย + GUI
-- ==============================================

-- SERVICES
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- VARIABLES
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

-- ==============================================
-- คอนฟิกและฐานข้อมูล (CONFIG & DATABASE)
-- ==============================================

local config = {
    farming = false,
    mode = "underground",
    weapon = "fist",
    autoDetect = true,
    detectionRange = 500,
    flyHeight = 30,
    undergroundDepth = -10,
    attackRadius = 50,
    attackInterval = 0.5,
    scanMode = "รอบตัว",
    language = "ไทย",
    autoSelectMob = true
}

local ThaiText = {
    title = "🎮 Blox Fruits Auto Farm",
    subtitle = "สำหรับระดับสูง | สคริปต์ภาษาไทย",
    
    autoDetect = "ตรวจจับมอนอัตโนมัติ",
    modeUnderground = "โหมดใต้ดิน",
    modeFly = "โหมดบิน",
    weaponFist = "หมัด",
    weaponFruit = "ผลไม้",
    weaponSword = "ดาบ",
    scanModeAround = "ตรวจจับรอบตัว",
    scanModeAll = "ตรวจจับทั้งแมพ",
    
    statusFarming = "กำลังฟาร์ม",
    statusKills = "ฆ่าแล้ว",
    statusLevel = "ระดับ",
    statusEXP = "EXP ต่อชม.",
    statusTime = "เวลา",
    statusMode = "โหมด",
    statusWeapon = "อาวุธ",
    
    btnStart = "เริ่มฟาร์ม",
    btnStop = "หยุดฟาร์ม",
    btnCollapse = "พับ GUI",
    btnMobInfo = "📋 มอนแนะนำ"
}

local mobDatabase = {
    ["Bandit"] = {minLevel = 1, maxLevel = 20, exp = 50},
    ["Monkey"] = {minLevel = 10, maxLevel = 30, exp = 100},
    ["Gorilla"] = {minLevel = 25, maxLevel = 50, exp = 250},
    ["Pirate"] = {minLevel = 40, maxLevel = 70, exp = 400},
    ["Brute"] = {minLevel = 60, maxLevel = 90, exp = 600},
    ["Desert Bandit"] = {minLevel = 75, maxLevel = 110, exp = 800},
    ["Snow Bandit"] = {minLevel = 90, maxLevel = 130, exp = 1000},
    ["Chief Petty Officer"] = {minLevel = 120, maxLevel = 160, exp = 1500},
    ["Sky Bandit"] = {minLevel = 150, maxLevel = 190, exp = 2000},
    ["Galley Captain"] = {minLevel = 200, maxLevel = 250, exp = 2500},
    ["Fishman Warrior"] = {minLevel = 300, maxLevel = 350, exp = 3500},
    ["Royal Soldier"] = {minLevel = 400, maxLevel = 500, exp = 4500},
    ["Royal Guard"] = {minLevel = 500, maxLevel = 600, exp = 5000},
    ["Shanda"] = {minLevel = 600, maxLevel = 750, exp = 6000},
    ["Diamond"] = {minLevel = 750, maxLevel = 900, exp = 7000},
    ["Forest Pirate"] = {minLevel = 900, maxLevel = 1100, exp = 8000},
    ["Mythological Pirate"] = {minLevel = 1100, maxLevel = 1300, exp = 9000},
    ["Raider"] = {minLevel = 1300, maxLevel = 1500, exp = 10000},
    ["Mercenary"] = {minLevel = 1500, maxLevel = 1700, exp = 12000},
    ["God's Guard"] = {minLevel = 1700, maxLevel = 1900, exp = 15000},
    ["Shark"] = {minLevel = 1900, maxLevel = 2100, exp = 18000},
    ["Ancient Soldier"] = {minLevel = 2100, maxLevel = 2300, exp = 20000},
    ["Living Zombie"] = {minLevel = 2300, maxLevel = 2500, exp = 25000},
    
    -- บอส
    ["Saber Expert"] = {minLevel = 200, isBoss = true, exp = 10000},
    ["Darkbeard"] = {minLevel = 1000, isBoss = true, exp = 50000},
    ["Dough King"] = {minLevel = 2000, isBoss = true, exp = 100000},
    
    -- เอลิต
    ["Elite Pirate"] = {minLevel = 1000, isElite = true, exp = 15000},
    ["Elite Hunter"] = {minLevel = 1200, isElite = true, exp = 20000}
}

-- GLOBAL VARIABLES
local detectedMobs = {}
local questInfo = {kills = 0, required = 20}
local startTime = os.time()
local totalKills = 0
local totalEXP = 0
local farmLoop = nil
local flyConn = nil

-- ==============================================
-- ฟังก์ชันพื้นฐาน (CORE FUNCTIONS)
-- ==============================================

function getPlayerLevel()
    for _, obj in pairs(game:GetDescendants()) do
        if obj:IsA("TextLabel") then
            local txt = obj.Text
            local found = txt:match("Lv%.%s*(%d+)") or
                         txt:match("เลเวล%s*(%d+)") or
                         txt:match("Level%s*(%d+)") or
                         txt:match("Lv%s*(%d+)") or
                         txt:match("(%d+)%s*Lv") or
                         txt:match("(%d+)%s*/%d+")
            if found then return tonumber(found) end
        end
    end
    return 1830
end

local currentLevel = getPlayerLevel()
print("🌙 DarkDraft | Level detected:", currentLevel)

function scanForMobsAroundPlayer()
    detectedMobs = {}
    if not Character then return detectedMobs end
    
    local playerPos = Character.HumanoidRootPart.Position
    local playerLevel = getPlayerLevel()
    
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") then
            local humanoid = obj:FindFirstChild("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            
            if humanoid and hrp and humanoid.Health > 0 then
                local distance = (hrp.Position - playerPos).Magnitude
                if distance <= config.detectionRange then
                    for mobName, mobData in pairs(mobDatabase) do
                        if obj.Name:find(mobName) or obj.Name:lower():find(mobName:lower()) then
                            if playerLevel >= mobData.minLevel then
                                table.insert(detectedMobs, {
                                    model = obj,
                                    name = mobName,
                                    position = hrp.Position,
                                    health = humanoid.Health,
                                    distance = distance,
                                    data = mobData
                                })
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    
    table.sort(detectedMobs, function(a, b)
        if a.distance < b.distance then return true end
        if a.distance > b.distance then return false end
        return a.data.exp > b.data.exp
    end)
    
    return detectedMobs
end

function scanAllMapMobs()
    detectedMobs = {}
    local playerLevel = getPlayerLevel()
    
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") then
            local humanoid = obj:FindFirstChild("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            
            if humanoid and hrp and humanoid.Health > 0 then
                for mobName, mobData in pairs(mobDatabase) do
                    if obj.Name:find(mobName) or obj.Name:lower():find(mobName:lower()) then
                        if playerLevel >= mobData.minLevel then
                            table.insert(detectedMobs, {
                                model = obj,
                                name = mobName,
                                position = hrp.Position,
                                health = humanoid.Health,
                                data = mobData
                            })
                            break
                        end
                    end
                end
            end
        end
    end
    
    return detectedMobs
end

function enableFly()
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
    bodyVelocity.P = 10000
    bodyVelocity.Parent = Character.HumanoidRootPart
    
    flyConn = RunService.Heartbeat:Connect(function()
        if config.farming and Character then
            local hrp = Character.HumanoidRootPart
            if config.mode == "fly" then
                bodyVelocity.Velocity = Vector3.new(0, 2, 0)
            elseif config.mode == "underground" then
                bodyVelocity.Velocity = Vector3.new(0, -2, 0)
            end
        end
    end)
end

function moveToPosition(targetPos)
    if not Character then return end
    local hrp = Character.HumanoidRootPart
    local direction = (targetPos - hrp.Position).Unit
    
    local bodyForce = Instance.new("BodyVelocity")
    bodyForce.Velocity = direction * 100
    bodyForce.MaxForce = Vector3.new(4000, 4000, 4000)
    bodyForce.Parent = hrp
    
    wait(0.5)
    bodyForce:Destroy()
end

function executeAOEAttack()
    if not Character then return end
    local attackPos = Character.HumanoidRootPart.Position
    
    for _, mob in pairs(detectedMobs) do
        local distance = (mob.position - attackPos).Magnitude
        if distance <= config.attackRadius then
            pcall(function()
                local args = {[1] = mob.model, [2] = attackPos}
                if config.weapon == "fist" or config.weapon == "sword" then
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("SwordSlash", unpack(args))
                elseif config.weapon == "fruit" then
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("FruitAOE", unpack(args))
                end
            end)
            
            questInfo.kills = questInfo.kills + 1
            totalKills = totalKills + 1
            totalEXP = totalEXP + (mob.data.exp or 100)
        end
    end
end

-- ==============================================
-- GUI ภาษาไทย (THAI GUI)
-- ==============================================

local gui = Instance.new("ScreenGui")
gui.Name = "BloxFarmGUI_Final"
gui.Parent = game.CoreGui

-- Main GUI Frame
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 650, 0, 450)
mainFrame.Position = UDim2.new(0.5, -325, 0.5, -225)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = gui

-- Title
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 50)
titleLabel.Text = ThaiText.title .. " | ระดับ: " .. getPlayerLevel()
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 20
titleLabel.Parent = mainFrame

-- Settings Frame (Left)
local settingsFrame = Instance.new("Frame")
settingsFrame.Size = UDim2.new(0.45, 0, 0.8, 0)
settingsFrame.Position = UDim2.new(0.025, 0, 0.2, 0)
settingsFrame.BackgroundTransparency = 1
settingsFrame.Parent = mainFrame

-- Status Frame (Right)
local statusFrame = Instance.new("Frame")
statusFrame.Size = UDim2.new(0.45, 0, 0.8, 0)
statusFrame.Position = UDim2.new(0.525, 0, 0.2, 0)
statusFrame.BackgroundTransparency = 1
statusFrame.Parent = mainFrame

-- Status Labels
local statusLabels = {}
local statusData = {
    {name = "statusFarming", yPos = 0.05, color = Color3.fromRGB(0, 255, 0)},
    {name = "statusKills", yPos = 0.15, color = Color3.fromRGB(255, 255, 0)},
    {name = "statusLevel", yPos = 0.25, color = Color3.fromRGB(0, 200, 255)},
    {name = "statusEXP", yPos = 0.35, color = Color3.fromRGB(255, 100, 255)},
    {name = "statusTime", yPos = 0.45, color = Color3.fromRGB(100, 255, 100)},
    {name = "statusMode", yPos = 0.55, color = Color3.fromRGB(255, 150, 0)},
    {name = "statusWeapon", yPos = 0.65, color = Color3.fromRGB(150, 150, 255)}
}

for _, data in ipairs(statusData) do
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 25)
    label.Position = UDim2.new(0, 0, data.yPos, 0)
    label.Text = "▶ " .. ThaiText[data.name] .. ": "
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = statusFrame
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.5, 0, 0, 25)
    valueLabel.Position = UDim2.new(0.5, 0, data.yPos, 0)
    valueLabel.Text = "พร้อม"
    valueLabel.TextColor3 = data.color
    valueLabel.BackgroundTransparency = 1
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 12
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = statusFrame
    
    statusLabels[data.name] = valueLabel
end

-- Log Box
local logBox = Instance.new("ScrollingFrame")
logBox.Size = UDim2.new(1, 0, 0.3, 0)
logBox.Position = UDim2.new(0, 0, 0.75, 0)
logBox.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
logBox.BorderSizePixel = 0
logBox.ScrollBarThickness = 5
logBox.Parent = statusFrame

function addLog(message)
    local logLabel = Instance.new("TextLabel")
    logLabel.Text = "• " .. message
    logLabel.Size = UDim2.new(1, -10, 0, 20)
    logLabel.Position = UDim2.new(0, 5, 0, #logBox:GetChildren() * 22)
    logLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    logLabel.BackgroundTransparency = 1
    logLabel.Font = Enum.Font.Gotham
    logLabel.TextSize = 11
    logLabel.TextXAlignment = Enum.TextXAlignment.Left
    logLabel.Parent = logBox
    
    logBox.CanvasSize = UDim2.new(0, 0, 0, #logBox:GetChildren() * 22)
    logBox.CanvasPosition = Vector2.new(0, logBox.CanvasSize.Y.Offset)
end

-- ==============================================
-- ปุ่มควบคุม (CONTROL BUTTONS)
-- ==============================================

local function createButton(name, position, size, callback)
    local btn = Instance.new("TextButton")
    btn.Text = name
    btn.Size = size
    btn.Position = position
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.Parent = settingsFrame
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ปุ่ม Auto Detect
local autoDetectBtn = createButton(
    "☑️ " .. ThaiText.autoDetect,
    UDim2.new(0, 0, 0.05, 0),
    UDim2.new(0.95, 0, 0.08, 0),
    function()
        config.autoDetect = not config.autoDetect
        autoDetectBtn.Text = config.autoDetect and "☑️ " .. ThaiText.autoDetect or "⬜ " .. ThaiText.autoDetect
        addLog("Auto Detect: " .. (config.autoDetect and "เปิด" or "ปิด"))
    end
)

-- ปุ่มโหมด
local undergroundBtn = createButton(
    "[•] " .. ThaiText.modeUnderground,
    UDim2.new(0, 0, 0.15, 0),
    UDim2.new(0.95, 0, 0.08, 0),
    function()
        config.mode = "underground"
        undergroundBtn.Text = "[•] " .. ThaiText.modeUnderground
        flyBtn.Text = "[ ] " .. ThaiText.modeFly
        addLog("เปลี่ยนเป็นโหมดใต้ดิน")
    end
)

local flyBtn = createButton(
    "[ ] " .. ThaiText.modeFly,
    UDim2.new(0, 0, 0.25, 0),
    UDim2.new(0.95, 0, 0.08, 0),
    function()
        config.mode = "fly"
        undergroundBtn.Text = "[ ] " .. ThaiText.modeUnderground
        flyBtn.Text = "[•] " .. ThaiText.modeFly
        addLog("เปลี่ยนเป็นโหมดบิน")
    end
)

-- ปุ่มอาวุธ
local fistBtn = createButton(
    "[•] " .. ThaiText.weaponFist,
    UDim2.new(0, 0, 0.35, 0),
    UDim2.new(0.3, 0, 0.08, 0),
    function()
        config.weapon = "fist"
        fistBtn.Text = "[•] " .. ThaiText.weaponFist
        fruitBtn.Text = "[ ] " .. ThaiText.weaponFruit
        swordBtn.Text = "[ ] " .. ThaiText.weaponSword
        addLog("เลือกอาวุธ: หมัด")
    end
)

local fruitBtn = createButton(
    "[ ] " .. ThaiText.weaponFruit,
    UDim2.new(0.33, 0, 0.35, 0),
    UDim2.new(0.3, 0, 0.08, 0),
    function()
        config.weapon = "fruit"
        fistBtn.Text = "[ ] " .. ThaiText.weaponFist
        fruitBtn.Text = "[•] " .. ThaiText.weaponFruit
        swordBtn.Text = "[ ] " .. ThaiText.weaponSword
        addLog("เลือกอาวุธ: ผลไม้")
    end
)

local swordBtn = createButton(
    "[ ] " .. ThaiText.weaponSword,
    UDim2.new(0.66, 0, 0.35, 0),
    UDim2.new(0.3, 0, 0.08, 0),
    function()
        config.weapon = "sword"
        fistBtn.Text = "[ ] " .. ThaiText.weaponFist
        fruitBtn.Text = "[ ] " .. ThaiText.weaponFruit
        swordBtn.Text = "[•] " .. ThaiText.weaponSword
        addLog("เลือกอาวุธ: ดาบ")
    end
)

-- ปุ่ม Scan Mode
local scanAroundBtn = createButton(
    "[•] " .. ThaiText.scanModeAround,
    UDim2.new(0, 0, 0.45, 0),
    UDim2.new(0.95, 0, 0.08, 0),
    function()
        config.scanMode = "รอบตัว"
        scanAroundBtn.Text = "[•] " .. ThaiText.scanModeAround
        scanAllBtn.Text = "[ ] " .. ThaiText.scanModeAll
        addLog("เปลี่ยนโหมดสแกน: รอบตัว")
    end
)

local scanAllBtn = createButton(
    "[ ] " .. ThaiText.scanModeAll,
    UDim2.new(0, 0, 0.55, 0),
    UDim2.new(0.95, 0, 0.08, 0),
    function()
        config.scanMode = "ทั้งแมพ"
        scanAroundBtn.Text = "[ ] " .. ThaiText.scanModeAround
        scanAllBtn.Text = "[•] " .. ThaiText.scanModeAll
        addLog("เปลี่ยนโหมดสแกน: ทั้งแมพ")
    end
)

-- ปุ่ม Start/Stop
local startBtn = createButton(
    ThaiText.btnStart,
    UDim2.new(0, 0, 0.65, 0),
    UDim2.new(0.95, 0, 0.12, 0),
    function()
        config.farming = not config.farming
        if config.farming then
            startBtn.Text = ThaiText.btnStop
            startBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
            enableFly()
            addLog("เริ่มฟาร์มแล้ว!")
        else
            startBtn.Text = ThaiText.btnStart
            startBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            if flyConn then flyConn:Disconnect() end
            addLog("หยุดฟาร์มแล้ว")
        end
    end
)

startBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 14

-- ปุ่ม Mob Info
local mobInfoBtn = createButton(
    ThaiText.btnMobInfo,
    UDim2.new(0, 0, 0.79, 0),
    UDim2.new(0.95, 0, 0.08, 0),
    function()
        showMobInfoWindow()
    end
)

-- ปุ่ม Collapse
local collapseBtn = createButton(
    ThaiText.btnCollapse,
    UDim2.new(0, 0, 0.9, 0),
    UDim2.new(0.95, 0, 0.08, 0),
    function()
        mainFrame.Visible = false
        collapsedFrame.Visible = true
    end
)

-- ==============================================
-- GUI พับได้ (COLLAPSIBLE GUI)
-- ==============================================

local collapsedFrame = Instance.new("Frame")
collapsedFrame.Size = UDim2.new(0, 70, 0, 70)
collapsedFrame.Position = UDim2.new(1, -80, 0.5, -35)
collapsedFrame.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
collapsedFrame.BackgroundTransparency = 0.2
collapsedFrame.BorderSizePixel = 0
collapsedFrame.Visible = false

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(1, 0)
uiCorner.Parent = collapsedFrame

local collapsedBtn = Instance.new("TextButton")
collapsedBtn.Size = UDim2.new(1, 0, 1, 0)
collapsedBtn.Text = "⚙️\nไทย"
collapsedBtn.BackgroundTransparency = 1
collapsedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
collapsedBtn.TextScaled = true
collapsedBtn.Parent = collapsedFrame

collapsedFrame.Parent = gui

collapsedBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = true
    collapsedFrame.Visible = false
end)

-- Drag System
local dragging = false
collapsedBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local mouse = game:GetService("Players").LocalPlayer:GetMouse()
        collapsedFrame.Position = UDim2.new(
            0, mouse.X - collapsedFrame.AbsoluteSize.X/2,
            0, mouse.Y - collapsedFrame.AbsoluteSize.Y/2
        )
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- ==============================================
-- หน้าต่างมอนแนะนำ (MOB INFO WINDOW)
-- ==============================================

local mobInfoWindow
function showMobInfoWindow()
    if mobInfoWindow then
        mobInfoWindow:Destroy()
        mobInfoWindow = nil
        return
    end
    
    local playerLevel = getPlayerLevel()
    mobInfoWindow = Instance.new("Frame")
    mobInfoWindow.Size = UDim2.new(0, 400, 0, 300)
    mobInfoWindow.Position = UDim2.new(0.5, -200, 0.5, -150)
    mobInfoWindow.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    mobInfoWindow.BorderSizePixel = 0
    mobInfoWindow.Parent = gui
    
    local title = Instance.new("TextLabel")
    title.Text = "🎯 มอนแนะนำสำหรับระดับ " .. playerLevel
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.Parent = mobInfoWindow
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "X"
    closeBtn.Size = UDim2.new(0, 40, 0, 40)
    closeBtn.Position = UDim2.new(1, -40, 0, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    closeBtn.Parent = mobInfoWindow
    
    closeBtn.MouseButton1Click:Connect(function()
        mobInfoWindow:Destroy()
        mobInfoWindow = nil
    end)
    
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -10, 1, -50)
    scrollFrame.Position = UDim2.new(0, 5, 0, 45)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.ScrollBarThickness = 5
    scrollFrame.Parent = mobInfoWindow
    
    local yPos = 0
    for mobName, mobData in pairs(mobDatabase) do
        if playerLevel >= mobData.minLevel and playerLevel <= (mobData.maxLevel or 9999) then
            local mobFrame = Instance.new("Frame")
            mobFrame.Size = UDim2.new(1, 0, 0, 60)
            mobFrame.Position = UDim2.new(0, 0, 0, yPos)
            mobFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
            mobFrame.BorderSizePixel = 0
            mobFrame.Parent = scrollFrame
            
            local mobLabel = Instance.new("TextLabel")
            mobLabel.Text = mobName .. " (Lv." .. mobData.minLevel .. "-" .. (mobData.maxLevel or "∞") .. ")"
            mobLabel.Size = UDim2.new(0.7, 0, 0.5, 0)
            mobLabel.Position = UDim2.new(0, 10, 0, 5)
            mobLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            mobLabel.Font = Enum.Font.GothamBold
            mobLabel.TextSize = 14
            mobLabel.TextXAlignment = Enum.TextXAlignment.Left
            mobLabel.Parent = mobFrame
            
            local expLabel = Instance.new("TextLabel")
            expLabel.Text = "EXP: " .. mobData.exp
            expLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
            expLabel.Position = UDim2.new(0.7, 0, 0, 5)
            expLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
            expLabel.Font = Enum.Font.Gotham
            expLabel.TextSize = 12
            expLabel.TextXAlignment = Enum.TextXAlignment.Right
            expLabel.Parent = mobFrame
            
            local typeLabel = Instance.new("TextLabel")
            local mobType = ""
            if mobData.isBoss then mobType = "⚔️ บอส"
            elseif mobData.isElite then mobType = "🌟 เอลิต"
            else mobType = "👤 ปกติ" end
            typeLabel.Text = mobType
            typeLabel.Size = UDim2.new(1, -20, 0.5, 0)
            typeLabel.Position = UDim2.new(0, 10, 0.5, 0)
            typeLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
            typeLabel.Font = Enum.Font.Gotham
            typeLabel.TextSize = 12
            typeLabel.TextXAlignment = Enum.TextXAlignment.Left
            typeLabel.Parent = mobFrame
            
            yPos = yPos + 65
        end
    end
    
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, yPos)
end

-- ==============================================
-- ระบบฟาร์มหลัก (MAIN FARMING LOOP)
-- ==============================================

function startFarmLoop()
    if farmLoop then farmLoop:Disconnect() end
    
    farmLoop = RunService.Heartbeat:Connect(function()
        if not config.farming then return end
        
        -- อัพเดทเวลา
        local elapsed = os.time() - startTime
        local hours = math.floor(elapsed / 3600)
        local minutes = math.floor((elapsed % 3600) / 60)
        local seconds = elapsed % 60
        statusLabels.statusTime.Text = string.format("%02d:%02d:%02d", hours, minutes, seconds)
        
        -- ตรวจจับมอน
        if config.autoDetect then
            if config.scanMode == "รอบตัว" then
                scanForMobsAroundPlayer()
            else
                scanAllMapMobs()
            end
            
            statusLabels.statusScan.Text = config.scanMode
        end
        
        -- ถ้ามีมอนให้ฟาร์ม
        if #detectedMobs > 0 then
            local targetMob = detectedMobs[1]
            statusLabels.statusFarming.Text = targetMob.name
            statusLabels.statusLevel.Text = getPlayerLevel()
            
            -- คำนวณ EXP ต่อชั่วโมง
            local expPerHour = math.floor((totalEXP / elapsed) * 3600)
            statusLabels.statusEXP.Text = formatNumber(expPerHour)
            
            -- เคลื่อนที่และโจมตี
            moveToPosition(targetMob.position)
            
            local hrp = Character.HumanoidRootPart
            if config.mode == "fly" then
                hrp.CFrame = CFrame.new(targetMob.position + Vector3.new(0, config.flyHeight, 0))
            elseif config.mode == "underground" then
                hrp.CFrame = CFrame.new(targetMob.position + Vector3.new(0, config.undergroundDepth, 0))
            end
            
            executeAOEAttack()
            
            -- อัพเดทสถิติ
            statusLabels.statusKills.Text = totalKills
            statusLabels.statusMode.Text = config.mode
            statusLabels.statusWeapon.Text = config.weapon
            
            -- ตรวจสอบเควสต์
            if questInfo.kills >= questInfo.required then
                questInfo.kills = 0
                addLog("เควสต์สำเร็จ! รับเควสต์ใหม่")
            end
        else
            statusLabels.statusFarming.Text = "รอมอน..."
            statusLabels.statusFarming.TextColor3 = Color3.fromRGB(255, 100, 100)
        end
    end)
end

-- ==============================================
-- ฟังก์ชันช่วยเหลือ (HELPER FUNCTIONS)
-- ==============================================

function formatNumber(num)
    if num >= 1000000 then
        return string.format("%.1fM", num/1000000)
    elseif num >= 1000 then
        return string.format("%.1fK", num/1000)
    else
        return tostring(num)
    end
end

-- Anti-AFK
local VirtualUser = game:GetService("VirtualUser")
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
    wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
end)

-- ==============================================
-- เริ่มต้นระบบ (INITIALIZATION)
-- ==============================================

-- เริ่มลูปฟาร์ม
startFarmLoop()

-- ตั้งค่าเริ่มต้น
statusLabels.statusLevel.Text = getPlayerLevel()
addLog("โหลดสคริปต์สำเร็จ!")
addLog("ระดับปัจจุบัน: " .. getPlayerLevel())
addLog("พร้อมฟาร์ม!")

-- โชว์มอนแนะนำเริ่มต้น
local playerLevel = getPlayerLevel()
if playerLevel >= 1700 then
    addLog("🔥 แนะนำฟาร์ม: God's Guard, Shark")
    addLog("⚔️ ใช้ผลไม้ Awakened เพื่อความเร็วสูงสุด")
elseif playerLevel >= 1300 then
    addLog("🚀 แนะนำฟาร์ม: Raider, Mercenary")
    addLog("💎 อัพเกรดดาบและผลไม้ให้สูงสุด")
elseif playerLevel >= 900 then
    addLog("📈 แนะนำฟาร์ม: Forest Pirate, Diamond")
    addLog("⚡ ใช้ AOE Attacks ให้เต็มที่")
end

print("========================================")
print("🎮 BLOX FRUITS AUTO FARM V3 - COMPLETE")
print("✅ โหลดสำเร็จ!")
print("📊 ระดับ: " .. playerLevel)
print("🎯 มอนที่เหมาะ: " .. (detectedMobs[1] and detectedMobs[1].name or "None"))
print("🔍 พบมอน: " .. #detectedMobs .. " ตัว")
print("========================================")
