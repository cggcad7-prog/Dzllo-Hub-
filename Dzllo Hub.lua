-- ==========================================
-- ส่วนที่ 1: Core, UI, Auto Bypass & Rooms 1-3
-- ==========================================
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- เก็บค่ากลางไว้เชื่อมกับส่วนที่ 2
_G.DzlloState = _G.DzlloState or {}
local State = _G.DzlloState

local Window = WindUI:CreateWindow({
	Title = "Dzllo Hub",
	Icon = "rbxassetid://90757117594285",
	Author = "Dzllo Hub",
	Folder = "DzlloHub",

	Size = UDim2.fromOffset(580, 460),
	MinSize = Vector2.new(560, 350),
	MaxSize = Vector2.new(850, 560),
	ToggleKey = Enum.KeyCode.LeftShift,
	Transparent = true,
	Theme = "Dark",
	Resizable = true,
	SideBarWidth = 200,
	BackgroundImageTransparency = 0.42,
	HideSearchBar = true,
	ScrollBarEnabled = false,
})

Window:Tag({
	Title = "v1.7.3",
	Icon = "github",
	Color = Color3.fromHex("#30ff6a"),
	Radius = 4,
})

State.Window = Window
State.WindUI = WindUI

State.Tabs = {
	Room1 = Window:Tab({ Title = "ห้อง 1 | Aimbot", Icon = "crosshair" }),
	Room2 = Window:Tab({ Title = "ห้อง 2 | Player", Icon = "user" }),
	Room3 = Window:Tab({ Title = "ห้อง 3 | Visuals", Icon = "eye" }),
	Room4 = Window:Tab({ Title = "ห้อง 4 | Settings", Icon = "settings" }),
}

State.Sections = {
	Room1FOV = State.Tabs.Room1:Section({ Title = "วง FOV & Silent Aim", Opened = true }),
	Room1Target = State.Tabs.Room1:Section({ Title = "โหมดอุปกรณ์ & ตำแหน่งล็อค", Opened = true }),
	Room2Move = State.Tabs.Room2:Section({ Title = "การเคลื่อนไหวตัวละคร", Opened = true }),
	Room3ESP = State.Tabs.Room3:Section({ Title = "ระบบมองทะลุผู้เล่น (ESP)", Opened = true }),
	Room4Config = State.Tabs.Room4:Section({ Title = "บันทึก & รีเซ็ตสคริปต์", Opened = true }),
	Room4Server = State.Tabs.Room4:Section({ Title = "เซิร์ฟเวอร์ & ประสิทธิภาพ", Opened = true }),
}

State.DefaultConfig = {
	ShowFOV = false,
	FOVRadius = 200,
	SilentAim = false,
	PlatformMode = "โทรศัพท์ (กลางจอ)",
	HitPartMode = "ล็อคหัว",
	SilentMaxDist = 2000,
	FOVColorName = "ขาว",
	FOVColor = Color3.fromRGB(255, 255, 255),
	InfStamina = false,
	AutoSprintNoDrain = false,
	SingleHighJump = false,
	HighJumpPower = 85,
	InfJump = false,
	Spin360Enabled = false,
	SpinPopupVisible = false,
	Spin360Speed = 1000,
	BoxESP = false,
	HealthBarESP = false,
	DistanceESP = false,
	NameESP = false,
	SirenFanEnabled = true,
	FPSBoost = false,
	HitSpreadStuds = 1.45,
	MissChance = 0.18,
}

State.Config = {}
for k, v in pairs(State.DefaultConfig) do
	State.Config[k] = v
end
local Config = State.Config

-- ระบบ Bypass เริ่มทำงานทันที
State.Bypass = { Active = true, Hooked = false }
State.initAutoBypass = function()
	if State.Bypass.Hooked then return end
	State.Bypass.Hooked = true

	pcall(function()
		if hookfunction and ScriptContext and ScriptContext.Error then
			hookfunction(ScriptContext.Error, function() return nil end)
		end
	end)

	pcall(function()
		if getconnections then
			for _, sigName in ipairs({ "Error", "MessageOut" }) do
				local sig = game:GetService("LogService")[sigName]
				if sig then
					for _, conn in ipairs(getconnections(sig)) do
						pcall(function() conn:Disable() end)
					end
				end
			end
		end
	end)
end
State.initAutoBypass()

local ColorChoices = {
	{ Name = "ขาว", Color = Color3.fromRGB(255, 255, 255) },
	{ Name = "แดง", Color = Color3.fromRGB(255, 65, 65) },
	{ Name = "เขียว", Color = Color3.fromRGB(70, 235, 130) },
	{ Name = "ฟ้า", Color = Color3.fromRGB(65, 195, 255) },
	{ Name = "เหลือง", Color = Color3.fromRGB(255, 215, 65) },
	{ Name = "ม่วง", Color = Color3.fromRGB(185, 110, 255) },
}

local function getColorNames(list)
	local names = {}
	for _, item in ipairs(list) do table.insert(names, item.Name) end
	return names
end

local function findColorByName(name)
	for _, item in ipairs(ColorChoices) do
		if item.Name == name then return item.Color end
	end
	return Color3.fromRGB(255, 255, 255)
end

local OverlayGui = Instance.new("ScreenGui")
OverlayGui.Name = "DzlloOverlay"
OverlayGui.IgnoreGuiInset = true
OverlayGui.ResetOnSpawn = false
OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
OverlayGui.DisplayOrder = 999999
pcall(function()
	if gethui then
		OverlayGui.Parent = gethui()
	else
		OverlayGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end)
State.OverlayGui = OverlayGui

local FOVCircleFrame = Instance.new("Frame")
FOVCircleFrame.Name = "FOVCircle"
FOVCircleFrame.Parent = OverlayGui
FOVCircleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircleFrame.BackgroundTransparency = 1
FOVCircleFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
FOVCircleFrame.Visible = false
State.FOVCircleFrame = FOVCircleFrame

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircleFrame

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = Config.FOVColor
FOVStroke.Thickness = 1.5
FOVStroke.Parent = FOVCircleFrame
State.FOVStroke = FOVStroke

State.ActiveTargetPlayer = nil
State.CachedAimPart = nil

State.getAnchorScreenPos = function()
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	if Config.PlatformMode == "คอม (ตามเมาส์)" and Mouse then
		return Vector2.new(Mouse.X, Mouse.Y)
	end
	return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end

local function pickBodyPart(char)
	if not char then return nil end
	local pool = {}
	if Config.HitPartMode == "ล็อคหัว" then
		local h = char:FindFirstChild("Head")
		if h and h:IsA("BasePart") then table.insert(pool, h) end
	elseif Config.HitPartMode == "ล็อคตัว" then
		for _, n in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart" }) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then table.insert(pool, p) end
		end
	elseif Config.HitPartMode == "ล็อคขา" then
		for _, n in ipairs({ "LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg", "LeftLeg", "RightLeg" }) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then table.insert(pool, p) end
		end
	end

	if #pool == 0 then
		local fallback = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if fallback and fallback:IsA("BasePart") then table.insert(pool, fallback) end
	end
	return (#pool > 0) and pool[math.random(1, #pool)] or nil
end

local function getCandidatesInFOV()
	local list = {}
	if not Camera then return list end
	local anchor = State.getAnchorScreenPos()
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local root = plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and root then
				local distStuds = myRoot and (root.Position - myRoot.Position).Magnitude or (root.Position - Camera.CFrame.Position).Magnitude
				if (distStuds * 0.28) <= Config.SilentMaxDist then
					local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
					if onScreen and screenPos.Z > 0 then
						local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - anchor).Magnitude
						if screenDist <= Config.FOVRadius then
							table.insert(list, { Player = plr, ScreenDist = screenDist })
						end
					end
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.ScreenDist < b.ScreenDist end)
	return list
end

-- ล็อกเป้านิ่งๆ ไม่สลับมั่วตอนหมุนกล้อง เพื่อไม่ให้จอกระตุก
State.updateLockedTarget = function()
	local candidates = getCandidatesInFOV()
	if #candidates == 0 then
		State.ActiveTargetPlayer = nil
		State.CachedAimPart = nil
		return
	end

	local currentStillInPool = false
	for _, item in ipairs(candidates) do
		if item.Player == State.ActiveTargetPlayer then
			currentStillInPool = true
			break
		end
	end

	if not State.ActiveTargetPlayer or not currentStillInPool then
		State.ActiveTargetPlayer = candidates[1].Player
		State.CachedAimPart = State.ActiveTargetPlayer and pickBodyPart(State.ActiveTargetPlayer.Character) or nil
	elseif not State.CachedAimPart or not State.CachedAimPart.Parent or (State.ActiveTargetPlayer.Character and not State.CachedAimPart:IsDescendantOf(State.ActiveTargetPlayer.Character)) then
		State.CachedAimPart = pickBodyPart(State.ActiveTargetPlayer.Character)
	end
end

-- เมนูห้อง 1
State.Sections.Room1FOV:Toggle({
	Title = "1.1 เปิด/ปิด วง FOV",
	Default = Config.ShowFOV,
	Callback = function(state)
		Config.ShowFOV = state
		FOVCircleFrame.Visible = state
	end,
})

State.Sections.Room1FOV:Slider({
	Title = "1.2 ขนาดวง FOV (200 - 1000)",
	Value = { Min = 200, Max = 1000, Default = Config.FOVRadius },
	Callback = function(value)
		Config.FOVRadius = value
		FOVCircleFrame.Size = UDim2.fromOffset(value * 2, value * 2)
	end,
})

State.Sections.Room1FOV:Toggle({
	Title = "2. Silent Aim + Bypass (เปิด/ปิด)",
	Default = Config.SilentAim,
	Callback = function(state)
		Config.SilentAim = state
		if state then State.initAutoBypass() else State.CachedAimPart = nil end
	end,
})

State.Sections.Room1Target:Dropdown({
	Title = "3.1 โหมดการเล่น (โทรศัพท์กลางจอ / คอมตามเมาส์)",
	Values = { "โทรศัพท์ (กลางจอ)", "คอม (ตามเมาส์)" },
	Value = Config.PlatformMode,
	Callback = function(selected) Config.PlatformMode = selected end,
})

State.Sections.Room1Target:Dropdown({
	Title = "3.2 ตำแหน่งล็อคเป้า (ล็อคหัว / ล็อคตัว / ล็อคขา)",
	Values = { "ล็อคหัว", "ล็อคตัว", "ล็อคขา" },
	Value = Config.HitPartMode,
	Callback = function(selected)
		Config.HitPartMode = selected
		if State.ActiveTargetPlayer and State.ActiveTargetPlayer.Character then
			State.CachedAimPart = pickBodyPart(State.ActiveTargetPlayer.Character)
		end
	end,
})

State.Sections.Room1FOV:Slider({
	Title = "4. ระยะ Silent Aim (100 - 2000)",
	Value = { Min = 100, Max = 2000, Default = Config.SilentMaxDist },
	Callback = function(value) Config.SilentMaxDist = value end,
})

State.Sections.Room1FOV:Dropdown({
	Title = "5. เปลี่ยนสีวง FOV",
	Values = getColorNames(ColorChoices),
	Value = Config.FOVColorName,
	Callback = function(selected)
		Config.FOVColorName = selected
		Config.FOVColor = findColorByName(selected)
		FOVStroke.Color = Config.FOVColor
	end,
})

-- เมนูห้อง 2
State.Sections.Room2Move:Toggle({
	Title = "1. วิ่งไม่จำกัด (Inf Stamina)",
	Default = Config.InfStamina,
	Callback = function(state) Config.InfStamina = state end,
})

State.Sections.Room2Move:Toggle({
	Title = "2. กดวิ่งอัตโนมัติ + วิ่งต่อได้แม้หลอดหมด",
	Default = Config.AutoSprintNoDrain,
	Callback = function(state)
		Config.AutoSprintNoDrain = state
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and not state and hum.WalkSpeed > 16 then
			hum.WalkSpeed = 16
		end
	end,
})

State.Sections.Room2Move:Toggle({
	Title = "3. กระโดดสูงได้ทีละครั้ง (High Jump x1)",
	Default = Config.SingleHighJump,
	Callback = function(state)
		Config.SingleHighJump = state
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and not state then
			hum.UseJumpPower = true
			hum.JumpPower = 50
		end
	end,
})

State.Sections.Room2Move:Toggle({
	Title = "4. กระโดดได้เรื่อยๆ (Inf Jump)",
	Default = Config.InfJump,
	Callback = function(state) Config.InfJump = state end,
})

local spinToggleUI
State.setSpinActive = function(active, fromUI)
	Config.Spin360Enabled = active and true or false
	if not fromUI and spinToggleUI and type(spinToggleUI.Set) == "function" then
		pcall(function() spinToggleUI:Set(Config.Spin360Enabled) end)
	end
	if State.syncSpinUI then State.syncSpinUI() end
end

spinToggleUI = State.Sections.Room2Move:Toggle({
	Title = "5. หมุน 360° โคตรเร็ว (ความเร็ว 1000)",
	Default = Config.Spin360Enabled,
	Callback = function(state)
		State.setSpinActive(state, true)
	end,
})

State.Sections.Room2Move:Toggle({
	Title = "6. หน้าต่างแยกเปิด/ปิดหมุน (กรอบฟ้าเล็ก)",
	Default = Config.SpinPopupVisible,
	Callback = function(state)
		Config.SpinPopupVisible = state
		if not state then
			-- ปิดสวิตช์หน้าต่างแยกแล้วให้ระบบหมุนหยุดทำงานด้วย
			State.setSpinActive(false, false)
		elseif State.syncSpinUI then
			State.syncSpinUI()
		end
	end,
})

local lastSingleJumpTime = 0

UserInputService.JumpRequest:Connect(function()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum then return end

	if Config.SingleHighJump then
		local now = os.clock()
		local grounded = hum.FloorMaterial ~= Enum.Material.Air
		if grounded and (now - lastSingleJumpTime) >= 0.35 then
			lastSingleJumpTime = now
			hum.UseJumpPower = true
			hum.JumpPower = Config.HighJumpPower
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			if root then
				local v = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, Config.HighJumpPower * 0.72), v.Z)
			end
		end
		return
	end

	if Config.InfJump then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

RunService.Heartbeat:Connect(function()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if Config.InfStamina or Config.AutoSprintNoDrain then
		pcall(function()
			for _, attr in ipairs({ "Stamina", "Energy", "RunStamina", "Sprint", "SpeedStamina" }) do
				if LocalPlayer:GetAttribute(attr) ~= nil then
					LocalPlayer:SetAttribute(attr, 100)
				end
				if char and char:GetAttribute(attr) ~= nil then
					char:SetAttribute(attr, 100)
				end
			end
		end)
	end

	if Config.AutoSprintNoDrain and hum and root and hum.Health > 0 then
		if hum.WalkSpeed < 24 then
			hum.WalkSpeed = 24
		end
		local cam = Workspace.CurrentCamera
		local forward = cam and Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z) or root.CFrame.LookVector
		if forward.Magnitude > 0.01 then
			hum:Move(forward.Unit, false)
		end
	end
end)

-- เมนูห้อง 3
State.Sections.Room3ESP:Toggle({
	Title = "1. กรอบตัวศัตรู R6 (ขาวพอดีตัว / แดงเมื่อถูกล็อก)",
	Default = Config.BoxESP,
	Callback = function(state) Config.BoxESP = state end,
})

State.Sections.Room3ESP:Toggle({
	Title = "2. กรอบเลือดข้างๆ ตัวศัตรู",
	Default = Config.HealthBarESP,
	Callback = function(state) Config.HealthBarESP = state end,
})

State.Sections.Room3ESP:Toggle({
	Title = "3. ระยะเมตรว่าอยู่ไกลขนาดไหน",
	Default = Config.DistanceESP,
	Callback = function(state) Config.DistanceESP = state end,
})

State.Sections.Room3ESP:Toggle({
	Title = "4. มองทะลุเห็นชื่อ",
	Default = Config.NameESP,
	Callback = function(state) Config.NameESP = state end,
})
-- ==========================================
-- ส่วนที่ 2: Room 4 Settings, Silent Aim Hook, Spin Blue Box & Render Loop
-- ==========================================
local State = _G.DzlloState
assert(State and State.Config, "กรุณารันสคริปต์ส่วนที่ 1 ก่อนรันส่วนที่ 2!")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local Config = State.Config
local WindUI = State.WindUI
local OverlayGui = State.OverlayGui

Config.Spin360Enabled = Config.Spin360Enabled or false
Config.SpinPopupVisible = Config.SpinPopupVisible or false
Config.Spin360Speed = Config.Spin360Speed or 1000

-- หน้าต่างเล็กแยก 1 อัน กรอบสี่เหลี่ยมสีฟ้า สำหรับเปิด/ปิดร่วมกับระบบหมุน 360°
local spinParent = OverlayGui and OverlayGui.Parent
if not spinParent then
	pcall(function()
		if gethui then spinParent = gethui() end
	end)
	if not spinParent then
		spinParent = LocalPlayer:WaitForChild("PlayerGui")
	end
end

local oldSpinGui = spinParent:FindFirstChild("DzlloBlueSpinBoxGui")
if oldSpinGui then
	oldSpinGui:Destroy()
end

local BlueSpinGui = Instance.new("ScreenGui")
BlueSpinGui.Name = "DzlloBlueSpinBoxGui"
BlueSpinGui.ResetOnSpawn = false
BlueSpinGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
BlueSpinGui.DisplayOrder = 1000000
BlueSpinGui.Parent = spinParent

local BlueBoxFrame = Instance.new("Frame")
BlueBoxFrame.Name = "BlueSpinMiniWindow"
BlueBoxFrame.Size = UDim2.fromOffset(172, 74)
BlueBoxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
BlueBoxFrame.Position = UDim2.new(0.5, 0, 0.2, 0)
BlueBoxFrame.BackgroundColor3 = Color3.fromRGB(14, 24, 42)
BlueBoxFrame.BackgroundTransparency = 0.1
BlueBoxFrame.BorderSizePixel = 0
BlueBoxFrame.Active = true
BlueBoxFrame.Visible = Config.SpinPopupVisible
BlueBoxFrame.Parent = BlueSpinGui

local BlueCorner = Instance.new("UICorner")
BlueCorner.CornerRadius = UDim.new(0, 6)
BlueCorner.Parent = BlueBoxFrame

local BlueStroke = Instance.new("UIStroke")
BlueStroke.Color = Color3.fromRGB(55, 185, 255)
BlueStroke.Thickness = 2
BlueStroke.Parent = BlueBoxFrame

local BlueLabel = Instance.new("TextLabel")
BlueLabel.Size = UDim2.new(1, -12, 0, 20)
BlueLabel.Position = UDim2.fromOffset(6, 4)
BlueLabel.BackgroundTransparency = 1
BlueLabel.Font = Enum.Font.GothamBold
BlueLabel.TextSize = 11
BlueLabel.TextColor3 = Color3.fromRGB(150, 225, 255)
BlueLabel.TextXAlignment = Enum.TextXAlignment.Left
BlueLabel.Text = "หมุน 360° (1000)"
BlueLabel.Parent = BlueBoxFrame

local BlueToggleBtn = Instance.new("TextButton")
BlueToggleBtn.Size = UDim2.new(1, -12, 0, 34)
BlueToggleBtn.Position = UDim2.fromOffset(6, 30)
BlueToggleBtn.BackgroundColor3 = Color3.fromRGB(28, 72, 128)
BlueToggleBtn.BorderSizePixel = 0
BlueToggleBtn.Font = Enum.Font.GothamBold
BlueToggleBtn.TextSize = 12
BlueToggleBtn.TextColor3 = Color3.fromRGB(220, 245, 255)
BlueToggleBtn.Text = "ไม่หมุน (ปิด)"
BlueToggleBtn.Parent = BlueBoxFrame

local BlueBtnCorner = Instance.new("UICorner")
BlueBtnCorner.CornerRadius = UDim.new(0, 5)
BlueBtnCorner.Parent = BlueToggleBtn

-- ลากย้ายหน้าต่างกรอบฟ้าเล็กได้ทั้งทัชสกรีนและเมาส์
local blueDragging = false
local blueDragInput = nil
local blueDragStart = Vector2.zero
local blueStartPos = BlueBoxFrame.Position

BlueBoxFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		blueDragging = true
		blueDragInput = input
		blueDragStart = Vector2.new(input.Position.X, input.Position.Y)
		blueStartPos = BlueBoxFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				blueDragging = false
			end
		end)
	end
end)

BlueBoxFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		blueDragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if blueDragging and input == blueDragInput then
		local delta = Vector2.new(input.Position.X, input.Position.Y) - blueDragStart
		BlueBoxFrame.Position = UDim2.new(
			blueStartPos.X.Scale,
			blueStartPos.X.Offset + delta.X,
			blueStartPos.Y.Scale,
			blueStartPos.Y.Offset + delta.Y
		)
	end
end)

State.syncSpinUI = function()
	BlueBoxFrame.Visible = Config.SpinPopupVisible
	if Config.Spin360Enabled then
		BlueToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 145, 235)
		BlueToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		BlueToggleBtn.Text = "กำลังหมุน (เปิด)"
		BlueStroke.Color = Color3.fromRGB(90, 215, 255)
	else
		BlueToggleBtn.BackgroundColor3 = Color3.fromRGB(28, 72, 128)
		BlueToggleBtn.TextColor3 = Color3.fromRGB(220, 245, 255)
		BlueToggleBtn.Text = "ไม่หมุน (ปิด)"
		BlueStroke.Color = Color3.fromRGB(55, 185, 255)
	end
end

BlueToggleBtn.MouseButton1Click:Connect(function()
	local nextState = not Config.Spin360Enabled
	if State.setSpinActive then
		State.setSpinActive(nextState, false)
	else
		Config.Spin360Enabled = nextState
		State.syncSpinUI()
	end
end)

State.syncSpinUI()

-- ระบบ ESP
local ESPEntries = {}

local function getOrCreateESP(plr)
	if ESPEntries[plr] then return ESPEntries[plr] end

	local box = Instance.new("Frame")
	box.Name = plr.Name .. "_Box"
	box.Parent = OverlayGui
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromRGB(255, 255, 255)
	boxStroke.Thickness = 1.6
	boxStroke.LineJoinMode = Enum.LineJoinMode.Miter
	boxStroke.Parent = box

	local hpBg = Instance.new("Frame")
	hpBg.Name = plr.Name .. "_HPBg"
	hpBg.Parent = OverlayGui
	hpBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	hpBg.BorderSizePixel = 0
	hpBg.Visible = false

	local hpFill = Instance.new("Frame")
	hpFill.Name = plr.Name .. "_HPFill"
	hpFill.Parent = hpBg
	hpFill.BackgroundColor3 = Color3.fromRGB(60, 235, 110)
	hpFill.BorderSizePixel = 0
	hpFill.Size = UDim2.fromScale(1, 1)

	local topLbl = Instance.new("TextLabel")
	topLbl.Name = plr.Name .. "_Top"
	topLbl.Parent = OverlayGui
	topLbl.BackgroundTransparency = 1
	topLbl.Font = Enum.Font.GothamBold
	topLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	topLbl.TextStrokeTransparency = 0.2
	topLbl.TextSize = 12
	topLbl.Visible = false

	local distLbl = Instance.new("TextLabel")
	distLbl.Name = plr.Name .. "_Dist"
	distLbl.Parent = OverlayGui
	distLbl.BackgroundTransparency = 1
	distLbl.Font = Enum.Font.GothamBold
	distLbl.TextColor3 = Color3.fromRGB(255, 220, 90)
	distLbl.TextStrokeTransparency = 0.2
	distLbl.TextSize = 11
	distLbl.Visible = false

	ESPEntries[plr] = {
		Box = box, BoxStroke = boxStroke,
		HPBg = hpBg, HPFill = hpFill,
		TopLbl = topLbl, DistLbl = distLbl,
	}
	return ESPEntries[plr]
end

Players.PlayerRemoving:Connect(function(plr)
	local e = ESPEntries[plr]
	if e then
		pcall(function() e.Box:Destroy() end)
		pcall(function() e.HPBg:Destroy() end)
		pcall(function() e.TopLbl:Destroy() end)
		pcall(function() e.DistLbl:Destroy() end)
		ESPEntries[plr] = nil
	end
end)

-- ใบพัด & ไซเรนเกม (ไม่ผูก CFrame กับตัวละครเพื่อกันกล้อง/ตัวละครสั่น)
local SirenFanFolder = Instance.new("Folder")
SirenFanFolder.Name = "DzlloSirenFanSystem"
SirenFanFolder.Parent = Workspace

local SirenFanPart = Instance.new("Part")
SirenFanPart.Name = "SirenFanRotor"
SirenFanPart.Size = Vector3.new(4, 0.3, 0.8)
SirenFanPart.Anchored = true
SirenFanPart.CanCollide = false
SirenFanPart.Transparency = 1
SirenFanPart.Parent = SirenFanFolder

local SirenSound = Instance.new("Sound")
SirenSound.Name = "GameSirenLoop"
SirenSound.SoundId = "rbxassetid://9120386436"
SirenSound.Volume = 0.35
SirenSound.Looped = true
SirenSound.Parent = SirenFanPart

local function updateSirenFanState(enabled)
	Config.SirenFanEnabled = enabled
	pcall(function()
		if enabled then
			if not SirenSound.Playing then SirenSound:Play() end
		else
			SirenSound:Stop()
		end
	end)
end
updateSirenFanState(true)

-- เมนูห้อง 4
State.Sections.Room4Config:Toggle({
	Title = "1. Save Script (บันทึกการตั้งค่า)",
	Default = false,
	Callback = function(state)
		if state then
			pcall(function()
				if writefile then
					writefile("DzlloHub_Config.json", HttpService:JSONEncode(Config))
				end
				WindUI:Notify({ Title = "Save Script", Content = "บันทึกการตั้งค่าเรียบร้อยแล้ว", Duration = 3 })
			end)
		end
	end,
})

State.Sections.Room4Config:Toggle({
	Title = "2. รีเซ็ต Script (คืนค่าเริ่มต้น)",
	Default = false,
	Callback = function(state)
		if state then
			for k, v in pairs(State.DefaultConfig) do Config[k] = v end
			State.ActiveTargetPlayer = nil
			State.CachedAimPart = nil
			State.FOVCircleFrame.Visible = Config.ShowFOV
			State.FOVCircleFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
			State.FOVStroke.Color = Config.FOVColor
			if State.setSpinActive then
				State.setSpinActive(State.DefaultConfig.Spin360Enabled, false)
			elseif State.syncSpinUI then
				State.syncSpinUI()
			end
			updateSirenFanState(State.DefaultConfig.SirenFanEnabled)
			pcall(function()
				Lighting.GlobalShadows = true
				WindUI:Notify({ Title = "รีเซ็ต Script", Content = "คืนค่าการตั้งค่าเริ่มต้นเรียบร้อยแล้ว", Duration = 3 })
			end)
		end
	end,
})

State.Sections.Room4Server:Toggle({
	Title = "3. ย้ายเซิร์ฟคนน้อย + แสดงจำนวนคน & ค่าเน็ต",
	Default = false,
	Callback = function(state)
		if state then
			local pingMs = 0
			pcall(function() pingMs = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
			local curCount = #Players:GetPlayers()
			local maxCount = Players.MaxPlayers

			pcall(function()
				WindUI:Notify({
					Title = "ข้อมูลเซิร์ฟเวอร์ปัจจุบัน",
					Content = "ผู้เล่น: " .. curCount .. "/" .. maxCount .. " คน | Ping: " .. pingMs .. " ms",
					Duration = 6,
				})
			end)

			task.spawn(function()
				pcall(function()
					local req = game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
					local data = HttpService:JSONDecode(req)
					local bestServer = nil
					for _, srv in ipairs(data.data or {}) do
						if srv.id ~= game.JobId and type(srv.playing) == "number" and srv.playing > 0 and srv.playing < curCount then
							if not bestServer or srv.playing < bestServer.playing then bestServer = srv end
						end
					end
					if bestServer then
						TeleportService:TeleportToPlaceInstance(game.PlaceId, bestServer.id, LocalPlayer)
					else
						WindUI:Notify({ Title = "ไม่พบเซิร์ฟที่คนน้อยกว่า", Content = "เซิร์ฟปัจจุบันคนน้อยที่สุดแล้ว", Duration = 5 })
					end
				end)
			end)
		end
	end,
})

State.Sections.Room4Server:Toggle({
	Title = "4. ออกเซิร์ฟ (ออกจากเกม)",
	Default = false,
	Callback = function(state)
		if state then LocalPlayer:Kick("ออกจากเซิร์ฟเวอร์ผ่าน Dzllo Hub") end
	end,
})

State.Sections.Room4Server:Toggle({
	Title = "5. ใบพัด & ไซเรนเกม (เปิดอัตโนมัติ / ปิดหยุดทำงาน)",
	Default = Config.SirenFanEnabled,
	Callback = function(state) updateSirenFanState(state) end,
})

State.Sections.Room4Server:Toggle({
	Title = "6. ปรับ FPS (ลดแลค/บูสต์เฟรม)",
	Default = Config.FPSBoost,
	Callback = function(state)
		Config.FPSBoost = state
		pcall(function()
			Lighting.GlobalShadows = not state
			if state then
				Lighting.FogEnd = 8999999488
				for _, obj in ipairs(Workspace:GetDescendants()) do
					if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
						obj.Enabled = false
					elseif obj:IsA("Decal") or obj:IsA("Texture") then
						obj.Transparency = 1
					end
				end
			end
		end)
	end,
})

-- คำนวณจุดยิงแบบนุ่มนวล ไม่บิดเบี้ยว
local function computeSmoothAimPosition(origin, basePart)
	local basePos = basePart.Position
	local spread = (math.random() < Config.MissChance) and (Config.HitSpreadStuds * 1.8) or Config.HitSpreadStuds
	return basePos + Vector3.new(
		(math.random() * 2 - 1) * spread,
		(math.random() * 2 - 1) * (spread * 0.5),
		(math.random() * 2 - 1) * spread
	)
end

-- Hook Silent Aim เฉพาะตอนยิง/มีเป้า ไม่แก้ความยาวหรือทิศทางกล้องให้เพี้ยน
pcall(function()
	if not _G.DzlloSilentHooked and hookmetamethod and getnamecallmethod and newcclosure then
		_G.DzlloSilentHooked = true
		State.initAutoBypass()

		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			if State.Bypass.Active and Config.SilentAim and State.CachedAimPart and State.CachedAimPart.Parent and self == Workspace then
				local callerOk = true
				if checkcaller then
					local okCall, isExecutor = pcall(checkcaller)
					if okCall and isExecutor then callerOk = false end
				end

				if callerOk then
					local okMethod, method = pcall(getnamecallmethod)
					if okMethod and (method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" or method == "Raycast") then
						local args = { ... }

						if (method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay") and typeof(args[1]) == "Ray" then
							local origin = args[1].Origin
							local origLen = args[1].Direction.Magnitude
							if origLen > 5 then
								local aimPos = computeSmoothAimPosition(origin, State.CachedAimPart)
								local dir = aimPos - origin
								if dir.Magnitude > 0.05 then
									args[1] = Ray.new(origin, dir.Unit * origLen)
									return oldNamecall(self, table.unpack(args))
								end
							end
						elseif method == "Raycast" and typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
							local origin = args[1]
							local origVec = args[2]
							if origVec.Magnitude > 5 then
								local aimPos = computeSmoothAimPosition(origin, State.CachedAimPart)
								local dir = aimPos - origin
								if dir.Magnitude > 0.05 then
									args[2] = dir.Unit * origVec.Magnitude
									return oldNamecall(self, table.unpack(args))
								end
							end
						end
					end
				end
			end
			return oldNamecall(self, ...)
		end))
	end
end)

-- หมุน 360° แบบเร็วจัดเต็มตามความเร็ว 1000 (ทำงานร่วมกับปุ่มในหน้าต่างกรอบฟ้าและสวิตช์ข้อ 5)
RunService.Heartbeat:Connect(function(dt)
	if not Config.Spin360Enabled then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 then
		local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()
		local nextYaw = yaw + math.rad(Config.Spin360Speed or 1000) * (dt or 0.016)
		root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, nextYaw, 0)
	end
end)

-- Render Loop
RunService.RenderStepped:Connect(function()
	local Camera = Workspace.CurrentCamera
	if not Camera then return end

	local anchor = State.getAnchorScreenPos()
	State.FOVCircleFrame.Visible = Config.ShowFOV
	State.FOVCircleFrame.Position = UDim2.fromOffset(anchor.X, anchor.Y)
	State.FOVCircleFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)

	State.updateLockedTarget()

	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local entry = getOrCreateESP(plr)
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")

			if hum and hum.Health > 0 and root and (Config.BoxESP or Config.HealthBarESP or Config.DistanceESP or Config.NameESP) then
				local topScreen, topOn = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 2.35, 0))
				local botScreen, botOn = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 2.85, 0))
				local centerScreen, centerOn = Camera:WorldToViewportPoint(root.Position)

				if centerOn and centerScreen.Z > 0.5 and (topOn or botOn) then
					local h = math.clamp(math.abs(botScreen.Y - topScreen.Y), 16, 420)
					local w = math.clamp(h * 0.42, 10, 240)
					local x = centerScreen.X - (w * 0.5)
					local y = topScreen.Y

					local isLocked = (plr == State.ActiveTargetPlayer)
					entry.Box.Visible = Config.BoxESP
					if Config.BoxESP then
						entry.Box.Position = UDim2.fromOffset(x, y)
						entry.Box.Size = UDim2.fromOffset(w, h)
						entry.BoxStroke.Color = isLocked and Color3.fromRGB(255, 55, 55) or Color3.fromRGB(255, 255, 255)
					end

					entry.HPBg.Visible = Config.HealthBarESP
					if Config.HealthBarESP then
						local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
						entry.HPBg.Position = UDim2.fromOffset(x - 6, y)
						entry.HPBg.Size = UDim2.fromOffset(3, h)
						entry.HPFill.Size = UDim2.fromScale(1, hpRatio)
						entry.HPFill.Position = UDim2.fromScale(0, 1 - hpRatio)
						entry.HPFill.BackgroundColor3 = Color3.fromHSV(hpRatio * 0.33, 0.9, 1)
					end

					entry.TopLbl.Visible = Config.NameESP
					if Config.NameESP then
						entry.TopLbl.Position = UDim2.fromOffset(centerScreen.X - 90, y - 18)
						entry.TopLbl.Size = UDim2.fromOffset(180, 16)
						entry.TopLbl.Text = plr.DisplayName or plr.Name
					end

					entry.DistLbl.Visible = Config.DistanceESP
					if Config.DistanceESP then
						local rawDist = myRoot and (root.Position - myRoot.Position).Magnitude or (root.Position - Camera.CFrame.Position).Magnitude
						entry.DistLbl.Position = UDim2.fromOffset(centerScreen.X - 70, y + h + 2)
						entry.DistLbl.Size = UDim2.fromOffset(140, 14)
						entry.DistLbl.Text = tostring(math.floor(rawDist * 0.28)) .. " ม."
					end
				else
					entry.Box.Visible = false
					entry.HPBg.Visible = false
					entry.TopLbl.Visible = false
					entry.DistLbl.Visible = false
				end
			else
				entry.Box.Visible = false
				entry.HPBg.Visible = false
				entry.TopLbl.Visible = false
				entry.DistLbl.Visible = false
			end
		end
	end
end)
