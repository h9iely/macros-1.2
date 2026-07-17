local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Создание мобильного интерфейса
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MobileMacroRecorder"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Главный контейнер (можно двигать)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 140, 0, 130)
MainFrame.Position = UDim2.new(0.1, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

-- Функция для создания красивых кнопок
local function createButton(text, color, posy, parent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 120, 0, 30)
    btn.Position = UDim2.new(0, 10, 0, posy)
    btn.BackgroundColor3 = color
    btn.Font = Enum.Font.SourceSansBold
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn
    return btn
end

local RecordBtn = createButton("● Запись", Color3.fromRGB(220, 50, 50), 10, MainFrame)
local PlayBtn = createButton("▶ Повтор: ВЫКЛ", Color3.fromRGB(50, 150, 50), 50, MainFrame)
local ClearBtn = createButton("🗑 Сбросить", Color3.fromRGB(100, 100, 100), 90, MainFrame)

-- Переменные макроса
local macroData = {}
local isRecording = false
local isPlaying = false
local recordConnection
local playIndex = 1

-- Функция записи кадра
local function recordFrame()
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("HumanoidRootPart") then
        local hrp = character.HumanoidRootPart
        local hum = character:FindFirstChildOfClass("Humanoid")
        
        -- Сохраняем позицию, поворот и состояние (бег/прыжок/анимация)
        table.insert(macroData, {
            CFrame = hrp.CFrame,
            Velocity = hrp.AssemblyLinearVelocity,
            RotVelocity = hrp.AssemblyAngularVelocity,
            Jump = hum and hum.Jump or false
        })
    end
end

-- Кнопка ЗАПИСИ
RecordBtn.MouseButton1Click:Connect(function()
    if isPlaying then return end -- Нельзя писать во время воспроизведения
    
    isRecording = not isRecording
    if isRecording then
        macroData = {} -- Очищаем старую запись
        RecordBtn.Text = "■ СТОП"
        RecordBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
        
        -- Начинаем записывать каждый кадр физики (примерно 60 раз в секунду)
        recordConnection = RunService.Heartbeat:Connect(recordFrame)
    else
        RecordBtn.Text = "● Запись"
        RecordBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
        if recordConnection then recordConnection:Disconnect() end
    end
end)

-- Кнопка ВОСПРОИЗВЕДЕНИЯ (Цикличный повтор)
PlayBtn.MouseButton1Click:Connect(function()
    if isRecording or #macroData == 0 then return end -- Нечего воспроизводить
    
    isPlaying = not isPlaying
    if isPlaying then
        PlayBtn.Text = "▶ Повтор: ВКЛ"
        PlayBtn.BackgroundColor3 = Color3.fromRGB(50, 220, 50)
        playIndex = 1
        
        -- Отключаем физику, чтобы персонажа не толкало во время макроса
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("HumanoidRootPart") then
            character.HumanoidRootPart.Anchored = true
        end
    else
        PlayBtn.Text = "▶ Повтор: ВЫКЛ"
        PlayBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
        
        -- Возвращаем физику назад
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("HumanoidRootPart") then
            character.HumanoidRootPart.Anchored = false
        end
    end
end)

-- Цикл воспроизведения
RunService.Heartbeat:Connect(function()
    if isPlaying and #macroData > 0 then
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("HumanoidRootPart") then
            local hrp = character.HumanoidRootPart
            local data = macroData[playIndex]
            
            if data then
                -- Телепортируем персонажа по кадрам записи
                hrp.CFrame = data.CFrame
                
                -- Идем к следующему кадру
                playIndex = playIndex + 1
                if playIndex > #macroData then
                    playIndex = 1 -- Зацикливаем повторение действий
                end
            end
        end
    end
end)

-- Кнопка СБРОСА
ClearBtn.MouseButton1Click:Connect(function()
    if isRecording or isPlaying then return end
    macroData = {}
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Макрос",
        Text = "Запись успешно стерта!",
        Duration = 2
    })
end)
