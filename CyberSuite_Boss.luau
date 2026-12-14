-- CYBERSUITE BOSS MODULE
-- Loaded after CyberSuite_Core.luau.
-- Shared globals expected: _G.CyberSuiteCore, workspace, game

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

_G.CyberBossTelemetry = _G.CyberBossTelemetry or {
	enabled = true,
	log = {},
	bossesSeen = {},
	dropsSeen = {},
}

_G.CyberBossFarm = _G.CyberBossFarm or {
	active = false,
	name = nil,
	start = function(name)
		local model = workspace.Living:FindFirstChild(name or "")
		if not model then
			return false
		end
		_G.CyberBossFarm.active = true
		_G.CyberBossFarm.name = name
		return true
	end,
	stop = function()
		_G.CyberBossFarm.active = false
		_G.CyberBossFarm.name = nil
	end,
}

return _G.CyberBossFarm
