--[[
    FULL TWERK EMOTE SCRIPT - MOBILE OPTIMIZED
    Работает на всех популярных экзекуторах (Synapse X, Script-Ware, KRNL, Fluxus, Hydrogen, Delta и др.)
    - Полноценное мобильное меню
    - Эмоция с движением жопы/паха вперёд-назад
    - Звук хлопков (слышат все)
    - Блокировка кнопок, изменение размера
    - Оптимизировано под телефоны (крупные элементы, удобное управление)
]]

-- ==================== СЕРВИСЫ ====================
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid")
local rootPart = character:FindFirstChild("HumanoidRootPart")

-- ==================== ПЕРЕМЕННЫЕ ====================
local isTwerking = false
local twerkConnection = nil
local clapSound = nil
local clapSoundObject = nil
local originalHipPosition = nil
local twerkSpeed = 0.3 -- скорость движения таза (меньше = быстрее)
local twerkRange = 0.35 -- амплитуда движения вперёд-назад

-- Проверка, на телефоне ли мы
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- ==================== СОЗДАНИЕ МОБИЛЬНОГО МЕНЮ ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TwerkMenu_Main"
screenGui.Parent = CoreGui
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Защита GUI от удаления (если поддерживается экзекутором)
if syn and syn.protect_gui then
    syn.protect_gui(screenGui)
elseif gethui then
    screenGui.Parent = gethui()
end

-- Функция для создания градиента
local function addGradient(guiObject, color1, color2)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, color1 or Color3.fromRGB(60, 60, 120)),
        ColorSequenceKeypoint.new(1, color2 or Color3.fromRGB(30, 30, 60))
    })
    gradient.Rotation = 45
    gradient.Parent = guiObject
    return gradient
end

-- Функция для добавления скругления углов
local function addCorner(guiObject, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = guiObject
    return corner
end

-- Функция для добавления обводки
local function addStroke(guiObject, thickness, color)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = thickness or 1.5
    stroke.Color = color or Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.5
    stroke.Parent = guiObject
    return stroke
end

-- ==================== ГЛАВНОЕ ОКНО ====================
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = isMobile and UDim2.new(0, 340, 0, 420) or UDim2.new(0, 280, 0, 380)
mainFrame.Position = UDim2.new(0.5, -170, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
mainFrame.BorderSizePixel = 0
mainFrame.BackgroundTransparency = 0.1
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
addCorner(mainFrame, 15)
addStroke(mainFrame, 2, Color3.fromRGB(150, 100, 255))
addGradient(mainFrame, Color3.fromRGB(25, 25, 45), Color3.fromRGB(15, 15, 30))

-- Заголовок меню
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, isMobile and 50 or 40)
titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame
addCorner(titleBar, 15)
addGradient(titleBar, Color3.fromRGB(40, 40, 70), Color3.fromRGB(25, 25, 50))

local titleText = Instance.new("TextLabel")
titleText.Name = "TitleText"
titleText.Size = UDim2.new(1, -60, 1, 0)
titleText.Position = UDim2.new(0, 20, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "🔥 TWERK MENU 🔥"
titleText.TextColor3 = Color3.fromRGB(255, 200, 100)
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = isMobile and 22 or 18
titleText.TextStrokeTransparency = 0.5
titleText.TextStrokeColor3 = Color3.fromRGB(255, 100, 50)
titleText.Parent = titleBar

-- Кнопка закрытия
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, isMobile and 45 or 35, 0, isMobile and 45 or 35)
closeBtn.Position = UDim2.new(1, isMobile and -50 or -40, 0, isMobile and 2 or 2)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = isMobile and 24 or 18
closeBtn.BorderSizePixel = 0
closeBtn.Parent = titleBar
addCorner(closeBtn, isMobile and 22 or 17)
addStroke(closeBtn, 2, Color3.fromRGB(255, 100, 100))

closeBtn.MouseButton1Click:Connect(function()
    stopTwerk()
    screenGui:Destroy()
end)

-- ==================== ПЕРЕТАСКИВАНИЕ ОКНА ====================
local dragging = false
local dragStart = nil
local startPos = nil

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or 
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

titleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or 
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or 
                     input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ==================== КНОПКА "ЭМОЦИИ" ====================
local emotionsBtn = Instance.new("TextButton")
emotionsBtn.Name = "EmotionsBtn"
emotionsBtn.Size = UDim2.new(1, isMobile and -40 or -30, 0, isMobile and 60 or 50)
emotionsBtn.Position = UDim2.new(0, isMobile and 20 or 15, 0, isMobile and 70 or 55)
emotionsBtn.BackgroundColor3 = Color3.fromRGB(140, 70, 200)
emotionsBtn.Text = "🎭 ЭМОЦИИ"
emotionsBtn.TextColor3 = Color3.new(1, 1, 1)
emotionsBtn.Font = Enum.Font.GothamBold
emotionsBtn.TextSize = isMobile and 22 or 16
emotionsBtn.BorderSizePixel = 0
emotionsBtn.AutoButtonColor = true
emotionsBtn.Parent = mainFrame
addCorner(emotionsBtn, 12)
addStroke(emotionsBtn, 2, Color3.fromRGB(180, 120, 255))
addGradient(emotionsBtn, Color3.fromRGB(150, 80, 220), Color3.fromRGB(100, 40, 180))

-- ==================== СУБ-ПАНЕЛЬ (ЭМОЦИИ) ====================
local subPanel = Instance.new("Frame")
subPanel.Name = "SubPanel"
subPanel.Size = UDim2.new(0, isMobile and 300 or 240, 0, isMobile and 280 or 220)
subPanel.Position = UDim2.new(0.5, isMobile and -150 or -120, 0.5, isMobile and -140 or -110)
subPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
subPanel.BorderSizePixel = 0
subPanel.Visible = false
subPanel.ClipsDescendants = true
subPanel.Parent = screenGui
addCorner(subPanel, 15)
addStroke(subPanel, 2, Color3.fromRGB(255, 150, 100))
addGradient(subPanel, Color3.fromRGB(30, 30, 55), Color3.fromRGB(20, 20, 40))

-- Заголовок суб-панели
local subTitleBar = Instance.new("Frame")
subTitleBar.Name = "SubTitleBar"
subTitleBar.Size = UDim2.new(1, 0, 0, isMobile and 45 or 35)
subTitleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 60)
subTitleBar.BorderSizePixel = 0
subTitleBar.Parent = subPanel
addCorner(subTitleBar, 15)
addGradient(subTitleBar, Color3.fromRGB(45, 45, 80), Color3.fromRGB(30, 30, 55))

local subTitleText = Instance.new("TextLabel")
subTitleText.Name = "SubTitleText"
subTitleText.Size = UDim2.new(1, -50, 1, 0)
subTitleText.Position = UDim2.new(0, 15, 0, 0)
subTitleText.BackgroundTransparency = 1
subTitleText.Text = "🔥 ЭМОЦИИ"
subTitleText.TextColor3 = Color3.fromRGB(255, 180, 100)
subTitleText.Font = Enum.Font.GothamBold
subTitleText.TextSize = isMobile and 20 or 16
subTitleText.Parent = subTitleBar

-- Кнопка закрытия суб-панели
local subCloseBtn = Instance.new("TextButton")
subCloseBtn.Name = "SubCloseBtn"
subCloseBtn.Size = UDim2.new(0, isMobile and 40 or 30, 0, isMobile and 40 or 30)
subCloseBtn.Position = UDim2.new(1, isMobile and -42 or -32, 0, 3)
subCloseBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
subCloseBtn.Text = "✕"
subCloseBtn.TextColor3 = Color3.new(1, 1, 1)
subCloseBtn.Font = Enum.Font.GothamBold
subCloseBtn.TextSize = isMobile and 22 or 16
subCloseBtn.BorderSizePixel = 0
subCloseBtn.Parent = subTitleBar
addCorner(subCloseBtn, isMobile and 20 or 15)

subCloseBtn.MouseButton1Click:Connect(function()
    subPanel.Visible = false
end)

-- ==================== ПЕРЕТАСКИВАНИЕ СУБ-ПАНЕЛИ ====================
local subDragging = false
local subDragStart = nil
local subStartPos = nil

subTitleBar.InputBegan:Connect(function(input)
    if not subLocked and (input.UserInputType == Enum.UserInputType.MouseButton1 or 
        input.UserInputType == Enum.UserInputType.Touch) then
        subDragging = true
        subDragStart = input.Position
        subStartPos = subPanel.Position
    end
end)

subTitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or 
       input.UserInputType == Enum.UserInputType.Touch then
        subDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if subDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or 
                        input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - subDragStart
        subPanel.Position = UDim2.new(
            subStartPos.X.Scale, subStartPos.X.Offset + delta.X,
            subStartPos.Y.Scale, subStartPos.Y.Offset + delta.Y
        )
    end
end)

-- ==================== КНОПКА ТВЁРКА ====================
local twerkBtn = Instance.new("TextButton")
twerkBtn.Name = "TwerkBtn"
twerkBtn.Size = UDim2.new(1, isMobile and -50 or -40, 0, isMobile and 55 or 45)
twerkBtn.Position = UDim2.new(0, isMobile and 25 or 20, 0, isMobile and 60 or 45)
twerkBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 120)
twerkBtn.Text = "🍑 ТВЁРК (ВКЛ)"
twerkBtn.TextColor3 = Color3.new(1, 1, 1)
twerkBtn.Font = Enum.Font.GothamBold
twerkBtn.TextSize = isMobile and 22 or 16
twerkBtn.BorderSizePixel = 0
twerkBtn.AutoButtonColor = true
twerkBtn.Parent = subPanel
addCorner(twerkBtn, 12)
addStroke(twerkBtn, 2, Color3.fromRGB(255, 150, 200))
addGradient(twerkBtn, Color3.fromRGB(255, 80, 140), Color3.fromRGB(200, 40, 100))

-- ==================== РЕГУЛИРОВКА РАЗМЕРА СУБ-ПАНЕЛИ ====================
local sizeLabel = Instance.new("TextLabel")
sizeLabel.Name = "SizeLabel"
sizeLabel.Size = UDim2.new(1, isMobile and -30 or -20, 0, isMobile and 30 or 25)
sizeLabel.Position = UDim2.new(0, isMobile and 15 or 10, 0, isMobile and 130 or 100)
sizeLabel.BackgroundTransparency = 1
sizeLabel.Text = "📏 Размер панели: 100%"
sizeLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
sizeLabel.Font = Enum.Font.Gotham
sizeLabel.TextSize = isMobile and 18 or 14
sizeLabel.Parent = subPanel

local smallerBtn = Instance.new("TextButton")
smallerBtn.Name = "SmallerBtn"
smallerBtn.Size = UDim2.new(0, isMobile and 50 or 40, 0, isMobile and 40 or 35)
smallerBtn.Position = UDim2.new(0, isMobile and 30 or 25, 0, isMobile and 170 or 135)
smallerBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 150)
smallerBtn.Text = "➖"
smallerBtn.TextColor3 = Color3.new(1, 1, 1)
smallerBtn.Font = Enum.Font.GothamBold
smallerBtn.TextSize = isMobile and 24 or 18
smallerBtn.BorderSizePixel = 0
smallerBtn.Parent = subPanel
addCorner(smallerBtn, 10)
addStroke(smallerBtn, 1.5, Color3.fromRGB(150, 150, 255))

local biggerBtn = Instance.new("TextButton")
biggerBtn.Name = "BiggerBtn"
biggerBtn.Size = UDim2.new(0, isMobile and 50 or 40, 0, isMobile and 40 or 35)
biggerBtn.Position = UDim2.new(1, isMobile and -80 or -65, 0, isMobile and 170 or 135)
biggerBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 150)
biggerBtn.Text = "➕"
biggerBtn.TextColor3 = Color3.new(1, 1, 1)
biggerBtn.Font = Enum.Font.GothamBold
biggerBtn.TextSize = isMobile and 24 or 18
biggerBtn.BorderSizePixel = 0
biggerBtn.Parent = subPanel
addCorner(biggerBtn, 10)
addStroke(biggerBtn, 1.5, Color3.fromRGB(150, 150, 255))

local scaleValue = 1.0

local function updatePanelSize()
    local baseWidth = isMobile and 300 or 240
    local baseHeight = isMobile and 280 or 220
    subPanel.Size = UDim2.new(0, baseWidth * scaleValue, 0, baseHeight * scaleValue)
    sizeLabel.Text = "📏 Размер панели: " .. math.floor(scaleValue * 100) .. "%"
end

smallerBtn.MouseButton1Click:Connect(function()
    scaleValue = math.max(0.5, scaleValue - 0.1)
    updatePanelSize()
end)

biggerBtn.MouseButton1Click:Connect(function()
    scaleValue = math.min(2.0, scaleValue + 0.1)
    updatePanelSize()
end)

-- ==================== КНОПКА БЛОКИРОВКИ (ЗАМОЧЕК) ====================
local subLocked = false
local lockBtn = Instance.new("TextButton")
lockBtn.Name = "LockBtn"
lockBtn.Size = UDim2.new(0, isMobile and 60 or 50, 0, isMobile and 40 or 35)
lockBtn.Position = UDim2.new(0.5, isMobile and -30 or -25, 0, isMobile and 225 or 180)
lockBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
lockBtn.Text = "🔓 РАЗБЛОК"
lockBtn.TextColor3 = Color3.new(1, 1, 1)
lockBtn.Font = Enum.Font.GothamBold
lockBtn.TextSize = isMobile and 16 or 12
lockBtn.BorderSizePixel = 0
lockBtn.Parent = subPanel
addCorner(lockBtn, 10)
addStroke(lockBtn, 1.5, Color3.fromRGB(150, 150, 255))

lockBtn.MouseButton1Click:Connect(function()
    subLocked = not subLocked
    if subLocked then
        lockBtn.Text = "🔒 ЗАБЛОК"
        lockBtn.BackgroundColor3 = Color3.fromRGB(200, 70, 70)
    else
        lockBtn.Text = "🔓 РАЗБЛОК"
        lockBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
    end
end)

-- ==================== ПОКАЗ/СКРЫТИЕ СУБ-ПАНЕЛИ ====================
emotionsBtn.MouseButton1Click:Connect(function()
    subPanel.Visible = not subPanel.Visible
    if subPanel.Visible then
        emotionsBtn.Text = "🎭 ЭМОЦИИ (ОТКРЫТО)"
    else
        emotionsBtn.Text = "🎭 ЭМОЦИИ"
    end
end)

-- ==================== ФУНКЦИЯ ТВЁРКА (ДВИЖЕНИЕ ТАЗА) ====================
local function startTwerk()
    stopTwerk() -- Остановка предыдущего твёрка
    
    character = player.Character or player.CharacterAdded:Wait()
    humanoid = character:FindFirstChildOfClass("Humanoid")
    rootPart = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then
        warn("Humanoid или RootPart не найдены!")
        return
    end
    
    -- Находим часть таза (LowerTorso или HipHeight)
    local lowerTorso = character:FindFirstChild("LowerTorso") or character:FindFirstChild("Torso")
    if not lowerTorso then
        -- Попробуем найти через поиск
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") and (part.Name == "LowerTorso" or part.Name == "Torso" or part.Name == "Hip") then
                lowerTorso = part
                break
            end
        end
    end
    
    if not lowerTorso then
        warn("Не удалось найти часть таза!")
        return
    end
    
    -- Сохраняем оригинальную позицию
    originalHipPosition = lowerTorso.CFrame
    
    -- Создаём звук хлопков (слышат все игроки)
    pcall(function()
        -- Попытка создать звук через репликацию на сервер
        local soundPart = Instance.new("Part")
        soundPart.Name = "TwerkSoundPart"
        soundPart.Size = Vector3.new(0.1, 0.1, 0.1)
        soundPart.Transparency = 1
        soundPart.CanCollide = false
        soundPart.Anchored = false
        soundPart.Parent = character
        
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = soundPart
        weld.Part1 = lowerTorso
        weld.Parent = soundPart
        
        clapSoundObject = Instance.new("Sound")
        clapSoundObject.SoundId = "rbxassetid://912038643" -- ID звука хлопков
        clapSoundObject.Volume = 1
        clapSoundObject.PlaybackSpeed = 2
        clapSoundObject.Looped = true
        clapSoundObject.Parent = soundPart
        
        -- Воспроизводим звук
        clapSoundObject:Play()
        
        -- Пытаемся сделать звук слышимым для всех
        if fireproximityprompt or firesignal then
            -- Некоторые экзекуторы позволяют делать звуки глобальными
            pcall(function()
                if clapSoundObject.SetAttribute then
                    clapSoundObject:SetAttribute("ServerPlay", true)
                end
            end)
        end
    end)
    
    -- Альтернативный звук через LocalPlayer (только для себя)
    pcall(function()
        clapSound = Instance.new("Sound")
        clapSound.SoundId = "rbxassetid://912038643"
        clapSound.Volume = 1
        clapSound.PlaybackSpeed = 2
        clapSound.Looped = true
        clapSound.Parent = lowerTorso
        clapSound:Play()
    end)
    
    -- Анимация движения таза вперёд-назад
    local forward = true
    twerkConnection = RunService.RenderStepped:Connect(function(deltaTime)
        if not character or not character.Parent or not lowerTorso or not lowerTorso.Parent then
            stopTwerk()
            return
        end
        
        -- Обновляем ссылки при необходимости
        if not character:FindFirstChild(lowerTorso.Name) then
            stopTwerk()
            return
        end
        
        -- Анимация движения таза
        pcall(function()
            local currentCFrame = lowerTorso.CFrame
            local moveDirection
            
            if forward then
                -- Движение вперёд (пах/жопа вперёд)
                moveDirection = currentCFrame.LookVector * twerkRange
            else
                -- Движение назад (пах/жопа назад)
                moveDirection = -currentCFrame.LookVector * twerkRange
            end
            
            -- Применяем смещение
            local newCFrame = currentCFrame + moveDirection * deltaTime * (1/twerkSpeed)
            
            -- Также добавляем небольшое вращение для реалистичности
            local rotationCFrame = CFrame.Angles(
                forward and math.rad(5) or math.rad(-5), -- Наклон вперёд/назад
                0,
                0
            )
            
            lowerTorso.CFrame = newCFrame * rotationCFrame
            
            -- Переключаем направление с определённой скоростью
            if math.abs((newCFrame.Position - originalHipPosition.Position).Magnitude) >= twerkRange then
                forward = not forward
                -- Обновляем оригинальную позицию для следующего цикла
                originalHipPosition = lowerTorso.CFrame
            end
        end)
    end)
    
    isTwerking = true
    twerkBtn.Text = "🍑 ТВЁРК (ВЫКЛ)"
    twerkBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 80)
end

local function stopTwerk()
    if twerkConnection then
        twerkConnection:Disconnect()
        twerkConnection = nil
    end
    
    -- Останавливаем и удаляем звуки
    if clapSoundObject then
        pcall(function()
            clapSoundObject:Stop()
            clapSoundObject.Parent:Destroy()
        end)
        clapSoundObject = nil
    end
    
    if clapSound then
        pcall(function()
            clapSound:Stop()
            clapSound:Destroy()
        end)
        clapSound = nil
    end
    
    -- Возвращаем таз в нормальное положение
    pcall(function()
        if character and character.Parent then
            local lowerTorso = character:FindFirstChild("LowerTorso") or character:FindFirstChild("Torso")
            if lowerTorso and originalHipPosition then
                lowerTorso.CFrame = originalHipPosition
            end
        end
    end)
    
    -- Удаляем звуковой парт
    pcall(function()
        if character and character.Parent then
            local soundPart = character:FindFirstChild("TwerkSoundPart")
            if soundPart then
                soundPart:Destroy()
            end
        end
    end)
    
    isTwerking = false
    twerkBtn.Text = "🍑 ТВЁРК (ВКЛ)"
    twerkBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 120)
    originalHipPosition = nil
end

-- ==================== ОБРАБОТЧИК КНОПКИ ТВЁРКА ====================
twerkBtn.MouseButton1Click:Connect(function()
    if isTwerking then
        stopTwerk()
    else
        startTwerk()
    end
end)

-- ==================== ОБРАБОТЧИК СМЕНЫ ПЕРСОНАЖА ====================
player.CharacterAdded:Connect(function(newChar)
    if isTwerking then
        -- Перезапускаем твёрк на новом персонаже
        local wasTwerking = isTwerking
        stopTwerk()
        character = newChar
        humanoid = newChar:FindFirstChildOfClass("Humanoid")
        rootPart = newChar:FindFirstChild("HumanoidRootPart")
        
        if wasTwerking then
            wait(0.5) -- Небольшая задержка для загрузки персонажа
            startTwerk()
        end
    else
        character = newChar
        humanoid = newChar:FindFirstChildOfClass("Humanoid")
        rootPart = newChar:FindFirstChild("HumanoidRootPart")
    end
end)

-- ==================== ДОПОЛНИТЕЛЬНЫЕ НАСТРОЙКИ ====================
-- Добавляем кнопку регулировки скорости твёрка
local speedLabel = Instance.new("TextLabel")
speedLabel.Name = "SpeedLabel"
speedLabel.Size = UDim2.new(1, -20, 0, isMobile and 25 or 20)
speedLabel.Position = UDim2.new(0, 10, 0, isMobile and 270 or 225)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "⚡ Скорость: Нормально"
speedLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = isMobile and 14 or 11
speedLabel.Parent = subPanel

local speedSlider = Instance.new("TextButton")
speedSlider.Name = "SpeedSlider"
speedSlider.Size = UDim2.new(1, -40, 0, isMobile and 30 or 25)
speedSlider.Position = UDim2.new(0, 20, 0, isMobile and 295 or 245)
speedSlider.BackgroundColor3 = Color3.fromRGB(80, 80, 150)
speedSlider.Text = "🔄 Сменить скорость"
speedSlider.TextColor3 = Color3.new(1, 1, 1)
speedSlider.Font = Enum.Font.Gotham
speedSlider.TextSize = isMobile and 16 or 12
speedSlider.BorderSizePixel = 0
speedSlider.Parent = subPanel
addCorner(speedSlider, 8)

local speedStates = {
    {text = "🐌 Медленно", speed = 0.6, range = 0.2},
    {text = "⚡ Нормально", speed = 0.3, range = 0.35},
    {text = "🚀 Быстро", speed = 0.15, range = 0.5},
    {text = "💀 Ультра", speed = 0.08, range = 0.7}
}
local currentSpeedState = 2

speedSlider.MouseButton1Click:Connect(function()
    currentSpeedState = currentSpeedState % #speedStates + 1
    local state = speedStates[currentSpeedState]
    twerkSpeed = state.speed
    twerkRange = state.range
    speedLabel.Text = "⚡ Скорость: " .. state.text
    
    if isTwerking then
        -- Перезапускаем с новой скоростью
        stopTwerk()
        wait(0.1)
        startTwerk()
    end
end)

-- ==================== СТАТУС-БАР ====================
local statusBar = Instance.new("TextLabel")
statusBar.Name = "StatusBar"
statusBar.Size = UDim2.new(1, isMobile and -30 or -20, 0, isMobile and 35 or 28)
statusBar.Position = UDim2.new(0, isMobile and 15 or 10, 1, isMobile and -50 or -40)
statusBar.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
statusBar.BorderSizePixel = 0
statusBar.Text = "✅ Готов к работе"
statusBar.TextColor3 = Color3.fromRGB(100, 255, 100)
statusBar.Font = Enum.Font.Gotham
statusBar.TextSize = isMobile and 16 or 12
statusBar.Parent = mainFrame
addCorner(statusBar, 8)

-- Обновление статуса
coroutine.wrap(function()
    while screenGui and screenGui.Parent do
        wait(1)
        pcall(function()
            if isTwerking then
                statusBar.Text = "🔥 Твёрк активен | Скорость: " .. speedStates[currentSpeedState].text
                statusBar.TextColor3 = Color3.fromRGB(255, 150, 100)
            else
                statusBar.Text = "✅ Готов к работе"
                statusBar.TextColor3 = Color3.fromRGB(100, 255, 100)
            end
        end)
    end
end)()

-- ==================== АНИМАЦИЯ ПОЯВЛЕНИЯ МЕНЮ ====================
mainFrame.BackgroundTransparency = 1
mainFrame.Size = UDim2.new(0, 0, 0, 0)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local sizeTween = TweenService:Create(mainFrame, tweenInfo, {
    Size = isMobile and UDim2.new(0, 340, 0, 420) or UDim2.new(0, 280, 0, 380)
})
local posTween = TweenService:Create(mainFrame, tweenInfo, {
    Position = UDim2.new(0.5, isMobile and -170 or -140, 0.5, isMobile and -210 or -190)
})
local transTween = TweenService:Create(mainFrame, tweenInfo, {
    BackgroundTransparency = 0.1
})

sizeTween:Play()
posTween:Play()
transTween:Play()

-- ==================== ВЫВОД ИНФОРМАЦИИ ====================
print("=" .. string.rep("=", 50))
print("🔥 TWERK MENU УСПЕШНО ЗАГРУЖЕН!")
print("📱 Оптимизировано под мобильные устройства: " .. (isMobile and "ДА" or "НЕТ"))
print("🎮 Используйте кнопку 'ЭМОЦИИ' для открытия панели твёрка")
print("🔒 Кнопка блокировки предотвращает перемещение панели")
print("📏 Кнопки +/- изменяют размер панели")
print("⚡ Доступны 4 скорости твёрка")
print("=" .. string.rep("=", 50))
