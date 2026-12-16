-- PROJECT SAKURA BOSS MODULE
-- Load after ProjectSakura_Core.luau

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local lp = Players.LocalPlayer

local core = _G.ProjectSakuraCore
if not core then
	return
end

_G.ProjectSakuraBossTelemetry = _G.ProjectSakuraBossTelemetry or {
	enabled = true,
	log = {},
	bossesSeen = {},
	dropsSeen = {},
}

local bossNames = {
	"Roland", "Greenboy", "Kim", "Jotaro Kujo", "Choso", "Dio Brando", "Chariot Requiem",
}

local bossSelectedSet = {}
local bossFarmOn = false
local collectBossLoot = true
local bossConnections = {}

local function selectedBossNames()
	local names = {}
	for _, name in ipairs(bossNames) do
		if bossSelectedSet[name] then
			names[#names + 1] = name
		end
	end
	return names
end

local function hasStandless()
	local data = lp.Data
	if data then
		if data.Stand and data.Stand.Value == 1 then
			return true
		end
		for i = 1, 25 do
			local v = data:FindFirstChild("Slot" .. i)
			if v and v.Value == 1 then
				return true
			end
		end
	end
	local ch = lp.Character
	return ch ~= nil and ch:GetAttribute("CurrentUsingId") == 1
end

local window = core.window
local tabBar = core.tabBar
local content = core.content
local PALETTE = core.PALETTE
if not window or not tabBar or not content or not PALETTE then
	return
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or PALETTE.Red
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

local function brackets(parent)
	for _, spec in ipairs({
		{ UDim2.new(0,0,0,0), Vector2.zero, UDim2.fromOffset(8,2) },
		{ UDim2.new(1,0,0,0), Vector2.new(1,0), UDim2.fromOffset(8,2) },
		{ UDim2.new(0,0,1,0), Vector2.new(0,1), UDim2.fromOffset(8,2) },
		{ UDim2.new(1,0,1,0), Vector2.new(1,1), UDim2.fromOffset(8,2) },
	}) do
		local f = Instance.new("Frame")
		f.BackgroundColor3 = PALETTE.RedGlow
		f.BorderSizePixel = 0
		f.Position = spec[1]
		f.AnchorPoint = spec[2]
		f.Size = spec[3]
		f.ZIndex = parent.ZIndex + 2
		f.Parent = parent
	end
end

local bossTab = Instance.new("TextButton")
bossTab.Size = UDim2.fromOffset(168,26)
bossTab.LayoutOrder = 5
bossTab.BackgroundColor3 = PALETTE.Panel
bossTab.BorderSizePixel = 0
bossTab.Font = Enum.Font.Code
bossTab.Text = "[ BOSS FARM ]"
bossTab.TextColor3 = PALETTE.TextMuted
bossTab.TextSize = 12
bossTab.Parent = tabBar
stroke(bossTab, PALETTE.RedDim, 1, 0.35)

local bossPage = Instance.new("Frame")
bossPage.Name = "BossPage"
bossPage.Size = UDim2.fromScale(1,1)
bossPage.BackgroundTransparency = 1
bossPage.Visible = false
bossPage.Parent = content

local left = Instance.new("Frame")
left.Size = UDim2.new(0.5,-12,1,-16)
left.Position = UDim2.fromOffset(8,8)
left.BackgroundColor3 = PALETTE.Panel
left.BorderSizePixel = 0
left.Parent = bossPage
stroke(left, PALETTE.RedDim,1.2,0.2)
brackets(left)

local leftHeader = Instance.new("TextLabel")
leftHeader.Size = UDim2.new(1,-16,0,24)
leftHeader.Position = UDim2.fromOffset(8,4)
leftHeader.BackgroundTransparency = 1
leftHeader.Font = Enum.Font.Code
leftHeader.Text = "BOSS FARM // TARGET MATRIX"
leftHeader.TextColor3 = PALETTE.RedGlow
leftHeader.TextSize = 12
leftHeader.TextXAlignment = Enum.TextXAlignment.Left
leftHeader.Parent = left

local bossList = Instance.new("ScrollingFrame")
bossList.Size = UDim2.new(1,-16,0,166)
bossList.Position = UDim2.fromOffset(8,34)
bossList.BackgroundColor3 = PALETTE.BgDark
bossList.BorderSizePixel = 0
bossList.ScrollBarThickness = 4
bossList.ScrollBarImageColor3 = PALETTE.Red
bossList.CanvasSize = UDim2.new()
bossList.AutomaticCanvasSize = Enum.AutomaticSize.Y
bossList.Parent = left
stroke(bossList, PALETTE.RedDim,1,0.4)
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = bossList

local right = Instance.new("Frame")
right.Size = UDim2.new(0.5,-12,1,-16)
right.Position = UDim2.new(0.5,4,0,8)
right.BackgroundColor3 = PALETTE.Panel
right.BorderSizePixel = 0
right.Parent = bossPage
stroke(right, PALETTE.RedDim,1.2,0.2)
brackets(right)

local rightHeader = Instance.new("TextLabel")
rightHeader.Size = UDim2.new(1,-16,0,24)
rightHeader.Position = UDim2.fromOffset(8,4)
rightHeader.BackgroundTransparency = 1
rightHeader.Font = Enum.Font.Code
rightHeader.Text = "BOSS FARM // EXECUTION"
rightHeader.TextColor3 = PALETTE.RedGlow
rightHeader.TextSize = 12
rightHeader.TextXAlignment = Enum.TextXAlignment.Left
rightHeader.Parent = right

local function button(parent,text,pos,size)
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
	stroke(b, PALETTE.RedDim,1,0.3)
	return b
end

local startBtn = button(right,"[ BOSS FARM : OFF ]",UDim2.fromOffset(8,34),UDim2.new(1,-16,0,28))
local lootBtn = button(right,"[ COLLECT DROPS : ON ]",UDim2.fromOffset(8,66),UDim2.new(1,-16,0,24))

local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(1,-16,0,18)
targetLabel.Position = UDim2.fromOffset(8,96)
targetLabel.BackgroundTransparency = 1
targetLabel.Font = Enum.Font.Code
targetLabel.Text = "TARGET: NONE"
targetLabel.TextColor3 = PALETTE.RedGlow
targetLabel.TextSize = 11
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.Parent = right

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1,-16,0,18)
statusLabel.Position = UDim2.fromOffset(8,116)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.Code
statusLabel.Text = "STATUS: IDLE"
statusLabel.TextColor3 = PALETTE.TextMuted
statusLabel.TextSize = 10
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = right

-- Marquee scrolling for overflowing TARGETS/STATUS lines: labels sit in
-- clipping containers; long text scrolls left in a loop, never over the UI.
local textService = game:GetService("TextService")
local marquees = {}
local function makeMarquee(label)
	local cont = Instance.new("Frame")
	cont.Name = label.Name .. "Clip"
	cont.Size = label.Size
	cont.Position = label.Position
	cont.BackgroundTransparency = 1
	cont.Parent = label.Parent
	local prefix = Instance.new("TextLabel")
	prefix.Name = "Prefix"
	prefix.BackgroundTransparency = 1
	prefix.Font = label.Font
	prefix.TextSize = label.TextSize
	prefix.TextColor3 = label.TextColor3
	prefix.TextXAlignment = Enum.TextXAlignment.Left
	prefix.Size = UDim2.fromOffset(0, label.Size.Y.Offset)
	prefix.Parent = cont
	local clip = Instance.new("Frame")
	clip.Name = "ScrollClip"
	clip.BackgroundTransparency = 1
	clip.ClipsDescendants = true
	clip.Position = UDim2.fromOffset(0, 0)
	clip.Size = UDim2.new(1, 0, 1, 0)
	clip.Parent = cont
	label.Parent = clip
	label.Position = UDim2.fromOffset(0, 0)
	label.Size = UDim2.fromOffset(6000, label.Size.Y.Offset)
	label.TextXAlignment = Enum.TextXAlignment.Left
	local mq = { label = label, cont = cont, prefix = prefix, clip = clip, off = 0, w = 0, last = nil, rest = "" }
	marquees[#marquees + 1] = mq
	return mq
end
makeMarquee(targetLabel)
makeMarquee(statusLabel)
task.spawn(function()
	local lastTick = os.clock()
	while #marquees > 0 and marquees[1].label.Parent ~= nil do
		local now = os.clock()
		local dt = now - lastTick
		lastTick = now
		for _, mq in ipairs(marquees) do
			local lbl = mq.label
			-- Split "TARGETS: <names>" / "STATUS: <rest>": prefix stays fixed,
			-- only the remainder (names) scrolls inside its clip.
			local cur = lbl.Text
			if cur ~= mq.last and cur ~= mq.rest then
				mq.last = cur
				mq.off = 0
				local idx = cur:find(": ", 1, true)
				local pre, rest
				if idx then
					pre = cur:sub(1, idx + 1)
					rest = cur:sub(idx + 2)
				else
					pre = ""
					rest = cur
				end
				mq.rest = rest
				mq.prefix.Text = pre
				mq.prefix.Font = lbl.Font
				mq.prefix.TextSize = lbl.TextSize
				local okP, szP = pcall(function()
					return textService:GetTextSize(pre, lbl.TextSize, lbl.Font, Vector2.new(10000, 100))
				end)
				local pw = (okP and szP) and szP.X or 0
				mq.prefix.Size = UDim2.fromOffset(pw, lbl.Size.Y.Offset)
				mq.clip.Position = UDim2.fromOffset(pw, 0)
				mq.clip.Size = UDim2.new(1, -pw, 1, 0)
				lbl.Text = rest
				local okR, szR = pcall(function()
					return textService:GetTextSize(rest, lbl.TextSize, lbl.Font, Vector2.new(10000, 100))
				end)
				mq.w = (okR and szR) and szR.X or 0
			end
			mq.prefix.TextColor3 = lbl.TextColor3
			local cw = mq.clip.AbsoluteSize.X
			if mq.w > cw and cw > 0 then
				mq.off -= dt * 45
				if mq.off < -mq.w then
					mq.off = cw
				end
			else
				mq.off = 0
			end
			lbl.Position = UDim2.fromOffset(mq.off, 0)
		end
		task.wait()
	end
end)

local bossLog = Instance.new("ScrollingFrame")
bossLog.Size = UDim2.new(1,-16,1,-150)
bossLog.Position = UDim2.fromOffset(8,142)
bossLog.BackgroundColor3 = PALETTE.BgDark
bossLog.BorderSizePixel = 0
bossLog.ScrollBarThickness = 3
bossLog.ScrollBarImageColor3 = PALETTE.Red
bossLog.CanvasSize = UDim2.new()
bossLog.AutomaticCanvasSize = Enum.AutomaticSize.Y
bossLog.Parent = right
stroke(bossLog, PALETTE.RedDim,1,0.4)
local logLayout = Instance.new("UIListLayout")
logLayout.Padding = UDim.new(0,2)
logLayout.SortOrder = Enum.SortOrder.LayoutOrder
logLayout.Parent = bossLog
local logOrder = 0

local function logLine(text)
	if _G.ProjectSakuraLog then
		_G.ProjectSakuraLog.write("[BOSS PAGE] " .. text)
	end
	logOrder += 1
	local line = Instance.new("TextLabel")
	line.Size = UDim2.new(1,0,0,15)
	line.BackgroundTransparency = 1
	line.Font = Enum.Font.Code
	line.Text = string.format("%s  %s",os.date("%H:%M:%S"),text)
	line.TextColor3 = PALETTE.TextMuted
	line.TextSize = 10
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.LayoutOrder = logOrder
	line.Parent = bossLog
	bossLog.CanvasPosition = Vector2.new(0,math.huge)
end

local bankHeader = Instance.new("TextLabel")
bankHeader.Size = UDim2.new(1,-16,0,20)
bankHeader.Position = UDim2.fromOffset(8,206)
bankHeader.BackgroundTransparency = 1
bankHeader.Font = Enum.Font.Code
bankHeader.Text = "STAND BANK // PREFERRED SPEC"
bankHeader.TextColor3 = PALETTE.RedGlow
bankHeader.TextSize = 11
bankHeader.TextXAlignment = Enum.TextXAlignment.Left
bankHeader.Parent = left

local assignBtn = button(left, "[ ASSIGN: COMBAT ]", UDim2.fromOffset(8,228), UDim2.new(1,-16,0,24))

local bankList = Instance.new("ScrollingFrame")
bankList.Size = UDim2.new(1,-16,1,-264)
bankList.Position = UDim2.fromOffset(8,256)
bankList.BackgroundColor3 = PALETTE.BgDark
bankList.BorderSizePixel = 0
bankList.ScrollBarThickness = 4
bankList.ScrollBarImageColor3 = PALETTE.Red
bankList.CanvasSize = UDim2.new()
bankList.AutomaticCanvasSize = Enum.AutomaticSize.Y
bankList.Parent = left
stroke(bankList, PALETTE.RedDim, 1, 0.4)
local bankLayout = Instance.new("UIListLayout")
bankLayout.Padding = UDim.new(0,3)
bankLayout.SortOrder = Enum.SortOrder.LayoutOrder
bankLayout.Parent = bankList
local bankPad = Instance.new("UIPadding")
bankPad.PaddingTop = UDim.new(0,4)
bankPad.PaddingBottom = UDim.new(0,4)
bankPad.PaddingLeft = UDim.new(0,4)
bankPad.PaddingRight = UDim.new(0,4)
bankPad.Parent = bankList

local assignMode = "combat"
local combatSlot = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.combatSlot or nil
local combatStandId = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.combatStandId or nil
local standlessSlot = (_G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.standlessSlot) or nil
if not standlessSlot then
	for i = 1, 25 do
		local v = lp.Data:FindFirstChild("Slot" .. i)
		if v and v.Value == 1 then
			standlessSlot = i
			break
		end
	end
end
standlessSlot = standlessSlot or 10
if not combatStandId then
	combatStandId = 250
end
combatSlot = nil
for i = 1, 25 do
	local v = lp.Data:FindFirstChild("Slot" .. i)
	if v and v.Value == combatStandId then
		combatSlot = i
		break
	end
end
combatSlot = combatSlot or 1
if _G.ProjectSakuraBossFarm then
	_G.ProjectSakuraBossFarm.combatSlot = combatSlot
	_G.ProjectSakuraBossFarm.combatStandId = combatStandId
	_G.ProjectSakuraBossFarm.standlessSlot = standlessSlot
end

local bankButtons = {}
local equippedBtn = nil
local function refreshBankColors()
	if equippedBtn then
		if combatStandId and lp.Data.Stand.Value == combatStandId then
			equippedBtn.BackgroundColor3 = PALETTE.Red
			equippedBtn.TextColor3 = PALETTE.BgDark
		elseif lp.Data.Stand.Value == 1 then
			equippedBtn.BackgroundColor3 = PALETTE.Green
			equippedBtn.TextColor3 = PALETTE.BgDark
		else
			equippedBtn.BackgroundColor3 = PALETTE.Panel
			equippedBtn.TextColor3 = PALETTE.Text
		end
	end
	for i, b in ipairs(bankButtons) do
		local v = lp.Data:FindFirstChild("Slot" .. i)
		if v and combatStandId and v.Value == combatStandId then
			b.BackgroundColor3 = PALETTE.Red
			b.TextColor3 = PALETTE.BgDark
		elseif v and v.Value == 1 then
			b.BackgroundColor3 = PALETTE.Green
			b.TextColor3 = PALETTE.BgDark
		else
			b.BackgroundColor3 = PALETTE.Panel
			b.TextColor3 = PALETTE.Text
		end
	end
end

local function rebuildBank()
	for _, b in ipairs(bankButtons) do
		pcall(function() b:Destroy() end)
	end
	bankButtons = {}
	if equippedBtn then
		pcall(function() equippedBtn:Destroy() end)
		equippedBtn = nil
	end
	equippedBtn = button(bankList, "[EQUIPPED] " .. tostring(lp.Data.StandName.Value) .. " (ID " .. tostring(lp.Data.Stand.Value) .. ")", UDim2.new(), UDim2.new(1, 0, 0, 26))
	equippedBtn.LayoutOrder = 0
	equippedBtn.Activated:Connect(function()
		if assignMode == "combat" then
			combatStandId = lp.Data.Stand.Value
			for i = 1, 25 do
				local v = lp.Data:FindFirstChild("Slot" .. i)
				if v and v.Value == combatStandId then
					combatSlot = i
					break
				end
			end
			if _G.ProjectSakuraBossFarm then
				_G.ProjectSakuraBossFarm.combatStandId = combatStandId
				_G.ProjectSakuraBossFarm.combatSlot = combatSlot
			end
			logLine("COMBAT SPEC: EQUIPPED " .. tostring(lp.Data.StandName.Value))
		else
			if lp.Data.Stand.Value == 1 then
				logLine("STANDLESS EQUIPPED (no slot needed)")
			else
				logLine("EQUIPPED STAND IS NOT STANDLESS")
			end
		end
		refreshBankColors()
	end)
	local storageGui = lp.PlayerGui:FindFirstChild("StandStorage")
	for i = 1, 25 do
		local slotGui = storageGui and storageGui:FindFirstChild("Slot" .. i, true)
		local txt = slotGui and slotGui:FindFirstChild("Text", true)
		local idVal = lp.Data:FindFirstChild("Slot" .. i)
		local label = (txt and txt.Text ~= "") and txt.Text or ("ID " .. tostring(idVal and idVal.Value))
		local b = button(bankList, "[Slot" .. i .. "] " .. label, UDim2.new(), UDim2.new(1, 0, 0, 26))
		b.LayoutOrder = i
		local slotIndex = i
		local slotLabel = label
		b.Activated:Connect(function()
			if assignMode == "combat" then
				combatSlot = slotIndex
				local picked = lp.Data:FindFirstChild("Slot" .. slotIndex)
				if picked then combatStandId = picked.Value end
				if _G.ProjectSakuraBossFarm then _G.ProjectSakuraBossFarm.combatSlot = combatSlot _G.ProjectSakuraBossFarm.combatStandId = combatStandId end
				logLine("COMBAT SPEC: Slot" .. slotIndex .. " " .. slotLabel)
			else
				local v = lp.Data:FindFirstChild("Slot" .. slotIndex)
				if v and v.Value == 1 then
					standlessSlot = slotIndex
					if _G.ProjectSakuraBossFarm then _G.ProjectSakuraBossFarm.standlessSlot = standlessSlot end
					logLine("STANDLESS SLOT: Slot" .. slotIndex)
				else
					logLine("SLOT" .. slotIndex .. " IS NOT STANDLESS")
				end
			end
			refreshBankColors()
		end)
		bankButtons[i] = b
	end
	refreshBankColors()
end

assignBtn.Activated:Connect(function()
	assignMode = assignMode == "combat" and "standless" or "combat"
	assignBtn.Text = assignMode == "combat" and "[ ASSIGN: COMBAT ]" or "[ ASSIGN: STANDLESS ]"
	logLine("ASSIGN MODE: " .. assignMode:upper())
end)
rebuildBank()

local function lackingStandless()
	statusLabel.Text = "STATUS: YOU'RE LACKING STANDLESS TOO"
	statusLabel.TextColor3 = PALETTE.RedGlow
	logLine("YOU'RE LACKING STANDLESS TOO")
end

local bossTip = Instance.new("Frame")
bossTip.Name = "BossHoverTip"
bossTip.Size = UDim2.fromOffset(340, 24)
bossTip.BackgroundColor3 = PALETTE.BgDark
bossTip.BorderSizePixel = 0
bossTip.Visible = false
bossTip.ZIndex = 400
bossTip.Parent = window.Parent
stroke(bossTip, PALETTE.RedGlow, 1, 0.1)

local bossTipText = Instance.new("TextLabel")
bossTipText.Size = UDim2.new(1, -12, 1, 0)
bossTipText.Position = UDim2.fromOffset(6, 0)
bossTipText.BackgroundTransparency = 1
bossTipText.Font = Enum.Font.Code
bossTipText.Text = ""
bossTipText.TextColor3 = PALETTE.Text
bossTipText.TextSize = 11
bossTipText.TextXAlignment = Enum.TextXAlignment.Center
bossTipText.ZIndex = 401
bossTipText.Parent = bossTip

local bossTips = {
	["Dio Brando"] = "Only when you got jotaro's hat in inventory",
	["Greenboy"] = "enables auto gamble OFA (standless slot needed)",
	["Roland"] = "enables auto gamble OFA (standless slot needed)",
}

for i,name in ipairs(bossNames) do
	local b = button(bossList,"[ "..name:upper().." ]",UDim2.new(),UDim2.new(1,0,0,28))
	b.LayoutOrder = i
	local tipText = bossTips[name]
	if tipText then
		b.MouseEnter:Connect(function()
			bossTipText.Text = tipText
			bossTip.Position = UDim2.fromOffset(b.AbsolutePosition.X, b.AbsolutePosition.Y + b.AbsoluteSize.Y + 6)
			bossTip.Visible = true
		end)
		b.MouseLeave:Connect(function()
			bossTip.Visible = false
		end)
	end
	b.Activated:Connect(function()
		if not bossSelectedSet[name] and (name == "Greenboy" or name == "Roland") and not hasStandless() then
			lackingStandless()
			return
		end
		if bossSelectedSet[name] then
			bossSelectedSet[name] = nil
		else
			bossSelectedSet[name] = true
		end
		local names = selectedBossNames()
		targetLabel.Text = #names > 0 and ("TARGETS: "..table.concat(names, ", ")) or "TARGET: NONE"
		logLine((bossSelectedSet[name] and "SELECTED: " or "DESELECTED: ")..name)
		for _,child in ipairs(bossList:GetChildren()) do
			if child:IsA("TextButton") then
				local active = false
				for _,sel in ipairs(names) do
					if child.Text:find(sel:upper(),1,true) then
						active = true
						break
					end
				end
				child.BackgroundColor3 = active and PALETTE.Red or PALETTE.Panel
				child.TextColor3 = active and PALETTE.BgDark or PALETTE.Text
			end
		end
	end)
end

lootBtn.Activated:Connect(function()
	collectBossLoot = not collectBossLoot
	lootBtn.Text = collectBossLoot and "[ COLLECT DROPS : ON ]" or "[ COLLECT DROPS : OFF ]"
	lootBtn.BackgroundColor3 = collectBossLoot and PALETTE.Red or PALETTE.PanelAlt
	lootBtn.TextColor3 = collectBossLoot and PALETTE.BgDark or PALETTE.Text
	logLine("COLLECT DROPS "..(collectBossLoot and "ON" or "OFF"))
end)

local function pollAutoStatus()
	task.spawn(function()
		while _G.ProjectSakuraAutoOFA and _G.ProjectSakuraAutoOFA.on do
			if _G.ProjectSakuraAutoOFA.statusText then
				statusLabel.Text = _G.ProjectSakuraAutoOFA.statusText
			end
			task.wait(0.5)
		end
	end)
end

task.spawn(function()
	local lastKey = ""
	while true do
		task.wait(1)
		if _G.ProjectSakuraBossFarm then
			local act = _G.ProjectSakuraBossFarm.active == true
			local waiting = act and _G.ProjectSakuraBossFarm.waitingForBoss == true
			local held = act and _G.ProjectSakuraBossFarm._held == true
			local key = tostring(act) .. "|" .. tostring(waiting) .. "|" .. tostring(held) .. "|" .. tostring(_G.ProjectSakuraBossFarm.name)
			if key ~= lastKey then
				lastKey = key
				bossFarmOn = act
				startBtn.Text = act and "[ BOSS FARM : ACTIVE ]" or "[ BOSS FARM : OFF ]"
				startBtn.BackgroundColor3 = act and PALETTE.Red or PALETTE.PanelAlt
				startBtn.TextColor3 = act and PALETTE.BgDark or PALETTE.RedGlow
				if act then
					if held then
						statusLabel.Text = "STATUS: HELD - AFO PRIORITY (ARMED)"
					elseif waiting then
						statusLabel.Text = "STATUS: WAITING FOR " .. table.concat(_G.ProjectSakuraBossFarm.targets or {}, ", ") .. " SPAWN"
					else
						statusLabel.Text = "STATUS: FARMING " .. tostring(_G.ProjectSakuraBossFarm.name or table.concat(_G.ProjectSakuraBossFarm.targets or {}, ", "))
					end
				else
					statusLabel.Text = "STATUS: IDLE"
				end
				statusLabel.TextColor3 = act and PALETTE.Green or PALETTE.TextMuted
			end
		end
	end
end)

_G.ProjectSakuraBossFarm = _G.ProjectSakuraBossFarm or { active=false,name=nil }
startBtn.Activated:Connect(function()
	local names = selectedBossNames()
	if #names == 0 then
		statusLabel.Text = "STATUS: SELECT A TARGET"
		statusLabel.TextColor3 = PALETTE.RedGlow
		return
	end
	local hasAutoTarget = false
	for _, n in ipairs(names) do
		if n == "Greenboy" or n == "Roland" then
			hasAutoTarget = true
			break
		end
	end
	if not bossFarmOn and hasAutoTarget and not hasStandless() then
		lackingStandless()
		return
	end
	bossFarmOn = not bossFarmOn
	startBtn.Text = bossFarmOn and "[ BOSS FARM : ACTIVE ]" or "[ BOSS FARM : OFF ]"
	startBtn.BackgroundColor3 = bossFarmOn and PALETTE.Red or PALETTE.PanelAlt
	startBtn.TextColor3 = bossFarmOn and PALETTE.BgDark or PALETTE.Text
	statusLabel.Text = bossFarmOn and ("STATUS: FARMING "..table.concat(names, ", ")) or "STATUS: IDLE"
	logLine(bossFarmOn and ("FARM ACTIVE: "..table.concat(names, ", ")) or "FARM STOPPED")
	if bossFarmOn then
		local started = false
		pcall(function()
			_G.ProjectSakuraBossFarm.collectLoot = collectBossLoot
			if _G.ProjectSakuraBossFarm.startMany then
				started = _G.ProjectSakuraBossFarm.startMany(names)
			else
				started = _G.ProjectSakuraBossFarm.start(names[1])
			end
		end)
		if hasAutoTarget and _G.ProjectSakuraAutoOFA and not _G.ProjectSakuraAutoOFA.on then
			pcall(function() _G.ProjectSakuraAutoOFA.start() end)
			if _G.ProjectSakuraAutoOFA.on then
				pollAutoStatus()
			end
		end
		if hasAutoTarget and _G.ProjectSakuraAutoOFA and _G.ProjectSakuraAutoOFA.on then
			started = true
		end
		if not started then
			-- No selected boss live right now (or farm already running): stay ARMED.
			-- Overnight hold - the farm waits for spawns and engages automatically.
			bossFarmOn = true
			startBtn.Text = "[ BOSS FARM : ACTIVE ]"
			startBtn.BackgroundColor3 = PALETTE.Red
			startBtn.TextColor3 = PALETTE.BgDark
			statusLabel.Text = "STATUS: WAITING FOR " .. table.concat(names, ", ") .. " SPAWN"
			statusLabel.TextColor3 = PALETTE.Green
			logLine("FARM ARMED - WAITING FOR SPAWN: " .. table.concat(names, ", "))
		end
	else
		pcall(function() _G.ProjectSakuraBossFarm.stop() end)
		if _G.ProjectSakuraAutoOFA and _G.ProjectSakuraAutoOFA.on then
			pcall(function() _G.ProjectSakuraAutoOFA.stop() end)
		end
	end
end)

bossTab.Activated:Connect(function()
	rebuildBank()
	bossPage.Visible = true
	for _,d in ipairs(content:GetChildren()) do
		if d:IsA("Frame") and d ~= bossPage then d.Visible = false end
	end
	for _,b in ipairs(tabBar:GetChildren()) do
		if b:IsA("TextButton") then
			b.BackgroundColor3 = b == bossTab and PALETTE.Red or PALETTE.Panel
			b.TextColor3 = b == bossTab and PALETTE.BgDark or PALETTE.TextMuted
		end
	end
end)

-- restore Core tab visibility when another tab is clicked
for _,b in ipairs(tabBar:GetChildren()) do
	if b:IsA("TextButton") and b ~= bossTab then
		b.Activated:Connect(function()
			bossPage.Visible = false
		end)
	end
end

if _G.ProjectSakuraSettings then
	_G.ProjectSakuraSettings.register("boss", function()
		return {
			combatSlot = combatSlot,
			combatStandId = combatStandId,
			standlessSlot = standlessSlot,
			bossSelected = selectedBossNames(),
			collectLoot = collectBossLoot,
			autoOFA = (_G.ProjectSakuraAutoOFA and _G.ProjectSakuraAutoOFA.on == true) or false,
		}
	end, function(slice)
		if type(slice) ~= "table" then
			return
		end
		if tonumber(slice.combatSlot) then
			combatSlot = math.floor(tonumber(slice.combatSlot))
			if _G.ProjectSakuraBossFarm then _G.ProjectSakuraBossFarm.combatSlot = combatSlot end
		end
		if tonumber(slice.combatStandId) then
			combatStandId = math.floor(tonumber(slice.combatStandId))
			if _G.ProjectSakuraBossFarm then _G.ProjectSakuraBossFarm.combatStandId = combatStandId end
			for i = 1, 25 do
				local v = lp.Data:FindFirstChild("Slot" .. i)
				if v and v.Value == combatStandId then
					combatSlot = i
					break
				end
			end
		end
		if tonumber(slice.standlessSlot) then
			standlessSlot = math.floor(tonumber(slice.standlessSlot))
			if _G.ProjectSakuraBossFarm then _G.ProjectSakuraBossFarm.standlessSlot = standlessSlot end
		end
		refreshBankColors()
		if type(slice.bossSelected) == "table" then
			for k in pairs(bossSelectedSet) do
				bossSelectedSet[k] = nil
			end
			for _, n in ipairs(slice.bossSelected) do
				if n == "Deku" then
					n = "Greenboy"
				end
				for _, known in ipairs(bossNames) do
					if known == n then
						bossSelectedSet[n] = true
					end
				end
			end
			local names = selectedBossNames()
			targetLabel.Text = #names > 0 and ("TARGETS: " .. table.concat(names, ", ")) or "TARGET: NONE"
			for _, child in ipairs(bossList:GetChildren()) do
				if child:IsA("TextButton") then
					local active = false
					for _, sel in ipairs(names) do
						if child.Text:find(sel:upper(), 1, true) then
							active = true
							break
						end
					end
					child.BackgroundColor3 = active and PALETTE.Red or PALETTE.Panel
					child.TextColor3 = active and PALETTE.BgDark or PALETTE.Text
				end
			end
		end
		if slice.collectLoot ~= nil then
			collectBossLoot = slice.collectLoot == true
			lootBtn.Text = collectBossLoot and "[ COLLECT DROPS : ON ]" or "[ COLLECT DROPS : OFF ]"
			lootBtn.BackgroundColor3 = collectBossLoot and PALETTE.Red or PALETTE.PanelAlt
			lootBtn.TextColor3 = collectBossLoot and PALETTE.BgDark or PALETTE.Text
		end
	end)
end

_G.ProjectSakuraBossModule = {
	selected = function() return selectedBossNames() end,
	selectedSet = bossSelectedSet,
	bossFarmOn = function() return bossFarmOn end,
	combatSlot = function() return combatSlot end,
	combatStandId = function() return combatStandId end,
	setCombatStandId = function(id)
		combatStandId = id
		combatSlot = nil
		for i = 1, 25 do
			local v = lp.Data:FindFirstChild("Slot" .. i)
			if v and v.Value == id then
				combatSlot = i
				break
			end
		end
		if _G.ProjectSakuraBossFarm then
			_G.ProjectSakuraBossFarm.combatStandId = combatStandId
			_G.ProjectSakuraBossFarm.combatSlot = combatSlot
		end
		if refreshBankColors then refreshBankColors() end
	end,
	standlessSlot = function() return standlessSlot end,
	rebuildBank = rebuildBank,
	collectLoot = function(v) collectBossLoot = v == true lootBtn.Text = collectBossLoot and "[ COLLECT DROPS : ON ]" or "[ COLLECT DROPS : OFF ]" end,
	log = logLine,
	page = bossPage,
	tab = bossTab,
}

return _G.ProjectSakuraBossModule
