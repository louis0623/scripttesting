-- PROJECT SAKURA MISC MODULE
-- Load after ProjectSakura_Core.luau

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
local core = _G.ProjectSakuraCore
if not core then return end

local window = core.window
local tabBar = core.tabBar
local content = core.content
local PALETTE = core.PALETTE
local gui = window.Parent
_G.ProjectSakuraGenTab = _G.ProjectSakuraGenTab or { misc = 0, auto = 0 }
_G.ProjectSakuraGenTab.misc += 1
_G.ProjectSakuraMiscGen = _G.ProjectSakuraGenTab.misc
local miscGen = _G.ProjectSakuraGenTab.misc

local function stroke(parent,color,thickness,transparency)
	local s=Instance.new("UIStroke")
	s.Color=color or PALETTE.Red
	s.Thickness=thickness or 1
	s.Transparency=transparency or 0.25
	s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	s.Parent=parent
end

local function brackets(parent)
	for _,spec in ipairs({
		{UDim2.new(0,0,0,0),Vector2.zero,UDim2.fromOffset(8,2)},
		{UDim2.new(1,0,0,0),Vector2.new(1,0),UDim2.fromOffset(8,2)},
		{UDim2.new(0,0,1,0),Vector2.new(0,1),UDim2.fromOffset(8,2)},
		{UDim2.new(1,0,1,0),Vector2.new(1,1),UDim2.fromOffset(8,2)},
	}) do
		local f=Instance.new("Frame")
		f.BackgroundColor3=PALETTE.RedGlow
		f.BorderSizePixel=0
		f.Position=spec[1]
		f.AnchorPoint=spec[2]
		f.Size=spec[3]
		f.ZIndex=parent.ZIndex+2
		f.Parent=parent
	end
end

for _, ch in ipairs(tabBar:GetChildren()) do
	if ch:IsA("TextButton") and ch.Text == "[ MISC ]" then ch:Destroy() end
end
for _, ch in ipairs(content:GetChildren()) do
	if ch.Name == "MiscPage" then ch:Destroy() end
end

local tab=Instance.new("TextButton")
tab.Size=UDim2.fromOffset(168,26)
tab.LayoutOrder=6
tab.BackgroundColor3=PALETTE.Panel
tab.BorderSizePixel=0
tab.Font=Enum.Font.Code
tab.Text="[ MISC ]"
tab.TextColor3=PALETTE.TextMuted
tab.TextSize=12
tab.Parent=tabBar
stroke(tab,PALETTE.RedDim,1,0.35)

local page=Instance.new("Frame")
page.Name="MiscPage"
page.Size=UDim2.fromScale(1,1)
page.BackgroundTransparency=1
page.Visible=false
page.Parent=content

local panel=Instance.new("Frame")
panel.Size=UDim2.new(1,-16,1,-16)
panel.Position=UDim2.fromOffset(8,8)
panel.BackgroundColor3=PALETTE.Panel
panel.BorderSizePixel=0
panel.Parent=page
stroke(panel,PALETTE.RedDim,1.2,0.2)
brackets(panel)

local header=Instance.new("TextLabel")
header.Size=UDim2.new(1,-16,0,24)
header.Position=UDim2.fromOffset(8,4)
header.BackgroundTransparency=1
header.Font=Enum.Font.Code
header.Text="MISC // SPECIAL NPC"
header.TextColor3=PALETTE.RedGlow
header.TextSize=12
header.TextXAlignment=Enum.TextXAlignment.Left
header.Parent=panel

local status=Instance.new("TextLabel")
status.Size=UDim2.new(1,-16,0,30)
status.Position=UDim2.fromOffset(8,34)
status.BackgroundColor3=PALETTE.BgDark
status.BorderSizePixel=0
status.Font=Enum.Font.Code
status.Text="ALL FOR ONE // CHECKING..."
status.TextColor3=PALETTE.TextMuted
status.TextSize=12
status.TextXAlignment=Enum.TextXAlignment.Left
status.Parent=panel
stroke(status,PALETTE.RedDim,1,0.3)
local statusPad=Instance.new("UIPadding")
statusPad.PaddingLeft=UDim.new(0,8)
statusPad.Parent=status

local tpBtn=Instance.new("TextButton")
tpBtn.Size=UDim2.new(1,-16,0,36)
tpBtn.Position=UDim2.fromOffset(8,72)
tpBtn.BackgroundColor3=PALETTE.PanelAlt
tpBtn.BorderSizePixel=0
tpBtn.Font=Enum.Font.Code
tpBtn.Text="[ TP TO KUZMA / ALL FOR ONE ]"
tpBtn.TextColor3=PALETTE.Text
tpBtn.TextSize=12
tpBtn.AutoButtonColor=false
tpBtn.Parent=panel
stroke(tpBtn,PALETTE.Red,1,0.3)

local resetBtn=Instance.new("TextButton")
resetBtn.Size=UDim2.new(1,-16,0,36)
resetBtn.Position=UDim2.fromOffset(8,116)
resetBtn.BackgroundColor3=PALETTE.PanelAlt
resetBtn.BorderSizePixel=0
resetBtn.Font=Enum.Font.Code
resetBtn.Text="[ RESET CHARACTER ]"
resetBtn.TextColor3=PALETTE.RedGlow
resetBtn.TextSize=12
resetBtn.AutoButtonColor=false
resetBtn.Parent=panel
stroke(resetBtn,PALETTE.Red,1,0.3)

resetBtn.Activated:Connect(function()
	local ch = lp.Character
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if h then
		h.Health = 0
	end
	task.wait(0.8)
	local ch2 = lp.Character
	local h2 = ch2 and ch2:FindFirstChildOfClass("Humanoid")
	if h2 and h2.Health > 0 then
		pcall(function() ch2:BreakJoints() end)
	end
end)

local webhookHeader=Instance.new("TextLabel")
webhookHeader.Size=UDim2.new(1,-16,0,20)
webhookHeader.Position=UDim2.fromOffset(8,160)
webhookHeader.BackgroundTransparency=1
webhookHeader.Font=Enum.Font.Code
webhookHeader.Text="DISCORD WEBHOOK"
webhookHeader.TextColor3=PALETTE.RedGlow
webhookHeader.TextSize=11
webhookHeader.TextXAlignment=Enum.TextXAlignment.Left
webhookHeader.Parent=panel

local webhookUrlBox=Instance.new("TextBox")
webhookUrlBox.Size=UDim2.new(1,-16,0,52)
webhookUrlBox.Position=UDim2.fromOffset(8,182)
webhookUrlBox.BackgroundColor3=PALETTE.BgDark
webhookUrlBox.BorderSizePixel=0
webhookUrlBox.Font=Enum.Font.Code
webhookUrlBox.Text=""
webhookUrlBox.PlaceholderText="WEBHOOK URL"
webhookUrlBox.TextColor3=PALETTE.Text
webhookUrlBox.PlaceholderColor3=PALETTE.TextMuted
webhookUrlBox.TextSize=10
webhookUrlBox.TextXAlignment=Enum.TextXAlignment.Left
webhookUrlBox.ClearTextOnFocus=false
webhookUrlBox.MultiLine=true
webhookUrlBox.Parent=panel
stroke(webhookUrlBox,PALETTE.RedDim,1,0.3)
local webhookUrlPad=Instance.new("UIPadding")
webhookUrlPad.PaddingLeft=UDim.new(0,8)
webhookUrlPad.Parent=webhookUrlBox

local webhookIdBox=Instance.new("TextBox")
webhookIdBox.Size=UDim2.new(1,-16,0,24)
webhookIdBox.Position=UDim2.fromOffset(8,238)
webhookIdBox.BackgroundColor3=PALETTE.BgDark
webhookIdBox.BorderSizePixel=0
webhookIdBox.Font=Enum.Font.Code
webhookIdBox.Text=""
webhookIdBox.PlaceholderText="DISCORD USER ID (OPTIONAL, FOR PING)"
webhookIdBox.TextColor3=PALETTE.Text
webhookIdBox.PlaceholderColor3=PALETTE.TextMuted
webhookIdBox.TextSize=10
webhookIdBox.TextXAlignment=Enum.TextXAlignment.Center
webhookIdBox.ClearTextOnFocus=false
webhookIdBox.Parent=panel
stroke(webhookIdBox,PALETTE.RedDim,1,0.3)

local webhookEvents={money=true,breakthrough=true,dekuSpawn=true,rolandSpawn=true}
local webhookEventDefs={
	{"money","MONEY CAP"},
	{"breakthrough","BREAKTHROUGH"},
	{"dekuSpawn","DEKU SPAWN"},
	{"rolandSpawn","ROLAND SPAWN"},
}
local webhookBtns={}
local function paintWebhookBtns()
	for key,btn in pairs(webhookBtns) do
		local label=key
		for _,e in ipairs(webhookEventDefs) do
			if e[1]==key then label=e[2] end
		end
		btn.Text="["..label.." : "..(webhookEvents[key] and "ON" or "OFF").."]"
		btn.BackgroundColor3=webhookEvents[key] and PALETTE.Red or PALETTE.BgDark
		btn.TextColor3=webhookEvents[key] and PALETTE.BgDark or PALETTE.TextMuted
	end
end
for i,def in ipairs(webhookEventDefs) do
	local key,label=def[1],def[2]
	local b=Instance.new("TextButton")
	b.Size=UDim2.new(0.5,-12,0,22)
	b.Position=UDim2.new((i-1)%2==0 and 0 or 0.5,8,0,268+math.floor((i-1)/2)*26)
	b.BackgroundColor3=PALETTE.BgDark
	b.BorderSizePixel=0
	b.Font=Enum.Font.Code
	b.Text="["..label.."]"
	b.TextColor3=PALETTE.TextMuted
	b.TextSize=9
	b.AutoButtonColor=false
	b.Parent=panel
	stroke(b,PALETTE.RedDim,1,0.3)
	b.Activated:Connect(function()
		webhookEvents[key]=not webhookEvents[key]
		paintWebhookBtns()
	end)
	webhookBtns[key]=b
end
paintWebhookBtns()

local testBtn=Instance.new("TextButton")
testBtn.Size=UDim2.new(1,-16,0,24)
testBtn.Position=UDim2.fromOffset(8,322)
testBtn.BackgroundColor3=PALETTE.PanelAlt
testBtn.BorderSizePixel=0
testBtn.Font=Enum.Font.Code
testBtn.Text="[ TEST WEBHOOK ]"
testBtn.TextColor3=PALETTE.Text
testBtn.TextSize=11
testBtn.AutoButtonColor=false
testBtn.Parent=panel
stroke(testBtn,PALETTE.Red,1,0.3)

local sendLogBtn=Instance.new("TextButton")
sendLogBtn.Size=UDim2.new(1,-16,0,24)
sendLogBtn.Position=UDim2.fromOffset(8,350)
sendLogBtn.BackgroundColor3=PALETTE.PanelAlt
sendLogBtn.BorderSizePixel=0
sendLogBtn.Font=Enum.Font.Code
sendLogBtn.Text="[ SEND LOG FILE ]"
sendLogBtn.TextColor3=PALETTE.Text
sendLogBtn.TextSize=11
sendLogBtn.AutoButtonColor=false
sendLogBtn.Parent=panel
stroke(sendLogBtn,PALETTE.Red,1,0.3)

local autoMoneyToken=false
local moneyTokenBtn=Instance.new("TextButton")
moneyTokenBtn.Size=UDim2.new(1,-16,0,36)
moneyTokenBtn.Position=UDim2.fromOffset(8,382)
moneyTokenBtn.BackgroundColor3=PALETTE.BgDark
moneyTokenBtn.BorderSizePixel=0
moneyTokenBtn.Font=Enum.Font.Code
moneyTokenBtn.Text="[ AUTO MONEY->TOKEN : OFF ]"
moneyTokenBtn.TextColor3=PALETTE.TextMuted
moneyTokenBtn.TextSize=12
moneyTokenBtn.AutoButtonColor=false
moneyTokenBtn.Parent=panel
stroke(moneyTokenBtn,PALETTE.RedDim,1,0.3)
local function paintMoneyTokenBtn()
	moneyTokenBtn.Text="[ AUTO MONEY->TOKEN : "..(autoMoneyToken and "ON" or "OFF").." ]"
	moneyTokenBtn.BackgroundColor3=autoMoneyToken and PALETTE.Red or PALETTE.BgDark
	moneyTokenBtn.TextColor3=autoMoneyToken and PALETTE.BgDark or PALETTE.TextMuted
end
moneyTokenBtn.Activated:Connect(function()
	autoMoneyToken=not autoMoneyToken
	paintMoneyTokenBtn()
	print("[MONEY->TOKEN] "..(autoMoneyToken and "ON (trade 150,000 cash -> 200 tokens at money cap)" or "OFF"))
	if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[MONEY->TOKEN] "..(autoMoneyToken and "ON" or "OFF")) end
end)
paintMoneyTokenBtn()

local function getWebhookUrl()
	local url=(webhookUrlBox.Text:gsub("^%s+",""):gsub("%s+$",""))
	local urlLower=url:lower()
	if url=="" or not (urlLower:find("discord.com/api/webhooks/",1,true) or urlLower:find("discordapp.com/api/webhooks/",1,true)) then
		return nil
	end
	return (url:gsub("discordapp%.com","discord.com"))
end

_G.ProjectSakuraWebhookState = _G.ProjectSakuraWebhookState or { last = {}, suppressed = {} }
local webhookLastSend = _G.ProjectSakuraWebhookState.last
local webhookSuppressed = _G.ProjectSakuraWebhookState.suppressed
local function sendWebhook(msg,eventKey)
	if eventKey and not webhookEvents[eventKey] then return end
	if eventKey then
		local nowW = os.clock()
		if webhookLastSend[eventKey] and nowW - webhookLastSend[eventKey] < 30 then
			webhookSuppressed[eventKey] = (webhookSuppressed[eventKey] or 0) + 1
			return
		end
		webhookLastSend[eventKey] = nowW
		local sup = webhookSuppressed[eventKey] or 0
		webhookSuppressed[eventKey] = 0
		if sup > 0 then msg = msg .. " (+" .. sup .. " similar suppressed)" end
	end
	local url=getWebhookUrl()
	if not url then
		print("[WEBHOOK] missing/invalid url")
		if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[WEBHOOK] FAILED invalid url event="..tostring(eventKey).." msg="..msg) end
		return
	end
	local uid=(webhookIdBox.Text:gsub("^%s+",""):gsub("%s+$",""))
	local content=msg
	if uid~="" then content="<@"..uid.."> "..msg end
	local HttpService=game:GetService("HttpService")
	local okE,body=pcall(function() return HttpService:JSONEncode({content=content}) end)
	if not okE then return end
	task.spawn(function()
		local ok,err
		if type(request)=="function" then
			ok,err=pcall(request,{Url=url,Method="POST",Headers={["Content-Type"]="application/json"},Body=body})
		else
			ok,err=pcall(function() return HttpService:PostAsync(url,body) end)
		end
		local st=type(err)=="table" and err.StatusCode or nil
		print("[WEBHOOK] send ok="..tostring(ok).." "..tostring(err))
		if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[WEBHOOK] event="..tostring(eventKey).." ok="..tostring(ok).." status="..tostring(st).." msg="..msg) end
	end)
end

local function sendLogFile()
	local url=getWebhookUrl()
	if not url then
		print("[WEBHOOK FILE] missing/invalid url")
		return
	end
	local HttpService=game:GetService("HttpService")
	local logText=_G.ProjectSakuraLog and _G.ProjectSakuraLog.buffer or ""
	local uid=(webhookIdBox.Text:gsub("^%s+",""):gsub("%s+$",""))
	local content=(uid~="" and "<@"..uid.."> " or "").."ProjectSakura session log"
	local okP,payload=pcall(function() return HttpService:JSONEncode({content=content}) end)
	if not okP then return end
	local CRLF=string.char(13,10)
	local boundary="ProjectSakuraBoundary"..tostring(os.time())
	local filename="ProjectSakura_Log_"..os.date("%Y%m%d_%H%M%S")..".txt"
	local body="--"..boundary..CRLF
		.."Content-Disposition: form-data; name='payload_json'"..CRLF..CRLF..payload..CRLF
		.."--"..boundary..CRLF
		.."Content-Disposition: form-data; name='file'; filename='"..filename.."'"..CRLF
		.."Content-Type: text/plain"..CRLF..CRLF..logText..CRLF
		.."--"..boundary.."--"..CRLF
	task.spawn(function()
		local ok,res
		if type(request)=="function" then
			ok,res=pcall(request,{Url=url,Method="POST",Headers={["Content-Type"]="multipart/form-data; boundary="..boundary},Body=body})
		else
			ok,res=nil,"request() unavailable for file upload"
		end
		local st=type(res)=="table" and res.StatusCode or nil
		print("[WEBHOOK FILE] ok="..tostring(ok).." status="..tostring(st))
		if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[WEBHOOK] log file sent ok="..tostring(ok).." status="..tostring(st).." file="..filename.." bytes="..#logText) end
	end)
end

testBtn.Activated:Connect(function()
	sendWebhook("ProjectSakura webhook test",nil)
end)

sendLogBtn.Activated:Connect(function()
	sendLogFile()
end)

local notify=Instance.new("Frame")
notify.Name="AFOSpawnNotify"
notify.Size=UDim2.fromOffset(310,52)
notify.Position=UDim2.new(1,-322,0,92)
notify.BackgroundColor3=PALETTE.BgDark
notify.BorderSizePixel=0
notify.Visible=false
notify.ZIndex=300
notify.Parent=gui
stroke(notify,PALETTE.RedGlow,1.5,0.05)
brackets(notify)

local notifyTitle=Instance.new("TextLabel")
notifyTitle.Size=UDim2.new(1,-16,1,0)
notifyTitle.Position=UDim2.fromOffset(8,0)
notifyTitle.BackgroundTransparency=1
notifyTitle.Font=Enum.Font.Code
notifyTitle.Text="ALL FOR ONE // SPAWNED"
notifyTitle.TextColor3=PALETTE.RedGlow
notifyTitle.TextSize=13
notifyTitle.Parent=notify

local spawnSound=Instance.new("Sound")
spawnSound.Name="AFOSpawnSound"
spawnSound.SoundId="rbxassetid://138118203571469"
spawnSound.Volume=0.85
spawnSound.Looped=false
spawnSound.Parent=gui

local wasSpawned=false
local lastCheck=0
local function getAFO()
	local map=workspace:FindFirstChild("Map")
	local npcs=map and map:FindFirstChild("NPCs")
	return npcs and npcs:FindFirstChild("Kuzma")
end

tpBtn.Activated:Connect(function()
	local npc=getAFO()
	if not npc then
		status.Text="ALL FOR ONE // NOT SPAWNED"
		status.TextColor3=PALETTE.RedGlow
		return
	end
	local pos
	pcall(function()
		if npc:IsA("Model") then pos=npc:GetPivot().Position elseif npc:IsA("BasePart") then pos=npc.Position end
	end)
	local hrp=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if hrp and pos then
		hrp.AssemblyLinearVelocity=Vector3.zero
		hrp.AssemblyAngularVelocity=Vector3.zero
		hrp.CFrame=CFrame.new(pos+Vector3.new(0,4,0))
	end
end)

RunService.Heartbeat:Connect(function()
	if miscGen ~= _G.ProjectSakuraMiscGen then return end
	if os.clock()-lastCheck<0.5 then return end
	lastCheck=os.clock()
	local npc=getAFO()
	if npc then
		if not wasSpawned then
			wasSpawned=true
			notify.Visible=true
			spawnSound:Play()
			if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[AFO] SPAWNED") end
			task.delay(5,function()
				if not getAFO() then notify.Visible=false end
			end)
		end
		status.Text="ALL FOR ONE // SPAWNED"
		status.TextColor3=PALETTE.Green
	else
		if wasSpawned then
			notify.Visible=false
			spawnSound:Stop()
			if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[AFO] DESPAWNED") end
		end
		wasSpawned=false
		status.Text="ALL FOR ONE // NOT SPAWNED"
		status.TextColor3=PALETTE.RedGlow
	end
end)

-- Fast AFO dialogue advance + protocol logging (guarded to Kuzma only)
do
	local rs = game:GetService("ReplicatedStorage")
	local function argStr(...)
		local parts = {}
		for i, v in ipairs({ ... }) do
			if type(v) == "string" then
				parts[#parts + 1] = "\"" .. v:sub(1, 80) .. "\""
			elseif type(v) == "table" then
				local ks = {}
				for k in pairs(v) do ks[#ks + 1] = tostring(k) end
				parts[#parts + 1] = "table{" .. table.concat(ks, ",") .. "}"
			else
				parts[#parts + 1] = typeof(v) .. "=" .. tostring(v):sub(1, 60)
			end
		end
		return table.concat(parts, " | ")
	end
	local afoRemote = rs.Shared.Network.GlobalUsedRemotes:FindFirstChild("AFODialogue")
	if afoRemote then
		afoRemote.OnClientEvent:Connect(function(...)
			print("[AFODialogue] " .. argStr(...))
		end)
	end
	local ofaRemote = rs.Shared.Network.GlobalUsedRemotes:FindFirstChild("ObtainOFA")
	if ofaRemote then
		ofaRemote.OnClientEvent:Connect(function(...)
			print("[ObtainOFA] " .. argStr(...))
		end)
	end

	task.spawn(function()
		local ok, mod = pcall(require, rs.Shared.Data.SakuraDialogue)
		local h = ok and mod and mod._Handler
		if not h then return end
		local lastFired = nil
		local lastAdvance = 0
		while true do
			task.wait(0.15)
			if miscGen ~= _G.ProjectSakuraMiscGen then break end
			if h.Visible and h.CurrentTitle == "Kuzma" then
				if not h.TypingFinished and type(h.SkipText) == "function" then
					pcall(h.SkipText)
				end
				local mainGui = lp.PlayerGui:FindFirstChild("Main")
				local opts = mainGui and mainGui:FindFirstChild("Options", true)
				local fired = false
				if opts then
					for _, child in ipairs(opts:GetChildren()) do
						if child:IsA("TextButton") and child.Name ~= "Template" and child.Visible and lastFired ~= child then
							lastFired = child
							fired = true
							print("[AFO FAST] response " .. child.Name .. " text=" .. child.Text)
							if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[AFO FAST] response " .. child.Name .. " text=" .. child.Text) end
							if type(firesignal) == "function" then
								pcall(function() firesignal(child.Activated) end)
							end
							break
						end
					end
				end
				if not fired and h.TypingFinished and os.clock() - lastAdvance > 0.8 then
					lastAdvance = os.clock()
					local vim = game:GetService("VirtualInputManager")
					pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
					task.wait(0.05)
					pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
				end
			else
				lastFired = nil
			end
		end
	end)
end

-- Auto Deku/Roland (Priority 1: A4O/Deku/Roland > Boss > Item)
if _G.ProjectSakuraAutoOFA then
	_G.ProjectSakuraAutoOFA.on = false
end
_G.ProjectSakuraAutoOFA = { on = false }
local autoOFA = _G.ProjectSakuraAutoOFA

local function autoLog(t)
	autoOFA.statusText = t
	if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[AUTO OFA] " .. t) end
	print("[AUTO OFA] " .. t)
end

local function autoAlive()
	local ch = lp.Character
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

local function switchToSlot(n)
	if not n then return false end
	local v = lp.Data:FindFirstChild("Slot" .. n)
	if not v then return false end
	local targetId = v.Value
	if lp.Data.Stand.Value == targetId then return true end
	do
		local gateW = 0
		while os.clock() - (_G.ProjectSakuraLastSwapAt or 0) < 12 and gateW < 20 do
			autoOFA.lastTick = os.clock()
			task.wait(0.5)
			gateW += 0.5
		end
		_G.ProjectSakuraLastSwapAt = os.clock()
	end
	local sr = game:GetService("ReplicatedStorage").Shared.Network.StorageRemote
	if n <= 6 then
		local r = sr:FindFirstChild("Slot" .. n)
		if r then r:FireServer() end
	elseif sr.UseStorageExtra then
		sr.UseStorageExtra:FireServer("Slot" .. n)
	end
	local waited = 0
	while waited < 5 do
		if lp.Data.Stand.Value == targetId then return true end
		autoOFA.lastTick = os.clock()
		task.wait(0.3)
		waited += 0.3
	end
	return lp.Data.Stand.Value == targetId
end

local function findStandlessSlot()
	local pref = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.standlessSlot
	if pref then
		local v = lp.Data:FindFirstChild("Slot" .. pref)
		if v and v.Value == 1 then return pref end
	end
	for i = 1, 25 do
		local v = lp.Data:FindFirstChild("Slot" .. i)
		if v and v.Value == 1 then return i end
	end
	return nil
end

local function findOfaSlot()
	for i = 1, 25 do
		local v = lp.Data:FindFirstChild("Slot" .. i)
		if v and v.Value == 121 then
			return i
		end
	end
	return nil
end

local function getOFAStage()
	if lp.Data.Stand.Value == 250 or lp.Data.Stand.Value == 1 then
		return 0
	end
	local sn = tostring(lp.Data.StandName.Value or "")
	local stage = sn:match("Stage (%d+)")
	if stage then return tonumber(stage) end
	if lp.Data.Stand.Value == 121 then return 1 end
	if sn:lower():find("one for all") then return 1 end
	return 0
end

local function findBossBySubstr(...)
	for _, m in ipairs(workspace.Living:GetChildren()) do
		local n = m.Name:lower()
		for _, sub in ipairs({ ... }) do
			if n:find(sub, 1, true) then
				local h = m:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 then return m end
			end
		end
	end
	return nil
end

local function dialogueActive()
	local ok, mod = pcall(require, game:GetService("ReplicatedStorage").Shared.Data.SakuraDialogue)
	if not ok or not mod then return false end
	local h = mod._Handler
	return h ~= nil and h.Visible == true and h.CurrentTitle == "Kuzma"
end

local function triggerPromptAt(pos, prompt)
	local w = 0
	while w < 6 do
		local ch0 = lp.Character
		local hrp0 = ch0 and ch0:FindFirstChild("HumanoidRootPart")
		local hum0 = ch0 and ch0:FindFirstChildOfClass("Humanoid")
		if hrp0 and hum0 and hum0.Health > 0 then break end
		task.wait(0.25)
		w += 0.25
	end
	local ch = lp.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp or not prompt then return false end
	local vim = game:GetService("VirtualInputManager")
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(pos + Vector3.new(0, 1.5, 4), pos)
	task.wait(1)
	-- Reset perspective to head-top before the E-hold (screenshake may have spun the camera)
	if _G.ProjectSakuraResetCamTop then
		pcall(_G.ProjectSakuraResetCamTop)
	end
	local trig = false
	local c = prompt.Triggered:Connect(function() trig = true end)
	pcall(function() prompt:InputHoldBegin() end)
	vim:SendKeyEvent(true, prompt.KeyboardKeyCode, false, game)
	task.wait(math.max(prompt.HoldDuration + 0.5, 0.8))
	vim:SendKeyEvent(false, prompt.KeyboardKeyCode, false, game)
	pcall(function() prompt:InputHoldEnd() end)
	task.wait(0.6)
	c:Disconnect()
	if _G.ProjectSakuraRestoreCam then
		pcall(_G.ProjectSakuraRestoreCam)
	end
	return trig
end

local function starPrompts()
	local rc = workspace.Map:FindFirstChild("RuinedCity")
	local spawn = rc and rc:FindFirstChild("Spawn")
	local hope, despair = nil, nil
	if spawn then
		for _, d in ipairs(spawn:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				if d.ObjectText == "Hope" then hope = d
				elseif d.ObjectText == "Despair" then despair = d end
			end
		end
	end
	return spawn, hope, despair
end

-- AutoOFA is bound to the Boss Farm selection: it only runs while Roland
-- and/or Deku (Greenboy) is selected in the boss list. Deselecting both
-- pauses AutoOFA (boundOff phase, loop alive) until either is re-selected.
local function ofaBoundEnabled()
	-- AutoOFA only ever runs while boss farm is enabled AND Roland and/or
	-- Deku (Greenboy) is selected. Boss off -> boundOff (loop stays alive).
	local bossOn = (_G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active) or (_G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.bossFarmOn and _G.ProjectSakuraBossModule.bossFarmOn())
	if not bossOn then
		return false
	end
	if not (_G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.selected) then
		return false
	end
	for _, n in ipairs(_G.ProjectSakuraBossModule.selected()) do
		local ln = tostring(n):lower()
		if ln:find("roland", 1, true) or ln:find("deku", 1, true) or ln:find("greenboy", 1, true) or ln:find("black silence", 1, true) then
			return true
		end
	end
	return false
end

-- User rule: while Deku/Greenboy or Roland/Black Silence is alive, AutoOFA
-- completely stops (boss farm handles the fight - Midknight shred etc.) until
-- they are defeated. Handoff: restore full boss targets incl. Deku/Roland,
-- release holds, and equip the preferred combat stand when the OFA gamble
-- spec (121) is currently in (the farm's own ensure logic skips 121).
local function bossHoldHandoff()
	local farm = _G.ProjectSakuraBossFarm
	if not farm then
		return
	end
	local sel = nil
	if _G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.selected then
		local s = _G.ProjectSakuraBossModule.selected()
		if s and #s > 0 then
			sel = s
		end
	end
	if sel then
		farm.collectLoot = true
		if farm.active then
			farm.targets = sel
		elseif farm.startMany then
			farm.startMany(sel)
		end
	end
	if farm.hold then
		pcall(function() farm.hold(false) end)
	end
	if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
		pcall(function() _G.ProjectSakuraFarm.holdItem(false) end)
	end
	local csId = farm.combatStandId
	if csId and csId ~= 121 and lp.Data.Stand.Value == 121 then
		for i = 1, 25 do
			local v = lp.Data:FindFirstChild("Slot" .. i)
			if v and v.Value == csId then
				switchToSlot(i)
				break
			end
		end
	end
end

local function combatPhase(model)
	local myGenC = (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.auto) or 0
	local mnC = model.Name:lower()
	if mnC:find("deku", 1, true) or mnC:find("greenboy", 1, true) or mnC:find("roland", 1, true) or mnC:find("black silence", 1, true) then
		autoLog("DEKU/ROLAND FIGHT -> AUTO OFA STOPPED (boss farm handles until defeated)")
		autoOFA.phase = "bossHold"
		bossHoldHandoff()
		return false
	end
	autoOFA.phase = "combat"
	autoLog("COMBAT: " .. model.Name)
	local cs = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.combatSlot
	do
		local csId = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.combatStandId
		if csId then
			for i = 1, 25 do
				local v = lp.Data:FindFirstChild("Slot" .. i)
				if v and v.Value == csId then
					cs = i
					break
				end
			end
		end
	end
	if cs then switchToSlot(cs) end
	local prevTargets = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.targets
	if _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.startMany then
		_G.ProjectSakuraBossFarm.collectLoot = true
		if _G.ProjectSakuraBossFarm.active then
			-- Farm is held (AFO priority), not stopped: retarget the held farm in place
			_G.ProjectSakuraBossFarm.targets = { model.Name }
			if _G.ProjectSakuraBossFarm.hold then
				pcall(function() _G.ProjectSakuraBossFarm.hold(false) end)
			end
			autoLog("RETARGET HELD FARM -> " .. model.Name)
		else
			_G.ProjectSakuraBossFarm.startMany({ model.Name })
		end
	end
	local waited = 0
	while autoOFA.on and (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.auto or 0) == myGenC do
		autoOFA.lastTick = os.clock()
		task.wait(1)
		waited += 1
		local boss = workspace.Living:FindFirstChild(model.Name)
		local bossAlive = boss ~= nil
		if bossAlive then
			local h = boss:FindFirstChildOfClass("Humanoid")
			bossAlive = h ~= nil and h.Health > 0
		end
		if not bossAlive then
			-- Let the boss farm finish its confirmed-loot phase first (name==model or looting),
			-- then clear this combat farm so gamble/resume logic is not blocked by an armed
			-- overnight-waiting farm.
			local t = 0
			while _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active and t < 45 do
				local f = _G.ProjectSakuraBossFarm
				local looting = f.lootUntil and os.clock() < f.lootUntil
				local fn = tostring(f.name or ""):lower()
				local mn2 = model.Name:lower()
				local sameBoss = fn == mn2 or fn:find(mn2, 1, true) or mn2:find(fn, 1, true) or ((fn:find("deku", 1, true) or fn:find("greenboy", 1, true)) and (mn2:find("deku", 1, true) or mn2:find("greenboy", 1, true))) or ((fn:find("roland", 1, true) or fn:find("black silence", 1, true)) and (mn2:find("roland", 1, true) or mn2:find("black silence", 1, true)))
				if sameBoss or looting then
					task.wait(0.5)
					t += 0.5
				else
					break
				end
			end
			if _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active then
				pcall(function() _G.ProjectSakuraBossFarm.stop() end)
			end
			autoLog("COMBAT DONE: " .. model.Name)
			return true
		end
		if not (_G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active) and autoAlive() then
			autoLog("RESTART FARM: " .. model.Name)
			local csIdx = cs
			do
				local csId = _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.combatStandId
				if csId then
					for i = 1, 25 do
						local v = lp.Data:FindFirstChild("Slot" .. i)
						if v and v.Value == csId then
							csIdx = i
							break
						end
					end
				end
			end
			if csIdx then switchToSlot(csIdx) end
			_G.ProjectSakuraBossFarm.startMany({ model.Name })
		end
		if waited > 600 then
			autoLog("COMBAT TIMEOUT")
			if prevTargets and _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active then
				_G.ProjectSakuraBossFarm.targets = prevTargets
				autoLog("RESTORED NORMAL TARGETS: " .. table.concat(prevTargets, ","))
			end
			return false
		end
	end
	if prevTargets and _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active then
		_G.ProjectSakuraBossFarm.targets = prevTargets
	end
	return false
end

local resumeItemOn = false
local resumeTargets = {}
local function resumeFarms()
	if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
		pcall(function() _G.ProjectSakuraFarm.holdItem(false) end)
		autoLog("RELEASED ITEM HOLD (toggle untouched)")
	end
	if _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active and _G.ProjectSakuraBossFarm._held then
		pcall(function() _G.ProjectSakuraBossFarm.hold(false) end)
		autoLog("RELEASED BOSS HOLD (toggle untouched)")
	end
	local filtered = {}
	for _, n in ipairs(resumeTargets) do
		local ln = n:lower()
		if not ln:find("deku") and not ln:find("greenboy") and not ln:find("roland") and not ln:find("black silence") then
			filtered[#filtered + 1] = n
		end
	end
	if #filtered > 0 and _G.ProjectSakuraBossFarm and not _G.ProjectSakuraBossFarm.active then
		autoLog("RESUMED BOSS FARM: " .. table.concat(filtered, ","))
		_G.ProjectSakuraBossFarm.collectLoot = true
		_G.ProjectSakuraBossFarm.startMany(filtered)
	end
end

local function autoOFAMain()
	local lastWaitLog = 0
	local lastOfaEquipTry = 0
	local lastGraceClearTry = 0
	local myGen = (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.auto) or 0
	while autoOFA.on and (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.auto or 0) == myGen do
		autoOFA.lastTick = os.clock()
		if autoAlive() then
			local npcRaw = getAFO()
			local npc = lp.Data.Mastery.Value >= 3 and npcRaw or nil
			if not ofaBoundEnabled() then
				if autoOFA.phase ~= "boundOff" then
					autoOFA.phase = "boundOff"
					autoLog("BOUND OFF (boss farm off or Deku/Roland deselected) -> AUTO OFA OFF")
					bossHoldHandoff()
				end
				task.wait(1)
				continue
			elseif autoOFA.phase == "boundOff" then
				autoOFA.phase = "waiting"
				autoLog("DEKU/ROLAND SELECTED -> AUTO OFA ON (bound to boss list)")
			end
			-- User rule: Deku/Greenboy or Roland/Black Silence alive -> AutoOFA
			-- completely stops (paused, loop alive) until they are defeated.
			-- Boss farm owns the fight meanwhile (shred etc.).
			local drBoss = findBossBySubstr("deku", "greenboy", "roland", "black silence")
			if drBoss then
				if autoOFA.phase ~= "bossHold" then
					autoOFA.phase = "bossHold"
					autoLog("DEKU/ROLAND PRESENT -> AUTO OFA STOPPED until defeated")
					bossHoldHandoff()
				end
				task.wait(1)
				continue
			elseif autoOFA.phase == "bossHold" then
				autoOFA.phase = "waiting"
				autoLog("DEKU/ROLAND DEFEATED -> AUTO OFA RESUMED")
			end
			-- Owned-OFA job (top priority): banked Stage 1 gets equipped immediately and
			-- gambled, whether Kuzma is here or not. Combat-rejected swaps force-reset.
			if getOFAStage() == 0 and lp.Data.Mastery.Value >= 3 and os.clock() - lastOfaEquipTry >= 20 then
				local ofaSlot2 = findOfaSlot()
				if ofaSlot2 then
					lastOfaEquipTry = os.clock()
					autoLog("OFA STAGE 1 IN BANK Slot" .. ofaSlot2 .. " -> EQUIP FOR GAMBLE (top priority)")
					if _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active and _G.ProjectSakuraBossFarm.hold then
						pcall(function() _G.ProjectSakuraBossFarm.hold(true) end)
					end
					if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
						pcall(function() _G.ProjectSakuraFarm.holdItem(true, "ofa-gamble") end)
					end
					-- Break combat/leash so the swap isn't rejected: park high in the sky
					-- (ground spots like Cafe sit on boss patrol routes and stay in combat)
					do
						local hrp3 = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
						if hrp3 then
							hrp3.AssemblyLinearVelocity = Vector3.zero
							hrp3.CFrame = CFrame.new(hrp3.Position + Vector3.new(0, 300, 0))
							task.wait(1.5)
						end
					end
					if not switchToSlot(ofaSlot2) then
						local now2 = os.clock()
						if not autoOFA.lastForceReset or now2 - autoOFA.lastForceReset > 30 then
							autoOFA.lastForceReset = now2
							autoLog("EQUIP FAILED (combat?) - FORCE RESET")
							local ch2 = lp.Character
							local h2 = ch2 and ch2:FindFirstChildOfClass("Humanoid")
							if h2 then
								h2.Health = 0
							end
							local w2 = 0
							while w2 < 15 and autoOFA.on and (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.auto or 0) == myGen do
								autoOFA.lastTick = os.clock()
								task.wait(0.5)
								w2 += 0.5
								if autoAlive() then
									break
								end
							end
							task.wait(1)
						else
							task.wait(3)
						end
					end
				end
			end
			if npc and lp.Data.Stand.Value ~= 1 and getOFAStage() == 0 then
				local ofaSlot = findOfaSlot()
				local ss = ofaSlot or findStandlessSlot()
				if ss then
					autoLog(ofaSlot and ("OFA STAGE 1 IN BANK Slot" .. ss .. " -> EQUIP, SKIP DIALOGUE TO GAMBLE") or ("SWITCH STANDLESS Slot" .. ss .. " (AFO SPAWNED)"))
					if not switchToSlot(ss) then
						local now = os.clock()
						if not autoOFA.lastForceReset or now - autoOFA.lastForceReset > 30 then
							autoOFA.lastForceReset = now
							autoLog("SWITCH FAILED (combat?) - FORCE RESET")
							local ch = lp.Character
							local h = ch and ch:FindFirstChildOfClass("Humanoid")
							if h then
								h.Health = 0
							end
							local w = 0
							while w < 15 and autoOFA.on and (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.auto or 0) == myGen do
								autoOFA.lastTick = os.clock()
								task.wait(0.5)
								w += 0.5
								if autoAlive() then
									break
								end
							end
							task.wait(1)
						else
							task.wait(3)
						end
					end
				else
					autoLog("YOU'RE LACKING STANDLESS TOO")
					task.wait(3)
				end
			end
			local stageNow2 = getOFAStage()
			local hopeOnNow = false
			if stageNow2 >= 1 and not npc then
				local _, hop = starPrompts()
				hopeOnNow = hop ~= nil and hop.Enabled == true
			end
			if (npc and lp.Data.Stand.Value == 1) or (stageNow2 >= 1 and lp.Data.Mastery.Value >= 3 and (npc or hopeOnNow)) then
				if npc or stageNow2 >= 1 then
					if getOFAStage() >= 1 then
						autoLog("OFA STAGE " .. getOFAStage() .. " OWNED -> SKIP DIALOGUE, GO GAMBLE")
					else
						autoLog("AFO: DIALOGUE")
					end
					autoOFA.phase = "dialogue"
					if _G.ProjectSakuraFarm then
						local ion = _G.ProjectSakuraFarm.state()
						if ion == true then
							resumeItemOn = true
						end
						if _G.ProjectSakuraFarm.holdItem then
							pcall(function() _G.ProjectSakuraFarm.holdItem(true, "afo") end)
						end
					end
					if _G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.selected then
						local sel = _G.ProjectSakuraBossModule.selected()
						if #sel > 0 then
							resumeTargets = sel
						end
					end
					if #resumeTargets == 0 and _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.targets then
						for _, n in ipairs(_G.ProjectSakuraBossFarm.targets) do
							resumeTargets[#resumeTargets + 1] = n
						end
					end
					if _G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.active then
						if _G.ProjectSakuraBossFarm.hold then
							pcall(function() _G.ProjectSakuraBossFarm.hold(true) end)
						else
							_G.ProjectSakuraBossFarm.stop()
						end
					end
					-- Retry until the dialogue actually OPENS (handler Visible) or OFA is granted.
					-- A single triggerPromptAt raced respawns (no character yet) / combat stand swaps
					-- and left the player stranded far from Kuzma for the whole timeout.
					local deadline = os.clock() + 60
					while autoOFA.on and (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.auto or 0) == myGen and os.clock() < deadline do
						autoOFA.lastTick = os.clock()
						if getOFAStage() >= 1 then
							local cur0 = getAFO()
							local _, hop0 = starPrompts()
							if not cur0 or (hop0 and hop0.Enabled) then break end
						end
						local cur = getAFO()
						if not cur then break end
						if not autoAlive() then
							task.wait(0.5)
						elseif lp.Data.Stand.Value ~= 1 and getOFAStage() == 0 then
							local cpos
							pcall(function() cpos = cur:GetPivot().Position end)
							local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
							if hrp and cpos then
								hrp.AssemblyLinearVelocity = Vector3.zero
								hrp.AssemblyAngularVelocity = Vector3.zero
								hrp.CFrame = CFrame.new(cpos + Vector3.new(0, 4, 0))
							end
							local ss = findStandlessSlot()
							if ss then
								switchToSlot(ss)
							end
							task.wait(0.5)
						elseif not dialogueActive() then
							local cpos
							pcall(function() cpos = cur:GetPivot().Position end)
							local cpr = cur:FindFirstChildWhichIsA("ProximityPrompt", true)
							if cpos and cpr then
								triggerPromptAt(cpos, cpr)
							else
								task.wait(0.5)
							end
						else
							task.wait(0.5)
						end
					end
					if getOFAStage() >= 1 then
						autoOFA.phase = "gamble" autoLog("OFA STAGE " .. getOFAStage() .. " // GAMBLE")
						local attempts = 0
						local gambleT0 = os.clock()
						while autoOFA.on and (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.auto or 0) == myGen and getOFAStage() >= 1 and attempts <= 6 do
							autoOFA.lastTick = os.clock()
							local boss = findBossBySubstr("deku", "greenboy", "roland", "black silence")
							if boss then
								local bossName = boss.Name
								if combatPhase(boss) then
									if bossName:lower():find("deku") or bossName:lower():find("greenboy") then
										task.wait(2)
										local sp2, _, des2 = starPrompts()
										local rol = findBossBySubstr("roland", "black silence")
										if rol then
											combatPhase(rol)
										elseif des2 and des2.Enabled then
											autoLog("DESPAIR STAR")
											triggerPromptAt(sp2.Position, des2)
											task.wait(4)
											local rol2 = findBossBySubstr("roland", "black silence")
											if rol2 then combatPhase(rol2) end
										end
									end
									break
								else
									break
								end
							end
							local spawn, hope, despair = starPrompts()
							if not spawn then
								autoLog("NO RUINED CITY STAR")
								break
							end
							if hope and hope.Enabled then
								attempts += 1
								gambleT0 = os.clock()
								triggerPromptAt(spawn.Position, hope)
								local w = 0
								while w < 8 and autoOFA.on do
									autoOFA.lastTick = os.clock()
									task.wait(0.5)
									w += 0.5
									if findBossBySubstr("deku", "greenboy", "roland", "black silence") then break end
								end
								if not findBossBySubstr("deku", "greenboy", "roland", "black silence") then
									if getOFAStage() >= 1 then
										autoLog("GAMBLE: STAGE " .. getOFAStage())
									else
										task.wait(3)
										local sp3, _, des3 = starPrompts()
										if des3 and des3.Enabled then
											autoLog("DESPAIR STAR (FAILED SUMMON)")
											triggerPromptAt(sp3.Position, des3)
											task.wait(4)
											local rol = findBossBySubstr("roland", "black silence")
											if rol then combatPhase(rol) end
										else
											autoLog("GAMBLE FAILED // STAGE 0")
										end
										break
									end
								end
							else
								if os.clock() - gambleT0 > 90 then
									autoLog("STAR NOT ENABLED after 90s -> releasing gamble job")
									break
								end
								task.wait(1)
							end
						end
						resumeFarms()
					elseif getAFO() then
						-- Kuzma is STILL here: never resume the farms (that swaps to combat spec,
						-- AutoOFA swaps back to Standless, thrash loop). Retry dialogue next cycle.
						autoLog("AFO STILL PRESENT - holding farms off, retrying dialogue")
						task.wait(2)
					else
						autoLog("AFO DIALOGUE TIMEOUT")
						task.wait(3)
						resumeFarms()
					end
				else
					if os.clock() - lastWaitLog > 15 then
						lastWaitLog = os.clock()
						autoOFA.phase = "waiting" autoLog("WAITING AFO SPAWN")
					end
					task.wait(2)
				end
			elseif not npc then
				if lp.Data.Mastery.Value >= 3 and os.clock() - lastGraceClearTry >= 60 then
					local gp = nil
					local item2g = workspace:FindFirstChild("Item2")
					if item2g then
						for _, d in ipairs(item2g:GetDescendants()) do
							if d:IsA("ProximityPrompt") and d.ObjectText == "OA's Grace" and d.Enabled then
								gp = d
								break
							end
						end
					end
					if gp then
						lastGraceClearTry = os.clock()
						autoLog("GRACE ON GROUND -> PICKING UP TO RESUMMON STAR")
						local gpos = gp.Parent and gp.Parent.Position
						local hrpg = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
						if gpos and hrpg then
							hrpg.AssemblyLinearVelocity = Vector3.zero
							hrpg.CFrame = CFrame.lookAt(gpos + Vector3.new(0, 1.5, 3), gpos)
							task.wait(1)
							if _G.ProjectSakuraResetCamTop then pcall(_G.ProjectSakuraResetCamTop) end
							pcall(function() gp:InputHoldBegin() end)
							local vimg = game:GetService("VirtualInputManager")
							vimg:SendKeyEvent(true, gp.KeyboardKeyCode, false, game)
							task.wait(math.max(gp.HoldDuration + 1.5, 11))
							vimg:SendKeyEvent(false, gp.KeyboardKeyCode, false, game)
							pcall(function() gp:InputHoldEnd() end)
							if _G.ProjectSakuraRestoreCam then pcall(_G.ProjectSakuraRestoreCam) end
							autoLog("GRACE PICKUP ATTEMPT DONE")
						end
					end
				end
				if _G.ProjectSakuraFarm then
					local ion = _G.ProjectSakuraFarm.state()
					resumeItemOn = ion == true
				end
				if _G.ProjectSakuraBossModule and _G.ProjectSakuraBossModule.selected then
					local sel = _G.ProjectSakuraBossModule.selected()
					if #sel > 0 then
						resumeTargets = sel
					end
				end
				if os.clock() - lastWaitLog > 15 then
					lastWaitLog = os.clock()
					autoOFA.phase = "waiting" autoLog("WAITING AFO SPAWN")
				end
				task.wait(2)
			else
				task.wait(1)
			end
		else
			task.wait(1)
		end
		task.wait(0.3)
	end
	autoLog("AUTO OFA OFF")
end

local function setAutoOFA(v)
	if v == true and autoOFA.on then
		return
	end
	autoOFA.on = v == true
	if autoOFA.on then
		if not (_G.ProjectSakuraBossFarm and _G.ProjectSakuraBossFarm.startMany) then
			autoOFA.on = false
			autoLog("BOSS MODULE NOT LOADED")
			return
		end
		autoOFA.statusText = "AUTO OFA // STARTING"
		task.spawn(autoOFAMain)
	else
		autoLog("AUTO OFA OFF")
	end
end

autoOFA.start = function()
	setAutoOFA(true)
end
autoOFA.stop = function()
	setAutoOFA(false)
end
autoOFA.restart = function()
	_G.ProjectSakuraGenTab = _G.ProjectSakuraGenTab or { misc = 0, auto = 0 }
	_G.ProjectSakuraGenTab.auto += 1
	_G.ProjectSakuraAutoOFAGen = _G.ProjectSakuraGenTab.auto
	autoOFA.on = true
	autoOFA.lastTick = os.clock()
	task.spawn(autoOFAMain)
end
autoOFA.selfTest = function()
	local checks = {}
	local function chk(name, ok)
		checks[#checks + 1] = { name = name, ok = ok == true }
		print("[SIM] " .. name .. " = " .. (ok and "PASS" or "FAIL"))
		return ok == true
	end
	chk("standless slot found", findStandlessSlot() ~= nil)
	chk("combat slot set", _G.ProjectSakuraBossFarm ~= nil and _G.ProjectSakuraBossFarm.combatSlot ~= nil)
	chk("boss farm startMany", _G.ProjectSakuraBossFarm ~= nil and type(_G.ProjectSakuraBossFarm.startMany) == "function")
	chk("firesignal available", type(firesignal) == "function")
	local okMod, mod = pcall(require, game:GetService("ReplicatedStorage").Shared.Data.SakuraDialogue)
	chk("dialogue SkipText", okMod and mod ~= nil and mod._Handler ~= nil and type(mod._Handler.SkipText) == "function")
	local spawn, hope = starPrompts()
	chk("ruined city star prompt", spawn ~= nil and hope ~= nil)
	chk("kuzma npc path", workspace.Map ~= nil and workspace.Map:FindFirstChild("NPCs") ~= nil)
	chk("SCR QTE gui", lp.PlayerGui:FindFirstChild("QuickTimeEvent") ~= nil)
	autoLog("SIMULATION DONE (no side effects)")
	return checks
end

-- Webhook event polling + settings collector
do
	local lastMastery = lp.Data.Mastery.Value
	local lastBreak = lp.Data.Breakthrough.Value
	local moneyArmed = true
	local seenDeku = false
	local seenRoland = false
	task.spawn(function()
		local myGenP = _G.ProjectSakuraGenTab.misc
		while true do
			task.wait(1)
			if myGenP ~= (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.misc) then break end
			local ch = lp.Character
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then
				local cash = lp.Data.Cash.Value
				local cap = 50000 * ((lp.Data.CashCapacity.Value or 0) + 1)
				if cash >= cap and moneyArmed then
					moneyArmed = false
					sendWebhook("Money cap reached: $" .. cash .. " / $" .. cap, "money")
				elseif cash < cap * 0.95 then
					moneyArmed = true
				end
				lastMastery = lp.Data.Mastery.Value
				local b = lp.Data.Breakthrough.Value
				if b > lastBreak then
					sendWebhook("Breakthrough! Count: " .. b, "breakthrough")
				end
				lastBreak = b
				local deku = findBossBySubstr("deku")
				if deku and not seenDeku then
					seenDeku = true
					sendWebhook("Deku spawned: " .. deku.Name, "dekuSpawn")
				elseif not deku and seenDeku then
					seenDeku = false
					if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[DEKU] gone (killed/despawned)") end
				end
				local rol = findBossBySubstr("roland", "black silence")
				if rol and not seenRoland then
					seenRoland = true
					sendWebhook("Roland spawned: " .. rol.Name, "rolandSpawn")
				elseif not rol and seenRoland then
					seenRoland = false
					if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[ROLAND] gone (killed/despawned)") end
				end
			end
		end
	end)

	task.spawn(function()
		local myGenM = _G.ProjectSakuraGenTab.misc
		local lastTradeAt = 0
		local function mlog(t)
			print("[MONEY->TOKEN] " .. t)
			if _G.ProjectSakuraLog then _G.ProjectSakuraLog.write("[MONEY->TOKEN] " .. t) end
		end
		local function tradeOnce()
			local beforeCash = lp.Data.Cash.Value
			local beforeTok = lp.Data.Token.Value
			if beforeCash < 150000 then
				return false, "cash below 150000 trade cost"
			end
			local npcs = workspace.Map and workspace.Map:FindFirstChild("NPCs")
			local jf = npcs and npcs:FindFirstChild("Jeffy")
			if not jf then return false, "Jeffy NPC not found" end
			local jp = nil
			pcall(function() jp = jf:GetPivot().Position end)
			local prompt = nil
			for _, d in ipairs(jf:GetDescendants()) do
				if d:IsA("ProximityPrompt") then prompt = d break end
			end
			if not jp or not prompt then return false, "Jeffy prompt missing" end
			if not triggerPromptAt(jp, prompt) then return false, "Talk prompt did not fire" end
			local okD, mod = pcall(require, game:GetService("ReplicatedStorage").Shared.Data.SakuraDialogue)
			local h = okD and mod and mod._Handler or nil
			if not h then return false, "dialogue handler missing" end
			local vim = game:GetService("VirtualInputManager")
			local function optText(b)
				local parts = { tostring(b.Text or "") }
				for _, d in ipairs(b:GetDescendants()) do
					if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
						parts[#parts + 1] = d.Text
					end
				end
				return table.concat(parts, " "):lower()
			end
			local function traded()
				return lp.Data.Cash.Value <= beforeCash - 140000 and lp.Data.Token.Value >= beforeTok + 200
			end
			local t0 = os.clock()
			local lastAdvance = 0
			local ctcClicked = false
			while os.clock() - t0 < 30 do
				if myGenM ~= (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.misc) then
					return false, "gen changed"
				end
				if traded() then return true, "ok" end
				local farmC = _G.ProjectSakuraBossFarm
				if farmC and farmC.active and (farmC.name or farmC._held) then
					return false, "boss engaged (boss priority over token trade)"
				end
				local ctc = lp.PlayerGui:FindFirstChild("CashTokenConfirmation")
				if ctc and ctc.Enabled and not ctcClicked then
					ctcClicked = true
					for _, d in ipairs(ctc:GetDescendants()) do
						if d:IsA("TextButton") and d.Name == "Yes" and type(firesignal) == "function" then
							pcall(function() firesignal(d.Activated) end)
							pcall(function() firesignal(d.MouseButton1Click) end)
						end
					end
					task.wait(1)
				end
				if h.Visible and h.CurrentTitle == "Jeffy" then
					if not h.TypingFinished and type(h.SkipText) == "function" then
						pcall(h.SkipText)
					end
					local mainGui = lp.PlayerGui:FindFirstChild("Main")
					local opts = mainGui and mainGui:FindFirstChild("Options", true)
					local optBtns = {}
					if opts then
						for _, child in ipairs(opts:GetChildren()) do
							if child:IsA("TextButton") and child.Name ~= "Template" and child.Visible then
								optBtns[#optBtns + 1] = child
							end
						end
					end
					if #optBtns > 0 then
						local pick = nil
						for _, b in ipairs(optBtns) do
							local t = optText(b)
							if t:find("trade", 1, true) or t:find("convert", 1, true) or t:find("150", 1, true) then
								pick = b
								break
							end
						end
						if not pick then
							for _, b in ipairs(optBtns) do
								if b.Name == "Yes" then pick = b break end
							end
						end
						if not pick then
							for _, b in ipairs(optBtns) do
								if b.Name == "Accept" then pick = b break end
							end
						end
						if not pick then pick = optBtns[1] end
						if type(firesignal) == "function" then
							pcall(function() firesignal(pick.Activated) end)
							pcall(function() firesignal(pick.MouseButton1Click) end)
						end
						task.wait(1)
					elseif h.TypingFinished and os.clock() - lastAdvance > 0.8 then
						lastAdvance = os.clock()
						pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
						task.wait(0.05)
						pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
						task.wait(0.3)
					end
				end
				task.wait(0.2)
			end
			if traded() then return true, "ok" end
			return false, "dialogue flow timeout"
		end
		_G.ProjectSakuraMiscMoneyToken = {
			tradeOnce = function()
				local farmB2 = _G.ProjectSakuraBossFarm
				if farmB2 and farmB2.active and (farmB2.name or farmB2._held or farmB2._looting or farmB2._summoning) then
					mlog("tradeOnce deferred: boss/AFO priority (name=" .. tostring(farmB2.name) .. ")")
					return false
				end
				if farmB2 then farmB2._tokenTrading = true end
				if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
					pcall(function() _G.ProjectSakuraFarm.holdItem(true, "token") end)
				end
				local callOk, ok, why = pcall(tradeOnce)
				if not callOk then
					ok, why = false, tostring(ok)
				end
				if farmB2 then farmB2._tokenTrading = nil end
				if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
					pcall(function() _G.ProjectSakuraFarm.holdItem(false) end)
				end
				mlog("tradeOnce -> " .. tostring(ok) .. " (" .. tostring(why) .. ") cash=" .. lp.Data.Cash.Value .. " tokens=" .. lp.Data.Token.Value)
				return ok
			end,
			setEnabled = function(v)
				autoMoneyToken = v == true
				paintMoneyTokenBtn()
			end,
			isEnabled = function() return autoMoneyToken end,
		}
		while true do
			task.wait(1)
			if myGenM ~= (_G.ProjectSakuraGenTab and _G.ProjectSakuraGenTab.misc) then break end
			if not autoMoneyToken then continue end
			local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
			if not h or h.Health <= 0 then continue end
			local cash = lp.Data.Cash.Value
			local cap = 50000 * ((lp.Data.CashCapacity.Value or 0) + 1)
			if cash < cap or cash < 150000 then continue end
			if os.clock() - lastTradeAt < 60 then continue end
			local farmB = _G.ProjectSakuraBossFarm
			-- Priority: AFO > Boss > TokenTrade > Item. Defer to any boss
			-- engagement/loot/summon or AFO hold; watchdog holds item farm
			-- while _tokenTrading is set (reason "token").
			if farmB and farmB.active and (farmB.name or farmB._held or farmB._looting or farmB._summoning) then continue end
			local ofa = _G.ProjectSakuraAutoOFA
			if ofa and ofa.on and (ofa.phase == "dialogue" or ofa.phase == "gamble" or ofa.phase == "combat") then continue end
			lastTradeAt = os.clock()
			mlog("money cap reached ($" .. cash .. " / $" .. cap .. ") -> trading at Jeffy (priority over item farm)...")
			if farmB then farmB._tokenTrading = true end
			if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
				pcall(function() _G.ProjectSakuraFarm.holdItem(true, "token") end)
			end
			local callOk, okT, why = pcall(tradeOnce)
			if not callOk then
				okT, why = false, tostring(okT)
			end
			if farmB then farmB._tokenTrading = nil end
			if _G.ProjectSakuraFarm and _G.ProjectSakuraFarm.holdItem then
				pcall(function() _G.ProjectSakuraFarm.holdItem(false) end)
			end
			if okT then
				mlog("traded 150,000 cash -> 200 tokens (cash=" .. lp.Data.Cash.Value .. " tokens=" .. lp.Data.Token.Value .. ")")
				sendWebhook("Auto Money->Token: traded 150,000 cash -> 200 tokens (cash $" .. lp.Data.Cash.Value .. ")", "money")
			else
				mlog("trade failed: " .. tostring(why) .. " (cash=" .. lp.Data.Cash.Value .. ")")
			end
		end
	end)

	if _G.ProjectSakuraSettings then
		_G.ProjectSakuraSettings.register("misc", function()
			local ev = {}
			for k, v in pairs(webhookEvents) do
				ev[k] = v == true
			end
			return {
				url = webhookUrlBox.Text,
				userId = webhookIdBox.Text,
				events = ev,
				autoMoneyToken = autoMoneyToken == true,
			}
		end, function(slice)
			if type(slice) ~= "table" then
				return
			end
			if type(slice.url) == "string" then
				webhookUrlBox.Text = slice.url
			end
			if type(slice.userId) == "string" then
				webhookIdBox.Text = slice.userId
			end
			if type(slice.events) == "table" then
				for k, v in pairs(slice.events) do
					if webhookEvents[k] ~= nil then
						webhookEvents[k] = v == true
					end
				end
				paintWebhookBtns()
			end
			if type(slice.autoMoneyToken) == "boolean" then
				autoMoneyToken = slice.autoMoneyToken
				paintMoneyTokenBtn()
			end
		end)
	end

	do
		local bs = _G.ProjectSakuraSettings and _G.ProjectSakuraSettings.loaded and _G.ProjectSakuraSettings.loaded.boss
		if type(bs) == "table" and bs.autoOFA == true and ofaBoundEnabled() then
			task.spawn(function()
				task.wait(1)
				setAutoOFA(true)
			end)
		end
	end
end

tab.Activated:Connect(function()
	page.Visible=true
	for _,d in ipairs(content:GetChildren()) do
		if d:IsA("Frame") and d~=page then d.Visible=false end
	end
	for _,b in ipairs(tabBar:GetChildren()) do
		if b:IsA("TextButton") then
			b.BackgroundColor3=b==tab and PALETTE.Red or PALETTE.Panel
			b.TextColor3=b==tab and PALETTE.BgDark or PALETTE.TextMuted
		end
	end
end)

for _,b in ipairs(tabBar:GetChildren()) do
	if b:IsA("TextButton") and b~=tab then
		b.Activated:Connect(function() page.Visible=false end)
	end
end

_G.ProjectSakuraMiscModule={tab=tab,page=page,status=status,notify=notify,resetBtn=resetBtn,autoOFA=autoOFA,sendLog=sendLogFile,sendWebhook=sendWebhook,moneyToken=_G.ProjectSakuraMiscMoneyToken,moneyTokenBtn=moneyTokenBtn}
return _G.ProjectSakuraMiscModule
