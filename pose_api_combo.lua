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
	ReportInterval = 3,                  -- Gửi lại mỗi 45s khi đứng chờ (API tự đếm ngược rồi, giảm ghi KV)
	AssignCheckInterval = 0.5,            -- Hỏi API gán server mỗi 1.5s để TP ngay khi có server hợp lệ
	AutoHop = true,                       -- Tự động bật Auto Hop khi chạy script
	AutoEnterGame = true,
	AutoAttackBoss = true,
	AutoNormalAttack = true,              -- Tự động đánh thường (M1 / Activate) liên tục khi đánh boss
	AutoCollectChest = true,
	SkillEnabled = { Z = true, X = true, C = true, V = false, E = true },
	PostBossLootDelay = 11,               -- Quét/nhặt rương 15s rồi tự hop server tiếp theo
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
	local map = readSourceMap()
	map[jid] = {
		source = (sourceTag == "API") and "API" or "HOP",
		at = os.time(),
	}
	pcall(writefile, LAST_SOURCE_FILE, HttpService:JSONEncode(map))
end

local uiState = {
	bossTag = "[SK]",
	poseText = "--:--",
	spawnTimeText = "--:--:--",
	apiTotalServers = 0,
	serverSource = loadCurrentServerSource(),
	hpLine = "HP HD/SK: CHỜ BOSS • Ra ~--:--:--",
	holdLine = "⏳ Đang chờ bật Auto Hop...",
	islandText = "Chưa nổi",
}

-- ===================== HTTP WRAPPER =====================
local httpRequest = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)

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
	if type(decoded) == "table" and type(decoded.totalServers) == "number" then
		uiState.apiTotalServers = decoded.totalServers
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
local function getUiParent()
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local ok, cg = pcall(function() return CoreGui end)
	if ok and cg then return cg end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local uiParent = getUiParent()

local function destroyExistingUI()
	pcall(function()
		local old = uiParent:FindFirstChild("PixelHubPoseHopUI")
		if old then old:Destroy() end
		local oldCg = CoreGui:FindFirstChild("PixelHubPoseHopUI")
		if oldCg then oldCg:Destroy() end
	end)
end

destroyExistingUI()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PixelHubPoseHopUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = false
if type(gethui) == "function" then
	parented = pcall(function()
		local hui = gethui()
		if hui then ScreenGui.Parent = hui end
	end) and ScreenGui.Parent ~= nil
end
if not parented then
	parented = pcall(function()
		ScreenGui.Parent = CoreGui
	end) and ScreenGui.Parent ~= nil
end
if not parented then
	ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.fromOffset(390, 332)
MainFrame.Position = UDim2.new(0.5, -195, 0.15, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = false
MainFrame.Parent = ScreenGui

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(48, 54, 68)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 6)
MainCorner.Parent = MainFrame

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 30)
Header.BackgroundColor3 = Color3.fromRGB(18, 21, 28)
Header.BorderSizePixel = 0
Header.Font = Enum.Font.Code
Header.Text = "▪ • ▪   PIXEL HUB   ▪ • ▪"
Header.TextColor3 = Color3.fromRGB(246, 196, 69)
Header.TextSize = 15
Header.Active = true
Header.Parent = MainFrame

do
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	Header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	Header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and input.UserInputType == Enum.UserInputType.MouseMovement then
				dragging = false
				return
			end
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	UserInputService.WindowFocusReleased:Connect(function()
		dragging = false
	end)
end

local TopRow = Instance.new("Frame")
TopRow.Size = UDim2.new(1, -20, 0, 24)
TopRow.Position = UDim2.fromOffset(10, 36)
TopRow.BackgroundTransparency = 1
TopRow.Parent = MainFrame

local PoseTimerLabel = Instance.new("TextLabel")
PoseTimerLabel.Size = UDim2.new(0.34, 0, 1, 0)
PoseTimerLabel.BackgroundTransparency = 1
PoseTimerLabel.Font = Enum.Font.GothamBold
PoseTimerLabel.TextXAlignment = Enum.TextXAlignment.Left
PoseTimerLabel.Text = "[SK] --:--"
PoseTimerLabel.TextColor3 = Color3.fromRGB(246, 196, 69)
PoseTimerLabel.TextSize = 13
PoseTimerLabel.Parent = TopRow

local ServerMetaLabel = Instance.new("TextLabel")
ServerMetaLabel.Size = UDim2.new(0.66, 0, 1, 0)
ServerMetaLabel.Position = UDim2.new(0.34, 0, 0, 0)
ServerMetaLabel.BackgroundTransparency = 1
ServerMetaLabel.Font = Enum.Font.Code
ServerMetaLabel.TextXAlignment = Enum.TextXAlignment.Right
ServerMetaLabel.Text = "#------ · 0/12 · API✗"
ServerMetaLabel.TextColor3 = Color3.fromRGB(205, 212, 224)
ServerMetaLabel.TextSize = 11
ServerMetaLabel.Parent = TopRow

local function makeBar(yPos, bg, textColor)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -20, 0, 26)
	f.Position = UDim2.fromOffset(10, yPos)
	f.BackgroundColor3 = bg
	f.BorderSizePixel = 0
	f.Parent = MainFrame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 4)
	c.Parent = f

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 1, 0)
	lbl.Position = UDim2.fromOffset(8, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = textColor
	lbl.TextSize = 12
	lbl.Parent = f
	return lbl
end

local HpStatusLabel = makeBar(64, Color3.fromRGB(24, 27, 35), Color3.fromRGB(235, 240, 248))
local HoldStatusLabel = makeBar(94, Color3.fromRGB(24, 27, 35), Color3.fromRGB(162, 148, 255))

local IslandRow = Instance.new("Frame")
IslandRow.Size = UDim2.new(1, -20, 0, 22)
IslandRow.Position = UDim2.fromOffset(10, 126)
IslandRow.BackgroundTransparency = 1
IslandRow.Parent = MainFrame

local IslandLabel = Instance.new("TextLabel")
IslandLabel.Size = UDim2.new(0.65, 0, 1, 0)
IslandLabel.BackgroundTransparency = 1
IslandLabel.Font = Enum.Font.GothamBold
IslandLabel.TextXAlignment = Enum.TextXAlignment.Left
IslandLabel.Text = "ITEMS · ĐẢO: Chưa nổi"
IslandLabel.TextColor3 = Color3.fromRGB(240, 138, 60)
IslandLabel.TextSize = 12
IslandLabel.Parent = IslandRow

local AccountLabel = Instance.new("TextLabel")
AccountLabel.Size = UDim2.new(0.35, 0, 1, 0)
AccountLabel.Position = UDim2.new(0.65, 0, 0, 0)
AccountLabel.BackgroundTransparency = 1
AccountLabel.Font = Enum.Font.Code
AccountLabel.TextXAlignment = Enum.TextXAlignment.Right
AccountLabel.Text = ACCOUNT_NAME
AccountLabel.TextColor3 = Color3.fromRGB(160, 170, 185)
AccountLabel.TextSize = 11
AccountLabel.Parent = IslandRow

local function makeItemCard(x, y, w, h, nameText, barColor)
	local card = Instance.new("Frame")
	card.Size = UDim2.fromOffset(w, h)
	card.Position = UDim2.fromOffset(x, y)
	card.BackgroundColor3 = Color3.fromRGB(22, 25, 33)
	card.BorderSizePixel = 0
	card.Parent = MainFrame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 4)
	c.Parent = card

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 3, 1, -8)
	accent.Position = UDim2.fromOffset(4, 4)
	accent.BackgroundColor3 = barColor
	accent.BorderSizePixel = 0
	accent.Parent = card

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(0.62, 0, 1, 0)
	nameLbl.Position = UDim2.fromOffset(12, 0)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Font = Enum.Font.Gotham
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.Text = nameText
	nameLbl.TextColor3 = Color3.fromRGB(220, 225, 235)
	nameLbl.TextSize = 12
	nameLbl.Parent = card

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0.32, 0, 1, 0)
	valLbl.Position = UDim2.new(0.65, 0, 0, 0)
	valLbl.BackgroundTransparency = 1
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.Text = "x0"
	valLbl.TextColor3 = barColor
	valLbl.TextSize = 12
	valLbl.Parent = card
	return valLbl
end

local skFinVal = makeItemCard(10, 152, 180, 26, "SK Fin", Color3.fromRGB(246, 196, 69))
local hydraTailVal = makeItemCard(200, 152, 180, 26, "Hydra Tail", Color3.fromRGB(64, 210, 165))
local seaWraithVal = makeItemCard(10, 182, 180, 26, "Sea Wraith", Color3.fromRGB(245, 130, 55))
local skBloodVal = makeItemCard(200, 182, 180, 26, "SK Blood", Color3.fromRGB(235, 95, 115))

local function makeChestBox(x, titleText, borderColor)
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(180, 32)
	box.Position = UDim2.fromOffset(x, 214)
	box.BackgroundColor3 = Color3.fromRGB(16, 22, 26)
	box.BorderSizePixel = 0
	box.Parent = MainFrame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 4)
	c.Parent = box
	local s = Instance.new("UIStroke")
	s.Color = borderColor
	s.Thickness = 1
	s.Parent = box

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(0.6, 0, 1, 0)
	t.Position = UDim2.fromOffset(10, 0)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Text = titleText
	t.TextColor3 = borderColor
	t.TextSize = 12
	t.Parent = box

	local v = Instance.new("TextLabel")
	v.Size = UDim2.new(0.35, 0, 1, 0)
	v.Position = UDim2.new(0.6, 0, 0, 0)
	v.BackgroundTransparency = 1
	v.Font = Enum.Font.GothamBold
	v.Text = "x0"
	v.TextColor3 = borderColor
	v.TextSize = 12
	v.Parent = box
	return v
end

local chestHDVal = makeChestBox(10, "RƯƠNG HD", Color3.fromRGB(58, 200, 165))
local chestSKVal = makeChestBox(200, "RƯƠNG SK", Color3.fromRGB(246, 196, 69))

local ModeRow = Instance.new("Frame")
ModeRow.Size = UDim2.new(1, -20, 0, 28)
ModeRow.Position = UDim2.fromOffset(10, 254)
ModeRow.BackgroundTransparency = 1
ModeRow.Parent = MainFrame

local function makeModeBtn(xOffset, w, text, activeColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(w, 28)
	btn.Position = UDim2.fromOffset(xOffset, 0)
	btn.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
	btn.Font = Enum.Font.GothamBold
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(220, 225, 235)
	btn.TextSize = 11
	btn.Parent = ModeRow
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 4)
	c.Parent = btn
	local s = Instance.new("UIStroke")
	s.Color = activeColor
	s.Thickness = 1
	s.Parent = btn
	return btn, s
end

local HydraModeBtn, HydraModeStroke = makeModeBtn(0, 118, "HYDRA", Color3.fromRGB(64, 210, 165))
local SeakingModeBtn, SeakingModeStroke = makeModeBtn(126, 118, "SEA KING", Color3.fromRGB(246, 196, 69))
local BothModeBtn, BothModeStroke = makeModeBtn(252, 118, "CẢ 2", Color3.fromRGB(162, 148, 255))

local Footer = Instance.new("Frame")
Footer.Size = UDim2.new(1, -20, 0, 32)
Footer.Position = UDim2.fromOffset(10, 290)
Footer.BackgroundColor3 = Color3.fromRGB(20, 23, 30)
Footer.BorderSizePixel = 0
Footer.Parent = MainFrame
local fc = Instance.new("UICorner")
fc.CornerRadius = UDim.new(0, 4)
fc.Parent = Footer

local AutoHopText = Instance.new("TextLabel")
AutoHopText.Size = UDim2.new(0.65, 0, 1, 0)
AutoHopText.Position = UDim2.fromOffset(10, 0)
AutoHopText.BackgroundTransparency = 1
AutoHopText.Font = Enum.Font.GothamBold
AutoHopText.TextXAlignment = Enum.TextXAlignment.Left
AutoHopText.Text = "▪ AUTO HOP · Đang tắt"
AutoHopText.TextColor3 = Color3.fromRGB(190, 198, 210)
AutoHopText.TextSize = 11
AutoHopText.Parent = Footer

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.fromOffset(100, 24)
ToggleBtn.Position = UDim2.new(1, -106, 0.5, -12)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Text = "● ĐANG TẮT"
ToggleBtn.TextColor3 = Color3.fromRGB(220, 225, 235)
ToggleBtn.TextSize = 11
ToggleBtn.Parent = Footer
local tc = Instance.new("UICorner")
tc.CornerRadius = UDim.new(0, 4)
tc.Parent = ToggleBtn

local function refreshUI()
	local shortJob = CURRENT_JOB_ID ~= "" and string.sub(CURRENT_JOB_ID, 1, 6) or "------"
	local pCount = #Players:GetPlayers()
	local pMax = Players.MaxPlayers or 12
	local apiMark = apiConnected and string.format("API(%d)✓", tonumber(uiState.apiTotalServers or 0)) or "API✗"

	PoseTimerLabel.Text = string.format("%s %s", uiState.bossTag, uiState.poseText)
	ServerMetaLabel.Text = string.format("#%s · %d/%d · [%s] · %s", shortJob, pCount, pMax, uiState.serverSource, apiMark)
	HpStatusLabel.Text = uiState.hpLine
	HoldStatusLabel.Text = uiState.holdLine
	IslandLabel.Text = "ITEMS · ĐẢO: " .. uiState.islandText

	skFinVal.Text = "x" .. tostring(itemStats.skFin)
	hydraTailVal.Text = "x" .. tostring(itemStats.hydraTail)
	seaWraithVal.Text = "x" .. tostring(itemStats.seaWraith)
	skBloodVal.Text = "x" .. tostring(itemStats.skBlood)
	chestHDVal.Text = "x" .. tostring(itemStats.chestHD)
	chestSKVal.Text = "x" .. tostring(itemStats.chestSK)

	if CONFIG.BossMode == "HYDRA" then
		HydraModeBtn.BackgroundColor3 = Color3.fromRGB(24, 115, 92)
		HydraModeStroke.Thickness = 1.6
		SeakingModeBtn.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
		SeakingModeStroke.Thickness = 1
		BothModeBtn.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
		BothModeStroke.Thickness = 1
	elseif CONFIG.BossMode == "SEAKING" then
		HydraModeBtn.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
		HydraModeStroke.Thickness = 1
		SeakingModeBtn.BackgroundColor3 = Color3.fromRGB(148, 108, 22)
		SeakingModeStroke.Thickness = 1.6
		BothModeBtn.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
		BothModeStroke.Thickness = 1
	else
		HydraModeBtn.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
		HydraModeStroke.Thickness = 1
		SeakingModeBtn.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
		SeakingModeStroke.Thickness = 1
		BothModeBtn.BackgroundColor3 = Color3.fromRGB(82, 68, 156)
		BothModeStroke.Thickness = 1.6
	end

	if isRunning then
		AutoHopText.Text = "▪ AUTO HOP · Đang bật (nhấn để dừng)"
		ToggleBtn.Text = "● ĐANG BẬT"
		ToggleBtn.BackgroundColor3 = Color3.fromRGB(22, 130, 88)
	else
		AutoHopText.Text = "▪ AUTO HOP · Đang tắt"
		ToggleBtn.Text = "● ĐANG TẮT"
		ToggleBtn.BackgroundColor3 = Color3.fromRGB(55, 60, 72)
	end
end

local function setBossMode(newMode)
	CONFIG.BossMode = newMode
	saveBossMode(newMode)
	pendingApiQueue = {}
	refreshUI()
end

HydraModeBtn.MouseButton1Click:Connect(function()
	setBossMode("HYDRA")
end)

SeakingModeBtn.MouseButton1Click:Connect(function()
	setBossMode("SEAKING")
end)

BothModeBtn.MouseButton1Click:Connect(function()
	setBossMode("BOTH")
end)

ToggleBtn.MouseButton1Click:Connect(function()
	isRunning = not isRunning
	refreshUI()
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == CONFIG.ToggleKey then
		ScreenGui.Enabled = not ScreenGui.Enabled
	end
end)

-- ===================== THEO DÕI VẬT PHẨM & HUD REAL-TIME =====================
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
	if fin ~= nil then itemStats.skFin = fin end
	if tail ~= nil then itemStats.hydraTail = tail end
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
		local pct = hum and hum.MaxHealth > 0 and math.floor((hum.Health / hum.MaxHealth) * 100) or 100
		uiState.hpLine = string.format("HP %s: %d%% • BOSS ĐANG SỐNG", isHydra and "HD" or "SK", pct)
	elseif poseSec and poseSec > 0 then
		uiState.spawnTimeText = os.date("%H:%M:%S", os.time() + poseSec)
		uiState.hpLine = string.format("CHỜ %s • Ra lúc: %s", isHydra and "HYDRA" or "SEA KING", uiState.spawnTimeText)
	elseif poseSec == 0 then
		uiState.spawnTimeText = "Đã ra"
		uiState.hpLine = string.format("%s: ĐÃ ĐẾN GIỜ RA BOSS", isHydra and "HYDRA" or "SEA KING")
	else
		uiState.spawnTimeText = "--:--:--"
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

	local ok = apiRequest("POST", "/api/report", {
		jobId = CURRENT_JOB_ID,
		placeId = CURRENT_PLACE_ID,
		poseText = poseText,
		poseSec = poseSec,
		isHydra = isHydra,
		bossAlive = boss ~= nil,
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

local function teleportToJob(placeId, jobId, reasonText, sourceTag)
	if isTeleporting or not jobId or jobId == "" or jobId == CURRENT_JOB_ID then return end
	isTeleporting = true
	teleportStartedAt = os.clock()
	lastTeleportJobId = jobId
	visitedScanJobs[jobId] = os.time() + 600
	saveVisitedScanJobs()
	saveNextServerSource(jobId, sourceTag or "HOP")

	uiState.holdLine = reasonText or ("Đang vào SV #" .. string.sub(jobId, 1, 6))
	refreshUI()

	-- Báo API trừ bớt 1 người khi acc rời server hiện tại để tránh kẹt 12/12
	if CURRENT_JOB_ID ~= "" then
		task.spawn(function()
			apiRequest("POST", "/api/release", {
				jobId = CURRENT_JOB_ID,
				account = ACCOUNT_NAME,
				reason = "leaving",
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
				"API"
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
			apiRequest("POST", "/api/release", {
				jobId = failedJob,
				account = ACCOUNT_NAME,
				reason = reason,
			})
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

local function tryAssignFromApi(overrideMode)
	local query = string.format(
		"/api/assign?account=%s&mode=%s&leadSec=%d&hydraLeadSec=%d&minServers=%d&resumeScanBelow=%d&hydraMinServers=%d&hydraResumeBelow=%d&currentJobId=%s",
		HttpService:UrlEncode(ACCOUNT_NAME),
		HttpService:UrlEncode(overrideMode or CONFIG.BossMode),
		CONFIG.LeadSeconds,
		CONFIG.HydraLeadSeconds,
		CONFIG.MinServersForApi,
		CONFIG.ResumeScanBelowServers,
		CONFIG.HydraMinServersForApi,
		CONFIG.HydraResumeScanBelow,
		HttpService:UrlEncode(CURRENT_JOB_ID)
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

-- ===================== VÒNG LẶP CHÍNH =====================
local function findNextServerAndHop(statusMsg)
	uiState.holdLine = statusMsg or "🔎 Đang kiểm tra API..."
	refreshUI()

	local res = tryAssignFromApi()
	if teleportToAssignedServer(res) then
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
local API_LOAD_GRACE_SEC = 12 -- Khi vừa vào server [API], chờ tối đa 12s để map/boss/rương load xong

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
					apiRequest("POST", "/api/release", {
						jobId = CURRENT_JOB_ID,
						account = ACCOUNT_NAME,
						reason = "chest_looted",
					})
					hopToLeastPopulatedServer()
				else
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
					apiRequest("POST", "/api/release", {
						jobId = CURRENT_JOB_ID,
						account = ACCOUNT_NAME,
						reason = "chest_looted",
					})
					hopToLeastPopulatedServer()
				else
					local refTime = firstChestLootedAt or bossDiedAt
					if not refTime then
						bossDiedAt = os.clock()
						refTime = bossDiedAt
					end
					local elapsed = os.clock() - refTime
					if elapsed < CONFIG.PostBossLootDelay then
						uiState.holdLine = string.format("⏳ Chờ nhặt rương: %ds", math.ceil(CONFIG.PostBossLootDelay - elapsed))
						refreshUI()
					else
						chestLootDone = true
						apiRequest("POST", "/api/release", {
							jobId = CURRENT_JOB_ID,
							account = ACCOUNT_NAME,
							reason = "boss_dead",
						})
						seenBossAlive = false
						bossDiedAt = nil
						hopToLeastPopulatedServer()
					end
				end
			else
				local shouldHoldSoon = false
				local activeLeadSec = isHydra and CONFIG.HydraLeadSeconds or CONFIG.LeadSeconds
				if not chestLootDone and poseSec and poseSec <= activeLeadSec and doesModeMatch(isHydra) then
					if poseSec > 0 then
						zeroPoseSince = nil
						shouldHoldSoon = true
						uiState.holdLine = string.format("⏳ Giữ %s: %ds (ngừng hop)", isHydra and "HD" or "SK", poseSec)
						refreshUI()
					else
						if not zeroPoseSince then zeroPoseSince = os.clock() end
						local islandUp = isIslandSpawned()
						local waitCap = islandUp and math.max(ZERO_POSE_GRACE_SEC, 25) or ZERO_POSE_GRACE_SEC
						if (os.clock() - zeroPoseSince) < waitCap then
							shouldHoldSoon = true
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

				-- Nếu vừa vào server từ [API], giữ tối thiểu 12s để map/boss/rương kịp load trước khi kết luận không có boss
				if not shouldHoldSoon and not chestLootDone and uiState.serverSource == "API" then
					local sinceJoin = os.clock() - serverEnteredAt
					if sinceJoin < API_LOAD_GRACE_SEC then
						shouldHoldSoon = true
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
