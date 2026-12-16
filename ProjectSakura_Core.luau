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
for _, name in ipairs({ "AutoSkillCleanup", "ProjectSakuraLivingAttacherCleanup", "ProjectSakuraCleanup" }) do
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
gui.Name = "ProjectSakura"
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
local function projectSakuraToggle(show)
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
-- PROJECT SAKURA BOSS HEALTH OVERLAY
-- ============================================================
local projectSakuraBossFrame = Instance.new("Frame")
projectSakuraBossFrame.Name = "ProjectSakuraBossHealth"
projectSakuraBossFrame.Size = UDim2.fromOffset(560, 58)
projectSakuraBossFrame.Position = UDim2.new(0.5, 0, 1, -66)
projectSakuraBossFrame.AnchorPoint = Vector2.new(0.5, 0)
projectSakuraBossFrame.BackgroundColor3 = Color3.fromRGB(10, 9, 12)
projectSakuraBossFrame.BackgroundTransparency = 0.12
projectSakuraBossFrame.BorderSizePixel = 0
projectSakuraBossFrame.Visible = false
projectSakuraBossFrame.ZIndex = 80
projectSakuraBossFrame.Parent = gui
addStroke(projectSakuraBossFrame, PALETTE.RedGlow, 1.5, 0.05)
makeCornerBrackets(projectSakuraBossFrame, 10, 2, PALETTE.RedGlow)

local projectSakuraBossName = Instance.new("TextLabel")
projectSakuraBossName.Size = UDim2.new(1, -18, 0, 20)
projectSakuraBossName.Position = UDim2.fromOffset(9, 2)
projectSakuraBossName.BackgroundTransparency = 1
projectSakuraBossName.Font = Enum.Font.Code
projectSakuraBossName.Name = "ProjectSakuraBossName"
projectSakuraBossName.Text = "BOSS // UNKNOWN"
projectSakuraBossName.TextColor3 = PALETTE.Text
projectSakuraBossName.TextSize = 13
projectSakuraBossName.TextStrokeColor3 = PALETTE.RedDim
projectSakuraBossName.TextStrokeTransparency = 0.25
projectSakuraBossName.ZIndex = 82
projectSakuraBossName.Parent = projectSakuraBossFrame

local projectSakuraBossTrack = Instance.new("Frame")
projectSakuraBossTrack.Size = UDim2.new(1, -18, 0, 16)
projectSakuraBossTrack.Position = UDim2.fromOffset(9, 24)
projectSakuraBossTrack.BackgroundColor3 = PALETTE.PanelAlt
projectSakuraBossTrack.BorderSizePixel = 0
projectSakuraBossTrack.ZIndex = 82
projectSakuraBossTrack.Name = "ProjectSakuraBossTrack"
projectSakuraBossTrack.Parent = projectSakuraBossFrame
addStroke(projectSakuraBossTrack, PALETTE.RedDim, 1, 0.2)

local projectSakuraBossFill = Instance.new("Frame")
projectSakuraBossFill.Size = UDim2.fromScale(1, 1)
projectSakuraBossFill.BackgroundColor3 = PALETTE.RedGlow
projectSakuraBossFill.BorderSizePixel = 0
projectSakuraBossFill.ZIndex = 83
projectSakuraBossFill.Name = "ProjectSakuraBossFill"
projectSakuraBossFill.Parent = projectSakuraBossTrack

local projectSakuraBossNumber = Instance.new("TextLabel")
projectSakuraBossNumber.Size = UDim2.new(1, -18, 0, 16)
projectSakuraBossNumber.Position = UDim2.fromOffset(9, 42)
projectSakuraBossNumber.BackgroundTransparency = 1
projectSakuraBossNumber.Font = Enum.Font.Code
projectSakuraBossNumber.Name = "ProjectSakuraBossNumber"
projectSakuraBossNumber.Text = "0 / 0"
projectSakuraBossNumber.TextColor3 = PALETTE.TextMuted
projectSakuraBossNumber.TextSize = 12
projectSakuraBossNumber.TextXAlignment = Enum.TextXAlignment.Right
projectSakuraBossNumber.ZIndex = 82
projectSakuraBossNumber.Parent = projectSakuraBossFrame

local projectSakuraBossCurrent = nil
local projectSakuraBossVisible = false
local projectSakuraBossTween = nil
local function setProjectSakuraBossVisible(show)
	if projectSakuraBossVisible == show then
		return
	end
	projectSakuraBossVisible = show
	if projectSakuraBossTween then
		pcall(function() projectSakuraBossTween:Cancel() end)
	end
	if show then
		projectSakuraBossFrame.Visible = true
		projectSakuraBossFrame.Size = UDim2.fromOffset(560, 58)
		projectSakuraBossFrame.BackgroundTransparency = 0.45
		projectSakuraBossTween = TweenService:Create(projectSakuraBossFrame, TweenInfo.new(0.22, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(560, 58),
			BackgroundTransparency = 0.12,
		})
	else
		projectSakuraBossTween = TweenService:Create(projectSakuraBossFrame, TweenInfo.new(0.18, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(520, 58),
			BackgroundTransparency = 1,
		})
		projectSakuraBossTween.Completed:Once(function()
			if not projectSakuraBossVisible then
				projectSakuraBossFrame.Visible = false
			end
		end)
	end
	projectSakuraBossTween:Play()
end
local BOSS_NAMES = {
	["Jotaro Kujo"] = true,
	["Choso"] = true,
	["The Kamo Remnant"] = true,
	["Chariot Requiem"] = true,
	["Dio Brando"] = true,
	["Dio"] = true,
	["DIO"] = true,
	["Deku"] = true,
	["Greenboy"] = true,
	["GreenBoy"] = true,
	["Deku Boss"] = true,
	["Roland"] = true,
	["Roland (Boss)"] = true,
	["The Black Silence"] = true,
	["Kim"] = true,
	["Distorted Kim"] = true,
	["Distorted Bamboo Hat Kim"] = true,
	["Blade Lineage Swordsman"] = true,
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

local projectSakuraBossFrames = { projectSakuraBossFrame }
local function destroyProjectSakuraBossFrames()
	for i = 2, #projectSakuraBossFrames do
		pcall(function() projectSakuraBossFrames[i]:Destroy() end)
	end
	projectSakuraBossFrames = { projectSakuraBossFrame }
	projectSakuraBossFrame.Visible = false
end

track(RunService.RenderStepped:Connect(function()
	if cleanedUp then
		return
	end
	local bosses = findActiveBosses()
	local nativeBoss = lp.PlayerGui:FindFirstChild("BossHP")
	local nativeMain = nativeBoss and nativeBoss:FindFirstChild("Main")
	if #bosses == 0 then
		destroyProjectSakuraBossFrames()
		if nativeMain then nativeMain.Visible = true end
		return
	end
	if nativeMain then nativeMain.Visible = false end

	while #projectSakuraBossFrames < #bosses do
		local frame = projectSakuraBossFrame:Clone()
		frame.Name = "ProjectSakuraBossHealthStack"
		frame.Parent = gui
		projectSakuraBossFrames[#projectSakuraBossFrames + 1] = frame
	end
	while #projectSakuraBossFrames > #bosses do
		local frame = table.remove(projectSakuraBossFrames)
		pcall(function() frame:Destroy() end)
	end

	for i, data in ipairs(bosses) do
		local frame = projectSakuraBossFrames[i]
		frame.Visible = true
		frame.Size = UDim2.fromOffset(560, 58)
		frame.Position = UDim2.new(0.5, 0, 1, -66 - ((i - 1) * 64))
		frame.AnchorPoint = Vector2.new(0.5, 0)
		local humanoid = data.model:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local nameLabel = frame:FindFirstChild("ProjectSakuraBossName", true)
			local numberLabel = frame:FindFirstChild("ProjectSakuraBossNumber", true)
			local fill = frame:FindFirstChild("ProjectSakuraBossFill", true)
			local maxHealth = math.max(humanoid.MaxHealth, 1)
			local health = math.clamp(humanoid.Health, 0, maxHealth)
			local ratio = health / maxHealth
			if nameLabel then nameLabel.Text = "◆◆ // " .. data.model.Name:upper() .. " // ◆◆" end
			if numberLabel then numberLabel.Text = string.format("%d / %d  •  %.1f%%", math.ceil(health), math.ceil(maxHealth), ratio * 100) end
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

_G.ProjectSakuraCore = {
	window = window,
	tabBar = tabBar,
	content = content,
	PALETTE = PALETTE,
}

_G.ProjectSakuraLog = {
	path = "C:/Users/louis/AppData/Local/Potassium/workspace/pot/ProjectSakura_Log.txt",
	buffer = "",
	startedAt = os.date("%Y-%m-%d %H:%M:%S"),
}
do
	local NL = string.char(10)
	local header = "PROJECT SAKURA SESSION LOG" .. NL
		.. "Started: " .. _G.ProjectSakuraLog.startedAt .. NL
		.. "Player: " .. lp.Name .. " PlaceId: " .. tostring(game.PlaceId) .. NL
		.. "------------------------------------------------------------" .. NL
	_G.ProjectSakuraLog.buffer = header
	pcall(writefile, _G.ProjectSakuraLog.path, header)
	function _G.ProjectSakuraLog.write(msg)
		local line = "[" .. os.date("%H:%M:%S") .. "] " .. tostring(msg) .. NL
		_G.ProjectSakuraLog.buffer ..= line
		pcall(writefile, _G.ProjectSakuraLog.path, _G.ProjectSakuraLog.buffer)
	end
	_G.ProjectSakuraLog.write("Script loaded | Stand=" .. tostring(lp.Data.Stand.Value) .. " " .. tostring(lp.Data.StandName.Value) .. " Mastery=" .. tostring(lp.Data.Mastery.Value) .. " Breakthrough=" .. tostring(lp.Data.Breakthrough.Value) .. " Cash=" .. tostring(lp.Data.Cash.Value))
end

_G.ProjectSakuraSettings = {
	path = "C:/Users/louis/AppData/Local/Potassium/workspace/pot/ProjectSakura_Settings.json",
	loaded = {},
	collectors = {},
	appliers = {},
	pendingSellSel = nil,
	lastSaveAt = 0,
	loadedAt = os.clock(),
}
do
	local HttpService = game:GetService("HttpService")
	local okRaw, raw = pcall(readfile, _G.ProjectSakuraSettings.path)
	if okRaw and type(raw) == "string" and raw ~= "" then
		local okDecode, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if okDecode and type(decoded) == "table" then
			_G.ProjectSakuraSettings.loaded = decoded
		end
	end
	function _G.ProjectSakuraSettings.register(name, collectFn, applyFn)
		_G.ProjectSakuraSettings.collectors[name] = collectFn
		_G.ProjectSakuraSettings.appliers[name] = applyFn
		local slice = _G.ProjectSakuraSettings.loaded[name]
		if slice ~= nil and applyFn then
			pcall(applyFn, slice)
		end
	end
	function _G.ProjectSakuraSettings.saveNow()
		if not cleanedUp and os.clock() - (_G.ProjectSakuraSettings.loadedAt or 0) < 10 then
			return true
		end
		local out = {}
		for k, v in pairs(_G.ProjectSakuraSettings.loaded) do
			out[k] = v
		end
		for name, fn in pairs(_G.ProjectSakuraSettings.collectors) do
			local ok, slice = pcall(fn)
			if ok and slice ~= nil then
				out[name] = slice
			end
		end
		if out.boss and _G.ProjectSakuraSettings.loaded.boss then
			local nb = out.boss.bossSelected
			local ob = _G.ProjectSakuraSettings.loaded.boss.bossSelected
			if (not nb or #nb == 0) and ob and #ob > 0 then
				out.boss.bossSelected = ob
			end
			local nc = out.boss.combatStandId
			local oc = _G.ProjectSakuraSettings.loaded.boss.combatStandId
			if oc and (not nc or nc == 0) then
				out.boss.combatStandId = oc
			end
		end
		local okEncode, encoded = pcall(function()
			return HttpService:JSONEncode(out)
		end)
		if okEncode then
			pcall(writefile, _G.ProjectSakuraSettings.path, encoded)
			_G.ProjectSakuraSettings.lastSaveAt = os.clock()
			if _G.ProjectSakuraLog then
				_G.ProjectSakuraLog.write("[SETTINGS] saved " .. #encoded .. " bytes")
			end
		end
		return okEncode
	end
	task.spawn(function()
		while not cleanedUp do
			task.wait(60)
			if not cleanedUp then
				pcall(_G.ProjectSakuraSettings.saveNow)
				print("[SETTINGS] autosaved")
			end
		end
	end)
end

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
local npcTeleportTab = makeTab("[ NPC TELEPORT ]", 5)


tabButtons.skills = skillTab
tabButtons.attacher = attachTab
tabButtons.autofarm = farmTab
tabButtons.teleport = teleportTab
tabButtons.npcTeleport = npcTeleportTab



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
		local cn = cd and cd:FindFirstChild(name)
		local un = uv and uv:FindFirstChild(name)
		if cn and ((cn:IsA("BoolValue") and cn.Value) or (cn:IsA("NumberValue") and cn.Value > 0) or (cn:IsA("IntValue") and cn.Value > 0)) then
			return name
		end
		if un and ((un:IsA("BoolValue") and un.Value) or (un:IsA("NumberValue") and un.Value > 0) or (un:IsA("IntValue") and un.Value > 0)) then
			return name
		end
	end
	return nil
end

local pressRemoteImpl = (function()
local skillRemoteCache = { cfgMod = nil, cfg = nil, useSkill = nil, Args = nil, ArgVariant = nil }
local holdStarts = {}

local function resolveSkillRemote()
	local char = lp.Character
	local sch = char and char:FindFirstChild("SkillControlHandler", true)
	if sch == skillRemoteCache.lastSch then
		return skillRemoteCache.cfg, skillRemoteCache.useSkill, skillRemoteCache.Args, skillRemoteCache.ArgVariant
	end
	skillRemoteCache.lastSch = sch
	local cfgMod = nil
	local configFolder = sch and sch:FindFirstChild("Configuration", true)
	if configFolder then
		cfgMod = configFolder:FindFirstChild("Keybinds", true)
	end
	if cfgMod and cfgMod ~= skillRemoteCache.cfgMod then
		local ok, cfg = pcall(require, cfgMod)
		if ok and type(cfg) == "table" then
			skillRemoteCache.cfgMod = cfgMod
			skillRemoteCache.cfg = cfg
		end
	end
	if not skillRemoteCache.useSkill then
		local okUtil, util = pcall(require, ReplicatedStorage.Shared.Framework.Utility)
		if okUtil and util and util.Modules and util.Modules.Network then
			local okClient, client = pcall(function()
				return util.Modules.Network.Client("UseSkill")
			end)
			if okClient then
				skillRemoteCache.useSkill = client
			end
		end
	end
	if not skillRemoteCache.Args then
		local okSC, sc = pcall(require, ReplicatedStorage.Shared.Framework.SkillCreator)
		if okSC and type(sc) == "table" then
			skillRemoteCache.Args = sc.Args
			skillRemoteCache.ArgVariant = sc.ArgVariant
		end
	end
	return skillRemoteCache.cfg, skillRemoteCache.useSkill, skillRemoteCache.Args, skillRemoteCache.ArgVariant
end

local function findVariantClone(list, variant)
	local idx = table.find(list, variant)
	if idx then
		return list[idx]
	end
	return nil
end

local function getBoundsClone(cf, size)
	return {
		cf.Position,
		cf:PointToWorldSpace(Vector3.new(size.X / 2, size.Y / 2, size.Z / 2)),
		cf:PointToWorldSpace(Vector3.new(size.X / 2, size.Y / 2, -size.Z / 2)),
		cf:PointToWorldSpace(Vector3.new(-size.X / 2, size.Y / 2, -size.Z / 2)),
		cf:PointToWorldSpace(Vector3.new(-size.X / 2, size.Y / 2, -size.Z / 2)),
		cf:PointToWorldSpace(Vector3.new(size.X / 2, -size.Y / 2, size.Z / 2)),
		cf:PointToWorldSpace(Vector3.new(size.X / 2, -size.Y / 2, -size.Z / 2)),
		cf:PointToWorldSpace(Vector3.new(-size.X / 2, -size.Y / 2, -size.Z / 2)),
		cf:PointToWorldSpace(Vector3.new(-size.X / 2, -size.Y / 2, -size.Z / 2)),
	}
end

local function getEntityBoundClone(entity)
	local hrp = entity.HumanoidRootPart
	local bounds = { hrp.Position }
	table.insert(bounds, hrp.Position)
	local b1 = getBoundsClone(hrp.CFrame, hrp.Size)
	table.move(b1, 1, #b1, #bounds, bounds)
	local bbCF, bbSize = entity:GetBoundingBox()
	local b2 = getBoundsClone(bbCF, bbSize)
	table.move(b2, 1, #b2, #bounds, bounds)
	for _, child in ipairs(entity:GetChildren()) do
		if child:IsA("BasePart") then
			local b3 = getBoundsClone(child.CFrame, child.Size)
			table.move(b3, 1, #b3, #bounds, bounds)
		end
	end
	return bounds
end

local function getComparedEntitiesClone(fn)
	local myChar = lp.Character
	local entities = {}
	for _, child in ipairs(workspace.Living:GetChildren()) do
		local hum = child:FindFirstChild("Humanoid")
		if child:FindFirstChild("HumanoidRootPart") and hum and hum.Health > 0 and child ~= myChar then
			local value = fn(child)
			if value then
				entities[#entities + 1] = { Entity = child, Value = value }
			end
		end
	end
	return entities
end

local function getMousePosClone()
	local shiftlock = lp:FindFirstChild("isShiftlock")
	if not (shiftlock and shiftlock.Value == true and UserInputService.TouchEnabled) then
		return Vector2.zero
	end
	local vp = workspace.CurrentCamera.ViewportSize
	return Vector2.new(vp.X / 2, vp.Y / 2)
end

local function getVictimClone(variants, ArgVariant)
	local nearestChar = findVariantClone(variants, ArgVariant.NearestToCharacter)
	local nearestMouse = findVariantClone(variants, ArgVariant.NearsetToMouse)
	local multi = findVariantClone(variants, ArgVariant.MultiTarget)
	local descending = findVariantClone(variants, ArgVariant.DescendingSorted)
	if not (nearestChar or nearestMouse) then
		return nil
	end
	local compared
	if nearestMouse then
		local elapsed = 0
		compared = nil
		while elapsed < 0.25 do
			elapsed += task.wait(0.03333333333333333)
			compared = getComparedEntitiesClone(function(entity)
				local screenPoint = workspace.CurrentCamera:WorldToScreenPoint(entity.HumanoidRootPart.Position)
				local mousePos = getMousePosClone()
				local magnitude = (Vector2.new(screenPoint.X, screenPoint.Y) - mousePos).Magnitude
				if nearestMouse.Value < magnitude then
					return nil
				end
				local rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Include
				rayParams.FilterDescendantsInstances = { workspace.Map, entity }
				local visible = false
				for _, boundPos in ipairs(getEntityBoundClone(entity)) do
					local viewportPoint = workspace.CurrentCamera:WorldToViewportPoint(boundPos)
					local ray = workspace.CurrentCamera:ViewportPointToRay(viewportPoint.X, viewportPoint.Y)
					local hit = workspace:Raycast(ray.Origin, ray.Direction.Unit * 1000, rayParams)
					if not hit or hit.Instance:IsDescendantOf(entity) then
						visible = true
						break
					end
				end
				if visible then
					return magnitude
				end
				return nil
			end)
		end
	else
		local myChar = lp.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		compared = getComparedEntitiesClone(function(entity)
			local magnitude = (entity.HumanoidRootPart.Position - myRoot.Position).Magnitude
			if magnitude >= nearestChar.Value then
				return nil
			end
			return magnitude
		end)
	end
	if descending then
		table.sort(compared, function(a, b) return a.Value > b.Value end)
	else
		table.sort(compared, function(a, b) return a.Value < b.Value end)
	end
	local entities = {}
	for _, entry in ipairs(compared) do
		entities[#entities + 1] = entry.Entity
	end
	if not multi then
		return entities[1]
	end
	if #entities <= 0 then
		return {}
	end
	local result = {}
	table.move(entities, 1, math.min(multi.Value, #entities), 1, result)
	return result
end

local function onPressClone(key, down, holdOverride)
	local cfg, useSkill, Args, ArgVariant = resolveSkillRemote()
	if not cfg or not useSkill or not Args or not ArgVariant then
		return false
	end
	local specs = cfg[key]
	if not specs then
		return false
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false
	end
	local mouse = lp:GetMouse()
	local out = {}
	local holdValue = nil
	local hasHolding = false
	for i, spec in ipairs(specs) do
		local kind = spec[1]
		local variants = { select(2, unpack(spec)) }
		local optional = table.find(variants, ArgVariant.Optional) ~= nil
		out[i] = false
		if kind == Args.Holding then
			out[i] = down
			hasHolding = true
		end
		if kind == Args.HoldingWithTimeLength then
			hasHolding = true
			if holdOverride ~= nil then
				out[i] = holdOverride
				holdValue = holdOverride
			elseif down then
				local stamp = tick()
				holdStarts[key] = stamp
				local holdAfter = findVariantClone(variants, ArgVariant.HoldAfter)
				if holdAfter then
					task.delay(holdAfter.Value, function()
						if holdStarts[key] == stamp then
							holdStarts[key] = nil
							onPressClone(key, true, holdAfter.Value)
						end
					end)
				end
				return true
			else
				if not holdStarts[key] then
					return false
				end
				out[i] = tick() - holdStarts[key]
				holdValue = out[i]
				holdStarts[key] = nil
			end
		end
		if kind == Args.LookDirection then out[i] = hrp.CFrame.LookVector end
		if kind == Args.RightDirection then out[i] = hrp.CFrame.RightVector end
		if kind == Args.UpDirection then out[i] = hrp.CFrame.UpVector end
		if kind == Args.MouseHit then out[i] = mouse.Hit end
		if kind == Args.MouseTarget then
			if mouse.Target then
				out[i] = mouse.Target
			elseif not optional then
				return false
			end
		end
		if kind == Args.DirectionToVictim then
			local victim = getVictimClone(variants, ArgVariant)
			if victim and victim.HumanoidRootPart then
				out[i] = (victim.HumanoidRootPart.Position - hrp.Position).Unit
			elseif not optional then
				return false
			end
		end
		if kind == Args.Victim then
			local holdAfter = findVariantClone(variants, ArgVariant.HoldAfter)
			if not holdAfter or (holdValue or 0) >= holdAfter.Value then
				local victim = getVictimClone(variants, ArgVariant)
				if victim then
					out[i] = victim
				elseif not optional then
					return false
				end
			end
		end
	end
	if not (hasHolding or down) then
		return false
	end
	useSkill:Fire(true, key, unpack(out))
	return true
end

	return function(key)
		local okRemote = false
		local okCall = pcall(function()
			okRemote = onPressClone(key, true)
			task.wait(0.015)
			onPressClone(key, false)
		end)
		return okCall and okRemote
	end
end)()

local function skillReady(key)
	if key == "LMB" then
		return true
	end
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
	if pressRemoteImpl(key) then
		return true
	end
	if UserInputService:GetFocusedTextBox() then
		return false
	end
	local function guiBlocksMouse()
		local pg = lp.PlayerGui
		if window and window.Visible then
			local centerVp = workspace.CurrentCamera.ViewportSize
			local tl = window.AbsolutePosition
			local br = tl + window.AbsoluteSize
			if centerVp.X / 2 >= tl.X and centerVp.X / 2 <= br.X and centerVp.Y / 2 >= tl.Y and centerVp.Y / 2 <= br.Y then
				return true
			end
		end
		local function guiEnabled(name)
			local g = pg:FindFirstChild(name)
			return g ~= nil and g.Enabled
		end
		if guiEnabled("StandStorage") or guiEnabled("SellGUI") then
			return true
		end
		local menuHolder = pg:FindFirstChild("MenuHolder")
		local menu = menuHolder and menuHolder:FindFirstChild("Menu", true)
		if menu and menu.Visible then
			return true
		end
		local mastery = pg:FindFirstChild("Mastery")
		local outer = mastery and mastery:FindFirstChild("Outer", true)
		if outer and outer.Visible then
			return true
		end
		local mainGui = pg:FindFirstChild("Main")
		local dlg = mainGui and mainGui:FindFirstChild("Dialogue", true)
		if dlg and dlg.Visible then
			return true
		end
		local vp = workspace.CurrentCamera.ViewportSize
		local guiService = game:GetService("GuiService")
		local blockedCenter = false
		pcall(function()
			for _, obj in ipairs(guiService:GetGuiObjectsAtPosition(vp.X / 2, vp.Y / 2)) do
				if obj:IsA("GuiButton") then
					local cur = obj
					local rendered = true
					local isOurs = false
					while cur do
						if cur:IsA("GuiObject") and not cur.Visible then
							rendered = false
							break
						end
						if cur:IsA("ScreenGui") and cur.Name == "ProjectSakura" then
							isOurs = true
							break
						end
						cur = cur.Parent
					end
					if rendered and not isOurs then
						blockedCenter = true
						break
					end
				end
			end
		end)
		if blockedCenter then
			return true
		end
		return false
	end
	if key == "LMB" or key == "RMB" then
		if guiBlocksMouse() then
			return false
		end
		local vp = workspace.CurrentCamera.ViewportSize
		local loc = Vector2.new(vp.X / 2, vp.Y / 2)
		local button = key == "LMB" and 0 or 1
		VirtualInputManager:SendMouseButtonEvent(loc.X, loc.Y, button, true, game, 1)
		task.wait(0.015)
		VirtualInputManager:SendMouseButtonEvent(loc.X, loc.Y, button, false, game, 1)
	else
		local code = Enum.KeyCode[key]
		if not code then
			return false
		end
		VirtualInputManager:SendKeyEvent(true, code, false, game)
		task.wait(0.015)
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
					skillRows[key].name.Text = string.format("> %s  ·  %s", key, learned[key])
				end
			end
		end))
	end
end

local function rowLabel(key)
	return learned[key] and string.format("> %s  ·  %s", key, learned[key]) or ("> " .. key)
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
		_G.ProjectSakuraSkillTick = os.clock()
		local block = busy()
		busyLabel = block or "-"
		gateLabel.Text = block and ("GATE: " .. block) or "GATE: CLEAR"
		gateLabel.TextColor3 = block and PALETTE.RedGlow or PALETTE.Green

		local anyPressed = false
		for _, key in ipairs(discover()) do
			if not running then
				break
			end
			if armed[key] and (key == "LMB" or skillReady(key)) then

				if key == "LMB" then
					for i = 1, lmbCount do
						if not running then
							break
						end
						if press("LMB") then
							casts += 1
							lastKey = "LMB"
							anyPressed = true
							if i < lmbCount then
								task.wait(0.02)
							end
						else
							break
						end
					end
					lastCast["LMB"] = os.clock()
				else
					if press(key) then
						lastCast[key] = os.clock()
						lastKey = key
						casts += 1
						anyPressed = true
					end
				end
			end
		end

		if anyPressed then
			task.wait()
		else
			task.wait(0.03)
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

local hollowAutoOn = false
_G.ProjectSakuraHollowShredArmed = false
local hollowTypes = {
	Frog = false,
	Fishbone = false,
	MenosWeak = false,
	Menos = false,
	Adjuchas = false,
}

local hollowHeader = Instance.new("TextLabel")
hollowHeader.Size = UDim2.new(1,-16,0,18)
hollowHeader.Position = UDim2.fromOffset(8,154)
hollowHeader.BackgroundTransparency = 1
hollowHeader.Font = Enum.Font.Code
hollowHeader.Text = "HOLLOW AUTO FARM"
hollowHeader.TextColor3 = PALETTE.RedGlow
hollowHeader.TextSize = 11
hollowHeader.TextXAlignment = Enum.TextXAlignment.Left
hollowHeader.Parent = aRight

local hollowMain = Instance.new("TextButton")
hollowMain.Size = UDim2.new(1,-16,0,28)
hollowMain.Position = UDim2.fromOffset(8,174)
hollowMain.BackgroundColor3 = PALETTE.PanelAlt
hollowMain.BorderSizePixel = 0
hollowMain.Font = Enum.Font.Code
hollowMain.Text = "[ AUTO HOLLOW : OFF ]"
hollowMain.TextColor3 = PALETTE.RedGlow
hollowMain.TextSize = 11
hollowMain.AutoButtonColor = false
hollowMain.Parent = aRight
addStroke(hollowMain,PALETTE.Red,1,0.25)

local hollowButtons = {}
for i,name in ipairs({ "Frog", "Fishbone", "MenosWeak", "Menos", "Adjuchas" }) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.5,-8,0,22)
	b.Position = UDim2.new((i-1)%2==0 and 0 or 0.5,8,0,206+math.floor((i-1)/2)*24)
	b.BackgroundColor3 = PALETTE.BgDark
	b.BorderSizePixel = 0
	b.Font = Enum.Font.Code
	b.Text = "[ "..name:upper().." : OFF ]"
	b.TextColor3 = PALETTE.TextMuted
	b.TextSize = 9
	b.AutoButtonColor = false
	b.Parent = aRight
	addStroke(b,PALETTE.RedDim,1,0.25)
	hollowButtons[name] = b
	track(b.Activated:Connect(function()
		hollowTypes[name] = not hollowTypes[name]
		b.Text = "[ "..name:upper().." : "..(hollowTypes[name] and "ON" or "OFF").." ]"
		b.BackgroundColor3 = hollowTypes[name] and PALETTE.Red or PALETTE.BgDark
		b.TextColor3 = hollowTypes[name] and PALETTE.BgDark or PALETTE.TextMuted
	end))
end

track(hollowMain.Activated:Connect(function()
	hollowAutoOn = not hollowAutoOn
	hollowMain.Text = hollowAutoOn and "[ AUTO HOLLOW : ACTIVE ]" or "[ AUTO HOLLOW : OFF ]"
	hollowMain.BackgroundColor3 = hollowAutoOn and PALETTE.Red or PALETTE.PanelAlt
	hollowMain.TextColor3 = hollowAutoOn and PALETTE.BgDark or PALETTE.RedGlow
	if hollowAutoOn then
		_G.ProjectSakuraHollowShredArmed = false
		for key in pairs(skillRows) do armed[key]=true paintRow(key) end
		refreshArmed()
		isAttaching=false
		setRunning(false)
		refreshAttachVisuals()
	else
		_G.ProjectSakuraHollowShredGen = (_G.ProjectSakuraHollowShredGen or 0) + 1
		_G.ProjectSakuraHollowShredAlive = false
		isAttaching=false
		setRunning(false)
		refreshAttachVisuals()
	end
end))

track(RunService.RenderStepped:Connect(function()
	if not hollowAutoOn then
		return
	end
	selectedKey = nil
	if lp:GetAttribute("InsideZone") ~= "Hueco" then
		return
	end
	local best, bestDist
	for _,model in ipairs(LivingFolder:GetChildren()) do
		if model:IsA("Model") and model~=lp.Character and not model.Name:lower():find("barragan",1,true) then
			local allowed=false
			local lower=model.Name:lower()
			if hollowTypes.Frog and lower:find("frog",1,true) then allowed=true end
			if hollowTypes.Fishbone and lower:find("fishbone",1,true) then allowed=true end
			if hollowTypes.MenosWeak and (lower:find("menos weak",1,true) or lower:find("menosweak",1,true)) then allowed=true end
			if hollowTypes.Menos and lower:find("menos",1,true) and not lower:find("weak",1,true) then allowed=true end
			if hollowTypes.Adjuchas and lower:find("adjuchas",1,true) then allowed=true end
			if allowed then
				local h=model:FindFirstChildOfClass("Humanoid")
				local root=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
				local myRoot=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				if h and h.Health>0 and root and myRoot then
					local dist=(root.Position-myRoot.Position).Magnitude
					if not bestDist or dist<bestDist then best,bestDist=model,dist end
				end
			end
		end
	end
	if best then
		isAttaching = true
		_G.ProjectSakuraHollowAutoTarget = best
		-- Midknight (311): shred watcher drives hollow combat too (while boss
		-- farm is armed); never start AutoSkill over it.
		local shredHollow = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.combatStandId == 311 and lp.Data.Stand.Value == 311
		if shredHollow and running then
			setRunning(false)
		end
		if shredHollow and not (_G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active) and not _G.ProjectSakuraHollowShredAlive then
			-- Independent hollow shred thread (boss farm OFF): same windup-skip
			-- cast/lure/reset loop as the boss watcher, hollow target only.
			-- Exits itself if boss farm gets armed (boss thread takes over).
			_G.ProjectSakuraHollowShredAlive = true
			_G.ProjectSakuraHollowShredGen = (_G.ProjectSakuraHollowShredGen or 0) + 1
			local myGenH = _G.ProjectSakuraHollowShredGen
			task.spawn(function()
				local hPhase = "idle"
				local hLastHp, hStableAt = nil, 0
				local hTicked, hTickedAt, hHighTp = false, 0, false
				local hFlip, hSafeSide, hNextCastAt, hResetAt = false, 0, 0, 0
				local function hLog(msg)
					if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[BOSS FARM] NEW DAWN SHRED: " .. msg) end
				end
				local function hPress(k)
					local code = Enum.KeyCode[k]
					if code then
						VirtualInputManager:SendKeyEvent(true, code, false, game)
						task.wait(0.06)
						VirtualInputManager:SendKeyEvent(false, code, false, game)
					end
				end
				local function hOk()
					local bf2 = _G.ProjectSakuraBossFarm
					return bf2 ~= nil and not bf2.active and bf2.combatStandId == 311 and lp.Data.Stand.Value == 311 and not running and hollowAutoOn
				end
				while _G.ProjectSakuraHollowShredGen == myGenH do
					task.wait(0.1)
					local farm = _G.ProjectSakuraBossFarm
					if farm then
						farm._shredTick = os.clock()
						if farm._shredParkPos then farm._shredParkPos.at = os.clock() end
					end
					local hollowModel = _G.ProjectSakuraHollowAutoTarget
					local hollowHum = hollowModel and hollowModel:FindFirstChildOfClass("Humanoid")
					local engagedH = hollowAutoOn and hollowModel ~= nil and hollowHum ~= nil and hollowHum.Health > 0 and hOk() and not (farm and farm._held) and not (farm and farm._looting)
					if not engagedH then
						if hPhase ~= "idle" then
							hPhase = "idle"
							if farm then farm._shredParkPos = nil end
						end
					else
						local boss = hollowModel
						local bHum = hollowHum
						local shTargetName = boss.Name
						if not boss or not bHum or bHum.Health <= 0 then
							hPhase = "idle"
							farm._shredParkPos = nil
						elseif hPhase == "idle" then
							local bpos = nil
							pcall(function() bpos = boss:GetPivot().Position end)
							local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
							local pHum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
							if bpos and hrp and pHum and pHum.Health > 0 and os.clock() < hNextCastAt then
								farm._shredParkPos = { pos = bpos, height = 80, at = os.clock() }
							end
							if bpos and hrp and pHum and pHum.Health > 0 and os.clock() >= hNextCastAt then
								local castChar = lp.Character
								local safePos = nil
								do
									local rpSafe = RaycastParams.new()
									rpSafe.FilterType = Enum.RaycastFilterType.Exclude
									rpSafe.FilterDescendantsInstances = { boss, lp.Character }
									local function groundOK(cand)
										local hitS = workspace:Raycast(cand + Vector3.new(0, 10, 0), Vector3.new(0, -40, 0), rpSafe)
										return hitS ~= nil and math.abs(hitS.Position.Y - bpos.Y) < 8 and hitS.Normal.Y > 0.7
									end
									local sideOffs = {
										Vector3.new(0, 0, 25),
										Vector3.new(0, 0, -25),
										Vector3.new(25, 0, 0),
										Vector3.new(-25, 0, 0),
										Vector3.new(18, 0, 18),
										Vector3.new(-18, 0, 18),
										Vector3.new(18, 0, -18),
										Vector3.new(-18, 0, -18),
									}
									for tries = 1, #sideOffs do
										local cand = bpos + sideOffs[((hSafeSide + tries - 1) % #sideOffs) + 1]
										if groundOK(cand) then
											safePos = cand
											break
										end
									end
									if not safePos then
										safePos = bpos + Vector3.new(0, 0, 25)
									end
								end
								local flamePos = safePos
								local safeCF = CFrame.lookAt(safePos + Vector3.new(0, 2, 0), bpos)
								farm._shredParkPos = { pos = safePos, height = 6, freefall = true, at = os.clock() }
								hrp.AssemblyLinearVelocity = Vector3.zero
								hrp.CFrame = safeCF
								local settle0 = os.clock()
								local settleState = "none"
								local groundedSince = nil
								local castAborted = false
								local groundedNow = false
								local okSettle, errSettle = pcall(function()
									while os.clock() - settle0 < 3 do
										if _G.ProjectSakuraHollowShredGen ~= myGenH or not hOk() then break end
										isAttaching = false
										if farm._shredParkPos then farm._shredParkPos.at = os.clock() end
										if lp.Character ~= castChar then
											castAborted = true
											break
										end
										local ph2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
										local bposNow = nil
										pcall(function() bposNow = boss:GetPivot().Position end)
										if bposNow then
											bpos = bposNow
										end
										if ph2 then
											if ph2.Health <= 0 then
												castAborted = true
												break
											end
											local okSt, st2 = pcall(function() return ph2:GetState() end)
											settleState = tostring(st2) .. "/" .. tostring(ph2.FloorMaterial)
											groundedNow = ph2.FloorMaterial ~= Enum.Material.Air and okSt and st2 == Enum.HumanoidStateType.Running and hrp.AssemblyLinearVelocity.Magnitude < 2
											if groundedNow then
												if not groundedSince then
													groundedSince = os.clock()
												end
												if os.clock() - groundedSince >= 0.25 then
													break
												end
											else
												groundedSince = nil
											end
										end
										task.wait(0.1)
									end
								end)
								if not okSettle then
									castAborted = true
									hLog("settle error " .. tostring(errSettle))
								end
								if not groundedNow then
									castAborted = true
								end
								local okCast, errCast = pcall(function()
									local distNowPre = (hrp.Position - bpos).Magnitude
									if castAborted or lp.Character ~= castChar then
										farm._shredParkPos = nil
										hNextCastAt = os.clock() + 5
										hSafeSide = (hSafeSide + 1) % 8
										hLog("cast aborted (player died/not grounded) -> retry (safeSide=" .. tostring(hSafeSide) .. " settle=[" .. settleState .. "])")
									else
										isAttaching = false
										hPress("Q")
										task.wait(0.1)
										hPress("G")
										task.wait(0.15)
										local bpos2 = nil
										pcall(function() bpos2 = boss:GetPivot().Position end)
										if bpos2 then
											bpos = bpos2
										end
										local lookH = Vector3.new(0, 0, 1)
										local bhrp = nil
										pcall(function() bhrp = boss:FindFirstChild("HumanoidRootPart") end)
										if bhrp then
											local lv = bhrp.CFrame.LookVector
											local lh = Vector3.new(lv.X, 0, lv.Z)
											if lh.Magnitude > 0.1 then
												lookH = lh.Unit
											end
										end
										local behindPos = bpos - lookH * 3
										flamePos = behindPos
										isAttaching = false
										farm._shredParkPos = { pos = flamePos, height = 6, freefall = true, at = os.clock() }
										hrp.AssemblyLinearVelocity = Vector3.zero
										hrp.CFrame = CFrame.lookAt(behindPos + Vector3.new(0, 2, 0), bpos)
										task.wait(0.4)
										farm._shredParkPos = { pos = flamePos, height = 6, at = os.clock() }
										hLastHp = bHum.Health
										hStableAt = os.clock()
										hTicked = false
										hTickedAt = 0
										hHighTp = false
										hPhase = "lure"
										hLog("windup-skip cast at " .. shTargetName .. " hp=" .. tostring(math.ceil(hLastHp)) .. " settle=[" .. settleState .. "] preDist=" .. tostring(math.floor(distNowPre * 10) / 10))
									end
								end)
								if not okCast then
									farm._shredParkPos = nil
									hPhase = "idle"
									hNextCastAt = os.clock() + 5
									hLog("cast error " .. tostring(errCast))
								end
							end
						elseif hPhase == "lure" then
							if bHum.Health < hLastHp - 0.5 then
								hLastHp = bHum.Health
								hStableAt = os.clock()
								if not hTicked then
									hTicked = true
									if farm._shredParkPos then
										farm._shredParkPos = { pos = farm._shredParkPos.pos, height = 80, at = os.clock() }
									end
									hLog("boss in flame -> tp high to unaggro")
								end
							elseif os.clock() - hStableAt > 6 then
								farm._shredParkPos = nil
								if hTicked then
									hLog("flame done on " .. shTargetName .. " hp=" .. tostring(math.ceil(bHum.Health)) .. " -> reset + repeat")
									hPhase = "resetwait"
									hResetAt = os.clock()
									local ph3 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
									if ph3 and ph3.Health > 0 then
										ph3.Health = 0
									end
								else
									hFlip = not hFlip
									hPhase = "idle"
									hNextCastAt = os.clock() + 8
									hLog("cast whiffed on " .. shTargetName .. " (no ticks) -> reposition retry in 8s")
								end
							end
						elseif hPhase == "resetwait" then
							local ph4 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
							if ph4 and ph4.Health > 0 and os.clock() - hResetAt > 2 then
								hPhase = "idle"
							elseif os.clock() - hResetAt > 25 then
								hPhase = "idle"
							end
						end
					end
				end
				local bfEnd = _G.ProjectSakuraBossFarm
				if bfEnd then
					bfEnd._shredParkPos = nil
				end
				_G.ProjectSakuraHollowShredAlive = false
			end)
		end
		if not running and not shredHollow then
			setRunning(true)
			task.spawn(skillLoop)
		end
	else
		_G.ProjectSakuraHollowAutoTarget = nil
		isAttaching = false
		setRunning(false)
	end
	refreshAttachVisuals()
end))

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

	if not isAttaching then
		return
	end
	local autoHollowTarget = hollowAutoOn and _G.ProjectSakuraHollowAutoTarget or nil
	if hollowAutoOn and not autoHollowTarget then
		return
	end
	local selEntry = not autoHollowTarget and targetEntries[selectedKey] or nil
	local targetPart = autoHollowTarget or (selEntry and getTargetPart(selEntry.instance))
	if targetPart and targetPart:IsA("Model") then
		targetPart = getTargetPart(targetPart)
	end
	if not myRoot or not targetPart or not targetPart.Parent then
		return
	end
	local shredParkEarly = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm._shredParkPos
	if shredParkEarly and shredParkEarly.freefall and shredParkEarly.at and os.clock() - shredParkEarly.at < 6 then
		-- New Dawn grounded cast in progress: leave physics untouched so the
		-- player actually lands (the cast requires real floor contact).
	elseif shredParkEarly and shredParkEarly.at and os.clock() - shredParkEarly.at < 6 and _G.ProjectSakuraHollowShredAlive then
		-- Independent hollow shred (boss farm OFF): honor its lure park.
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		myRoot.CFrame = shredParkEarly.cf or CFrame.lookAt(shredParkEarly.pos + Vector3.new(0, shredParkEarly.height, 0), shredParkEarly.pos)
	elseif _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active then
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		local shredPark = shredParkEarly
		if shredPark and shredPark.at and os.clock() - shredPark.at < 6 then
			myRoot.CFrame = shredPark.cf or CFrame.lookAt(shredPark.pos + Vector3.new(0, shredPark.height, 0), shredPark.pos)
		else
			myRoot.CFrame = getDesiredCFrame(targetPart, "Above", 7.5)
		end
	else
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		if (_G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active) or hollowAutoOn then
		myRoot.CFrame = getDesiredCFrame(targetPart, "Above", 7.5)
	else
		myRoot.CFrame = getDesiredCFrame(targetPart, positionMode, distanceValue)
	end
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

local ITEM_TARGETS = { Box = true, Barrel = true, Chest = true, SecretCyberBox = true, BoxDrop1 = true, BoxDrop2 = true, BoxDrop3 = true, BoxDrop4 = true, BoxDrop5 = true }
local SELL_EXCLUDE = { HauntedSword = true, HogyokuFragment = true }

local afItemOn = false
local afRequireKey = true
local afNichirinFarmOn = false
local afNichirinOn = false
local afRadius = 5000
local afSellOn = false
local afSellInterval = 20
local afMasteryOn = false
local afBreakOn = false
local afPicked = 0
local afFails = 0
local afTriggered = 0
local afPauseUntil = 0
local afConsecFails = 0
local afSellFires = 0
local afLastPick = "-"
local afLastSellAt = 0
local afPartCooldown = setmetatable({}, { __mode = "k" })
local afNoGrantStrikes = setmetatable({}, { __mode = "k" })
local afShownPrompts = {}
local afLastTrigPrompt = nil
local afLastTrigAt = 0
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
	if _G.ProjectSakuraLog then
		_G.ProjectSakuraLog.write("[AUTOFARM] " .. text)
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
local afMasteryBtn = afButton(fLeft, "[ AUTO MASTERY : OFF ]", UDim2.fromOffset(8, 194), UDim2.new(1, -16, 0, 28))
local afBreakBtn = afButton(fLeft, "[ AUTO BREAKTHROUGH : OFF ]", UDim2.fromOffset(8, 226), UDim2.new(1, -16, 0, 28))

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

local function afPaintMastery()
	afMasteryBtn.Text = afMasteryOn and "[ AUTO MASTERY : ACTIVE ]" or "[ AUTO MASTERY : OFF ]"
	afMasteryBtn.BackgroundColor3 = afMasteryOn and PALETTE.Red or PALETTE.PanelAlt
	afMasteryBtn.TextColor3 = afMasteryOn and PALETTE.BgDark or PALETTE.Text
end

local function afPaintBreak()
	afBreakBtn.Text = afBreakOn and "[ AUTO BREAKTHROUGH : ACTIVE ]" or "[ AUTO BREAKTHROUGH : OFF ]"
	afBreakBtn.BackgroundColor3 = afBreakOn and PALETTE.Red or PALETTE.PanelAlt
	afBreakBtn.TextColor3 = afBreakOn and PALETTE.BgDark or PALETTE.Text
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
track(afMasteryBtn.Activated:Connect(function()
	afMasteryOn = not afMasteryOn
	afPaintMastery()
	afLogLine(afMasteryOn and "AUTO MASTERY ARMED" or "AUTO MASTERY DISARMED")
end))
track(afBreakBtn.Activated:Connect(function()
	afBreakOn = not afBreakOn
	afPaintBreak()
	afLogLine(afBreakOn and "AUTO BREAKTHROUGH ARMED" or "AUTO BREAKTHROUGH DISARMED")
end))

task.spawn(function()
	local lastClaimAt = 0
	local lastClaimFor = -1
	local lastUpgradeAt = 0
	local lastBreakAt = 0
	local lastOpenAt = 0
	local function renderedVisible(obj)
		local cur = obj
		while cur and cur:IsA("GuiObject") do
			if not cur.Visible then
				return false
			end
			cur = cur.Parent
		end
		return obj ~= nil
	end
	local function fireBtn(btn)
		if not btn then
			return
		end
		if type(firesignal) == "function" then
			pcall(function() firesignal(btn.Activated) end)
			pcall(function() firesignal(btn.MouseButton1Click) end)
			pcall(function() firesignal(btn.MouseButton1Down) end)
		end
		if type(mousemoveabs) == "function" and type(mouse1click) == "function" and renderedVisible(btn) then
			local c = btn.AbsolutePosition + btn.AbsoluteSize / 2
			local vp = workspace.CurrentCamera.ViewportSize
			if c.X > 0 and c.X < vp.X and c.Y > 0 and c.Y < vp.Y then
				pcall(function() mousemoveabs(c.X, c.Y + 36) end)
				task.wait(0.06)
				pcall(mouse1click)
			end
		end
	end
	while not cleanedUp do
		task.wait(2)
		if afMasteryOn or afBreakOn then
			local menuHolder = lp.PlayerGui:FindFirstChild("MenuHolder")
			local menu = menuHolder and menuHolder:FindFirstChild("Menu", true)
			local mast = menu and menu:FindFirstChild("Mastery", true)
			if mast then
				local mastery = lp.Data.Mastery.Value
				-- No menu opening: firesignal clicks work on hidden buttons, menu stays closed
				if afMasteryOn then
					local claimed = lp.Data:FindFirstChild("ClaimedMastery")
					local flag = claimed and claimed:FindFirstChild(tostring(mastery))
					local claimBtn = nil
					local scroll = mast:FindFirstChild("ScrollingFrame", true)
					local levelFrame = scroll and mastery >= 1 and scroll:FindFirstChild(tostring(mastery))
					if levelFrame then
						claimBtn = levelFrame:FindFirstChild("Claim", true)
					end
					if claimBtn and flag and flag.Value == false and mastery ~= lastClaimFor and os.clock() - lastClaimAt > 10 then
						lastClaimAt = os.clock()
						lastClaimFor = mastery
						fireBtn(claimBtn)
						afLogLine("MASTERY CLAIM TRY")
					end
					local upBtn = mast:FindFirstChild("MasteryUp", true)
					if mastery < 15 and upBtn and os.clock() - lastUpgradeAt > 10 then
						lastUpgradeAt = os.clock()
						fireBtn(upBtn)
						afLogLine("MASTERY UPGRADE TRY")
					end
				end
				if afBreakOn and mastery >= 15 and os.clock() - lastBreakAt > 10 then
					local brBtn = mast:FindFirstChild("Breakthrough", true)
					if brBtn then
						lastBreakAt = os.clock()
						fireBtn(brBtn)
						afLogLine("BREAKTHROUGH TRY")
					end
				end
			end
		end
	end
end)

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
	row.state.Text = ""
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
			nameLabel.Size = UDim2.new(1, -48, 1, 0)
			nameLabel.Position = UDim2.fromOffset(6, 0)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Font = Enum.Font.Code
			nameLabel.Text = nameLbl.Text
			nameLabel.TextColor3 = PALETTE.Text
			nameLabel.TextSize = 10
			nameLabel.TextXAlignment = Enum.TextXAlignment.Left
			nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			nameLabel.Parent = row

			local state = Instance.new("TextLabel")
			state.Size = UDim2.fromOffset(34, 1)
			state.Position = UDim2.new(1, -36, 0, 0)
			state.BackgroundTransparency = 1
			state.Font = Enum.Font.Code
			state.Text = ""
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
			if _G.ProjectSakuraSettings.pendingSellSel and not entry.locked then
				local pending = _G.ProjectSakuraSettings.pendingSellSel[entry.label]
				if pending ~= nil then
					entry.on = pending == true
				end
			end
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
	local gBest, gDist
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
							if not gDist or d < gDist then
								gBest, gDist = obj, d
							end
							if d <= afRadius and (not bestDist or d < bestDist) then
								best, bestDist = obj, d
							end
						end
					end
				end
			end
		end
	end
	if best then
		return best, bestDist
	end
	if gBest then
		-- Nothing within scan radius (e.g. stranded at a boss death spot):
		-- relocate to the nearest farmable anywhere instead of idling.
		afLogLine(string.format("RELOCATE: none within %d studs -> heading to %s (%.0f studs)", afRadius, gBest.Name, gDist))
		return gBest, gDist
	end
	return nil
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
	-- Prompt-level stand (collector-proven): pivot-based stands can sit
	-- outside activation range on ledge/sunken/floating prompts.
	local promptPos = pos
	pcall(function()
		local pp = prompt.Parent
		if pp:IsA("BasePart") then
			promptPos = pp.Position
		elseif pp:IsA("Model") then
			promptPos = pp:GetPivot().Position
		elseif pp:IsA("Attachment") then
			promptPos = pp.WorldPosition
		end
	end)
	local maxAct = (prompt.MaxActivationDistance and prompt.MaxActivationDistance > 0) and prompt.MaxActivationDistance or 10
	local stand = Vector3.new(promptPos.X, pos.Y, promptPos.Z) + dir.Unit * 3.0
	do
		local rpStand = RaycastParams.new()
		rpStand.FilterType = Enum.RaycastFilterType.Exclude
		rpStand.FilterDescendantsInstances = { obj, ch }
		local hitG = workspace:Raycast(Vector3.new(stand.X, promptPos.Y + 30, stand.Z), Vector3.new(0, -80, 0), rpStand)
		local gy = hitG and hitG.Position.Y or (promptPos.Y - 3)
		local standY = gy + 3
		if gy > promptPos.Y + maxAct * 0.6 then
			standY = promptPos.Y + 2
		elseif promptPos.Y > gy + maxAct * 0.6 then
			standY = math.min(promptPos.Y + 2, gy + 3 + maxAct * 0.5)
		end
		stand = Vector3.new(stand.X, standY, stand.Z)
	end
	local sigBefore = afInventorySig()
	local cashBefore = lp.Data.Cash.Value
	local started = os.clock()
	local vim = game:GetService("VirtualInputManager")
	local heldFor = math.max(prompt.HoldDuration + 0.45, 0.75)
	local blocked = false
	local anyTrig = false

	local competitors = {}
	local function setCompetitorsEnabled(enabled)
		for _, entry in ipairs(competitors) do
			pcall(function()
				entry.Enabled = enabled
			end)
		end
	end
	do
		local roots = {}
		local map = workspace:FindFirstChild("Map")
		local npcs = map and map:FindFirstChild("NPCs")
		if npcs then
			roots[#roots + 1] = npcs
		end
		if workspace.Item then
			roots[#roots + 1] = workspace.Item
		end
		local item2F = workspace:FindFirstChild("Item2")
		if item2F then
			roots[#roots + 1] = item2F
		end
		local depthF = map and map:FindFirstChild("Depth")
		if depthF then
			roots[#roots + 1] = depthF
		end
		local rcF = map and map:FindFirstChild("RuinedCity")
		if rcF then
			roots[#roots + 1] = rcF
		end
		for _, root in ipairs(roots) do
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("ProximityPrompt") and d ~= prompt and d.Enabled then
					local p = d.Parent
					local cpos = nil
					pcall(function()
						if p:IsA("BasePart") then
							cpos = p.Position
						elseif p:IsA("Model") then
							cpos = p:GetPivot().Position
						elseif p:IsA("Attachment") then
							cpos = p.WorldPosition
						end
					end)
					if cpos and (cpos - pos).Magnitude < 25 then
						competitors[#competitors + 1] = d
					end
				end
			end
		end
		setCompetitorsEnabled(false)
	end

	-- Scoped noclip per pickup (restored on every exit below): lets the
	-- stand/TP occupy prompt level on ledge geometry without push-out.
	local function afSetNoClip(on)
		local c = lp.Character
		if not c then return end
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then
				local v = not on
				if p.Name == "HumanoidRootPart" then v = false end
				pcall(function() p.CanCollide = v end)
			end
		end
	end
	afSetNoClip(true)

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

		-- Reset perspective to head-top before the E-hold (screenshake may have spun the camera)
		if _G.ProjectSakuraResetCamTop then
			pcall(_G.ProjectSakuraResetCamTop)
		end

		if not afShownPrompts[prompt] then
			local closer = promptPos + dir.Unit * 1.8 + Vector3.new(0, 1.5, 0)
			hrp.CFrame = CFrame.lookAt(closer, promptPos)
			task.wait(0.35)
			if not afShownPrompts[prompt] then
				-- Escalation: sit right at the prompt (noclip on) and recheck
				-- before declaring it contested.
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.CFrame = CFrame.lookAt(promptPos + Vector3.new(0, 1, 0), promptPos)
				task.wait(0.3)
			end
			if _G.ProjectSakuraResetCamTop then
				pcall(_G.ProjectSakuraResetCamTop)
			end
			if not afShownPrompts[prompt] then
				blocked = true
				break
			end
		end

		-- Guarantee in-range for the hold itself.
		if (hrp.Position - promptPos).Magnitude > maxAct * 0.9 then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.CFrame = CFrame.lookAt(promptPos + Vector3.new(0, 1, 0), promptPos)
			task.wait(0.15)
		end

		local attemptStart = os.clock()
		local triggered = false
		local conn = prompt.Triggered:Connect(function()
			triggered = true
		end)
		pcall(function() prompt:InputHoldBegin() end)
		pcall(function()
			vim:SendKeyEvent(true, prompt.KeyboardKeyCode, false, game)
		end)
		task.wait(heldFor)
		pcall(function()
			vim:SendKeyEvent(false, prompt.KeyboardKeyCode, false, game)
		end)
		pcall(function() prompt:InputHoldEnd() end)
		conn:Disconnect()

		local watched = os.clock()
		while (os.clock() - watched) < 2.5 do
			task.wait(0.1)
			if triggered and (obj.Parent == nil or afInventorySig() ~= sigBefore or lp.Data.Cash.Value ~= cashBefore) then
				break
			end
			if afLastTrigPrompt ~= prompt and afLastTrigAt >= attemptStart then
				break
			end
		end

		if triggered then
			anyTrig = true
		end
		if triggered and (obj.Parent == nil or afInventorySig() ~= sigBefore or lp.Data.Cash.Value ~= cashBefore) then
			afPartCooldown[obj] = os.clock() + 120
			afNoGrantStrikes[obj] = nil
			afPicked += 1
			afConsecFails = 0
			afLastPick = obj.Name
			afLogLine(string.format("LOOT: %s (total %d)", obj.Name, afPicked))
			afSetNoClip(false)
			setCompetitorsEnabled(true)
			if _G.ProjectSakuraRestoreCam then
				pcall(_G.ProjectSakuraRestoreCam)
			end
			return true
		end
		if afLastTrigPrompt ~= prompt and afLastTrigAt >= attemptStart then
			blocked = true
		end
		if blocked then
			break
		end
		if (os.clock() - started) >= 5 then
			break
		end
	end

	afSetNoClip(false)
	setCompetitorsEnabled(true)
	if _G.ProjectSakuraRestoreCam then
		pcall(_G.ProjectSakuraRestoreCam)
	end
	afFails += 1
	afConsecFails += 1
	if anyTrig then
		-- Triggered but granted nothing: looted-out shell. Strike it long so
		-- nearest-first targeting moves on to fresh spawns instead of
		-- re-hammering husks (observed: shells trigger forever, grant never).
		afNoGrantStrikes[obj] = (afNoGrantStrikes[obj] or 0) + 1
		afPartCooldown[obj] = os.clock() + (afNoGrantStrikes[obj] >= 2 and 1800 or 300)
	else
		afPartCooldown[obj] = os.clock() + (blocked and 45 or 180)
	end
	afLogLine(string.format("SKIP: %s%s (trig=%d, fails=%d)", obj.Name, blocked and " (prompt contested)" or "", afTriggered, afFails))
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
	track(pps.PromptTriggered:Connect(function(prompt)
		afTriggered += 1
		afLastTrigPrompt = prompt
		afLastTrigAt = os.clock()
	end))
	track(pps.PromptShown:Connect(function(prompt)
		afShownPrompts[prompt] = true
	end))
	track(pps.PromptHidden:Connect(function(prompt)
		afShownPrompts[prompt] = nil
	end))
end

task.spawn(function()
	while not cleanedUp do
		task.wait(0.25)
		_G.ProjectSakuraFarmTick = os.clock()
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
			local mainGuiF = lp.PlayerGui:FindFirstChild("Main")
			local dlgFrame = mainGuiF and mainGuiF:FindFirstChild("Dialogue", true)
			local contBtn = nil
			if mainGuiF then
				for _, d in ipairs(mainGuiF:GetDescendants()) do
					if d:IsA("TextButton") and d.Text == "Continue" and d.Visible then
						contBtn = d
						break
					end
				end
			end
			if _G.ProjectSakuraItemHold and _G.ProjectSakuraItemHold.held then
				afStatusLabel.Text = "STATUS: HELD (" .. tostring(_G.ProjectSakuraItemHold.reason or "priority") .. ") - PRIORITY SKIP"
				afStatusLabel.TextColor3 = PALETTE.TextMuted
			elseif (dlgFrame and dlgFrame.Visible) or contBtn then
				if contBtn and type(firesignal) == "function" then
					pcall(function() firesignal(contBtn.Activated) end)
					pcall(function() firesignal(contBtn.MouseButton1Click) end)
				end
				afStatusLabel.Text = "STATUS: DIALOGUE OPEN (DISMISSING)"
				afStatusLabel.TextColor3 = PALETTE.RedGlow
			elseif not hum or hum.Health <= 0 then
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
					local okPick, resPick = pcall(afPickup, part)
					if not okPick then
						afLogLine("PICKUP ERROR: " .. tostring(resPick))
					end
					if not okPick or not resPick then
						afStatusLabel.Text = "STATUS: SKIPPED " .. part.Name
						afStatusLabel.TextColor3 = PALETTE.RedGlow
					end
				elseif afNichirinFarmOn then
					afStatusLabel.Text = "STATUS: NO NICHIRIN ORES IN RANGE"
					afStatusLabel.TextColor3 = PALETTE.TextMuted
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

_G.ProjectSakuraItemHold = _G.ProjectSakuraItemHold or { held = false, reason = "" }

_G.ProjectSakuraFarm = {
	setItem = function(v)
		afItemOn = v == true
		afPaintItem()
	end,
	holdItem = function(h, reason)
		_G.ProjectSakuraItemHold.held = h == true
		_G.ProjectSakuraItemHold.reason = tostring(reason or "")
	end,
	itemHeld = function()
		return _G.ProjectSakuraItemHold.held == true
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
	setMastery = function(v)
		afMasteryOn = v == true
		afPaintMastery()
	end,
	setBreak = function(v)
		afBreakOn = v == true
		afPaintBreak()
	end,
	pressSkill = function(k)
		return press(k)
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

if _G.ProjectSakuraSettings then
	_G.ProjectSakuraSettings.register("core", function()
		local sellSel = {}
		for _, entry in ipairs(afSellRows) do
			sellSel[entry.label] = entry.on == true
		end
		local skillSel = {}
		for k, v in pairs(armed) do
			skillSel[k] = v == true
		end
		local hollowSel = {}
		for k, v in pairs(hollowTypes) do
			hollowSel[k] = v == true
		end
		return {
			itemOn = afItemOn,
			sellOn = afSellOn,
			requireKey = afRequireKey,
			nichirinOn = afNichirinFarmOn,
			radius = afRadius,
			sellRows = sellSel,
			skillArmed = skillSel,
			castDelay = castDelay,
			lmbCount = lmbCount,
			positionMode = positionMode,
			distanceValue = distanceValue,
			hollowAutoOn = hollowAutoOn,
			hollowTypes = hollowSel,
			masteryOn = afMasteryOn,
			breakOn = afBreakOn,
		}
	end, function(slice)
		if type(slice) ~= "table" then
			return
		end
		if slice.itemOn ~= nil then afItemOn = slice.itemOn == true afPaintItem() end
		if slice.sellOn ~= nil then afSellOn = slice.sellOn == true afPaintSell() end
		if slice.requireKey ~= nil then afRequireKey = slice.requireKey == true afPaintKey() end
		if slice.nichirinOn ~= nil then afNichirinFarmOn = slice.nichirinOn == true afNichirinOn = afNichirinFarmOn afPaintNichirin() end
		if tonumber(slice.radius) then
			afRadius = math.clamp(math.floor(tonumber(slice.radius)), 500, 100000)
			afRadiusLabel.Text = string.format("RADIUS: %d STUDS", afRadius)
		end
		if type(slice.sellRows) == "table" then
			_G.ProjectSakuraSettings.pendingSellSel = slice.sellRows
			for _, entry in ipairs(afSellRows) do
				if not entry.locked and slice.sellRows[entry.label] ~= nil then
					entry.on = slice.sellRows[entry.label] == true
					afPaintSellRow(entry)
				end
			end
		end
		if type(slice.skillArmed) == "table" then
			for k, v in pairs(slice.skillArmed) do
				armed[k] = v == true
				if skillRows[k] then paintRow(k) end
			end
			refreshArmed()
		end
		if tonumber(slice.castDelay) then
			setDelayFromRatio((tonumber(slice.castDelay) - DELAY_MIN) / (DELAY_MAX - DELAY_MIN))
		end
		if tonumber(slice.lmbCount) then
			setLmbCount(math.floor(tonumber(slice.lmbCount)))
		end
		if slice.positionMode == "Front" or slice.positionMode == "Above" or slice.positionMode == "Behind" then
			positionMode = slice.positionMode
			for m, btn in pairs(posButtons) do
				local active = (m == positionMode)
				btn.BackgroundColor3 = active and PALETTE.Red or PALETTE.BgDark
				btn.TextColor3 = active and PALETTE.BgDark or PALETTE.Text
			end
		end
		if tonumber(slice.distanceValue) then
			setDistanceFromRatio((tonumber(slice.distanceValue) - DIST_MIN) / (DIST_MAX - DIST_MIN))
		end
		if type(slice.hollowTypes) == "table" then
			for name, v in pairs(slice.hollowTypes) do
				if hollowTypes[name] ~= nil then
					hollowTypes[name] = v == true
				end
			end
			for name, btn in pairs(hollowButtons) do
				btn.Text = "[ " .. name:upper() .. " : " .. (hollowTypes[name] and "ON" or "OFF") .. " ]"
				btn.BackgroundColor3 = hollowTypes[name] and PALETTE.Red or PALETTE.BgDark
				btn.TextColor3 = hollowTypes[name] and PALETTE.BgDark or PALETTE.TextMuted
			end
		end
		if slice.hollowAutoOn ~= nil then
			hollowAutoOn = slice.hollowAutoOn == true
			hollowMain.Text = hollowAutoOn and "[ AUTO HOLLOW : ACTIVE ]" or "[ AUTO HOLLOW : OFF ]"
			hollowMain.BackgroundColor3 = hollowAutoOn and PALETTE.Red or PALETTE.PanelAlt
			hollowMain.TextColor3 = hollowAutoOn and PALETTE.BgDark or PALETTE.RedGlow
			if hollowAutoOn then
				for key in pairs(skillRows) do
					armed[key] = true
					paintRow(key)
				end
				refreshArmed()
				isAttaching = false
				setRunning(false)
				refreshAttachVisuals()
			end
		end
		if slice.masteryOn ~= nil then afMasteryOn = slice.masteryOn == true afPaintMastery() end
		if slice.breakOn ~= nil then afBreakOn = slice.breakOn == true afPaintBreak() end
	end)
end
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
tpFilter.TextXAlignment = Enum.TextXAlignment.Center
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
-- PAGE 5: NPC TELEPORT
-- ============================================================
local npcPage = Instance.new("Frame")
npcPage.Size = UDim2.fromScale(1,1)
npcPage.BackgroundTransparency = 1
npcPage.Visible = false
npcPage.Parent = content

local npcPanel = Instance.new("Frame")
npcPanel.Size = UDim2.new(1,-16,1,-16)
npcPanel.Position = UDim2.fromOffset(8,8)
npcPanel.BackgroundColor3 = PALETTE.Panel
npcPanel.BorderSizePixel = 0
npcPanel.Parent = npcPage
addStroke(npcPanel,PALETTE.RedDim,1.2,0.2)
makeCornerBrackets(npcPanel,8,1.5,PALETTE.Red)

local npcHeader = Instance.new("TextLabel")
npcHeader.Size = UDim2.new(1,-16,0,24)
npcHeader.Position = UDim2.fromOffset(8,4)
npcHeader.BackgroundTransparency = 1
npcHeader.Font = Enum.Font.Code
npcHeader.Text = "NPC TELEPORT // LIVE NPCs"
npcHeader.TextColor3 = PALETTE.RedGlow
npcHeader.TextSize = 12
npcHeader.TextXAlignment = Enum.TextXAlignment.Left
npcHeader.Parent = npcPanel

local npcFilter = Instance.new("TextBox")
npcFilter.Size = UDim2.new(1,-16,0,24)
npcFilter.Position = UDim2.fromOffset(8,30)
npcFilter.BackgroundColor3 = PALETTE.BgDark
npcFilter.BorderSizePixel = 0
npcFilter.Font = Enum.Font.Code
npcFilter.Text = ""
npcFilter.PlaceholderText = "SEARCH NPC"
npcFilter.TextColor3 = PALETTE.Text
npcFilter.PlaceholderColor3 = PALETTE.TextMuted
npcFilter.TextSize = 11
npcFilter.TextXAlignment = Enum.TextXAlignment.Center
npcFilter.Parent = npcPanel
addStroke(npcFilter,PALETTE.RedDim,1,0.3)

local npcList = Instance.new("ScrollingFrame")
npcList.Size = UDim2.new(1,-16,1,-70)
npcList.Position = UDim2.fromOffset(8,62)
npcList.BackgroundColor3 = PALETTE.BgDark
npcList.BorderSizePixel = 0
npcList.ScrollBarThickness = 4
npcList.ScrollBarImageColor3 = PALETTE.Red
npcList.CanvasSize = UDim2.new()
npcList.AutomaticCanvasSize = Enum.AutomaticSize.Y
npcList.Parent = npcPanel
addStroke(npcList,PALETTE.RedDim,1,0.4)
local npcLayout = Instance.new("UIListLayout")
npcLayout.Padding = UDim.new(0,4)
npcLayout.SortOrder = Enum.SortOrder.LayoutOrder
npcLayout.Parent = npcList

local npcButtons = {}
local function npcRebuild()
	for _,b in ipairs(npcButtons) do pcall(function() b:Destroy() end) end
	npcButtons = {}
	local query = npcFilter.Text:lower()
	local npcFolder = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("NPCs")
	if not npcFolder then return end
	local names = {}
	for _,npc in ipairs(npcFolder:GetChildren()) do
		if npc:IsA("Model") or npc:IsA("BasePart") then
			names[#names + 1] = npc
		end
	end
	table.sort(names,function(a,b) return a.Name < b.Name end)
	local order = 0
	for _,npc in ipairs(names) do
		if query == "" or npc.Name:lower():find(query,1,true) then
			order += 1
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1,0,0,28)
			b.LayoutOrder = order
			b.BackgroundColor3 = PALETTE.PanelAlt
			b.BorderSizePixel = 0
			b.Font = Enum.Font.Code
			b.Text = "[ "..npc.Name:upper().." ]"
			b.TextColor3 = PALETTE.Text
			b.TextSize = 11
			b.AutoButtonColor = false
			b.Parent = npcList
			addStroke(b,PALETTE.RedDim,1,0.3)
			track(b.Activated:Connect(function()
				local pos
				pcall(function()
					if npc:IsA("Model") then pos=npc:GetPivot().Position elseif npc:IsA("BasePart") then pos=npc.Position end
				end)
				local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				if hrp and pos then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = CFrame.new(pos + Vector3.new(0,4,0))
					print("[NPC TP] "..npc.Name)
				end
			end))
			npcButtons[#npcButtons + 1] = b
		end
	end
end
track(npcFilter:GetPropertyChangedSignal("Text"):Connect(npcRebuild))
npcRebuild()

-- ============================================================
-- TAB SWITCHING
-- ============================================================
local function setTab(name)
	page = name
	if _G.ProjectSakuraLog then
		_G.ProjectSakuraLog.write("[UI] page -> " .. name)
	end
	skillsPage.Visible = (name == "skills")
	attachPage.Visible = (name == "attacher")
	farmPage.Visible = (name == "autofarm")
	teleportPage.Visible = (name == "teleport")
	npcPage.Visible = (name == "npcTeleport")
	for _, child in ipairs(content:GetChildren()) do
		if child.Name == "BossPage" or child.Name == "MiscPage" then
			child.Visible = false
		end
	end



	for k, b in pairs(tabButtons) do
		local active = (k == name)
		b.BackgroundColor3 = active and PALETTE.Red or PALETTE.Panel
		b.TextColor3 = active and PALETTE.BgDark or PALETTE.TextMuted
		b.Font = active and Enum.Font.Code or Enum.Font.Code
	end
	local coreTabSet = {}
	for _, b in pairs(tabButtons) do
		coreTabSet[b] = true
	end
	for _, b in ipairs(tabBar:GetChildren()) do
		if b:IsA("TextButton") and not coreTabSet[b] then
			b.BackgroundColor3 = PALETTE.Panel
			b.TextColor3 = PALETTE.TextMuted
		end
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
track(npcTeleportTab.Activated:Connect(function() setTab("npcTeleport") end))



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
		projectSakuraToggle(not window.Visible)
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
	elseif input.KeyCode == Enum.KeyCode.P then
		setTab("npcTeleport")


	end
end))

-- auto-scan once the character respawns (and the kit's mobile frame is actually there)
track(lp.CharacterAdded:Connect(function()
	task.wait(0.6)
	learned = {}
	rebuildSkills()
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

local function restoreGameUIs()
	local pg = lp.PlayerGui
	for _, name in ipairs({ "MenuHolder", "CooldownPlayerList", "Stats", "ServerInfo", "Main", "Mastery" }) do
		local g = pg:FindFirstChild(name)
		if g then
			pcall(function()
				g.Enabled = true
			end)
		end
	end
end

-- Reset perspective to head-top (top-down over the character's head) before simulated E-hold pickups.
-- Screenshake can spin the default camera so the prompt leaves the view and the hold never registers;
-- a Scriptable top-down camera guarantees the prompt is on screen. Restored to Custom after the attempt.
_G.ProjectSakuraResetCamTop = function()
	local ch = lp.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	if not hrp or not cam then
		return
	end
	pcall(function()
		cam.CameraType = Enum.CameraType.Scriptable
		local head = hrp.Position + Vector3.new(0, 2, 0)
		local eye = head - hrp.CFrame.LookVector * 3 + Vector3.new(0, 9, 0)
		cam.CFrame = CFrame.lookAt(eye, head)
		cam.Focus = CFrame.new(hrp.Position)
	end)
end
_G.ProjectSakuraRestoreCam = function()
	local cam = workspace.CurrentCamera
	if cam then
		pcall(function()
			cam.CameraType = Enum.CameraType.Custom
		end)
	end
end

-- Swap gatekeeper: stand swaps get rejected in combat and after rapid-fire attempts
-- (cooldown-style), so all script swap sites share one throttled timestamp.
_G.ProjectSakuraLastSwapAt = 0
_G.ProjectSakuraGenTab = _G.ProjectSakuraGenTab or { misc = 0, auto = 0 }

_G.ProjectSakuraSwapReady = function(minGap)
	return os.clock() - (_G.ProjectSakuraLastSwapAt or 0) >= (minGap or 12)
end
_G.ProjectSakuraStampSwap = function()
	_G.ProjectSakuraLastSwapAt = os.clock()
end

_G.ProjectSakuraBossFarm = {
	active = false,
	name = nil,
	startMany = function(names)
		if type(names) ~= "table" then
			names = { names or "Choso" }
		end
		if _G.ProjectSakuraBossFarm.active then
			return false
		end
		local targets = {}
		local model = nil
		for _, targetName in ipairs(names) do
			if type(targetName) == "string" and targetName ~= "" then
				targets[#targets + 1] = targetName
				if not model then
					model = workspace.Living:FindFirstChild(targetName)
				end
			end
		end
		if #targets == 0 then
			return false
		end
		_G.ProjectSakuraBossFarm.gen = (_G.ProjectSakuraBossFarm.gen or 0) + 1
		_G.ProjectSakuraBossFarm.active = true
		_G.ProjectSakuraBossFarm.lastTick = os.clock()
		_G.ProjectSakuraBossFarm._lootDone = {}
		_G.ProjectSakuraBossFarm._looting = false
		_G.ProjectSakuraBossFarm._summoning = false
		local aofaPh = _G.ProjectSakuraAutoOFA and _G.ProjectSakuraAutoOFA.phase
		_G.ProjectSakuraBossFarm._held = aofaPh == "gamble" or aofaPh == "dialogue"
		_G.ProjectSakuraBossFarm.targets = targets
		_G.ProjectSakuraBossFarm.lootUntil = nil
		_G.ProjectSakuraBossFarm.lootAt = nil
		_G.ProjectSakuraBossFarm.waitingForBoss = model == nil
		if _G.ProjectSakuraLog then
			if model then
				_G.ProjectSakuraLog.write("[BOSS FARM] started targets=" .. table.concat(targets, ","))
			else
				_G.ProjectSakuraLog.write("[BOSS FARM] armed targets=" .. table.concat(targets, ",") .. " - WAITING FOR SPAWN (overnight hold, farm stays ACTIVE)")
			end
		end
		_G.ProjectSakuraBossFarm.name = model and model.Name or nil
		if _G.ProjectSakuraBossFarm.collectLoot == nil then
			_G.ProjectSakuraBossFarm.collectLoot = true
		end
		_G.ProjectSakuraBossFarm.priorRunning = running
		_G.ProjectSakuraBossFarm.priorAttaching = isAttaching
		_G.ProjectSakuraBossFarm.priorSelected = selectedKey
		_G.ProjectSakuraBossFarm.priorArmed = {}
		for key, value in pairs(armed) do
			_G.ProjectSakuraBossFarm.priorArmed[key] = value
		end

		local combatStandId = _G.ProjectSakuraBossFarm.combatStandId
		if combatStandId and lp.Data.Stand.Value ~= combatStandId then
			local foundSlot = nil
			for i = 1, 25 do
				local v = lp.Data:FindFirstChild("Slot" .. i)
				if v and v.Value == combatStandId then
					foundSlot = i
					break
				end
			end
			if foundSlot then
				_G.ProjectSakuraBossFarm.combatSlot = foundSlot
				if _G.ProjectSakuraSwapReady(12) then
					_G.ProjectSakuraStampSwap()
					local sr = ReplicatedStorage.Shared.Network.StorageRemote
					if foundSlot <= 6 then
						local r = sr:FindFirstChild("Slot" .. foundSlot)
						if r then r:FireServer() end
					elseif sr.UseStorageExtra then
						sr.UseStorageExtra:FireServer("Slot" .. foundSlot)
					end
				end
				local waited = 0
				while waited < 5 and lp.Data.Stand.Value ~= combatStandId do
					task.wait(0.3)
					waited += 0.3
				end
				learned = {}
				rebuildSkills()
			end
		end

		rebuildLiving()
		if model then
			for key, entry in pairs(targetEntries) do
				if entry.instance == model then
					selectTarget(key)
					break
				end
			end
		end
		for key in pairs(skillRows) do
			armed[key] = true
			paintRow(key)
		end
		refreshArmed()
		setRunning(true)
		isAttaching = true
		refreshAttachVisuals()

		-- Boss-loot helpers live in this closure (autofarm scope locals are not visible here).
		local afShownPrompts = {}
		local shownConns = {}
		do
			local ppsOk, pps = pcall(function()
				return game:GetService("ProximityPromptService")
			end)
			if ppsOk and pps then
				shownConns[#shownConns + 1] = pps.PromptShown:Connect(function(prompt)
					afShownPrompts[prompt] = true
				end)
				shownConns[#shownConns + 1] = pps.PromptHidden:Connect(function(prompt)
					afShownPrompts[prompt] = nil
				end)
			end
		end
		local function afPromptOf(obj)
			local ok, prompt = pcall(function()
				return obj:FindFirstChildWhichIsA("ProximityPrompt", true)
			end)
			return ok and prompt or nil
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
		-- Noclip during boss-loot collection: the collector TPs to each drop's
		-- prompt (incl. sunken/ledge prompts the ground stand can't reach);
		-- collision off lets it occupy prompt level without ledges pushing it
		-- out of activation range. Restored at loot-phase end.
		local function setLootNoClip(on)
			local ch = lp.Character
			if not ch then return end
			for _, p in ipairs(ch:GetDescendants()) do
				if p:IsA("BasePart") then
					local v = not on
					if p.Name == "HumanoidRootPart" then v = false end
					pcall(function() p.CanCollide = v end)
				end
			end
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

		local DROP_NAMES = { BoxDrop1 = true, BoxDrop2 = true, BoxDrop3 = true, BoxDrop4 = true, BoxDrop5 = true, ItemDrop = true }
		local function bossLootLog(msg)
			if _G.ProjectSakuraLog then
				_G.ProjectSakuraLog.write("[BOSS FARM] " .. msg)
			end
		end
		-- Wiki-confirmed boss loot priority (sakura-stand.fandom.com):
		--  TIER S spec/unique drops: Deku -> One For All's Grace (100%); Roland -> Gloves of the Black Silence (very long pickup);
		--    Choso (Kamo's Remnant) -> Death Painting (25%); Jotaro -> Jotaro's Hat/Kujo's Hat (25%);
		--    Dio -> Dio's Bone (50%), Dio's Diary (25%)
		--  TIER A special boxes: Rare Loot / Cyber Loot (Jotaro 2077 box: cyberware parts, Arasaka's Suitcase 5%)
		--  TIER B normal: Exotic Loot boxes, generic ItemDrop
		--  Roland weaponry (workshops/atelier/Durandal/Wheels Industry etc): deprioritized last, never extends the phase
		local TIER_NAMES = { "S-SPEC", "A-SPECIAL", "B-NORMAL", "IGNORE-WEAPON" }
		local function dropTier(d, prompt)
			local txt = ((prompt and prompt.ObjectText or "") .. " " .. d.Name):lower()
			local function has(s)
				return txt:find(s, 1, true) ~= nil
			end
			if has("grace") or has("gloves of") or has("black silence") or has("death painting") or has("dio's bone") or has("dio's diary") or (has("hat") and (has("jotaro") or has("kujo"))) then
				return 0
			end
			if has("workshop") or has("durandal") or has("atelier") or has("old boys") or has("wheels industry") or has("wheel's industry") or has("ranga") or has("allas") or has("zelkova") or has("mook work") then
				return 3
			end
			if has("rare loot") or has("cyber loot") or has("2077") or has("arasaka") or has("cyberdeck") or has("tech monitor") or has("cortex") then
				return 1
			end
			return 2
		end
		local function confirmBossDrop(d, tier)
			tier = tier or 2
			local cgen = _G.ProjectSakuraBossFarm.gen
			local budgetSec = tier == 0 and 60 or (tier == 1 and 45 or 30)
			local maxAttempts = tier == 0 and 12 or (tier == 1 and 10 or 8)
			local prompt = afPromptOf(d)
			local pos = afPositionOf(d)
			if not prompt or not pos then
				return false
			end
			local label = "[" .. (TIER_NAMES[tier + 1] or "B-NORMAL") .. "] " .. tostring(prompt.ObjectText ~= "" and prompt.ObjectText or d.Name)
			local hrp0 = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			if not hrp0 then
				return false
			end
			local dir = hrp0.Position - pos
			dir = Vector3.new(dir.X, 0, dir.Z)
			if dir.Magnitude < 0.5 then
				dir = Vector3.new(0, 0, 1)
			end
			local promptPos = pos
			pcall(function()
				local pp = prompt.Parent
				if pp:IsA("BasePart") then
					promptPos = pp.Position
				elseif pp:IsA("Model") then
					promptPos = pp:GetPivot().Position
				elseif pp:IsA("Attachment") then
					promptPos = pp.WorldPosition
				end
			end)
			local stand = Vector3.new(promptPos.X, pos.Y, promptPos.Z) + dir.Unit * 1.5
			do
				local rpStand = RaycastParams.new()
				rpStand.FilterType = Enum.RaycastFilterType.Exclude
				rpStand.FilterDescendantsInstances = { d, lp.Character }
				local hitG = workspace:Raycast(Vector3.new(stand.X, promptPos.Y + 30, stand.Z), Vector3.new(0, -80, 0), rpStand)
				local gy = hitG and hitG.Position.Y or (promptPos.Y - 3)
				local maxAct = (prompt.MaxActivationDistance and prompt.MaxActivationDistance > 0) and prompt.MaxActivationDistance or 10
				local standY = gy + 3
				if gy > promptPos.Y + maxAct * 0.6 then
					-- Sunken/ledge prompt: a ground stand sits above activation
					-- range (trig=false loops). Stand at prompt level instead;
					-- loot-phase noclip makes that spot reachable.
					standY = promptPos.Y + 2
				elseif promptPos.Y > gy + maxAct * 0.6 then
					-- Floating prompt: raise the stand toward prompt level.
					standY = math.min(promptPos.Y + 2, gy + 3 + maxAct * 0.5)
				end
				stand = Vector3.new(stand.X, standY, stand.Z)
			end
			local sigBefore = afInventorySig()
			local cashBefore = lp.Data.Cash.Value
			local heldFor = math.max(prompt.HoldDuration + 0.45, 0.75)
			local dropStart = os.clock()
			local competitors = {}
			local function setCompetitors(enabled)
				for _, entry in ipairs(competitors) do
					pcall(function()
						entry.Enabled = enabled
					end)
				end
			end
			do
				local compRoots = {}
				local iF = workspace:FindFirstChild("Item")
				if iF then compRoots[#compRoots + 1] = iF end
				local i2F = workspace:FindFirstChild("Item2")
				if i2F then compRoots[#compRoots + 1] = i2F end
				local mapF = workspace:FindFirstChild("Map")
				local depF = mapF and mapF:FindFirstChild("Depth")
				if depF then compRoots[#compRoots + 1] = depF end
				local rcF = mapF and mapF:FindFirstChild("RuinedCity")
				if rcF then compRoots[#compRoots + 1] = rcF end
				for _, root in ipairs(compRoots) do
					for _, c in ipairs(root:GetDescendants()) do
						if c:IsA("ProximityPrompt") and c ~= prompt and c.Enabled then
							local pp = c.Parent
							local cpos = nil
							pcall(function()
								if pp:IsA("BasePart") then
									cpos = pp.Position
								elseif pp:IsA("Model") then
									cpos = pp:GetPivot().Position
								elseif pp:IsA("Attachment") then
									cpos = pp.WorldPosition
								end
							end)
							if cpos and (cpos - pos).Magnitude < 25 then
								competitors[#competitors + 1] = c
							end
						end
					end
				end
				setCompetitors(false)
			end
			local confirmed = false
			local trigEver = false
			local proof = ""
			for attempt = 1, maxAttempts do
				if not _G.ProjectSakuraBossFarm.active or _G.ProjectSakuraBossFarm.gen ~= cgen then
					break
				end
				if os.clock() - dropStart > budgetSec then
					bossLootLog("loot give up " .. d.Name .. " " .. label .. " after " .. budgetSec .. "s unconfirmed (attempt " .. attempt .. ")")
					break
				end
				local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
				if not hrp or (hum and hum.Health <= 0) then
					break
				end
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
				-- Hold directly from the ground stand spot: no camera scripting
				-- (top-down puts prompts out of view) and no mid-hold teleports
				-- (they reset prompt hold progress).
				-- Guarantee in-range for the hold (ledge/sunk prompts): noclip
				-- loot phase lets us sit right at the prompt before holding.
				setLootNoClip(true)
				local maxAct2 = (prompt.MaxActivationDistance and prompt.MaxActivationDistance > 0) and prompt.MaxActivationDistance or 10
				if (hrp.Position - promptPos).Magnitude > maxAct2 * 0.9 then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.CFrame = CFrame.lookAt(promptPos + Vector3.new(0, 1, 0), promptPos)
					task.wait(0.15)
				end
				local triggered = false
				local conn = prompt.Triggered:Connect(function()
					triggered = true
					trigEver = true
				end)
				pcall(function() prompt:InputHoldBegin() end)
				pcall(function()
					VirtualInputManager:SendKeyEvent(true, prompt.KeyboardKeyCode, false, game)
				end)
				local holdStart = os.clock()
				while os.clock() - holdStart < heldFor do
					task.wait(0.05)
					_G.ProjectSakuraBossFarm.lastTick = os.clock()
					if not _G.ProjectSakuraBossFarm.active then
						break
					end
					-- No repositioning during the hold: teleports reset prompt progress.
					if d.Parent == nil then
						break
					end
				end
				pcall(function()
					VirtualInputManager:SendKeyEvent(false, prompt.KeyboardKeyCode, false, game)
				end)
				pcall(function() prompt:InputHoldEnd() end)
				conn:Disconnect()
				local pollStart = os.clock()
				while os.clock() - pollStart < 5 do
					_G.ProjectSakuraBossFarm.lastTick = os.clock()
					if d.Parent == nil then
						confirmed = true
						proof = "drop gone"
						break
					end
					if afInventorySig() ~= sigBefore then
						confirmed = true
						proof = "inventory+"
						break
					end
					if lp.Data.Cash.Value ~= cashBefore then
						confirmed = true
						proof = "cash+"
						break
					end
					local p2 = afPromptOf(d)
					if not p2 or not p2.Enabled then
						confirmed = triggered
						proof = "prompt consumed"
						break
					end
					task.wait(0.15)
				end
				if not confirmed and d.Parent == nil then
					confirmed = true
					proof = "drop gone"
				end
				if confirmed then
					break
				end
				bossLootLog("loot retry " .. d.Name .. " " .. label .. " attempt " .. attempt .. " trig=" .. tostring(triggered) .. " held=" .. string.format("%.1f", heldFor) .. "s")
				task.wait(0.4)
			end
			setCompetitors(true)
			if _G.ProjectSakuraRestoreCam then
				pcall(_G.ProjectSakuraRestoreCam)
			end
			if confirmed then
				bossLootLog("loot CONFIRMED " .. d.Name .. " " .. label .. " (" .. proof .. ", " .. string.format("%.1f", os.clock() - dropStart) .. "s)")
			else
				bossLootLog("loot UNCONFIRMED " .. d.Name .. " " .. label .. " after " .. string.format("%.1f", os.clock() - dropStart) .. "s")
			end
			return confirmed, trigEver
		end

		-- Boss model names differ from wiki/target names (Dio Brando -> "Dio", Deku -> "Greenboy"?,
		-- Roland -> maybe "The Black Silence"): resolve by exact, alias, or containment either way.
		local function findBossModel(targetName)
			local lt = targetName:lower()
			local exact = workspace.Living:FindFirstChild(targetName)
			if exact then
				local h = exact:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 then
					return exact
				end
			end
			for _, m in ipairs(workspace.Living:GetChildren()) do
				local mn = m.Name:lower()
				local alias = ((lt:find("deku", 1, true) or lt:find("greenboy", 1, true)) and (mn:find("deku", 1, true) or mn:find("greenboy", 1, true))) or ((lt:find("roland", 1, true) or lt:find("black silence", 1, true)) and (mn:find("roland", 1, true) or mn:find("black silence", 1, true)))
				if mn == lt or mn:find(lt, 1, true) or (#mn >= 3 and lt:find(mn, 1, true)) or alias then
					local h = m:FindFirstChildOfClass("Humanoid")
					if h and h.Health > 0 then
						return m
					end
				end
			end
			return nil
		end

		-- Boss priority (user preset): Roland > Deku > Kim > Jotaro > Choso > Dio > Chariot Requiem.
		-- Lower rank = higher priority; distance only breaks ties within the same rank.
		local function bossPriorityRank(name)
			local ln = name:lower()
			if ln:find("roland", 1, true) or ln:find("black silence", 1, true) then
				return 0
			end
			if ln:find("deku", 1, true) or ln:find("greenboy", 1, true) then
				return 1
			end
			if ln:find("kim", 1, true) then
				return 2
			end
			if ln:find("jotaro", 1, true) then
				return 3
			end
			if ln:find("choso", 1, true) then
				return 4
			end
			if ln:find("dio", 1, true) then
				return 5
			end
			if ln:find("chariot", 1, true) then
				return 6
			end
			return 7
		end

		-- Kim mechanic: he is shielded/invulnerable until his Blade Lineage Swordsman minions die.
		local function findKimMinion(kim, myRoot)
			local kpos
			pcall(function() kpos = kim:GetPivot().Position end)
			local ref = kpos or (myRoot and myRoot.Position)
			local bestM, bestD = nil, nil
			for _, m in ipairs(workspace.Living:GetChildren()) do
				if m ~= kim and m.Name == "Blade Lineage Swordsman" then
					local h = m:FindFirstChildOfClass("Humanoid")
					if h and h.Health > 0 then
						local p
						pcall(function() p = m:GetPivot().Position end)
						local d = (p and ref) and (p - ref).Magnitude or 99999
						if d < 400 and (not bestD or d < bestD) then
							bestM, bestD = m, d
						end
					end
				end
			end
			return bestM
		end

		local function hatCounts()
			local nChar = 0
			local bp = lp:FindFirstChild("Backpack")
			if bp then
				for _, c in ipairs(bp:GetChildren()) do
					if c.Name == "Kujo's Hat" then
						nChar += 1
					end
				end
			end
			local ch = lp.Character
			if ch then
				for _, c in ipairs(ch:GetChildren()) do
					if c.Name == "Kujo's Hat" then
						nChar += 1
					end
				end
			end
			local nStore = 0
			local store = lp.Data and lp.Data:FindFirstChild("ItemStorage")
			if store then
				for _, c in ipairs(store:GetChildren()) do
					if c.Name == "Kujo's Hat" then
						nStore += 1
					end
				end
			end
			return nChar, nStore
		end

		local function collectDropsNear(centerPos, minSeconds, desperate)
			if not centerPos then
				return
			end
			local farmT = _G.ProjectSakuraBossFarm
			if farmT._looting then
				return
			end
			farmT._looting = true
			setLootNoClip(true)
			local lootGen = farmT.gen
			local done = farmT._lootDone
			if not done then
				done = {}
				farmT._lootDone = done
			end
			local failCount = {}
			local t0 = os.clock()
			local lastPendingAt = t0
			while true do
				farmT.lastTick = os.clock()
				if not farmT.active or farmT.gen ~= lootGen then
					break
				end
				if os.clock() - t0 > 180 then
					bossLootLog("loot phase cap 180s reached -> moving on")
					break
				end
				-- Despair window (post-Deku Roland summon) may expire during this loot
				-- phase (20s minimum + 10s Grace hold). Once this phase's Grace is
				-- secured and Despair is live, end loot early; leftover boxes are
				-- covered later by the item farm's vacuum. Only for Deku deaths.
				if desperate and lp.Data.Mastery.Value >= 3 then
					local graceSecured = false
					for obj in pairs(done) do
						if obj.Name == "OA's Grace" then
							graceSecured = true
							break
						end
					end
					if graceSecured then
						local rolGate = false
						for _, n in ipairs(farmT.targets or {}) do
							if n:lower():find("roland", 1, true) then
								rolGate = true
								break
							end
						end
						local desOn = false
						local rcF = workspace.Map:FindFirstChild("RuinedCity")
						local spF = rcF and rcF:FindFirstChild("Spawn")
						if spF then
							for _, d in ipairs(spF:GetDescendants()) do
								if d:IsA("ProximityPrompt") and d.ObjectText == "Despair" and d.Enabled then
									desOn = true
									break
								end
							end
						end
						if rolGate and desOn then
							bossLootLog("Despair window open + Grace secured -> ending loot phase early to summon Roland (leftover drops left for item farm)")
							break
						end
					end
				end
				local elapsed = os.clock() - t0
				local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				local pending = {}
				local itemFolder = workspace:FindFirstChild("Item")
				if itemFolder then
					local seenPromptsI = {}
					for _, d in ipairs(itemFolder:GetChildren()) do
						if not done[d] then
							local prompt = afPromptOf(d)
							if prompt and prompt.Enabled and not seenPromptsI[prompt] then
								seenPromptsI[prompt] = true
								local tier = dropTier(d, prompt)
								if DROP_NAMES[d.Name] or tier <= 1 then
									local pos = afPositionOf(d)
									if pos and (pos - centerPos).Magnitude < 300 then
										local dist = hrp and (pos - hrp.Position).Magnitude or (pos - centerPos).Magnitude
										pending[#pending + 1] = { obj = d, dist = dist, tier = tier }
									end
								end
							end
						end
					end
				end
				-- Item2 holds named spec drops (OA's Grace, Dio's Bone, ...) outside workspace.Item
				local item2 = workspace:FindFirstChild("Item2")
				if item2 then
					local seenPrompts = {}
					for _, d in ipairs(item2:GetDescendants()) do
						if not done[d] then
							local prompt = afPromptOf(d)
							if prompt and prompt.Enabled and not seenPrompts[prompt] then
								seenPrompts[prompt] = true
								local tier = dropTier(d, prompt)
								if tier <= 1 then
									local pos = afPositionOf(d)
									if pos and (pos - centerPos).Magnitude < 300 then
										local dist = hrp and (pos - hrp.Position).Magnitude or (pos - centerPos).Magnitude
										pending[#pending + 1] = { obj = d, dist = dist, tier = tier }
									end
								end
							end
						end
					end
				end
				if #pending == 0 then
					if elapsed >= minSeconds and os.clock() - lastPendingAt >= 6 then
						break
					end
					task.wait(0.8)
				else
					lastPendingAt = os.clock()
					table.sort(pending, function(a, b)
						if a.tier ~= b.tier then
							return a.tier < b.tier
						end
						return a.dist < b.dist
					end)
					local target = pending[1].obj
					local ttier = pending[1].tier or 2
					local cok, cres, trigEver = pcall(confirmBossDrop, target, ttier)
					if not cok then
						bossLootLog("loot collector ERROR on " .. target.Name .. ": " .. tostring(cres))
						cres = false
					end
					if cres then
						done[target] = true
					elseif cok and trigEver == false then
						-- Prompt never triggered from any stand: retrying rounds
						-- just burns the phase (item farm held). Skip for the
						-- rest of this phase; item farm vacuums it later.
						done[target] = true
						bossLootLog("loot SKIP(noTrig) " .. target.Name .. " [" .. (TIER_NAMES[ttier + 1] or "B-NORMAL") .. "] prompt never triggered -> skip rest of phase")
					else
						failCount[target] = (failCount[target] or 0) + 1
						local maxRounds = ttier == 0 and 3 or 2
						if failCount[target] >= maxRounds then
							done[target] = true
							bossLootLog("loot SKIP " .. target.Name .. " [" .. (TIER_NAMES[ttier + 1] or "B-NORMAL") .. "] unconfirmed after " .. maxRounds .. " rounds this phase (will retry next loot phase)")
						else
							task.wait(2)
						end
					end
				end
			end
			setLootNoClip(false)
			farmT._looting = false
		end

		local function spawnMonitors()
			local myGen = _G.ProjectSakuraBossFarm.gen
			task.spawn(function()
				-- Ronin (Successor of Niten Ichiryu, ID 242) loop. Only runs when
				-- 242 is the chosen combat stand. Measured live (PH12/PH14/PH15):
				-- Q Empyrean Eyes lasts ~41s (DefMulti 0.75->0.5, FlowState set);
				-- G Niten stance (AuraState, DefMulti->0.6) swaps E/R/T for
				-- Six Realms / Supreme Bliss / Mani Katti. Q/G are status casts
				-- needing GROUNDED contact: freefall-park touch on the boss +
				-- key spam until UsedValues flips (boss hits interrupt single
				-- presses). Spam from the attacher Above park (7.5 while farm
				-- active): M1 x3 + T priority, E/R filler, H/Y ignored.
				-- Empyrean end (DefMulti revert / Flow gone) -> reset character,
				-- wait respawn + Niten ready (~23s), repeat. H/Y never pressed.
				local myGenR = _G.ProjectSakuraBossFarm.gen
				local function rTick()
					_G.ProjectSakuraBossFarm._roninTick = os.clock()
				end
				local function rUv()
					local ch = lp.Character
					local u = ch and ch:FindFirstChild("UsedValues")
					if not u then return nil end
					local function gv(n)
						local v = u:FindFirstChild(n)
						return v and v.Value or nil
					end
					return { def = gv("DefMulti"), aura = gv("AuraState"), flow = gv("FlowState") }
				end
				local function rSig(u)
					if not u then return "noUV" end
					return "DefM=" .. tostring(u.def) .. " Aura=" .. tostring(u.aura) .. " Flow=" .. tostring(u.flow)
				end
				local function rHasNiten()
					local cds = lp.PlayerGui:FindFirstChild("Cooldowns")
					if not cds then return false end
					for _, d in ipairs(cds:GetDescendants()) do
						if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.Text:lower():find("niten", 1, true) then
							return true
						end
					end
					return false
				end
				local function rPress(k)
					local code = Enum.KeyCode[k]
					if code then
						VirtualInputManager:SendKeyEvent(true, code, false, game)
						task.wait(0.08)
						VirtualInputManager:SendKeyEvent(false, code, false, game)
					end
				end
				local function rClick()
					local cam = workspace.CurrentCamera
					if cam then
						VirtualInputManager:SendMouseButtonEvent(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2, 0, true, game, 1)
						task.wait(0.08)
						VirtualInputManager:SendMouseButtonEvent(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2, 0, false, game, 1)
					end
				end
				local function rBossPos(boss)
					local p = nil
					pcall(function() p = boss:GetPivot().Position end)
					return p
				end
				local function rAbort(farm, bossName)
					if _G.ProjectSakuraBossFarm.gen ~= myGenR or not farm.active then return true end
					if farm._held or farm._looting then return true end
					if farm.combatStandId ~= 242 or lp.Data.Stand.Value ~= 242 then return true end
					if farm.name ~= bossName then return true end
					return false
				end
				local function rTouchLand(farm, boss)
					local t0 = os.clock()
					local lastTP = 0
					while os.clock() - t0 < 3 do
						rTick()
						if _G.ProjectSakuraBossFarm.gen ~= myGenR or not farm.active then return false end
						isAttaching = false
						if farm._shredParkPos then
							farm._shredParkPos.at = os.clock()
						end
						local ph2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
						local hrp2 = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
						local bp2 = rBossPos(boss)
						if not ph2 or not hrp2 or not bp2 or ph2.Health <= 0 then return false end
						local d = (hrp2.Position - bp2).Magnitude
						local okSt, st2 = pcall(function() return ph2:GetState() end)
						local grounded = ph2.FloorMaterial ~= Enum.Material.Air and okSt and st2 == Enum.HumanoidStateType.Running and hrp2.AssemblyLinearVelocity.Magnitude < 3
						if grounded and d < 6 then return true end
						if ph2.FloorMaterial == Enum.Material.Air and os.clock() - lastTP > 0.3 then
							hrp2.AssemblyLinearVelocity = Vector3.zero
							hrp2.CFrame = CFrame.lookAt(bp2 + Vector3.new(0, 3, 0), bp2)
							lastTP = os.clock()
						end
						task.wait(0.1)
					end
					return false
				end
				while _G.ProjectSakuraBossFarm.active and _G.ProjectSakuraBossFarm.gen == myGenR do
					task.wait(0.25)
					rTick()
					local farm = _G.ProjectSakuraBossFarm
					local engaged = farm.name and farm.name ~= "Chariot Requiem" and not farm._held and not farm._looting
					local roninOn = farm.combatStandId == 242 and lp.Data.Stand.Value == 242 and not running
					if engaged and roninOn then
						local bossName = farm.name
						local boss = findBossModel(bossName)
						local bHum = boss and boss:FindFirstChildOfClass("Humanoid")
						if boss and bHum and bHum.Health > 0 then
							local okCycle, errCycle = pcall(function()
								-- cycle: reset -> respawn + Niten ready -> touch Q/G -> spam -> Empyrean-end reset
								local humR = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
								if humR and humR.Health > 0 then
									humR.Health = 0
								end
								local bp0 = rBossPos(boss)
								if bp0 then
									farm._shredParkPos = { pos = bp0, height = 6, freefall = true, at = os.clock() }
								end
								local rt0 = os.clock()
								local respawnAt = nil
								local seenN = false
								local ready = false
								while os.clock() - rt0 < 45 do
									rTick()
									if rAbort(farm, bossName) then
										farm._shredParkPos = nil
										return
									end
									isAttaching = false
									if farm._shredParkPos then
										farm._shredParkPos.at = os.clock()
									end
									local hNow = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
									local alive = hNow ~= nil and hNow.Health > 0
									if alive and not respawnAt then
										respawnAt = os.clock()
									end
									local hasN = alive and rHasNiten()
									if hasN then
										seenN = true
									end
									if alive and seenN and not hasN then
										ready = true
										break
									end
									if alive and respawnAt and os.clock() - respawnAt > 30 then
										local u = rUv()
										if u and u.def ~= nil then
											ready = true
											break
										end
									end
									task.wait(0.4)
								end
								if not ready then
									farm._shredParkPos = nil
									bossLootLog("RONIN: Niten-ready wait timed out on " .. bossName)
									return
								end
								local qAt = nil
								local qOk = false
								for win = 1, 4 do
									if qOk then break end
									if rAbort(farm, bossName) then
										farm._shredParkPos = nil
										return
									end
									rTouchLand(farm, boss)
									local w0 = os.clock()
									while os.clock() - w0 < 2.5 do
										rTick()
										if rAbort(farm, bossName) then
											farm._shredParkPos = nil
											return
										end
										isAttaching = false
										if farm._shredParkPos then
											farm._shredParkPos.at = os.clock()
										end
										rPress("Q")
										local uq = rUv()
										if uq and (uq.def == 0.5 or uq.flow == true) then
											qOk = true
											qAt = os.clock() - 0.15
											break
										end
										local ph2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
										if not ph2 or ph2.Health <= 0 then
											farm._shredParkPos = nil
											return
										end
										local okSt, st2 = pcall(function() return ph2:GetState() end)
										if not (okSt and st2 == Enum.HumanoidStateType.Running) then
											break
										end
										task.wait(0.07)
									end
									local hh = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
									if not hh or hh.Health < 180 then
										farm._shredParkPos = nil
										bossLootLog("RONIN: Q abort hp=" .. tostring(hh and math.ceil(hh.Health)) .. " on " .. bossName)
										return
									end
								end
								if not qOk then
									farm._shredParkPos = nil
									bossLootLog("RONIN: Q failed on " .. bossName .. " -> retry next cycle")
									return
								end
								local gOk = false
								for win = 1, 3 do
									if gOk then break end
									if rAbort(farm, bossName) then
										farm._shredParkPos = nil
										return
									end
									rTouchLand(farm, boss)
									local w0 = os.clock()
									while os.clock() - w0 < 2.5 do
										rTick()
										if rAbort(farm, bossName) then
											farm._shredParkPos = nil
											return
										end
										isAttaching = false
										if farm._shredParkPos then
											farm._shredParkPos.at = os.clock()
										end
										rPress("G")
										local ug = rUv()
										if ug and ug.aura == true then
											gOk = true
											break
										end
										task.wait(0.12)
									end
									local hh = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
									if not hh or hh.Health < 180 then
										break
									end
								end
								bossLootLog("RONIN: casts q=" .. tostring(qOk) .. " g=" .. tostring(gOk) .. " uv=[" .. rSig(rUv()) .. "] on " .. bossName .. " hp=" .. tostring(math.ceil(bHum.Health)) .. " myHp=" .. tostring(lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") and math.ceil(lp.Character:FindFirstChildOfClass("Humanoid").Health)))
								farm._shredParkPos = nil
								isAttaching = true
								local baseDef = nil
								do
									local ub = rUv()
									if ub then baseDef = ub.def end
								end
								local lastSig = rSig(rUv())
								local iters = 0
								local t1 = os.clock()
								bossLootLog("RONIN: spam start on " .. bossName .. " hp=" .. tostring(math.ceil(bHum.Health)) .. " uv=[" .. lastSig .. "]")
								while os.clock() - t1 < 60 do
									rTick()
									if rAbort(farm, bossName) then
										farm._shredParkPos = nil
										return
									end
									rClick()
									task.wait(0.12)
									rClick()
									task.wait(0.12)
									rClick()
									rPress("T")
									if iters % 3 == 0 then rPress("E") end
									if iters % 3 == 1 then rPress("R") end
									task.wait(0.25)
									iters += 1
									if bHum.Health <= 0 then
										bossLootLog("RONIN: kill on " .. bossName)
										return
									end
									local phNow = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
									if not phNow or phNow.Health <= 0 then
										bossLootLog("RONIN: player died during spam on " .. bossName)
										return
									end
									local uNow = rUv()
									local sigNow = rSig(uNow)
									if sigNow ~= lastSig then
										local ageQ = qAt and (os.clock() - qAt) or -1
										local ended = false
										if ageQ > 5 and uNow then
											if baseDef ~= nil and uNow.def ~= nil and uNow.def ~= baseDef then
												ended = true
											end
											if uNow.flow ~= true and lastSig:find("Flow=true", 1, true) then
												ended = true
											end
										end
										lastSig = sigNow
										if ended then
											bossLootLog("RONIN: Empyrean ended ageQ=" .. string.format("%.1f", ageQ) .. " on " .. bossName .. " -> reset + repeat")
											local phR = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
											if phR and phR.Health > 0 then
												phR.Health = 0
											end
											return
										end
									end
									if qAt and os.clock() - qAt > 50 then
										bossLootLog("RONIN: 50s cap from Q on " .. bossName .. " -> reset + repeat")
										local phR = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
										if phR and phR.Health > 0 then
											phR.Health = 0
										end
										return
									end
								end
							end)
							if not okCycle then
								farm._shredParkPos = nil
								bossLootLog("RONIN: cycle error " .. tostring(errCycle))
							end
						end
					end
				end
				if _G.ProjectSakuraBossFarm then
					_G.ProjectSakuraBossFarm._shredParkPos = nil
				end
			end)
			task.spawn(function()
			local qteMode = false
			local shredMode = false
			local roninMode = false
			local skillStarted = false
			local lastBestName = nil
			local lastBestPos = nil
			local wasWaiting = false
			local wasHeld = false
			local lastDioSummonAt = _G.ProjectSakuraBossFarm._lastDioSummonAt or 0
			local lastSummonTotalHats = -1
			local lastRolandSummonAt = _G.ProjectSakuraBossFarm._lastRolandSummonAt or 0
			local scrLastHp = nil
			local scrProgressAt = 0
			local scrSkipUntil = 0
			local bossSkipUntil = {}
			local stuckTrackName = nil
			local stuckTrackHp = nil
			local stuckTrackAt = 0
			local kimMinionPhase = false
			local lastCombatSwapTry = 0
			while _G.ProjectSakuraBossFarm.active and _G.ProjectSakuraBossFarm.gen == myGen do
				_G.ProjectSakuraBossFarm.lastTick = os.clock()
				if _G.ProjectSakuraBossFarm._held then
					if not wasHeld then
						wasHeld = true
						skillStarted = false
						qteMode = false
						roninMode = false
						isAttaching = false
						setRunning(false)
						_G.ProjectSakuraBossFarm.name = nil
						bossLootLog("HELD by AFO priority (farm stays ACTIVE/armed, targets kept)")
					end
					task.wait(0.5)
					continue
				end
				if wasHeld then
					wasHeld = false
					-- Back from AFO Standless: swap back to combat stand before resuming
					local csId = _G.ProjectSakuraBossFarm.combatStandId
					if csId and lp.Data.Stand.Value ~= csId then
						local foundSlot = nil
						for i = 1, 25 do
							local v = lp.Data:FindFirstChild("Slot" .. i)
							if v and v.Value == csId then
								foundSlot = i
								break
							end
						end
						if foundSlot then
							_G.ProjectSakuraBossFarm.combatSlot = foundSlot
							if _G.ProjectSakuraSwapReady(12) then
								_G.ProjectSakuraStampSwap()
								local sr = ReplicatedStorage.Shared.Network.StorageRemote
								if foundSlot <= 6 then
									local r = sr:FindFirstChild("Slot" .. foundSlot)
									if r then r:FireServer() end
								elseif sr.UseStorageExtra then
									sr.UseStorageExtra:FireServer("Slot" .. foundSlot)
								end
							end
							local w = 0
							while w < 5 and lp.Data.Stand.Value ~= csId do
								task.wait(0.3)
								w += 0.3
							end
							learned = {}
							rebuildSkills()
						end
					end
					bossLootLog("hold released -> resuming targets")
				end
				if _G.ProjectSakuraBossFarm.lootUntil then
					if os.clock() < _G.ProjectSakuraBossFarm.lootUntil then
						isAttaching = false
						setRunning(false)
						skillStarted = false
						_G.ProjectSakuraBossFarm.name = nil
						_G.ProjectSakuraBossFarm.waitingForBoss = false
						local remain = _G.ProjectSakuraBossFarm.lootUntil - os.clock()
						if _G.ProjectSakuraBossFarm.lootAt then
							local lok, lerr = pcall(collectDropsNear, _G.ProjectSakuraBossFarm.lootAt, remain)
							if not lok then
								bossLootLog("loot collector ERROR: " .. tostring(lerr))
							end
						end
						_G.ProjectSakuraBossFarm.lootUntil = nil
						_G.ProjectSakuraBossFarm.lootAt = nil
						lastBestName = nil
						lastBestPos = nil
						bossLootLog("loot phase complete -> resume targets (farm stays ACTIVE)")
						continue
					else
						_G.ProjectSakuraBossFarm.lootUntil = nil
						_G.ProjectSakuraBossFarm.lootAt = nil
					end
				end
				local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				local best, bestDist, bestName, bestPos, bestRank
				for _, targetName in ipairs(_G.ProjectSakuraBossFarm.targets or {}) do
					local current = nil
					local ln2 = targetName:lower()
					local isAfoTarget = ln2:find("roland", 1, true) or ln2:find("black silence", 1, true) or ln2:find("deku", 1, true) or ln2:find("greenboy", 1, true)
					if not (targetName == "Chariot Requiem" and os.clock() < scrSkipUntil) and not (bossSkipUntil[targetName] ~= nil and os.clock() < bossSkipUntil[targetName]) and not (isAfoTarget and lp.Data.Mastery.Value < 3) then
						current = findBossModel(targetName)
					end
					if current then
						local humanoid = current:FindFirstChildOfClass("Humanoid")
						if humanoid and humanoid.Health > 0 then
							local effModel = current
							if current.Name:lower():find("kim", 1, true) then
								local minion = findKimMinion(current, myRoot)
								if minion then
									effModel = minion
									if not kimMinionPhase then
										kimMinionPhase = true
										bossLootLog("Kim minions alive -> killing Blade Lineage Swordsman first (Kim shielded)")
									end
								elseif kimMinionPhase then
									kimMinionPhase = false
									bossLootLog("Kim minions cleared -> Kim vulnerable")
								end
							end
							local pos
							pcall(function() pos = effModel:GetPivot().Position end)
							local dist = (myRoot and pos) and (pos - myRoot.Position).Magnitude or 0
							local rank = bossPriorityRank(targetName)
							if not bestRank or rank < bestRank or (rank == bestRank and dist < bestDist) then
								best, bestDist, bestName, bestPos, bestRank = effModel, dist, targetName, pos, rank
							end
						end
					end
				end
					if lastBestName then
					local prev = findBossModel(lastBestName)
					local prevHum = prev and prev:FindFirstChildOfClass("Humanoid")
					local prevAlive = prev ~= nil and prevHum ~= nil and prevHum.Health > 0
					if not prevAlive and lastBestPos then
						isAttaching = false
						setRunning(false)
						skillStarted = false
						_G.ProjectSakuraBossFarm.name = nil
						bossLootLog("loot phase 20s at " .. tostring(lastBestPos) .. " after " .. lastBestName .. " (confirming each drop before moving on)")
						if _G.ProjectSakuraBossFarm.collectLoot then
							local lnB = lastBestName:lower()
							local desperateDeku = lnB:find("deku", 1, true) ~= nil or lnB:find("greenboy", 1, true) ~= nil
							local lok, lerr = pcall(collectDropsNear, lastBestPos, 20, desperateDeku)
							if not lok then
								bossLootLog("loot collector ERROR: " .. tostring(lerr))
							end
						else
							task.wait(20)
						end
						skillStarted = false
						lastBestName = nil
						lastBestPos = nil
						_G.ProjectSakuraBossFarm.lastTick = os.clock()
						bossLootLog("loot phase complete -> resume targets (farm stays ACTIVE)")
						continue
					end
				end
				if not best then
					-- OVERNIGHT HOLD: no selected boss is live right now. NEVER stop the farm here;
					-- stay armed, pause skills/attacher, restore menus, and rescan for respawns.
					_G.ProjectSakuraBossFarm.name = nil
					_G.ProjectSakuraBossFarm.waitingForBoss = true
					isAttaching = false
					setRunning(false)
					skillStarted = false
					-- Self-heal: an AFO combat cycle retargets this farm to {Deku/Roland} only.
					-- If the cycle ended without restoring normal targets, swap them back now so
					-- the farm never sits idle-waiting for a Kuzma-only boss while others are live.
					do
						local tg = _G.ProjectSakuraBossFarm.targets or {}
						local allAfo = #tg > 0
						for _, n in ipairs(tg) do
							local ln = n:lower()
							if not (ln:find("deku") or ln:find("greenboy") or ln:find("roland") or ln:find("black silence")) then
								allAfo = false
								break
							end
						end
						local kuz2 = workspace.Map.NPCs:FindFirstChild("Kuzma")
						local aofa = _G.ProjectSakuraAutoOFA
						local cycleBusy = aofa and aofa.on and (aofa.phase == "dialogue" or aofa.phase == "gamble" or aofa.phase == "combat")
						if allAfo and not kuz2 and not cycleBusy and _G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.selected then
							local filtered = {}
							for _, n in ipairs(_G.ProjectSakuraBossModule.selected()) do
								local ln = n:lower()
								if not (ln:find("deku") or ln:find("greenboy") or ln:find("roland") or ln:find("black silence")) then
									filtered[#filtered + 1] = n
								end
							end
							if #filtered > 0 then
								_G.ProjectSakuraBossFarm.targets = filtered
								bossLootLog("combat cycle over: restored normal boss targets=" .. table.concat(filtered, ","))
							end
						end
					end
					-- Dio summon: with Dio targeted + a Kujo's Hat owned, sacrifice it at the Depths
					-- "Sacrifice" prompt (Map.Depth.Spawn). Model spawns as "Dio" after a delay.
					do
						local dioTargeted = false
						for _, n in ipairs(_G.ProjectSakuraBossFarm.targets or {}) do
							if n == "Dio Brando" then
								dioTargeted = true
								break
							end
						end
						if dioTargeted and not _G.ProjectSakuraBossFarm._summoning then
							local hatChar, hatStore = hatCounts()
							local hatTotal = hatChar + hatStore
							local due = hatTotal > 0 and os.clock() - lastDioSummonAt >= 45 and hatTotal ~= lastSummonTotalHats
							if due then
								lastDioSummonAt = os.clock()
								_G.ProjectSakuraBossFarm._lastDioSummonAt = lastDioSummonAt
								if hatChar == 0 then
									-- Hat is only in Item Storage: take it out first.
									-- Storage take-out requires being out of combat.
									local icGui = lp.PlayerGui:FindFirstChild("InCombat")
									local busyNear = false
									local hrpHat = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
									if hrpHat then
										for _, tn in ipairs(_G.ProjectSakuraBossFarm.targets or {}) do
											local bm = findBossModel(tn)
											if bm then
												local bp2 = nil
												pcall(function() bp2 = bm:GetPivot().Position end)
												if bp2 and (bp2 - hrpHat.Position).Magnitude < 40 then
													busyNear = true
													break
												end
											end
										end
									end
									if (icGui and icGui.Enabled) or busyNear then
										bossLootLog("Dio summon: Kujo's Hat in storage but in combat -> deferring take-out")
										continue
									end
									local mhHat = lp.PlayerGui:FindFirstChild("MenuHolder")
									local menuHat = mhHat and mhHat:FindFirstChild("Menu", true)
									local spHat = menuHat and menuHat:FindFirstChild("Storage")
									local bgBtnHat = nil
									if spHat then
										for _, d in ipairs(spHat:GetDescendants()) do
											if d:IsA("TextLabel") and d.Name == "ItemName" and d.Text == "Kujo's Hat" then
												bgBtnHat = d.Parent
												break
											end
										end
									end
									if bgBtnHat then
										fireBtn(bgBtnHat)
									end
									task.wait(1.5)
									local hc2 = hatCounts()
									hatChar = hc2
									if hatChar == 0 then
										lastSummonTotalHats = hatTotal
										bossLootLog("Dio summon: Kujo's Hat take-out failed (still in storage) - holding")
										continue
									end
								end
								wasWaiting = true
								_G.ProjectSakuraBossFarm._summoning = true
								bossLootLog("Kujo's Hat owned (x" .. hatTotal .. ") -> summoning Dio at Depths Sacrifice")
								if _G.ProjectSakuraFarm then
									pcall(function() _G.ProjectSakuraFarm.holdItem(true, "dio-summon") end)
								end
								local trig2 = false
								isAttaching = false
								do
									local depthFolder = workspace.Map:FindFirstChild("Depth")
									local spawnPart = depthFolder and depthFolder:FindFirstChild("Spawn")
									local prompt2 = nil
									if spawnPart then
										for _, d in ipairs(spawnPart:GetDescendants()) do
											if d:IsA("ProximityPrompt") and d.ActionText == "Sacrifice" then
												prompt2 = d
												break
											end
										end
										if not prompt2 then
											prompt2 = spawnPart:FindFirstChildWhichIsA("ProximityPrompt", true)
										end
									end
									local humx = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
									local hatTool = lp.Backpack and lp.Backpack:FindFirstChild("Kujo's Hat")
									if hatTool and humx then
										pcall(function() humx:EquipTool(hatTool) end)
										task.wait(0.5)
									end
									local hrpx = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
									if spawnPart and prompt2 and hrpx then
										hrpx.AssemblyLinearVelocity = Vector3.zero
										hrpx.CFrame = CFrame.lookAt(spawnPart.Position + Vector3.new(0, 1.5, 4), spawnPart.Position)
										task.wait(1)
										if _G.ProjectSakuraResetCamTop then
											pcall(_G.ProjectSakuraResetCamTop)
										end
										local dioComps = {}
										if depthFolder then
											for _, d in ipairs(depthFolder:GetDescendants()) do
												if d:IsA("ProximityPrompt") and d ~= prompt2 and d.Enabled then
													local pp = d.Parent
													local cpos = nil
													pcall(function() cpos = pp:IsA("BasePart") and pp.Position or pp:GetPivot().Position end)
													if cpos and (cpos - spawnPart.Position).Magnitude < 25 then
														dioComps[#dioComps + 1] = d
													end
												end
											end
										end
										for _, c in ipairs(dioComps) do pcall(function() c.Enabled = false end) end
										local conn2 = prompt2.Triggered:Connect(function()
											trig2 = true
										end)
										local vim2 = game:GetService("VirtualInputManager")
										pcall(function() prompt2:InputHoldBegin() end)
										pcall(function() vim2:SendKeyEvent(true, prompt2.KeyboardKeyCode, false, game) end)
										task.wait(math.max(prompt2.HoldDuration + 0.45, 0.8))
										pcall(function() vim2:SendKeyEvent(false, prompt2.KeyboardKeyCode, false, game) end)
										pcall(function() prompt2:InputHoldEnd() end)
										conn2:Disconnect()
										for _, c in ipairs(dioComps) do pcall(function() c.Enabled = true end) end
										if _G.ProjectSakuraRestoreCam then
											pcall(_G.ProjectSakuraRestoreCam)
										end
									end
								end
								local summoned = false
								local pollT = os.clock()
								while os.clock() - pollT < 25 do
									_G.ProjectSakuraBossFarm.lastTick = os.clock()
									if _G.ProjectSakuraBossFarm.gen ~= myGen or not _G.ProjectSakuraBossFarm.active then
										break
									end
									if findBossModel("Dio Brando") then
										summoned = true
										break
									end
									task.wait(0.5)
								end
								_G.ProjectSakuraBossFarm._summoning = false
								local hc2, hs2 = hatCounts()
								local afterTotal = hc2 + hs2
								if summoned then
									lastSummonTotalHats = afterTotal
									bossLootLog("Dio spawned via hat sacrifice -> engaging")
								elseif afterTotal < hatTotal then
									lastSummonTotalHats = afterTotal
									bossLootLog("hat sacrificed (trig=" .. tostring(trig2) .. ") but Dio not spawned in 25s - will retry when a new hat is obtained")
									wasWaiting = false
								elseif hatChar > 0 then
									lastSummonTotalHats = -1
									bossLootLog("Dio summon attempt failed (trig=" .. tostring(trig2) .. ", hats unchanged) - retry in 45s")
									wasWaiting = false
								else
									lastSummonTotalHats = afterTotal
									bossLootLog("Dio summon needs a hat in backpack (storage-only hats unusable here) - holding")
									wasWaiting = false
								end
								continue
							end
						end
					end
					-- Roland summon: after a Deku kill the Ruined City star offers Despair
					-- ("Call upon", hold 1s) which summons Roland. Outside the AutoOFA gamble
					-- flow in Misc nothing pressed it in the normal boss farm, so a post-Deku
					-- Despair window expired unused. In this waiting branch (no selected boss
					-- live), with Roland targeted, Mastery>=3, Despair enabled, and no Grace
					-- stranded on the ground (collector/Misc clear it first; the star prompts
					-- stay disabled while it lies there), go press Despair with a targeted
					-- hold and the competing Hope prompt disabled.
					do
						local rolTargeted = false
						for _, n in ipairs(_G.ProjectSakuraBossFarm.targets or {}) do
							if n == "Roland" then
								rolTargeted = true
								break
							end
						end
						if rolTargeted and lp.Data.Mastery.Value >= 3 and not _G.ProjectSakuraBossFarm._summoning and os.clock() - lastRolandSummonAt >= 20 then
							local despairPrompt, hopePrompt, starPos = nil, nil, nil
							local rcFolder = workspace.Map:FindFirstChild("RuinedCity")
							local starSpawn = rcFolder and rcFolder:FindFirstChild("Spawn")
							if starSpawn then
								pcall(function() starPos = starSpawn.Position end)
								if not starPos then
									pcall(function() starPos = starSpawn:GetPivot().Position end)
								end
								for _, d in ipairs(starSpawn:GetDescendants()) do
									if d:IsA("ProximityPrompt") then
										if d.ObjectText == "Despair" and d.Enabled then
											despairPrompt = d
										elseif d.ObjectText == "Hope" then
											hopePrompt = d
										end
									end
								end
							end
							local graceOnGround = false
							local item2Folder = workspace:FindFirstChild("Item2")
							if item2Folder then
								for _, d in ipairs(item2Folder:GetDescendants()) do
									if d:IsA("ProximityPrompt") and d.ObjectText == "OA's Grace" and d.Enabled then
										graceOnGround = true
										break
									end
								end
							end
							if despairPrompt and starPos and not graceOnGround then
								lastRolandSummonAt = os.clock()
								_G.ProjectSakuraBossFarm._lastRolandSummonAt = lastRolandSummonAt
								wasWaiting = true
								_G.ProjectSakuraBossFarm._summoning = true
								bossLootLog("Despair star enabled + Roland targeted -> summoning Roland via Despair")
								if _G.ProjectSakuraFarm then
									pcall(function() _G.ProjectSakuraFarm.holdItem(true, "roland-summon") end)
								end
								local hrpr = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
								if hrpr then
									hrpr.AssemblyLinearVelocity = Vector3.zero
									hrpr.CFrame = CFrame.lookAt(starPos + Vector3.new(0, 1.5, 4), starPos)
								end
								task.wait(1)
								if _G.ProjectSakuraResetCamTop then
									pcall(_G.ProjectSakuraResetCamTop)
								end
								if hopePrompt then
									pcall(function() hopePrompt.Enabled = false end)
								end
								local trigR = false
								local connR = despairPrompt.Triggered:Connect(function()
									trigR = true
								end)
								local vimR = game:GetService("VirtualInputManager")
								pcall(function() despairPrompt:InputHoldBegin() end)
								pcall(function() vimR:SendKeyEvent(true, despairPrompt.KeyboardKeyCode, false, game) end)
								task.wait(math.max(despairPrompt.HoldDuration + 0.45, 0.8))
								pcall(function() vimR:SendKeyEvent(false, despairPrompt.KeyboardKeyCode, false, game) end)
								pcall(function() despairPrompt:InputHoldEnd() end)
								connR:Disconnect()
								if hopePrompt then
									pcall(function() hopePrompt.Enabled = true end)
								end
								if _G.ProjectSakuraRestoreCam then
									pcall(_G.ProjectSakuraRestoreCam)
								end
								local summonedR = false
								local pollR = os.clock()
								while os.clock() - pollR < 20 do
									_G.ProjectSakuraBossFarm.lastTick = os.clock()
									if _G.ProjectSakuraBossFarm.gen ~= myGen or not _G.ProjectSakuraBossFarm.active then
										break
									end
									if findBossModel("Roland") then
										summonedR = true
										break
									end
									task.wait(0.5)
								end
								_G.ProjectSakuraBossFarm._summoning = false
								if summonedR then
									bossLootLog("Roland spawned via Despair -> engaging")
								else
									bossLootLog("Despair pressed (trig=" .. tostring(trigR) .. ") but Roland not spawned in 20s - retry in 20s if star still enabled")
									wasWaiting = false
								end
								continue
							end
						end
					end
					if not wasWaiting then
						wasWaiting = true
						_G.ProjectSakuraBossFarm._lootDone = {}
						restoreGameUIs()
						bossLootLog("no selected boss live - WAITING FOR SPAWN targets=" .. table.concat(_G.ProjectSakuraBossFarm.targets or {}, ",") .. " (farm stays ACTIVE)")
						-- Priority: Kuzma(none) > Bosses(none live) > Item farm -> release hold so the
						-- user's item toggle resumes looting while boss farm waits (toggle untouched)
						if _G.ProjectSakuraFarm then
							pcall(function() _G.ProjectSakuraFarm.holdItem(false) end)
							bossLootLog("nothing to fight + no AFO -> item hold released, session resumes while boss farm waits")
						end
					end
					task.wait(2)
					continue
				end
				if wasWaiting then
					wasWaiting = false
					_G.ProjectSakuraBossFarm._lootDone = {}
					bossLootLog("selected boss spawned -> engaging " .. tostring(bestName))
					-- Priority: Bosses > Item farm -> HOLD items (toggle stays ON, loop skips pickups)
					if _G.ProjectSakuraFarm then
						pcall(function() _G.ProjectSakuraFarm.holdItem(true, "boss") end)
						bossLootLog("boss priority -> item farm held (toggle stays ON)")
					end
				end
				_G.ProjectSakuraBossFarm.waitingForBoss = false
				if bestName == "Chariot Requiem" then
					local shp = best:FindFirstChildOfClass("Humanoid").Health
					if scrLastHp == nil or shp < scrLastHp - 0.5 then
						scrLastHp = shp
						scrProgressAt = os.clock()
					elseif os.clock() - scrProgressAt > 120 and os.clock() >= scrSkipUntil then
						scrSkipUntil = os.clock() + 120
						scrLastHp = nil
						scrProgressAt = os.clock()
						bossLootLog("SCR no QTE progress for 120s -> deprioritizing SCR for 120s (next boss, else item session resumes)")
					end
				end
				-- Generic stuck-boss guard: a boss wedged in a knockdown/getup state
				-- (root clipped underground, damage-immune) can freeze HP forever
				-- while the farm hovers. If engaged HP doesn't drop for 60s while
				-- the player is alive, deprioritize that boss for 180s and move on.
				if bestName ~= "Chariot Requiem" then
					local bhp = best:FindFirstChildOfClass("Humanoid").Health
					local pHum2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
					if stuckTrackName ~= bestName then
						stuckTrackName = bestName
						stuckTrackHp = bhp
						stuckTrackAt = os.clock()
					elseif pHum2 and pHum2.Health > 0 then
						if bhp < stuckTrackHp - 0.5 then
							stuckTrackHp = bhp
							stuckTrackAt = os.clock()
						elseif os.clock() - stuckTrackAt > 120 and not (bossSkipUntil[bestName] and os.clock() < bossSkipUntil[bestName]) then
							bossSkipUntil[bestName] = os.clock() + 180
							stuckTrackAt = os.clock()
							stuckTrackHp = bhp
							bossLootLog("BOSS STUCK: no HP progress for 120s on " .. bestName .. " (hp=" .. tostring(math.ceil(bhp)) .. ") -> deprioritizing for 180s (next boss/item session resumes)")
						end
					else
						-- Player dead/respawning: pause the alive-time tracker
						-- (dying/respawning cycles must not count toward the skip).
						if bhp < stuckTrackHp - 0.5 then
							stuckTrackHp = bhp
						end
						stuckTrackAt = os.clock()
					end
				end
				-- Ensure combat stand while engaging (release/start swaps can be rejected in
				-- combat, e.g. OFA-equipped after a gamble cycle): retry throttled every 8s.
				do
					local csId2 = _G.ProjectSakuraBossFarm.combatStandId
					if csId2 and lp.Data.Stand.Value ~= csId2 and lp.Data.Stand.Value ~= 121 and os.clock() - lastCombatSwapTry >= 8 then
						lastCombatSwapTry = os.clock()
						local fs = nil
						for i = 1, 25 do
							local v = lp.Data:FindFirstChild("Slot" .. i)
							if v and v.Value == csId2 then
								fs = i
								break
							end
						end
						if fs and _G.ProjectSakuraSwapReady(12) then
							_G.ProjectSakuraStampSwap()
							local sr = ReplicatedStorage.Shared.Network.StorageRemote
							if fs <= 6 then
								local r = sr:FindFirstChild("Slot" .. fs)
								if r then r:FireServer() end
							elseif sr.UseStorageExtra then
								sr.UseStorageExtra:FireServer("Slot" .. fs)
							end
							local w = 0
							while w < 3 and lp.Data.Stand.Value ~= csId2 do
								task.wait(0.3)
								w += 0.3
							end
							if lp.Data.Stand.Value == csId2 then
								learned = {}
								rebuildSkills()
							end
						end
					end
				end
				if bestPos then
					lastBestPos = bestPos
				end
				_G.ProjectSakuraBossFarm.name = bestName
				if bestName ~= lastBestName then
					lastBestName = bestName
					if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
						pcall(function() _G.ProjectSakuraFarm.holdItem(true, "boss") end)
					end
					if _G.ProjectSakuraLog then
						_G.ProjectSakuraLog.write("[BOSS FARM] target -> " .. bestName .. " hp=" .. tostring(best:FindFirstChildOfClass("Humanoid").Health))
					end
				end
				local needsSelect = not (selectedKey and targetEntries[selectedKey] and targetEntries[selectedKey].instance == best)
				if needsSelect then
					local foundKey
					for key, entry in pairs(targetEntries) do
						if entry.instance == best then
							foundKey = key
							break
						end
					end
					if not foundKey then
						rebuildLiving()
						for key, entry in pairs(targetEntries) do
							if entry.instance == best then
								foundKey = key
								break
							end
						end
					end
					if foundKey then
						selectTarget(foundKey)
					end
				end
				if bestName == "Chariot Requiem" then
					if not qteMode then
						qteMode = true
						shredMode = false
						roninMode = false
						setRunning(false)
					end
				elseif _G.ProjectSakuraBossFarm.combatStandId == 311 and lp.Data.Stand.Value == 311 then
					-- Midknight (New Dawn) shred mode: Q buff + grounded G flames,
					-- lure-park above the flame, reset to refresh cooldowns.
					-- The shred watcher (spawnMonitors) drives combat. AutoSkill
					-- is force-stopped EVERY tick here (user rule): armed-key
					-- presses would fight the watcher (Q toggles, G cooldowns).
					shredMode = true
					qteMode = false
					skillStarted = false
					setRunning(false)
				elseif _G.ProjectSakuraBossFarm.combatStandId == 242 and lp.Data.Stand.Value == 242 then
					-- Ronin (Successor of Niten Ichiryu, ID 242) mode: grounded
					-- Q (Empyrean Eyes) + G (Niten) status pops, then attacher
					-- spam M1 x3 + T priority (E/R filler, H/Y ignored) until
					-- Empyrean ends (~41s, DefMulti revert), reset + repeat.
					-- The ronin watcher (spawnMonitors) drives combat. AutoSkill
					-- is force-stopped EVERY tick here (user rule): armed-key
					-- presses would fight the watcher (Q/G cooldowns, H/Y).
					roninMode = true
					shredMode = false
					qteMode = false
					skillStarted = false
					setRunning(false)
				else
					shredMode = false
					roninMode = false
					qteMode = false
					if not skillStarted then
						skillStarted = true
						setRunning(true)
						task.spawn(skillLoop)
					end
				end
				isAttaching = true
				task.wait(0.25)
			end
			if _G.ProjectSakuraBossFarm.gen == myGen then
				for _, c in ipairs(shownConns) do
					pcall(function()
						c:Disconnect()
					end)
				end
				if _G.ProjectSakuraLog then
					_G.ProjectSakuraLog.write("[BOSS FARM] stopped -> restoring state/menus")
				end
				restoreGameUIs()
				setRunning(_G.ProjectSakuraBossFarm.priorRunning or false)
				if _G.ProjectSakuraBossFarm.priorRunning and qteMode then
					task.spawn(skillLoop)
				end
				isAttaching = _G.ProjectSakuraBossFarm.priorAttaching or false
				for key in pairs(armed) do
					armed[key] = _G.ProjectSakuraBossFarm.priorArmed[key] == true
					if skillRows[key] then paintRow(key) end
				end
				refreshArmed()
				refreshAttachVisuals()
				setProjectSakuraBossVisible(false)
				_G.ProjectSakuraBossFarm.active = false
				_G.ProjectSakuraBossFarm.name = nil
				_G.ProjectSakuraBossFarm.targets = nil
				_G.ProjectSakuraBossFarm.waitingForBoss = false
				_G.ProjectSakuraBossFarm.lootUntil = nil
				_G.ProjectSakuraBossFarm.lootAt = nil
			end
		end)

		task.spawn(function()
			local myGen = _G.ProjectSakuraBossFarm.gen
			local qteGui = lp.PlayerGui:FindFirstChild("QuickTimeEvent")
			local pressedButtons = setmetatable({}, { __mode = "k" })
			local qteSeenAt = setmetatable({}, { __mode = "k" })
			local qteRing0 = setmetatable({}, { __mode = "k" })
			while _G.ProjectSakuraBossFarm.active and _G.ProjectSakuraBossFarm.gen == myGen do
				task.wait(0.05)
				local farm = _G.ProjectSakuraBossFarm
				local scr = workspace.Living:FindFirstChild("Chariot Requiem")
				local scrHum = scr and scr:FindFirstChildOfClass("Humanoid")
				local scrAlive = scrHum ~= nil and scrHum.Health > 0
				local scrSelected = false
				for _, t in ipairs(farm.targets or {}) do
					if t == "Chariot Requiem" then
						scrSelected = true
						break
					end
				end
				local isScrTarget = farm.name == "Chariot Requiem"
				-- Press live QTE buttons whenever SCR is alive+selected and no other boss is
				-- engaged (name nil while waiting/deprioritized). The old gate (name==SCR only)
				-- ignored every QTE assigned during the 120s skip window. Parking stays target-only.
				if scrAlive and scrSelected and (isScrTarget or not farm.name) then
					if isScrTarget then
						local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
						local pos = nil
						pcall(function() pos = scr:GetPivot().Position end)
						if hrp and pos then
							hrp.AssemblyLinearVelocity = Vector3.zero
							hrp.AssemblyAngularVelocity = Vector3.zero
							hrp.CFrame = CFrame.lookAt(pos + Vector3.new(0, 7.5, 0), pos)
						end
					end
					if not qteGui or qteGui.Parent == nil then
						qteGui = lp.PlayerGui:FindFirstChild("QuickTimeEvent")
					end
					if qteGui and qteGui.Enabled then
						local cam = workspace.CurrentCamera
						local vpY = (cam and cam.ViewportSize.Y) or 1080
						local ringRel = nil
						for _, d in ipairs(qteGui:GetDescendants()) do
							if d:IsA("ImageLabel") and d.ImageTransparency < 0.5 then
								ringRel = d.AbsoluteSize.Y / math.max(vpY, 1)
							end
						end
						for _, d in ipairs(qteGui:GetDescendants()) do
							if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and d.TextTransparency < 0.5 and d.BackgroundTransparency < 0.5 and not pressedButtons[d] then
								local txt = d.Text:gsub("^%s+", ""):gsub("%s+$", "")
								local code = (#txt <= 10 and txt ~= "") and Enum.KeyCode[txt] or nil
								if code then
									if not qteSeenAt[d] then
										qteSeenAt[d] = os.clock()
										qteRing0[d] = ringRel
									end
									local waited = os.clock() - qteSeenAt[d]
									local ring0 = qteRing0[d]
									-- Handler: ring tweens scale 0.35->0.15 over duration-0.1;
									-- perfect press window is |elapsed-duration|<=0.15s. Press near ring close.
									local ringReady = ringRel ~= nil and ((ring0 ~= nil and ringRel <= ring0 * 0.46) or ringRel <= 0.15)
									local fallback = ringRel == nil and waited > 0.35
									local stuckFallback = waited > 2.2
									if ringReady or fallback or stuckFallback then
										pressedButtons[d] = true
										VirtualInputManager:SendKeyEvent(true, code, false, game)
										task.wait(0.03)
										VirtualInputManager:SendKeyEvent(false, code, false, game)
										if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[SCR QTE] pressed " .. txt .. " hp=" .. tostring(math.ceil(scrHum.Health)) .. " waited=" .. tostring(math.floor(waited * 100) / 100)) end
									end
									break
								end
							end
						end
					end
				end
			end
		end)
		task.spawn(function()
			-- Midknight (New Dawn, ID 311) shred loop. Only runs when 311 is the
			-- chosen combat stand. Measured live: Q roughly doubles LMB damage;
			-- G (Cinder Rake) must be cast GROUNDED beside the boss - flames then
			-- tick ~25 dmg/s for ~17s while the boss stands in them; G cannot be
			-- recast until death/reset refreshes cooldowns. Loop: ground-cast
			-- Q+G at boss feet, park static above the flame so the boss lures
			-- onto/stays in it, reset character when the flame ends, repeat.
			local myGenSh = _G.ProjectSakuraBossFarm.gen
			_G.ProjectSakuraBossFarm._shredParkPos = nil
			local shPhase = "idle"
			local shResetAt = 0
			local shLastHp = nil
			local shStableAt = 0
			local shTicked = false
			local shTickedAt = 0
			local shHighTp = false
			local shFlip = false
			local shSafeSide = 0
			local shNextCastAt = 0
			local function shPress(k)
				local code = Enum.KeyCode[k]
				if code then
					VirtualInputManager:SendKeyEvent(true, code, false, game)
					task.wait(0.06)
					VirtualInputManager:SendKeyEvent(false, code, false, game)
				end
			end
			while _G.ProjectSakuraBossFarm.active and _G.ProjectSakuraBossFarm.gen == myGenSh do
				task.wait(0.1)
				local farm = _G.ProjectSakuraBossFarm
				farm._shredTick = os.clock()
				if farm._shredParkPos then
					farm._shredParkPos.at = os.clock()
				end
				local hollowModel = (hollowAutoOn and _G.ProjectSakuraHollowAutoTarget) or nil
				local hollowHum = hollowModel and hollowModel:FindFirstChildOfClass("Humanoid")
				local hollowEngaged = hollowModel ~= nil and hollowHum ~= nil and hollowHum.Health > 0 and not farm._held and not farm._looting and farm.name ~= "Chariot Requiem"
				local engaged = (farm.name and farm.name ~= "Chariot Requiem" and not farm._held and not farm._looting) or hollowEngaged
				local shredOn = farm.combatStandId == 311 and lp.Data.Stand.Value == 311 and not running
				if not (engaged and shredOn) then
					if shPhase ~= "idle" then
						shPhase = "idle"
						farm._shredParkPos = nil
					end
				else
					local boss = nil
					if farm.name and not farm._held and not farm._looting then
						boss = findBossModel(farm.name)
					end
					if not boss and hollowEngaged then
						boss = hollowModel
					end
					local shTargetName = (boss and boss.Name) or farm.name or "Hollow"
					local bHum = boss and boss:FindFirstChildOfClass("Humanoid")
					if not boss or not bHum or bHum.Health <= 0 then
						shPhase = "idle"
						farm._shredParkPos = nil
					elseif shPhase == "idle" then
						-- GROUNDED CAST: raycast ground beside boss, hold player
						-- there via the attacher override, settle until grounded,
						-- then Q -> G. Flames spawn at the caster's feet.
						local bpos = nil
						pcall(function() bpos = boss:GetPivot().Position end)
						local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
						local pHum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
						if bpos and hrp and pHum and pHum.Health > 0 and os.clock() < shNextCastAt then
							-- Backoff safe-park: hover high above the boss (out of
							-- melee, deaggroed) until the next cast attempt is due.
							farm._shredParkPos = { pos = bpos, height = 80, at = os.clock() }
						end
						if bpos and hrp and pHum and pHum.Health > 0 and os.clock() >= shNextCastAt then
							local zoff = shFlip and -25 or 25
							local castChar = lp.Character
							-- Windup-skip cast (user-proven manual method): ground at a
							-- safe spot, Q, G to start the windup, then TP behind the
							-- boss mid-windup so the flame releases at his feet
							-- instantly - no exposed grounded cast window to stun-cancel.
							local safePos = nil
							do
								local rpSafe = RaycastParams.new()
								rpSafe.FilterType = Enum.RaycastFilterType.Exclude
								rpSafe.FilterDescendantsInstances = { boss, lp.Character }
								local function groundOK(cand)
									local hitS = workspace:Raycast(cand + Vector3.new(0, 10, 0), Vector3.new(0, -40, 0), rpSafe)
									return hitS ~= nil and math.abs(hitS.Position.Y - bpos.Y) < 8 and hitS.Normal.Y > 0.7
								end
								local sideOffs = {
									Vector3.new(0, 0, 25),
									Vector3.new(0, 0, -25),
									Vector3.new(25, 0, 0),
									Vector3.new(-25, 0, 0),
									Vector3.new(18, 0, 18),
									Vector3.new(-18, 0, 18),
									Vector3.new(18, 0, -18),
									Vector3.new(-18, 0, -18),
								}
								for tries = 1, #sideOffs do
									local cand = bpos + sideOffs[((shSafeSide + tries - 1) % #sideOffs) + 1]
									if groundOK(cand) then
										safePos = cand
										break
									end
								end
								if not safePos then
									safePos = bpos + Vector3.new(0, 0, 25)
								end
							end
							local flamePos = safePos
							local safeCF = CFrame.lookAt(safePos + Vector3.new(0, 2, 0), bpos)
							farm._shredParkPos = { pos = safePos, height = 6, freefall = true, at = os.clock() }
							hrp.AssemblyLinearVelocity = Vector3.zero
							hrp.CFrame = safeCF
							local settle0 = os.clock()
							local settleState = "none"
							local groundedSince = nil
							local castAborted = false
							-- Grounded settle at the safe spot (windup start needs real
							-- floor contact; boss approach no longer matters - the TP
							-- during windup does the positioning).
							local groundedNow = false
							local okSettle, errSettle = pcall(function()
							while os.clock() - settle0 < 3 do
								if _G.ProjectSakuraBossFarm.gen ~= myGenSh or not _G.ProjectSakuraBossFarm.active then break end
								isAttaching = false
								if lp.Character ~= castChar then
									castAborted = true
									break
								end
								local ph2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
								local bposNow = nil
								pcall(function() bposNow = boss:GetPivot().Position end)
								if bposNow then
									bpos = bposNow
								end
								if ph2 then
									if ph2.Health <= 0 then
										castAborted = true
										break
									end
									local okSt, st2 = pcall(function() return ph2:GetState() end)
									settleState = tostring(st2) .. "/" .. tostring(ph2.FloorMaterial)
									groundedNow = ph2.FloorMaterial ~= Enum.Material.Air and okSt and st2 == Enum.HumanoidStateType.Running and hrp.AssemblyLinearVelocity.Magnitude < 2
									if groundedNow then
										if not groundedSince then
											groundedSince = os.clock()
										end
										if os.clock() - groundedSince >= 0.25 then
											break
										end
									else
										groundedSince = nil
									end
								end
								task.wait(0.1)
							end
							end)
							if not okSettle then
								castAborted = true
								bossLootLog("NEW DAWN SHRED: settle error " .. tostring(errSettle))
							end
							if not groundedNow then
								castAborted = true
							end
							local okCast, errCast = pcall(function()
							local distNowPre = (hrp.Position - bpos).Magnitude
							if castAborted or lp.Character ~= castChar then
								farm._shredParkPos = nil
								shNextCastAt = os.clock() + 5
								shSafeSide = (shSafeSide + 1) % 8
								bossLootLog("NEW DAWN SHRED: cast aborted (player died/not grounded) -> retry (safeSide=" .. tostring(shSafeSide) .. " settle=[" .. settleState .. "])")
							else
								isAttaching = false
								shPress("Q")
								task.wait(0.1)
								shPress("G")
								task.wait(0.15)
								-- TP behind the boss mid-windup: flame releases at his feet.
								local bpos2 = nil
								pcall(function() bpos2 = boss:GetPivot().Position end)
								if bpos2 then
									bpos = bpos2
								end
								local lookH = Vector3.new(0, 0, 1)
								local bhrp = nil
								pcall(function() bhrp = boss:FindFirstChild("HumanoidRootPart") end)
								if bhrp then
									local lv = bhrp.CFrame.LookVector
									local lh = Vector3.new(lv.X, 0, lv.Z)
									if lh.Magnitude > 0.1 then
										lookH = lh.Unit
									end
								end
								local behindPos = bpos - lookH * 3
								flamePos = behindPos
								isAttaching = false
								farm._shredParkPos = { pos = flamePos, height = 6, freefall = true, at = os.clock() }
								hrp.AssemblyLinearVelocity = Vector3.zero
								hrp.CFrame = CFrame.lookAt(behindPos + Vector3.new(0, 2, 0), bpos)
								task.wait(0.4)
								farm._shredParkPos = { pos = flamePos, height = 6, at = os.clock() }
								shLastHp = bHum.Health
								shStableAt = os.clock()
								shTicked = false
								shTickedAt = 0
								shHighTp = false
								shPhase = "lure"
								bossLootLog("NEW DAWN SHRED: windup-skip cast at " .. shTargetName .. " hp=" .. tostring(math.ceil(shLastHp)) .. " settle=[" .. settleState .. "] preDist=" .. tostring(math.floor(distNowPre * 10) / 10))
							end
							end)
							if not okCast then
								farm._shredParkPos = nil
								shPhase = "idle"
								shNextCastAt = os.clock() + 5
								bossLootLog("NEW DAWN SHRED: cast error " .. tostring(errCast))
							end
						end
					elseif shPhase == "lure" then
						if bHum.Health < shLastHp - 0.5 then
							shLastHp = bHum.Health
							shStableAt = os.clock()
							if not shTicked then
								shTicked = true
								-- Boss is standing in the flame: TP very high so he
								-- deaggros and stays in the fire instead of chasing
								-- us out of it (user-refined lure step). Immediate
								-- TP proven best on Deku + Jotaro (delayed TP let
								-- Jotaro wander out of the flame early).
								if farm._shredParkPos then
									farm._shredParkPos = { pos = farm._shredParkPos.pos, height = 80, at = os.clock() }
								end
								bossLootLog("NEW DAWN SHRED: boss in flame -> tp high to unaggro")
							end
						elseif os.clock() - shStableAt > 6 then
							farm._shredParkPos = nil
							if shTicked then
								bossLootLog("NEW DAWN SHRED: flame done on " .. shTargetName .. " hp=" .. tostring(math.ceil(bHum.Health)) .. " -> reset + repeat")
								shPhase = "resetwait"
								shResetAt = os.clock()
								local ph3 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
								if ph3 and ph3.Health > 0 then
									ph3.Health = 0
								end
							else
								shFlip = not shFlip
								shPhase = "idle"
								shNextCastAt = os.clock() + 8
								bossLootLog("NEW DAWN SHRED: cast whiffed on " .. shTargetName .. " (no ticks) -> reposition retry in 8s")
							end
						end
					elseif shPhase == "resetwait" then
						local ph4 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
						if ph4 and ph4.Health > 0 and os.clock() - shResetAt > 2 then
							shPhase = "idle"
						elseif os.clock() - shResetAt > 25 then
							shPhase = "idle"
						end
					end
				end
			end
			if _G.ProjectSakuraBossFarm then
				_G.ProjectSakuraBossFarm._shredParkPos = nil
			end
		end)
		end
		-- Watchdog stale-repair: respawn monitors WITHOUT toggling the farm off (gen bump kills
		-- the old loops; active/targets/UI toggle all stay untouched).
		_G.ProjectSakuraBossFarm._respawnMonitors = function()
			_G.ProjectSakuraBossFarm.gen = (_G.ProjectSakuraBossFarm.gen or 0) + 1
			_G.ProjectSakuraBossFarm._shredParkPos = nil
			setRunning(false)
			isAttaching = false
			task.wait(0.35)
			_G.ProjectSakuraBossFarm.lastTick = os.clock()
			spawnMonitors()
		end
		spawnMonitors()
		return true
	end,
	hold = function(h)
		_G.ProjectSakuraBossFarm._held = h == true
	end,
	start = function(name)
		return _G.ProjectSakuraBossFarm.startMany({ name or "Choso" })
	end,
	stop = function()
		_G.ProjectSakuraBossFarm.gen = (_G.ProjectSakuraBossFarm.gen or 0) + 1
		_G.ProjectSakuraBossFarm.active = false
		_G.ProjectSakuraBossFarm.targets = nil
		_G.ProjectSakuraBossFarm.name = nil
		_G.ProjectSakuraBossFarm.waitingForBoss = false
		_G.ProjectSakuraBossFarm.lootUntil = nil
		_G.ProjectSakuraBossFarm.lootAt = nil
		_G.ProjectSakuraBossFarm._looting = false
		_G.ProjectSakuraBossFarm._summoning = false
		_G.ProjectSakuraBossFarm._held = false
		_G.ProjectSakuraBossFarm._lootDone = {}
		restoreGameUIs()
		setRunning(false)
		isAttaching = false
		refreshAttachVisuals()
		setProjectSakuraBossVisible(false)
	end,
}

_G.ProjectSakuraBossTelemetry = {
	enabled = true,
	log = {},
	bossesSeen = {},
	dropsSeen = {},
}
local bossTelemetry = _G.ProjectSakuraBossTelemetry
local function telemetryLine(text)
	if _G.ProjectSakuraLog then
		_G.ProjectSakuraLog.write("[TELEMETRY] " .. text)
	end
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
		if _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active then
			local isTarget = false
			local mn = model.Name:lower()
			for _, n in ipairs(_G.ProjectSakuraBossFarm.targets or {}) do
				local ln = n:lower()
				if mn == ln or mn:find(ln, 1, true) or ln:find(mn, 1, true) then
					isTarget = true
					break
				end
			end
			local pos
			if isTarget then
				pcall(function() pos = model:GetPivot().Position end)
			end
			if pos then
				if _G.ProjectSakuraLog then
					_G.ProjectSakuraLog.write("[BOSS FARM] " .. model.Name .. " removed -> loot phase 20s at " .. tostring(pos))
				end
				if _G.ProjectSakuraBossFarm.collectLoot then
					local existing = _G.ProjectSakuraBossFarm.lootUntil
					if not existing or os.clock() >= existing then
						_G.ProjectSakuraBossFarm.lootAt = pos
						_G.ProjectSakuraBossFarm.lootUntil = os.clock() + 20
					end
				end
			end
		end
	end
end))

-- ============================================================
-- WATCHDOG: 10s self-check / auto-correct (Priority: AFO > Boss > TokenTrade > Item)
-- ============================================================
task.spawn(function()
	task.wait(5)
	local wasAfo = false
	local wdWasEnabled = false
	local camScriptableSince = 0
	while not cleanedUp do
		local now = os.clock()
		local function wlog(msg)
			print("[WATCHDOG] " .. msg)
			if _G.ProjectSakuraLog then
				_G.ProjectSakuraLog.write("[WATCHDOG] " .. msg)
			end
		end
		local map = workspace:FindFirstChild("Map")
		local npcs = map and map:FindFirstChild("NPCs")
		local afoPresent = npcs and npcs:FindFirstChild("Kuzma") ~= nil or false
		local farm = _G.ProjectSakuraBossFarm
		local auto = _G.ProjectSakuraAutoOFA
		-- Watchdog only lives while boss farm or autofarm (item/sell/nichirin)
		-- is enabled; fully idle (2s sleep) otherwise.
		local bossEnabled = (farm and farm.active) or (_G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.bossFarmOn and _G.ProjectSakuraBossModule.bossFarmOn())
		local autoFarmEnabled = false
		do
			local pf = _G.ProjectSakuraFarm
			if pf and pf.state then
				local okS, onItem, onSell, _, _, _, _, onNichirin = pcall(pf.state)
				if okS then
					autoFarmEnabled = (onItem == true or onSell == true or onNichirin == true)
				end
			end
		end
		if not bossEnabled and not autoFarmEnabled then
			if wdWasEnabled then
				wdWasEnabled = false
				wlog("watchdog idle (boss farm + autofarm OFF)")
			end
			wasAfo = afoPresent
			task.wait(2)
			continue
		end
		if not wdWasEnabled then
			wdWasEnabled = true
			wlog("watchdog active (boss=" .. tostring(bossEnabled == true) .. " autofarm=" .. tostring(autoFarmEnabled) .. ")")
		end
		-- AutoOFA is bound to the boss list AND requires boss farm enabled:
		-- only auto-start it while boss farm is on and Roland and/or Deku
		-- (Greenboy) is selected in Boss Farm.
		local ofaBound = false
		if bossEnabled and _G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.selected then
			for _, n in ipairs(_G.ProjectSakuraBossModule.selected()) do
				local ln = tostring(n):lower()
				if ln:find("roland", 1, true) or ln:find("deku", 1, true) or ln:find("greenboy", 1, true) or ln:find("black silence", 1, true) then
					ofaBound = true
					break
				end
			end
		end

		if afoPresent and not wasAfo then
			wlog("AFO detected present")
		end
		wasAfo = afoPresent

		-- Camera guard: a pickup thread killed mid-hold can strand the camera Scriptable.
		-- Restore Custom if it stays Scriptable while nothing is looting for >20s.
		do
			local camNow = workspace.CurrentCamera
			local camBusy = (farm and farm._looting) or (auto and (auto.phase == "gamble" or auto.phase == "dialogue"))
			if camNow and camNow.CameraType == Enum.CameraType.Scriptable and not camBusy then
				if camScriptableSince == 0 then
					camScriptableSince = now
				elseif now - camScriptableSince > 20 then
					camScriptableSince = 0
					pcall(function()
						camNow.CameraType = Enum.CameraType.Custom
						camNow.CameraSubject = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
						local hrpC = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
						if hrpC then camNow.Focus = hrpC.CFrame end
					end)
					wlog("Camera stuck Scriptable - restored Custom")
				end
			else
				camScriptableSince = 0
			end
		end

		-- OVERNIGHT HOLD: no live selected boss is NOT a stop condition. The farm monitor
		-- keeps ticking in its waiting state and rescans every 2s for respawns. Only AFO
		-- priority or a manual toggle stops Boss Farm.

		if afoPresent then
			local farmNameLower = farm and farm.name and tostring(farm.name):lower() or ""
			local inDekuRolandFight = farmNameLower:find("deku") ~= nil or farmNameLower:find("greenboy") ~= nil or farmNameLower:find("roland") ~= nil or farmNameLower:find("black silence") ~= nil
			if lp.Data.Mastery.Value >= 3 then
				if farm and farm.active and not farm._held and not inDekuRolandFight then
					wlog("AFO priority: holding boss farm (target=" .. tostring(farm.name) .. ", toggle stays ON)")
					pcall(function() farm.hold(true) end)
				end
				if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem and not (_G.ProjectSakuraItemHold and _G.ProjectSakuraItemHold.held) then
					wlog("AFO priority: holding item farm (toggle stays ON)")
					pcall(function() _G.ProjectSakuraFarm.holdItem(true, "afo") end)
				end
				if auto then
					if not auto.on and ofaBound then
						wlog("AFO present: starting AutoOFA")
						pcall(function() auto.start() end)
					end
				else
					wlog("AFO present but AutoOFA module missing")
				end
			end
		end

		-- Owned-OFA detection: banked/equipped One For All = gamble job is TOP priority.
		-- Watchdog only ensures the job is running; Misc executes equip -> gamble.
		local ownedOfa = lp.Data.Stand.Value == 121
		if not ownedOfa then
			local sn2 = tostring(lp.Data.StandName.Value or "")
			if lp.Data.Stand.Value ~= 250 and lp.Data.Stand.Value ~= 1 and (sn2:match("Stage (%d+)") ~= nil or sn2:lower():find("one for all", 1, true)) then
				ownedOfa = true
			end
		end
		if not ownedOfa then
			for i = 1, 25 do
				local v = lp.Data:FindFirstChild("Slot" .. i)
				if v and v.Value == 121 then
					ownedOfa = true
					break
				end
			end
		end
		local ownedOfaJob = ownedOfa and lp.Data.Mastery.Value >= 3
		if ownedOfaJob and auto and not auto.on and ofaBound then
			wlog("OFA owned (banked/equipped) -> starting AutoOFA gamble job (top priority)")
			pcall(function() auto.start() end)
		end

		-- Priority enforcement (no AFO): Kuzma absent -> live/looting boss beats item farm;
		-- nothing to fight -> boss farm stays armed waiting AND item farm session resumes.
		if not afoPresent and farm then
			local uiOn = _G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.bossFarmOn and _G.ProjectSakuraBossModule.bossFarmOn()
			local farmArmed = uiOn or farm.active
			local sessionWanted = farmArmed or (auto and auto.on)
			if sessionWanted then
				local canResumeBoss = (not auto or not auto.on) or auto.phase == "waiting"
				if uiOn and not farm.active and canResumeBoss then
					local sel = _G.ProjectSakuraBossModule.selected and _G.ProjectSakuraBossModule.selected() or {}
					local filtered = {}
					for _, n in ipairs(sel) do
						local ln = n:lower()
						if not ln:find("deku") and not ln:find("greenboy") and not ln:find("roland") and not ln:find("black silence") then
							filtered[#filtered + 1] = n
						end
					end
					if #filtered > 0 then
						wlog("Boss UI on but farm stopped while AutoOFA waiting - resuming " .. table.concat(filtered, ","))
						farm.collectLoot = true
						pcall(function() farm.startMany(filtered) end)
					end
				end
				local names = {}
				if farm.active and farm.targets and #farm.targets > 0 then
					names = farm.targets
				elseif _G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.selected then
					names = _G.ProjectSakuraBossModule.selected()
				end
				local anyLive = false
				for _, n in ipairs(names) do
					local ln = n:lower()
					for _, m in ipairs(workspace.Living:GetChildren()) do
						local mn = m.Name:lower()
						local alias = ((ln:find("deku", 1, true) or ln:find("greenboy", 1, true)) and (mn:find("deku", 1, true) or mn:find("greenboy", 1, true))) or ((ln:find("roland", 1, true) or ln:find("black silence", 1, true)) and (mn:find("roland", 1, true) or mn:find("black silence", 1, true)))
						if mn == ln or mn:find(ln, 1, true) or ln:find(mn, 1, true) or alias then
							local h = m:FindFirstChildOfClass("Humanoid")
							if h and h.Health > 0 then
								anyLive = true
								break
							end
						end
					end
					if anyLive then
						break
					end
				end
				local looting = farm._looting or farm._summoning or farm._tokenTrading or (farm.lootUntil and os.clock() < farm.lootUntil)
				local autoBusy = auto and auto.on and (auto.phase == "dialogue" or auto.phase == "gamble" or auto.phase == "combat")
				if farm._held and not autoBusy and not ownedOfaJob then
					wlog("AFO gone: releasing boss farm hold (toggle was never turned off)")
					pcall(function() farm.hold(false) end)
				end
				if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
					local itemHeld = _G.ProjectSakuraFarm.itemHeld and _G.ProjectSakuraFarm.itemHeld()
					if (anyLive or looting or autoBusy or ownedOfaJob) and not itemHeld then
						wlog("Boss/Token priority: holding item farm (boss live/looting/token-trade/AFO cycle, toggle stays ON)")
						pcall(function() _G.ProjectSakuraFarm.holdItem(true, ownedOfaJob and "ofa-gamble" or (farm._tokenTrading and not anyLive and "token" or "boss")) end)
					elseif not anyLive and not looting and not autoBusy and not ownedOfaJob and itemHeld then
						-- Clear the item farm's internal 60s pause + per-box cooldowns on this
						-- transition so "resumed" also means actually looting again, not idling.
						pcall(function()
							if afPauseUntil ~= nil then
								afPauseUntil = 0
							end
							if afConsecFails ~= nil then
								afConsecFails = 0
							end
							if afPartCooldown ~= nil then
								local keys = {}
								for k in pairs(afPartCooldown) do
									keys[#keys + 1] = k
								end
								for _, k in ipairs(keys) do
									afPartCooldown[k] = nil
								end
							end
						end)
						wlog("Nothing to fight + no AFO: releasing item hold (pause/cooldowns cleared)")
						pcall(function() _G.ProjectSakuraFarm.holdItem(false) end)
					end
				end
			end
		end

		local autoStaleLim = (auto and (auto.phase == "gamble" or auto.phase == "combat" or auto.phase == "dialogue")) and 40 or 25
		if auto and auto.on and auto.lastTick and now - auto.lastTick > autoStaleLim then
			if auto.restart then
				wlog("AutoOFA loop stale (" .. math.floor(now - auto.lastTick) .. "s) - respawning in place (toggle untouched)")
				pcall(function() auto.restart() end)
			else
				wlog("AutoOFA loop stale (" .. math.floor(now - auto.lastTick) .. "s) - restarting")
				auto.on = false
				task.wait(0.5)
				pcall(function() auto.start() end)
			end
		end

		if farm and farm.active and farm.lastTick and now - farm.lastTick > 12 then
			if farm._respawnMonitors then
				wlog("Boss farm monitor stale - respawning monitors in place targets=" .. table.concat(farm.targets or {}, ",") .. " (toggle untouched)")
				pcall(function() farm._respawnMonitors() end)
			else
				local targetsCopy = {}
				for _, n in ipairs(farm.targets or {}) do
					targetsCopy[#targetsCopy + 1] = n
				end
				wlog("Boss farm monitor stale - restarting targets=" .. table.concat(targetsCopy, ","))
				pcall(function() farm.stop() end)
				task.wait(0.5)
				if #targetsCopy > 0 then
					pcall(function() farm.startMany(targetsCopy) end)
				end
			end
		end

		if farm and farm.active and farm.combatStandId == 311 and farm._shredTick and now - farm._shredTick > 15 and farm._respawnMonitors then
			wlog("Shred watcher stale - respawning monitors in place (toggle untouched)")
			pcall(function() farm._respawnMonitors() end)
		end

		if farm and farm.active and farm.combatStandId == 242 and farm._roninTick and now - farm._roninTick > 15 and farm._respawnMonitors then
			wlog("Ronin watcher stale - respawning monitors in place (toggle untouched)")
			pcall(function() farm._respawnMonitors() end)
		end

		if running and (not _G.ProjectSakuraSkillTick or now - _G.ProjectSakuraSkillTick > 12) then
			wlog("AutoSkill loop stale - restarting")
			setRunning(true)
			task.spawn(skillLoop)
		end

		if _G.ProjectSakuraSettings and (_G.ProjectSakuraSettings.lastSaveAt == 0 or now - _G.ProjectSakuraSettings.lastSaveAt > 120) then
			pcall(_G.ProjectSakuraSettings.saveNow)
		end

		task.wait(10)
	end
end)

_G.ProjectSakuraCleanup = function()
	if _G.ProjectSakuraSettings then
		pcall(_G.ProjectSakuraSettings.saveNow)
	end
	cleanedUp = true
	running = false
	isAttaching = false
	locatorSliding = false
	draggingDelay = false
	_G.ProjectSakuraFarm = nil
	_G.ProjectSakuraBossFarm = nil
	if _G.ProjectSakuraBossTelemetry then _G.ProjectSakuraBossTelemetry.enabled = false end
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


print("[UI] PROJECT SAKURA online · " .. #skillList:GetChildren() .. " skill nodes · " .. #livingList:GetChildren() .. " living nodes")
