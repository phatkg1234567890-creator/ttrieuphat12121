-- Sea King & Hydra Hop (TimeUp Server Browser) - UI Style ZxT
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- ===================== CẤU HÌNH =====================
local CONFIG = {
	BossMode = "SEAKING",             -- "SEAKING" hoặc "HYDRA"
	AutoStart = false,
	AutoEnterGame = true,             -- Tự động bấm Play khi load xong DataLoaded
	AutoAttackBoss = true,            -- Tự động chọn vũ khí theo stats, đánh boss & sài chiêu
	AutoCollectChest = true,          -- Tự động nhặt rương (ChestReward)
	HoldIfBossOrSoon = true,          -- Boss LIVE / <= LeadMinutes: GIỮ SV
	LeadMinutes = 2,                  -- Chờ Boss sắp ra: <= X phút (0-20p)
	SkipFullServer = true,            -- Bỏ qua server đầy
	RetryFullCount = 3,               -- Thử Join lại SV Full: X lần (cố định 0.5s)
	RetryFullDelay = 0.5,
	PreferNewestInWindow = false,     -- Ưu tiên SV mới nhất trong mốc
	RegionFilter = "ALL",             -- ALL, Singapore, US, Japan, Germany...
	ScanInterval = 0.5,               -- Chu kỳ quét lại (giây, không đợi 4s)
	BlacklistResetSec = 15,           -- Tự xóa SV blacklist (15s)
	WebhookEnabled = false,           -- Gửi thông báo Discord khi rơi vật phẩm
	WebhookUrl = "",                  -- Dán link Discord Webhook vào đây hoặc trên UI
	SkillEnabled = { Z = true, X = true, C = true, V = true, E = true },
	ToggleKey = Enum.KeyCode.RightShift,
}
	
local REGIONS = { "ALL", "Singapore", "US", "Japan", "Germany", "United Kingdom" }

-- Bảng mốc thời gian Sea King (giây)
local SK_WINDOWS = {
	{ label = "SK1",  min = 3480,  max = 3900,  enabled = true }, -- 00:58
	{ label = "SK2",  min = 7440,  max = 7860,  enabled = true }, -- 02:04
	{ label = "SK3",  min = 11400, max = 11820, enabled = true }, -- 03:09
	{ label = "SK4",  min = 19500, max = 19860, enabled = true }, -- 05:24
	{ label = "SK5",  min = 23400, max = 23820, enabled = true }, -- 06:29
	{ label = "SK6",  min = 27360, max = 27840, enabled = true }, -- 07:35
	{ label = "SK7",  min = 35400, max = 35820, enabled = true }, -- 09:49
	{ label = "SK8",  min = 39360, max = 39780, enabled = true }, -- 10:55
	{ label = "SK9",  min = 43320, max = 43740, enabled = true }, -- 12:01
	{ label = "SK10", min = 51420, max = 51840, enabled = true }, -- 14:15
	{ label = "SK11", min = 55380, max = 55800, enabled = true }, -- 15:21
	{ label = "SK12", min = 59280, max = 59760, enabled = true }, -- 16:27
	{ label = "SK13", min = 67320, max = 67740, enabled = true }, -- 18:41
	{ label = "SK14", min = 71280, max = 71700, enabled = true }, -- 19:47
	{ label = "SK15", min = 75180, max = 75600, enabled = true }, -- 20:52
	{ label = "SK16", min = 83100, max = 83520, enabled = true }, -- 23:07
}

-- Bảng 5 mốc thời gian Hydra (giây)
local HYDRA_WINDOWS = {
	{ label = "H1", min = 15360, max = 15780, enabled = true }, -- 04:15 - 04:20 (300s)
	{ label = "H2", min = 31380, max = 31800, enabled = true }, -- 08:41 - 08:45 (240s)
	{ label = "H3", min = 47280, max = 47700, enabled = true }, -- 13:07 - 13:11 (240s)
	{ label = "H4", min = 63300, max = 63780, enabled = true }, -- 17:33 - 17:37 (240s)
	{ label = "H5", min = 79080, max = 79560, enabled = true }, -- 21:58 - 22:03 (300s)
}

local SEAKING_NAMES = {
	["SeaKing"] = true,
	["Sea King"] = true,
}

local HYDRA_NAMES = {
	["HydraSeaKing"] = true,
	["Hydra"] = true,
}

local SETTINGS_FILE = "BienThuHai_BossHop_Settings.json"
local VISITED_JOBS_FILE = "BienThuHai_BossHop_VisitedJobs.json"
local VISITED_JOB_TTL = 300 -- 5 phút (rương tồn tại tối đa 5p)
local visitedJobs = {}
local blacklistedJobs = { [game.JobId] = true }
local settingsReady = false
local stats = {
	scanned = 0,
	matched = 0,
	chestsCollected = 0,
	totalChestsCollected = 0,
	chestStatus = "Trống",
	weaponText = "Chưa quét",
	statusText = "Chờ bật Auto Hop...",
	targetText = "Chưa có",
	blacklistCountdown = CONFIG.BlacklistResetSec,
}

local function loadVisitedJobs()
	if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then
		return
	end
	local ok, raw = pcall(function()
		return isfile(VISITED_JOBS_FILE) and readfile(VISITED_JOBS_FILE) or nil
	end)
	if ok and typeof(raw) == "string" and raw ~= "" then
		local decOk, tbl = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if decOk and typeof(tbl) == "table" then
			local now = os.time()
			for jobId, exp in pairs(tbl) do
				if typeof(jobId) == "string" and typeof(exp) == "number" and exp > now then
					visitedJobs[jobId] = exp
				end
			end
		end
	end
end

local function saveVisitedJobs()
	if typeof(writefile) ~= "function" then
		return
	end
	local now = os.time()
	local clean = {}
	for jobId, exp in pairs(visitedJobs) do
		if typeof(exp) == "number" and exp > now then
			clean[jobId] = exp
		else
			visitedJobs[jobId] = nil
		end
	end
	pcall(function()
		writefile(VISITED_JOBS_FILE, HttpService:JSONEncode(clean))
	end)
end

local function markCurrentServerLooted()
	if typeof(game.JobId) ~= "string" or game.JobId == "" then
		return
	end
	visitedJobs[game.JobId] = os.time() + VISITED_JOB_TTL
	saveVisitedJobs()
end

local function isJobBlocked(jobId)
	if blacklistedJobs and blacklistedJobs[jobId] then
		return true
	end
	local exp = visitedJobs[jobId]
	if exp then
		if os.time() < exp then
			return true
		end
		visitedJobs[jobId] = nil
	end
	return false
end

loadVisitedJobs()

local function saveSettings()
	if not settingsReady or typeof(writefile) ~= "function" then
		return
	end
	local skState = {}
	for _, w in ipairs(SK_WINDOWS) do
		skState[w.label] = w.enabled
	end
	local hydraState = {}
	for _, w in ipairs(HYDRA_WINDOWS) do
		hydraState[w.label] = w.enabled
	end
	local data = {
		BossMode = CONFIG.BossMode,
		AutoStart = CONFIG.AutoStart,
		AutoAttackBoss = CONFIG.AutoAttackBoss,
		AutoCollectChest = CONFIG.AutoCollectChest,
		HoldIfBossOrSoon = CONFIG.HoldIfBossOrSoon,
		LeadMinutes = CONFIG.LeadMinutes,
		SkipFullServer = CONFIG.SkipFullServer,
		RetryFullCount = CONFIG.RetryFullCount,
		PreferNewestInWindow = CONFIG.PreferNewestInWindow,
		RegionFilter = CONFIG.RegionFilter,
		ScanInterval = CONFIG.ScanInterval,
		WebhookEnabled = CONFIG.WebhookEnabled,
		WebhookUrl = CONFIG.WebhookUrl,
		SkillEnabled = CONFIG.SkillEnabled,
		TotalChestsCollected = stats and stats.totalChestsCollected or 0,
		SK = skState,
		HYDRA = hydraState,
	}
	pcall(function()
		writefile(SETTINGS_FILE, HttpService:JSONEncode(data))
	end)
end

local function loadSettings()
	if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then
		settingsReady = true
		return
	end
	local ok, raw = pcall(function()
		if isfile(SETTINGS_FILE) then
			return readfile(SETTINGS_FILE)
		end
		return nil
	end)
	if ok and typeof(raw) == "string" and raw ~= "" then
		local decOk, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if decOk and typeof(data) == "table" then
			if data.BossMode == "SEAKING" or data.BossMode == "HYDRA" then
				CONFIG.BossMode = data.BossMode
			end
			if typeof(data.AutoStart) == "boolean" then CONFIG.AutoStart = data.AutoStart end
			if typeof(data.AutoAttackBoss) == "boolean" then CONFIG.AutoAttackBoss = data.AutoAttackBoss end
			if typeof(data.AutoCollectChest) == "boolean" then CONFIG.AutoCollectChest = data.AutoCollectChest end
			if typeof(data.HoldIfBossOrSoon) == "boolean" then CONFIG.HoldIfBossOrSoon = data.HoldIfBossOrSoon end
			if typeof(data.LeadMinutes) == "number" then CONFIG.LeadMinutes = math.clamp(math.floor(data.LeadMinutes), 0, 20) end
			if typeof(data.SkipFullServer) == "boolean" then CONFIG.SkipFullServer = data.SkipFullServer end
			if typeof(data.RetryFullCount) == "number" then CONFIG.RetryFullCount = math.clamp(math.floor(data.RetryFullCount), 1, 10) end
			if typeof(data.PreferNewestInWindow) == "boolean" then CONFIG.PreferNewestInWindow = data.PreferNewestInWindow end
			if typeof(data.RegionFilter) == "string" then CONFIG.RegionFilter = data.RegionFilter end
			if typeof(data.ScanInterval) == "number" then CONFIG.ScanInterval = math.max(0.3, math.min(data.ScanInterval, 1)) end
			if typeof(data.WebhookEnabled) == "boolean" then CONFIG.WebhookEnabled = data.WebhookEnabled end
			if typeof(data.WebhookUrl) == "string" then CONFIG.WebhookUrl = data.WebhookUrl end
			if typeof(data.TotalChestsCollected) == "number" then stats.totalChestsCollected = math.max(0, math.floor(data.TotalChestsCollected)) end
			if typeof(data.SkillEnabled) == "table" then
				for _, k in ipairs({ "Z", "X", "C", "V", "E" }) do
					if typeof(data.SkillEnabled[k]) == "boolean" then
						CONFIG.SkillEnabled[k] = data.SkillEnabled[k]
					end
				end
			end
			if typeof(data.SK) == "table" then
				for _, w in ipairs(SK_WINDOWS) do
					if typeof(data.SK[w.label]) == "boolean" then
						w.enabled = data.SK[w.label]
					end
				end
			end
			if typeof(data.HYDRA) == "table" then
				for _, w in ipairs(HYDRA_WINDOWS) do
					if typeof(data.HYDRA[w.label]) == "boolean" then
						w.enabled = data.HYDRA[w.label]
					end
				end
			end
		end
	end
	settingsReady = true
end

loadSettings()
-- ====================================================

local GetServerListsRemote = ReplicatedStorage
	:WaitForChild("Chest")
	:WaitForChild("Assets")
	:WaitForChild("Modules")
	:WaitForChild("Network")
	:WaitForChild("ClientNetwork")
	:WaitForChild("GetServerLists")

local isRunning = CONFIG.AutoStart
local isTeleporting = false
local isDestroyed = false
local lastJoiningJobId = nil
local currentServerCreatedAt = nil
local hadChestInServer = false
local firstChestLootedAt = nil
local chestLootDone = false
local seenBossAliveInServer = false
local bossDiedAt = nil
local lastPoseSec = nil
local lastPoseMatched = false
local poseWaitUntil = 0
local poseWaitTriggeredForCycle = false
local SPAWN_WAIT_AFTER_POSE = 5 -- Đếm ngược xong đợi 5s cho boss ra
local POST_BOSS_HOP_DELAY = 15 -- Sau khi đánh boss xong cho 15s để nhặt rương rồi hop tiếp
local logBuffer = {}

local function pushLog(msg)
	local line = string.format("[%s] %s", os.date("%H:%M:%S"), msg)
	table.insert(logBuffer, line)
	if #logBuffer > 60 then
		table.remove(logBuffer, 1)
	end
	print("[BossHop] " .. msg)
end

local function getActiveBossDisplayName()
	return CONFIG.BossMode == "HYDRA" and "Hydra" or "Sea King"
end

local function getHttpRequestFunc()
	local env = (typeof(getgenv) == "function" and getgenv()) or nil
	if typeof(request) == "function" then return request end
	if typeof(http_request) == "function" then return http_request end
	if env and typeof(env.request) == "function" then return env.request end
	if env and typeof(env.http_request) == "function" then return env.http_request end
	if syn and typeof(syn.request) == "function" then return syn.request end
	if http and typeof(http.request) == "function" then return http.request end
	if fluxus and typeof(fluxus.request) == "function" then return fluxus.request end
	return nil
end

local function normalizeWebhookUrl(url)
	if typeof(url) ~= "string" then return "" end
	url = url:gsub("^%s*(.-)%s*$", "%1"):gsub("[\r\n]", "")
	url = url:gsub("^https?://discordapp%.com/", "https://discord.com/")
	url = url:gsub("^https?://ptb%.discord%.com/", "https://discord.com/")
	url = url:gsub("^https?://canary%.discord%.com/", "https://discord.com/")
	return url
end

local function formatMMSS(sec)
	sec = math.max(0, math.floor(sec))
	local h = math.floor(sec / 3600)
	local m = math.floor(sec / 60) % 60
	local s = sec % 60
	if h > 0 then
		return string.format("%dh%02dm%02ds", h, m, s)
	end
	return string.format("%02d:%02d", m, s)
end

local function postWebhookEmbed(embed, logLabel, forceSend, onResult)
	if not forceSend and not CONFIG.WebhookEnabled then
		return
	end
	local url = normalizeWebhookUrl(CONFIG.WebhookUrl)
	if url == "" or not string.match(url, "^https?://") then
		pushLog("Webhook URL trống hoặc không hợp lệ.")
		if onResult then onResult(false, "NO URL") end
		return
	end
	local req = getHttpRequestFunc()
	if not req then
		pushLog("Executor không hỗ trợ hàm HTTP request (request / http_request / syn.request).")
		if onResult then onResult(false, "NO HTTP") end
		return
	end

	local payloadOk, encodedBody = pcall(function()
		return HttpService:JSONEncode({
			username = "Sea King & Hydra Hop",
			embeds = { embed },
		})
	end)
	if not payloadOk then
		pushLog("Lỗi đóng gói JSON Webhook: " .. tostring(encodedBody))
		if onResult then onResult(false, "JSON ERR") end
		return
	end

	task.spawn(function()
		local ok, res = pcall(function()
			return req({
				Url = url,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = encodedBody,
			})
		end)
		if not ok then
			pushLog("Lỗi gửi Webhook: " .. tostring(res))
			if onResult then onResult(false, "ERR") end
			return
		end
		local code = typeof(res) == "table" and (res.StatusCode or res.status) or 0
		if code >= 200 and code < 300 then
			pushLog(string.format("Webhook đã gửi (%d): %s", code, tostring(logLabel)))
			if onResult then onResult(true, "OK " .. tostring(code)) end
		else
			local body = typeof(res) == "table" and tostring(res.Body or res.body or "") or ""
			pushLog(string.format("Webhook thất bại (HTTP %s): %s", tostring(code), body))
			if onResult then onResult(false, "HTTP " .. tostring(code)) end
		end
	end)
end

local function sendDiscordWebhook(itemName, category, amountText, forceSend, onResult)
	local embed = {
		title = "🎉 Rơi Vật Phẩm Mới!",
		color = 15911244,
		fields = {
			{ name = "Người chơi", value = tostring(LocalPlayer and LocalPlayer.Name or "Unknown"), inline = true },
			{ name = "Chế độ Boss", value = getActiveBossDisplayName(), inline = true },
			{ name = "Loại", value = tostring(category), inline = true },
			{ name = "Vật phẩm", value = tostring(itemName), inline = true },
			{ name = "Số lượng", value = tostring(amountText or "+1"), inline = true },
			{ name = "JobId", value = "`" .. tostring(game.JobId) .. "`", inline = false },
		},
		footer = { text = "TimeUp Boss Hop • " .. tostring(os.date("%H:%M:%S %d/%m/%Y")) },
	}
	postWebhookEmbed(embed, tostring(itemName) .. " (" .. tostring(amountText or "+1") .. ")", forceSend, onResult)
end

local function getCurrentServerTimeUpText()
	if not currentServerCreatedAt then
		local ok, servers = pcall(function()
			return GetServerListsRemote:InvokeServer(nil)
		end)
		if ok and typeof(servers) == "table" then
			for _, srv in ipairs(servers) do
				if typeof(srv) == "table" and srv.JobId == game.JobId and srv.CreatedAt then
					currentServerCreatedAt = srv.CreatedAt
					break
				end
			end
		end
	end
	if currentServerCreatedAt then
		local upSec = math.max(0, os.time() - currentServerCreatedAt)
		return string.format("%s (%ds)", formatMMSS(upSec), upSec)
	end
	return "Chưa rõ"
end

local lastSeenBossName = nil
local bossKillWebhookSent = false

local function notifyBossDefeated(bossName)
	if bossKillWebhookSent then
		return
	end
	bossKillWebhookSent = true
	markCurrentServerLooted()
	if not CONFIG.WebhookEnabled then
		return
	end
	task.spawn(function()
		local timeUpText = getCurrentServerTimeUpText()
		local embed = {
			title = "⚔️ Đã Hạ Boss Thành Công!",
			color = 5763719, -- Xanh lá
			fields = {
				{ name = "Người chơi", value = tostring(LocalPlayer and LocalPlayer.Name or "Unknown"), inline = true },
				{ name = "Boss", value = tostring(bossName or getActiveBossDisplayName()), inline = true },
				{ name = "TimeUp Server", value = timeUpText, inline = true },
				{ name = "JobId", value = "`" .. tostring(game.JobId) .. "`", inline = false },
			},
			footer = { text = "TimeUp Boss Hop • " .. tostring(os.date("%H:%M:%S %d/%m/%Y")) },
		}
		postWebhookEmbed(embed, "Hạ " .. tostring(bossName or getActiveBossDisplayName()) .. " | TimeUp: " .. timeUpText, false)
	end)
end

local function getActiveWindows()
	return CONFIG.BossMode == "HYDRA" and HYDRA_WINDOWS or SK_WINDOWS
end

local function parsePoseSeconds(text)
	if typeof(text) ~= "string" or text == "" then
		return nil
	end
	local lower = string.lower(text)
	if string.find(lower, "spawn", 1, true) or string.find(lower, "live", 1, true) or string.find(lower, "ready", 1, true) or string.find(lower, "unleash", 1, true) then
		return 0
	end
	local h = tonumber(string.match(lower, "(%d+)%s*h")) or 0
	local m = tonumber(string.match(lower, "(%d+)%s*m")) or 0
	local s = tonumber(string.match(lower, "(%d+)%s*s")) or 0
	if h > 0 or m > 0 or s > 0 then
		return h * 3600 + m * 60 + s
	end
	if string.match(lower, "^%s*0+%s*s%s*$") then
		return 0
	end
	local a, b, c = string.match(lower, "(%d+):(%d+):(%d+)")
	if a and b and c then
		return tonumber(a) * 3600 + tonumber(b) * 60 + tonumber(c)
	end
	local m2, s2 = string.match(lower, "(%d+):(%d+)")
	if m2 and s2 then
		return tonumber(m2) * 60 + tonumber(s2)
	end
	return nil
end

local function getPoseSeaInfo()
	local text = ReplicatedStorage:GetAttribute("SeaMonsterSpawnText")
	if not text or text == "" then
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local lbl = pg and pg:FindFirstChild("MainGui")
			and pg.MainGui:FindFirstChild("StarterFrame")
			and pg.MainGui.StarterFrame:FindFirstChild("LegacyPoseFrame")
			and pg.MainGui.StarterFrame.LegacyPoseFrame:FindFirstChild("SecondSea")
			and pg.MainGui.StarterFrame.LegacyPoseFrame.SecondSea:FindFirstChild("SKTimeLabel")
		if lbl and lbl:IsA("TextLabel") then
			text = lbl.Text
		end
	end
	local isHydra = ReplicatedStorage:GetAttribute("Hydra") == true
	local sec = parsePoseSeconds(text)
	return tostring(text or "--:--"), sec, isHydra
end

local function getChestPrimaryPart(chest)
	if chest:IsA("BasePart") then
		return chest
	elseif chest:IsA("Model") then
		return chest.PrimaryPart or chest:FindFirstChildWhichIsA("BasePart", true)
	end
	return chest:FindFirstChildWhichIsA("BasePart", true)
end

local function collectSingleChest(chest)
	if not chest or not chest.Parent then
		return false
	end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return false
	end

	local part = getChestPrimaryPart(chest)
	if part then
		-- TP dính vào rương để trigger Touch / ProximityPrompt
		hrp.CFrame = part.CFrame + Vector3.new(0, 2, 0)
		hrp.AssemblyLinearVelocity = Vector3.zero
	end

	-- 1. Thử ProximityPrompt
	local prompt = chest:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt and prompt.Enabled then
		if typeof(fireproximityprompt) == "function" then
			pcall(fireproximityprompt, prompt)
		else
			pcall(function()
				prompt:InputHoldBegin()
				task.wait((prompt.HoldDuration or 0) + 0.05)
				prompt:InputHoldEnd()
			end)
		end
	end

	-- 2. Thử TouchInterest / ClickDetector
	for _, desc in ipairs(chest:GetDescendants()) do
		if desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
			if typeof(firetouchinterest) == "function" then
				pcall(firetouchinterest, hrp, desc.Parent, 0)
				pcall(firetouchinterest, hrp, desc.Parent, 1)
			end
		elseif desc:IsA("ClickDetector") then
			if typeof(fireclickdetector) == "function" then
				pcall(fireclickdetector, desc)
			end
		end
	end

	return true
end

local function getActiveChests()
	local list = {}
	for _, chest in ipairs(CollectionService:GetTagged("ChestReward")) do
		if chest and chest.Parent and chest:IsDescendantOf(workspace) then
			table.insert(list, chest)
		end
	end
	return list
end

local function refreshInGameServerBrowser()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local refreshBtn = pg
		and pg:FindFirstChild("MainGui")
		and pg.MainGui:FindFirstChild("StarterFrame")
		and pg.MainGui.StarterFrame:FindFirstChild("ServerBrowserFrame")
		and pg.MainGui.StarterFrame.ServerBrowserFrame:FindFirstChild("MainFrame")
		and pg.MainGui.StarterFrame.ServerBrowserFrame.MainFrame:FindFirstChild("RefreshButton")

	if refreshBtn and typeof(firesignal) == "function" then
		pcall(firesignal, refreshBtn.MouseButton1Click)
	end
end

local function isBossSpawnedHere(mode)
	local containers = {}
	local seaMonster = workspace:FindFirstChild("SeaMonster")
	if seaMonster then table.insert(containers, seaMonster) end
	local monster = workspace:FindFirstChild("Monster")
	local monsterBoss = monster and monster:FindFirstChild("Boss")
	if monsterBoss then table.insert(containers, monsterBoss) end

	for _, container in ipairs(containers) do
		for _, child in ipairs(container:GetChildren()) do
			local lower = string.lower(child.Name)
			local matched = false
			if mode == "HYDRA" then
				matched = HYDRA_NAMES[child.Name] or (string.find(lower, "hydra", 1, true) ~= nil)
			else
				matched = SEAKING_NAMES[child.Name] or (string.find(lower, "seaking", 1, true) ~= nil and not string.find(lower, "hydra", 1, true))
			end
			if matched then
				local hum = child:FindFirstChildOfClass("Humanoid")
				if not hum or hum.Health > 0 then
					return true, child.Name, child
				end
			end
		end
	end
	return false, nil, nil
end

local function findToolByName(name)
	if typeof(name) ~= "string" or name == "" or name == "None" then
		return nil
	end
	local char = LocalPlayer.Character
	local bp = LocalPlayer:FindFirstChild("Backpack")
	if char then
		local t = char:FindFirstChild(name)
		if t and t:IsA("Tool") then return t end
	end
	if bp then
		local t = bp:FindFirstChild(name)
		if t and t:IsA("Tool") then return t end
	end
	-- Fallback so sánh không phân biệt hoa thường
	local lowerTarget = string.lower(name)
	for _, container in ipairs({ char, bp }) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") and string.lower(item.Name) == lowerTarget then
					return item
				end
			end
		end
	end
	return nil
end

local function getBestWeaponByStats()
	local ps = LocalPlayer:FindFirstChild("PlayerStats")
	if not ps then
		return nil, "N/A", 0
	end

	local meleeStat = ps:FindFirstChild("Melee") and tonumber(ps.Melee.Value) or 0
	local swordStat = ps:FindFirstChild("sword") and tonumber(ps.sword.Value) or (ps:FindFirstChild("Sword") and tonumber(ps.Sword.Value) or 0)
	local dfStat = ps:FindFirstChild("DF") and tonumber(ps.DF.Value) or 0

	local fsName = ps:FindFirstChild("FightingStyle") and tostring(ps.FightingStyle.Value) or ""
	local swName = ps:FindFirstChild("SwordName") and tostring(ps.SwordName.Value) or ""
	local dfName = ps:FindFirstChild("DFName") and tostring(ps.DFName.Value) or ""

	local candidates = {
		{ statName = "Melee", statVal = meleeStat, toolName = fsName },
		{ statName = "Sword", statVal = swordStat, toolName = swName },
		{ statName = "DF",    statVal = dfStat,    toolName = dfName },
	}
	table.sort(candidates, function(a, b)
		return a.statVal > b.statVal
	end)

	for _, c in ipairs(candidates) do
		local tool = findToolByName(c.toolName)
		if tool then
			return tool, c.statName, c.statVal
		end
	end

	-- Fallback nếu không khớp tên trong PlayerStats: lấy Tool đầu tiên có trong Character/Backpack
	local char = LocalPlayer.Character
	local bp = LocalPlayer:FindFirstChild("Backpack")
	for _, container in ipairs({ char, bp }) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") and not string.find(string.lower(item.Name), "pose", 1, true) then
					return item, "Fallback", 0
				end
			end
		end
	end
	return nil, "None", 0
end

local SKILL_KEYS = {
	Enum.KeyCode.Z,
	Enum.KeyCode.X,
	Enum.KeyCode.C,
	Enum.KeyCode.V,
	Enum.KeyCode.E,
}

local function pressSkillKey(keyCode)
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
		task.wait(0.04)
		VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
	end)
end

local function doNormalAttack(tool)
	if tool then
		pcall(function() tool:Activate() end)
	end
	pcall(function()
		local cam = workspace.CurrentCamera
		local cx = cam and (cam.ViewportSize.X * 0.5) or 0
		local cy = cam and (cam.ViewportSize.Y * 0.5) or 0
		VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
		task.wait(0.02)
		VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
	end)
end

local function matchWindow(uptime)
	for _, w in ipairs(getActiveWindows()) do
		if w.enabled then
			if uptime >= w.min and uptime <= w.max then
				return w
			end
		end
	end
	return nil
end

-- ===================== XÂY DỰNG UI =====================
local function getGuiParent()
	local ok, res = pcall(function() return CoreGui end)
	if ok and res then return res end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild("SeaKingHopUI")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SeaKingHopUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

-- Nút Icon nổi (khi execute sẽ hiện nút này, bấm vào để mở/đóng bảng chức năng)
local MiniIconBtn = Instance.new("TextButton")
MiniIconBtn.Name = "MiniIconBtn"
MiniIconBtn.Size = UDim2.fromOffset(46, 46)
MiniIconBtn.Position = UDim2.new(0, 14, 0, 110)
MiniIconBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
MiniIconBtn.BorderSizePixel = 0
MiniIconBtn.AutoButtonColor = true
MiniIconBtn.Font = Enum.Font.GothamBlack
MiniIconBtn.Text = "SK"
MiniIconBtn.TextColor3 = Color3.fromRGB(240, 248, 255)
MiniIconBtn.TextSize = 15
MiniIconBtn.Parent = ScreenGui
Instance.new("UICorner", MiniIconBtn).CornerRadius = UDim.new(0, 13)

local MiniIconStroke = Instance.new("UIStroke")
MiniIconStroke.Color = Color3.fromRGB(56, 224, 200)
MiniIconStroke.Thickness = 2.4
MiniIconStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MiniIconStroke.Parent = MiniIconBtn

local MiniIconGrad = Instance.new("UIGradient")
MiniIconGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 54, 70)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 20, 28)),
})
MiniIconGrad.Rotation = 90
MiniIconGrad.Parent = MiniIconBtn

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.fromOffset(390, 552)
MainFrame.Position = UDim2.new(0, 14, 0.5, -215)
MainFrame.BackgroundColor3 = Color3.fromRGB(19, 21, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local MainScale = Instance.new("UIScale")
MainScale.Scale = 0.78
MainScale.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(48, 53, 68)
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = Color3.fromRGB(24, 26, 35)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

local TitleCover = Instance.new("Frame")
TitleCover.Size = UDim2.new(1, 0, 0, 10)
TitleCover.Position = UDim2.new(0, 0, 1, -10)
TitleCover.BackgroundColor3 = Color3.fromRGB(24, 26, 35)
TitleCover.BorderSizePixel = 0
TitleCover.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -154, 1, 0)
TitleLabel.Position = UDim2.fromOffset(12, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "BOSS HOP (SK | HYDRA)"
TitleLabel.TextColor3 = Color3.fromRGB(242, 201, 76)
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local ChestBadgeBtn = Instance.new("TextButton")
ChestBadgeBtn.Size = UDim2.fromOffset(82, 22)
ChestBadgeBtn.Position = UDim2.new(1, -144, 0.5, -11)
ChestBadgeBtn.BackgroundColor3 = Color3.fromRGB(36, 86, 118)
ChestBadgeBtn.Font = Enum.Font.GothamBold
ChestBadgeBtn.Text = "Rương: " .. tostring(stats.totalChestsCollected)
ChestBadgeBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
ChestBadgeBtn.TextSize = 11
ChestBadgeBtn.Parent = TitleBar
Instance.new("UICorner", ChestBadgeBtn).CornerRadius = UDim.new(0, 6)

ChestBadgeBtn.MouseButton1Click:Connect(function()
	stats.totalChestsCollected = 0
	stats.chestsCollected = 0
	ChestBadgeBtn.Text = "Rương: 0"
	saveSettings()
end)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(24, 24)
MinBtn.Position = UDim2.new(1, -56, 0.5, -12)
MinBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
MinBtn.TextSize = 15
MinBtn.Parent = TitleBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(24, 24)
CloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
CloseBtn.BackgroundColor3 = Color3.fromRGB(185, 56, 56)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 12
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Dragging
do
	local dragging, dragStart, startPos = false, nil, nil
	TitleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- Content
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -18, 1, -44)
Content.Position = UDim2.fromOffset(9, 40)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- 1. Info / Status Card
local InfoBox = Instance.new("Frame")
InfoBox.Size = UDim2.new(1, 0, 0, 66)
InfoBox.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
InfoBox.BorderSizePixel = 0
InfoBox.Parent = Content
Instance.new("UICorner", InfoBox).CornerRadius = UDim.new(0, 8)

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -14, 1, -10)
InfoLabel.Position = UDim2.fromOffset(7, 5)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Font = Enum.Font.Code
InfoLabel.Text = "Đang khởi tạo..."
InfoLabel.TextColor3 = Color3.fromRGB(220, 226, 238)
InfoLabel.TextSize = 12
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.TextYAlignment = Enum.TextYAlignment.Top
InfoLabel.TextWrapped = true
InfoLabel.Parent = InfoBox

-- 2. Tabs Row (3 buttons: SEA KING | HYDRA | MỐC)
local TabsRow = Instance.new("Frame")
TabsRow.Size = UDim2.new(1, 0, 0, 30)
TabsRow.Position = UDim2.fromOffset(0, 72)
TabsRow.BackgroundTransparency = 1
TabsRow.Parent = Content

local function makeTabBtn(xScale, wScale, text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(wScale, -4, 1, 0)
	b.Position = UDim2.new(xScale, 2, 0, 0)
	b.BackgroundColor3 = Color3.fromRGB(38, 42, 54)
	b.Font = Enum.Font.GothamBold
	b.Text = text
	b.TextColor3 = Color3.fromRGB(235, 240, 250)
	b.TextSize = 11
	b.Parent = TabsRow
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	return b
end

local TabSKBtn = makeTabBtn(0.00, 0.34, "[x] SEA KING")
local TabHydraBtn = makeTabBtn(0.34, 0.33, "HYDRA")
local TabWindowsBtn = makeTabBtn(0.67, 0.33, "MỐC (16/16)")

-- Panels container
local MainPanel = Instance.new("Frame")
MainPanel.Size = UDim2.new(1, 0, 1, -108)
MainPanel.Position = UDim2.fromOffset(0, 108)
MainPanel.BackgroundTransparency = 1
MainPanel.Parent = Content

local WindowsPanel = Instance.new("Frame")
WindowsPanel.Size = UDim2.new(1, 0, 1, -108)
WindowsPanel.Position = UDim2.fromOffset(0, 108)
WindowsPanel.BackgroundTransparency = 1
WindowsPanel.Visible = false
WindowsPanel.Parent = Content

-- ===================== MAIN PANEL (ZxT Stack) =====================
local function makeFullBtn(y, h, color, text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, h)
	b.Position = UDim2.fromOffset(0, y)
	b.BackgroundColor3 = color
	b.Font = Enum.Font.GothamBold
	b.Text = text
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 12
	b.Parent = MainPanel
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

local HopToggleBtn = makeFullBtn(0, 34, Color3.fromRGB(27, 122, 75), "AUTO HOP SEA KING: OFF")
local AutoAttackBtn = makeFullBtn(40, 30, Color3.fromRGB(178, 56, 44), "AUTO ĐÁNH BOSS + SKILL: ON")
local HoldBtn = makeFullBtn(76, 30, Color3.fromRGB(168, 110, 21), "Boss LIVE / <= 2p: GIỮ SV (ON)")

local HalfRow = Instance.new("Frame")
HalfRow.Size = UDim2.new(1, 0, 0, 30)
HalfRow.Position = UDim2.fromOffset(0, 112)
HalfRow.BackgroundTransparency = 1
HalfRow.Parent = MainPanel

local AutoChestBtn = Instance.new("TextButton")
AutoChestBtn.Size = UDim2.new(0.5, -3, 1, 0)
AutoChestBtn.BackgroundColor3 = Color3.fromRGB(27, 123, 158)
AutoChestBtn.Font = Enum.Font.GothamBold
AutoChestBtn.Text = "AUTO NHẶT RƯƠNG: ON"
AutoChestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoChestBtn.TextSize = 11
AutoChestBtn.Parent = HalfRow
Instance.new("UICorner", AutoChestBtn).CornerRadius = UDim.new(0, 7)

local SkipFullBtn = Instance.new("TextButton")
SkipFullBtn.Size = UDim2.new(0.5, -3, 1, 0)
SkipFullBtn.Position = UDim2.new(0.5, 3, 0, 0)
SkipFullBtn.BackgroundColor3 = Color3.fromRGB(70, 74, 88)
SkipFullBtn.Font = Enum.Font.GothamBold
SkipFullBtn.Text = "SKIP FULL: ON"
SkipFullBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SkipFullBtn.TextSize = 11
SkipFullBtn.Parent = HalfRow
Instance.new("UICorner", SkipFullBtn).CornerRadius = UDim.new(0, 7)

local HalfRow2 = Instance.new("Frame")
HalfRow2.Size = UDim2.new(1, 0, 0, 28)
HalfRow2.Position = UDim2.fromOffset(0, 148)
HalfRow2.BackgroundTransparency = 1
HalfRow2.Parent = MainPanel

local NewestBtn = Instance.new("TextButton")
NewestBtn.Size = UDim2.new(0.5, -3, 1, 0)
NewestBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
NewestBtn.Font = Enum.Font.GothamBold
NewestBtn.Text = "ƯU TIÊN SV MỚI: OFF"
NewestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NewestBtn.TextSize = 11
NewestBtn.Parent = HalfRow2
Instance.new("UICorner", NewestBtn).CornerRadius = UDim.new(0, 7)

local RegionBtn = Instance.new("TextButton")
RegionBtn.Size = UDim2.new(0.5, -3, 1, 0)
RegionBtn.Position = UDim2.new(0.5, 3, 0, 0)
RegionBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
RegionBtn.Font = Enum.Font.GothamBold
RegionBtn.Text = "REGION: ALL"
RegionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RegionBtn.TextSize = 11
RegionBtn.Parent = HalfRow2
Instance.new("UICorner", RegionBtn).CornerRadius = UDim.new(0, 7)

local function makeStepper(y, textColor)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 30)
	row.Position = UDim2.fromOffset(0, y)
	row.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
	row.Parent = MainPanel
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

	local minus = Instance.new("TextButton")
	minus.Size = UDim2.fromOffset(36, 24)
	minus.Position = UDim2.fromOffset(4, 3)
	minus.BackgroundColor3 = Color3.fromRGB(46, 51, 64)
	minus.Font = Enum.Font.GothamBold
	minus.Text = "-"
	minus.TextColor3 = Color3.fromRGB(255, 255, 255)
	minus.TextSize = 14
	minus.Parent = row
	Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 5)

	local plus = Instance.new("TextButton")
	plus.Size = UDim2.fromOffset(36, 24)
	plus.Position = UDim2.new(1, -40, 0, 3)
	plus.BackgroundColor3 = Color3.fromRGB(46, 51, 64)
	plus.Font = Enum.Font.GothamBold
	plus.Text = "+"
	plus.TextColor3 = Color3.fromRGB(255, 255, 255)
	plus.TextSize = 14
	plus.Parent = row
	Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 5)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -88, 1, 0)
	lbl.Position = UDim2.fromOffset(44, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextColor3 = textColor
	lbl.TextSize = 11
	lbl.Parent = row

	return minus, lbl, plus
end

local LeadMinus, LeadLabel, LeadPlus = makeStepper(182, Color3.fromRGB(242, 201, 76))
local RetryMinus, RetryLabel, RetryPlus = makeStepper(218, Color3.fromRGB(220, 226, 238))

local BottomRow = Instance.new("Frame")
BottomRow.Size = UDim2.new(1, 0, 0, 32)
BottomRow.Position = UDim2.fromOffset(0, 254)
BottomRow.BackgroundTransparency = 1
BottomRow.Parent = MainPanel

local CopyLogBtn = Instance.new("TextButton")
CopyLogBtn.Size = UDim2.new(0.36, -3, 1, 0)
CopyLogBtn.BackgroundColor3 = Color3.fromRGB(75, 67, 138)
CopyLogBtn.Font = Enum.Font.GothamBold
CopyLogBtn.Text = "COPY LOG"
CopyLogBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CopyLogBtn.TextSize = 11
CopyLogBtn.Parent = BottomRow
Instance.new("UICorner", CopyLogBtn).CornerRadius = UDim.new(0, 7)

local ClearBLBtn = Instance.new("TextButton")
ClearBLBtn.Size = UDim2.new(0.64, -3, 1, 0)
ClearBLBtn.Position = UDim2.new(0.36, 3, 0, 0)
ClearBLBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
ClearBLBtn.Font = Enum.Font.Gotham
ClearBLBtn.Text = "Tự xóa SV (15s): 00:15"
ClearBLBtn.TextColor3 = Color3.fromRGB(210, 216, 228)
ClearBLBtn.TextSize = 11
ClearBLBtn.Parent = BottomRow
Instance.new("UICorner", ClearBLBtn).CornerRadius = UDim.new(0, 7)

-- Webhook Row (y = 292)
local WebhookRow = Instance.new("Frame")
WebhookRow.Size = UDim2.new(1, 0, 0, 30)
WebhookRow.Position = UDim2.fromOffset(0, 292)
WebhookRow.BackgroundTransparency = 1
WebhookRow.Parent = MainPanel

local WebhookBox = Instance.new("TextBox")
WebhookBox.Size = UDim2.new(0.58, -4, 1, 0)
WebhookBox.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
WebhookBox.Font = Enum.Font.Gotham
WebhookBox.Text = CONFIG.WebhookUrl
WebhookBox.PlaceholderText = "Dán Discord Webhook URL..."
WebhookBox.TextColor3 = Color3.fromRGB(235, 240, 250)
WebhookBox.PlaceholderColor3 = Color3.fromRGB(130, 138, 155)
WebhookBox.TextSize = 11
WebhookBox.TextTruncate = Enum.TextTruncate.AtEnd
WebhookBox.ClearTextOnFocus = false
WebhookBox.Parent = WebhookRow
Instance.new("UICorner", WebhookBox).CornerRadius = UDim.new(0, 6)

local WebhookToggleBtn = Instance.new("TextButton")
WebhookToggleBtn.Size = UDim2.new(0.24, -4, 1, 0)
WebhookToggleBtn.Position = UDim2.new(0.58, 2, 0, 0)
WebhookToggleBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
WebhookToggleBtn.Font = Enum.Font.GothamBold
WebhookToggleBtn.Text = "WH: OFF"
WebhookToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
WebhookToggleBtn.TextSize = 11
WebhookToggleBtn.Parent = WebhookRow
Instance.new("UICorner", WebhookToggleBtn).CornerRadius = UDim.new(0, 6)

local WebhookTestBtn = Instance.new("TextButton")
WebhookTestBtn.Size = UDim2.new(0.18, 0, 1, 0)
WebhookTestBtn.Position = UDim2.new(0.82, 2, 0, 0)
WebhookTestBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
WebhookTestBtn.Font = Enum.Font.GothamBold
WebhookTestBtn.Text = "TEST"
WebhookTestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
WebhookTestBtn.TextSize = 11
WebhookTestBtn.Parent = WebhookRow
Instance.new("UICorner", WebhookTestBtn).CornerRadius = UDim.new(0, 6)

-- Skill Toggle Row (y = 328)
local SkillRow = Instance.new("Frame")
SkillRow.Size = UDim2.new(1, 0, 0, 28)
SkillRow.Position = UDim2.fromOffset(0, 328)
SkillRow.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
SkillRow.Parent = MainPanel
Instance.new("UICorner", SkillRow).CornerRadius = UDim.new(0, 6)

local SkillTitle = Instance.new("TextLabel")
SkillTitle.Size = UDim2.fromOffset(58, 28)
SkillTitle.Position = UDim2.fromOffset(8, 0)
SkillTitle.BackgroundTransparency = 1
SkillTitle.Font = Enum.Font.GothamBold
SkillTitle.Text = "Chiêu:"
SkillTitle.TextColor3 = Color3.fromRGB(220, 226, 238)
SkillTitle.TextSize = 11
SkillTitle.TextXAlignment = Enum.TextXAlignment.Left
SkillTitle.Parent = SkillRow

local skillToggleBtns = {}
local SKILL_NAMES_ORDER = { "Z", "X", "C", "V", "E" }
for i, sName in ipairs(SKILL_NAMES_ORDER) do
	local sb = Instance.new("TextButton")
	sb.Size = UDim2.new(0, 54, 0, 22)
	sb.Position = UDim2.fromOffset(66 + (i - 1) * 60, 3)
	sb.Font = Enum.Font.GothamBold
	sb.Text = sName
	sb.TextColor3 = Color3.fromRGB(255, 255, 255)
	sb.TextSize = 11
	sb.Parent = SkillRow
	Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 5)
	skillToggleBtns[sName] = sb
end

-- ===================== WINDOWS PANEL (SK / HYDRA) =====================
local WinTop = Instance.new("Frame")
WinTop.Size = UDim2.new(1, 0, 0, 26)
WinTop.BackgroundTransparency = 1
WinTop.Parent = WindowsPanel

local WinAllOn = Instance.new("TextButton")
WinAllOn.Size = UDim2.new(0.5, -3, 1, 0)
WinAllOn.BackgroundColor3 = Color3.fromRGB(38, 120, 82)
WinAllOn.Font = Enum.Font.GothamBold
WinAllOn.Text = "CHỌN TẤT CẢ"
WinAllOn.TextColor3 = Color3.fromRGB(255, 255, 255)
WinAllOn.TextSize = 11
WinAllOn.Parent = WinTop
Instance.new("UICorner", WinAllOn).CornerRadius = UDim.new(0, 6)

local WinAllOff = Instance.new("TextButton")
WinAllOff.Size = UDim2.new(0.5, -3, 1, 0)
WinAllOff.Position = UDim2.new(0.5, 3, 0, 0)
WinAllOff.BackgroundColor3 = Color3.fromRGB(130, 58, 58)
WinAllOff.Font = Enum.Font.GothamBold
WinAllOff.Text = "BỎ CHỌN TẤT CẢ"
WinAllOff.TextColor3 = Color3.fromRGB(255, 255, 255)
WinAllOff.TextSize = 11
WinAllOff.Parent = WinTop
Instance.new("UICorner", WinAllOff).CornerRadius = UDim.new(0, 6)

local WinScroll = Instance.new("ScrollingFrame")
WinScroll.Size = UDim2.new(1, 0, 1, -32)
WinScroll.Position = UDim2.fromOffset(0, 32)
WinScroll.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
WinScroll.BorderSizePixel = 0
WinScroll.ScrollBarThickness = 4
WinScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
WinScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
WinScroll.Parent = WindowsPanel
Instance.new("UICorner", WinScroll).CornerRadius = UDim.new(0, 8)

local WinGrid = Instance.new("UIGridLayout")
WinGrid.CellSize = UDim2.new(0.5, -6, 0, 28)
WinGrid.CellPadding = UDim2.fromOffset(4, 4)
WinGrid.SortOrder = Enum.SortOrder.LayoutOrder
WinGrid.Parent = WinScroll

local WinPad = Instance.new("UIPadding")
WinPad.PaddingTop = UDim.new(0, 5)
WinPad.PaddingLeft = UDim.new(0, 5)
WinPad.PaddingRight = UDim.new(0, 5)
WinPad.PaddingBottom = UDim.new(0, 5)
WinPad.Parent = WinScroll

local function updateWindowsTabCount()
	local list = getActiveWindows()
	local cnt = 0
	for _, w in ipairs(list) do
		if w.enabled then cnt = cnt + 1 end
	end
	TabWindowsBtn.Text = string.format("MỐC (%d/%d)", cnt, #list)
end

local function rebuildWindowsGrid()
	for _, child in ipairs(WinScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local list = getActiveWindows()
	for i, w in ipairs(list) do
		local item = Instance.new("TextButton")
		item.LayoutOrder = i
		item.Font = Enum.Font.GothamSemibold
		item.TextSize = 11
		item.TextColor3 = Color3.fromRGB(240, 244, 255)
		item.Parent = WinScroll
		Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)

		local function sync()
			item.Text = string.format("%s | %d - %ds", w.label, w.min, w.max)
			item.BackgroundColor3 = w.enabled and Color3.fromRGB(32, 118, 78) or Color3.fromRGB(45, 49, 60)
		end
		sync()

		item.MouseButton1Click:Connect(function()
			w.enabled = not w.enabled
			sync()
			updateWindowsTabCount()
			saveSettings()
		end)
	end
	updateWindowsTabCount()
end

WinAllOn.MouseButton1Click:Connect(function()
	for _, w in ipairs(getActiveWindows()) do
		w.enabled = true
	end
	rebuildWindowsGrid()
	saveSettings()
end)

WinAllOff.MouseButton1Click:Connect(function()
	for _, w in ipairs(getActiveWindows()) do
		w.enabled = false
	end
	rebuildWindowsGrid()
	saveSettings()
end)

-- ===================== ĐỒNG BỘ UI =====================
local showWindowsPage = false

local function syncAllControls()
	local isHydraMode = (CONFIG.BossMode == "HYDRA")
	local bossUpper = isHydraMode and "HYDRA" or "SEA KING"

	TabSKBtn.Text = (not isHydraMode and not showWindowsPage) and "[x] SEA KING" or "SEA KING"
	TabHydraBtn.Text = (isHydraMode and not showWindowsPage) and "[x] HYDRA" or "HYDRA"

	TabSKBtn.BackgroundColor3 = (not isHydraMode and not showWindowsPage) and Color3.fromRGB(32, 114, 178) or Color3.fromRGB(38, 42, 54)
	TabHydraBtn.BackgroundColor3 = (isHydraMode and not showWindowsPage) and Color3.fromRGB(32, 114, 178) or Color3.fromRGB(38, 42, 54)
	TabWindowsBtn.BackgroundColor3 = showWindowsPage and Color3.fromRGB(32, 114, 178) or Color3.fromRGB(38, 42, 54)

	MainPanel.Visible = not showWindowsPage
	WindowsPanel.Visible = showWindowsPage

	HopToggleBtn.Text = string.format("AUTO HOP %s: %s", bossUpper, isRunning and "ON" or "OFF")
	HopToggleBtn.BackgroundColor3 = isRunning and Color3.fromRGB(27, 122, 75) or Color3.fromRGB(52, 58, 72)

	AutoAttackBtn.Text = string.format("AUTO ĐÁNH %s + SKILL: %s", bossUpper, CONFIG.AutoAttackBoss and "ON" or "OFF")
	AutoAttackBtn.BackgroundColor3 = CONFIG.AutoAttackBoss and Color3.fromRGB(178, 56, 44) or Color3.fromRGB(64, 68, 82)

	SkipFullBtn.Text = "SKIP FULL: " .. (CONFIG.SkipFullServer and "ON" or "OFF")
	SkipFullBtn.BackgroundColor3 = CONFIG.SkipFullServer and Color3.fromRGB(76, 98, 145) or Color3.fromRGB(48, 54, 68)

	HoldBtn.Text = string.format("Boss LIVE / <= %dp: GIỮ SV (%s)", CONFIG.LeadMinutes, CONFIG.HoldIfBossOrSoon and "ON" or "OFF")
	HoldBtn.BackgroundColor3 = CONFIG.HoldIfBossOrSoon and Color3.fromRGB(168, 110, 21) or Color3.fromRGB(64, 68, 82)

	AutoChestBtn.Text = "AUTO NHẶT RƯƠNG: " .. (CONFIG.AutoCollectChest and "ON" or "OFF")
	AutoChestBtn.BackgroundColor3 = CONFIG.AutoCollectChest and Color3.fromRGB(27, 123, 158) or Color3.fromRGB(48, 54, 68)

	NewestBtn.Text = "ƯU TIÊN SV MỚI: " .. (CONFIG.PreferNewestInWindow and "ON" or "OFF")
	NewestBtn.BackgroundColor3 = CONFIG.PreferNewestInWindow and Color3.fromRGB(27, 123, 158) or Color3.fromRGB(48, 54, 68)

	RegionBtn.Text = "REGION: " .. CONFIG.RegionFilter
	WebhookToggleBtn.Text = "WH: " .. (CONFIG.WebhookEnabled and "ON" or "OFF")
	WebhookToggleBtn.BackgroundColor3 = CONFIG.WebhookEnabled and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(48, 54, 68)
	for _, sName in ipairs(SKILL_NAMES_ORDER) do
		local sb = skillToggleBtns[sName]
		if sb then
			local on = CONFIG.SkillEnabled[sName] ~= false
			sb.Text = sName .. (on and ": ON" or ": OFF")
			sb.BackgroundColor3 = on and Color3.fromRGB(46, 138, 92) or Color3.fromRGB(64, 68, 82)
		end
	end
	LeadLabel.Text = string.format("Chờ Boss sắp ra: <= %dp (0-20p)", CONFIG.LeadMinutes)
	RetryLabel.Text = string.format("Thử Join lại SV Full: %dx (Cố định 0.5s)", CONFIG.RetryFullCount)
	updateWindowsTabCount()
	saveSettings()
end

local function updateInfoBox()
	local bossAlive, bossName = isBossSpawnedHere(CONFIG.BossMode)
	if bossAlive then
		seenBossAliveInServer = true
		lastSeenBossName = bossName
		bossKillWebhookSent = false
		bossDiedAt = nil
		chestLootDone = false
		firstChestLootedAt = nil
		hadChestInServer = false
		poseWaitUntil = 0
	elseif seenBossAliveInServer and not bossDiedAt then
		bossDiedAt = os.clock()
		pushLog("Boss vừa chết! Cho 15s để nhặt rương...")
		notifyBossDefeated(lastSeenBossName)
	end
	local bossText = bossAlive and ("ĐANG CÓ (" .. tostring(bossName) .. ")") or "CHƯA CÓ"
	local poseText, poseSec, isHydraPose = getPoseSeaInfo()
	local poseMatchesMode = (CONFIG.BossMode == "HYDRA" and isHydraPose) or (CONFIG.BossMode == "SEAKING" and not isHydraPose)
	if poseMatchesMode and poseSec then
		if poseSec > 60 then
			if lastPoseMatched and lastPoseSec and lastPoseSec <= 15 and not bossAlive and not bossDiedAt and not chestLootDone and not hadChestInServer and not poseWaitTriggeredForCycle then
				poseWaitUntil = os.clock() + SPAWN_WAIT_AFTER_POSE
				poseWaitTriggeredForCycle = true
				pushLog("Pose vừa đếm ngược xong! Chờ 5s cho boss ra...")
			elseif poseSec > 120 then
				poseWaitTriggeredForCycle = false
			end
		elseif poseSec == 0 and not bossAlive and not bossDiedAt and not chestLootDone and not hadChestInServer and not poseWaitTriggeredForCycle then
			poseWaitUntil = os.clock() + SPAWN_WAIT_AFTER_POSE
			poseWaitTriggeredForCycle = true
			pushLog("Pose vừa chuyển UNLEASHED/0s! Chờ 5s cho boss ra...")
		end
		lastPoseSec = poseSec
		lastPoseMatched = true
	else
		lastPoseMatched = false
	end
	local seaDisplay = isHydraPose and (poseText .. " [Hydra]") or poseText

	if ChestBadgeBtn and ChestBadgeBtn.Parent then
		ChestBadgeBtn.Text = "Rương: " .. tostring(stats.totalChestsCollected)
	end

	InfoLabel.Text = string.format(
		"%s: %s | Sea: %s\nTrạng thái: %s\nQuét SV: %d | Đúng giờ: %d | Rương: %d (Tổng: %d) [%s] | Hop: %s",
		getActiveBossDisplayName(),
		bossText,
		seaDisplay,
		stats.statusText,
		stats.scanned,
		stats.matched,
		stats.chestsCollected,
		stats.totalChestsCollected,
		stats.chestStatus,
		stats.targetText
	)
end

local initOk, initErr = pcall(function()
	rebuildWindowsGrid()
	syncAllControls()
	updateInfoBox()
end)
if not initOk then
	InfoLabel.Text = "Lỗi khởi tạo UI: " .. tostring(initErr)
	warn("[BossHop] Init UI error:", initErr)
end

-- Tab clicks
TabSKBtn.MouseButton1Click:Connect(function()
	CONFIG.BossMode = "SEAKING"
	showWindowsPage = false
	rebuildWindowsGrid()
	syncAllControls()
	updateInfoBox()
end)

TabHydraBtn.MouseButton1Click:Connect(function()
	CONFIG.BossMode = "HYDRA"
	showWindowsPage = false
	rebuildWindowsGrid()
	syncAllControls()
	updateInfoBox()
end)

TabWindowsBtn.MouseButton1Click:Connect(function()
	showWindowsPage = not showWindowsPage
	if showWindowsPage then
		rebuildWindowsGrid()
	end
	syncAllControls()
end)

-- Button events
HopToggleBtn.MouseButton1Click:Connect(function()
	isRunning = not isRunning
	CONFIG.AutoStart = isRunning
	stats.statusText = isRunning and ("Đang chạy Auto Hop " .. getActiveBossDisplayName() .. "...") or "Đã tạm dừng"
	syncAllControls()
	updateInfoBox()
end)

AutoAttackBtn.MouseButton1Click:Connect(function()
	CONFIG.AutoAttackBoss = not CONFIG.AutoAttackBoss
	syncAllControls()
end)

SkipFullBtn.MouseButton1Click:Connect(function()
	CONFIG.SkipFullServer = not CONFIG.SkipFullServer
	syncAllControls()
end)

HoldBtn.MouseButton1Click:Connect(function()
	CONFIG.HoldIfBossOrSoon = not CONFIG.HoldIfBossOrSoon
	syncAllControls()
end)

AutoChestBtn.MouseButton1Click:Connect(function()
	CONFIG.AutoCollectChest = not CONFIG.AutoCollectChest
	syncAllControls()
end)

NewestBtn.MouseButton1Click:Connect(function()
	CONFIG.PreferNewestInWindow = not CONFIG.PreferNewestInWindow
	syncAllControls()
end)

local regionIdx = table.find(REGIONS, CONFIG.RegionFilter) or 1
RegionBtn.MouseButton1Click:Connect(function()
	regionIdx = (regionIdx % #REGIONS) + 1
	CONFIG.RegionFilter = REGIONS[regionIdx]
	syncAllControls()
end)

LeadMinus.MouseButton1Click:Connect(function()
	CONFIG.LeadMinutes = math.max(0, CONFIG.LeadMinutes - 1)
	syncAllControls()
end)
LeadPlus.MouseButton1Click:Connect(function()
	CONFIG.LeadMinutes = math.min(20, CONFIG.LeadMinutes + 1)
	syncAllControls()
end)

RetryMinus.MouseButton1Click:Connect(function()
	CONFIG.RetryFullCount = math.max(1, CONFIG.RetryFullCount - 1)
	syncAllControls()
end)
RetryPlus.MouseButton1Click:Connect(function()
	CONFIG.RetryFullCount = math.min(10, CONFIG.RetryFullCount + 1)
	syncAllControls()
end)

CopyLogBtn.MouseButton1Click:Connect(function()
	local fullLog = table.concat(logBuffer, "\n")
	if typeof(setclipboard) == "function" then
		pcall(setclipboard, fullLog)
		CopyLogBtn.Text = "ĐÃ COPY!"
	else
		print("=== BOSS HOP LOG ===\n" .. fullLog)
		CopyLogBtn.Text = "IN RA F9!"
	end
	task.delay(1.5, function()
		if CopyLogBtn and CopyLogBtn.Parent then
			CopyLogBtn.Text = "COPY LOG"
		end
	end)
end)

ClearBLBtn.MouseButton1Click:Connect(function()
	table.clear(blacklistedJobs)
	blacklistedJobs[game.JobId] = true
	stats.blacklistCountdown = CONFIG.BlacklistResetSec
	pushLog("Đã xóa danh sách server blacklist thủ công.")
end)

WebhookBox:GetPropertyChangedSignal("Text"):Connect(function()
	CONFIG.WebhookUrl = normalizeWebhookUrl(WebhookBox.Text)
end)

WebhookBox.FocusLost:Connect(function()
	CONFIG.WebhookUrl = normalizeWebhookUrl(WebhookBox.Text)
	WebhookBox.Text = CONFIG.WebhookUrl
	saveSettings()
end)

WebhookToggleBtn.MouseButton1Click:Connect(function()
	CONFIG.WebhookUrl = normalizeWebhookUrl(WebhookBox.Text)
	CONFIG.WebhookEnabled = not CONFIG.WebhookEnabled
	syncAllControls()
end)

WebhookTestBtn.MouseButton1Click:Connect(function()
	CONFIG.WebhookUrl = normalizeWebhookUrl(WebhookBox.Text)
	WebhookBox.Text = CONFIG.WebhookUrl
	saveSettings()
	WebhookTestBtn.Text = "..."
	sendDiscordWebhook("Test Drop Item", "Test Webhook", "+1", true, function(ok, label)
		if WebhookTestBtn and WebhookTestBtn.Parent then
			WebhookTestBtn.Text = label or (ok and "OK" or "LỖI")
			task.delay(2, function()
				if WebhookTestBtn and WebhookTestBtn.Parent then
					WebhookTestBtn.Text = "TEST"
				end
			end)
		end
	end)
end)

for _, sName in ipairs(SKILL_NAMES_ORDER) do
	local sb = skillToggleBtns[sName]
	if sb then
		sb.MouseButton1Click:Connect(function()
			CONFIG.SkillEnabled[sName] = not (CONFIG.SkillEnabled[sName] ~= false)
			syncAllControls()
		end)
	end
end

-- Kéo thả & bấm nút Icon nổi để mở/đóng bảng chức năng
do
	local draggingIcon = false
	local iconMoved = false
	local iconDragStart, iconStartPos = nil, nil
	MiniIconBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingIcon = true
			iconMoved = false
			iconDragStart = input.Position
			iconStartPos = MiniIconBtn.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if draggingIcon and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - iconDragStart
			if delta.Magnitude > 5 then
				iconMoved = true
			end
			MiniIconBtn.Position = UDim2.new(iconStartPos.X.Scale, iconStartPos.X.Offset + delta.X, iconStartPos.Y.Scale, iconStartPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if draggingIcon and not iconMoved then
				MainFrame.Visible = not MainFrame.Visible
			end
			draggingIcon = false
		end
	end)
end

-- Minimize / Close / Hotkey
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	Content.Visible = not minimized
	MainFrame.Size = minimized and UDim2.fromOffset(390, 36) or UDim2.fromOffset(390, 552)
	MinBtn.Text = minimized and "+" or "-"
end)

CloseBtn.MouseButton1Click:Connect(function()
	isRunning = false
	isDestroyed = true
	ScreenGui:Destroy()
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and not isDestroyed and input.KeyCode == CONFIG.ToggleKey then
		MainFrame.Visible = not MainFrame.Visible
	end
end)

-- ===================== LOGIC HOP SERVER =====================
local pendingRetryAttempt = 0
local pendingTargetServer = nil
local lastCandidatesList = {}
local lastCandidateIndex = 1
local findAndHop
local checkHoldCondition

local function tryNextServerImmediately(delaySec)
	task.delay(delaySec or 0.05, function()
		if isDestroyed or not isRunning or isTeleporting then
			return
		end
		local holdNow, holdReasonNow = checkHoldCondition(CONFIG.BossMode)
		if holdNow then
			stats.statusText = holdReasonNow
			stats.targetText = "SV hiện tại"
			updateInfoBox()
			return
		end
		while lastCandidateIndex <= #lastCandidatesList do
			local nextTarget = lastCandidatesList[lastCandidateIndex]
			lastCandidateIndex = lastCandidateIndex + 1
			local srv = nextTarget and nextTarget.server
			local curUptime = (srv and srv.CreatedAt) and (os.time() - srv.CreatedAt) or nil
			local curWin = curUptime and matchWindow(curUptime) or nil
			if srv and typeof(srv.JobId) == "string" and not isJobBlocked(srv.JobId) and curWin then
				lastJoiningJobId = srv.JobId
				pendingTargetServer = srv
				pendingRetryAttempt = 0
				isTeleporting = true
				stats.statusText = string.format("Đổi sang SV khác: %s (%s/%s)...", curWin.label, tostring(srv.PlayerCount or "?"), tostring(srv.MaxPlayers or Players.MaxPlayers))
				stats.targetText = string.format("%s | %s (%s)", curWin.label, tostring(srv.Name or "SV"), formatMMSS(curUptime))
				updateInfoBox()
				pushLog("Đổi ngay sang SV khác: " .. tostring(srv.Name or srv.JobId))
				local tpOk = pcall(function()
					TeleportService:TeleportToPlaceInstance(srv.PlaceId or game.PlaceId, srv.JobId, LocalPlayer)
				end)
				if not tpOk then
					isTeleporting = false
					blacklistedJobs[srv.JobId] = true
				else
					return
				end
			end
		end
		-- Hết danh sách tạm -> quét lại ngay
		task.spawn(findAndHop)
	end)
end

TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
	if player ~= LocalPlayer or isDestroyed then return end
	isTeleporting = false

	if teleportResult == Enum.TeleportResult.GameFull and pendingTargetServer and pendingRetryAttempt < CONFIG.RetryFullCount then
		pendingRetryAttempt = pendingRetryAttempt + 1
		stats.statusText = string.format("Join FULL [Thử %d/%d] (%s)...", pendingRetryAttempt, CONFIG.RetryFullCount, tostring(pendingTargetServer.Name or "SV"))
		updateInfoBox()
		task.delay(CONFIG.RetryFullDelay, function()
			if not isDestroyed and isRunning and pendingTargetServer then
				isTeleporting = true
				pcall(function()
					TeleportService:TeleportToPlaceInstance(pendingTargetServer.PlaceId or game.PlaceId, pendingTargetServer.JobId, LocalPlayer)
				end)
			end
		end)
		return
	end

	if lastJoiningJobId then
		blacklistedJobs[lastJoiningJobId] = true
	end
	pendingTargetServer = nil
	pendingRetryAttempt = 0
	stats.statusText = string.format("TP lỗi (%s) -> Đổi SV khác...", tostring(teleportResult.Name))
	pushLog("TeleportInitFailed: " .. tostring(teleportResult.Name) .. " - " .. tostring(errorMessage) .. " -> Đổi SV khác ngay")
	updateInfoBox()

	if isRunning then
		local waitSec = (teleportResult == Enum.TeleportResult.Flooded) and 0.6 or 0.05
		tryNextServerImmediately(waitSec)
	end
end)

function checkHoldCondition(mode)
	local bossAlive, bossName = isBossSpawnedHere(mode)
	if bossAlive then
		seenBossAliveInServer = true
		lastSeenBossName = bossName
		bossKillWebhookSent = false
		bossDiedAt = nil
		chestLootDone = false
		firstChestLootedAt = nil
		hadChestInServer = false
		poseWaitUntil = 0
		if CONFIG.HoldIfBossOrSoon then
			return true, "Giữ SV: đang có " .. tostring(bossName) .. " (chờ đánh & nhặt rương)"
		end
	elseif seenBossAliveInServer and not bossDiedAt then
		bossDiedAt = os.clock()
		pushLog("Boss vừa chết! Cho 15s để nhặt rương...")
		notifyBossDefeated(lastSeenBossName)
	end

	-- 1. Vừa đếm ngược Pose xong -> đợi 5s cho boss ra (chỉ khi chưa đánh boss / chưa nhặt rương xong)
	if CONFIG.HoldIfBossOrSoon and not bossDiedAt and not chestLootDone and not hadChestInServer and os.clock() < poseWaitUntil then
		local remain = poseWaitUntil - os.clock()
		return true, string.format("Đếm ngược xong! Chờ boss ra (%.1fs)...", remain)
	end

	-- 2. Sau khi boss chết -> cho 15s để chờ rương rơi & nhặt rương, hết 15s thì hop tiếp
	if bossDiedAt and not chestLootDone then
		local waited = os.clock() - bossDiedAt
		if waited < POST_BOSS_HOP_DELAY then
			local remain = POST_BOSS_HOP_DELAY - waited
			stats.chestStatus = string.format("Nhặt & Hop sau %.1fs", remain)
			return true, string.format("Boss đã chết! Nhặt rương & hop sau %.1fs...", remain)
		else
			chestLootDone = true
			seenBossAliveInServer = false
			bossDiedAt = nil
		end
	end

	-- 3. Trường hợp vào SV có sẵn rương (không thấy boss sống trước đó) -> giữ 15s từ lúc nhặt rương đầu
	local activeChests = getActiveChests()
	if CONFIG.AutoCollectChest and not chestLootDone then
		if firstChestLootedAt then
			local remain = POST_BOSS_HOP_DELAY - (os.clock() - firstChestLootedAt)
			if remain > 0 then
				stats.chestStatus = string.format("Hop sau %.1fs", remain)
				return true, string.format("Đã nhặt rương! Hop tiếp sau %.1fs...", remain)
			else
				chestLootDone = true
			end
		elseif #activeChests > 0 then
			hadChestInServer = true
			stats.chestStatus = string.format("Còn %d", #activeChests)
			return true, string.format("Đang nhặt %d rương ChestReward...", #activeChests)
		end
	end

	-- 4. Kiểm tra Pose (bỏ qua nếu vừa nhặt rương xong)
	local poseText, poseSec, isHydraPose = getPoseSeaInfo()
	local poseMatchesMode = (mode == "HYDRA" and isHydraPose) or (mode == "SEAKING" and not isHydraPose)
	if not chestLootDone and CONFIG.HoldIfBossOrSoon and poseMatchesMode and poseSec and poseSec <= (CONFIG.LeadMinutes * 60) then
		return true, string.format("Giữ SV! Pose báo %s còn %s", getActiveBossDisplayName(), poseText)
	end

	return false, nil
end

local isScanning = false
local scriptStartAt = os.clock()
local POSE_INIT_WAIT_SEC = 5
local cachedServers = nil
local cachedVersion = nil
local lastFetchClock = 0

local function parseBrowserAgeSeconds(text)
	if typeof(text) ~= "string" or text == "" then
		return nil
	end
	local days = tonumber(string.match(text, "(%d+)d")) or 0
	local h, m, s = string.match(text, "(%d+):(%d+):(%d+)")
	if h and m and s then
		return days * 86400 + tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s)
	end
	return nil
end

local function readServersFromBrowserUI()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local mainGui = pg and pg:FindFirstChild("MainGui")
	local starterFrame = mainGui and mainGui:FindFirstChild("StarterFrame")
	local browserFrame = starterFrame and starterFrame:FindFirstChild("ServerBrowserFrame")
	local mainFrame = browserFrame and browserFrame:FindFirstChild("MainFrame")
	local listFrame = mainFrame and mainFrame:FindFirstChild("ServerFrame")
	if not listFrame then
		return nil
	end

	local now = os.time()
	local res = {}
	for _, row in ipairs(listFrame:GetChildren()) do
		if row:IsA("GuiButton") then
			local jobId = row:GetAttribute("JobId")
			if typeof(jobId) == "string" and jobId ~= "" then
				local timeLbl = row:FindFirstChild("TimeLabel")
				local playersLbl = row:FindFirstChild("PlayersLabel")
				local ageSec = (timeLbl and timeLbl:IsA("TextLabel")) and parseBrowserAgeSeconds(timeLbl.Text) or nil
				local pCur, pMax = 0, Players.MaxPlayers
				if playersLbl and playersLbl:IsA("TextLabel") then
					local c, mx = string.match(playersLbl.Text, "(%d+)%s*/%s*(%d+)")
					if c and mx then
						pCur = tonumber(c) or 0
						pMax = tonumber(mx) or Players.MaxPlayers
					end
				end
				if ageSec then
					table.insert(res, {
						JobId = jobId,
						PlaceId = game.PlaceId,
						Name = row.Name,
						Region = row:GetAttribute("Region") or "Unknown",
						PlayerCount = pCur,
						MaxPlayers = pMax,
						CreatedAt = now - ageSec,
					})
				end
			end
		end
	end
	return (#res > 0) and res or nil
end

local function fetchServerListClean()
	-- 1. Nếu còn trong cooldown 3.5s và đã có cache thì dùng ngay
	if cachedServers and #cachedServers > 0 and (os.clock() - lastFetchClock) < 3.5 then
		return cachedServers, "cache"
	end

	-- 2. Thử đọc trực tiếp từ UI Server Browser nếu game đã tải sẵn danh sách
	local uiServers = readServersFromBrowserUI()
	if uiServers and #uiServers > 0 and not cachedServers then
		cachedServers = uiServers
		lastFetchClock = os.clock()
		return uiServers, "ui"
	end

	-- 3. Gọi Remote GetServerLists với timeout 6s (chạy bất đồng bộ, không treo luồng)
	local done = false
	local okRes, resData, resVer = false, nil, nil
	task.spawn(function()
		local ok, res, ver = pcall(function()
			return GetServerListsRemote:InvokeServer(cachedVersion)
		end)
		okRes = ok
		resData = res
		resVer = ver
		done = true
	end)

	local startAt = os.clock()
	while not done and not isDestroyed and (os.clock() - startAt) < 6 do
		local sec = math.floor(os.clock() - startAt)
		stats.statusText = string.format("Đang lấy danh sách SV (%ds/6s)...", sec)
		updateInfoBox()
		task.wait(0.2)
	end
	lastFetchClock = os.clock()

	if done and okRes then
		if typeof(resVer) == "number" then
			cachedVersion = resVer
		end
		if typeof(resData) == "table" and #resData > 0 then
			cachedServers = resData
			return resData, "remote"
		end
		if cachedServers and #cachedServers > 0 then
			return cachedServers, "cache-unchanged"
		end
	end

	-- 4. Fallback sang UI Server Browser hoặc cache cũ nếu Remote bị chậm/nil
	local fallbackUI = readServersFromBrowserUI()
	if fallbackUI and #fallbackUI > 0 then
		cachedServers = fallbackUI
		return fallbackUI, "ui-fallback"
	end
	if cachedServers and #cachedServers > 0 then
		return cachedServers, "cache-fallback"
	end

	if not done then
		return nil, "Timeout 6s (Remote chưa phản hồi)"
	end
	return nil, "Remote trả về: " .. tostring(resData)
end

local function findAndHopInternal()
	local mode = CONFIG.BossMode
	local shouldHold, holdReason = checkHoldCondition(mode)
	if shouldHold then
		stats.statusText = holdReason
		stats.targetText = "SV hiện tại"
		updateInfoBox()
		return
	end

	if hadChestInServer or chestLootDone then
		stats.chestStatus = "Đã nhặt -> Hop!"
		stats.statusText = "Đã nhặt rương xong -> Tự động hop tiếp!"
		updateInfoBox()
	end

	local poseText, poseSec, isHydraPose = getPoseSeaInfo()
	local poseMatchesMode = (mode == "HYDRA" and isHydraPose) or (mode == "SEAKING" and not isHydraPose)

	-- Nếu mới vào server mà Pose chưa kịp load, chờ tối đa 5s để đọc thời gian boss ra
	if not chestLootDone and poseSec == nil and (os.clock() - scriptStartAt) < POSE_INIT_WAIT_SEC then
		local remain = POSE_INIT_WAIT_SEC - (os.clock() - scriptStartAt)
		stats.statusText = string.format("Đang quét Pose SV hiện tại (%.1fs)...", remain)
		stats.targetText = "Đang kiểm tra"
		updateInfoBox()
		return
	end

	if not chestLootDone and poseSec ~= nil then
		local maxWaitSec = CONFIG.LeadMinutes * 60
		if not poseMatchesMode then
			stats.statusText = string.format("Pose báo %s (khác %s) -> Hop tiếp...", isHydraPose and "Hydra" or "Sea King", getActiveBossDisplayName())
		elseif poseSec > maxWaitSec then
			stats.statusText = string.format("Boss còn %s (> %dp) -> Hop tiếp...", poseText, CONFIG.LeadMinutes)
		end
		updateInfoBox()
	end

	local servers, sourceInfo = fetchServerListClean()
	if not servers then
		stats.statusText = "Lỗi lấy SV: " .. tostring(sourceInfo)
		pushLog("fetchServerListClean fail: " .. tostring(sourceInfo))
		refreshInGameServerBrowser()
		updateInfoBox()
		return
	end

	local now = os.time()
	local candidates = {}

	for _, srv in ipairs(servers) do
		if typeof(srv) == "table" and typeof(srv.JobId) == "string" then
			if srv.JobId == game.JobId and srv.CreatedAt then
				currentServerCreatedAt = srv.CreatedAt
			end

			if not isJobBlocked(srv.JobId) then
				local maxPlayers = srv.MaxPlayers or Players.MaxPlayers
				local playerCount = srv.PlayerCount or 0
				local isFull = playerCount >= maxPlayers
				local regionOk = (CONFIG.RegionFilter == "ALL") or (srv.Region == CONFIG.RegionFilter)

				if (not CONFIG.SkipFullServer or not isFull) and regionOk and srv.CreatedAt then
					local uptime = now - srv.CreatedAt
					local win = matchWindow(uptime)
					if win then
						table.insert(candidates, {
							server = srv,
							uptime = uptime,
							window = win,
						})
					end
				end
			end
		end
	end

	stats.scanned = #servers
	stats.matched = #candidates

	if not chestLootDone and CONFIG.HoldIfBossOrSoon and poseSec == nil and currentServerCreatedAt then
		local curUp = now - currentServerCreatedAt
		if matchWindow(curUp) then
			stats.statusText = string.format("Giữ SV hiện tại (trong mốc %s, chưa có Pose)", getActiveBossDisplayName())
			stats.targetText = "SV hiện tại"
			updateInfoBox()
			return
		end
	end

	if #candidates == 0 then
		stats.statusText = string.format("Không có SV %s khớp [%s] -> Refresh...", getActiveBossDisplayName(), tostring(sourceInfo))
		stats.targetText = "Chưa có"
		refreshInGameServerBrowser()
		pushLog(string.format("[%s] Không có SV khớp (%d SV từ %s) -> Refresh", getActiveBossDisplayName(), #servers, tostring(sourceInfo)))
		updateInfoBox()
		return
	end

	table.sort(candidates, function(a, b)
		local diffA = a.uptime - a.window.min
		local diffB = b.uptime - b.window.min
		if CONFIG.PreferNewestInWindow then
			return diffA > diffB
		end
		return diffA < diffB
	end)

	local holdNow, holdReasonNow = checkHoldCondition(mode)
	if holdNow then
		stats.statusText = holdReasonNow
		stats.targetText = "SV hiện tại"
		pushLog("Hủy Teleport vì: " .. tostring(holdReasonNow))
		updateInfoBox()
		return
	end

	lastCandidatesList = candidates
	lastCandidateIndex = 2

	local target = candidates[1]
	local srv = target.server
	local finalUptime = srv.CreatedAt and (os.time() - srv.CreatedAt) or target.uptime
	local finalWin = matchWindow(finalUptime)
	if not finalWin then
		stats.statusText = "SV vừa quá MaxSec -> Quét lại..."
		updateInfoBox()
		return
	end
	lastJoiningJobId = srv.JobId
	pendingTargetServer = srv
	pendingRetryAttempt = 0
	isTeleporting = true

	stats.statusText = string.format("Đang vào %s (%s/%s)...", finalWin.label, tostring(srv.PlayerCount or "?"), tostring(srv.MaxPlayers or Players.MaxPlayers))
	stats.targetText = string.format("%s | %s (%s)", finalWin.label, tostring(srv.Name or "SV"), formatMMSS(finalUptime))
	updateInfoBox()

	pushLog(string.format("[%s] Hop %s | %s | Region: %s | Players: %s/%s | Up: %ds (%s)",
		getActiveBossDisplayName(),
		target.window.label,
		tostring(srv.Name or srv.JobId),
		tostring(srv.Region or "?"),
		tostring(srv.PlayerCount or "?"),
		tostring(srv.MaxPlayers or Players.MaxPlayers),
		math.floor(target.uptime),
		tostring(sourceInfo)
	))

	local tpOk, tpErr = pcall(function()
		TeleportService:TeleportToPlaceInstance(srv.PlaceId or game.PlaceId, srv.JobId, LocalPlayer)
	end)
	if not tpOk then
		isTeleporting = false
		blacklistedJobs[srv.JobId] = true
		stats.statusText = "Lỗi Teleport!"
		pushLog("Teleport error: " .. tostring(tpErr))
		updateInfoBox()
	end
end

function findAndHop()
	if isTeleporting or isDestroyed or isScanning then
		return
	end
	isScanning = true
	local ok, err = pcall(findAndHopInternal)
	isScanning = false
	if not ok then
		stats.statusText = "Lỗi quét SV: " .. tostring(err)
		pushLog("findAndHopInternal error: " .. tostring(err))
		updateInfoBox()
	end
end

-- Timer cập nhật đồng hồ Sea & tự xóa blacklist mỗi 1s
task.spawn(function()
	while not isDestroyed do
		stats.blacklistCountdown = stats.blacklistCountdown - 1
		if stats.blacklistCountdown <= 0 then
			table.clear(blacklistedJobs)
			blacklistedJobs[game.JobId] = true
			stats.blacklistCountdown = CONFIG.BlacklistResetSec
			pushLog("Tự động làm mới danh sách blacklist.")
		end
		ClearBLBtn.Text = string.format("Tự xóa SV (15s): %s", formatMMSS(stats.blacklistCountdown))
		updateInfoBox()
		task.wait(1)
	end
end)

-- Vòng lặp Auto Nhặt Rương (ChestReward) - TP dính liên tục vào rương, sau 15s tự hop tiếp
local seenChests = setmetatable({}, { __mode = "k" })
task.spawn(function()
	while not isDestroyed do
		if CONFIG.AutoCollectChest then
			local chests = getActiveChests()
			local bossAliveNow = isBossSpawnedHere(CONFIG.BossMode)
			if #chests > 0 and not chestLootDone and not bossAliveNow then
				hadChestInServer = true
				for _, chest in ipairs(chests) do
					if not isDestroyed and CONFIG.AutoCollectChest and not chestLootDone then
						local ok = collectSingleChest(chest)
						if ok then
							if not firstChestLootedAt then
								firstChestLootedAt = os.clock()
								markCurrentServerLooted()
								pushLog("Đã nhặt rương đầu tiên! Đếm ngược 15s để hop tiếp...")
							end
							local inCountdown15s = (bossDiedAt ~= nil) or (firstChestLootedAt ~= nil)
							if inCountdown15s and not seenChests[chest] then
								seenChests[chest] = true
								stats.chestsCollected = stats.chestsCollected + 1
								stats.totalChestsCollected = stats.totalChestsCollected + 1
								saveSettings()
								pushLog("Đã đếm rương (15s): " .. tostring(chest:GetAttribute("Name") or chest.Name))
							end
						end
					end
				end
			elseif not hadChestInServer and not firstChestLootedAt and not bossDiedAt then
				stats.chestStatus = "Trống"
			end

			-- Đếm ngược 15s sau khi boss chết hoặc sau lần nhặt rương đầu tiên
			local refTime = bossDiedAt or firstChestLootedAt
			if refTime and not chestLootDone then
				local elapsed = os.clock() - refTime
				if elapsed >= POST_BOSS_HOP_DELAY then
					chestLootDone = true
					seenBossAliveInServer = false
					bossDiedAt = nil
					stats.chestStatus = "Đã nhặt -> Hop!"
					pushLog("Đã đủ 15s sau khi đánh boss/nhặt rương -> Tự động hop tiếp!")
					if isRunning and not isTeleporting then
						stats.statusText = "Đã đủ 15s -> Đang hop tiếp..."
						updateInfoBox()
						task.spawn(findAndHop)
					end
				else
					stats.chestStatus = string.format("Hop sau %.1fs", POST_BOSS_HOP_DELAY - elapsed)
				end
			end
		else
			stats.chestStatus = "Tắt"
		end
		task.wait(0.05)
	end
end)

-- Vòng lặp Auto Đánh Boss (Hydra / Sea King) + Chọn vũ khí theo Stats + Sài chiêu
local skillIdx = 1
local lastSkillTime = 0
task.spawn(function()
	while not isDestroyed do
		if CONFIG.AutoAttackBoss and not isTeleporting and #getActiveChests() == 0 then
			local bossAlive, _, bossModel = isBossSpawnedHere(CONFIG.BossMode)
			if bossAlive and bossModel then
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local bossPart = bossModel:FindFirstChild("HumanoidRootPart") or bossModel.PrimaryPart or bossModel:FindFirstChildWhichIsA("BasePart", true)

				if hrp and hum and hum.Health > 0 and bossPart then
					-- 1. Quét stats để chọn & trang bị vũ khí mạnh nhất
					local bestTool, statName, statVal = getBestWeaponByStats()
					if bestTool then
						stats.weaponText = string.format("%s (%s:%d)", bestTool.Name, statName, statVal)
						if bestTool.Parent ~= char then
							pcall(function() hum:EquipTool(bestTool) end)
						end
					end

					-- 2. Di chuyển giữ vị trí an toàn phía trên boss và hướng vào boss
					local hoverPos = bossPart.Position + Vector3.new(0, 22, 0)
					hrp.CFrame = CFrame.lookAt(hoverPos, bossPart.Position)
					hrp.AssemblyLinearVelocity = Vector3.zero

					-- 3. Đánh thường liên tục (M1) + spam các chiêu đã bật (Z/X/C/V/E)
					if bestTool and bestTool.Parent == char then
						doNormalAttack(bestTool)
					end
					if os.clock() - lastSkillTime >= 0.15 then
						lastSkillTime = os.clock()
						for _ = 1, #SKILL_KEYS do
							local key = SKILL_KEYS[skillIdx]
							skillIdx = (skillIdx % #SKILL_KEYS) + 1
							if CONFIG.SkillEnabled[key.Name] ~= false then
								pressSkillKey(key)
								break
							end
						end
					end
				end
			end
		end
		task.wait(0.08)
	end
end)

-- Tự động bấm Play / EnterTheGame sau khi Loading Data xong (không cần bấm tay)
task.spawn(function()
	if not CONFIG.AutoEnterGame then
		return
	end
	local enterCooldown = 0
	while not isDestroyed do
		if LocalPlayer:FindFirstChild("DataLoaded") then
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			local loadingGui = pg and pg:FindFirstChild("LoadingScreen")
			local playBtn = loadingGui and loadingGui:FindFirstChild("Play", true)
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")

			local stillInMenu = (playBtn and playBtn:IsA("GuiObject") and playBtn.Visible)
				or (hrp and hrp.Anchored)

			if stillInMenu and os.clock() - enterCooldown >= 2 then
				enterCooldown = os.clock()
				if playBtn and typeof(firesignal) == "function" then
					pcall(firesignal, playBtn.MouseButton1Click)
				end
				pcall(function()
					local etc = ReplicatedStorage:FindFirstChild("Chest")
						and ReplicatedStorage.Chest:FindFirstChild("Remotes")
						and ReplicatedStorage.Chest.Remotes:FindFirstChild("Functions")
						and ReplicatedStorage.Chest.Remotes.Functions:FindFirstChild("EtcFunction")
					if etc then
						etc:InvokeServer("EnterTheGame", {})
					end
				end)
				if hrp and hrp.Anchored then
					pcall(function() hrp.Anchored = false end)
				end
				pushLog("Đã tự động vào game (bỏ qua màn hình Play).")
			end
		end
		task.wait(0.5)
	end
end)

-- Theo dõi rơi Sea King's Fin & Hydra's Tail (PlayerStats.Material / Inventory) để gửi Discord Webhook
local function isTargetWebhookDrop(itemName)
	if typeof(itemName) ~= "string" then
		return false
	end
	local clean = string.lower(itemName):gsub("[%s']", "")
	return clean == "seakingsfin" or clean == "seakingfin" or clean == "hydrastail" or clean == "hydratail"
end

task.spawn(function()
	local ps = LocalPlayer:WaitForChild("PlayerStats", 15)
	local inv = LocalPlayer:WaitForChild("Inventory", 15)
	local dropReady = false
	task.delay(3, function() dropReady = true end)

	-- 1. Theo dõi PlayerStats.Material (JSON chứa Sea King's Fin & Hydra's Tail)
	local matVal = ps and ps:WaitForChild("Material", 10)
	if matVal and matVal:IsA("StringValue") then
		local function decodeMat(raw)
			local ok, tbl = pcall(function() return HttpService:JSONDecode(raw) end)
			return (ok and typeof(tbl) == "table") and tbl or {}
		end
		local lastMats = decodeMat(matVal.Value)
		matVal.Changed:Connect(function(newRaw)
			if isDestroyed then return end
			local curMats = decodeMat(newRaw)
			if dropReady then
				for k, v in pairs(curMats) do
					if isTargetWebhookDrop(k) then
						local curN = tonumber(v) or 0
						local prevN = tonumber(lastMats[k]) or 0
						if curN > prevN then
							local delta = curN - prevN
							pushLog(string.format("Rơi vật phẩm: %s (+%d | Tổng: %d)", tostring(k), delta, curN))
							sendDiscordWebhook(tostring(k), "Boss Drop (Tổng: " .. tostring(curN) .. ")", "+" .. tostring(delta))
						end
					end
				end
			end
			lastMats = curMats
		end)
	end

	-- 2. Dự phòng nếu game lưu dạng Value trong Inventory
	local function watchNumericValue(valObj, category)
		if not (valObj:IsA("IntValue") or valObj:IsA("NumberValue")) or not isTargetWebhookDrop(valObj.Name) then
			return
		end
		local lastVal = valObj.Value
		valObj.Changed:Connect(function(newVal)
			if isDestroyed then return end
			local delta = newVal - lastVal
			lastVal = newVal
			if dropReady and delta > 0 then
				pushLog(string.format("Rơi vật phẩm [%s]: %s (+%s | Tổng: %s)", category, valObj.Name, tostring(delta), tostring(newVal)))
				sendDiscordWebhook(valObj.Name, category .. " (Tổng: " .. tostring(newVal) .. ")", "+" .. tostring(delta))
			end
		end)
	end

	if inv then
		for _, child in ipairs(inv:GetChildren()) do
			watchNumericValue(child, "Inventory")
		end
		inv.ChildAdded:Connect(function(child)
			if isDestroyed then return end
			watchNumericValue(child, "Inventory")
			if dropReady and isTargetWebhookDrop(child.Name) then
				local amt = (child:IsA("IntValue") or child:IsA("NumberValue")) and child.Value or 1
				pushLog(string.format("Nhận vật phẩm mới [Inventory]: %s (+%s)", child.Name, tostring(amt)))
				sendDiscordWebhook(child.Name, "Inventory", "+" .. tostring(amt))
			end
		end)
	end
end)

-- Vòng lặp Auto Hop
task.spawn(function()
	while not isDestroyed do
		if isRunning and not isTeleporting then
			findAndHop()
		end
		task.wait(0.3)
	end
end)
