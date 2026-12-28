local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local cfg = {
	fly = false, flySpeed = 60,
	noclip = false,
	speed = false, speedVal = 32,
	esp = false,
	killaura = false, kaRange = 15,
	autoclick = false,
	infJump = false,
	bfDist = 25,
}

local function getExecutorName()
	return (identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()) or "Executor"
end
local function notify(t, msg)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = t, Text = msg, Duration = 2 })
	end)
end
local function protect(gui)
	local ok = pcall(function()
		if syn and syn.protect_gui then syn.protect_gui(gui) end
		gui.Parent = (gethui and gethui()) or CoreGui
	end)
	if not ok then gui.Parent = LP:WaitForChild("PlayerGui") end
end

local conns = {}
local function addConn(c) table.insert(conns, c) end
local function getChar() return LP.Character end
local function getHRP() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end

-- Fly
local flyBV, flyBG
local function stopFly()
	if flyBV then flyBV:Destroy(); flyBV = nil end
	if flyBG then flyBG:Destroy(); flyBG = nil end
end
local function startFly()
	stopFly()
	local hrp = getHRP(); if not hrp then return end
	flyBV = Instance.new("BodyVelocity"); flyBV.MaxForce = Vector3.one * 1e5; flyBV.Parent = hrp
	flyBG = Instance.new("BodyGyro"); flyBG.MaxTorque = Vector3.one * 1e5; flyBG.P = 1e4; flyBG.Parent = hrp
	local cam = workspace.CurrentCamera
	addConn(RunService.RenderStepped:Connect(function()
		if not cfg.fly then return end
		local h = getHRP(); if not h or not flyBV or not flyBV.Parent then return end
		if UserInputService:GetFocusedTextBox() then flyBV.Velocity = Vector3.zero; return end
		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
		flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * cfg.flySpeed or Vector3.zero
		flyBG.CFrame = CFrame.new(h.Position, h.Position + cam.CFrame.LookVector)
	end))
end

-- Noclip
addConn(RunService.Stepped:Connect(function()
	if not cfg.noclip then return end
	local c = getChar(); if not c then return end
	for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = false end
	end
end))

-- Speed
local function applySpeed()
	local hum = getChar() and getChar():FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = cfg.speed and cfg.speedVal or 16 end
end
LP.CharacterAdded:Connect(function() task.wait(0.2); applySpeed(); if cfg.fly then startFly() end end)

-- ESP
local espFolder = Instance.new("Folder"); espFolder.Name = "TorESP"; espFolder.Parent = CoreGui
local espCache = {}
local function createESP(plr)
	if plr == LP then return end
	local box = Instance.new("BoxHandleAdornment")
	box.Size = Vector3.new(4, 6, 4); box.Color3 = Color3.fromRGB(255, 0, 0)
	box.Transparency = 0.5; box.AlwaysOnTop = true; box.ZIndex = 5; box.Parent = espFolder
	espCache[plr] = box
end
for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
addConn(Players.PlayerAdded:Connect(createESP))
addConn(Players.PlayerRemoving:Connect(function(p) if espCache[p] then espCache[p]:Destroy(); espCache[p] = nil end end))

-- Loops
addConn(RunService.Heartbeat:Connect(function()
	for plr, box in pairs(espCache) do
		if not plr.Parent then box:Destroy(); espCache[plr] = nil
		else
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			box.Adornee = hrp; box.Visible = cfg.esp and hrp ~= nil
		end
	end

	local c = getChar(); local hrp = getHRP()
	if cfg.autoclick and c then
		local tool = c:FindFirstChildOfClass("Tool")
		if tool then pcall(function() tool:Activate() end) end
	end

	if cfg.killaura and c and hrp then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and plr.Character then
				local thrp = plr.Character:FindFirstChild("HumanoidRootPart")
				local thum = plr.Character:FindFirstChildOfClass("Humanoid")
				if thrp and thum and thum.Health > 0 and (hrp.Position - thrp.Position).Magnitude <= cfg.kaRange then
					pcall(function() local t = c:FindFirstChildOfClass("Tool"); if t then t:Activate() end end)
					pcall(function() thrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -2) end)
				end
			end
		end
	end
end))

-- InfJump + BF
addConn(UserInputService.JumpRequest:Connect(function()
	if cfg.infJump then
		local hum = getChar() and getChar():FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))
local function doBF()
	local hrp = getHRP(); if not hrp then return end
	local cam = workspace.CurrentCamera
	local target = hrp.Position + cam.CFrame.LookVector * cfg.bfDist
	hrp.CFrame = CFrame.new(target, target + cam.CFrame.LookVector)
	notify("BF", "Телепорт на " .. cfg.bfDist .. " стадов")
end

-- UI
local gui = Instance.new("ScreenGui"); gui.Name = "TorGPT_Cheat"; gui.ResetOnSpawn = false; protect(gui)
local main = Instance.new("Frame"); main.Size = UDim2.new(0, 260, 0, 420); main.Position = UDim2.new(0, 20, 0, 60)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 30); main.BorderSizePixel = 0; main.Active = true; main.Draggable = true; main.Parent = gui

local title = Instance.new("TextLabel"); title.Size = UDim2.new(1, 0, 0, 32); title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
title.Text = "TorGPT Pro | " .. getExecutorName(); title.TextColor3 = Color3.new(1, 1, 1); title.TextSize = 14; title.Font = Enum.Font.GothamBold; title.Parent = main

local list = Instance.new("ScrollingFrame"); list.Size = UDim2.new(1, -10, 1, -42); list.Position = UDim2.new(0, 5, 0, 37)
list.BackgroundTransparency = 1; list.ScrollBarThickness = 4; list.AutomaticCanvasSize = Enum.AutomaticSize.Y; list.Parent = main
Instance.new("UIListLayout", list).Padding = UDim.new(0, 6)

local function addToggle(name, key, cb)
	local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 34); btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	btn.TextColor3 = Color3.new(1, 1, 1); btn.BorderSizePixel = 0; btn.Parent = list
	local function refresh() btn.Text = name .. ": " .. (cfg[key] and "ON" or "OFF") end
	refresh()
	btn.MouseButton1Click:Connect(function() cfg[key] = not cfg[key]; refresh(); if cb then cb(cfg[key]) end end)
end

addToggle("Fly", "fly", function(v) if v then startFly() else stopFly() end end)
addToggle("Noclip", "noclip")
addToggle("Speed", "speed", applySpeed)
addToggle("ESP", "esp")
addToggle("KillAura", "killaura")
addToggle("AutoClick", "autoclick")
addToggle("InfJump", "infJump")

local bfBtn = Instance.new("TextButton"); bfBtn.Size = UDim2.new(1, 0, 0, 34); bfBtn.BackgroundColor3 = Color3.fromRGB(60, 45, 80)
bfBtn.TextColor3 = Color3.new(1, 1, 1); bfBtn.BorderSizePixel = 0; bfBtn.Text = "BF Teleport"; bfBtn.Parent = list
bfBtn.MouseButton1Click:Connect(doBF)
