-- PoseIsland API Boss Hop (Standalone) - Pixel Hub Style
-- Hoạt động cùng api_server.js:
--   1. Đọc thông tin PoseIsland / Boss / Đảo trong game -> gửi lên API lưu lại
--   2. Khi boss sắp ra (<= LeadSeconds) hoặc đang sống -> API gán server cho các account nhảy vào
--   3. Nếu API chưa có server nào sắp ra -> tự hop sang server khác để quét & nạp dữ liệu cho API

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.1)
	LocalPlayer = Players.LocalPlayer
end

-- ===================== CẤU HÌNH =====================
local CONFIG = {
	ApiBaseUrl = "https://api.ttrieuphat201008.dpdns.org", -- URL API cố định qua Cloudflare Named Tunnel
	ApiKey = "",                          -- Điền nếu api_server.js có đặt API_KEY
	BossMode = "HYDRA",                   -- "SEAKING", "HYDRA", hoặc "BOTH"
	LeadSeconds = 120,                    -- Sea King: giữ server / đợi tối đa 2 phút (120 giây)
	HydraLeadSeconds = 300,               -- Hydra: giữ server / đợi tối đa 5 phút (300 giây)
	MinServersForApi = 60,                -- Đạt >= 60 server mới mở khóa đi API
	ResumeScanBelowServers = 10,          -- Tụt dưới 10 server thì khóa lại và quay về hop quét tiếp
	HydraMinServersForApi = 40,           -- Riêng Hydra: đạt >= 40 server Hydra mới mở khóa đi API
	HydraResumeScanBelow = 10,            -- Riêng Hydra: tụt dưới 10 server Hydra thì quay lại hop quét tiếp
	ReportInterval = 10,                  -- Gửi lại mỗi 45s khi đứng chờ (API tự đếm ngược rồi, giảm ghi KV)
	AssignCheckInterval = 1,            -- Hỏi API gán server mỗi 1.5s để TP ngay khi có server hợp lệ
	AutoHop = true,                       -- Tự động bật Auto Hop khi chạy script
	AutoEnterGame = true,
	AutoAttackBoss = true,
	AutoNormalAttack = true,              -- Tự động đánh thường (M1 / Activate) liên tục khi đánh boss
	AutoCollectChest = true,
	SkillEnabled = { Z = true, X = true, C = true, V = false, E = true },
	PostBossLootDelay = 11,               -- Quét/nhặt rương 15s rồi tự hop server tiếp theo
	HandoffWaitSeconds = 30,              -- Chờ tối đa 30s sau khi nhặt rương để nhường slot ngay khi có acc khác sẵn sàng vào
	WebhookUrl = "https://discord.com/api/webhooks/1588569175893213226/f5kKIQocMihL7vBOcLHHGkV-MEo8vjj9T44wkX75XA48LvsyPzGg2dW6c5S0TpVNmG0R",                      -- Dán link Discord Webhook để báo khi nhặt được SK Fin hoặc Hydra Tail
	ToggleKey = Enum.KeyCode.RightShift,
}

local SEAKING_NAMES = { ["SeaKing"] = true, ["Sea King"] = true }
local HYDRA_NAMES = { ["HydraSeaKing"] = true, ["Hydra"] = true }

local CURRENT_JOB_ID = tostring(game.JobId or "")
local CURRENT_PLACE_ID = tonumber(game.PlaceId or 0) or 0
local ACCOUNT_NAME = LocalPlayer and LocalPlayer.Name or "Unknown"

local isRunning = CONFIG.AutoHop
local isTeleporting = false
local teleportStartedAt = 0
local lastTeleportJobId = nil
local isDestroyed = false
local apiConnected = false
local seenBossAlive = false
local bossDiedAt = nil
local firstChestLootedAt = nil
local chestLootDone = false
local zeroPoseSince = nil
local lastReportClock = 0
local ZERO_POSE_GRACE_SEC = 10 -- Nếu Pose về 0s quá 10s mà không thấy boss -> đổi server khác
local VISITED_JOBS_FILE = "PoseApiHop_VisitedJobs.json"
local visitedScanJobs = {}

local function loadVisitedScanJobs()
	local now = os.time()
	visitedScanJobs[CURRENT_JOB_ID] = now + 600
	if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
	local ok, raw = pcall(function()
		return isfile(VISITED_JOBS_FILE) and readfile(VISITED_JOBS_FILE) or nil
	end)
	if ok and type(raw) == "string" and raw ~= "" then
		local decOk, tbl = pcall(function() return HttpService:JSONDecode(raw) end)
		if decOk and type(tbl) == "table" then
			for jid, exp in pairs(tbl) do
				if type(jid) == "string" and type(exp) == "number" and exp > now then
					visitedScanJobs[jid] = exp
				end
			end
		end
	end
end

local function saveVisitedScanJobs()
	if type(writefile) ~= "function" then return end
	local now = os.time()
	local clean = {}
	for jid, exp in pairs(visitedScanJobs) do
		if type(exp) == "number" and exp > now then
			clean[jid] = exp
		else
			visitedScanJobs[jid] = nil
		end
	end
	pcall(writefile, VISITED_JOBS_FILE, HttpService:JSONEncode(clean))
end

loadVisitedScanJobs()
saveVisitedScanJobs()

local MODE_FILE = "PoseApiCombo_Mode_" .. tostring(ACCOUNT_NAME):gsub("[^%w_%-]", "_") .. ".json"

local function loadSavedBossMode()
	if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
	local ok, raw = pcall(function()
		return isfile(MODE_FILE) and readfile(MODE_FILE) or nil
	end)
	if ok and type(raw) == "string" and raw ~= "" then
		local decOk, tbl = pcall(function() return HttpService:JSONDecode(raw) end)
		if decOk and type(tbl) == "table" and (tbl.mode == "HYDRA" or tbl.mode == "SEAKING" or tbl.mode == "BOTH") then
			CONFIG.BossMode = tbl.mode
		end
	end
end

local function saveBossMode(mode)
	if type(writefile) ~= "function" then return end
	pcall(writefile, MODE_FILE, HttpService:JSONEncode({ mode = tostring(mode) }))
end

loadSavedBossMode()

local STATS_FILE = "PoseApiCombo_Stats_" .. tostring(ACCOUNT_NAME):gsub("[^%w_%-]", "_") .. ".json"

local itemStats = {
	skFin = 0,
	hydraTail = 0,
	seaWraith = 0,
	skBlood = 0,
	chestHD = 0,
	chestSK = 0,
}

local function loadSavedChestStats()
	if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
	local ok, raw = pcall(function()
		return isfile(STATS_FILE) and readfile(STATS_FILE) or nil
	end)
	if ok and type(raw) == "string" and raw ~= "" then
		local decOk, tbl = pcall(function() return HttpService:JSONDecode(raw) end)
		if decOk and type(tbl) == "table" then
			itemStats.chestHD = tonumber(tbl.chestHD) or 0
			itemStats.chestSK = tonumber(tbl.chestSK) or 0
		end
	end
end

local function saveChestStats()
	if type(writefile) ~= "function" then return end
	pcall(writefile, STATS_FILE, HttpService:JSONEncode({
		chestHD = itemStats.chestHD,
		chestSK = itemStats.chestSK,
	}))
end

loadSavedChestStats()

local LAST_SOURCE_FILE = "PoseApiHop_Source_" .. tostring(ACCOUNT_NAME):gsub("[^%w_%-]", "_") .. ".json"

local function readSourceMap()
	local map = {}
	if type(isfile) ~= "function" or type(readfile) ~= "function" then
		return map
	end
	local ok, raw = pcall(function()
		return isfile(LAST_SOURCE_FILE) and readfile(LAST_SOURCE_FILE) or nil
	end)
	if ok and type(raw) == "string" and raw ~= "" then
		local decOk, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if decOk and type(data) == "table" then
			local now = os.time()
			for jid, info in pairs(data) do
				if type(jid) == "string" and type(info) == "table" and (now - tonumber(info.at or 0)) <= 180 then
					map[jid] = info
				end
			end
		end
	end
	return map
end

local function loadCurrentServerSource()
	if CURRENT_JOB_ID == "" then return "HOP" end
	local map = readSourceMap()
	local entry = map[CURRENT_JOB_ID]
	if entry and entry.source == "API" then
		return "API"
	end
	return "HOP"
end

local function saveNextServerSource(jobId, sourceTag)
	if type(writefile) ~= "function" then return end
	local jid = tostring(jobId or "")
	if jid == "" then return end
	local now = os.time()
	local map = readSourceMap()
	local clean = {}
	local count = 0
	for k, v in pairs(map) do
		if type(k) == "string" and type(v) == "table" and (now - tonumber(v.at or 0)) <= 180 then
			clean[k] = v
			count = count + 1
			if count >= 40 then break end
		end
	end
	clean[jid] = {
		source = (sourceTag == "API") and "API" or "HOP",
		at = now,
	}
	pcall(writefile, LAST_SOURCE_FILE, HttpService:JSONEncode(clean))
end

local uiState = {
	bossTag = "[SK]",
	poseText = "--:--",
	spawnTimeText = "--:--:--",
	apiTotalServers = 0,
	idleCount = 0,
	handoffCount = 0,
	accRole = "ĐANG LOAD",
	serverSource = loadCurrentServerSource(),
	hpLine = "HP HD/SK: CHỜ BOSS • Ra ~--:--:--",
	holdLine = "⏳ Đang chờ bật Auto Hop...",
	islandText = "Chưa nổi",
}

-- ===================== HTTP WRAPPER =====================
local httpRequest = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)

local function sendDropWebhook(itemName, gained, totalCount)
	local webhookUrl = tostring(CONFIG.WebhookUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if webhookUrl == "" or not httpRequest then return end
	task.spawn(function()
		local isTail = string.find(string.lower(itemName), "tail", 1, true) ~= nil
		local shortJob = CURRENT_JOB_ID ~= "" and string.sub(CURRENT_JOB_ID, 1, 8) or "------"
		local payload = {
			username = "Pixel Hub • Drop Notifier",
			embeds = {
				{
					title = "🎁 Nhặt được vật phẩm hiếm!",
					color = isTail and 3461785 or 16436245,
					fields = {
						{ name = "👤 Tài khoản", value = tostring(ACCOUNT_NAME), inline = true },
						{ name = "📦 Vật phẩm", value = tostring(itemName), inline = true },
						{ name = "✨ Số lượng", value = string.format("+%d (Tổng: x%d)", tonumber(gained) or 1, tonumber(totalCount) or 0), inline = true },
						{ name = "🌐 Server", value = string.format("`%s`", CURRENT_JOB_ID ~= "" and CURRENT_JOB_ID or shortJob), inline = false },
					},
					footer = { text = "PoseIsland API • " .. os.date("%H:%M:%S %d/%m/%Y") },
				},
			},
		}
		pcall(httpRequest, {
			Url = webhookUrl,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(payload),
		})
	end)
end

local function apiRequest(method, path, bodyTable)
	if not httpRequest then
		apiConnected = false
		return nil, "Executor không hỗ trợ request()"
	end
	local baseUrl = tostring(CONFIG.ApiBaseUrl or ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("/+$", "")
	local url = baseUrl .. path
	local headers = { ["Content-Type"] = "application/json" }
	if CONFIG.ApiKey ~= "" then
		headers["x-api-key"] = CONFIG.ApiKey
	end
	local reqOpts = {
		Url = url,
		Method = method,
		Headers = headers,
	}
	if bodyTable ~= nil then
		reqOpts.Body = HttpService:JSONEncode(bodyTable)
	end

	local ok, res = pcall(httpRequest, reqOpts)
	if not ok or type(res) ~= "table" then
		apiConnected = false
		return nil, tostring(res)
	end
	local code = tonumber(res.StatusCode or res.Status or 0) or 0
	if code < 200 or code >= 300 then
		apiConnected = false
		return nil, "HTTP " .. tostring(code)
	end
	local decOk, decoded = pcall(function()
		return HttpService:JSONDecode(res.Body)
	end)
	if not decOk then
		apiConnected = false
		return nil, "JSONDecode fail"
	end
	if type(decoded) == "table" then
		if type(decoded.totalServers) == "number" then
			uiState.apiTotalServers = decoded.totalServers
		end
		if type(decoded.idleCount) == "number" then
			uiState.idleCount = decoded.idleCount
		end
		if type(decoded.handoffCount) == "number" then
			uiState.handoffCount = decoded.handoffCount
		end
	end
	apiConnected = true
	return decoded, nil
end

-- ===================== ĐỌC POSE / ĐẢO / BOSS =====================
local function parsePoseSeconds(text)
	if type(text) ~= "string" or text == "" then return nil end
	local lower = string.lower(text)
	if string.find(lower, "spawn", 1, true)
		or string.find(lower, "live", 1, true)
		or string.find(lower, "ready", 1, true)
		or string.find(lower, "unleash", 1, true) then
		return 0
	end
	local h = tonumber(string.match(lower, "(%d+)%s*h")) or 0
	local m = tonumber(string.match(lower, "(%d+)%s*m")) or 0
	local s = tonumber(string.match(lower, "(%d+)%s*s")) or 0
	if h > 0 or m > 0 or s > 0 then
		return h * 3600 + m * 60 + s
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
	local text, isHydra = nil, false
	pcall(function()
		text = ReplicatedStorage:GetAttribute("SeaMonsterSpawnText")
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
		isHydra = ReplicatedStorage:GetAttribute("Hydra") == true
	end)
	local sec = parsePoseSeconds(text)
	return tostring(text or "--:--"), sec, isHydra
end

local function isIslandSpawned()
	local found = false
	pcall(function()
		local islandFolder = workspace:FindFirstChild("Island")
		if islandFolder then
			if islandFolder:FindFirstChild("Legacy Island1")
				or islandFolder:FindFirstChild("Legacy Island2")
				or islandFolder:FindFirstChild("Legacy Island3")
				or islandFolder:FindFirstChild("SeaKingIsland")
				or islandFolder:FindFirstChild("HydraIsland") then
				found = true
			end
		end
		for _, obj in ipairs(workspace:GetChildren()) do
			local n = string.lower(obj.Name)
			if string.find(n, "seakingisland", 1, true)
				or string.find(n, "hydraisland", 1, true)
				or string.find(n, "legacy island", 1, true) then
				found = true
				break
			end
		end
	end)
	return found
end

local function findActiveBoss()
	local target = nil
	pcall(function()
		local containers = {
			workspace:FindFirstChild("SeaMonster"),
			workspace:FindFirstChild("Monster"),
			workspace,
		}
		for _, container in ipairs(containers) do
			if container then
				for _, child in ipairs(container:GetChildren()) do
					if SEAKING_NAMES[child.Name] or HYDRA_NAMES[child.Name] then
						local hum = child:FindFirstChildOfClass("Humanoid")
						if hum and hum.Health > 0 then
							target = child
							return
						end
					end
				end
			end
		end
	end)
	return target
end

local function getActiveChests()
	local list = {}
	pcall(function()
		for _, chest in ipairs(CollectionService:GetTagged("ChestReward")) do
			local ok, valid = pcall(function()
				return chest and chest.Parent and chest:IsDescendantOf(workspace)
			end)
			if ok and valid then
				table.insert(list, chest)
			end
		end
	end)
	return list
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
		hrp.CFrame = part.CFrame + Vector3.new(0, 2, 0)
		hrp.AssemblyLinearVelocity = Vector3.zero
	end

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

local SKILL_KEYS = {
	Enum.KeyCode.Z,
	Enum.KeyCode.X,
	Enum.KeyCode.C,
	Enum.KeyCode.V,
	Enum.KeyCode.E,
}

local function findToolByName(name)
	if type(name) ~= "string" or name == "" or name == "None" then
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
	if ps then
		local meleeStat = ps:FindFirstChild("Melee") and tonumber(ps.Melee.Value) or 0
		local swordStat = ps:FindFirstChild("sword") and tonumber(ps.sword.Value)
			or (ps:FindFirstChild("Sword") and tonumber(ps.Sword.Value) or 0)
		local dfStat = ps:FindFirstChild("DF") and tonumber(ps.DF.Value) or 0

		local fsName = ps:FindFirstChild("FightingStyle") and tostring(ps.FightingStyle.Value) or ""
		local swName = ps:FindFirstChild("SwordName") and tostring(ps.SwordName.Value) or ""
		local dfName = ps:FindFirstChild("DFName") and tostring(ps.DFName.Value) or ""

		local candidates = {
			{ statName = "Melee", statVal = meleeStat, toolName = fsName },
			{ statName = "Sword", statVal = swordStat, toolName = swName },
			{ statName = "DF",    statVal = dfStat,    toolName = dfName },
		}
		table.sort(candidates, function(a, b) return a.statVal > b.statVal end)
		for _, c in ipairs(candidates) do
			local tool = findToolByName(c.toolName)
			if tool then return tool, c.statName, c.statVal end
		end
	end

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
end

local function doesModeMatch(isHydra)
	if CONFIG.BossMode == "BOTH" then return true end
	if CONFIG.BossMode == "HYDRA" then return isHydra == true end
	return isHydra ~= true
end

-- ===================== UI PIXEL HUB =====================
local ScreenGui, refreshUI, setBossMode = (function()
local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
local uiParent = (type(gethui) == "function" and gethui()) or CoreGui or PlayerGui

pcall(function()
	for _, parent in ipairs({ uiParent, CoreGui, PlayerGui }) do
		if parent then
			for _, oldName in ipairs({ "PixelHubPoseHopUI", "TestHubUnifiedHud" }) do
				local old = parent:FindFirstChild(oldName)
				if old then old:Destroy() end
			end
		end
	end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PixelHubPoseHopUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = false
ScreenGui.DisplayOrder = 140
ScreenGui.Enabled = true
if type(gethui) == "function" then
	ScreenGui.Parent = gethui()
elseif syn and syn.protect_gui then
	syn.protect_gui(ScreenGui)
	ScreenGui.Parent = CoreGui
else
	local okCore = pcall(function() ScreenGui.Parent = CoreGui end)
	if not okCore and PlayerGui then
		ScreenGui.Parent = PlayerGui
	end
end

local CARD_W, CARD_H = 396, 332
local card = Instance.new("Frame")
card.Name = "CardRoot"
card.Size = UDim2.new(0, CARD_W, 0, CARD_H)
card.Position = UDim2.new(0, 14, 0, 14)
card.BackgroundTransparency = 1
card.BorderSizePixel = 0
card.Active = true
card.Parent = ScreenGui

local cardUiScale = Instance.new("UIScale")
cardUiScale.Name = "HudResponsiveScale"
cardUiScale.Scale = 1.0
cardUiScale.Parent = card

local function clampCardToViewport(posX, posY)
	local camV = workspace.CurrentCamera
	local vp = (camV and camV.ViewportSize) or Vector2.new(1280, 720)
	local sc = cardUiScale.Scale
	local maxX = math.max(4, math.floor(vp.X - (CARD_W * sc) - 4))
	local maxY = math.max(4, math.floor(vp.Y - (CARD_H * sc) - 62))
	return math.clamp(math.floor(posX + 0.5), 4, maxX), math.clamp(math.floor(posY + 0.5), 4, maxY)
end

local function updateCardResponsiveScale()
	local camV = workspace.CurrentCamera
	local vp = (camV and camV.ViewportSize) or Vector2.new(1280, 720)
	local sc = math.clamp(math.min((vp.X - 20) / (CARD_W + 12), (vp.Y - 72) / (CARD_H + 12)), 0.72, 1.0)
	cardUiScale.Scale = sc
	local cx, cy = clampCardToViewport(card.Position.X.Offset, card.Position.Y.Offset)
	card.Position = UDim2.new(0, cx, 0, cy)
end
pcall(updateCardResponsiveScale)
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if isDestroyed then return end
		pcall(updateCardResponsiveScale)
	end)
end

local pixelPalette = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(250, 204, 21)),
	ColorSequenceKeypoint.new(0.28, Color3.fromRGB(251, 146, 60)),
	ColorSequenceKeypoint.new(0.56, Color3.fromRGB(239, 68, 68)),
	ColorSequenceKeypoint.new(0.82, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(250, 204, 21)),
})

local borderGrads = {}
local function makePixelBorderPiece(name, size, pos, rotOffset)
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = size
	f.Position = pos
	f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	f.BorderSizePixel = 0
	f.ZIndex = 8
	f.Parent = card
	local g = Instance.new("UIGradient")
	g.Color = pixelPalette
	g.Rotation = rotOffset or 0
	g.Parent = f
	borderGrads[#borderGrads + 1] = { grad = g, baseRot = rotOffset or 0 }
	return f
end

makePixelBorderPiece("PxTop", UDim2.new(1, -12, 0, 3), UDim2.new(0, 6, 0, 0), 0)
makePixelBorderPiece("PxBottom", UDim2.new(1, -12, 0, 3), UDim2.new(0, 6, 1, -3), 180)
makePixelBorderPiece("PxLeft", UDim2.new(0, 3, 1, -12), UDim2.new(0, 0, 0, 6), 90)
makePixelBorderPiece("PxRight", UDim2.new(0, 3, 1, -12), UDim2.new(1, -3, 0, 6), 270)
makePixelBorderPiece("PxTL", UDim2.new(0, 3, 0, 3), UDim2.new(0, 3, 0, 3), 45)
makePixelBorderPiece("PxTR", UDim2.new(0, 3, 0, 3), UDim2.new(1, -6, 0, 3), 135)
makePixelBorderPiece("PxBL", UDim2.new(0, 3, 0, 3), UDim2.new(0, 3, 1, -6), 225)
makePixelBorderPiece("PxBR", UDim2.new(0, 3, 0, 3), UDim2.new(1, -6, 1, -6), 315)

local inner = Instance.new("Frame")
inner.Name = "InnerCard"
inner.Size = UDim2.new(1, -6, 1, -6)
inner.Position = UDim2.new(0, 3, 0, 3)
inner.BackgroundColor3 = Color3.fromRGB(13, 11, 10)
inner.BackgroundTransparency = 0.05
inner.BorderSizePixel = 0
inner.ClipsDescendants = true
inner.ZIndex = 2
inner.Parent = card

local BOLD_FONT = Enum.Font.GothamBold

-- Header PIXEL HUB
local hubHdr = Instance.new("Frame")
hubHdr.Name = "PixelHubHeader"
hubHdr.Position = UDim2.new(0, 7, 0, 4)
hubHdr.Size = UDim2.new(1, -14, 0, 26)
hubHdr.BackgroundColor3 = Color3.fromRGB(22, 16, 13)
hubHdr.BackgroundTransparency = 0.08
hubHdr.BorderSizePixel = 0
hubHdr.ClipsDescendants = true
hubHdr.ZIndex = 3
hubHdr.Parent = inner

local hdrTopBar = Instance.new("Frame")
hdrTopBar.Name = "HdrTopAccent"
hdrTopBar.Position = UDim2.new(0, 0, 0, 0)
hdrTopBar.Size = UDim2.new(1, 0, 0, 1)
hdrTopBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
hdrTopBar.BorderSizePixel = 0
hdrTopBar.ZIndex = 4
hdrTopBar.Parent = hubHdr
local hdrTopGrad = Instance.new("UIGradient")
hdrTopGrad.Color = pixelPalette
hdrTopGrad.Rotation = 0
hdrTopGrad.Parent = hdrTopBar
borderGrads[#borderGrads + 1] = { grad = hdrTopGrad, baseRot = 0 }

local hdrBotBar = Instance.new("Frame")
hdrBotBar.Name = "HdrBotAccent"
hdrBotBar.Position = UDim2.new(0, 0, 0, 25)
hdrBotBar.Size = UDim2.new(1, 0, 0, 1)
hdrBotBar.BackgroundColor3 = Color3.fromRGB(185, 28, 28)
hdrBotBar.BackgroundTransparency = 0.30
hdrBotBar.BorderSizePixel = 0
hdrBotBar.ZIndex = 4
hdrBotBar.Parent = hubHdr

local function addHdrPx(pName, pSize, pPos, pCol, pZ)
	local pf = Instance.new("Frame")
	pf.Name = pName
	pf.Size = pSize
	pf.Position = pPos
	pf.BackgroundColor3 = pCol
	pf.BorderSizePixel = 0
	pf.ZIndex = pZ
	pf.Parent = hubHdr
	return pf
end
addHdrPx("FlankL1", UDim2.new(0, 2, 0, 2), UDim2.new(0, 18, 0.5, -1), Color3.fromRGB(239, 68, 68), 4)
addHdrPx("FlankL2", UDim2.new(0, 4, 0, 4), UDim2.new(0, 26, 0.5, -2), Color3.fromRGB(251, 146, 60), 4)
addHdrPx("FlankL3", UDim2.new(0, 6, 0, 6), UDim2.new(0, 36, 0.5, -3), Color3.fromRGB(250, 204, 21), 4)
addHdrPx("FlankL3Sp", UDim2.new(0, 2, 0, 2), UDim2.new(0, 38, 0.5, -1), Color3.fromRGB(255, 255, 255), 5)
addHdrPx("FlankR1", UDim2.new(0, 2, 0, 2), UDim2.new(1, -20, 0.5, -1), Color3.fromRGB(239, 68, 68), 4)
addHdrPx("FlankR2", UDim2.new(0, 4, 0, 4), UDim2.new(1, -30, 0.5, -2), Color3.fromRGB(251, 146, 60), 4)
addHdrPx("FlankR3", UDim2.new(0, 6, 0, 6), UDim2.new(1, -42, 0.5, -3), Color3.fromRGB(250, 204, 21), 4)
addHdrPx("FlankR3Sp", UDim2.new(0, 2, 0, 2), UDim2.new(1, -40, 0.5, -1), Color3.fromRGB(255, 255, 255), 5)

local function addTitleLayer(lName, dx, dy, col, zIdx, strokeCol, strokeTrans)
	local tl = Instance.new("TextLabel")
	tl.Name = lName
	tl.AnchorPoint = Vector2.new(0.5, 0.5)
	tl.Position = UDim2.new(0.5, dx, 0.5, dy)
	tl.Size = UDim2.new(0, 236, 1, 0)
	tl.BackgroundTransparency = 1
	tl.Font = Enum.Font.Arcade
	tl.TextSize = 18
	tl.Text = "PIXEL HUB"
	tl.TextColor3 = col
	tl.TextXAlignment = Enum.TextXAlignment.Center
	tl.TextYAlignment = Enum.TextYAlignment.Center
	tl.ZIndex = zIdx
	if strokeCol then
		tl.TextStrokeColor3 = strokeCol
		tl.TextStrokeTransparency = strokeTrans or 0.15
	end
	tl.Parent = hubHdr
	return tl
end
addTitleLayer("TitleShadow", 3, 2, Color3.fromRGB(8, 5, 4), 4)
addTitleLayer("TitleExtrude2", 2, 1, Color3.fromRGB(153, 27, 27), 5)
addTitleLayer("TitleExtrude1", 1, 0, Color3.fromRGB(234, 88, 12), 6)
addTitleLayer("TitleBoldFill", -1, -1, Color3.fromRGB(250, 204, 21), 7)
local titleFace = addTitleLayer("TitleFace", 0, -1, Color3.fromRGB(255, 255, 255), 8, Color3.fromRGB(20, 10, 8), 0.15)
local titleFaceGrad = Instance.new("UIGradient")
titleFaceGrad.Rotation = 90
titleFaceGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.35, Color3.fromRGB(254, 240, 138)),
	ColorSequenceKeypoint.new(0.72, Color3.fromRGB(250, 204, 21)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(251, 146, 60)),
})
titleFaceGrad.Parent = titleFace

local headerDivider = Instance.new("Frame")
headerDivider.Name = "HeaderDivider"
headerDivider.Position = UDim2.new(0, 7, 0, 32)
headerDivider.Size = UDim2.new(1, -14, 0, 1)
headerDivider.BackgroundColor3 = Color3.fromRGB(120, 86, 60)
headerDivider.BackgroundTransparency = 0.25
headerDivider.BorderSizePixel = 0
headerDivider.ZIndex = 3
headerDivider.Parent = inner

-- Pose Timer & Server Meta
local skText = Instance.new("TextLabel")
skText.Name = "SKTimerText"
skText.Position = UDim2.new(0, 8, 0, 37)
skText.Size = UDim2.new(0, 178, 0, 24)
skText.BackgroundTransparency = 1
skText.Font = BOLD_FONT
skText.TextSize = 15
skText.TextColor3 = Color3.fromRGB(250, 204, 21)
skText.TextXAlignment = Enum.TextXAlignment.Left
skText.TextYAlignment = Enum.TextYAlignment.Center
skText.TextTruncate = Enum.TextTruncate.AtEnd
skText.ZIndex = 4
skText.Text = "[SK] --:--"
skText.Parent = inner

local metaText = Instance.new("TextLabel")
metaText.Name = "ServerMetaText"
metaText.AnchorPoint = Vector2.new(1, 0)
metaText.Position = UDim2.new(1, -8, 0, 37)
metaText.Size = UDim2.new(0, 200, 0, 24)
metaText.BackgroundTransparency = 1
metaText.Font = BOLD_FONT
metaText.TextSize = 12
metaText.TextColor3 = Color3.fromRGB(229, 231, 235)
metaText.TextXAlignment = Enum.TextXAlignment.Right
metaText.TextYAlignment = Enum.TextYAlignment.Center
metaText.TextTruncate = Enum.TextTruncate.AtEnd
metaText.ZIndex = 4
metaText.Text = "#------ • 0/12 • HOP:0"
metaText.Parent = inner

-- HP Strip
local hpBg = Instance.new("Frame")
hpBg.Name = "BossHpStrip"
hpBg.Position = UDim2.new(0, 7, 0, 65)
hpBg.Size = UDim2.new(1, -14, 0, 25)
hpBg.BackgroundColor3 = Color3.fromRGB(28, 22, 20)
hpBg.BackgroundTransparency = 0.06
hpBg.BorderSizePixel = 0
hpBg.ClipsDescendants = true
hpBg.ZIndex = 3
hpBg.Parent = inner

local hpFill = Instance.new("Frame")
hpFill.Name = "BossHpFill"
hpFill.Position = UDim2.new(0, 0, 0, 0)
hpFill.Size = UDim2.new(0, 0, 1, 0)
hpFill.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
hpFill.BackgroundTransparency = 0.38
hpFill.BorderSizePixel = 0
hpFill.ZIndex = 3
hpFill.Parent = hpBg

local hpLbl = Instance.new("TextLabel")
hpLbl.Name = "BossHpText"
hpLbl.Position = UDim2.new(0, 8, 0, 0)
hpLbl.Size = UDim2.new(1, -16, 1, 0)
hpLbl.BackgroundTransparency = 1
hpLbl.Font = BOLD_FONT
hpLbl.TextSize = 13
hpLbl.TextColor3 = Color3.fromRGB(245, 245, 244)
hpLbl.TextXAlignment = Enum.TextXAlignment.Left
hpLbl.TextYAlignment = Enum.TextYAlignment.Center
hpLbl.TextTruncate = Enum.TextTruncate.AtEnd
hpLbl.ZIndex = 5
hpLbl.Text = "HP HD/SK: ĐANG TẢI..."
hpLbl.Parent = hpBg

-- Status Strip
local statusBg = Instance.new("Frame")
statusBg.Name = "StatusStrip"
statusBg.Position = UDim2.new(0, 7, 0, 94)
statusBg.Size = UDim2.new(1, -14, 0, 28)
statusBg.BackgroundColor3 = Color3.fromRGB(24, 19, 17)
statusBg.BackgroundTransparency = 0.06
statusBg.BorderSizePixel = 0
statusBg.ZIndex = 3
statusBg.Parent = inner

local statusLbl = Instance.new("TextLabel")
statusLbl.Name = "StatusLineText"
statusLbl.Position = UDim2.new(0, 8, 0, 0)
statusLbl.Size = UDim2.new(1, -16, 1, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = BOLD_FONT
statusLbl.TextSize = 12
statusLbl.TextColor3 = Color3.fromRGB(254, 240, 138)
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextYAlignment = Enum.TextYAlignment.Center
statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
statusLbl.ZIndex = 4
statusLbl.Text = "Khởi động Pose + API Combo..."
statusLbl.Parent = statusBg

local divider = Instance.new("Frame")
divider.Name = "Divider"
divider.Position = UDim2.new(0, 7, 0, 126)
divider.Size = UDim2.new(1, -14, 0, 1)
divider.BackgroundColor3 = Color3.fromRGB(98, 76, 62)
divider.BackgroundTransparency = 0.2
divider.BorderSizePixel = 0
divider.ZIndex = 3
divider.Parent = inner

local subLeft = Instance.new("TextLabel")
subLeft.Name = "ItemsHeader"
subLeft.Position = UDim2.new(0, 8, 0, 130)
subLeft.Size = UDim2.new(0, 214, 0, 17)
subLeft.BackgroundTransparency = 1
subLeft.Font = BOLD_FONT
subLeft.TextSize = 12
subLeft.TextColor3 = Color3.fromRGB(251, 146, 60)
subLeft.TextXAlignment = Enum.TextXAlignment.Left
subLeft.TextTruncate = Enum.TextTruncate.AtEnd
subLeft.ZIndex = 4
subLeft.Text = "ITEMS • ĐẢO: Chưa nổi"
subLeft.Parent = inner

local accLbl = Instance.new("TextLabel")
accLbl.Name = "AccountName"
accLbl.AnchorPoint = Vector2.new(1, 0)
accLbl.Position = UDim2.new(1, -8, 0, 130)
accLbl.Size = UDim2.new(0, 160, 0, 17)
accLbl.BackgroundTransparency = 1
accLbl.Font = BOLD_FONT
accLbl.TextSize = 12
accLbl.TextColor3 = Color3.fromRGB(214, 211, 209)
accLbl.TextXAlignment = Enum.TextXAlignment.Right
accLbl.TextTruncate = Enum.TextTruncate.AtEnd
accLbl.ZIndex = 4
accLbl.Text = ACCOUNT_NAME
accLbl.Parent = inner

-- 4 Material Cards
local trackedDefs = {
	{ id = "Fin", statKey = "skFin", display = "SK Fin", accent = Color3.fromRGB(250, 204, 21), col = 0, row = 0 },
	{ id = "Tail", statKey = "hydraTail", display = "Hydra Tail", accent = Color3.fromRGB(52, 211, 153), col = 1, row = 0 },
	{ id = "Wraith", statKey = "seaWraith", display = "Sea Wraith", accent = Color3.fromRGB(251, 146, 60), col = 0, row = 1 },
	{ id = "Blood", statKey = "skBlood", display = "SK Blood", accent = Color3.fromRGB(248, 113, 113), col = 1, row = 1 },
}

local countLabels = {}
for _, def in ipairs(trackedDefs) do
	local cell = Instance.new("Frame")
	cell.Name = "ItemCell_" .. def.id
	cell.Size = UDim2.new(0, 185, 0, 28)
	cell.Position = UDim2.new(0, 7 + def.col * 191, 0, 150 + def.row * 32)
	cell.BackgroundColor3 = Color3.fromRGB(22, 18, 16)
	cell.BackgroundTransparency = 0.10
	cell.BorderSizePixel = 0
	cell.ZIndex = 3
	cell.Parent = inner

	local pip = Instance.new("Frame")
	pip.Name = "Pip"
	pip.Size = UDim2.new(0, 3, 0, 16)
	pip.Position = UDim2.new(0, 5, 0.5, -8)
	pip.BackgroundColor3 = def.accent
	pip.BorderSizePixel = 0
	pip.ZIndex = 4
	pip.Parent = cell

	local nLbl = Instance.new("TextLabel")
	nLbl.Name = "ItemName"
	nLbl.Position = UDim2.new(0, 13, 0, 0)
	nLbl.Size = UDim2.new(0, 108, 1, 0)
	nLbl.BackgroundTransparency = 1
	nLbl.Font = BOLD_FONT
	nLbl.TextSize = 13
	nLbl.TextColor3 = Color3.fromRGB(245, 245, 244)
	nLbl.TextXAlignment = Enum.TextXAlignment.Left
	nLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nLbl.Text = def.display
	nLbl.ZIndex = 4
	nLbl.Parent = cell

	local vLbl = Instance.new("TextLabel")
	vLbl.Name = "ItemCount"
	vLbl.AnchorPoint = Vector2.new(1, 0)
	vLbl.Position = UDim2.new(1, -7, 0, 0)
	vLbl.Size = UDim2.new(0, 56, 1, 0)
	vLbl.BackgroundTransparency = 1
	vLbl.Font = BOLD_FONT
	vLbl.TextSize = 14
	vLbl.TextColor3 = def.accent
	vLbl.TextXAlignment = Enum.TextXAlignment.Right
	vLbl.Text = "x0"
	vLbl.ZIndex = 4
	vLbl.Parent = cell
	countLabels[def.statKey] = vLbl
end

local dividerChests = Instance.new("Frame")
dividerChests.Name = "DividerChests"
dividerChests.Position = UDim2.new(0, 7, 0, 215)
dividerChests.Size = UDim2.new(1, -14, 0, 1)
dividerChests.BackgroundColor3 = Color3.fromRGB(98, 76, 62)
dividerChests.BackgroundTransparency = 0.25
dividerChests.BorderSizePixel = 0
dividerChests.ZIndex = 3
dividerChests.Parent = inner

-- 2 Pixel Chest Tiles
local chestTileDefs = {
	{
		id = "HD",
		statKey = "chestHD",
		name = "ChestCell_HD",
		label = "RƯƠNG HD",
		col = 0,
		borderCol = Color3.fromRGB(52, 211, 153),
		notchCol = Color3.fromRGB(250, 204, 21),
		bgCol = Color3.fromRGB(15, 24, 21),
		lidCol = Color3.fromRGB(52, 211, 153),
		bodyCol = Color3.fromRGB(15, 118, 110),
		valCol = Color3.fromRGB(52, 211, 153),
	},
	{
		id = "SK",
		statKey = "chestSK",
		name = "ChestCell_SK",
		label = "RƯƠNG SK",
		col = 1,
		borderCol = Color3.fromRGB(251, 146, 60),
		notchCol = Color3.fromRGB(250, 204, 21),
		bgCol = Color3.fromRGB(28, 18, 13),
		lidCol = Color3.fromRGB(250, 204, 21),
		bodyCol = Color3.fromRGB(194, 65, 12),
		valCol = Color3.fromRGB(250, 204, 21),
	},
}

local chestCountLabels = {}
for _, cDef in ipairs(chestTileDefs) do
	local tile = Instance.new("Frame")
	tile.Name = cDef.name
	tile.Position = UDim2.new(0, 7 + cDef.col * 191, 0, 221)
	tile.Size = UDim2.new(0, 185, 0, 36)
	tile.BackgroundTransparency = 1
	tile.BorderSizePixel = 0
	tile.ZIndex = 3
	tile.Parent = inner

	local function addTilePx(pName, pSize, pPos, pCol, pZ, pTrans, pParent)
		local pf = Instance.new("Frame")
		pf.Name = pName
		pf.Size = pSize
		pf.Position = pPos
		pf.BackgroundColor3 = pCol
		pf.BackgroundTransparency = pTrans or 0
		pf.BorderSizePixel = 0
		pf.ZIndex = pZ
		pf.Parent = pParent or tile
		return pf
	end

	addTilePx("PxTop", UDim2.new(1, -8, 0, 2), UDim2.new(0, 4, 0, 0), cDef.borderCol, 6)
	addTilePx("PxBottom", UDim2.new(1, -8, 0, 2), UDim2.new(0, 4, 1, -2), cDef.borderCol, 6)
	addTilePx("PxLeft", UDim2.new(0, 2, 1, -8), UDim2.new(0, 0, 0, 4), cDef.borderCol, 6)
	addTilePx("PxRight", UDim2.new(0, 2, 1, -8), UDim2.new(1, -2, 0, 4), cDef.borderCol, 6)
	addTilePx("PxTL", UDim2.new(0, 2, 0, 2), UDim2.new(0, 2, 0, 2), cDef.notchCol, 6)
	addTilePx("PxTR", UDim2.new(0, 2, 0, 2), UDim2.new(1, -4, 0, 2), cDef.notchCol, 6)
	addTilePx("PxBL", UDim2.new(0, 2, 0, 2), UDim2.new(0, 2, 1, -4), cDef.notchCol, 6)
	addTilePx("PxBR", UDim2.new(0, 2, 0, 2), UDim2.new(1, -4, 1, -4), cDef.notchCol, 6)

	local tileBg = addTilePx("TileBg", UDim2.new(1, -4, 1, -4), UDim2.new(0, 2, 0, 2), cDef.bgCol, 3, 0.06)
	addTilePx("TopHighlight", UDim2.new(1, -6, 0, 1), UDim2.new(0, 3, 0, 1), Color3.fromRGB(255, 255, 255), 4, 0.82, tileBg)

	local chestIcon = addTilePx("ChestIcon", UDim2.new(0, 14, 0, 12), UDim2.new(0, 8, 0.5, -6), Color3.fromRGB(10, 9, 8), 5)
	addTilePx("Lid", UDim2.new(0, 10, 0, 4), UDim2.new(0, 2, 0, 2), cDef.lidCol, 6, 0, chestIcon)
	addTilePx("LidShine", UDim2.new(0, 8, 0, 1), UDim2.new(0, 3, 0, 2), Color3.fromRGB(254, 240, 138), 7, 0.25, chestIcon)
	addTilePx("Body", UDim2.new(0, 10, 0, 4), UDim2.new(0, 2, 0, 7), cDef.bodyCol, 6, 0, chestIcon)
	addTilePx("Clasp", UDim2.new(0, 2, 0, 4), UDim2.new(0, 6, 0, 5), Color3.fromRGB(255, 255, 255), 8, 0, chestIcon)

	local cNameLbl = Instance.new("TextLabel")
	cNameLbl.Name = "ChestName"
	cNameLbl.Position = UDim2.new(0, 26, 0, 0)
	cNameLbl.Size = UDim2.new(0, 88, 1, 0)
	cNameLbl.BackgroundTransparency = 1
	cNameLbl.Font = BOLD_FONT
	cNameLbl.TextSize = 13
	cNameLbl.TextColor3 = Color3.fromRGB(245, 245, 244)
	cNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	cNameLbl.TextYAlignment = Enum.TextYAlignment.Center
	cNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	cNameLbl.ZIndex = 5
	cNameLbl.Text = cDef.label
	cNameLbl.Parent = tile

	local cBox = Instance.new("Frame")
	cBox.Name = "ChestCountBox"
	cBox.AnchorPoint = Vector2.new(1, 0.5)
	cBox.Position = UDim2.new(1, -6, 0.5, 0)
	cBox.Size = UDim2.new(0, 62, 0, 22)
	cBox.BackgroundColor3 = Color3.fromRGB(10, 9, 8)
	cBox.BackgroundTransparency = 0.04
	cBox.BorderSizePixel = 0
	cBox.ZIndex = 4
	cBox.Parent = tile
	addTilePx("BoxTop", UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 0, 0), cDef.borderCol, 5, 0.35, cBox)
	addTilePx("BoxBottom", UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 1, -1), cDef.borderCol, 5, 0.35, cBox)
	addTilePx("BoxLeft", UDim2.new(0, 1, 1, 0), UDim2.new(0, 0, 0, 0), cDef.borderCol, 5, 0.35, cBox)
	addTilePx("BoxRight", UDim2.new(0, 1, 1, 0), UDim2.new(1, -1, 0, 0), cDef.borderCol, 5, 0.35, cBox)

	local cValLbl = Instance.new("TextLabel")
	cValLbl.Name = "ChestCount"
	cValLbl.Size = UDim2.new(1, -4, 1, 0)
	cValLbl.Position = UDim2.new(0, 2, 0, 0)
	cValLbl.BackgroundTransparency = 1
	cValLbl.Font = BOLD_FONT
	cValLbl.TextSize = 14
	cValLbl.TextColor3 = cDef.valCol
	cValLbl.TextXAlignment = Enum.TextXAlignment.Center
	cValLbl.TextYAlignment = Enum.TextYAlignment.Center
	cValLbl.Text = "x0"
	cValLbl.ZIndex = 6
	cValLbl.Parent = cBox
	chestCountLabels[cDef.statKey] = cValLbl
end

-- Mode Selector Row (HYDRA / SEA KING / CẢ 2)
local dividerMode = Instance.new("Frame")
dividerMode.Name = "DividerMode"
dividerMode.Position = UDim2.new(0, 7, 0, 261)
dividerMode.Size = UDim2.new(1, -14, 0, 1)
dividerMode.BackgroundColor3 = Color3.fromRGB(98, 76, 62)
dividerMode.BackgroundTransparency = 0.25
dividerMode.BorderSizePixel = 0
dividerMode.ZIndex = 3
dividerMode.Parent = inner

local modeRow = Instance.new("Frame")
modeRow.Name = "ModeSelectorRow"
modeRow.Position = UDim2.new(0, 7, 0, 265)
modeRow.Size = UDim2.new(1, -14, 0, 24)
modeRow.BackgroundTransparency = 1
modeRow.BorderSizePixel = 0
modeRow.ZIndex = 3
modeRow.Parent = inner

local function makeModeBtn(name, text, xPos, wSize)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Position = UDim2.new(0, xPos, 0, 0)
	b.Size = UDim2.new(0, wSize, 1, 0)
	b.BackgroundColor3 = Color3.fromRGB(22, 18, 16)
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Font = BOLD_FONT
	b.TextSize = 11
	b.TextColor3 = Color3.fromRGB(214, 211, 209)
	b.Text = text
	b.ZIndex = 5
	b.Parent = modeRow
	local edge = Instance.new("UIStroke")
	edge.Color = Color3.fromRGB(98, 76, 62)
	edge.Thickness = 1
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = b
	return b, edge
end

local ModeHydraBtn, ModeHydraEdge = makeModeBtn("ModeHydra", "HYDRA", 0, 121)
local ModeSkBtn, ModeSkEdge = makeModeBtn("ModeSK", "SEA KING", 127, 122)
local ModeBothBtn, ModeBothEdge = makeModeBtn("ModeBoth", "CẢ 2", 255, 121)

-- Auto Hop Control Row
local dividerHopCtrl = Instance.new("Frame")
dividerHopCtrl.Name = "DividerHopCtrl"
dividerHopCtrl.Position = UDim2.new(0, 7, 0, 293)
dividerHopCtrl.Size = UDim2.new(1, -14, 0, 1)
dividerHopCtrl.BackgroundColor3 = Color3.fromRGB(98, 76, 62)
dividerHopCtrl.BackgroundTransparency = 0.25
dividerHopCtrl.BorderSizePixel = 0
dividerHopCtrl.ZIndex = 3
dividerHopCtrl.Parent = inner

local hopCtrlRow = Instance.new("Frame")
hopCtrlRow.Name = "HopControlRow"
hopCtrlRow.Position = UDim2.new(0, 7, 0, 297)
hopCtrlRow.Size = UDim2.new(1, -14, 0, 24)
hopCtrlRow.BackgroundColor3 = Color3.fromRGB(20, 16, 14)
hopCtrlRow.BackgroundTransparency = 0.06
hopCtrlRow.BorderSizePixel = 0
hopCtrlRow.ZIndex = 3
hopCtrlRow.Parent = inner

local hopLed = Instance.new("Frame")
hopLed.Name = "HopLed"
hopLed.Position = UDim2.new(0, 7, 0.5, -3)
hopLed.Size = UDim2.new(0, 6, 0, 6)
hopLed.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
hopLed.BorderSizePixel = 0
hopLed.ZIndex = 5
hopLed.Parent = hopCtrlRow

local hopCtrlLbl = Instance.new("TextLabel")
hopCtrlLbl.Name = "HopCtrlLabel"
hopCtrlLbl.Position = UDim2.new(0, 18, 0, 0)
hopCtrlLbl.Size = UDim2.new(1, -112, 1, 0)
hopCtrlLbl.BackgroundTransparency = 1
hopCtrlLbl.Font = BOLD_FONT
hopCtrlLbl.TextSize = 12
hopCtrlLbl.TextColor3 = Color3.fromRGB(229, 231, 235)
hopCtrlLbl.TextXAlignment = Enum.TextXAlignment.Left
hopCtrlLbl.TextYAlignment = Enum.TextYAlignment.Center
hopCtrlLbl.TextTruncate = Enum.TextTruncate.AtEnd
hopCtrlLbl.ZIndex = 5
hopCtrlLbl.Text = "AUTO HOP • Đang bật (nhấn để dừng)"
hopCtrlLbl.Parent = hopCtrlRow

local hopToggleBtn = Instance.new("TextButton")
hopToggleBtn.Name = "HopToggleBtn"
hopToggleBtn.AnchorPoint = Vector2.new(1, 0.5)
hopToggleBtn.Position = UDim2.new(1, -3, 0.5, 0)
hopToggleBtn.Size = UDim2.new(0, 86, 0, 20)
hopToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 78, 56)
hopToggleBtn.BorderSizePixel = 0
hopToggleBtn.AutoButtonColor = false
hopToggleBtn.Font = BOLD_FONT
hopToggleBtn.TextSize = 11
hopToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hopToggleBtn.TextXAlignment = Enum.TextXAlignment.Center
hopToggleBtn.TextYAlignment = Enum.TextYAlignment.Center
hopToggleBtn.ZIndex = 6
hopToggleBtn.Text = "● ĐANG BẬT"
hopToggleBtn.Parent = hopCtrlRow

local hopBtnEdges = {}
local function addHopBtnEdge(eName, eSize, ePos)
	local ef = Instance.new("Frame")
	ef.Name = eName
	ef.Size = eSize
	ef.Position = ePos
	ef.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
	ef.BorderSizePixel = 0
	ef.ZIndex = 7
	ef.Parent = hopToggleBtn
	hopBtnEdges[#hopBtnEdges + 1] = ef
	return ef
end
addHopBtnEdge("BtnTop", UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 0, 0))
addHopBtnEdge("BtnBot", UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 1, -1))
addHopBtnEdge("BtnLeft", UDim2.new(0, 1, 1, 0), UDim2.new(0, 0, 0, 0))
addHopBtnEdge("BtnRight", UDim2.new(0, 1, 1, 0), UDim2.new(1, -1, 0, 0))

-- Draggable CardRoot
do
	local draggingCard = false
	local dragInputCard = nil
	local dragStartCard = nil
	local startPosCard = nil
	card.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingCard = true
			dragInputCard = input
			dragStartCard = input.Position
			startPosCard = card.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not draggingCard or isDestroyed then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInputCard then
			local delta = input.Position - dragStartCard
			local sc = cardUiScale.Scale
			local nx, ny = clampCardToViewport(startPosCard.X.Offset + (delta.X / sc), startPosCard.Y.Offset + (delta.Y / sc))
			card.Position = UDim2.new(0, nx, 0, ny)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == dragInputCard or (dragInputCard and input.UserInputType == Enum.UserInputType.MouseButton1) then
			draggingCard = false
			dragInputCard = nil
		end
	end)
end

-- PixelToggleBtn (Bacon Art 44x44)
local function clampTogglePos(px, py)
	local camT = workspace.CurrentCamera
	local vpT = camT and camT.ViewportSize
	local vpX = (vpT and vpT.X and vpT.X > 100) and vpT.X or 1280
	local vpY = (vpT and vpT.Y and vpT.Y > 100) and vpT.Y or 720
	return math.clamp(math.floor(px + 0.5), 4, math.max(4, math.floor(vpX) - 48)),
		math.clamp(math.floor(py + 0.5), 4, math.max(4, math.floor(vpY) - 48))
end

local toggleBtn = Instance.new("Frame")
toggleBtn.Name = "PixelToggleBtn"
toggleBtn.Size = UDim2.new(0, 44, 0, 44)
toggleBtn.Position = UDim2.new(0, 416, 0, 14)
toggleBtn.BackgroundTransparency = 1
toggleBtn.BorderSizePixel = 0
toggleBtn.Active = true
toggleBtn.ZIndex = 10
toggleBtn.Parent = ScreenGui

local btnBorderPieces = {}
local function makeBtnBorderPiece(pName, pSize, pPos, rotOff, isNotch)
	local f = Instance.new("Frame")
	f.Name = pName
	f.Size = pSize
	f.Position = pPos
	f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	f.BorderSizePixel = 0
	f.ZIndex = 12
	f.Parent = toggleBtn
	local g = Instance.new("UIGradient")
	g.Color = pixelPalette
	g.Rotation = rotOff or 0
	g.Parent = f
	btnBorderPieces[#btnBorderPieces + 1] = { frame = f, grad = g, isNotch = (isNotch == true) }
	return f
end
makeBtnBorderPiece("PxTop", UDim2.new(1, -8, 0, 2), UDim2.new(0, 4, 0, 0), 0, false)
makeBtnBorderPiece("PxBottom", UDim2.new(1, -8, 0, 2), UDim2.new(0, 4, 1, -2), 180, false)
makeBtnBorderPiece("PxLeft", UDim2.new(0, 2, 1, -8), UDim2.new(0, 0, 0, 4), 90, false)
makeBtnBorderPiece("PxRight", UDim2.new(0, 2, 1, -8), UDim2.new(1, -2, 0, 4), 270, false)
makeBtnBorderPiece("PxTL", UDim2.new(0, 2, 0, 2), UDim2.new(0, 2, 0, 2), 45, true)
makeBtnBorderPiece("PxTR", UDim2.new(0, 2, 0, 2), UDim2.new(1, -4, 0, 2), 135, true)
makeBtnBorderPiece("PxBL", UDim2.new(0, 2, 0, 2), UDim2.new(0, 2, 1, -4), 225, true)
makeBtnBorderPiece("PxBR", UDim2.new(0, 2, 0, 2), UDim2.new(1, -4, 1, -4), 315, true)

local BTN_BG_IDLE = Color3.fromRGB(16, 13, 12)
local BTN_BG_HOVER = Color3.fromRGB(30, 24, 21)
local BTN_BG_PRESS = Color3.fromRGB(38, 30, 25)
local btnBg = Instance.new("Frame")
btnBg.Name = "BtnBg"
btnBg.Size = UDim2.new(1, -4, 1, -4)
btnBg.Position = UDim2.new(0, 2, 0, 2)
btnBg.BackgroundColor3 = BTN_BG_IDLE
btnBg.BackgroundTransparency = 0.04
btnBg.BorderSizePixel = 0
btnBg.ZIndex = 10
btnBg.Parent = toggleBtn

local btnTopHi = Instance.new("Frame")
btnTopHi.Name = "TopHighlight"
btnTopHi.Size = UDim2.new(1, -6, 0, 1)
btnTopHi.Position = UDim2.new(0, 3, 0, 1)
btnTopHi.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
btnTopHi.BackgroundTransparency = 0.80
btnTopHi.BorderSizePixel = 0
btnTopHi.ZIndex = 11
btnTopHi.Parent = btnBg

local baconArt = Instance.new("Frame")
baconArt.Name = "BaconArt"
baconArt.Size = UDim2.new(0, 28, 0, 28)
baconArt.Position = UDim2.new(0, 8, 0, 8)
baconArt.BackgroundTransparency = 1
baconArt.BorderSizePixel = 0
baconArt.ZIndex = 11
baconArt.Parent = toggleBtn

local baconPal = {
	D = Color3.fromRGB(74, 37, 17),
	B = Color3.fromRGB(122, 66, 29),
	H = Color3.fromRGB(168, 97, 48),
	L = Color3.fromRGB(201, 130, 73),
	S = Color3.fromRGB(244, 206, 156),
	W = Color3.fromRGB(226, 181, 126),
	E = Color3.fromRGB(24, 20, 18),
	K = Color3.fromRGB(37, 42, 52),
	C = Color3.fromRGB(59, 130, 246),
}
local baconRows = {
	"...DD.DDD.D...",
	"..DBBHBLBBHD..",
	".DBBHLLBBHBBD.",
	".DBBHBHBBHBBD.",
	".DBBSHBBHSBBD.",
	".DBSSSSSSSSBD.",
	".DWSESSSSESWD.",
	".DWSESSSSESWD.",
	"..WSSSSSSSSW..",
	"..WSESSSSESW..",
	"...WSEEEESW...",
	"....WWWWWW....",
	"..KKKCCCCKKK..",
	".KKKKCCCCKKKK.",
}
for rIdx = 1, #baconRows do
	local rowStr = baconRows[rIdx]
	local col = 1
	local rowLen = #rowStr
	while col <= rowLen do
		local ch = rowStr:sub(col, col)
		local pCol = baconPal[ch]
		if pCol then
			local runEnd = col
			while runEnd < rowLen and rowStr:sub(runEnd + 1, runEnd + 1) == ch do
				runEnd = runEnd + 1
			end
			local pf = Instance.new("Frame")
			pf.Name = "Px"
			pf.Position = UDim2.new(0, (col - 1) * 2, 0, (rIdx - 1) * 2)
			pf.Size = UDim2.new(0, (runEnd - col + 1) * 2, 0, 2)
			pf.BackgroundColor3 = pCol
			pf.BorderSizePixel = 0
			pf.ZIndex = 11
			pf.Parent = baconArt
			col = runEnd + 1
		else
			col = col + 1
		end
	end
end

local dotBg = Instance.new("Frame")
dotBg.Name = "StatusDot"
dotBg.Size = UDim2.new(0, 6, 0, 6)
dotBg.Position = UDim2.new(1, -9, 1, -9)
dotBg.BackgroundColor3 = Color3.fromRGB(10, 9, 8)
dotBg.BorderSizePixel = 0
dotBg.ZIndex = 13
dotBg.Parent = toggleBtn

local dotCore = Instance.new("Frame")
dotCore.Name = "DotCore"
dotCore.Size = UDim2.new(0, 4, 0, 4)
dotCore.Position = UDim2.new(0, 1, 0, 1)
dotCore.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
dotCore.BorderSizePixel = 0
dotCore.ZIndex = 14
dotCore.Parent = dotBg

local LED_ON = Color3.fromRGB(74, 222, 128)
local LED_OFF = Color3.fromRGB(239, 68, 68)
local EDGE_OFF = Color3.fromRGB(239, 68, 68)
local NOTCH_OFF = Color3.fromRGB(250, 204, 21)
local WHITE_COL = Color3.fromRGB(255, 255, 255)

local function setHudCardVisible(visible)
	local isVis = (visible == true)
	card.Visible = isVis
	dotCore.BackgroundColor3 = isVis and LED_ON or LED_OFF
	for bi = 1, #btnBorderPieces do
		local bp = btnBorderPieces[bi]
		if bp and bp.frame and bp.frame.Parent and bp.grad then
			if isVis then
				bp.grad.Enabled = true
				bp.frame.BackgroundColor3 = WHITE_COL
			else
				bp.grad.Enabled = false
				bp.frame.BackgroundColor3 = bp.isNotch and NOTCH_OFF or EDGE_OFF
			end
		end
	end
end

local hitBtn = Instance.new("TextButton")
hitBtn.Name = "HitBtn"
hitBtn.Size = UDim2.new(1, 0, 1, 0)
hitBtn.BackgroundTransparency = 1
hitBtn.Text = ""
hitBtn.Font = BOLD_FONT
hitBtn.AutoButtonColor = false
hitBtn.ZIndex = 15
hitBtn.Parent = toggleBtn

do
	local draggingToggle = false
	local dragMovedToggle = false
	local dragInputToggle = nil
	local dragStartToggle = nil
	local startPosToggle = nil
	local hoveringToggle = false

	hitBtn.MouseEnter:Connect(function()
		hoveringToggle = true
		if not draggingToggle then btnBg.BackgroundColor3 = BTN_BG_HOVER end
	end)
	hitBtn.MouseLeave:Connect(function()
		hoveringToggle = false
		if not draggingToggle then btnBg.BackgroundColor3 = BTN_BG_IDLE end
	end)
	hitBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingToggle = true
			dragMovedToggle = false
			dragInputToggle = input
			dragStartToggle = input.Position
			startPosToggle = toggleBtn.Position
			btnBg.BackgroundColor3 = BTN_BG_PRESS
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not draggingToggle or isDestroyed then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInputToggle then
			local delta = input.Position - dragStartToggle
			if delta.Magnitude >= 6 then
				dragMovedToggle = true
				local nx, ny = clampTogglePos(startPosToggle.X.Offset + delta.X, startPosToggle.Y.Offset + delta.Y)
				toggleBtn.Position = UDim2.new(0, nx, 0, ny)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if not draggingToggle then return end
		if input == dragInputToggle or (dragInputToggle and input.UserInputType == Enum.UserInputType.MouseButton1) then
			draggingToggle = false
			dragInputToggle = nil
			btnBg.BackgroundColor3 = hoveringToggle and BTN_BG_HOVER or BTN_BG_IDLE
			if not dragMovedToggle then
				setHudCardVisible(not card.Visible)
			end
		end
	end)
end

-- Gradient Animation Loop
task.spawn(function()
	local phase = 0
	while not isDestroyed and ScreenGui and ScreenGui.Parent do
		if ScreenGui.Enabled then
			phase = (phase + 0.08) % 1.0
			local offX = (phase * 2.0) - 1.0
			if card.Visible then
				for i = 1, #borderGrads do
					local bgItem = borderGrads[i]
					if bgItem and bgItem.grad and bgItem.grad.Parent then
						bgItem.grad.Offset = Vector2.new(offX, 0)
					end
				end
			end
			for i = 1, #btnBorderPieces do
				local bp = btnBorderPieces[i]
				if bp and bp.grad and bp.grad.Enabled and bp.grad.Parent then
					bp.grad.Offset = Vector2.new(offX, 0)
				end
			end
		end
		task.wait(0.08)
	end
end)

local function refreshUI()
	if isDestroyed then return end
	local isHydraTag = (uiState.bossTag == "[HD]")
	skText.Text = string.format("%s %s", uiState.bossTag, uiState.poseText)
	skText.TextColor3 = isHydraTag and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(250, 204, 21)

	local shortJob = CURRENT_JOB_ID ~= "" and string.sub(CURRENT_JOB_ID, 1, 6) or "------"
	local pCount = #Players:GetPlayers()
	local maxP = Players.MaxPlayers > 0 and Players.MaxPlayers or 12
	local apiMark = apiConnected and "✓" or "…"
	local srcTag = uiState.serverSource == "API" and "API" or "HOP"
	metaText.Text = string.format("#%s • %d/%d • %s:%d%s", shortJob, pCount, maxP, srcTag, uiState.apiTotalServers, apiMark)

	hpLbl.Text = uiState.hpLine
	local frac = math.clamp(tonumber(uiState.hpFrac) or 0, 0, 1)
	hpFill.Size = UDim2.new(frac, 0, 1, 0)
	hpFill.BackgroundColor3 = uiState.hpColor or Color3.fromRGB(34, 197, 94)

	statusLbl.Text = uiState.holdLine
	subLeft.Text = "ITEMS • ĐẢO: " .. uiState.islandText
	local role = tostring(uiState.accRole or (isRunning and "RẢNH" or "TẠM DỪNG"))
	if not isRunning then role = "TẠM DỪNG" end
	accLbl.Text = string.format("%s • [%s]", ACCOUNT_NAME, role)
	if role == "RẢNH" or role == "RẢNH (TP)" then
		accLbl.TextColor3 = Color3.fromRGB(74, 222, 128)
	elseif role == "CHỜ NHƯỜNG" or role == "SẴN SÀNG NHẬN" or role == "CHỜ NHẬN" then
		accLbl.TextColor3 = Color3.fromRGB(250, 204, 21)
	elseif role == "ĐÁNH BOSS" or role == "NHẶT RƯƠNG" then
		accLbl.TextColor3 = Color3.fromRGB(56, 189, 248)
	elseif role == "CHỜ BOSS" then
		accLbl.TextColor3 = Color3.fromRGB(251, 146, 60)
	elseif role == "TẠM DỪNG" then
		accLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
	else
		accLbl.TextColor3 = Color3.fromRGB(214, 211, 209)
	end

	for statKey, lbl in pairs(countLabels) do
		lbl.Text = "x" .. tostring(itemStats[statKey] or 0)
	end
	for statKey, lbl in pairs(chestCountLabels) do
		lbl.Text = "x" .. tostring(itemStats[statKey] or 0)
	end

	local function styleModeBtn(btn, edge, active, col)
		btn.BackgroundColor3 = active and col or Color3.fromRGB(22, 18, 16)
		btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(168, 162, 158)
		edge.Color = active and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(98, 76, 62)
	end
	styleModeBtn(ModeHydraBtn, ModeHydraEdge, CONFIG.BossMode == "HYDRA", Color3.fromRGB(15, 118, 110))
	styleModeBtn(ModeSkBtn, ModeSkEdge, CONFIG.BossMode == "SEAKING", Color3.fromRGB(194, 65, 12))
	styleModeBtn(ModeBothBtn, ModeBothEdge, CONFIG.BossMode == "BOTH", Color3.fromRGB(37, 99, 235))

	if isRunning then
		hopLed.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
		hopCtrlLbl.Text = string.format("AUTO HOP • Rảnh:%d | Chờ nhường:%d", tonumber(uiState.idleCount) or 0, tonumber(uiState.handoffCount) or 0)
		hopCtrlLbl.TextColor3 = Color3.fromRGB(229, 231, 235)
		hopToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 78, 56)
		hopToggleBtn.Text = "● ĐANG BẬT"
		for _, ef in ipairs(hopBtnEdges) do
			ef.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
		end
	else
		hopLed.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
		hopCtrlLbl.Text = "AUTO HOP • ĐÃ TẮT (Nhấn để bật lại)"
		hopCtrlLbl.TextColor3 = Color3.fromRGB(252, 165, 165)
		hopToggleBtn.BackgroundColor3 = Color3.fromRGB(110, 24, 24)
		hopToggleBtn.Text = "■ ĐÃ TẮT"
		for _, ef in ipairs(hopBtnEdges) do
			ef.BackgroundColor3 = Color3.fromRGB(248, 113, 113)
		end
	end
end

local function setBossMode(mode)
	if mode ~= "HYDRA" and mode ~= "SEAKING" and mode ~= "BOTH" then return end
	CONFIG.BossMode = mode
	saveBossMode(mode)
	if mode == "HYDRA" then
		uiState.holdLine = "Đã chuyển Mode: CHỈ HYDRA (giới hạn 10/12)"
	elseif mode == "SEAKING" then
		uiState.holdLine = "Đã chuyển Mode: CHỈ SEA KING (giới hạn 10/12)"
	else
		uiState.holdLine = "Đã chuyển Mode: CẢ 2 (HD + SK, 10/12)"
	end
	refreshUI()
end

ModeHydraBtn.MouseButton1Click:Connect(function() setBossMode("HYDRA") end)
ModeSkBtn.MouseButton1Click:Connect(function() setBossMode("SEAKING") end)
ModeBothBtn.MouseButton1Click:Connect(function() setBossMode("BOTH") end)

hopToggleBtn.MouseButton1Click:Connect(function()
	isRunning = not isRunning
	if isRunning then
		uiState.holdLine = "Đã bật lại AUTO HOP + API!"
	else
		uiState.holdLine = "Đã tạm dừng AUTO HOP (UI vẫn cập nhật)."
		task.spawn(function()
			apiRequest("POST", "/api/release", {
				jobId = CURRENT_JOB_ID,
				account = ACCOUNT_NAME,
				reason = "stopped",
			})
		end)
	end
	refreshUI()
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp or isDestroyed then return end
	if input.KeyCode == CONFIG.ToggleKey then
		setHudCardVisible(not card.Visible)
	end
end)

refreshUI()

return ScreenGui, refreshUI, setBossMode
end)()

-- ===================== THEO DÕI VẬT PHẨM & HUD REAL-TIME =====================
local materialsInitialized = false

local function syncMaterialCountsFromTbl(tbl)
	if type(tbl) ~= "table" then return end
	local fin, tail, wraith, blood = nil, nil, nil, nil
	for k, v in pairs(tbl) do
		local clean = string.lower(tostring(k)):gsub("[%s'_]", "")
		local num = tonumber(v) or 0
		if clean == "seakingsfin" or clean == "seakingfin" or clean == "skfin" then
			fin = num
		elseif clean == "hydrastail" or clean == "hydratail" then
			tail = num
		elseif clean == "seawraith" then
			wraith = num
		elseif clean == "seakingsblood" or clean == "seakingblood" or clean == "skblood" then
			blood = num
		end
	end
	if fin ~= nil then
		if materialsInitialized and fin > (itemStats.skFin or 0) then
			sendDropWebhook("Sea King's Fin", fin - (itemStats.skFin or 0), fin)
		end
		itemStats.skFin = fin
	end
	if tail ~= nil then
		if materialsInitialized and tail > (itemStats.hydraTail or 0) then
			sendDropWebhook("Hydra's Tail", tail - (itemStats.hydraTail or 0), tail)
		end
		itemStats.hydraTail = tail
	end
	if wraith ~= nil then itemStats.seaWraith = wraith end
	if blood ~= nil then itemStats.skBlood = blood end
end

local function syncMaterialsOnce()
	pcall(function()
		local ps = LocalPlayer:FindFirstChild("PlayerStats")
		local matVal = ps and ps:FindFirstChild("Material")
		if matVal and matVal:IsA("StringValue") and matVal.Value ~= "" then
			local ok, tbl = pcall(function() return HttpService:JSONDecode(matVal.Value) end)
			if ok and type(tbl) == "table" then
				syncMaterialCountsFromTbl(tbl)
			end
		end
		local inv = LocalPlayer:FindFirstChild("Inventory")
		if inv then
			local invTbl = {}
			for _, child in ipairs(inv:GetChildren()) do
				if child:IsA("IntValue") or child:IsA("NumberValue") then
					invTbl[child.Name] = child.Value
				end
			end
			syncMaterialCountsFromTbl(invTbl)
		end
	end)
end

task.spawn(function()
	local ps = LocalPlayer:WaitForChild("PlayerStats", 15)
	local matVal = ps and ps:WaitForChild("Material", 10)
	syncMaterialsOnce()
	materialsInitialized = true
	refreshUI()
	if matVal and matVal:IsA("StringValue") then
		matVal.Changed:Connect(function()
			if isDestroyed then return end
			syncMaterialsOnce()
			refreshUI()
		end)
	end
	local inv = LocalPlayer:FindFirstChild("Inventory")
	if inv then
		inv.ChildAdded:Connect(function()
			if isDestroyed then return end
			task.wait(0.1)
			syncMaterialsOnce()
			refreshUI()
		end)
	end
end)

local function updateHudLiveState()
	local poseText, poseSec, isHydra = getPoseSeaInfo()
	local boss = findActiveBoss()
	local island = isIslandSpawned()

	uiState.bossTag = isHydra and "[HD]" or "[SK]"
	uiState.poseText = poseText
	uiState.islandText = island and "Đã nổi" or "Chưa nổi"

	if boss then
		seenBossAlive = true
		uiState.spawnTimeText = "LIVE"
		local hum = boss:FindFirstChildOfClass("Humanoid")
		local frac = (hum and hum.MaxHealth > 0) and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 1
		local pct = math.floor(frac * 100)
		uiState.hpFrac = frac
		uiState.hpColor = (pct > 50 and Color3.fromRGB(34, 197, 94)) or (pct > 25 and Color3.fromRGB(250, 204, 21)) or Color3.fromRGB(239, 68, 68)
		uiState.hpLine = string.format("HP %s: %d%% • BOSS ĐANG SỐNG", isHydra and "HD" or "SK", pct)
	elseif poseSec and poseSec > 0 then
		uiState.hpFrac = 0
		uiState.spawnTimeText = os.date("%H:%M:%S", os.time() + poseSec)
		uiState.hpLine = string.format("CHỜ %s • Ra lúc: %s", isHydra and "HYDRA" or "SEA KING", uiState.spawnTimeText)
	elseif poseSec == 0 then
		uiState.hpFrac = 0
		uiState.spawnTimeText = "Đã ra"
		uiState.hpLine = string.format("%s: ĐÃ ĐẾN GIỜ RA BOSS", isHydra and "HYDRA" or "SEA KING")
	else
		uiState.spawnTimeText = "--:--:--"
		uiState.hpFrac = 0
		uiState.hpLine = "HP HD/SK: ĐANG TẢI POSE..."
	end
	return poseText, poseSec, isHydra, boss, island
end

-- ===================== REPORT & ASSIGN API =====================
local function reportCurrentServer()
	if CURRENT_JOB_ID == "" then return end
	local poseText, poseSec, isHydra, boss, island = updateHudLiveState()
	local chests = getActiveChests()
	local hasChest = #chests > 0

	local isNonApiServerWithPose = (uiState.serverSource ~= "API") and (poseSec ~= nil)
	if not boss and not hasChest and not seenBossAlive and not isNonApiServerWithPose then
		refreshUI()
		return
	end

	local bossHpPct = 0
	if boss then
		local hum = boss:FindFirstChildOfClass("Humanoid")
		bossHpPct = (hum and hum.MaxHealth > 0) and math.floor(math.clamp(hum.Health / hum.MaxHealth, 0, 1) * 100) or 100
	end

	local ok = apiRequest("POST", "/api/report", {
		jobId = CURRENT_JOB_ID,
		placeId = CURRENT_PLACE_ID,
		poseText = poseText,
		poseSec = poseSec,
		isHydra = isHydra,
		bossAlive = boss ~= nil,
		bossHpPct = bossHpPct,
		hasChest = hasChest,
		chestCount = #chests,
		islandSpawned = island,
		players = #Players:GetPlayers(),
		maxPlayers = Players.MaxPlayers or 12,
		reporter = ACCOUNT_NAME,
	})
	lastReportClock = os.clock()
	refreshUI()
end

local function teleportToJob(placeId, jobId, reasonText, sourceTag, hasHandoffHolder)
	if isTeleporting or not jobId or jobId == "" or jobId == CURRENT_JOB_ID then return end
	isTeleporting = true
	teleportStartedAt = os.clock()
	lastTeleportJobId = jobId
	visitedScanJobs[jobId] = os.time() + 600
	saveVisitedScanJobs()
	saveNextServerSource(jobId, sourceTag or "HOP")

	uiState.holdLine = reasonText or ("Đang vào SV #" .. string.sub(jobId, 1, 6))
	refreshUI()

	local isHopIdleTp = (sourceTag ~= "API")
	-- Xác nhận 2 chiều: Acc 2 báo sẵn sàng nhận -> đợi Acc 1 vừa rời SV -> Acc 2 bay vào ngay
	if hasHandoffHolder then
		uiState.accRole = "SẴN SÀNG NHẬN"
		uiState.holdLine = "🤝 Sẵn sàng -> Đợi Acc 1 rời SV..."
		refreshUI()
		apiRequest("POST", "/api/release", {
			jobId = jobId,
			account = ACCOUNT_NAME,
			reason = "claiming_handoff",
		})
		local waitCheckStart = os.clock()
		while not isDestroyed and isRunning and (os.clock() - waitCheckStart) < 6 do
			local chkOk, chkRes = apiRequest("GET", string.format(
				"/api/handoff-check?jobId=%s&account=%s",
				HttpService:UrlEncode(jobId),
				HttpService:UrlEncode(ACCOUNT_NAME)
			), nil)
			if chkOk and type(chkRes) == "table" and chkRes.holderLeft == true then
				uiState.holdLine = "🚀 Acc 1 đã rời SV -> Đang bay vào!"
				refreshUI()
				task.wait(0.5)
				break
			end
			task.wait(0.4)
		end
		uiState.accRole = "ĐANG TP"
		refreshUI()
	else
		uiState.accRole = isHopIdleTp and "RẢNH (TP)" or "ĐANG TP"
		refreshUI()
	end

	-- Báo API trừ bớt 1 người khi acc rời server hiện tại để tránh kẹt 12/12
	if CURRENT_JOB_ID ~= "" then
		task.spawn(function()
			apiRequest("POST", "/api/release", {
				jobId = CURRENT_JOB_ID,
				account = ACCOUNT_NAME,
				reason = "leaving",
				keepIdle = isHopIdleTp,
			})
		end)
	end

	local ok, err = pcall(function()
		TeleportService:TeleportToPlaceInstance(placeId > 0 and placeId or CURRENT_PLACE_ID, jobId, LocalPlayer)
	end)
	if not ok then
		isTeleporting = false
		lastTeleportJobId = nil
		uiState.holdLine = "Teleport lỗi: " .. tostring(err)
		apiRequest("POST", "/api/release", {
			jobId = jobId,
			account = ACCOUNT_NAME,
			reason = "teleport_fail",
		})
	end
end

local pendingApiQueue = {}
local lastApiServers = {}
local failedApiJobs = {}
local LOOTED_JOBS_FILE = "PoseApiHop_Looted_" .. tostring(ACCOUNT_NAME):gsub("[^%w_%-]", "_") .. ".json"
local lootedApiJobs = {}

local function loadLootedApiJobs()
	local now = os.time()
	if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
	local ok, raw = pcall(function()
		return isfile(LOOTED_JOBS_FILE) and readfile(LOOTED_JOBS_FILE) or nil
	end)
	if ok and type(raw) == "string" and raw ~= "" then
		local decOk, tbl = pcall(function() return HttpService:JSONDecode(raw) end)
		if decOk and type(tbl) == "table" then
			for jid, exp in pairs(tbl) do
				if type(jid) == "string" and type(exp) == "number" and exp > now then
					lootedApiJobs[jid] = exp
				end
			end
		end
	end
end

local function markCurrentServerLootedLocal()
	if CURRENT_JOB_ID == "" then return end
	local now = os.time()
	lootedApiJobs[CURRENT_JOB_ID] = now + 360 -- Chặn vào lại server vừa nhặt rương trong 6 phút
	if type(writefile) ~= "function" then return end
	local clean = {}
	for jid, exp in pairs(lootedApiJobs) do
		if type(exp) == "number" and exp > now then
			clean[jid] = exp
		else
			lootedApiJobs[jid] = nil
		end
	end
	pcall(writefile, LOOTED_JOBS_FILE, HttpService:JSONEncode(clean))
end

local function isServerLootedLocal(jid)
	local exp = lootedApiJobs[jid]
	if exp and exp > os.time() then
		return true
	end
	lootedApiJobs[jid] = nil
	return false
end

loadLootedApiJobs()

local function formatApiReason(item)
	if item.hasChest and not item.bossAlive then
		return string.format("🎁 API có rương [%s] #%s (%ds)", tostring(item.bossType or "SK"), string.sub(item.jobId, 1, 6), tonumber(item.chestRemainingSec or 0))
	elseif item.bossAlive then
		return string.format("⚔️ API có Boss [%s] #%s", tostring(item.bossType or "SK"), string.sub(item.jobId, 1, 6))
	else
		return string.format("🎯 API gán [%s] #%s (%ds)", tostring(item.bossType or "SK"), string.sub(item.jobId, 1, 6), tonumber(item.remainingSec or 0))
	end
end

local function tryNextQueuedApiServer()
	local nowClock = os.clock()
	while #pendingApiQueue > 0 do
		local item = table.remove(pendingApiQueue, 1)
		local jid = item and item.jobId and tostring(item.jobId) or ""
		local failExp = failedApiJobs[jid]
		if jid ~= "" and jid ~= CURRENT_JOB_ID and not isServerLootedLocal(jid) and (not failExp or failExp <= nowClock) then
			teleportToJob(
				tonumber(item.placeId or CURRENT_PLACE_ID),
				jid,
				formatApiReason(item),
				"API",
				item.hasHandoffHolder == true
			)
			return true
		end
	end

	-- Hết hàng đợi hiện tại -> trả false để vòng lặp chính gọi lại /api/assign lấy danh sách mới nhất
	return false
end

TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
	if player ~= LocalPlayer then return end
	local failedJob = lastTeleportJobId
	isTeleporting = false
	lastTeleportJobId = nil
	if failedJob then
		failedApiJobs[failedJob] = os.clock() + 25
		local reason = (teleportResult == Enum.TeleportResult.GameFull) and "full" or "teleport_fail"
		task.spawn(function()
			local ok, res = apiRequest("POST", "/api/release", {
				jobId = failedJob,
				account = ACCOUNT_NAME,
				reason = reason,
			})
			uiState.accRole = "RẢNH"
			if reason == "full" and ok and type(res) == "table" and res.hasHandoffHolder then
				pcall(function() game:GetService("GuiService"):ClearError() end)
				failedApiJobs[failedJob] = os.clock() + 1.5
				uiState.holdLine = "🤝 Đợi acc giữ chỗ rời SV rồi vào lại..."
			end
			refreshUI()
		end)
	end
	-- Nghỉ 0.8s trước khi thử server tiếp theo để tránh Roblox chặn spam Teleport
	task.delay(0.8, function()
		if isDestroyed or isTeleporting then return end
		if tryNextQueuedApiServer() then
			return
		end
		uiState.holdLine = "Full hết -> Đang lấy danh sách API mới..."
		refreshUI()
	end)
end)

local cachedRemoteServers = nil
local cachedRemoteVersion = nil
local lastRemoteFetchClock = 0

local function fetchCandidateServers(preferPublicAsc)
	local candidateServers = {}

	if not preferPublicAsc then
		local servers = nil
		if cachedRemoteServers and #cachedRemoteServers > 0 and (os.clock() - lastRemoteFetchClock) < 4 then
			servers = cachedRemoteServers
		else
			local ok, remote = pcall(function()
				return ReplicatedStorage:WaitForChild("Chest")
					:WaitForChild("Assets")
					:WaitForChild("Modules")
					:WaitForChild("Network")
					:WaitForChild("ClientNetwork")
					:WaitForChild("GetServerLists")
			end)
			if ok and remote then
				local fetchOk, resData, resVer = pcall(function()
					return remote:InvokeServer(cachedRemoteVersion)
				end)
				lastRemoteFetchClock = os.clock()
				if fetchOk then
					if type(resVer) == "number" then
						cachedRemoteVersion = resVer
					end
					if type(resData) == "table" and #resData > 0 then
						cachedRemoteServers = resData
						servers = resData
					elseif cachedRemoteServers and #cachedRemoteServers > 0 then
						servers = cachedRemoteServers
					end
				end
			end
		end

		if type(servers) == "table" then
			for _, srv in ipairs(servers) do
				if type(srv) == "table" and srv.JobId then
					table.insert(candidateServers, {
						jobId = srv.JobId,
						placeId = tonumber(srv.PlaceId or CURRENT_PLACE_ID) or CURRENT_PLACE_ID,
						players = tonumber(srv.PlayerCount or srv.Players or srv.Playing or 0) or 0,
						maxPlayers = tonumber(srv.MaxPlayers or 12) or 12,
						createdAt = tonumber(srv.CreatedAt),
					})
				end
			end
		end
	end

	-- Roblox Public API (sortOrder=Asc: ít người nhất trước)
	if #candidateServers == 0 and httpRequest and CURRENT_PLACE_ID > 0 then
		local apiUrl = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",
			CURRENT_PLACE_ID
		)
		local reqOk, res = pcall(httpRequest, { Url = apiUrl, Method = "GET" })
		if reqOk and type(res) == "table" and tonumber(res.StatusCode or res.Status or 0) == 200 then
			local decOk, decoded = pcall(function()
				return HttpService:JSONDecode(res.Body)
			end)
			if decOk and type(decoded) == "table" and type(decoded.data) == "table" then
				for _, srv in ipairs(decoded.data) do
					table.insert(candidateServers, {
						jobId = srv.id,
						placeId = CURRENT_PLACE_ID,
						players = tonumber(srv.playing or 0) or 0,
						maxPlayers = tonumber(srv.maxPlayers or 12) or 12,
					})
				end
			end
		end
	end

	-- Nếu preferPublicAsc nhưng Public API lỗi/rate-limit -> fallback sang GetServerLists rồi sort ít người
	if #candidateServers == 0 and preferPublicAsc then
		return fetchCandidateServers(false)
	end

	return candidateServers
end

local function hopFromCandidates(candidateServers, labelPrefix, sourceTag)
	local now = os.time()
	for _, srv in ipairs(candidateServers) do
		local jid = srv.jobId
		if jid and jid ~= "" and jid ~= CURRENT_JOB_ID and srv.players < srv.maxPlayers then
			local exp = visitedScanJobs[jid]
			if not exp or exp <= now then
				visitedScanJobs[jid] = now + 600
				saveVisitedScanJobs()
				teleportToJob(srv.placeId, jid, string.format("%s #%s (%d/%d)", labelPrefix, string.sub(jid, 1, 6), srv.players, srv.maxPlayers), sourceTag)
				return true
			end
		end
	end

	for _, srv in ipairs(candidateServers) do
		local jid = srv.jobId
		if jid and jid ~= "" and jid ~= CURRENT_JOB_ID and srv.players < srv.maxPlayers then
			visitedScanJobs[jid] = now + 600
			saveVisitedScanJobs()
			teleportToJob(srv.placeId, jid, string.format("%s #%s (%d/%d)", labelPrefix, string.sub(jid, 1, 6), srv.players, srv.maxPlayers), sourceTag)
			return true
		end
	end
	return false
end

local function shuffleCandidates(tbl)
	local uid = (LocalPlayer and LocalPlayer.UserId) or 0
	math.randomseed(os.time() + math.floor((os.clock() % 1000) * 1000) + (uid % 10000))
	for i = #tbl, 2, -1 do
		local j = math.random(1, i)
		tbl[i], tbl[j] = tbl[j], tbl[i]
	end
end

local HYDRA_UPTIME_WINDOWS = {
	{ min = 15360,  max = 15780 },  -- H1: 04:16 - 04:23
	{ min = 31380,  max = 31800 },  -- H2: 08:43 - 08:50
	{ min = 47280,  max = 47700 },  -- H3: 13:08 - 13:15
	{ min = 63300,  max = 63780 },  -- H4: 17:35 - 17:43
	{ min = 79080,  max = 79560 },  -- H5: 21:58 - 22:06
	{ min = 95040,  max = 95520 },  -- H6: 26:24 - 26:32
	{ min = 111000, max = 111480 }, -- H7: 30:50 - 30:58
	{ min = 126900, max = 127440 }, -- H8: 35:15 - 35:24
	{ min = 142860, max = 143400 }, -- H9: 39:41 - 39:50
	{ min = 158820, max = 159360 }, -- H10: 44:07 - 44:16
	{ min = 174720, max = 175260 }, -- H11: 48:32 - 48:41
}
local HYDRA_PRE_SCAN_MIN_SEC = 300  -- Cách mốc tối thiểu 2 phút
local HYDRA_PRE_SCAN_MAX_SEC = 2700 -- Quét trước mốc Hydra trong khoảng 2 - 45 phút

local function getHydraPreScanDistance(createdAt, nowUnix)
	if type(createdAt) ~= "number" or createdAt <= 0 then return nil end
	local uptime = nowUnix - createdAt
	if uptime < 0 then return nil end
	for _, w in ipairs(HYDRA_UPTIME_WINDOWS) do
		if uptime >= (w.min - HYDRA_PRE_SCAN_MAX_SEC) and uptime <= (w.min - HYDRA_PRE_SCAN_MIN_SEC) then
			return w.min - uptime
		end
	end
	return nil
end

local function getHydraWindowCandidates(candidates)
	local nowUnix = os.time()
	local hydraHits = {}
	for _, srv in ipairs(candidates) do
		local p = tonumber(srv.players or 0) or 0
		if p < (srv.maxPlayers or 12) then
			local dist = getHydraPreScanDistance(srv.createdAt, nowUnix)
			if dist ~= nil then
				srv._hydraDist = dist
				table.insert(hydraHits, srv)
			end
		end
	end
	return hydraHits
end

local cachedKnownApiJobs = {}
local cachedKnownHydraMinutes = {}
local lastKnownApiFetchClock = 0

local function fetchKnownApiState()
	if (os.clock() - lastKnownApiFetchClock) < 8 then
		return cachedKnownApiJobs, cachedKnownHydraMinutes
	end
	local res = apiRequest("GET", "/api/servers", nil)
	if res and res.ok and type(res.servers) == "table" then
		local nowUnix = os.time()
		local map = {}
		local minuteMap = {}
		for _, srv in ipairs(res.servers) do
			if type(srv) == "table" and srv.jobId and srv.jobId ~= "" then
				map[tostring(srv.jobId)] = true
				local rem = tonumber(srv.remainingSec)
				if srv.bossType == "HYDRA" and rem and rem >= 0 then
					local minBucket = math.floor((nowUnix + rem) / 60)
					minuteMap[minBucket] = true
				end
			end
		end
		cachedKnownApiJobs = map
		cachedKnownHydraMinutes = minuteMap
		lastKnownApiFetchClock = os.clock()
	end
	return cachedKnownApiJobs, cachedKnownHydraMinutes
end

local function filterOutKnownApiJobs(list, knownJobs)
	if type(knownJobs) ~= "table" then return list end
	local fresh = {}
	for _, srv in ipairs(list) do
		local jid = srv and srv.jobId and tostring(srv.jobId) or ""
		if jid ~= "" and not knownJobs[jid] then
			table.insert(fresh, srv)
		end
	end
	return fresh
end

local function filterHydraGapMinutes(list, knownMinutes)
	if type(knownMinutes) ~= "table" then return list end
	local nowUnix = os.time()
	local gapHits = {}
	for _, srv in ipairs(list) do
		local dist = tonumber(srv and srv._hydraDist)
		if dist ~= nil then
			local minBucket = math.floor((nowUnix + dist) / 60)
			if not knownMinutes[minBucket] then
				table.insert(gapHits, srv)
			end
		end
	end
	return gapHits
end

local function hopRandomToScanPose()
	local candidates = fetchCandidateServers(false)
	local knownJobs, knownHydraMinutes = fetchKnownApiState()

	-- Nếu đang chế độ HYDRA: CHỈ hop vào các server cách 2-45p trước 11 mốc Hydra
	-- Ưu tiên 1: server chưa có trên API và nằm ở phút đang trống (né trùng phút)
	-- Ưu tiên 2: server chưa có trên API
	-- Ưu tiên 3: các server còn lại trong khung Hydra
	if CONFIG.BossMode == "HYDRA" then
		local hydraHits = getHydraWindowCandidates(candidates)
		if #hydraHits > 0 then
			local freshHits = filterOutKnownApiJobs(hydraHits, knownJobs)
			local gapHits = (#freshHits > 0) and filterHydraGapMinutes(freshHits, knownHydraMinutes) or {}
			local pool = (#gapHits > 0 and gapHits) or (#freshHits > 0 and freshHits) or hydraHits
			shuffleCandidates(pool)
			if hopFromCandidates(pool, (#gapHits > 0) and "🐉 Lấp phút trống Hydra -> SV" or "🐉 Quét mốc Hydra -> SV", "HOP") then
				return
			end
		end
		uiState.holdLine = "⏳ Chưa có SV trong khung Hydra -> Đang quét lại..."
		refreshUI()
		return
	end

	local preferred = {}
	for _, srv in ipairs(candidates) do
		local p = tonumber(srv.players or 0) or 0
		if p >= 1 and p <= 9 and p < (srv.maxPlayers or 12) then
			table.insert(preferred, srv)
		end
	end
	local freshPreferred = filterOutKnownApiJobs(preferred, knownJobs)
	if #freshPreferred > 0 then
		shuffleCandidates(freshPreferred)
		if hopFromCandidates(freshPreferred, "Không có boss -> Đổi SV", "HOP") then
			return
		end
	end
	if #preferred > 0 then
		shuffleCandidates(preferred)
		if hopFromCandidates(preferred, "Không có boss -> Đổi SV", "HOP") then
			return
		end
	end
	local freshAll = filterOutKnownApiJobs(candidates, knownJobs)
	if #freshAll > 0 then
		shuffleCandidates(freshAll)
		if hopFromCandidates(freshAll, "Không có boss -> Đổi SV", "HOP") then
			return
		end
	end
	shuffleCandidates(candidates)
	hopFromCandidates(candidates, "Không có boss -> Đổi SV", "HOP")
end

local function isPlayerInGame()
	if not LocalPlayer:FindFirstChild("DataLoaded") then
		return false
	end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or hrp.Anchored then
		return false
	end
	return true
end

local function tryAssignFromApi(overrideMode)
	local inGameFlag = isPlayerInGame() and 1 or 0
	local runningFlag = isRunning and 1 or 0
	local query = string.format(
		"/api/assign?account=%s&mode=%s&leadSec=%d&hydraLeadSec=%d&minServers=%d&resumeScanBelow=%d&hydraMinServers=%d&hydraResumeBelow=%d&currentJobId=%s&inGame=%d&isRunning=%d",
		HttpService:UrlEncode(ACCOUNT_NAME),
		HttpService:UrlEncode(overrideMode or CONFIG.BossMode),
		CONFIG.LeadSeconds,
		CONFIG.HydraLeadSeconds,
		CONFIG.MinServersForApi,
		CONFIG.ResumeScanBelowServers,
		CONFIG.HydraMinServersForApi,
		CONFIG.HydraResumeScanBelow,
		HttpService:UrlEncode(CURRENT_JOB_ID),
		inGameFlag,
		runningFlag
	)
	return apiRequest("GET", query, nil)
end

local function teleportToAssignedServer(res)
	if not (res and res.assigned) then
		return false
	end
	pendingApiQueue = {}
	lastApiServers = {}
	if type(res.servers) == "table" and #res.servers > 0 then
		for _, srv in ipairs(res.servers) do
			if type(srv) == "table" and srv.jobId then
				table.insert(pendingApiQueue, srv)
				table.insert(lastApiServers, srv)
			end
		end
	elseif res.jobId then
		table.insert(pendingApiQueue, res)
		table.insert(lastApiServers, res)
	end
	if tryNextQueuedApiServer() then
		return true
	end

	-- Khi đã mở khóa API (>= 150 server) mà toàn bộ danh sách mới đều vừa bị full -> xóa failedApiJobs thử lại từ đầu danh sách mới
	if res.apiUnlocked ~= false and #lastApiServers > 0 then
		failedApiJobs = {}
		for _, srv in ipairs(lastApiServers) do
			table.insert(pendingApiQueue, srv)
		end
		return tryNextQueuedApiServer()
	end
	return false
end

local function hopToLeastPopulatedServer()
	-- Nếu đang chế độ HYDRA: sau khi nhặt rương xong -> qua thẳng server trong mốc Hydra
	if CONFIG.BossMode == "HYDRA" then
		local hydraHits = getHydraWindowCandidates(fetchCandidateServers(false))
		if #hydraHits > 0 then
			shuffleCandidates(hydraHits)
			if hopFromCandidates(hydraHits, "🎁 Nhường slot -> SV mốc Hydra", "HOP") then
				return
			end
		end
	end

	-- Sang server ít người nhất để nhường slot, sau đó ở server mới mới kiểm tra API
	local candidates = fetchCandidateServers(true)
	table.sort(candidates, function(a, b)
		return (a.players or 999) < (b.players or 999)
	end)
	if hopFromCandidates(candidates, "🎁 Nhường slot -> SV ít người", "HOP") then
		return
	end

	-- Fallback sang API nếu không lấy được server ít người
	local apiRes = tryAssignFromApi()
	teleportToAssignedServer(apiRes)
end

-- ===================== CHỜ NHƯỜNG SLOT RƯƠNG (30s) =====================
local function waitForChestHandoffAndLeave(releaseReason)
	local relOk, relRes = apiRequest("POST", "/api/release", {
		jobId = CURRENT_JOB_ID,
		account = ACCOUNT_NAME,
		reason = releaseReason or "chest_looted",
	})
	if (CONFIG.HandoffWaitSeconds or 0) <= 0 then
		hopToLeastPopulatedServer()
		return
	end
	local hasIdleNow = (relOk and type(relRes) == "table" and relRes.shouldWaitHandoff == true)
	-- Tải sẵn danh sách server thoát từ GetServerLists để vừa có Acc 2 xác nhận là TP đi ngay lập tức (0ms)
	local preloadedExitList = fetchCandidateServers(false)
	if CONFIG.BossMode == "HYDRA" then
		local hydraHits = getHydraWindowCandidates(preloadedExitList)
		if #hydraHits > 0 then
			shuffleCandidates(hydraHits)
			preloadedExitList = hydraHits
		end
	else
		table.sort(preloadedExitList, function(a, b)
			return (a.players or 999) < (b.players or 999)
		end)
	end

	local handoffTriggeredNow = false
	local waitStart = os.clock()
	while not isDestroyed and isRunning and not isTeleporting do
		local elapsed = os.clock() - waitStart
		if elapsed >= CONFIG.HandoffWaitSeconds then
			break
		end
		local remain = math.max(1, math.ceil(CONFIG.HandoffWaitSeconds - elapsed))
		uiState.accRole = "CHỜ NHƯỜNG"
		if hasIdleNow then
			uiState.holdLine = string.format("🤝 Có acc rảnh -> Chờ nhường slot (%ds)...", remain)
		else
			uiState.holdLine = string.format("🤝 Chờ acc rảnh nhường slot (%ds)...", remain)
		end
		refreshUI()

		local ok, res = apiRequest("GET", string.format(
			"/api/handoff-ping?jobId=%s&account=%s",
			HttpService:UrlEncode(CURRENT_JOB_ID),
			HttpService:UrlEncode(ACCOUNT_NAME)
		), nil)
		if ok and type(res) == "table" then
			if res.handoffTrigger then
				handoffTriggeredNow = true
				local targetAcc = tostring(res.handoffFor or "acc khác")
				uiState.holdLine = string.format("🚀 Nhường slot cho %s -> TP ngay!", targetAcc)
				refreshUI()
				break
			elseif res.hasIdleAccount == true then
				hasIdleNow = true
			end
		end
		task.wait(0.5)
	end
	if not isDestroyed and isRunning and not isTeleporting then
		if handoffTriggeredNow and #preloadedExitList > 0 then
			if hopFromCandidates(preloadedExitList, "🚀 Nhường slot -> Rời SV ngay", "HOP") then
				return
			end
		end
		hopToLeastPopulatedServer()
	end
end

-- ===================== VÒNG LẶP CHÍNH =====================
local function findNextServerAndHop(statusMsg)
	uiState.accRole = "RẢNH"
	uiState.holdLine = statusMsg or "🔎 Đang kiểm tra API..."
	refreshUI()

	local res = tryAssignFromApi()
	if teleportToAssignedServer(res) then
		return
	end
	if res and res.waitForHandoff == true then
		uiState.accRole = "CHỜ NHẬN"
		uiState.holdLine = string.format("🤝 Ghép cặp 1-1 [%s] #%s -> Đợi Acc 1...", tostring(res.waitBossType or "HD"), string.sub(tostring(res.waitJobId or ""), 1, 6))
		refreshUI()
		return
	end
	if res and res.apiUnlocked == false then
		if CONFIG.BossMode == "HYDRA" and type(res.hydraTotal) == "number" then
			uiState.holdLine = string.format("🐉 Gom Hydra (%d/%d | <%d quét lại) -> Hop...", res.hydraTotal, CONFIG.HydraMinServersForApi, CONFIG.HydraResumeScanBelow)
			refreshUI()
		elseif type(res.totalServers) == "number" then
			uiState.holdLine = string.format("📡 Gom API (%d/%d | <%d quét lại) -> Hop...", res.totalServers, CONFIG.MinServersForApi, CONFIG.ResumeScanBelowServers)
			refreshUI()
		end
	end
	hopRandomToScanPose()
end

local initialReportDone = false
local serverEnteredAt = os.clock()
local inGameEnteredAt = nil
local API_LOAD_GRACE_SEC = 12 -- Khi vừa vào server [API], chờ tối đa 12s để map/boss/rương load xong

-- Chờ nhân vật vào game, chỉ gửi API khi có boss sống, boss vừa chết, hoặc có rương
task.spawn(function()
	local waitStart = os.clock()
	while not isDestroyed and (os.clock() - waitStart) < 8 do
		local _, poseSec = getPoseSeaInfo()
		if isPlayerInGame() and poseSec ~= nil then
			break
		end
		task.wait(0.25)
	end
	reportCurrentServer()
	initialReportDone = true

	while not isDestroyed do
		task.wait(1.5)
		local bossNow = findActiveBoss() ~= nil
		local chestsNow = #getActiveChests() > 0
		if bossNow ~= seenBossAlive or (chestsNow and not firstChestLootedAt) then
			reportCurrentServer()
		elseif (bossNow or chestsNow or uiState.serverSource ~= "API") and (os.clock() - (lastReportClock or 0)) >= CONFIG.ReportInterval then
			reportCurrentServer()
		end
	end
end)

task.spawn(function()
	while not initialReportDone and not isDestroyed do
		uiState.holdLine = "⏳ Đang tải thông tin server..."
		refreshUI()
		task.wait(0.2)
	end
	while not isDestroyed do
		if isTeleporting and (os.clock() - teleportStartedAt) > 12 then
			isTeleporting = false
			lastTeleportJobId = nil
		end
		if isRunning and not isTeleporting then
			local poseText, poseSec, isHydra = getPoseSeaInfo()
			local boss = findActiveBoss()
			local chests = getActiveChests()

			if boss and doesModeMatch(isHydra) then
				zeroPoseSince = nil
				bossDiedAt = nil
				firstChestLootedAt = nil
				chestLootDone = false
				uiState.accRole = "ĐÁNH BOSS"
				uiState.holdLine = "⚔️ Boss đang sống -> Giữ server!"
				refreshUI()
			elseif #chests > 0 and CONFIG.AutoCollectChest and not chestLootDone and ((uiState.serverSource == "API") or seenBossAlive) then
				zeroPoseSince = nil
				if not firstChestLootedAt then
					firstChestLootedAt = os.clock()
				end
				local elapsed = os.clock() - firstChestLootedAt
				if elapsed >= CONFIG.PostBossLootDelay then
					chestLootDone = true
					seenBossAlive = false
					bossDiedAt = nil
					waitForChestHandoffAndLeave("chest_looted")
				else
					uiState.accRole = "NHẶT RƯƠNG"
					uiState.holdLine = string.format("🎁 Phát hiện %d rương -> Đang nhặt (%ds)", #chests, math.ceil(CONFIG.PostBossLootDelay - elapsed))
					refreshUI()
				end
			elseif (seenBossAlive or firstChestLootedAt) and not boss and not chestLootDone then
				zeroPoseSince = nil
				if firstChestLootedAt and #chests == 0 then
					-- Đã nhặt hết rương (rương biến mất) -> lập tức nhường slot sang SV ít người
					chestLootDone = true
					seenBossAlive = false
					bossDiedAt = nil
					waitForChestHandoffAndLeave("chest_looted")
				else
					local refTime = firstChestLootedAt or bossDiedAt
					if not refTime then
						bossDiedAt = os.clock()
						refTime = bossDiedAt
					end
					local elapsed = os.clock() - refTime
					if elapsed < CONFIG.PostBossLootDelay then
						uiState.accRole = "NHẶT RƯƠNG"
						uiState.holdLine = string.format("⏳ Chờ nhặt rương: %ds", math.ceil(CONFIG.PostBossLootDelay - elapsed))
						refreshUI()
					else
						chestLootDone = true
						seenBossAlive = false
						bossDiedAt = nil
						waitForChestHandoffAndLeave("boss_dead")
					end
				end
			else
				local shouldHoldSoon = false
				local activeLeadSec = isHydra and CONFIG.HydraLeadSeconds or CONFIG.LeadSeconds
				if not chestLootDone and poseSec and poseSec <= activeLeadSec and doesModeMatch(isHydra) then
					if poseSec > 0 then
						zeroPoseSince = nil
						shouldHoldSoon = true
						uiState.accRole = "CHỜ BOSS"
						uiState.holdLine = string.format("⏳ Giữ %s: %ds (ngừng hop)", isHydra and "HD" or "SK", poseSec)
						refreshUI()
					else
						if not zeroPoseSince then zeroPoseSince = os.clock() end
						local islandUp = isIslandSpawned()
						local waitCap = islandUp and math.max(ZERO_POSE_GRACE_SEC, 25) or ZERO_POSE_GRACE_SEC
						if (os.clock() - zeroPoseSince) < waitCap then
							shouldHoldSoon = true
							uiState.accRole = "CHỜ BOSS"
							if islandUp then
								uiState.holdLine = string.format("🏝️ Đảo đã nổi -> Đợi boss ra (%ds)...", math.ceil(waitCap - (os.clock() - zeroPoseSince)))
							else
								uiState.holdLine = string.format("⏳ Đợi boss ra (%ds)...", math.ceil(waitCap - (os.clock() - zeroPoseSince)))
							end
							refreshUI()
						end
					end
				else
					zeroPoseSince = nil
				end

				-- Nếu vừa vào server từ [API], giữ tối thiểu 12s để map/boss/rương kịp load; nếu đã vào map & đọc được Pose > 0 sau 4.5s thì thoát sớm
				if not shouldHoldSoon and not chestLootDone and uiState.serverSource == "API" then
					if isPlayerInGame() and not inGameEnteredAt then
						inGameEnteredAt = os.clock()
					end
					local sinceJoin = os.clock() - serverEnteredAt
					local earlyReadyOut = (inGameEnteredAt ~= nil) and ((os.clock() - inGameEnteredAt) >= 4.5) and (poseSec ~= nil and poseSec > 0)
					if sinceJoin < API_LOAD_GRACE_SEC and not earlyReadyOut then
						shouldHoldSoon = true
						uiState.accRole = "ĐANG LOAD"
						uiState.holdLine = string.format("⏳ Đang load server API (%ds)...", math.ceil(API_LOAD_GRACE_SEC - sinceJoin))
						refreshUI()
					end
				end

				if not shouldHoldSoon then
					if uiState.serverSource == "API" then
						task.spawn(function()
							apiRequest("POST", "/api/release", {
								jobId = CURRENT_JOB_ID,
								account = ACCOUNT_NAME,
								reason = "chest_empty",
							})
						end)
					end
					findNextServerAndHop("🔎 Không có boss/rương -> Tìm server khác...")
				end
			end
		end
		task.wait(CONFIG.AssignCheckInterval)
	end
end)

-- Vòng lặp Auto TP Chest (ChestReward)
local seenChests = setmetatable({}, { __mode = "k" })
task.spawn(function()
	while not isDestroyed do
		if CONFIG.AutoCollectChest and not isTeleporting and ((uiState.serverSource == "API") or seenBossAlive) then
			local chests = getActiveChests()
			local boss = findActiveBoss()
			if #chests > 0 and not boss and not chestLootDone then
				for _, chest in ipairs(chests) do
					if isDestroyed or not CONFIG.AutoCollectChest or isTeleporting or chestLootDone then break end
					local ok = collectSingleChest(chest)
					if ok then
						if not firstChestLootedAt then
							firstChestLootedAt = os.clock()
							markCurrentServerLootedLocal()
						end
						if not seenChests[chest] then
							seenChests[chest] = true
							local cname = string.lower(tostring(chest:GetAttribute("Name") or chest.Name))
							if string.find(cname, "hydra", 1, true) then
								itemStats.chestHD = itemStats.chestHD + 1
							else
								itemStats.chestSK = itemStats.chestSK + 1
							end
							saveChestStats()
							syncMaterialsOnce()
							refreshUI()
						end
					end
				end
			end
		end
		task.wait(0.05)
	end
end)

-- Vòng lặp Auto Đánh Boss (Chọn vũ khí theo stats + M1 + Skill Z/X/C/V/E)
local skillIdx = 1
local lastSkillTime = 0
task.spawn(function()
	while not isDestroyed do
		if CONFIG.AutoAttackBoss and not isTeleporting and #getActiveChests() == 0 then
			local boss = findActiveBoss()
			local _, _, isHydra = getPoseSeaInfo()
			if boss and doesModeMatch(isHydra) then
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local bossPart = boss:FindFirstChild("HumanoidRootPart")
					or boss.PrimaryPart
					or boss:FindFirstChildWhichIsA("BasePart", true)

				if hrp and hum and hum.Health > 0 and bossPart then
					local bestTool = getBestWeaponByStats()
					if bestTool and bestTool.Parent ~= char then
						pcall(function() hum:EquipTool(bestTool) end)
					end

					local hoverPos = bossPart.Position + Vector3.new(0, 22, 0)
					hrp.CFrame = CFrame.lookAt(hoverPos, bossPart.Position)
					hrp.AssemblyLinearVelocity = Vector3.zero

					local activeTool = (bestTool and bestTool.Parent == char and bestTool)
						or char:FindFirstChildOfClass("Tool")
					if CONFIG.AutoNormalAttack ~= false then
						doNormalAttack(activeTool)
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

-- Tự động bấm Play / EnterTheGame khi mới vào server
task.spawn(function()
	if not CONFIG.AutoEnterGame then return end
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
			end
		end
		task.wait(0.5)
	end
end)

-- Cập nhật HUD mượt mỗi 1 giây (Pose, giờ boss ra, máu boss, đảo)
task.spawn(function()
	while not isDestroyed do
		updateHudLiveState()
		refreshUI()
		task.wait(1)
	end
end)

refreshUI()
