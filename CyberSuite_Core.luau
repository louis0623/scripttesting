-- PROJECT SAKURA
-- tabbed suite: auto-skill matrix + living attacher.
-- pages switch like browser tabs; LMB burst count is configurable;
-- the hover locator gains a second top-down GPS viewport under the perspective one.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- wipe any previous run
for _, name in ipairs({ "AutoSkillCleanup", "CyberLivingAttacherCleanup", "CyberSuiteCleanup" }) do
	if _G[name] then
		pcall(_G[name])
		_G[name] = nil
	end
end

local lp = Players.LocalPlayer
local connections = {}
local cleanedUp = false
local page = "skills"

local function track(conn)
	table.insert(connections, conn)
	return conn
end

-- ============================================================
-- palette + builders
-- ============================================================
local PALETTE = {
	BgDark = Color3.fromRGB(16, 15, 18),
	Panel = Color3.fromRGB(24, 21, 24),
	PanelAlt = Color3.fromRGB(34, 23, 25),
	Red = Color3.fromRGB(235, 64, 52),
	RedDim = Color3.fromRGB(130, 36, 32),
	RedGlow = Color3.fromRGB(255, 88, 72),
	Text = Color3.fromRGB(245, 226, 222),
	TextMuted = Color3.fromRGB(165, 118, 112),
	Green = Color3.fromRGB(72, 224, 130),
}

local function getGuiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then
		return hui
	end
	local cgOk, cg = pcall(function()
		return game:GetService("CoreGui")
	end)
	if cgOk and cg then
		return cg
	end
	return lp:FindFirstChild("PlayerGui")
end

local function addStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or PALETTE.Red
	stroke.Thickness = thickness or 1.2
	stroke.Transparency = transparency or 0.25
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function makeCornerBrackets(parent, size, thickness, color)
	local s = size or 8
	local t = thickness or 2
	local c = color or PALETTE.RedGlow
	local corners = {
		{ UDim2.new(0, 0, 0, 0), Vector2.new(0, 0), UDim2.new(0, s, 0, t) },
		{ UDim2.new(0, 0, 0, 0), Vector2.new(0, 0), UDim2.new(0, t, 0, s) },
		{ UDim2.new(1, 0, 0, 0), Vector2.new(1, 0), UDim2.new(0, s, 0, t) },
		{ UDim2.new(1, 0, 0, 0), Vector2.new(1, 0), UDim2.new(0, t, 0, s) },
		{ UDim2.new(0, 0, 1, 0), Vector2.new(0, 1), UDim2.new(0, s, 0, t) },
		{ UDim2.new(0, 0, 1, 0), Vector2.new(0, 1), UDim2.new(0, t, 0, s) },
		{ UDim2.new(1, 0, 1, 0), Vector2.new(1, 1), UDim2.new(0, s, 0, t) },
		{ UDim2.new(1, 0, 1, 0), Vector2.new(1, 1), UDim2.new(0, t, 0, s) },
	}
	for _, spec in ipairs(corners) do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = c
		bar.BorderSizePixel = 0
		bar.Position = spec[1]
		bar.AnchorPoint = spec[2]
		bar.Size = spec[3]
		bar.ZIndex = parent.ZIndex + 2
		bar.Parent = parent
	end
end

local function makeViewport(parent, pos, size)
	local vp = Instance.new("ViewportFrame")
	vp.Size = size
	vp.Position = pos
	vp.BackgroundColor3 = PALETTE.Panel
	vp.BorderSizePixel = 0
	vp.Ambient = Color3.fromRGB(210, 210, 210)
	vp.LightColor = Color3.fromRGB(255, 220, 215)
	vp.Parent = parent
	addStroke(vp, PALETTE.RedDim, 1, 0.25)
	local cam = Instance.new("Camera")
	cam.FieldOfView = 55
	vp.CurrentCamera = cam
	cam.Parent = vp
	local wm = Instance.new("WorldModel")
	wm.Parent = vp
	return vp, cam, wm
end

-- ============================================================
-- root gui
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "CyberSuite"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 100
gui.Parent = getGuiParent()

-- ============================================================
-- main window shell (title + tab bar + content)
-- ============================================================
local window = Instance.new("Frame")
window.Name = "MainHUD"
window.Size = UDim2.fromOffset(600, 520)
window.Position = UDim2.new(0.5, -300, 0.5, -260)
window.BackgroundColor3 = PALETTE.BgDark
window.BorderSizePixel = 0
window.Visible = true
window.Parent = gui
addStroke(window, PALETTE.Red, 1.5, 0.1)
makeCornerBrackets(window, 12, 2, PALETTE.RedGlow)

local uiToggleTween = nil
local function cyberGlitchToggle(show)
	if uiToggleTween then
		pcall(function() uiToggleTween:Cancel() end)
	end
	if show then
		window.Visible = true
		window.AnchorPoint = Vector2.zero
		window.Size = UDim2.fromOffset(560, 484)
		window.BackgroundTransparency = 0.35
		uiToggleTween = TweenService:Create(window, TweenInfo.new(0.18, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(600, 520),
			BackgroundTransparency = 0,
		})
		uiToggleTween:Play()
		uiToggleTween.Completed:Once(function()
			window.AnchorPoint = Vector2.zero
			window.Size = UDim2.fromOffset(600, 520)
		end)
	else
		window.AnchorPoint = Vector2.zero
		uiToggleTween = TweenService:Create(window, TweenInfo.new(0.16, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 540, 0, 468),
			BackgroundTransparency = 0.45,
		})
		uiToggleTween:Play()
		uiToggleTween.Completed:Once(function()
			window.Visible = false
			window.Size = UDim2.fromOffset(600, 520)
			window.BackgroundTransparency = 0
		end)
	end
end

-- ============================================================
-- CYBERPUNK BOSS HEALTH OVERLAY
-- ============================================================
local cyberBossFrame = Instance.new("Frame")
cyberBossFrame.Name = "CyberBossHealth"
cyberBossFrame.Size = UDim2.fromOffset(560, 58)
cyberBossFrame.Position = UDim2.new(0.5, 0, 1, -66)
cyberBossFrame.AnchorPoint = Vector2.new(0.5, 0)
cyberBossFrame.BackgroundColor3 = Color3.fromRGB(10, 9, 12)
cyberBossFrame.BackgroundTransparency = 0.12
cyberBossFrame.BorderSizePixel = 0
cyberBossFrame.Visible = false
cyberBossFrame.ZIndex = 80
cyberBossFrame.Parent = gui
addStroke(cyberBossFrame, PALETTE.RedGlow, 1.5, 0.05)
makeCornerBrackets(cyberBossFrame, 10, 2, PALETTE.RedGlow)

local cyberBossName = Instance.new("TextLabel")
cyberBossName.Size = UDim2.new(1, -18, 0, 20)
cyberBossName.Position = UDim2.fromOffset(9, 2)
cyberBossName.BackgroundTransparency = 1
cyberBossName.Font = Enum.Font.Code
cyberBossName.Name = "CyberBossName"
cyberBossName.Text = "BOSS // UNKNOWN"
cyberBossName.TextColor3 = PALETTE.Text
cyberBossName.TextSize = 13
cyberBossName.TextStrokeColor3 = PALETTE.RedDim
cyberBossName.TextStrokeTransparency = 0.25
cyberBossName.ZIndex = 82
cyberBossName.Parent = cyberBossFrame

local cyberBossTrack = Instance.new("Frame")
cyberBossTrack.Size = UDim2.new(1, -18, 0, 16)
cyberBossTrack.Position = UDim2.fromOffset(9, 24)
cyberBossTrack.BackgroundColor3 = PALETTE.PanelAlt
cyberBossTrack.BorderSizePixel = 0
cyberBossTrack.ZIndex = 82
cyberBossTrack.Name = "CyberBossTrack"
cyberBossTrack.Parent = cyberBossFrame
addStroke(cyberBossTrack, PALETTE.RedDim, 1, 0.2)

local cyberBossFill = Instance.new("Frame")
cyberBossFill.Size = UDim2.fromScale(1, 1)
cyberBossFill.BackgroundColor3 = PALETTE.RedGlow
cyberBossFill.BorderSizePixel = 0
cyberBossFill.ZIndex = 83
cyberBossFill.Name = "CyberBossFill"
cyberBossFill.Parent = cyberBossTrack

local cyberBossNumber = Instance.new("TextLabel")
cyberBossNumber.Size = UDim2.new(1, -18, 0, 16)
cyberBossNumber.Position = UDim2.fromOffset(9, 42)
cyberBossNumber.BackgroundTransparency = 1
cyberBossNumber.Font = Enum.Font.Code
cyberBossNumber.Name = "CyberBossNumber"
cyberBossNumber.Text = "0 / 0"
cyberBossNumber.TextColor3 = PALETTE.TextMuted
cyberBossNumber.TextSize = 12
cyberBossNumber.TextXAlignment = Enum.TextXAlignment.Right
cyberBossNumber.ZIndex = 82
cyberBossNumber.Parent = cyberBossFrame

local cyberBossCurrent = nil
local cyberBossVisible = false
local cyberBossTween = nil
local function setCyberBossVisible(show)
	if cyberBossVisible == show then
		return
	end
	cyberBossVisible = show
	if cyberBossTween then
		pcall(function() cyberBossTween:Cancel() end)
	end
	if show then
		cyberBossFrame.Visible = true
		cyberBossFrame.Size = UDim2.fromOffset(560, 58)
		cyberBossFrame.BackgroundTransparency = 0.45
		cyberBossTween = TweenService:Create(cyberBossFrame, TweenInfo.new(0.22, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(560, 58),
			BackgroundTransparency = 0.12,
		})
	else
		cyberBossTween = TweenService:Create(cyberBossFrame, TweenInfo.new(0.18, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(520, 58),
			BackgroundTransparency = 1,
		})
		cyberBossTween.Completed:Once(function()
			if not cyberBossVisible then
				cyberBossFrame.Visible = false
			end
		end)
	end
	cyberBossTween:Play()
end
local BOSS_NAMES = {
	["Jotaro Kujo"] = true,
	["Choso"] = true,
	["The Kamo Remnant"] = true,
	["Chariot Requiem"] = true,
	["Dio Brando"] = true,
	["DIO"] = true,
	["Deku"] = true,
	["Deku Boss"] = true,
	["Roland"] = true,
	["Roland (Boss)"] = true,
	["Kim"] = true,
	["Distorted Kim"] = true,
	["Sukuna"] = true,
	["Toji Fushiguro"] = true,
	["Toji"] = true,
}

local function findActiveBosses()
	local myChar = lp.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local found = {}
	for _, model in ipairs(workspace.Living:GetChildren()) do
		if model:IsA("Model") and model ~= myChar and model.Parent == workspace.Living then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and BOSS_NAMES[model.Name] == true then
				local pos
				pcall(function() pos = model:GetPivot().Position end)
				if pos and myRoot then
					local dist = (pos - myRoot.Position).Magnitude
					if dist <= 250 then
						found[#found + 1] = { model = model, dist = dist }
					end
				end
			end
		end
	end
	table.sort(found, function(a, b) return a.dist < b.dist end)
	return found
end

local cyberBossFrames = { cyberBossFrame }
local function destroyCyberBossFrames()
	for i = 2, #cyberBossFrames do
		pcall(function() cyberBossFrames[i]:Destroy() end)
	end
	cyberBossFrames = { cyberBossFrame }
	cyberBossFrame.Visible = false
end

track(RunService.RenderStepped:Connect(function()
	if cleanedUp then
		return
	end
	local bosses = findActiveBosses()
	local nativeBoss = lp.PlayerGui:FindFirstChild("BossHP")
	local nativeMain = nativeBoss and nativeBoss:FindFirstChild("Main")
	if #bosses == 0 then
		destroyCyberBossFrames()
		if nativeMain then nativeMain.Visible = true end
		return
	end
	if nativeMain then nativeMain.Visible = false end

	while #cyberBossFrames < #bosses do
		local frame = cyberBossFrame:Clone()
		frame.Name = "CyberBossHealthStack"
		frame.Parent = gui
		cyberBossFrames[#cyberBossFrames + 1] = frame
	end
	while #cyberBossFrames > #bosses do
		local frame = table.remove(cyberBossFrames)
		pcall(function() frame:Destroy() end)
	end

	for i, data in ipairs(bosses) do
		local frame = cyberBossFrames[i]
		frame.Visible = true
		frame.Size = UDim2.fromOffset(560, 58)
		frame.Position = UDim2.new(0.5, 0, 1, -66 - ((i - 1) * 64))
		frame.AnchorPoint = Vector2.new(0.5, 0)
		local humanoid = data.model:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local nameLabel = frame:FindFirstChild("CyberBossName", true)
			local numberLabel = frame:FindFirstChild("CyberBossNumber", true)
			local fill = frame:FindFirstChild("CyberBossFill", true)
			local maxHealth = math.max(humanoid.MaxHealth, 1)
			local health = math.clamp(humanoid.Health, 0, maxHealth)
			local ratio = health / maxHealth
			if nameLabel then nameLabel.Text = "â—†â—† // " .. data.model.Name:upper() .. " // â—†â—†" end
			if numberLabel then numberLabel.Text = string.format("%d / %d  â€¢  %.1f%%", math.ceil(health), math.ceil(maxHealth), ratio * 100) end
			if fill then
				fill.Size = UDim2.new(ratio, 0, 1, 0)
				fill.BackgroundColor3 = ratio > 0.55 and PALETTE.RedGlow or (ratio > 0.25 and Color3.fromRGB(255, 170, 72) or Color3.fromRGB(255, 55, 92))
			end
		end
	end
end))

-- title bar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = PALETTE.PanelAlt
topBar.BorderSizePixel = 0
topBar.Parent = window
addStroke(topBar, PALETTE.Red, 1, 0.35)

local hazard = Instance.new("Frame")
hazard.Size = UDim2.new(0, 6, 1, -8)
hazard.Position = UDim2.new(0, 8, 0, 4)
hazard.BackgroundColor3 = PALETTE.Red
hazard.BorderSizePixel = 0
hazard.Parent = topBar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -180, 1, 0)
title.Position = UDim2.new(0, 22, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Code
title.Text = "// PROJECT SAKURA"
title.TextColor3 = PALETTE.Text
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

local badge = Instance.new("TextLabel")
badge.Size = UDim2.fromOffset(96, 24)
badge.Position = UDim2.new(1, -106, 0.5, -12)
badge.BackgroundColor3 = PALETTE.Panel
badge.BorderSizePixel = 0
badge.Font = Enum.Font.Code
badge.Text = "STANDBY"
badge.TextColor3 = PALETTE.TextMuted
badge.TextSize = 12
badge.Parent = topBar
addStroke(badge, PALETTE.RedDim, 1, 0.2)

-- tab bar
local tabBar = Instance.new("ScrollingFrame")
tabBar.Name = "TabRail"
tabBar.Size = UDim2.new(1, 0, 0, 34)
tabBar.Position = UDim2.fromOffset(0, 40)
tabBar.BackgroundColor3 = PALETTE.BgDark
tabBar.BorderSizePixel = 0
tabBar.ScrollBarThickness = 3
tabBar.ScrollBarImageColor3 = PALETTE.RedDim
tabBar.ScrollingDirection = Enum.ScrollingDirection.X
tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
tabBar.CanvasSize = UDim2.new()
tabBar.ElasticBehavior = Enum.ElasticBehavior.Never
tabBar.Parent = window

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local tabPad = Instance.new("UIPadding")
tabPad.PaddingLeft = UDim.new(0, 8)
tabPad.PaddingTop = UDim.new(0, 4)
tabPad.Parent = tabBar

-- content region
local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -74)
content.Position = UDim2.fromOffset(0, 74)
content.BackgroundTransparency = 1
content.Parent = window

local tabButtons = {}
local function makeTab(text, order)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(168, 26)
	b.BackgroundColor3 = PALETTE.Panel
	b.BorderSizePixel = 0
	b.Font = Enum.Font.Code
	b.Text = text
	b.TextColor3 = PALETTE.TextMuted
	b.TextSize = 12
	b.LayoutOrder = order
	b.Parent = tabBar
	addStroke(b, PALETTE.RedDim, 1, 0.35)
	return b
end

local skillTab = makeTab("[ AUTO SKILL ]", 1)
local attachTab = makeTab("[ LIVING ATTACHER ]", 2)
local farmTab = makeTab("[ AUTOFARM ]", 3)
local teleportTab = makeTab("[ TELEPORT ]", 4)
local bossTab = makeTab("[ BOSS FARM ]", 5)
tabButtons.skills = skillTab
tabButtons.attacher = attachTab
tabButtons.autofarm = farmTab
tabButtons.teleport = teleportTab
tabButtons.boss = bossTab

-- ============================================================
-- PAGE 1: AUTO SKILL
-- ============================================================
local skillsPage = Instance.new("Frame")
skillsPage.Size = UDim2.fromScale(1, 1)
skillsPage.BackgroundTransparency = 1
skillsPage.Visible = true
skillsPage.Parent = content

-- state
local BLACKLIST = {
	RMB = true, Z = true, C = true, F = true, P = true, N = true,
	Movement = true, Sprint = true, PlayerList = true,
	Leap = true, Block = true, Pose = true, Taunt = true, Dash = true,
}
local ALIAS = { Q = "Summon", P = "Pose", N = "Taunt", Z = "Leap", F = "Block", C = "Movement" }
local ORDER = { "LMB", "Q", "E", "R", "G", "H", "T", "Y", "X", "V", "B" }

local armed, learned, skillRows, lastCast = {}, {}, {}, {}
local running = false
local casts = 0
local lastKey = "-"
local rrIndex = 0
local castDelay = 0.35
local lmbCount = 3
local LMB_MIN, LMB_MAX = 1, 10
local busyLabel = "-"

-- left panel: list
local sLeft = Instance.new("Frame")
sLeft.Size = UDim2.new(0.5, -12, 1, -16)
sLeft.Position = UDim2.fromOffset(8, 8)
sLeft.BackgroundColor3 = PALETTE.Panel
sLeft.BorderSizePixel = 0
sLeft.Parent = skillsPage
addStroke(sLeft, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(sLeft, 8, 1.5, PALETTE.Red)

local sListHeader = Instance.new("TextLabel")
sListHeader.Size = UDim2.new(1, -16, 0, 24)
sListHeader.Position = UDim2.fromOffset(8, 4)
sListHeader.BackgroundTransparency = 1
sListHeader.Font = Enum.Font.Code
sListHeader.Text = "AUTO SKILL // ACTIVE"
sListHeader.TextColor3 = PALETTE.RedGlow
sListHeader.TextSize = 12
sListHeader.TextXAlignment = Enum.TextXAlignment.Left
sListHeader.TextTruncate = Enum.TextTruncate.AtEnd
sListHeader.Parent = sLeft

local skillList = Instance.new("ScrollingFrame")
skillList.Size = UDim2.new(1, -16, 1, -42)
skillList.Position = UDim2.fromOffset(8, 30)
skillList.BackgroundColor3 = PALETTE.BgDark
skillList.BorderSizePixel = 0
skillList.ScrollBarThickness = 4
skillList.ScrollBarImageColor3 = PALETTE.Red
skillList.CanvasSize = UDim2.new()
skillList.AutomaticCanvasSize = Enum.AutomaticSize.Y
skillList.Parent = sLeft
addStroke(skillList, PALETTE.RedDim, 1, 0.4)

local sLayout = Instance.new("UIListLayout")
sLayout.Padding = UDim.new(0, 4)
sLayout.SortOrder = Enum.SortOrder.LayoutOrder
sLayout.Parent = skillList

local sPad = Instance.new("UIPadding")
sPad.PaddingTop = UDim.new(0, 5)
sPad.PaddingBottom = UDim.new(0, 5)
sPad.PaddingLeft = UDim.new(0, 5)
sPad.PaddingRight = UDim.new(0, 5)
sPad.Parent = skillList

-- right panel: controls
local sRight = Instance.new("Frame")
sRight.Size = UDim2.new(0.5, -12, 1, -16)
sRight.Position = UDim2.new(0.5, 4, 0, 8)
sRight.BackgroundColor3 = PALETTE.Panel
sRight.BorderSizePixel = 0
sRight.Parent = skillsPage
addStroke(sRight, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(sRight, 8, 1.5, PALETTE.Red)

local armedLabel = Instance.new("TextLabel")
armedLabel.Size = UDim2.new(1, -16, 0, 26)
armedLabel.Position = UDim2.fromOffset(8, 8)
armedLabel.BackgroundColor3 = PALETTE.BgDark
armedLabel.BorderSizePixel = 0
armedLabel.Font = Enum.Font.Code
armedLabel.Text = "ARMED: 0/0"
armedLabel.TextColor3 = PALETTE.Text
armedLabel.TextSize = 13
armedLabel.TextXAlignment = Enum.TextXAlignment.Left
armedLabel.Parent = sRight
addStroke(armedLabel, PALETTE.RedDim, 1, 0.3)
do
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 8)
	p.Parent = armedLabel
end

local gateLabel = Instance.new("TextLabel")
gateLabel.Size = UDim2.new(1, -16, 0, 20)
gateLabel.Position = UDim2.fromOffset(8, 38)
gateLabel.BackgroundTransparency = 1
gateLabel.Font = Enum.Font.Code
gateLabel.Text = "GATE: CLEAR"
gateLabel.TextColor3 = PALETTE.Green
gateLabel.TextSize = 11
gateLabel.TextXAlignment = Enum.TextXAlignment.Left
gateLabel.Parent = sRight

-- cast delay slider
local delayHeader = Instance.new("TextLabel")
delayHeader.Size = UDim2.new(1, -16, 0, 18)
delayHeader.Position = UDim2.fromOffset(8, 60)
delayHeader.BackgroundTransparency = 1
delayHeader.Font = Enum.Font.Code
delayHeader.Text = string.format("CAST DELAY: %.2fs", castDelay)
delayHeader.TextColor3 = PALETTE.RedGlow
delayHeader.TextSize = 11
delayHeader.TextXAlignment = Enum.TextXAlignment.Left
delayHeader.Parent = sRight

local delayTrack = Instance.new("Frame")
delayTrack.Size = UDim2.new(1, -16, 0, 16)
delayTrack.Position = UDim2.fromOffset(8, 80)
delayTrack.BackgroundColor3 = PALETTE.BgDark
delayTrack.BorderSizePixel = 0
delayTrack.Parent = sRight
addStroke(delayTrack, PALETTE.Red, 1, 0.25)

local delayFill = Instance.new("Frame")
delayFill.Size = UDim2.new(0.1, 0, 1, 0)
delayFill.BackgroundColor3 = PALETTE.Red
delayFill.BorderSizePixel = 0
delayFill.Parent = delayTrack

local DELAY_MIN, DELAY_MAX = 0.10, 3.00
local draggingDelay = false

local function setDelayFromRatio(ratio)
	local r = math.clamp(ratio, 0, 1)
	castDelay = math.floor((DELAY_MIN + r * (DELAY_MAX - DELAY_MIN)) * 20 + 0.5) / 20
	delayFill.Size = UDim2.new((castDelay - DELAY_MIN) / (DELAY_MAX - DELAY_MIN), 0, 1, 0)
	delayHeader.Text = string.format("CAST DELAY: %.2fs", castDelay)
end
setDelayFromRatio((castDelay - DELAY_MIN) / (DELAY_MAX - DELAY_MIN))

local function updateDelayFromX(x)
	local absX = delayTrack.AbsolutePosition.X
	local absW = math.max(delayTrack.AbsoluteSize.X, 1)
	setDelayFromRatio((x - absX) / absW)
end

-- LMB burst stepper
local lmbHeader = Instance.new("TextLabel")
lmbHeader.Size = UDim2.new(1, -16, 0, 18)
lmbHeader.Position = UDim2.fromOffset(8, 104)
lmbHeader.BackgroundTransparency = 1
lmbHeader.Font = Enum.Font.Code
lmbHeader.Text = "LMB BURST COUNT"
lmbHeader.TextColor3 = PALETTE.RedGlow
lmbHeader.TextSize = 11
lmbHeader.TextXAlignment = Enum.TextXAlignment.Left
lmbHeader.Parent = sRight

local lmbRow = Instance.new("Frame")
lmbRow.Size = UDim2.new(1, -16, 0, 30)
lmbRow.Position = UDim2.fromOffset(8, 124)
lmbRow.BackgroundTransparency = 1
lmbRow.Parent = sRight

local lmbMinus = Instance.new("TextButton")
lmbMinus.Size = UDim2.fromOffset(38, 30)
lmbMinus.BackgroundColor3 = PALETTE.PanelAlt
lmbMinus.BorderSizePixel = 0
lmbMinus.Font = Enum.Font.Code
lmbMinus.Text = "-"
lmbMinus.TextColor3 = PALETTE.Text
lmbMinus.TextSize = 16
lmbMinus.Parent = lmbRow
addStroke(lmbMinus, PALETTE.Red, 1, 0.3)

local lmbValue = Instance.new("TextLabel")
lmbValue.Size = UDim2.new(1, -92, 1, 0)
lmbValue.Position = UDim2.fromOffset(44, 0)
lmbValue.BackgroundColor3 = PALETTE.BgDark
lmbValue.BorderSizePixel = 0
lmbValue.Font = Enum.Font.Code
lmbValue.Text = tostring(lmbCount)
lmbValue.TextColor3 = PALETTE.Text
lmbValue.TextSize = 14
lmbValue.Parent = lmbRow
addStroke(lmbValue, PALETTE.RedDim, 1, 0.3)

local lmbPlus = Instance.new("TextButton")
lmbPlus.Size = UDim2.fromOffset(38, 30)
lmbPlus.Position = UDim2.new(1, -38, 0, 0)
lmbPlus.BackgroundColor3 = PALETTE.PanelAlt
lmbPlus.BorderSizePixel = 0
lmbPlus.Font = Enum.Font.Code
lmbPlus.Text = "+"
lmbPlus.TextColor3 = PALETTE.Text
lmbPlus.TextSize = 16
lmbPlus.Parent = lmbRow
addStroke(lmbPlus, PALETTE.Red, 1, 0.3)

local function setLmbCount(n)
	lmbCount = math.clamp(n, LMB_MIN, LMB_MAX)
	lmbValue.Text = tostring(lmbCount)
end

-- arm / disarm
local armAll = Instance.new("TextButton")
armAll.Size = UDim2.new(0.5, -8, 0, 30)
armAll.Position = UDim2.fromOffset(8, 162)
armAll.BackgroundColor3 = PALETTE.BgDark
armAll.BorderSizePixel = 0
armAll.Font = Enum.Font.Code
armAll.Text = "[ ARM ALL ]"
armAll.TextColor3 = PALETTE.Text
armAll.TextSize = 11
armAll.Parent = sRight
addStroke(armAll, PALETTE.RedDim, 1, 0.25)

local disarm = Instance.new("TextButton")
disarm.Size = UDim2.new(0.5, -8, 0, 30)
disarm.Position = UDim2.new(0.5, 0, 0, 162)
disarm.BackgroundColor3 = PALETTE.BgDark
disarm.BorderSizePixel = 0
disarm.Font = Enum.Font.Code
disarm.Text = "[ DISARM ]"
disarm.TextColor3 = PALETTE.Text
disarm.TextSize = 11
disarm.Parent = sRight
addStroke(disarm, PALETTE.RedDim, 1, 0.25)

local execBtn = Instance.new("TextButton")
execBtn.Size = UDim2.new(1, -16, 0, 46)
execBtn.Position = UDim2.new(0, 8, 1, -58)
execBtn.BackgroundColor3 = PALETTE.PanelAlt
execBtn.BorderSizePixel = 0
execBtn.Font = Enum.Font.Code
execBtn.Text = "[ EXECUTE : OFF ]"
execBtn.TextColor3 = PALETTE.RedGlow
execBtn.TextSize = 15
execBtn.Parent = sRight
addStroke(execBtn, PALETTE.Red, 1.5, 0.15)
makeCornerBrackets(execBtn, 6, 1.5, PALETTE.RedGlow)

-- discovery / casting
local function discover()
	local found, seen = {}, {}
	local pg = lp:FindFirstChild("PlayerGui")
	local ms = pg and pg:FindFirstChild("MobileSupport")
	local frame = ms and ms:FindFirstChild("Frame")
	if frame then
		for _, child in ipairs(frame:GetChildren()) do
			if child:IsA("TextButton") then
				local key = child.Name
				for k, alias in pairs(ALIAS) do
					if alias == key then
						key = k
						break
					end
				end
				if not BLACKLIST[key] and not BLACKLIST[child.Name] and not seen[key] then
					seen[key] = true
					found[#found + 1] = key
				end
			end
		end
	end
	if #found == 0 then
		for _, k in ipairs(ORDER) do
			found[#found + 1] = k
		end
	end
	table.sort(found, function(a, b)
		local ia, ib = table.find(ORDER, a), table.find(ORDER, b)
		if ia and ib then return ia < ib end
		if ia then return true end
		if ib then return false end
		return a < b
	end)
	return found
end

local function busy()
	local char = lp.Character
	if not char then
		return "NOCHAR"
	end
	local cd = char:FindFirstChild("CDValues")
	local uv = char:FindFirstChild("UsedValues")
	for _, name in ipairs({ "Stun", "AttackYield", "OnCooldown" }) do
		if (cd and cd:FindFirstChild(name)) or (uv and uv:FindFirstChild(name)) then
			return name
		end
	end
	return nil
end

local function pressLMB(x, y)
	VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
	task.wait(0.04)
	VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
end

local function skillReady(key)
	local char = lp.Character
	if not char then
		return false
	end
	local cd = char:FindFirstChild("CDValues")
	local uv = char:FindFirstChild("UsedValues")
	for _, container in ipairs({ cd, uv }) do
		if container then
			local node = container:FindFirstChild(key)
			if node then
				if node:IsA("BoolValue") and node.Value then
					return false
				elseif node:IsA("NumberValue") and node.Value > 0 then
					return false
				elseif node:IsA("IntValue") and node.Value > 0 then
					return false
				elseif node:IsA("StringValue") and node.Value ~= "" then
					return false
				end
			end
		end
	end
	return true
end

local function press(key)
	local cam = workspace.CurrentCamera
	local vp = cam.ViewportSize
	local x = 20
	local y = math.floor(vp.Y * 0.5)
	if key == "LMB" then
		pressLMB(x, y)
	elseif key == "RMB" then
		VirtualInputManager:SendMouseButtonEvent(x, y, 1, true, game, 1)
		task.wait(0.04)
		VirtualInputManager:SendMouseButtonEvent(x, y, 1, false, game, 1)
	else
		local code = Enum.KeyCode[key]
		if not code then
			return false
		end
		VirtualInputManager:SendKeyEvent(true, code, false, game)
		task.wait(0.04)
		VirtualInputManager:SendKeyEvent(false, code, false, game)
	end
	return true
end

-- live skill-name learning from the game's cooldown indicator
do
	local remotes = ReplicatedStorage:FindFirstChild("Shared")
		and ReplicatedStorage.Shared:FindFirstChild("Network")
		and ReplicatedStorage.Shared.Network:FindFirstChild("GlobalUsedRemotes")
	local indi = remotes and remotes:FindFirstChild("CooldownIndi")
	if indi and indi:IsA("RemoteEvent") then
		track(indi.OnClientEvent:Connect(function(_, text)
			if type(text) ~= "string" then
				return
			end
			local name, key = string.match(text, "^(.-)%s*%[([^%]]+)%]$")
			if name and key and not learned[key] then
				learned[key] = string.upper(name)
				if skillRows[key] then
					skillRows[key].name.Text = string.format("> %s  Â·  %s", key, learned[key])
				end
			end
		end))
	end
end

local function rowLabel(key)
	return learned[key] and string.format("> %s  Â·  %s", key, learned[key]) or ("> " .. key)
end

local function paintRow(key)
	local row = skillRows[key]
	if not row then
		return
	end
	local on = armed[key] == true
	row.btn.BackgroundColor3 = on and PALETTE.Red or PALETTE.Panel
	row.name.TextColor3 = on and PALETTE.BgDark or PALETTE.Text
	row.state.Text = on and "ON" or "OFF"
	row.state.TextColor3 = on and PALETTE.BgDark or PALETTE.TextMuted
	row.accent.BackgroundColor3 = on and PALETTE.BgDark or PALETTE.RedDim
end

local function refreshArmed()
	local total, count = 0, 0
	for _ in pairs(skillRows) do total = total + 1 end
	for key in pairs(skillRows) do
		if armed[key] then count = count + 1 end
	end
	armedLabel.Text = string.format("ARMED: %d/%d", count, total)
end

local function buildSkillRow(key, index)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 28)
	btn.BackgroundColor3 = PALETTE.Panel
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.LayoutOrder = index
	btn.Parent = skillList
	addStroke(btn, PALETTE.RedDim, 1, 0.35)

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 3, 1, -8)
	accent.Position = UDim2.new(0, 4, 0, 4)
	accent.BackgroundColor3 = PALETTE.RedDim
	accent.BorderSizePixel = 0
	accent.Parent = btn

	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, -58, 1, 0)
	name.Position = UDim2.fromOffset(13, 0)
	name.BackgroundTransparency = 1
	name.Font = Enum.Font.Code
	name.Text = rowLabel(key)
	name.TextColor3 = PALETTE.Text
	name.TextSize = 12
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.Parent = btn

	local state = Instance.new("TextLabel")
	state.Size = UDim2.new(0, 40, 1, 0)
	state.Position = UDim2.new(1, -46, 0, 0)
	state.BackgroundTransparency = 1
	state.Font = Enum.Font.Code
	state.Text = "OFF"
	state.TextColor3 = PALETTE.TextMuted
	state.TextSize = 11
	state.TextXAlignment = Enum.TextXAlignment.Right
	state.Parent = btn

	skillRows[key] = { btn = btn, name = name, state = state, accent = accent }

	track(btn.Activated:Connect(function()
		armed[key] = not armed[key]
		paintRow(key)
		refreshArmed()
	end))

	paintRow(key)
end

local function rebuildSkills()
	for _, child in ipairs(skillList:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	skillRows = {}
	for i, key in ipairs(discover()) do
		if armed[key] == nil then
			armed[key] = false
		end
		buildSkillRow(key, i)
	end
	refreshArmed()
end

local function setRunning(value)
	running = value
	if running then
		execBtn.Text = "[ EXECUTE : ACTIVE ]"
		execBtn.BackgroundColor3 = PALETTE.Red
		execBtn.TextColor3 = PALETTE.BgDark
		badge.Text = "RUNNING"
		badge.TextColor3 = PALETTE.Green
	else
		execBtn.Text = "[ EXECUTE : OFF ]"
		execBtn.BackgroundColor3 = PALETTE.PanelAlt
		execBtn.TextColor3 = PALETTE.RedGlow
		badge.Text = "STANDBY"
		badge.TextColor3 = PALETTE.TextMuted
	end
end

local function skillLoop()
	while running do
		local keys = {}
		for _, key in ipairs(discover()) do
			if armed[key] and skillReady(key) then
				keys[#keys + 1] = key
			end
		end
		if #keys == 0 then
			task.wait(0.15)
			continue
		end

		local picked
		for _ = 1, #keys do
			rrIndex = (rrIndex % #keys) + 1
			local candidate = keys[rrIndex]
			local gap = (candidate == "LMB") and 0.12 or 1.1
			if not lastCast[candidate] or (os.clock() - lastCast[candidate]) >= gap then
				picked = candidate
				break
			end
		end
		if not picked then
			task.wait(0.05)
			continue
		end

		local block = busy()
		if block then
			busyLabel = block
			gateLabel.Text = "GATE: " .. block
			gateLabel.TextColor3 = PALETTE.RedGlow
			task.wait(0.05)
			continue
		end
		gateLabel.Text = "GATE: CLEAR"
		gateLabel.TextColor3 = PALETTE.Green

		if picked == "LMB" then
			for i = 1, lmbCount do
				if not running then
					break
				end
				if press("LMB") then
					casts = casts + 1
					lastKey = "LMB"
				end
				if i < lmbCount and running then
					task.wait(0.13)
				end
			end
			lastCast["LMB"] = os.clock()
		else
			if press(picked) then
				lastCast[picked] = os.clock()
				lastKey = picked
				casts = casts + 1
			end
		end

		local t0 = os.clock()
		while busy() and running and (os.clock() - t0) < 2.5 do
			task.wait(0.04)
		end
		if picked ~= "LMB" then
			task.wait(castDelay)
		else
			task.wait(0.2)
		end
	end
end

track(execBtn.Activated:Connect(function()
	if running then
		setRunning(false)
	else
		setRunning(true)
		task.spawn(skillLoop)
	end
end))
track(armAll.Activated:Connect(function()
	for key in pairs(skillRows) do armed[key] = true end
	for key in pairs(skillRows) do paintRow(key) end
	refreshArmed()
end))
track(disarm.Activated:Connect(function()
	for key in pairs(skillRows) do armed[key] = false end
	for key in pairs(skillRows) do paintRow(key) end
	refreshArmed()
end))

track(lmbMinus.Activated:Connect(function() setLmbCount(lmbCount - 1) end))
track(lmbPlus.Activated:Connect(function() setLmbCount(lmbCount + 1) end))

track(delayTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingDelay = true
		updateDelayFromX(input.Position.X)
	end
end))
track(UserInputService.InputChanged:Connect(function(input)
	if draggingDelay and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		updateDelayFromX(input.Position.X)
	end
end))
track(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingDelay = false
	end
end))

rebuildSkills()
setRunning(false)
setLmbCount(lmbCount)

-- ============================================================
-- PAGE 2: LIVING ATTACHER
-- ============================================================
local attachPage = Instance.new("Frame")
attachPage.Size = UDim2.fromScale(1, 1)
attachPage.BackgroundTransparency = 1
attachPage.Visible = false
attachPage.Parent = content

local LivingFolder = workspace:WaitForChild("Living")

local targetEntries = {}
local selectedKey = nil
local hoveredKey = nil
local isAttaching = false
local positionMode = "Behind"
local distanceValue = 5
local itemButtons = {}
local locatorSliding = false

local function getTargetPart(instance)
	if not instance then
		return nil
	end
	if instance:IsA("BasePart") then
		return instance
	end
	if instance:IsA("Model") then
		return instance:FindFirstChild("HumanoidRootPart")
			or instance.PrimaryPart
			or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function scanLiving()
	local orderedKeys, entries = {}, {}
	local nameCounts = {}
	for _, child in ipairs(LivingFolder:GetChildren()) do
		if getTargetPart(child) then
			local baseName = child.Name
			nameCounts[baseName] = (nameCounts[baseName] or 0) + 1
			local count = nameCounts[baseName]
			local uniqueKey = string.format("%s#%d", baseName, count)
			entries[uniqueKey] = {
				key = uniqueKey,
				name = baseName,
				instance = child,
				duplicateIndex = count,
			}
			table.insert(orderedKeys, uniqueKey)
		end
	end
	for _, key in ipairs(orderedKeys) do
		local entry = entries[key]
		local total = nameCounts[entry.name] or 1
		if total > 1 then
			entry.displayLabel = string.format("%s [%d/%d]", entry.name, entry.duplicateIndex, total)
			entry.headerLabel = string.format("%s (%d/%d)", string.upper(entry.name), entry.duplicateIndex, total)
		else
			entry.displayLabel = entry.name
			entry.headerLabel = string.upper(entry.name)
		end
	end
	table.sort(orderedKeys, function(a, b)
		local ea, eb = entries[a], entries[b]
		if ea.name ~= eb.name then return ea.name < eb.name end
		return ea.duplicateIndex < eb.duplicateIndex
	end)
	return orderedKeys, entries
end

local function getDesiredCFrame(targetPart, mode, dist)
	local baseCF = targetPart.CFrame
	if mode == "Front" then
		local pos = baseCF.Position + (baseCF.LookVector * dist)
		return CFrame.lookAt(pos, targetPart.Position)
	elseif mode == "Behind" then
		local pos = baseCF.Position - (baseCF.LookVector * dist)
		return CFrame.lookAt(pos, pos + baseCF.LookVector)
	elseif mode == "Above" then
		local pos = baseCF.Position + (Vector3.new(0, 1, 0) * dist)
		return CFrame.lookAt(pos, targetPart.Position)
	end
	return baseCF * CFrame.new(0, 0, -dist)
end

-- left: living list
local aLeft = Instance.new("Frame")
aLeft.Size = UDim2.new(0.5, -12, 1, -16)
aLeft.Position = UDim2.fromOffset(8, 8)
aLeft.BackgroundColor3 = PALETTE.Panel
aLeft.BorderSizePixel = 0
aLeft.Parent = attachPage
addStroke(aLeft, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(aLeft, 8, 1.5, PALETTE.Red)

local aListHeader = Instance.new("TextLabel")
aListHeader.Size = UDim2.new(1, -16, 0, 24)
aListHeader.Position = UDim2.fromOffset(8, 4)
aListHeader.BackgroundTransparency = 1
aListHeader.Font = Enum.Font.Code
aListHeader.Text = "WORKSPACE // LIVING"
aListHeader.TextColor3 = PALETTE.RedGlow
aListHeader.TextSize = 12
aListHeader.TextXAlignment = Enum.TextXAlignment.Left
aListHeader.Parent = aLeft

local rescanBtn = Instance.new("TextButton")
rescanBtn.Size = UDim2.new(1, -16, 0, 26)
rescanBtn.Position = UDim2.new(0, 8, 1, -34)
rescanBtn.BackgroundColor3 = PALETTE.PanelAlt
rescanBtn.BorderSizePixel = 0
rescanBtn.Font = Enum.Font.Code
rescanBtn.Text = "[ SCAN TARGETS ]"
rescanBtn.TextColor3 = PALETTE.Text
rescanBtn.TextSize = 12
rescanBtn.Parent = aLeft
addStroke(rescanBtn, PALETTE.Red, 1, 0.3)

local livingList = Instance.new("ScrollingFrame")
livingList.Size = UDim2.new(1, -16, 1, -68)
livingList.Position = UDim2.fromOffset(8, 30)
livingList.BackgroundColor3 = PALETTE.BgDark
livingList.BorderSizePixel = 0
livingList.ScrollBarThickness = 4
livingList.ScrollBarImageColor3 = PALETTE.Red
livingList.CanvasSize = UDim2.new()
livingList.AutomaticCanvasSize = Enum.AutomaticSize.Y
livingList.Parent = aLeft
addStroke(livingList, PALETTE.RedDim, 1, 0.4)

local aLayout = Instance.new("UIListLayout")
aLayout.Padding = UDim.new(0, 4)
aLayout.SortOrder = Enum.SortOrder.LayoutOrder
aLayout.Parent = livingList

local aPad = Instance.new("UIPadding")
aPad.PaddingTop = UDim.new(0, 5)
aPad.PaddingBottom = UDim.new(0, 5)
aPad.PaddingLeft = UDim.new(0, 5)
aPad.PaddingRight = UDim.new(0, 5)
aPad.Parent = livingList

-- right: controls
local aRight = Instance.new("Frame")
aRight.Size = UDim2.new(0.5, -12, 1, -16)
aRight.Position = UDim2.new(0.5, 4, 0, 8)
aRight.BackgroundColor3 = PALETTE.Panel
aRight.BorderSizePixel = 0
aRight.Parent = attachPage
addStroke(aRight, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(aRight, 8, 1.5, PALETTE.Red)

local selectedLabel = Instance.new("TextLabel")
selectedLabel.Size = UDim2.new(1, -16, 0, 26)
selectedLabel.Position = UDim2.fromOffset(8, 8)
selectedLabel.BackgroundColor3 = PALETTE.BgDark
selectedLabel.BorderSizePixel = 0
selectedLabel.Font = Enum.Font.Code
selectedLabel.Text = "TARGET: NONE"
selectedLabel.TextColor3 = PALETTE.Text
selectedLabel.TextSize = 13
selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
selectedLabel.TextTruncate = Enum.TextTruncate.AtEnd
selectedLabel.Parent = aRight
addStroke(selectedLabel, PALETTE.RedDim, 1, 0.3)
do
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 8)
	p.Parent = selectedLabel
end

local posTitle = Instance.new("TextLabel")
posTitle.Size = UDim2.new(1, -16, 0, 20)
posTitle.Position = UDim2.fromOffset(8, 42)
posTitle.BackgroundTransparency = 1
posTitle.Font = Enum.Font.Code
posTitle.Text = "RELATIVE POSITION"
posTitle.TextColor3 = PALETTE.RedGlow
posTitle.TextSize = 11
posTitle.TextXAlignment = Enum.TextXAlignment.Left
posTitle.Parent = aRight

local posRow = Instance.new("Frame")
posRow.Size = UDim2.new(1, -16, 0, 30)
posRow.Position = UDim2.fromOffset(8, 64)
posRow.BackgroundTransparency = 1
posRow.Parent = aRight

local posButtons = {}
local modes = { "Front", "Above", "Behind" }
for idx, modeName in ipairs(modes) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1 / 3, -4, 1, 0)
	b.Position = UDim2.new((idx - 1) / 3, idx == 1 and 0 or 2, 0, 0)
	b.BackgroundColor3 = (modeName == positionMode) and PALETTE.Red or PALETTE.BgDark
	b.BorderSizePixel = 0
	b.Font = Enum.Font.Code
	b.Text = string.upper(modeName)
	b.TextColor3 = (modeName == positionMode) and PALETTE.BgDark or PALETTE.Text
	b.TextSize = 11
	b.Parent = posRow
	addStroke(b, PALETTE.Red, 1, 0.25)
	posButtons[modeName] = b
	track(b.MouseButton1Click:Connect(function()
		positionMode = modeName
		for m, btn in pairs(posButtons) do
			local active = (m == positionMode)
			btn.BackgroundColor3 = active and PALETTE.Red or PALETTE.BgDark
			btn.TextColor3 = active and PALETTE.BgDark or PALETTE.Text
		end
	end))
end

local distHeader = Instance.new("TextLabel")
distHeader.Size = UDim2.new(1, -16, 0, 20)
distHeader.Position = UDim2.fromOffset(8, 102)
distHeader.BackgroundTransparency = 1
distHeader.Font = Enum.Font.Code
distHeader.Text = string.format("DISTANCE: %.1f STUDS", distanceValue)
distHeader.TextColor3 = PALETTE.RedGlow
distHeader.TextSize = 11
distHeader.TextXAlignment = Enum.TextXAlignment.Left
distHeader.Parent = aRight

local distTrack = Instance.new("Frame")
distTrack.Size = UDim2.new(1, -16, 0, 20)
distTrack.Position = UDim2.fromOffset(8, 126)
distTrack.BackgroundColor3 = PALETTE.BgDark
distTrack.BorderSizePixel = 0
distTrack.Parent = aRight
addStroke(distTrack, PALETTE.Red, 1, 0.25)

local distFill = Instance.new("Frame")
distFill.Size = UDim2.new(0.1, 0, 1, 0)
distFill.BackgroundColor3 = PALETTE.Red
distFill.BorderSizePixel = 0
distFill.Parent = distTrack

local DIST_MIN, DIST_MAX = 1, 50
local function setDistanceFromRatio(ratio)
	local r = math.clamp(ratio, 0, 1)
	local raw = DIST_MIN + (r * (DIST_MAX - DIST_MIN))
	distanceValue = math.floor((raw * 2) + 0.5) / 2
	local visual = (distanceValue - DIST_MIN) / (DIST_MAX - DIST_MIN)
	distFill.Size = UDim2.new(math.clamp(visual, 0, 1), 0, 1, 0)
	distHeader.Text = string.format("DISTANCE: %.1f STUDS", distanceValue)
end
setDistanceFromRatio((distanceValue - DIST_MIN) / (DIST_MAX - DIST_MIN))

local function updateDistFromX(x)
	local absX = distTrack.AbsolutePosition.X
	local absW = math.max(distTrack.AbsoluteSize.X, 1)
	setDistanceFromRatio((x - absX) / absW)
end

track(distTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		locatorSliding = true
		updateDistFromX(input.Position.X)
	end
end))
track(UserInputService.InputChanged:Connect(function(input)
	if locatorSliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		updateDistFromX(input.Position.X)
	end
end))
track(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		locatorSliding = false
	end
end))

local attachBtn = Instance.new("TextButton")
attachBtn.Size = UDim2.new(1, -16, 0, 44)
attachBtn.Position = UDim2.new(0, 8, 1, -52)
attachBtn.BackgroundColor3 = PALETTE.PanelAlt
attachBtn.BorderSizePixel = 0
attachBtn.Font = Enum.Font.Code
attachBtn.Text = "[ ATTACH : OFF ]"
attachBtn.TextColor3 = PALETTE.RedGlow
attachBtn.TextSize = 15
attachBtn.Parent = aRight
addStroke(attachBtn, PALETTE.Red, 1.5, 0.15)
makeCornerBrackets(attachBtn, 6, 1.5, PALETTE.RedGlow)

-- ============================================================
-- LOCATOR SIDE SCREEN (perspective + GPS sky view)
-- ============================================================
local locator = Instance.new("Frame")
locator.Name = "TargetLocator"
locator.Size = UDim2.fromOffset(250, 430)
locator.Position = UDim2.new(0.5, 320, 0.5, -215)
locator.BackgroundColor3 = PALETTE.BgDark
locator.BorderSizePixel = 0
locator.Visible = false
locator.ZIndex = 5
locator.Parent = gui
addStroke(locator, PALETTE.Red, 1.5, 0.1)
makeCornerBrackets(locator, 10, 2, PALETTE.RedGlow)

local locTop = Instance.new("Frame")
locTop.Size = UDim2.new(1, 0, 0, 28)
locTop.BackgroundColor3 = PALETTE.PanelAlt
locTop.BorderSizePixel = 0
locTop.ZIndex = 6
locTop.Parent = locator
addStroke(locTop, PALETTE.Red, 1, 0.35)

local locAccent = Instance.new("Frame")
locAccent.Size = UDim2.new(0, 5, 1, -6)
locAccent.Position = UDim2.fromOffset(6, 3)
locAccent.BackgroundColor3 = PALETTE.Red
locAccent.BorderSizePixel = 0
locAccent.ZIndex = 7
locAccent.Parent = locTop

local locTitle = Instance.new("TextLabel")
locTitle.Size = UDim2.new(1, -20, 1, 0)
locTitle.Position = UDim2.fromOffset(16, 0)
locTitle.BackgroundTransparency = 1
locTitle.Font = Enum.Font.Code
locTitle.Text = "LOCATOR // ---"
locTitle.TextColor3 = PALETTE.RedGlow
locTitle.TextSize = 12
locTitle.TextXAlignment = Enum.TextXAlignment.Left
locTitle.TextTruncate = Enum.TextTruncate.AtEnd
locTitle.ZIndex = 7
locTitle.Parent = locTop

-- perspective viewport
local perspVp, perspCam, perspWm = makeViewport(locator, UDim2.fromOffset(8, 36), UDim2.new(1, -16, 0, 150))
perspVp.ZIndex = 6

-- reticle on perspective
local retH = Instance.new("Frame")
retH.Size = UDim2.fromOffset(18, 1)
retH.Position = UDim2.new(0.5, -9, 0.5, 0)
retH.BackgroundColor3 = PALETTE.RedGlow
retH.BackgroundTransparency = 0.35
retH.BorderSizePixel = 0
retH.ZIndex = 8
retH.Parent = perspVp

local retV = Instance.new("Frame")
retV.Size = UDim2.fromOffset(1, 18)
retV.Position = UDim2.new(0.5, 0, 0.5, -9)
retV.BackgroundColor3 = PALETTE.RedGlow
retV.BackgroundTransparency = 0.35
retV.BorderSizePixel = 0
retV.ZIndex = 8
retV.Parent = perspVp

local gpsHeader = Instance.new("TextLabel")
gpsHeader.Size = UDim2.new(1, -16, 0, 16)
gpsHeader.Position = UDim2.fromOffset(8, 190)
gpsHeader.BackgroundTransparency = 1
gpsHeader.Font = Enum.Font.Code
gpsHeader.Text = "SKY // GPS TOP-DOWN"
gpsHeader.TextColor3 = PALETTE.RedGlow
gpsHeader.TextSize = 10
gpsHeader.TextXAlignment = Enum.TextXAlignment.Left
gpsHeader.ZIndex = 6
gpsHeader.Parent = locator

-- GPS sky viewport
local gpsVp, gpsCam, gpsWm = makeViewport(locator, UDim2.fromOffset(8, 208), UDim2.new(1, -16, 0, 140))
gpsVp.ZIndex = 6
gpsCam.FieldOfView = 72

-- GPS crosshair
local gpsCH = Instance.new("Frame")
gpsCH.Size = UDim2.fromOffset(1, 26)
gpsCH.Position = UDim2.new(0.5, 0, 0.5, -13)
gpsCH.BackgroundColor3 = PALETTE.RedGlow
gpsCH.BackgroundTransparency = 0.4
gpsCH.BorderSizePixel = 0
gpsCH.ZIndex = 8
gpsCH.Parent = gpsVp

local gpsCV = Instance.new("Frame")
gpsCV.Size = UDim2.fromOffset(26, 1)
gpsCV.Position = UDim2.new(0.5, -13, 0.5, 0)
gpsCV.BackgroundColor3 = PALETTE.RedGlow
gpsCV.BackgroundTransparency = 0.4
gpsCV.BorderSizePixel = 0
gpsCV.ZIndex = 8
gpsCV.Parent = gpsVp

local locDistLabel = Instance.new("TextLabel")
locDistLabel.Size = UDim2.new(1, -16, 0, 18)
locDistLabel.Position = UDim2.fromOffset(8, 354)
locDistLabel.BackgroundTransparency = 1
locDistLabel.Font = Enum.Font.Code
locDistLabel.Text = "DIST: --- STUDS"
locDistLabel.TextColor3 = PALETTE.Text
locDistLabel.TextSize = 11
locDistLabel.TextXAlignment = Enum.TextXAlignment.Left
locDistLabel.ZIndex = 6
locDistLabel.Parent = locator

local locCoordsLabel = Instance.new("TextLabel")
locCoordsLabel.Size = UDim2.new(1, -16, 0, 20)
locCoordsLabel.Position = UDim2.fromOffset(8, 374)
locCoordsLabel.BackgroundTransparency = 1
locCoordsLabel.Font = Enum.Font.Code
locCoordsLabel.Text = "XYZ: ---, ---, ---"
locCoordsLabel.TextColor3 = PALETTE.TextMuted
locCoordsLabel.TextSize = 10
locCoordsLabel.TextXAlignment = Enum.TextXAlignment.Left
locCoordsLabel.TextTruncate = Enum.TextTruncate.AtEnd
locCoordsLabel.ZIndex = 6
locCoordsLabel.Parent = locator

local function positionLocatorBesideMain()
	local screenSize = gui.AbsoluteSize
	local mainPos = window.AbsolutePosition
	local mainSize = window.AbsoluteSize
	local locSize = locator.AbsoluteSize
	local gap = 12
	local xPos = mainPos.X + mainSize.X + gap
	if xPos + locSize.X > screenSize.X - 8 then
		xPos = math.max(8, mainPos.X - locSize.X - gap)
	end
	local yPos = math.clamp(mainPos.Y + 20, 8, math.max(8, screenSize.Y - locSize.Y - 8))
	locator.Position = UDim2.fromOffset(xPos, yPos)
end

local function clearPreviews()
	for _, child in ipairs(perspWm:GetChildren()) do
		child:Destroy()
	end
	for _, child in ipairs(gpsWm:GetChildren()) do
		child:Destroy()
	end
end

local function cloneClean(instance)
	local ok, clone = pcall(function()
		local c = instance:Clone()
		for _, desc in ipairs(c:GetDescendants()) do
			if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("ModuleScript") then
				desc:Destroy()
			elseif desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
			end
		end
		return c
	end)
	return ok and clone or nil
end

-- ============================================================
-- GPS map: real map geometry around the target, rendered as cheap
-- untextured boxes (no meshes/assets) so it never asset-loads or lags.
-- ============================================================
local GPS_RADIUS = 150        -- studs of map to sample around the target
local GPS_MIN_DIM = 8         -- ignore props smaller than this (keeps structures only)
local GPS_MAX_PARTS = 300     -- hard instance budget
local GPS_VIEW_HEIGHT = 210   -- camera altitude (was 30 -> far too close)
local gpsCenter = nil
local gpsBuiltAt = 0

local function makeBox(src)
	local box = Instance.new("Part")
	box.Anchored = true
	box.CanCollide = false
	box.CanQuery = false
	box.CanTouch = false
	box.CastShadow = false
	box.Material = Enum.Material.SmoothPlastic
	box.Color = src.Color
	box.Transparency = math.clamp(src.Transparency, 0, 0.85)
	box.Size = src.Size
	box.CFrame = src.CFrame
	box.Parent = gpsWm
	return box
end

local function makeBlip(worldPos, color, size)
	local blip = Instance.new("Part")
	blip.Shape = Enum.PartType.Ball
	blip.Anchored = true
	blip.CanCollide = false
	blip.CanQuery = false
	blip.CanTouch = false
	blip.CastShadow = false
	blip.Material = Enum.Material.Neon
	blip.Color = color
	blip.Size = Vector3.new(size, size, size)
	blip.CFrame = CFrame.new(worldPos + Vector3.new(0, 4, 0))
	blip.Parent = gpsWm
	return blip
end

local function buildGpsMap(centerPos, targetInstance)
	for _, child in ipairs(gpsWm:GetChildren()) do
		child:Destroy()
	end

	local found = workspace:GetPartBoundsInRadius(centerPos, GPS_RADIUS)
	local picked = {}
	for _, p in ipairs(found) do
		if p:IsA("BasePart") and p.Anchored and p.Transparency < 0.9 then
			local s = p.Size
			if math.max(s.X, s.Z) >= GPS_MIN_DIM then
				picked[#picked + 1] = p
			end
		end
	end
	if #picked > GPS_MAX_PARTS then
		table.sort(picked, function(a, b)
			return (a.Position - centerPos).Magnitude < (b.Position - centerPos).Magnitude
		end)
		for i = #picked, GPS_MAX_PARTS + 1, -1 do
			picked[i] = nil
		end
	end
	for _, p in ipairs(picked) do
		makeBox(p)
	end

	-- blips: every living entity in range, target in green
	local living = workspace:FindFirstChild("Living")
	if living then
		for _, m in ipairs(living:GetChildren()) do
			if m:IsA("Model") then
				local part = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if part and (part.Position - centerPos).Magnitude <= GPS_RADIUS then
					makeBlip(part.Position, (m == targetInstance) and PALETTE.Green or PALETTE.RedGlow, 6)
				end
			end
		end
	end
	-- local player marker (cyan)
	local me = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if me and (me.Position - centerPos).Magnitude <= GPS_RADIUS then
		makeBlip(me.Position, Color3.fromRGB(86, 226, 255), 7)
	end

	gpsCenter = centerPos
	gpsBuiltAt = os.clock()
end

local function rebuildPreviews(entry)
	clearPreviews()
	if not entry or not entry.instance or not entry.instance.Parent then
		return
	end
	local perspClone = cloneClean(entry.instance)
	if perspClone then
		perspClone.Parent = perspWm
	end
	local root = getTargetPart(entry.instance)
	if root then
		buildGpsMap(root.Position, entry.instance)
	end
end

local function setHoveredTarget(key)
	if cleanedUp then
		return
	end
	if hoveredKey == key then
		return
	end
	hoveredKey = key
	local entry = key and targetEntries[key] or nil
	if entry and entry.instance and entry.instance.Parent and getTargetPart(entry.instance) then
		locTitle.Text = "LOCATOR // " .. entry.headerLabel
		rebuildPreviews(entry)
		positionLocatorBesideMain()
		if page == "attacher" then
			locator.Visible = true
		end
	else
		hoveredKey = nil
		locator.Visible = false
		clearPreviews()
	end
end

local function refreshRowColors()
	for k, btn in pairs(itemButtons) do
		local isSel = (k == selectedKey)
		local isHov = (k == hoveredKey)
		if isSel then
			btn.BackgroundColor3 = PALETTE.Red
			btn.TextColor3 = PALETTE.BgDark
		elseif isHov then
			btn.BackgroundColor3 = PALETTE.PanelAlt
			btn.TextColor3 = PALETTE.RedGlow
		else
			btn.BackgroundColor3 = PALETTE.Panel
			btn.TextColor3 = PALETTE.Text
		end
	end
end

local function selectTarget(key)
	selectedKey = key
	local entry = key and targetEntries[key] or nil
	selectedLabel.Text = entry and ("TARGET: " .. entry.headerLabel) or "TARGET: NONE"
	refreshRowColors()
end

local function rebuildLiving()
	if hoveredKey and not targetEntries[hoveredKey] then
		setHoveredTarget(nil)
	end
	for _, child in ipairs(livingList:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	itemButtons = {}

	local orderedKeys, newEntries = scanLiving()
	targetEntries = newEntries

	for i, key in ipairs(orderedKeys) do
		local entry = targetEntries[key]
		local rowBtn = Instance.new("TextButton")
		rowBtn.Name = key
		rowBtn.LayoutOrder = i
		rowBtn.Size = UDim2.new(1, 0, 0, 26)
		rowBtn.BackgroundColor3 = (key == selectedKey) and PALETTE.Red or PALETTE.Panel
		rowBtn.BorderSizePixel = 0
		rowBtn.Font = Enum.Font.Code
		rowBtn.Text = "> " .. entry.displayLabel
		rowBtn.TextColor3 = (key == selectedKey) and PALETTE.BgDark or PALETTE.Text
		rowBtn.TextSize = 12
		rowBtn.TextXAlignment = Enum.TextXAlignment.Left
		rowBtn.TextTruncate = Enum.TextTruncate.AtEnd
		rowBtn.Parent = livingList
		addStroke(rowBtn, PALETTE.RedDim, 1, 0.3)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 8)
		pad.Parent = rowBtn

		track(rowBtn.MouseButton1Click:Connect(function()
			selectTarget(key)
		end))
		track(rowBtn.MouseEnter:Connect(function()
			setHoveredTarget(key)
			refreshRowColors()
		end))
		track(rowBtn.MouseLeave:Connect(function()
			if hoveredKey == key then
				setHoveredTarget(nil)
				refreshRowColors()
			end
		end))

		itemButtons[key] = rowBtn
	end

	if not selectedKey or not targetEntries[selectedKey] then
		selectTarget(orderedKeys[1])
	else
		selectTarget(selectedKey)
	end
end

local function refreshAttachVisuals()
	if isAttaching then
		attachBtn.Text = "[ ATTACH : ACTIVE ]"
		attachBtn.BackgroundColor3 = PALETTE.Red
		attachBtn.TextColor3 = PALETTE.BgDark
		badge.Text = "LOCKED"
		badge.TextColor3 = PALETTE.Green
	else
		attachBtn.Text = "[ ATTACH : OFF ]"
		attachBtn.BackgroundColor3 = PALETTE.PanelAlt
		attachBtn.TextColor3 = PALETTE.RedGlow
		if not running then
			badge.Text = "STANDBY"
			badge.TextColor3 = PALETTE.TextMuted
		end
	end
end

track(rescanBtn.MouseButton1Click:Connect(rebuildLiving))
track(LivingFolder.ChildAdded:Connect(function()
	if page == "attacher" then
		rebuildLiving()
	end
end))
track(LivingFolder.ChildRemoved:Connect(function(removed)
	local removedSelected = false
	if selectedKey and targetEntries[selectedKey] and targetEntries[selectedKey].instance == removed then
		removedSelected = true
	end
	if hoveredKey and targetEntries[hoveredKey] and targetEntries[hoveredKey].instance == removed then
		setHoveredTarget(nil)
	end
	rebuildLiving()
	if isAttaching and removedSelected then
		isAttaching = false
		refreshAttachVisuals()
	end
end))

track(attachBtn.MouseButton1Click:Connect(function()
	if not isAttaching then
		local entry = selectedKey and targetEntries[selectedKey] or nil
		if not entry or not entry.instance or not entry.instance.Parent or not getTargetPart(entry.instance) then
			selectedLabel.Text = "TARGET: INVALID"
			return
		end
		isAttaching = true
	else
		isAttaching = false
	end
	refreshAttachVisuals()
end))

-- per-frame: locator cameras + attach
track(RunService.Heartbeat:Connect(function()
	local char = lp.Character
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")

	if locator.Visible and hoveredKey then
		local hovEntry = targetEntries[hoveredKey]
		local hovPart = hovEntry and getTargetPart(hovEntry.instance)
		if hovEntry and hovPart and hovPart.Parent then
			positionLocatorBesideMain()
			local pos = hovPart.Position
			-- perspective
			perspCam.CFrame = CFrame.lookAt(pos + Vector3.new(6, 4.5, 6), pos)
			-- top-down sky view (zoomed out over the map)
			gpsCam.CFrame = CFrame.new(pos + Vector3.new(0, GPS_VIEW_HEIGHT, 0)) * CFrame.Angles(-math.pi / 2, 0, 0)
			-- refresh the map snapshot only if it's stale and the target drifted
			if not gpsCenter
				or ((os.clock() - gpsBuiltAt) > 3 and (pos - gpsCenter).Magnitude > 50) then
				buildGpsMap(pos, hovEntry.instance)
			end

			if myRoot then
				locDistLabel.Text = string.format("DIST: %.1f STUDS", (pos - myRoot.Position).Magnitude)
			else
				locDistLabel.Text = "DIST: N/A"
			end
			locCoordsLabel.Text = string.format("XYZ: %.0f, %.0f, %.0f", pos.X, pos.Y, pos.Z)
		else
			setHoveredTarget(nil)
		end
	end

	if not isAttaching or not selectedKey then
		return
	end
	local selEntry = targetEntries[selectedKey]
	local targetPart = selEntry and getTargetPart(selEntry.instance)
	if not myRoot or not targetPart or not targetPart.Parent then
		return
	end
	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.AssemblyAngularVelocity = Vector3.zero
	if _G.CyberBossFarm and _G.CyberBossFarm.active then
		myRoot.CFrame = getDesiredCFrame(targetPart, "Above", 7.5)
	else
		myRoot.CFrame = getDesiredCFrame(targetPart, positionMode, distanceValue)
	end
end))

rebuildLiving()
refreshAttachVisuals()

-- ============================================================
-- PAGE 3: AUTOFARM (ITEM PIPELINE + AUTOSELL)
-- ============================================================
local farmPage
local function buildFarmPage()
	farmPage = Instance.new("Frame")
	farmPage.Size = UDim2.fromScale(1, 1)
	farmPage.BackgroundTransparency = 1
	farmPage.Visible = false
	farmPage.Parent = content

local ItemFolder = workspace:WaitForChild("Item")
local SellRemote = ReplicatedStorage.Shared.Network.GlobalUsedRemotes.SellItem

local ITEM_TARGETS = { Box = true, Barrel = true, Chest = true }
local SELL_EXCLUDE = { HauntedSword = true, HogyokuFragment = true }

local SELL_PRICES = {
	["Arrow"] = "20$",
	["Mysterious Camera"] = "300$",
	["Hamon Manual"] = "250$",
	["Rokakaka"] = "15$",
	["Stop Sign"] = "150$",
	["Stone Mask"] = "200$",
	["Haunted Sword"] = "400$",
	["Spin Manual"] = "250$",
	["Barrel"] = "500$",
	["Bomu Bomu Devil Fruit"] = "800$",
	["Mochi Mochi Devil Fruit"] = "1,300$",
	["Bari Bari Devil Fruit"] = "1,000$",
	["24-Carat Diamond"] = "6,000$",
	["Flammeâ€™s Grimoire (Fake)"] = "6,000$",
	["Hogyoku Fragment"] = "6,000$",
}

local afItemOn = false
local afRequireKey = true
local afNichirinFarmOn = false
local afNichirinOn = false
local afRadius = 5000
local afSellOn = false
local afSellInterval = 20
local afPicked = 0
local afFails = 0
local afTriggered = 0
local afPauseUntil = 0
local afConsecFails = 0
local afSellFires = 0
local afLastPick = "-"
local afLastSellAt = 0
local afPartCooldown = setmetatable({}, { __mode = "k" })
local afSellRows = {}
local afSellAll

local fLeft = Instance.new("Frame")
fLeft.Size = UDim2.new(0.5, -12, 1, -16)
fLeft.Position = UDim2.fromOffset(8, 8)
fLeft.BackgroundColor3 = PALETTE.Panel
fLeft.BorderSizePixel = 0
fLeft.Parent = farmPage
addStroke(fLeft, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(fLeft, 8, 1.5, PALETTE.Red)

local fRight = Instance.new("Frame")
fRight.Size = UDim2.new(0.5, -12, 1, -16)
fRight.Position = UDim2.new(0.5, 4, 0, 8)
fRight.BackgroundColor3 = PALETTE.Panel
fRight.BorderSizePixel = 0
fRight.Parent = farmPage
addStroke(fRight, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(fRight, 8, 1.5, PALETTE.Red)

local fHeader = Instance.new("TextLabel")
fHeader.Size = UDim2.new(1, -16, 0, 22)
fHeader.Position = UDim2.fromOffset(8, 4)
fHeader.BackgroundTransparency = 1
fHeader.Font = Enum.Font.Code
fHeader.Text = "AUTOFARM // AUTO"
fHeader.TextColor3 = PALETTE.RedGlow
fHeader.TextSize = 12
fHeader.TextXAlignment = Enum.TextXAlignment.Left
fHeader.Parent = fLeft

local afLog = Instance.new("ScrollingFrame")
afLog.Size = UDim2.new(1, -16, 1, -366)
afLog.Position = UDim2.fromOffset(8, 358)
afLog.BackgroundColor3 = PALETTE.BgDark
afLog.BorderSizePixel = 0
afLog.ScrollBarThickness = 3
afLog.ScrollBarImageColor3 = PALETTE.RedDim
afLog.CanvasSize = UDim2.new()
afLog.AutomaticCanvasSize = Enum.AutomaticSize.Y
afLog.Parent = fLeft
addStroke(afLog, PALETTE.RedDim, 1, 0.5)
local afLogLayout = Instance.new("UIListLayout")
afLogLayout.Padding = UDim.new(0, 2)
afLogLayout.SortOrder = Enum.SortOrder.LayoutOrder
afLogLayout.Parent = afLog
local afLogPad = Instance.new("UIPadding")
afLogPad.PaddingTop = UDim.new(0, 4)
afLogPad.PaddingLeft = UDim.new(0, 4)
afLogPad.PaddingRight = UDim.new(0, 4)
afLogPad.Parent = afLog

local afLogOrder = 0
local function afLogLine(text)
	if cleanedUp then
		return
	end
	afLogOrder += 1
	local line = Instance.new("TextLabel")
	line.Size = UDim2.new(1, 0, 0, 15)
	line.BackgroundTransparency = 1
	line.Font = Enum.Font.Code
	line.Text = string.format("%s  %s", os.date("%H:%M:%S"), text)
	line.TextColor3 = PALETTE.TextMuted
	line.TextSize = 10
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.TextTruncate = Enum.TextTruncate.AtEnd
	line.LayoutOrder = afLogOrder
	line.Parent = afLog

	local lines = {}
	for _, c in ipairs(afLog:GetChildren()) do
		if c:IsA("TextLabel") then
			table.insert(lines, c)
		end
	end
	if #lines > 60 then
		for i = 1, #lines - 60 do
			lines[i]:Destroy()
		end
	end
	afLog.CanvasPosition = Vector2.new(0, math.huge)
end

local function afButton(parent, text, pos, size, onClick)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = PALETTE.PanelAlt
	b.BorderSizePixel = 0
	b.Font = Enum.Font.Code
	b.Text = text
	b.TextColor3 = PALETTE.Text
	b.TextSize = 11
	b.AutoButtonColor = false
	b.Parent = parent
	addStroke(b, PALETTE.RedDim, 1, 0.3)
	if onClick then
		track(b.Activated:Connect(onClick))
	end
	return b
end

local function afLabel(parent, text, y, size, color)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -16, 0, 16)
	l.Position = UDim2.fromOffset(8, y)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.Code
	l.Text = text
	l.TextColor3 = color or PALETTE.TextMuted
	l.TextSize = size or 10
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Parent = parent
	return l
end

local afItemBtn = afButton(fLeft, "[ ITEM FARM : OFF ]", UDim2.fromOffset(8, 30), UDim2.new(1, -16, 0, 28))
local afKeyBtn = afButton(fLeft, "[ CHEST FARM : ON ]", UDim2.fromOffset(8, 60), UDim2.new(1, -16, 0, 24))
local afNichirinBtn = afButton(fLeft, "[ NICHIRIN FARM : OFF ]", UDim2.fromOffset(8, 86), UDim2.new(1, -16, 0, 24))
local afRadiusLabel = afLabel(fLeft, string.format("RADIUS: %d STUDS", afRadius), 116, 11, PALETTE.RedGlow)
local afRadiusMinus = afButton(fLeft, "[ -1000 ]", UDim2.fromOffset(8, 134), UDim2.fromOffset(78, 22))
local afRadiusPlus = afButton(fLeft, "[ +1000 ]", UDim2.new(1, -86, 0, 134), UDim2.fromOffset(78, 22))
local afSellBtn = afButton(fLeft, "[ AUTOSELL : OFF ]", UDim2.fromOffset(8, 164), UDim2.new(1, -16, 0, 28))
local afIntervalLabel = afLabel(fLeft, string.format("AUTOSELL EVERY %dS", afSellInterval), 194, 11, PALETTE.RedGlow)
local afIntervalMinus = afButton(fLeft, "[ -5s ]", UDim2.fromOffset(8, 212), UDim2.fromOffset(78, 22))
local afIntervalPlus = afButton(fLeft, "[ +5s ]", UDim2.new(1, -86, 0, 212), UDim2.fromOffset(78, 22))
local afSellNow = afButton(fLeft, "[ SELL NOW ]", UDim2.fromOffset(8, 240), UDim2.new(1, -16, 0, 26), function()
	task.spawn(function()
		afSellAll()
	end)
end)

local afStatusLabel = afLabel(fLeft, "STATUS: IDLE", 274, 10, PALETTE.TextMuted)
local afKeyLabel = afLabel(fLeft, "CHEST KEYS: 0", 290, 10)
local afPickLabel = afLabel(fLeft, "PICKED: 0   LAST: -", 306, 10)
local afSellLabel = afLabel(fLeft, "SELL FIRES: 0", 322, 10, PALETTE.TextMuted)
local afCashLabel = afLabel(fLeft, "CASH: $0", 338, 10, PALETTE.Green)

local function afPaintItem()
	afItemBtn.Text = afItemOn and "[ ITEM FARM : ACTIVE ]" or "[ ITEM FARM : OFF ]"
	afItemBtn.BackgroundColor3 = afItemOn and PALETTE.Red or PALETTE.PanelAlt
	afItemBtn.TextColor3 = afItemOn and PALETTE.BgDark or PALETTE.Text
end

local function afPaintKey()
	afKeyBtn.Text = afRequireKey and "[ CHEST FARM : ON ]" or "[ CHEST FARM : OFF ]"
	afKeyBtn.TextColor3 = afRequireKey and PALETTE.RedGlow or PALETTE.Text
end

local function afPaintNichirin()
	afNichirinBtn.Text = afNichirinFarmOn and "[ NICHIRIN FARM : ACTIVE ]" or "[ NICHIRIN FARM : OFF ]"
	afNichirinBtn.BackgroundColor3 = afNichirinFarmOn and PALETTE.Red or PALETTE.PanelAlt
	afNichirinBtn.TextColor3 = afNichirinFarmOn and PALETTE.BgDark or PALETTE.Text
end

local function afPaintSell()
	afSellBtn.Text = afSellOn and "[ AUTOSELL : ACTIVE ]" or "[ AUTOSELL : OFF ]"
	afSellBtn.BackgroundColor3 = afSellOn and PALETTE.Red or PALETTE.PanelAlt
	afSellBtn.TextColor3 = afSellOn and PALETTE.BgDark or PALETTE.Text
end

track(afItemBtn.Activated:Connect(function()
	afItemOn = not afItemOn
	afPaintItem()
	afLogLine(afItemOn and "ITEM FARM ARMED" or "ITEM FARM DISARMED")
end))
track(afKeyBtn.Activated:Connect(function()
	afRequireKey = not afRequireKey
	afPaintKey()
end))
track(afNichirinBtn.Activated:Connect(function()
	afNichirinFarmOn = not afNichirinFarmOn
	afNichirinOn = afNichirinFarmOn
	afPaintNichirin()
	afLogLine(afNichirinFarmOn and "NICHIRIN FARM ARMED" or "NICHIRIN FARM DISARMED")
end))
track(afRadiusMinus.Activated:Connect(function()
	afRadius = math.max(500, afRadius - 1000)
	afRadiusLabel.Text = string.format("RADIUS: %d STUDS", afRadius)
end))
track(afRadiusPlus.Activated:Connect(function()
	afRadius = math.min(100000, afRadius + 1000)
	afRadiusLabel.Text = string.format("RADIUS: %d STUDS", afRadius)
end))
track(afSellBtn.Activated:Connect(function()
	afSellOn = not afSellOn
	afPaintSell()
	afLogLine(afSellOn and "AUTOSELL ARMED" or "AUTOSELL DISARMED")
end))
track(afIntervalMinus.Activated:Connect(function()
	afSellInterval = math.max(5, afSellInterval - 5)
	afIntervalLabel.Text = string.format("AUTOSELL EVERY %dS", afSellInterval)
end))
track(afIntervalPlus.Activated:Connect(function()
	afSellInterval = math.min(120, afSellInterval + 5)
	afIntervalLabel.Text = string.format("AUTOSELL EVERY %dS", afSellInterval)
end))

-- right: sell whitelist
local sellHeader = Instance.new("TextLabel")
sellHeader.Size = UDim2.new(1, -16, 0, 22)
sellHeader.Position = UDim2.fromOffset(8, 4)
sellHeader.BackgroundTransparency = 1
sellHeader.Font = Enum.Font.Code
sellHeader.Text = "SELL WHITELIST // CHXMEI REMOTE"
sellHeader.TextColor3 = PALETTE.RedGlow
sellHeader.TextSize = 12
sellHeader.TextXAlignment = Enum.TextXAlignment.Left
sellHeader.Parent = fRight

local afSellList = Instance.new("ScrollingFrame")
afSellList.Size = UDim2.new(1, -16, 1, -76)
afSellList.Position = UDim2.fromOffset(8, 28)
afSellList.BackgroundColor3 = PALETTE.BgDark
afSellList.BorderSizePixel = 0
afSellList.ScrollBarThickness = 4
afSellList.ScrollBarImageColor3 = PALETTE.Red
afSellList.CanvasSize = UDim2.new()
afSellList.AutomaticCanvasSize = Enum.AutomaticSize.Y
afSellList.Parent = fRight
addStroke(afSellList, PALETTE.RedDim, 1, 0.4)
local afSellLayout = Instance.new("UIListLayout")
afSellLayout.Padding = UDim.new(0, 3)
afSellLayout.SortOrder = Enum.SortOrder.LayoutOrder
afSellLayout.Parent = afSellList
local afSellPad = Instance.new("UIPadding")
afSellPad.PaddingTop = UDim.new(0, 4)
afSellPad.PaddingLeft = UDim.new(0, 4)
afSellPad.PaddingRight = UDim.new(0, 4)
afSellPad.Parent = afSellList

afButton(fRight, "[ SELL ALL ENABLED ]", UDim2.new(0, 8, 1, -40), UDim2.new(1, -16, 0, 26), function()
	task.spawn(function()
		afSellAll()
	end)
end)

local function afPaintSellRow(row)
	local active = row.on and not row.locked
	row.button.BackgroundColor3 = active and PALETTE.Red or PALETTE.Panel
	row.nameLabel.TextColor3 = active and PALETTE.BgDark or (row.locked and PALETTE.TextMuted or PALETTE.Text)
	row.state.Text = row.locked and "LOCK" or (row.on and "ON" or "OFF")
	row.state.TextColor3 = active and PALETTE.BgDark or (row.locked and PALETTE.RedDim or PALETTE.TextMuted)
end

local afSellBuilding = false
local function afBuildSellRows()
	if afSellBuilding or #afSellRows > 0 then
		return
	end
	local sg = lp.PlayerGui:FindFirstChild("SellGUI")
	if not sg then
		return
	end
	afSellBuilding = true
	local order = 0
	for _, d in ipairs(sg:GetDescendants()) do
		local nameLbl = d:IsA("ImageButton") and d:FindFirstChild("Text")
		local priceLbl = d:IsA("ImageButton") and d:FindFirstChild("Price")
		if nameLbl and nameLbl.Text ~= "" and d.Name ~= "Exit" then
			order += 1
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, 0, 0, 22)
			row.BackgroundColor3 = PALETTE.Panel
			row.BorderSizePixel = 0
			row.AutoButtonColor = false
			row.Text = ""
			row.LayoutOrder = order
			row.Parent = afSellList

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Size = UDim2.new(1, -132, 1, 0)
			nameLabel.Position = UDim2.fromOffset(6, 0)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Font = Enum.Font.Code
			nameLabel.Text = nameLbl.Text
			nameLabel.TextColor3 = PALETTE.Text
			nameLabel.TextSize = 10
			nameLabel.TextXAlignment = Enum.TextXAlignment.Left
			nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			nameLabel.Parent = row

			local priceLabel = Instance.new("TextLabel")
			priceLabel.Size = UDim2.fromOffset(68, 1)
			priceLabel.Position = UDim2.new(1, -112, 0, 0)
			priceLabel.BackgroundTransparency = 1
			priceLabel.Font = Enum.Font.Code
			priceLabel.Text = SELL_PRICES[nameLbl.Text] or (priceLbl and priceLbl.Text or "")
			priceLabel.TextColor3 = PALETTE.TextMuted
			priceLabel.TextSize = 9
			priceLabel.TextXAlignment = Enum.TextXAlignment.Right
			priceLabel.TextTruncate = Enum.TextTruncate.AtEnd
			priceLabel.Parent = row

			local state = Instance.new("TextLabel")
			state.Size = UDim2.fromOffset(34, 1)
			state.Position = UDim2.new(1, -36, 0, 0)
			state.BackgroundTransparency = 1
			state.Font = Enum.Font.Code
			state.Text = "ON"
			state.TextSize = 9
			state.TextXAlignment = Enum.TextXAlignment.Right
			state.Parent = row

			local entry = {
				button = row,
				nameLabel = nameLabel,
				state = state,
				label = nameLbl.Text,
				locked = SELL_EXCLUDE[d.Name] == true,
				on = SELL_EXCLUDE[d.Name] ~= true,
			}
			table.insert(afSellRows, entry)
			track(row.Activated:Connect(function()
				if entry.locked then
					afLogLine("PROTECTED: " .. entry.label)
					return
				end
				entry.on = not entry.on
				afPaintSellRow(entry)
			end))
			afPaintSellRow(entry)
		end
	end
	afSellBuilding = false
end

local function afBackpackCounts()
	local counts = {}
	local function add(container)
		if not container then
			return
		end
		for _, c in ipairs(container:GetChildren()) do
			if c:IsA("Tool") then
				counts[c.Name] = (counts[c.Name] or 0) + 1
			end
		end
	end
	add(lp:FindFirstChild("Backpack"))
	add(lp.Character)
	return counts
end

afSellAll = function()
	if not SellRemote then
		return
	end
	local counts = afBackpackCounts()
	local fired = 0
	local names = {}
	for _, row in ipairs(afSellRows) do
		local have = counts[row.label] or 0
		if row.on and not row.locked and have > 0 then
			for _ = 1, math.min(have, 30) do
				SellRemote:FireServer(row.label)
				fired += 1
				task.wait(0.16)
			end
			table.insert(names, string.format("%s x%d", row.label, math.min(have, 30)))
		end
	end
	if fired > 0 then
		afSellFires += fired
		afLogLine(string.format("SELL: %d units (%s)", fired, table.concat(names, ", ")))
	else
		afLogLine("SELL: nothing sellable in bag")
	end
end

local function afKeyCount()
	local n = 0
	local bp = lp:FindFirstChild("Backpack")
	if bp then
		for _, c in ipairs(bp:GetChildren()) do
			if c:IsA("Tool") and c.Name == "Chest Key" then
				n += 1
			end
		end
	end
	local ch = lp.Character
	if ch then
		for _, c in ipairs(ch:GetChildren()) do
			if c:IsA("Tool") and c.Name == "Chest Key" then
				n += 1
			end
		end
	end
	return n
end

local function afInventorySig()
	local n = 0
	local function addTools(container)
		if not container then
			return
		end
		for _, c in ipairs(container:GetChildren()) do
			if c:IsA("Tool") then
				n += 1
			end
		end
	end
	addTools(lp:FindFirstChild("Backpack"))
	addTools(lp.Character)
	local store = lp.Data and lp.Data:FindFirstChild("ItemStorage")
	if store then
		for _, c in ipairs(store:GetChildren()) do
			local num = c:FindFirstChild("Num")
			if num and num:IsA("IntValue") then
				n += num.Value
			end
		end
	end
	return n
end

local function afPositionOf(obj)
	if obj:IsA("BasePart") then
		return obj.Position
	elseif obj:IsA("Model") then
		local ok, pivot = pcall(function()
			return obj:GetPivot().Position
		end)
		return ok and pivot or nil
	end
	return nil
end

local function afPromptOf(obj)
	local ok, prompt = pcall(function()
		return obj:FindFirstChildWhichIsA("ProximityPrompt", true)
	end)
	return ok and prompt or nil
end

local afContainers = {}
local afContainersAt = 0
local function afItemContainers()
	if #afContainers > 0 and (os.clock() - afContainersAt) < 10 then
		return afContainers
	end
	afContainersAt = os.clock()
	local list = {}
	for _, c in ipairs(workspace:GetChildren()) do
		if c.Name:lower():match("^item") then
			list[#list + 1] = c
		end
	end
	if #list == 0 and ItemFolder then
		list[1] = ItemFolder
	end
	afContainers = list
	return list
end

local function afNearestPickup(keys)
	local ch = lp.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return nil
	end
	local now = os.clock()
	local best, bestDist
	for _, folder in ipairs(afItemContainers()) do
		for _, obj in ipairs(folder:GetDescendants()) do
			local isAllowed
			if afNichirinFarmOn then
				isAllowed = obj.Name == "NichirinOres"
			else
				isAllowed = ITEM_TARGETS[obj.Name]
			end
			if isAllowed and (obj:IsA("BasePart") or obj:IsA("Model")) then
				local gated = afRequireKey and obj.Name == "Chest" and keys <= 0
				local cd = afPartCooldown[obj]
				if not gated and (not cd or now >= cd) then
					local prompt = afPromptOf(obj)
					if prompt and prompt.Enabled then
						local pos = afPositionOf(obj)
						if pos then
							local d = (pos - hrp.Position).Magnitude
							if d <= afRadius and (not bestDist or d < bestDist) then
								best, bestDist = obj, d
							end
						end
					end
				end
			end
		end
	end
	return best, bestDist
end

local function afPickup(obj)
	local ch = lp.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp or (hum and hum.Health <= 0) then
		return false
	end
	local prompt = afPromptOf(obj)
	local pos = afPositionOf(obj)
	if not prompt or not pos then
		afPartCooldown[obj] = os.clock() + 60
		return false
	end

	local dir = hrp.Position - pos
	dir = Vector3.new(dir.X, 0, dir.Z)
	if dir.Magnitude < 0.5 then
		dir = Vector3.new(0, 0, 1)
	end
	local stand = pos + dir.Unit * 4.5 + Vector3.new(0, 1.5, 0)
	local sigBefore = afInventorySig()
	local cashBefore = lp.Data.Cash.Value
	local started = os.clock()
	local vim = game:GetService("VirtualInputManager")
	local heldFor = math.max(prompt.HoldDuration + 0.45, 0.75)

	for attempt = 1, 4 do
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.lookAt(stand, pos)

		local settle = os.clock()
		while (os.clock() - settle) < 0.35 do
			if (hrp.Position - stand).Magnitude < 7 then
				break
			end
			task.wait(0.05)
		end

		local triggered = false
		local conn = prompt.Triggered:Connect(function()
			triggered = true
		end)
		pcall(function()
			vim:SendKeyEvent(true, prompt.KeyboardKeyCode, false, game)
		end)
		task.wait(heldFor)
		pcall(function()
			vim:SendKeyEvent(false, prompt.KeyboardKeyCode, false, game)
		end)
		conn:Disconnect()

		local watched = os.clock()
		while (os.clock() - watched) < 2.5 do
			task.wait(0.1)
			if triggered and (obj.Parent == nil or afInventorySig() ~= sigBefore or lp.Data.Cash.Value ~= cashBefore) then
				break
			end
		end

		if triggered and (obj.Parent == nil or afInventorySig() ~= sigBefore or lp.Data.Cash.Value ~= cashBefore) then
			afPartCooldown[obj] = os.clock() + 120
			afPicked += 1
			afConsecFails = 0
			afLastPick = obj.Name
			afLogLine(string.format("LOOT: %s (total %d)", obj.Name, afPicked))
			return true
		end
		if (os.clock() - started) >= 5 then
			break
		end
	end

	afFails += 1
	afConsecFails += 1
	afPartCooldown[obj] = os.clock() + 600
	afLogLine(string.format("SKIP: %s (trig=%d, fails=%d)", obj.Name, afTriggered, afFails))
	if afConsecFails >= 4 then
		afPauseUntil = os.clock() + 60
		afConsecFails = 0
		afLogLine("LOOT PAUSED 60S (server not accepting prompts)")
	end
	return false
end

local ppsOk, pps = pcall(function()
	return game:GetService("ProximityPromptService")
end)
if ppsOk and pps then
	track(pps.PromptTriggered:Connect(function()
		afTriggered += 1
	end))
end

task.spawn(function()
	while not cleanedUp do
		task.wait(0.25)
		local keys = afKeyCount()
		afKeyLabel.Text = string.format("CHEST KEYS: %d", keys)
		afPickLabel.Text = string.format("PICK %d / SKIP %d / TRIG %d", afPicked, afFails, afTriggered)
		afSellLabel.Text = string.format("SELL FIRES: %d", afSellFires)
		afCashLabel.Text = string.format("CASH: $%d", math.floor(lp.Data.Cash.Value))

		if afSellOn and (os.clock() - afLastSellAt) >= afSellInterval then
			afLastSellAt = os.clock()
			task.spawn(function()
				afSellAll()
			end)
		end

		if afItemOn then
			local ch = lp.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then
				afStatusLabel.Text = "STATUS: DEAD - WAITING RESPAWN"
				afStatusLabel.TextColor3 = PALETTE.RedGlow
			elseif os.clock() < afPauseUntil then
				afStatusLabel.Text = string.format("STATUS: PAUSED %ds (loot cooldown)", math.ceil(afPauseUntil - os.clock()))
				afStatusLabel.TextColor3 = PALETTE.RedGlow
			else
				local part, dist = afNearestPickup(keys)
				if part then
					afStatusLabel.Text = string.format("STATUS: LOOTING %s (%d)", part.Name, math.floor(dist or 0))
					afStatusLabel.TextColor3 = PALETTE.Green
					if not afPickup(part) then
						afStatusLabel.Text = "STATUS: SKIPPED " .. part.Name
						afStatusLabel.TextColor3 = PALETTE.RedGlow
					end
				elseif afRequireKey and keys <= 0 then
					afStatusLabel.Text = "STATUS: NO KEYLESS PICKUPS (CHESTS GATED)"
					afStatusLabel.TextColor3 = PALETTE.RedGlow
				else
					afStatusLabel.Text = "STATUS: NO PICKUPS IN RANGE"
					afStatusLabel.TextColor3 = PALETTE.TextMuted
				end
			end
		else
			afStatusLabel.Text = "STATUS: IDLE"
			afStatusLabel.TextColor3 = PALETTE.TextMuted
		end
	end
end)

task.spawn(function()
	for _ = 1, 60 do
		if #afSellRows > 0 then
			afLogLine(string.format("SELL LIST: %d priced items", #afSellRows))
			return
		end
		afBuildSellRows()
		task.wait(0.5)
	end
	afLogLine("SELL LIST: SellGUI never appeared")
end)

afBuildSellRows()
afPaintItem()
afPaintKey()
afPaintSell()
afLogLine("ITEM PIPELINE ONLINE")

_G.CyberFarm = {
	setItem = function(v)
		afItemOn = v == true
		afPaintItem()
	end,
	setSell = function(v)
		afSellOn = v == true
		afPaintSell()
	end,
	setNichirin = function(v)
		afNichirinFarmOn = v == true
		afNichirinOn = afNichirinFarmOn
		afPaintNichirin()
	end,
	sellNow = function()
		task.spawn(function()
			afSellAll()
		end)
	end,
	state = function()
		return afItemOn, afSellOn, afPicked, afSellFires, afFails, afTriggered, afNichirinFarmOn
	end,
}
end
buildFarmPage()

-- ============================================================
-- PAGE 4: TELEPORT LANDMARKS
-- ============================================================
local teleportPage = Instance.new("Frame")
teleportPage.Size = UDim2.fromScale(1, 1)
teleportPage.BackgroundTransparency = 1
teleportPage.Visible = false
teleportPage.Parent = content

local tpPanel = Instance.new("Frame")
tpPanel.Size = UDim2.new(1, -16, 1, -16)
tpPanel.Position = UDim2.fromOffset(8, 8)
tpPanel.BackgroundColor3 = PALETTE.Panel
tpPanel.BorderSizePixel = 0
tpPanel.Parent = teleportPage
addStroke(tpPanel, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(tpPanel, 8, 1.5, PALETTE.Red)

local tpHeader = Instance.new("TextLabel")
tpHeader.Size = UDim2.new(1, -16, 0, 24)
tpHeader.Position = UDim2.fromOffset(8, 4)
tpHeader.BackgroundTransparency = 1
tpHeader.Font = Enum.Font.Code
tpHeader.Text = "TELEPORT // LANDMARKS"
tpHeader.TextColor3 = PALETTE.RedGlow
tpHeader.TextSize = 12
tpHeader.TextXAlignment = Enum.TextXAlignment.Left
tpHeader.Parent = tpPanel

local tpFilter = Instance.new("TextBox")
tpFilter.Size = UDim2.new(1, -16, 0, 24)
tpFilter.Position = UDim2.fromOffset(8, 30)
tpFilter.BackgroundColor3 = PALETTE.BgDark
tpFilter.BorderSizePixel = 0
tpFilter.Font = Enum.Font.Code
tpFilter.Text = ""
tpFilter.PlaceholderText = "SEARCH LANDMARK"
tpFilter.TextColor3 = PALETTE.Text
tpFilter.PlaceholderColor3 = PALETTE.TextMuted
tpFilter.TextSize = 11
tpFilter.TextXAlignment = Enum.TextXAlignment.Left
tpFilter.ClearTextOnFocus = false
tpFilter.Parent = tpPanel
addStroke(tpFilter, PALETTE.RedDim, 1, 0.3)

local tpList = Instance.new("ScrollingFrame")
tpList.Size = UDim2.new(1, -16, 1, -70)
tpList.Position = UDim2.fromOffset(8, 62)
tpList.BackgroundColor3 = PALETTE.BgDark
tpList.BorderSizePixel = 0
tpList.ScrollBarThickness = 4
tpList.ScrollBarImageColor3 = PALETTE.Red
tpList.CanvasSize = UDim2.new()
tpList.AutomaticCanvasSize = Enum.AutomaticSize.Y
tpList.Parent = tpPanel
addStroke(tpList, PALETTE.RedDim, 1, 0.4)

local tpLayout = Instance.new("UIListLayout")
tpLayout.Padding = UDim.new(0, 4)
tpLayout.SortOrder = Enum.SortOrder.LayoutOrder
tpLayout.Parent = tpList
local tpPad = Instance.new("UIPadding")
tpPad.PaddingTop = UDim.new(0, 5)
tpPad.PaddingBottom = UDim.new(0, 5)
tpPad.PaddingLeft = UDim.new(0, 5)
tpPad.PaddingRight = UDim.new(0, 5)
tpPad.Parent = tpList

local tpLandmarks = {
	{"Park", "Park"}, {"Park2", "Park2"}, {"Alley Cave 2", "AlleyCave2"},
	{"Alley Cave Entrance", "AlleyCaveEntrance"}, {"Atlantis", "Atlantis"}, {"Azure Latch", "AzureLatch"},
	{"Azure Latch 2", "AzureLatch2"}, {"Basketball", "Basketball"}, {"Beach", "Beach"},
	{"Blade Cemetery", "BladeCemetery"}, {"Burning Hall", "BurningHall"}, {"Cafe", "Cafe"},
	{"Cave", "Cave"}, {"Choso Hideout", "ChosoHideout"}, {"Dark Alley", "DarkAlley"},
	{"Depth", "Depth"}, {"Dullahan Arena", "DullahanArena"}, {"Field", "Field"},
	{"Forest", "Forest"}, {"Forest 2", "Forest2"}, {"Gallery", "Gallery"},
	{"Grail Room", "GrailRoom"}, {"Green Screen", "GreenScreen"}, {"Hall of Heroes", "HallOfHeroes"},
	{"Holy Grail War", "HolyGrailWar"}, {"Hueco Mundo", "Hueco"}, {"Keter", "Keter"},
	{"Las Noches", "LasNoches"}, {"Library", "Library"}, {"Lighthouse", "Lighthouse"},
	{"Location of Heaven", "LocationOfHeaven"}, {"Menos Forest", "MenosForest"}, {"Mod Office", "ModOffice"},
	{"New Shop", "NewShop"}, {"Nothing There", "NothingThere"}, {"Office", "Office"},
	{"Office 2", "Office2"}, {"Office 3", "Office3"}, {"Park2", "Park2"}, {"Pit", "Pit"},
	{"Restaurant", "Restaurant"}, {"Roka Lab", "RokaLab"}, {"Ruined City", "RuinedCity"},
	{"Shrine", "Shrine"}, {"Skate", "Skate"}, {"Sword Sanctuary", "SwordSanctuary"},
	{"Tallest Peak", "TallestPeak"}, {"Toji Arena", "TojiArena"}, {"Wuthering Heights", "WutheringHeights"},
	{"Wuthering Heights 2", "WutheringHeights2"}, {"Zenin Clan", "ZeninClan"}
}

local tpButtons = {}
local function tpTeleportTo(locationName)
	local location = workspace.Locations:FindFirstChild(locationName)
	if not location then
		return false
	end
	local pos
	if location:IsA("Model") then
		pos = location:GetPivot().Position
	elseif location:IsA("BasePart") then
		pos = location.Position
	elseif location:IsA("CFrameValue") then
		pos = location.Value.Position
	elseif location:IsA("Vector3Value") then
		pos = location.Value
	else
		pos = location:IsA("Attachment") and location.WorldPosition or nil
	end
	if not pos then
		return false
	end
	local ch = lp.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
	return true
end

local function tpRebuild()
	for _, c in ipairs(tpButtons) do
		pcall(function() c:Destroy() end)
	end
	tpButtons = {}
	local query = tpFilter.Text:lower()
	local order = 0
	for _, item in ipairs(tpLandmarks) do
		local label, key = item[1], item[2]
		if query == "" or label:lower():find(query, 1, true) or key:lower():find(query, 1, true) then
			if workspace.Locations:FindFirstChild(key) then
				order += 1
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 28)
				b.BackgroundColor3 = PALETTE.PanelAlt
				b.BorderSizePixel = 0
				b.Font = Enum.Font.Code
				b.Text = "[ " .. label:upper() .. " ]"
				b.TextColor3 = PALETTE.Text
				b.TextSize = 11
				b.AutoButtonColor = false
				b.Parent = tpList
				addStroke(b, PALETTE.RedDim, 1, 0.3)
				track(b.Activated:Connect(function()
					if tpTeleportTo(key) then
						print("[TP] " .. label)
					else
						print("[TP] FAILED " .. label)
					end
				end))
				b.LayoutOrder = order
				tpButtons[#tpButtons + 1] = b
			end
		end
	end
end
track(tpFilter:GetPropertyChangedSignal("Text"):Connect(tpRebuild))
tpRebuild()

-- ============================================================
-- PAGE 5: BOSS FARM
-- ============================================================
local bossPage = Instance.new("Frame")
bossPage.Size = UDim2.fromScale(1, 1)
bossPage.BackgroundTransparency = 1
bossPage.Visible = false
bossPage.Parent = content

local bossLeft = Instance.new("Frame")
bossLeft.Size = UDim2.new(0.5, -12, 1, -16)
bossLeft.Position = UDim2.fromOffset(8, 8)
bossLeft.BackgroundColor3 = PALETTE.Panel
bossLeft.BorderSizePixel = 0
bossLeft.Parent = bossPage
addStroke(bossLeft, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(bossLeft, 8, 1.5, PALETTE.Red)

local bossHeader = Instance.new("TextLabel")
bossHeader.Size = UDim2.new(1, -16, 0, 24)
bossHeader.Position = UDim2.fromOffset(8, 4)
bossHeader.BackgroundTransparency = 1
bossHeader.Font = Enum.Font.Code
bossHeader.Text = "BOSS FARM // TARGET MATRIX"
bossHeader.TextColor3 = PALETTE.RedGlow
bossHeader.TextSize = 12
bossHeader.TextXAlignment = Enum.TextXAlignment.Left
bossHeader.Parent = bossLeft

local bossList = Instance.new("ScrollingFrame")
bossList.Size = UDim2.new(1, -16, 1, -48)
bossList.Position = UDim2.fromOffset(8, 34)
bossList.BackgroundColor3 = PALETTE.BgDark
bossList.BorderSizePixel = 0
bossList.ScrollBarThickness = 4
bossList.ScrollBarImageColor3 = PALETTE.Red
bossList.CanvasSize = UDim2.new()
bossList.AutomaticCanvasSize = Enum.AutomaticSize.Y
bossList.Parent = bossLeft
addStroke(bossList, PALETTE.RedDim, 1, 0.4)
local bossLayout = Instance.new("UIListLayout")
bossLayout.Padding = UDim.new(0, 4)
bossLayout.SortOrder = Enum.SortOrder.LayoutOrder
bossLayout.Parent = bossList
local bossPad = Instance.new("UIPadding")
bossPad.PaddingTop = UDim.new(0, 5)
bossPad.PaddingBottom = UDim.new(0, 5)
bossPad.PaddingLeft = UDim.new(0, 5)
bossPad.PaddingRight = UDim.new(0, 5)
bossPad.Parent = bossList

local bossRight = Instance.new("Frame")
bossRight.Size = UDim2.new(0.5, -12, 1, -16)
bossRight.Position = UDim2.new(0.5, 4, 0, 8)
bossRight.BackgroundColor3 = PALETTE.Panel
bossRight.BorderSizePixel = 0
bossRight.Parent = bossPage
addStroke(bossRight, PALETTE.RedDim, 1.2, 0.2)
makeCornerBrackets(bossRight, 8, 1.5, PALETTE.Red)

local bossControlsHeader = Instance.new("TextLabel")
bossControlsHeader.Size = UDim2.new(1, -16, 0, 24)
bossControlsHeader.Position = UDim2.fromOffset(8, 4)
bossControlsHeader.BackgroundTransparency = 1
bossControlsHeader.Font = Enum.Font.Code
bossControlsHeader.Text = "BOSS FARM // EXECUTION"
bossControlsHeader.TextColor3 = PALETTE.RedGlow
bossControlsHeader.TextSize = 12
bossControlsHeader.TextXAlignment = Enum.TextXAlignment.Left
bossControlsHeader.Parent = bossRight

local bossNames = {
	"Jotaro Kujo", "Choso", "Chariot Requiem", "Dio Brando", "Kim",
	"Deku", "Roland", "Sukuna", "Toji Fushiguro",
}
local bossSelected = nil
local bossFarmOn = false
local collectBossLoot = true

local bossStartBtn = afButton(bossRight, "[ BOSS FARM : OFF ]", UDim2.fromOffset(8, 34), UDim2.new(1, -16, 0, 28))
local bossLootBtn = afButton(bossRight, "[ COLLECT DROPS : ON ]", UDim2.fromOffset(8, 66), UDim2.new(1, -16, 0, 24))
local bossTargetLabel = afLabel(bossRight, "TARGET: NONE", 96, 11, PALETTE.RedGlow)
local bossStatusLabel = afLabel(bossRight, "STATUS: IDLE", 116, 10, PALETTE.TextMuted)

local bossLog = Instance.new("ScrollingFrame")
bossLog.Size = UDim2.new(1, -16, 1, -150)
bossLog.Position = UDim2.fromOffset(8, 142)
bossLog.BackgroundColor3 = PALETTE.BgDark
bossLog.BorderSizePixel = 0
bossLog.ScrollBarThickness = 3
bossLog.ScrollBarImageColor3 = PALETTE.Red
bossLog.CanvasSize = UDim2.new()
bossLog.AutomaticCanvasSize = Enum.AutomaticSize.Y
bossLog.Parent = bossRight
addStroke(bossLog, PALETTE.RedDim, 1, 0.4)
local bossLogLayout = Instance.new("UIListLayout")
bossLogLayout.Padding = UDim.new(0, 2)
bossLogLayout.SortOrder = Enum.SortOrder.LayoutOrder
bossLogLayout.Parent = bossLog
local bossLogOrder = 0
local function bossLogLine(text)
	bossLogOrder += 1
	local line = Instance.new("TextLabel")
	line.Size = UDim2.new(1, 0, 0, 15)
	line.BackgroundTransparency = 1
	line.Font = Enum.Font.Code
	line.Text = string.format("%s  %s", os.date("%H:%M:%S"), text)
	line.TextColor3 = PALETTE.TextMuted
	line.TextSize = 10
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.LayoutOrder = bossLogOrder
	line.Parent = bossLog
	bossLog.CanvasPosition = Vector2.new(0, math.huge)
end

for i, name in ipairs(bossNames) do
	local b = afButton(bossList, "[ " .. name:upper() .. " ]", UDim2.new(), UDim2.new(1, 0, 0, 28), function()
		bossSelected = name
		bossTargetLabel.Text = "TARGET: " .. name
		bossLogLine("TARGET: " .. name)
		for _, child in ipairs(bossList:GetChildren()) do
			if child:IsA("TextButton") then
				child.BackgroundColor3 = child.Text:find(name:upper(), 1, true) and PALETTE.Red or PALETTE.Panel
				child.TextColor3 = child.Text:find(name:upper(), 1, true) and PALETTE.BgDark or PALETTE.Text
			end
		end
	end)
	b.LayoutOrder = i
end

track(bossLootBtn.Activated:Connect(function()
	collectBossLoot = not collectBossLoot
	bossLootBtn.Text = collectBossLoot and "[ COLLECT DROPS : ON ]" or "[ COLLECT DROPS : OFF ]"
	bossLootBtn.BackgroundColor3 = collectBossLoot and PALETTE.Red or PALETTE.PanelAlt
	bossLootBtn.TextColor3 = collectBossLoot and PALETTE.BgDark or PALETTE.Text
	bossLogLine("COLLECT DROPS " .. (collectBossLoot and "ON" or "OFF"))
end))

track(bossStartBtn.Activated:Connect(function()
	if not bossSelected then
		bossStatusLabel.Text = "STATUS: SELECT A TARGET"
		bossStatusLabel.TextColor3 = PALETTE.RedGlow
		return
	end
	bossFarmOn = not bossFarmOn
	bossStartBtn.Text = bossFarmOn and "[ BOSS FARM : ACTIVE ]" or "[ BOSS FARM : OFF ]"
	bossStartBtn.BackgroundColor3 = bossFarmOn and PALETTE.Red or PALETTE.PanelAlt
	bossStartBtn.TextColor3 = bossFarmOn and PALETTE.BgDark or PALETTE.Text
	bossStatusLabel.Text = bossFarmOn and ("STATUS: FARMING " .. bossSelected) or "STATUS: IDLE"
	bossLogLine(bossFarmOn and ("FARM ACTIVE: " .. bossSelected) or "FARM STOPPED")
	if bossFarmOn then
		pcall(function() _G.CyberBossFarm.start(bossSelected) end)
	else
		pcall(function() _G.CyberBossFarm.stop() end)
	end
end))

-- ============================================================
-- TAB SWITCHING
-- ============================================================
local function setTab(name)
	page = name
	skillsPage.Visible = (name == "skills")
	attachPage.Visible = (name == "attacher")
	farmPage.Visible = (name == "autofarm")
	teleportPage.Visible = (name == "teleport")
	bossPage.Visible = (name == "boss")

	for k, b in pairs(tabButtons) do
		local active = (k == name)
		b.BackgroundColor3 = active and PALETTE.Red or PALETTE.Panel
		b.TextColor3 = active and PALETTE.BgDark or PALETTE.TextMuted
		b.Font = active and Enum.Font.Code or Enum.Font.Code
	end

	if name == "attacher" then
		rebuildLiving()
		if hoveredKey and targetEntries[hoveredKey] and getTargetPart(targetEntries[hoveredKey].instance) then
			locator.Visible = true
			positionLocatorBesideMain()
		else
			locator.Visible = false
		end
	else
		locator.Visible = false
	end
end

track(skillTab.Activated:Connect(function() setTab("skills") end))
track(attachTab.Activated:Connect(function() setTab("attacher") end))
track(farmTab.Activated:Connect(function() setTab("autofarm") end))
track(teleportTab.Activated:Connect(function() setTab("teleport") end))
track(bossTab.Activated:Connect(function() setTab("boss") end))

-- ============================================================
-- window drag + visibility toggle
-- ============================================================
do
	local dragging, dragStart, startPos = false, nil, nil
	track(topBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = window.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			if locator.Visible then
				positionLocatorBesideMain()
			end
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

track(UserInputService.InputBegan:Connect(function(input, processed)
	-- RightShift always toggles the whole UI, even if the game consumed the input
	if input.KeyCode == Enum.KeyCode.RightShift then
		cyberGlitchToggle(not window.Visible)
		if not window.Visible then
			locator.Visible = false
		elseif page == "attacher" and hoveredKey then
			locator.Visible = true
		end
		return
	end
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.PageUp then
		setTab("skills")
	elseif input.KeyCode == Enum.KeyCode.PageDown then
		setTab("attacher")
	elseif input.KeyCode == Enum.KeyCode.End then
		setTab("autofarm")
	elseif input.KeyCode == Enum.KeyCode.Home then
		setTab("teleport")
	elseif input.KeyCode == Enum.KeyCode.Insert then
		setTab("boss")
	end
end))

-- auto-scan once the character respawns (and the kit's mobile frame is actually there)
track(lp.CharacterAdded:Connect(function()
	task.wait(0.6)
	local pg = lp:FindFirstChild("PlayerGui")
	local t0 = os.clock()
	while os.clock() - t0 < 6 and not cleanedUp do
		local ms = pg and pg:FindFirstChild("MobileSupport")
		local frame = ms and ms:FindFirstChild("Frame")
		local ready = false
		if frame then
			for _, c in ipairs(frame:GetChildren()) do
				if c:IsA("TextButton") then
					ready = true
					break
				end
			end
		end
		if ready then
			break
		end
		task.wait(0.2)
	end
	rebuildSkills()
	if page == "attacher" then
		rebuildLiving()
	end
end))

_G.CyberBossFarm = {
	active = false,
	name = nil,
	start = function(name)
		name = name or "Choso"
		if _G.CyberBossFarm.active then
			return false
		end
		local model = workspace.Living:FindFirstChild(name)
		if not model then
			return false
		end
		_G.CyberBossFarm.active = true
		_G.CyberBossFarm.name = name
		_G.CyberBossFarm.priorRunning = running
		_G.CyberBossFarm.priorAttaching = isAttaching
		_G.CyberBossFarm.priorSelected = selectedKey
		_G.CyberBossFarm.priorArmed = {}
		for key, value in pairs(armed) do
			_G.CyberBossFarm.priorArmed[key] = value
		end

		rebuildLiving()
		for key, entry in pairs(targetEntries) do
			if entry.instance == model then
				selectTarget(key)
				break
			end
		end
		for key in pairs(skillRows) do
			armed[key] = true
			paintRow(key)
		end
		refreshArmed()
		setRunning(true)
		task.spawn(skillLoop)
		isAttaching = true
		refreshAttachVisuals()

		task.spawn(function()
			while _G.CyberBossFarm.active do
				local current = workspace.Living:FindFirstChild(name)
				if not current then
					break
				end
				local humanoid = current:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.Health <= 0 then
					break
				end
				isAttaching = true
				task.wait(0.25)
			end
			setRunning(_G.CyberBossFarm.priorRunning or false)
			isAttaching = _G.CyberBossFarm.priorAttaching or false
			for key in pairs(armed) do
				armed[key] = _G.CyberBossFarm.priorArmed[key] == true
				if skillRows[key] then paintRow(key) end
			end
			refreshArmed()
			refreshAttachVisuals()
			setCyberBossVisible(false)
			_G.CyberBossFarm.active = false
			_G.CyberBossFarm.name = nil
		end)
		return true
	end,
	stop = function()
		_G.CyberBossFarm.active = false
		setRunning(false)
		isAttaching = false
		refreshAttachVisuals()
		setCyberBossVisible(false)
	end,
}

_G.CyberBossTelemetry = {
	enabled = true,
	log = {},
	bossesSeen = {},
	dropsSeen = {},
}
local bossTelemetry = _G.CyberBossTelemetry
local function telemetryLine(text)
	bossTelemetry.log[#bossTelemetry.log + 1] = {
		time = os.date("%H:%M:%S"),
		text = text,
	}
	if #bossTelemetry.log > 500 then
		table.remove(bossTelemetry.log, 1)
	end
end

track(workspace.Living.ChildAdded:Connect(function(model)
	if not bossTelemetry.enabled then
		return
	end
	task.wait(0.35)
	if BOSS_NAMES[model.Name] == true then
		bossTelemetry.bossesSeen[model.Name] = (bossTelemetry.bossesSeen[model.Name] or 0) + 1
		local h = model:FindFirstChildOfClass("Humanoid")
		local pos
		pcall(function() pos = model:GetPivot().Position end)
		telemetryLine(string.format("SPAWN %s hp=%s pos=%s", model.Name, tostring(h and h.MaxHealth or 0), tostring(pos)))
		if h then
			track(h.Died:Connect(function()
				telemetryLine("DIED " .. model.Name)
				task.wait(0.5)
				for _, d in ipairs(workspace:GetDescendants()) do
					if d:IsA("ProximityPrompt") then
						local text = d.ObjectText or d.Name
						if text:lower():find("loot", 1, true) or text:lower():find("hat", 1, true) or text:lower():find("painting", 1, true) or text:lower():find("exotic", 1, true) then
							bossTelemetry.dropsSeen[text] = (bossTelemetry.dropsSeen[text] or 0) + 1
							telemetryLine("DROP " .. text .. " " .. d.Parent:GetFullName())
						end
					end
				end
			end))
		end
	end
end))

track(workspace.Living.ChildRemoved:Connect(function(model)
	if bossTelemetry.enabled and BOSS_NAMES[model.Name] == true then
		telemetryLine("REMOVED " .. model.Name)
	end
end))

_G.CyberSuiteCleanup = function()
	cleanedUp = true
	running = false
	isAttaching = false
	locatorSliding = false
	draggingDelay = false
	_G.CyberFarm = nil
	_G.CyberBossFarm = nil
	if _G.CyberBossTelemetry then _G.CyberBossTelemetry.enabled = false end
	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	connections = {}
	pcall(function()
		gui:Destroy()
	end)
end

setTab("skills")


print("[UI] PROJECT SAKURA online Â· " .. #skillList:GetChildren() .. " skill nodes Â· " .. #livingList:GetChildren() .. " living nodes")

