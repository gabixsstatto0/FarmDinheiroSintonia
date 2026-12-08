-- language: Lua, file: auto_farm_sintonia_v13.lua, runtime: Delta Executor (Roblox)
-- Auto Farm Sintonia RP: Server Hop infinito até achar vaga + Anti-Gameplay Paused.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local GUI_NAME = "Sintonia_AutoFarm"
local running = false

-- Seu link do GitHub
local RAW_URL = "https://raw.githubusercontent.com/gabixsstatto0/FarmDinheiroSintonia/refs/heads/main/script.lua"

local COORD_BANCO   = Vector3.new(-637,  108, -2673)
local COORD_CASSINO = Vector3.new(-1359, 130, -4026) 

if _G.__sintonia_farm then
    pcall(function()
        _G.__sintonia_farm.running = false
        if _G.__sintonia_farm.gui then _G.__sintonia_farm.gui:Destroy() end
    end)
end
_G.__sintonia_farm = { gui = nil, running = false }

-- ============================================================
-- UI (Glassmorphism)
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
pcall(function() ScreenGui.Parent = gethui() end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
_G.__sintonia_farm.gui = ScreenGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 380, 0, 200)
Main.Position = UDim2.new(0.5, -190, 0.5, -100)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Main.BackgroundTransparency = 0.3
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Active = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)

local mainStroke = Instance.new("UIStroke", Main)
mainStroke.Color = Color3.fromRGB(255, 255, 255)
mainStroke.Transparency = 0.7
mainStroke.Thickness = 1.5
local strokeGradient = Instance.new("UIGradient", mainStroke)
strokeGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 120, 120)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})
strokeGradient.Rotation = 90

local AvatarFrame = Instance.new("Frame")
AvatarFrame.Size = UDim2.new(0, 45, 0, 45)
AvatarFrame.Position = UDim2.new(0, 20, 0, 20)
AvatarFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
AvatarFrame.Parent = Main
Instance.new("UICorner", AvatarFrame).CornerRadius = UDim.new(1, 0)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(1, -2, 1, -2)
AvatarImg.Position = UDim2.new(0, 1, 0, 1)
AvatarImg.BackgroundTransparency = 1
AvatarImg.Image = "rbxthumb://type=AvatarHeadShot&id="..LocalPlayer.UserId.."&w=150&h=150"
AvatarImg.Parent = AvatarFrame
Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1, 0)

local NameLbl = Instance.new("TextLabel")
NameLbl.Size = UDim2.new(1, -120, 0, 20)
NameLbl.Position = UDim2.new(0, 75, 0, 24)
NameLbl.BackgroundTransparency = 1
NameLbl.Text = LocalPlayer.DisplayName
NameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
NameLbl.Font = Enum.Font.GothamMedium
NameLbl.TextSize = 15
NameLbl.TextXAlignment = Enum.TextXAlignment.Left
NameLbl.Parent = Main

local SubLbl = Instance.new("TextLabel")
SubLbl.Size = UDim2.new(1, -120, 0, 15)
SubLbl.Position = UDim2.new(0, 75, 0, 44)
SubLbl.BackgroundTransparency = 1
SubLbl.Text = "Auto Farm Sintonia (v13)"
SubLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
SubLbl.Font = Enum.Font.Gotham
SubLbl.TextSize = 11
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.Parent = Main

local ToggleText = Instance.new("TextLabel")
ToggleText.Size = UDim2.new(0, 80, 0, 20)
ToggleText.Position = UDim2.new(1, -135, 0, 32)
ToggleText.BackgroundTransparency = 1
ToggleText.Text = "Iniciar Farm"
ToggleText.TextColor3 = Color3.fromRGB(200, 200, 200)
ToggleText.TextTransparency = 0.4
ToggleText.Font = Enum.Font.GothamMedium
ToggleText.TextSize = 11
ToggleText.TextXAlignment = Enum.TextXAlignment.Right
ToggleText.Parent = Main

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 22, 0, 22)
ToggleBtn.Position = UDim2.new(1, -42, 0, 31)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
ToggleBtn.BackgroundTransparency = 0.2
ToggleBtn.Text = ""
ToggleBtn.AutoButtonColor = false
ToggleBtn.ClipsDescendants = true
ToggleBtn.Parent = Main
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local baseStroke = Instance.new("UIStroke", ToggleBtn)
baseStroke.Color = Color3.fromRGB(255, 255, 255)
baseStroke.Transparency = 0.5
baseStroke.Thickness = 1

local FillFrame = Instance.new("Frame")
FillFrame.Size = UDim2.new(1, 0, 1, 0)
FillFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FillFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
FillFrame.BackgroundColor3 = Color3.fromRGB(60, 220, 130)
FillFrame.BorderSizePixel = 0
FillFrame.Parent = ToggleBtn
Instance.new("UICorner", FillFrame).CornerRadius = UDim.new(1, 0)

local FillScale = Instance.new("UIScale")
FillScale.Parent = FillFrame
FillScale.Scale = 0

local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(0.9, 0, 0, 1)
Divider.Position = UDim2.new(0.05, 0, 0, 80)
Divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Divider.BackgroundTransparency = 0.8
Divider.BorderSizePixel = 0
Divider.Parent = Main

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -40, 0, 40)
StatusLbl.Position = UDim2.new(0, 20, 0, 100)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "Aguardando ativação..."
StatusLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.TextSize = 12
StatusLbl.TextWrapped = true
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.Parent = Main

local dragging, dragStart, startPos
Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = Main.Position
    end
end)
Main.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local function updateStatus(text, color)
    StatusLbl.Text = text
    StatusLbl.TextColor3 = color or Color3.fromRGB(200, 200, 200)
end

-- ============================================================
-- LÓGICA DO FARM E ANTI-PAUSE
-- ============================================================

local function isPaused()
    local coreGui = game:GetService("CoreGui")
    local promptGui = coreGui:FindFirstChild("RobloxPromptGui")
    if promptGui then
        local overlay = promptGui:FindFirstChild("promptOverlay")
        if overlay then return overlay.Enabled end
    end
    return false
end

local function waitForUnpause()
    local timeout = tick() + 10
    while isPaused() and tick() < timeout do
        task.wait(0.1)
    end
    task.wait(0.5) -- Buffer para o personagem carregar
end

local function getSafeCFrame(targetPos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character}
    
    local rayOrigin = targetPos + Vector3.new(0, 10, 0)
    local rayDirection = Vector3.new(0, -50, 0)
    local result = workspace:Raycast(rayOrigin, rayDirection, params)
    
    if result then
        return CFrame.new(result.Position + Vector3.new(0, 3, 0))
    else
        return CFrame.new(targetPos + Vector3.new(0, 3, 0))
    end
end

local function sitAndMove(targetPos, useTween)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    
    if not hrp or not hum or hum.Health <= 0 then return false end

    hum.Sit = true
    task.wait(0.15)

    local targetCF = getSafeCFrame(targetPos)

    if useTween then
        local proxy = Instance.new("CFrameValue")
        proxy.Value = hrp.CFrame
        local tween = TweenService:Create(proxy, TweenInfo.new(0.15, Enum.EasingStyle.Linear), {Value = targetCF})
        
        local conn = RunService.Heartbeat:Connect(function()
            if hrp and hrp.Parent then
                hrp.CFrame = proxy.Value
                hrp.Velocity = Vector3.zero
            end
        end)
        
        tween:Play()
        tween.Completed:Wait()
        conn:Disconnect()
        proxy:Destroy()
    else
        hrp.CFrame = targetCF
        hrp.Velocity = Vector3.zero
    end

    task.wait(0.15)
    hum.Sit = false
    task.wait(0.1)
    return true
end

local function getMoneyPrompts()
    local prompts = {}
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return prompts end

    local playerPos = hrp.Position

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.ObjectText:lower():find("dinheiro") then
            if obj.Enabled and obj.Parent and obj.Parent:IsA("BasePart") then
                local dist = (obj.Parent.Position - playerPos).Magnitude
                if dist < 500 then
                    table.insert(prompts, obj)
                end
            end
        end
    end
    return prompts
end

local function processLocation(locationName, startPos)
    updateStatus("TP para " .. locationName .. "...", Color3.fromRGB(255, 200, 50))
    
    local moved = sitAndMove(startPos, false)
    if not moved then return false end

    -- ESPERA O GAMEPLAY PAUSED SUMIR
    updateStatus("Aguardando carregar...", Color3.fromRGB(255, 200, 50))
    waitForUnpause()

    updateStatus("Checando dinheiro...", Color3.fromRGB(255, 200, 50))
    
    local startTime = tick()
    local prompts = {}
    
    while tick() - startTime < 2 do
        prompts = getMoneyPrompts()
        if #prompts > 0 then break end
        task.wait(0.1)
    end

    if #prompts == 0 then
        updateStatus("Nenhum visível.", Color3.fromRGB(255, 100, 100))
        return false
    end

    updateStatus("Coletando " .. #prompts .. " sacos...", Color3.fromRGB(100, 200, 255))
    
    for i, prompt in ipairs(prompts) do
        if not _G.__sintonia_farm.running then break end
        
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return false end

        if prompt and prompt.Parent and prompt.Enabled then
            updateStatus("Coletando " .. i .. "/" .. #prompts, Color3.fromRGB(100, 200, 255))
            
            local movedToPrompt = sitAndMove(prompt.Parent.Position, true)
            if not movedToPrompt then return false end
            
            -- Garante que não está pausado antes de clicar
            waitForUnpause()

            if fireproximityprompt then
                pcall(function() fireproximityprompt(prompt) end)
            else
                pcall(function()
                    prompt:InputHoldBegin()
                    task.wait(prompt.HoldDuration > 0 and prompt.HoldDuration or 0.1)
                    prompt:InputHoldEnd()
                end)
            end

            local startCollect = tick()
            local collected = false
            
            while tick() - startCollect < 6 do
                if not prompt.Parent or not prompt.Enabled then
                    collected = true
                    break
                end
                task.wait(0.1)
            end

            if not collected then
                updateStatus("Sem policiais!", Color3.fromRGB(255, 100, 100))
                return false
            end
        end
    end

    updateStatus("Sucesso em " .. locationName, Color3.fromRGB(60, 220, 130))
    return true
end

-- SERVER HOP INFINITO (Tenta até conseguir)
local function serverHop()
    updateStatus("Buscando servidor...", Color3.fromRGB(255, 100, 100))
    
    if queue_on_teleport then
        pcall(function()
            queue_on_teleport('loadstring(game:HttpGet("' .. RAW_URL .. '", true))()')
        end)
    end

    local success = false
    while not success do
        local fetchSuccess, data = pcall(function()
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"
            return HttpService:JSONDecode(game:HttpGet(url))
        end)

        if fetchSuccess and data and data.data then
            for _, srv in ipairs(data.data) do
                -- Só tenta server com vaga e que não seja o atual
                if srv.id ~= game.JobId and srv.playing < srv.maxPlayers and srv.playing > 5 then
                    updateStatus("Tentando server (" .. srv.playing .. " players)", Color3.fromRGB(255, 200, 50))
                    
                    local tpSuccess = pcall(function()
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
                    end)
                    
                    if tpSuccess then
                        success = true
                        break
                    else
                        -- Se o tp falhar (server encheu no meio do caminho), continua o loop
                        updateStatus("Cheio. Tentando outro...", Color3.fromRGB(255, 100, 100))
                        task.wait(0.5)
                    end
                end
            end
        end
        
        if not success then
            updateStatus("Servidores cheios. Tentando de novo...", Color3.fromRGB(255, 100, 100))
            task.wait(2)
        end
    end
end

local function startFarm()
    if running then return end
    running = true
    _G.__sintonia_farm.running = true

    task.spawn(function()
        while running do
            local cassinoSuccess = processLocation("Cassino", COORD_CASSINO)
            if not running then break end
            
            local bancoSuccess = processLocation("Banco", COORD_BANCO)
            if not running then break end
            
            updateStatus("Farm finalizado! Trocando...", Color3.fromRGB(60, 220, 130))
            task.wait(2)
            serverHop()
            break 
        end
    end)
end

local function stopFarm()
    running = false
    _G.__sintonia_farm.running = false
    updateStatus("Farm Parado.", Color3.fromRGB(200, 200, 200))
end

ToggleBtn.MouseButton1Click:Connect(function()
    if running then
        stopFarm()
        TweenService:Create(FillScale, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0}):Play()
        TweenService:Create(baseStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(255, 255, 255), Transparency = 0.5}):Play()
    else
        startFarm()
        TweenService:Create(FillScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        TweenService:Create(baseStroke, TweenInfo.new(0.4), {Color = Color3.fromRGB(60, 220, 130), Transparency = 0}):Play()
    end
end)
