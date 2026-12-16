-- PROJECT SAKURA LOADER
-- Replace <YOU> and <REPO> below with your GitHub user/repo, push loader.luau
-- together with ProjectSakura_Core.luau / _Boss.luau / _Misc.luau, then run:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/louis0623/scripttesting/main/loader.luau"))()

local BASE = "https://raw.githubusercontent.com/louis0623/scripttesting/main/"

if _G.ProjectSakuraCleanup then
	pcall(_G.ProjectSakuraCleanup)
end
task.wait(0.3)

for _, name in ipairs({ "ProjectSakura_Core.luau", "ProjectSakura_Boss.luau", "ProjectSakura_Misc.luau" }) do
	local src = game:HttpGet(BASE .. name)
	local fn, err = loadstring(src, name)
	if fn then
		local ok, e = pcall(fn)
		if not ok then
			warn("[Sakura] " .. name .. " exec error: " .. tostring(e))
		end
	else
		warn("[Sakura] " .. name .. " compile error: " .. tostring(err))
	end
end

print("[Sakura] loader done (Core -> Boss -> Misc)")
