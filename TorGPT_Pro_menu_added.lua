-- TorGPT Pro Universal Cheat (Delta / Solara / Xeno / Real)
-- Tab - меню, RightShift - BF (телепорт-хук на 12 стадов вперёд)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

-- ===== API-обёртка =====
local function getExecutorName()
    if syn then return "Synapse" end
    if KRNL_LOADED then return "Krnl" end
    if is_sirhurt_closure then return "SirHurt" end
    if identifyexecutor then
        local ok, n = pcall(identifyexecutor)
        if ok then return tostring(n) end
    end
    return "Unknown"
end

local function protect(gui)
    if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then gui.Parent = h; return end
    end
    pcall(function() gui.Parent = CoreGui end)
    if gui.Parent ~= CoreGui then gui.Parent = LP:WaitForChild("PlayerGui") end
end

local function notify(title, text)
    if notisfy then pcall(notify, title, text) return end
    if notification then pcall(notification, {Title=title, Text=text, Duration=3}) return end
    if syn and syn.toast_notification then pcall(syn.toast_notification, {Title=title, Content=text}) return end
    print(("[%s] %s"):format(title, text))
end

-- ===== Состояние =====
local cfg = {
    fly = false, flySpeed = 60,
    noclip = false,
    speed = false, speedVal = 40,
    esp = false,
    killaura = false, kaRange = 18,
    autoclick = false, clickDelay = 0.05,
    infJump = false,
    bf = false, bfDist = 12,
    guiOpen = true,
}

local conns = {}
local function addConn(c) table.insert(conns, c) end
local function clearConns()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
end


-- ===== ДОБАВЛЕННОЕ МЕНЮ (существующие функции не изменялись) =====
-- Переключатели ниже меняют только значения cfg. Они не реализуют
-- и не запускают функции Fly/ESP и другие игровые функции.

local oldGui = nil
pcall(function()
    oldGui = (gethui and gethui():FindFirstChild("TorGPTPro_Menu"))
        or CoreGui:FindFirstChild("TorGPTPro_Menu")
        or LP:WaitForChild("PlayerGui"):FindFirstChild("TorGPTPro_Menu")
end)
if oldGui then pcall(function() oldGui:Destroy() end) end

local gui = Instance.new("ScreenGui")
gui.Name = "TorGPTPro_Menu"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
protect(gui)

local purple = Color3.fromRGB(139, 92, 246)
local panelColor = Color3.fromRGB(19, 17, 29)
local muted = Color3.fromRGB(145, 137, 165)

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(390, 430)
main.Position = UDim2.new(0.5, -195, 0.5, -215)
main.BackgroundColor3 = panelColor
main.BackgroundTransparency = 0.08
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = purple
mainStroke.Transparency = 0.25
mainStroke.Thickness = 1.4
mainStroke.Parent = main

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 58)
top.BackgroundColor3 = Color3.fromRGB(30, 24, 43)
top.BackgroundTransparency = 0.08
top.BorderSizePixel = 0
top.Parent = main

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 14)
topCorner.Parent = top

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(18, 7)
title.Size = UDim2.new(1, -70, 0, 25)
title.Font = Enum.Font.GothamBold
title.Text = "TorGPT Pro"
title.TextColor3 = Color3.fromRGB(239, 232, 255)
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(19, 32)
subtitle.Size = UDim2.new(1, -80, 0, 16)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "UNIVERSAL INTERFACE  •  " .. getExecutorName()
subtitle.TextColor3 = muted
subtitle.TextSize = 9
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 32)
close.Position = UDim2.new(1, -44, 0, 13)
close.BackgroundColor3 = Color3.fromRGB(62, 42, 83)
close.BorderSizePixel = 0
close.Font = Enum.Font.GothamBold
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 22
close.Parent = top
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 9)

local content = Instance.new("ScrollingFrame")
content.Name = "Options"
content.Position = UDim2.fromOffset(14, 72)
content.Size = UDim2.new(1, -28, 1, -86)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 3
content.ScrollBarImageColor3 = purple
content.CanvasSize = UDim2.new()
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content

local padding = Instance.new("UIPadding")
padding.PaddingBottom = UDim.new(0, 8)
padding.Parent = content

local function addSection(text)
    local label = Instance.new("TextLabel")
    label.Name = "Section"
    label.Size = UDim2.new(1, -4, 0, 22)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = purple
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = content
end

local function addToggle(labelText, configKey)
    local row = Instance.new("Frame")
    row.Name = configKey .. "Row"
    row.Size = UDim2.new(1, -4, 0, 43)
    row.BackgroundColor3 = Color3.fromRGB(31, 27, 43)
    row.BackgroundTransparency = 0.08
    row.BorderSizePixel = 0
    row.Parent = content
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(13, 0)
    label.Size = UDim2.new(1, -85, 1, 0)
    label.Font = Enum.Font.GothamMedium
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(230, 224, 242)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.fromOffset(48, 25)
    toggle.Position = UDim2.new(1, -60, 0.5, -12)
    toggle.BorderSizePixel = 0
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 10
    toggle.TextColor3 = Color3.new(1, 1, 1)
    toggle.Parent = row
    Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

    local function refresh()
        local enabled = cfg[configKey] == true
        toggle.Text = enabled and "ON" or "OFF"
        toggle.BackgroundColor3 = enabled and purple or Color3.fromRGB(67, 61, 78)
    end

    toggle.Activated:Connect(function()
        cfg[configKey] = not cfg[configKey]
        refresh()
    end)
    refresh()
end

addSection("MOVEMENT")
addToggle("Fly", "fly")
addToggle("Noclip", "noclip")
addToggle("Speed", "speed")
addToggle("Infinite Jump", "infJump")

addSection("VISUALS")
addToggle("ESP", "esp")

addSection("OTHER")
addToggle("Kill Aura", "killaura")
addToggle("Auto Clicker", "autoclick")
addToggle("BF", "bf")

local dragging, dragInput, dragStart, startPosition
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local function setMenuVisible(visible)
    cfg.guiOpen = visible
    main.Visible = visible
end

close.Activated:Connect(function()
    setMenuVisible(false)
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Tab then
        setMenuVisible(not main.Visible)
    end
end)

notify("TorGPT Pro", "Menu loaded. Press Tab to show or hide.")
