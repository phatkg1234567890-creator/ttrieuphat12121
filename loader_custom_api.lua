--! TESTHUB_BUILD_VERSION=2026122291
--!nocheck
--!nolint
do
local _g = (type(getgenv) == "function" and getgenv()) or _G
local _nowLock = tick()
local _preJob = ""
pcall(function() _preJob = tostring(game.JobId or "") end)
if _preJob ~= "" then
local _bootFresh = (_g._TestHubBootingJobId == _preJob) and ((_nowLock - (tonumber(_g._TestHubBootingTick) or 0)) < 120)
if _g._TestHubLoadedJobId == _preJob or _bootFresh then
return
end
if _g._TestHubInstanceLockJobId == _preJob and (_nowLock - (tonumber(_g._TestHubInstanceLockTick) or 0)) < 120 then
return
end
_g._TestHubInstanceLockJobId = _preJob
_g._TestHubInstanceLockTick = _nowLock
else
if (_nowLock - (tonumber(_g._TestHubInstanceLockTick) or 0)) < 4 then
return
end
_g._TestHubInstanceLockTick = _nowLock
end
end
print("[TestHubV2] === BOOT INITIATED ===")
repeat task.wait() until game:IsLoaded()
local _bootJobId = tostring(game.JobId or "")
if _bootJobId ~= "" and (getgenv()._TestHubLoadedJobId == _bootJobId or (getgenv()._TestHubBootingJobId == _bootJobId and (tick() - (tonumber(getgenv()._TestHubBootingTick) or 0)) < 120)) then
print("[TestHubV2] ⚠️ Script đã khởi chạy trên server " .. _bootJobId:sub(1, 8) .. ", bỏ qua bản sao trùng lặp!")
return
end
if _bootJobId ~= "" then
getgenv()._TestHubBootingJobId = _bootJobId
getgenv()._TestHubBootingTick = tick()
getgenv()._TestHubInstanceLockJobId = _bootJobId
getgenv()._TestHubInstanceLockTick = tick()
end
local TESTHUB_BUILD_VERSION = 2026122291
getgenv()._TestHubBuildVersion = TESTHUB_BUILD_VERSION
getgenv()._TestHubBootGen = (getgenv()._TestHubBootGen or 0) + 1
local _myBootGen = getgenv()._TestHubBootGen
if getgenv()._UserHopPaused ~= true then getgenv()._UserHopPaused = false end
if game:IsLoaded() then
print('[TestHubV2] game fully loaded')
end
local Players = game:GetService("Players")
local players = Players
while not Players.LocalPlayer do task.wait(0.05) end
local lplr = Players.LocalPlayer
local name = lplr.Name
local dname = lplr.DisplayName
local workspace = game.Workspace
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local gravity = workspace.Gravity
local executor = "Unknown"
pcall(function()
if type(identifyexecutor) == "function" then
executor = identifyexecutor()
elseif type(getexecutorname) == "function" then
executor = getexecutorname()
end
end)
local httprequest = (type(request) == "function" and request)
or (type(http_request) == "function" and http_request)
or (type(http) == "table" and type(http.request) == "function" and http.request)
or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
local safeIsFile = function(p)
local ok, r = pcall(function() return type(isfile) == "function" and isfile(p) end)
return ok and (r == true)
end
local safeIsFolder = function(p)
local ok, r = pcall(function() return type(isfolder) == "function" and isfolder(p) end)
return ok and (r == true)
end
local safeMakeFolder = function(p)
pcall(function() if type(makefolder) == "function" then makefolder(p) end end)
end
local safeReadFile = function(p)
local ok, r = pcall(function() return type(readfile) == "function" and readfile(p) end)
return (ok and type(r) == "string") and r or nil
end
local safeWriteFile = function(p, c)
pcall(function()
if type(writefile) ~= "function" then return end
local dir = tostring(p or ""):match("^(.*)/[^/]+$")
if dir and dir ~= "" and type(makefolder) == "function" then
local okDir, existsDir = pcall(function() return type(isfolder) == "function" and isfolder(dir) end)
if not (okDir and existsDir) then
pcall(makefolder, dir)
end
end
writefile(p, c)
end)
end
local function getSafeExecutorName()
local eName = "Unknown"
pcall(function()
if type(identifyexecutor) == "function" then
eName = identifyexecutor()
elseif type(getexecutorname) == "function" then
eName = getexecutorname()
end
end)
return eName or "Unknown"
end
local function safeHttpGet(url)
if not url or url == "" then return nil end
local resContent = nil
pcall(function()
resContent = game:HttpGet(url, true)
end)
if resContent and type(resContent) == "string" and #resContent > 50 then return resContent end
pcall(function()
if type(HttpGet) == "function" then
resContent = HttpGet(url)
end
end)
if resContent and type(resContent) == "string" and #resContent > 50 then return resContent end
if httprequest then
pcall(function()
local res = httprequest({
Url = url,
Method = "GET"
})
if res and (res.StatusCode == 200 or res.Status == 200) and res.Body and #res.Body > 50 then
resContent = res.Body
end
end)
end
return resContent
end
getgenv()._TestHubConnections = getgenv()._TestHubConnections or {}
for name, conn in pairs(getgenv()._TestHubConnections) do
pcall(function() conn:Disconnect() end)
end
getgenv()._TestHubConnections = {}
local function trackConnection(name, conn)
if getgenv()._TestHubConnections[name] then
pcall(function() getgenv()._TestHubConnections[name]:Disconnect() end)
end
getgenv()._TestHubConnections[name] = conn
return conn
end
pcall(function() game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen() end)
local function triggerEnterTheGame()
local pg = lplr:FindFirstChild("PlayerGui")
local loadingGui = pg and pg:FindFirstChild("LoadingGUI")
if loadingGui and loadingGui.Enabled == true then
local playBtn = loadingGui:FindFirstChild("Play")
if playBtn then
local nowEnter = tick()
if (nowEnter - (tonumber(getgenv()._EnterGameFiredTick) or 0)) < 3.0 then
return false
end
getgenv()._EnterGameFiredTick = nowEnter
pcall(function()
if type(getconnections) == "function" then
for _, conn in pairs(getconnections(playBtn.MouseButton1Click or playBtn.Activated)) do
pcall(conn.Fire, conn)
end
end
local chest = ReplicatedStorage:FindFirstChild("Chest")
local etcFunc = chest and chest:FindFirstChild("Remotes")
and chest.Remotes:FindFirstChild("Functions")
and chest.Remotes.Functions:FindFirstChild("EtcFunction")
if etcFunc then
task.spawn(function()
pcall(function()
etcFunc:InvokeServer("EnterTheGame", {})
end)
end)
end
end)
if not getgenv()._EnterGameDoneTick then
getgenv()._EnterGameDoneTick = tick()
end
return true
end
end
return false
end
getgenv()._DismissRespawnLoading = function()
pcall(function()
local lg = game:GetService("Lighting")
for _, fx in ipairs(lg:GetChildren()) do
if fx:IsA("BlurEffect") and fx.Enabled then
fx.Enabled = false
end
end
end)
pcall(function()
local lp = game:GetService("Players").LocalPlayer
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
if not pg then return end
local loadingGui = pg:FindFirstChild("LoadingGUI")
if loadingGui and loadingGui.Enabled == true and loadingGui:FindFirstChild("Play") then
triggerEnterTheGame()
end
for _, gui in ipairs(pg:GetChildren()) do
if gui:IsA("ScreenGui") then
local n = (gui.Name or ""):lower()
local isProtected = n:find("maingui", 1, true) or n:find("orion", 1, true)
or n:find("testhub", 1, true) or n:find("backpack", 1, true)
or n:find("chat", 1, true) or n:find("touchgui", 1, true)
if not isProtected then
if n:find("loadinggui", 1, true) or n:find("loadscreen", 1, true)
or n:find("respawn", 1, true) or n:find("blackscreen", 1, true)
or n:find("fade", 1, true) or n:find("transition", 1, true)
or n:find("deathscreen", 1, true) then
gui.Enabled = false
end
end
end
end
end)
end
task.spawn(function()
local lp = game:GetService("Players").LocalPlayer
local pg = lp and lp:WaitForChild("PlayerGui", 10)
if pg then
if type(getgenv()._DismissRespawnLoading) == "function" then
getgenv()._DismissRespawnLoading()
end
trackConnection("PlayerGuiRespawnSkip", pg.ChildAdded:Connect(function(child)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if child and child:IsA("ScreenGui") then
local n = (child.Name or ""):lower()
if n:find("loadinggui", 1, true) or n:find("loadscreen", 1, true)
or n:find("respawn", 1, true) or n:find("blackscreen", 1, true)
or n:find("fade", 1, true) or n:find("transition", 1, true)
or n:find("deathscreen", 1, true) then
task.defer(function()
if type(getgenv()._DismissRespawnLoading) == "function" then
getgenv()._DismissRespawnLoading()
end
end)
end
end
end))
end
end)
task.spawn(function()
local attempts = 0
while attempts < 100 and getgenv()._TestHubBootGen == _myBootGen do
if triggerEnterTheGame() then
if not getgenv()._EnterGameDoneTick then
getgenv()._EnterGameDoneTick = tick()
end
task.wait(0.1)
break
end
if lplr:FindFirstChild("DataLoaded") then
if not getgenv()._EnterGameDoneTick then
getgenv()._EnterGameDoneTick = tick()
end
break
end
attempts = attempts + 1
task.wait(0.05)
end
end)
task.spawn(function()
local dailyStart = tick()
local claimedAny = false
while getgenv()._TestHubBootGen == _myBootGen and (tick() - dailyStart) < 60 do
task.wait(2)
pcall(function()
local pg = lplr and lplr:FindFirstChild("PlayerGui")
if pg then
for _, g in ipairs(pg:GetChildren()) do
if g:IsA("ScreenGui") and g.Enabled and (g.Name:lower():find("daily") or g.Name:lower():find("reward")) then
for _, desc in ipairs(g:GetDescendants()) do
if desc:IsA("GuiButton") and (desc.Name:lower():find("claim") or desc.Name:lower():find("close") or desc.Name:lower():find("ok") or (desc:IsA("TextButton") and (desc.Text:lower():find("claim") or desc.Text:lower():find("close")))) then
pcall(function()
if type(getconnections) == "function" then
for _, c in ipairs(getconnections(desc.MouseButton1Click or desc.Activated)) do
c:Fire()
claimedAny = true
end
end
end)
end
end
end
end
end
end)
if claimedAny then break end
end
end)
getgenv()._AutoHakiActive = true
getgenv()._LastHakiCheckTick = 0
getgenv()._KenInvokeInFlight = false
getgenv()._KenInvokeStartTick = 0
local function ensureHakiState(forceCheck)
if not getgenv()._AutoHakiActive then return end
local now = tick()
if not forceCheck and (now - (getgenv()._LastHakiCheckTick or 0) < 1.5) then
return
end
getgenv()._LastHakiCheckTick = now
local char = lplr.Character
if not char or not char:FindFirstChild("HumanoidRootPart") then return end
local charHum = char:FindFirstChild("Humanoid")
if charHum and charHum.Health <= 0 then return end
local charWorkshop = workspace:FindFirstChild("CharacterWorkshop")
local chest = ReplicatedStorage:FindFirstChild("Chest")
local remotes = chest and chest:FindFirstChild("Remotes")
local playerCharsH = workspace:FindFirstChild("PlayerCharacters")
local pCharH = playerCharsH and playerCharsH:FindFirstChild(lplr.Name)
local hakiIntVal = pCharH and pCharH:FindFirstChild("Services") and pCharH.Services:FindFirstChild("Haki")
local hasArmament
if hakiIntVal and hakiIntVal:IsA("ValueBase") then
hasArmament = (hakiIntVal.Value == true) or ((tonumber(hakiIntVal.Value) or 0) > 0)
else
hasArmament = (charWorkshop and charWorkshop:FindFirstChild(lplr.Name .. "ArmamentGroup") ~= nil)
or (char:FindFirstChild("ArmamentGroup") ~= nil)
or (char:FindFirstChild("Haki") ~= nil)
end
if not hasArmament then
local lastArmFire = getgenv()._LastArmamentFireTick or 0
local sinceRespawnH = now - (getgenv()._LastRespawnTick or 0)
local armCd = (sinceRespawnH < 3.5) and 1.6 or 2.5
local hakiReadyToToggle = (hakiIntVal ~= nil) or (sinceRespawnH >= 1.5)
if hakiReadyToToggle and (now - lastArmFire) >= armCd then
local events = remotes and remotes:FindFirstChild("Events")
local armEvent = events and events:FindFirstChild("Armament")
if armEvent then
getgenv()._LastArmamentFireTick = now
pcall(function() armEvent:FireServer() end)
end
end
end
pcall(function()
local playerChars = workspace:FindFirstChild("PlayerCharacters")
local pChar = playerChars and playerChars:FindFirstChild(lplr.Name)
local pSvcs = pChar and pChar:FindFirstChild("Services")
local kenVal = pSvcs and pSvcs:FindFirstChild("KenOpen")
local kenCharges = pSvcs and pSvcs:FindFirstChild("KenHaki")
local hasKenCharge = (not kenCharges) or ((tonumber(kenCharges.Value) or 0) > 0)
local kenThrottle = (getgenv()._InBossCombat == true) and 2.0 or 2.5
if kenVal and kenVal.Value == false and hasKenCharge and (now - (getgenv()._LastKenFireTick or 0)) >= kenThrottle then
if getgenv()._KenInvokeInFlight and (tick() - (getgenv()._KenInvokeStartTick or 0) > 3.0) then
getgenv()._KenInvokeInFlight = false
end
if not getgenv()._KenInvokeInFlight then
local funcs = remotes and remotes:FindFirstChild("Functions")
local kenEvent = funcs and funcs:FindFirstChild("KenEvent")
if kenEvent then
getgenv()._KenInvokeInFlight = true
getgenv()._KenInvokeStartTick = tick()
getgenv()._LastKenFireTick = now
task.spawn(function()
pcall(function() kenEvent:InvokeServer() end)
getgenv()._KenInvokeInFlight = false
end)
end
end
end
end)
end
trackConnection("InstantHaki_CharAdded", lplr.CharacterAdded:Connect(function(newChar)
task.wait(0.25)
if getgenv()._AutoHakiActive and getgenv()._TestHubBootGen == _myBootGen then
ensureHakiState(true)
task.wait(1.6)
if getgenv()._AutoHakiActive and getgenv()._TestHubBootGen == _myBootGen then
ensureHakiState()
end
end
end))
task.spawn(function()
task.wait(0.5)
if getgenv()._AutoHakiActive and getgenv()._TestHubBootGen == _myBootGen then
ensureHakiState(true)
task.wait(1.6)
if getgenv()._AutoHakiActive and getgenv()._TestHubBootGen == _myBootGen then
ensureHakiState()
end
end
end)
task.spawn(function()
while getgenv()._TestHubBootGen == _myBootGen do
task.wait(2.0)
pcall(function()
if getgenv()._AutoHakiActive then
ensureHakiState()
end
end)
end
end)
local function sea(value)
if value == 3 and game.PlaceId == 15759515082 then
return true
elseif value == 1 and game.PlaceId == 4520749081 then
return true
elseif value == 2 and game.PlaceId == 6381829480 then
return true
elseif value == 4 and game.PlaceId == 5931540094 then
return true
end
return false
end
local safePlatform = nil
local function getOrCreatePlatform()
if not safePlatform or not safePlatform.Parent then
local existing = workspace:FindFirstChild("AntiDrownSafetyPlatform")
if existing and existing:IsA("Part") then
safePlatform = existing
else
safePlatform = Instance.new("Part")
safePlatform.Name = "AntiDrownSafetyPlatform"
safePlatform.Size = Vector3.new(35, 2, 35)
safePlatform.Transparency = 1
safePlatform.Anchored = true
safePlatform.CanCollide = true
safePlatform.Material = Enum.Material.SmoothPlastic
safePlatform.Parent = workspace
end
end
return safePlatform
end
task.spawn(function()
local lp = game:GetService("Players").LocalPlayer
local _swimLockedHum = nil
local _drownRayParams = RaycastParams.new()
_drownRayParams.FilterType = Enum.RaycastFilterType.Exclude
while getgenv()._TestHubBootGen == _myBootGen do
task.wait(0.25)
pcall(function()
local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hrp or not hum or hum.Health <= 0 then return end
if _swimLockedHum ~= hum then
_swimLockedHum = hum
hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
end
local hState = hum:GetState()
if hState == Enum.HumanoidStateType.Swimming then
hum:ChangeState(Enum.HumanoidStateType.Running)
end
if not getgenv()._InBossCombat and not getgenv()._IsLootingChests then
if hrp.Anchored then hrp.Anchored = false end
if hum.PlatformStand then hum.PlatformStand = false end
if hState == Enum.HumanoidStateType.Ragdoll or hState == Enum.HumanoidStateType.FallingDown or hState == Enum.HumanoidStateType.Physics then
hum:ChangeState(Enum.HumanoidStateType.Running)
end
end
if getgenv()._IsLootingChests then
if not getgenv()._IsLootingChestsTick then
getgenv()._IsLootingChestsTick = tick()
elseif (tick() - getgenv()._IsLootingChestsTick) > 25 then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
warn("[TestHub] ⚠️ _IsLootingChests auto-cleared after 25s staleness")
end
end
if getgenv()._IsLootingChests then
if hrp.Position.Y < -8 then
local plat = getOrCreatePlatform()
plat.CFrame = CFrame.new(hrp.Position.X, 0, hrp.Position.Z)
plat.CanCollide = true
hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
hrp.CFrame = CFrame.new(hrp.Position.X, 4, hrp.Position.Z)
end
return
end
if getgenv()._InBossCombat or getgenv()._ActiveM1Boss ~= nil or (tick() - (getgenv()._LastBossSeenTick or 0)) < 3.0 then
if safePlatform and safePlatform.Parent and safePlatform.CanCollide then
safePlatform.CanCollide = false
end
if hrp.Position.Y < 2 then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
hrp.CFrame = CFrame.new(hrp.Position.X, 12, hrp.Position.Z) * (hrp.CFrame - hrp.CFrame.Position)
if type(stop) == "function" then stop() end
end
return
end
if getgenv()._IsAmbushingBoss == true then
return
end
local isOverSolidLand = false
local nowRayD = tick()
local gRayC = getgenv()._GroundRayCache
if type(gRayC) == "table" and gRayC.hrp == hrp and (nowRayD - (gRayC.t or 0)) < 0.35 and (hrp.Position - gRayC.pos).Magnitude < 4 then
isOverSolidLand = (gRayC.solid == true)
else
local ignoreList = {char}
if safePlatform and safePlatform.Parent then
table.insert(ignoreList, safePlatform)
end
_drownRayParams.FilterDescendantsInstances = ignoreList
local rayResult = workspace:Raycast(hrp.Position, Vector3.new(0, -30, 0), _drownRayParams)
if rayResult and rayResult.Instance and ((rayResult.Instance:IsA("Terrain") and rayResult.Material ~= Enum.Material.Water) or (not rayResult.Instance:IsA("Terrain") and rayResult.Instance.CanCollide)) then
isOverSolidLand = true
end
getgenv()._GroundRayCache = { hrp = hrp, pos = hrp.Position, solid = isOverSolidLand, t = nowRayD }
end
if not isOverSolidLand and hrp.Position.Y < 20 then
local plat = getOrCreatePlatform()
plat.CFrame = CFrame.new(hrp.Position.X, 51, hrp.Position.Z)
plat.CanCollide = true
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
hrp.CFrame = CFrame.new(hrp.Position.X, 55, hrp.Position.Z) * (hrp.CFrame - hrp.CFrame.Position)
if type(stop) == "function" then stop() end
elseif isOverSolidLand and safePlatform and safePlatform.Parent then
safePlatform.CanCollide = false
end
end)
end
end)
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._NewWeakKeyTable = function()
return setmetatable({}, { __mode = "k" })
end
getgenv()._PruneFailedServersCooldown = function(force)
local tbl = getgenv()._FailedServersCooldown
if type(tbl) ~= "table" then return end
local now = tick()
if not force and (now - (getgenv()._LastFailedCooldownPruneTick or 0)) < 60 then
local n = 0
for _ in pairs(tbl) do
n = n + 1
if n > 150 then break end
end
if n <= 150 then return end
end
getgenv()._LastFailedCooldownPruneTick = now
for k, exp in pairs(tbl) do
if type(exp) ~= "number" or exp <= now then
tbl[k] = nil
end
end
end
getgenv()._PruneFailedServersCooldown(true)
getgenv()._LastAttemptedJobId = getgenv()._LastAttemptedJobId or ""
getgenv()._ConsecutiveTpErrors = 0
getgenv()._LastTpErrorTick = 0
getgenv()._LastRespawnTick = 0
getgenv()._ServerEntryTick = tick()
getgenv()._InBossCombat = false
getgenv()._ActiveM1Boss = nil
getgenv()._ActiveM1BossAlive = false
getgenv()._IsEmergencyHealing = false
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._ChestReadyTimedOut = false
getgenv()._IsStoringFruit = false
getgenv()._IsStoringFruitTick = 0
getgenv()._Sea4SkipInFlight = false
getgenv()._Sea4SkipInFlightTick = 0
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._FullSniperState = nil
getgenv()._PostLootEvacExhaustedJob = nil
getgenv()._PostLootEvacFailsByJob = {}
getgenv()._NeedPostBossEvacJob = nil
getgenv()._LastLoopError = nil
getgenv()._SeaKingHopHeartbeatTick = 0
getgenv()._HunterHeartbeatTick = 0
getgenv()._LivePushHeartbeatTick = 0
getgenv()._ActiveHopTargetLabel = ""
getgenv()._ActiveHopStateLabel = ""
getgenv()._SpamTeleportRunning = false
getgenv()._NextAllowedTeleportTick = 0
getgenv()._HandlingErrorPrompt = false
getgenv()._DisconnectRetryActive = false
getgenv()._DisconnectRetryTick = 0
getgenv()._TeleportEnteringMutex = false
getgenv()._SafeJoinMutex = false
getgenv()._HubUIVisible = false
getgenv()._BootCompleted = false
getgenv()._LootedChests = getgenv()._NewWeakKeyTable()
getgenv()._ChestInteractions = getgenv()._NewWeakKeyTable()
getgenv()._ChestLootFirstSeenTick = getgenv()._NewWeakKeyTable()
getgenv()._ChestInitialStats = getgenv()._NewWeakKeyTable()
getgenv()._ChestHadCoins = getgenv()._NewWeakKeyTable()
do
local curBootJid = tostring(game.JobId or "")
local function pruneJobKeyTable(tbl)
if type(tbl) ~= "table" then return {} end
for k in pairs(tbl) do
if k ~= curBootJid then
tbl[k] = nil
end
end
if curBootJid ~= "" and type(tbl[curBootJid]) ~= "table" then
tbl[curBootJid] = {}
end
return tbl
end
getgenv()._LootedChestKeysByJob = pruneJobKeyTable(getgenv()._LootedChestKeysByJob)
getgenv()._NotifiedChestKeysByJob = pruneJobKeyTable(getgenv()._NotifiedChestKeysByJob)
end
getgenv()._ConfirmedLootCount = 0
getgenv()._CurrentWaveChestTotal = 0
getgenv()._ConfirmedLootCountByBoss = { ["Hydra"] = 0, ["Sea King"] = 0 }
getgenv()._WaveChestTotalByBoss = { ["Hydra"] = 0, ["Sea King"] = 0 }
getgenv()._LastLootedChestBossType = nil
getgenv()._CurrentLootingChestBossType = nil
getgenv()._LastLootedChestInfo = nil
getgenv()._ChestBossTypeByObj = getgenv()._NewWeakKeyTable()
getgenv()._BossHadHumanoid = getgenv()._NewWeakKeyTable()
getgenv()._BossHadVisibleBody = getgenv()._NewWeakKeyTable()
getgenv()._BossFirstSeenTick = getgenv()._NewWeakKeyTable()
getgenv()._KnownSeaBossModels = getgenv()._NewWeakKeyTable()
getgenv()._BossFadeStartTick = getgenv()._NewWeakKeyTable()
getgenv()._BossAimCoreNames = { "HumanoidRootPart", "Main", "Hull", "UpperTorso", "Torso", "Hitbox", "Body", "Head", "LowerTorso", "RootPart" }
getgenv()._ChestPromptCache = getgenv()._NewWeakKeyTable()
getgenv()._ChestPromptOrigHold = getgenv()._NewWeakKeyTable()
getgenv()._ChestActiveLootElapsed = getgenv()._NewWeakKeyTable()
getgenv()._ChestTimeoutCount = getgenv()._NewWeakKeyTable()
getgenv()._ChestTimedOutUntil = getgenv()._NewWeakKeyTable()
getgenv()._LastChestConfirmedTick = 0
getgenv()._LastChestRewardTick = 0
getgenv()._LastAutoStoredFruitTick = 0
getgenv()._NotifiedLootedChests = getgenv()._NewWeakKeyTable()
getgenv()._LastChestLootNotif = ""
getgenv()._PostLootMultiChestGraceUntil = nil
getgenv()._BossWasPresentInServer = false
getgenv()._LastBossSeenTick = 0
getgenv()._LastBossKilledTick = nil
getgenv()._LastKilledBossType = nil
getgenv()._LastHydraZeroHpTick = nil
getgenv()._LastSkCorpseTick = nil
getgenv()._LastSeaBossPos = nil
getgenv()._LastSmBossPos = nil
getgenv()._UnleashedAmbushStartTick = nil
getgenv()._EmptyUnleashedReported = false
getgenv()._SmWasPresentInServer = false
getgenv()._LastSmSeenTick = 0
getgenv()._LastSmKilledTick = nil
getgenv()._SmKilledType = nil
getgenv()._SmLootedCycle = false
getgenv()._SmUnleashedCleared = false
getgenv()._LastSmModelRemovedTick = nil
getgenv()._PostBossKillWaitStart = nil
getgenv()._HasLootedPostKillChest = false
getgenv()._PostBossKillHopReadyTick = nil
local function markPostBossKillHopCooldown(delaySec)
local waitSec = tonumber(delaySec) or 5.0
local readyAt = tick() + waitSec
getgenv()._PostBossKillHopReadyTick = math.max(getgenv()._PostBossKillHopReadyTick or 0, readyAt)
end
local ApiClient = {
BaseUrl = "",
PublicUrl = "",
ApiKey = "",
_fn = {
char = string.char,
byte = string.byte,
bxor = bit32.bxor,
band = bit32.band,
concat = table.concat,
pcall = pcall,
rawget = rawget,
dinfo = (type(debug) == "table" and type(debug.info) == "function") and debug.info or nil
},
_LastAntiTamperTick = 0,
_TamperTripped = false,
AutoSync = false,
SyncServers = true,
ConfigFile = "TestHubSaveKingLegacy/ApiConfig.json",
VisitedServersFile = "teleported_servers.txt",
VisitedTimestampsFile = "TestHubSaveKingLegacy/VisitedTimestamps.json",
RecentHopRingFile = "TestHubSaveKingLegacy/RecentHopRing_" .. tostring((game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or "0") .. ".json",
ClearedBossFile = "TestHubSaveKingLegacy/ClearedBossTimestamps.json",
VisitedServers = {},
VisitedTimestamps = {},
ClearedBossTimestamps = {},
RecentHopRing = {},
RecentHopSet = {},
MinRevisitSeconds = 3600,
ServerList = {},
MaxLocalServerList = 1000,
MaxRecentRing = 150,
_LastVisitedFetchTick = 0,
_VisitedFetchTTL = 150,
_FetchingVisitedAsync = false,
_LastVisitedDiskSaveTick = 0,
_LastDiskSyncTick = 0
}
function ApiClient:_DecodeSec(bytes, seed)
local fn = self._fn
local ch = (fn and fn.char) or string.char
local bx = (fn and fn.bxor) or bit32.bxor
local cc = (fn and fn.concat) or table.concat
local s = seed or 0
local out = {}
for i = 1, #bytes do
s = (s * 1664525 + 1013904223) % 4294967296
local kb = math.floor(s / 65536) % 256
out[i] = ch(bx(bytes[i], kb))
end
return cc(out)
end
function ApiClient:_GetDefaultUrl()
return "https://api.ttrieuphat201008.dpdns.org"
end
function ApiClient:_GetBotAuthHeaderName()
return self:_DecodeSec({48,1,162,189,26,160,64,212,169,217}, 0x91D4B735)
end
function ApiClient:_GetBotAuth()
return self:_DecodeSec({47,88,174,39,34,155,71,89,88,101,25,72,114,187,197,66,23,55,94,158,164,204,107,153,223,73,23,36,128,39,15,91,186,113,94,134,154,128,107}, 0xC372A81F)
end
function ApiClient:_CheckAntiTamper(forceScan)
if self._TamperTripped == true then
return true
end
local now = tick()
if not forceScan and self._LastAntiTamperTick and (now - self._LastAntiTamperTick) < 8.0 then
return false
end
self._LastAntiTamperTick = now
local fn = self._fn
local pc = (fn and fn.pcall) or pcall
local function splitSigs(rawStr)
local t = {}
for tok in string.gmatch(rawStr, "[^|]+") do
t[#t + 1] = tok
end
return t
end
local function matchesAny(str, list)
if type(str) ~= "string" or str == "" then return false end
local lo = str:lower()
for i = 1, #list do
if lo:find(list[i], 1, true) then
return true
end
end
return false
end
local guiSigs = splitSigs(self:_DecodeSec({138,253,248,93,214,36,115,44,157,84,222,171,120,56,83,113,174,216,16,204,32,53,79,165,71,48,152,160,89,10,249,22,219,235,246,155,189,212,253,207,250,199,188,155,50,44,148,204,83,231,212,42,207,45,115,13,14,179,235,200,12,136,0,25,48,130,16,13,183,73,171,182,34,68,24,166,125,16,132,0,107,239,178,155,148,255,98,216,157,213,75,122,184,116,45,240,91,65,154,101,247,141,40,110,252,32,204,157,194,234,212,0,65,66,12,47,107,119,0,251,229,8}, 0x7B3C51E9))
local envSigs = splitSigs(self:_DecodeSec({85,100,0,97,227,66,216,231,242,137,15,100,27,142,2,99,144,74,135,79,27,207,195,190,140,191,248,160,209,218,107,172,239,116,210,254,74,249,185,226,177,1,80,180,232,220,8,46,172,91,247,65,146,66,199,55,30,239,196,122,248,161,223,82,201,9,15,58,134,223,105,163,11,143,175,110,219,140,31,3,12,139,174,49,177,81,104,75,192,107,37,1,81,234,53,65,240,151,134}, 0x2F8A64D3))
local dbgSigs = splitSigs(self:_DecodeSec({229,244,148,24,188,8,129,171,84,107,116,42,27,171,110,142,158,239,255,229,243,95,206,230,253,108,156,123,122,203,63,198,165,152,167,171,168,208,124,178,17,46,67,79,22,195,162,151,55,205,108,193,22,26,73,88,228,166,163,211,99,110,136,63,144,245,184,146,198,107,167,4,191}, 0x6D4E92B5))
local tripped = false
local function scanContainer(container, screenGuiOnly)
if tripped or not container then return end
pc(function()
for _, ch in ipairs(container:GetChildren()) do
if (not screenGuiOnly) or ch:IsA("ScreenGui") then
if matchesAny(ch.Name, guiSigs) then
tripped = true
return
end
end
end
end)
end
pc(function()
scanContainer(game:GetService("CoreGui"), false)
end)
if not tripped and type(gethui) == "function" then
pc(function()
local h = gethui()
if h then scanContainer(h, false) end
end)
end
if not tripped then
pc(function()
local lp = game:GetService("Players").LocalPlayer
local pg = lp and lp:FindFirstChild("PlayerGui")
if pg then scanContainer(pg, true) end
end)
end
if not tripped and type(getgenv) == "function" then
pc(function()
local ge = getgenv()
if type(ge) == "table" then
for k in pairs(ge) do
if type(k) == "string" and matchesAny(k, envSigs) then
tripped = true
return
end
end
end
end)
end
local dinfo = fn and fn.dinfo
if not tripped and type(dinfo) == "function" then
pc(function()
local watchFns = {
loadstring,
httprequest,
(type(writefile) == "function" and writefile) or nil,
(type(setclipboard) == "function" and setclipboard) or nil
}
for i = 1, 4 do
local wf = watchFns[i]
if type(wf) == "function" then
local okI, srcI = pc(dinfo, wf, "s")
if okI and type(srcI) == "string" and srcI ~= "" and srcI ~= "[C]" and matchesAny(srcI, dbgSigs) then
tripped = true
return
end
end
end
end)
end
if tripped then
self._TamperTripped = true
return true
end
return false
end
ApiClient.BaseUrl = ApiClient:_GetDefaultUrl()
ApiClient.PublicUrl = ApiClient.BaseUrl
function ApiClient:SetCredentials(baseUrl, apiKey)
self.BaseUrl = (baseUrl or ""):gsub("/+$", "")
self.ApiKey = apiKey or ""
self:SaveConfig()
end
function ApiClient:SaveConfig()
pcall(function()
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
local cfg = {
BaseUrl = self.BaseUrl,
ApiKey = self.ApiKey,
SyncServers = self.SyncServers
}
safeWriteFile(self.ConfigFile, game:GetService("HttpService"):JSONEncode(cfg))
end)
end
function ApiClient:LoadConfig()
pcall(function()
local cfgMigrated = false
if safeIsFile(self.ConfigFile) then
local raw = safeReadFile(self.ConfigFile)
local ok, data = pcall(function() return game:GetService("HttpService"):JSONDecode(raw) end)
if ok and type(data) == "table" then
if data.BaseUrl and data.BaseUrl ~= "" then
local loadedUrl = tostring(data.BaseUrl):gsub("/+$", "")
if loadedUrl:lower():find(".click", 1, true) or loadedUrl:lower():find("phanduyloi03092009.workers.dev", 1, true) then
self.BaseUrl = self:_GetDefaultUrl()
cfgMigrated = true
else
self.BaseUrl = loadedUrl
end
end
if data.ApiKey and data.ApiKey ~= "" then self.ApiKey = data.ApiKey end
if data.SyncServers ~= nil then self.SyncServers = data.SyncServers end
end
end
local envUrl = getgenv().TESTHUB_API_URL
local envKey = getgenv().TESTHUB_API_KEY
local envChanged = false
if type(envUrl) == "string" and envUrl:match("^https?://") then
local cleanUrl = envUrl:gsub("/+$", "")
if self.BaseUrl ~= cleanUrl then
self.BaseUrl = cleanUrl
envChanged = true
end
end
if type(envKey) == "string" and envKey ~= "" and self.ApiKey ~= envKey then
self.ApiKey = envKey
envChanged = true
end
if envChanged or cfgMigrated then
self:SaveConfig()
end
end)
self:_CheckAntiTamper(true)
end
function ApiClient:SyncDiskVisited(minIntervalSec)
local interval = tonumber(minIntervalSec) or 15
local now = tick()
if interval > 0 and (now - (self._LastDiskSyncTick or 0)) < interval then
return
end
self._LastDiskSyncTick = now
pcall(function()
self.VisitedTimestamps = self.VisitedTimestamps or {}
self.VisitedServers = self.VisitedServers or {}
self.RecentHopRing = self.RecentHopRing or {}
self.RecentHopSet = self.RecentHopSet or {}
local nowSec = ApiClient:GetNowEpoch()
local pruneBefore = nowSec - 3600
if safeIsFile(self.VisitedTimestampsFile) then
local rawTs = safeReadFile(self.VisitedTimestampsFile)
if rawTs and rawTs ~= "" then
local okDec, dec = pcall(function()
return game:GetService("HttpService"):JSONDecode(rawTs)
end)
if okDec and type(dec) == "table" then
for sId, ts in pairs(dec) do
local nId = self:NormalizeJobId(sId)
local tNum = tonumber(ts)
if nId ~= "" and tNum and tNum >= pruneBefore then
local curTs = tonumber(self.VisitedTimestamps[nId]) or 0
if tNum > curTs then
self.VisitedTimestamps[nId] = tNum
end
end
end
end
end
end
if safeIsFile(self.RecentHopRingFile) then
local rawRing = safeReadFile(self.RecentHopRingFile)
if rawRing and rawRing ~= "" then
local okRing, decRing = pcall(function()
return game:GetService("HttpService"):JSONDecode(rawRing)
end)
if okRing and type(decRing) == "table" then
local mergedMap = {}
for _, item in ipairs(self.RecentHopRing) do
if type(item) == "table" and item.id and item.id ~= "" then
local nId = self:NormalizeJobId(item.id)
if nId ~= "" then
mergedMap[nId] = math.max(mergedMap[nId] or 0, tonumber(item.ts) or 0)
end
end
end
for _, item in ipairs(decRing) do
if type(item) == "table" and item.id and item.id ~= "" then
local nId = self:NormalizeJobId(item.id)
local t = tonumber(item.ts) or 0
if nId ~= "" and t >= pruneBefore then
mergedMap[nId] = math.max(mergedMap[nId] or 0, t)
if t > (tonumber(self.VisitedTimestamps[nId]) or 0) then
self.VisitedTimestamps[nId] = t
end
end
end
end
local flat = {}
for id, t in pairs(mergedMap) do
if t >= pruneBefore then
table.insert(flat, { id = id, ts = t })
end
end
table.sort(flat, function(a, b) return a.ts < b.ts end)
local maxR = self.MaxRecentRing or 150
if #flat > maxR then
local sliced = {}
local startIdx = #flat - maxR + 1
for idx = startIdx, #flat do
sliced[#sliced + 1] = flat[idx]
end
flat = sliced
end
self.RecentHopRing = flat
local newSet = {}
for idx = 1, #flat do
newSet[flat[idx].id] = flat[idx].ts
end
self.RecentHopSet = newSet
end
end
end
if safeIsFile(self.ClearedBossFile) then
local rawCl = safeReadFile(self.ClearedBossFile)
if rawCl and rawCl ~= "" then
local okCl, decCl = pcall(function()
return game:GetService("HttpService"):JSONDecode(rawCl)
end)
if okCl and type(decCl) == "table" then
self.ClearedBossTimestamps = self.ClearedBossTimestamps or {}
local clearPrune = nowSec - 7200
for sId, ts in pairs(decCl) do
local nId = self:NormalizeJobId(sId)
local tNum = tonumber(ts)
if nId ~= "" and tNum and tNum >= clearPrune then
self.ClearedBossTimestamps[nId] = math.max(tonumber(self.ClearedBossTimestamps[nId]) or 0, tNum)
end
end
end
end
end
end)
end
function ApiClient:InitVisitedServers()
pcall(function()
self.VisitedTimestamps = self.VisitedTimestamps or {}
self.RecentHopRing = self.RecentHopRing or {}
self.RecentHopSet = self.RecentHopSet or {}
self:SyncDiskVisited(0)
if safeIsFile(self.VisitedServersFile) then
local raw = safeReadFile(self.VisitedServersFile)
local parsed = {}
local seen = {}
for id in string.gmatch(raw or "", "[^\n]+") do
local trimmed = self:NormalizeJobId(id)
if trimmed ~= "" and not seen[trimmed] then
seen[trimmed] = true
table.insert(parsed, trimmed)
end
end
local maxKeep = self.MaxLocalServerList or 1000
local startIdx = math.max(1, #parsed - maxKeep + 1)
for i = startIdx, #parsed do
local sId = parsed[i]
self.VisitedServers[sId] = true
table.insert(self.ServerList, sId)
end
end
for sId, _ in pairs(self.VisitedTimestamps) do
local nId = self:NormalizeJobId(sId)
if nId ~= "" and not self.VisitedServers[nId] then
self.VisitedServers[nId] = true
table.insert(self.ServerList, nId)
end
end
end)
end
function ApiClient:FlushVisitedFiles(syncNow)
local isSync = (syncNow == true)
local doTs = (self._DirtyVisitedTs == true)
local doCleared = (self._DirtyCleared == true)
local doRing = (self._DirtyRing == true)
local doTxt = (self._DirtyTxt == true)
if not (doTs or doCleared or doRing or doTxt) then
return
end
if (not isSync) and self._FlushVisitedInFlight then
self._FlushVisitedPendingAgain = true
return
end
local myFlushGen = _myBootGen
local function doFlushBody()
local anyTear = false
local runTs = (self._DirtyVisitedTs == true)
local runCleared = (self._DirtyCleared == true)
local runRing = (not isSync) and (self._DirtyRing == true)
local runTxt = (not isSync) and (self._DirtyTxt == true)
pcall(function()
if getgenv()._TestHubBootGen ~= myFlushGen then return end
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
local nowSec = ApiClient:GetNowEpoch()
local pruneBefore = nowSec - 3600
local mergedTs = self.VisitedTimestamps or {}
if runTs then
local skipMergeTs = (self._SkipMergeTsOnce == true)
self._SkipMergeTsOnce = false
mergedTs = {}
local canWriteTs = true
if (not skipMergeTs) and safeIsFile(self.VisitedTimestampsFile) then
local rawDisk = safeReadFile(self.VisitedTimestampsFile)
if rawDisk and #rawDisk > 2 then
local okD, decD = pcall(HttpService.JSONDecode, HttpService, rawDisk)
if okD and type(decD) == "table" then
self._VisitedTsReadFailCount = 0
for k, v in pairs(decD) do
local nk = self:NormalizeJobId(k)
local tNum = tonumber(v)
if nk ~= "" and tNum and tNum >= pruneBefore then
mergedTs[nk] = math.max(mergedTs[nk] or 0, tNum)
end
end
else
anyTear = true
self._VisitedTsReadFailCount = (self._VisitedTsReadFailCount or 0) + 1
if self._VisitedTsReadFailCount < 3 then
canWriteTs = false
else
self._VisitedTsReadFailCount = 0
end
end
end
end
for k, v in pairs(self.VisitedTimestamps or {}) do
local nk = self:NormalizeJobId(k)
local tNum = tonumber(v)
if nk ~= "" and tNum and tNum >= pruneBefore then
mergedTs[nk] = math.max(mergedTs[nk] or 0, tNum)
end
end
local tsArr = {}
for k, v in pairs(mergedTs) do
tsArr[#tsArr + 1] = { k = k, v = v }
end
if #tsArr > 2500 then
table.sort(tsArr, function(a, b) return a.v > b.v end)
local cappedTs = {}
for i = 1, 2500 do
cappedTs[tsArr[i].k] = tsArr[i].v
end
mergedTs = cappedTs
end
self.VisitedTimestamps = mergedTs
if canWriteTs then
local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, mergedTs)
if okEnc and encoded then
safeWriteFile(self.VisitedTimestampsFile, encoded)
self._DirtyVisitedTs = false
end
end
end
if runRing then
task.wait()
if getgenv()._TestHubBootGen ~= myFlushGen then return end
local skipMergeRing = (self._SkipMergeRingOnce == true)
self._SkipMergeRingOnce = false
local ringMap = {}
local canWriteRing = true
if (not skipMergeRing) and safeIsFile(self.RecentHopRingFile) then
local rawRing = safeReadFile(self.RecentHopRingFile)
if rawRing and #rawRing > 2 then
local okR, decR = pcall(HttpService.JSONDecode, HttpService, rawRing)
if okR and type(decR) == "table" then
self._RecentRingReadFailCount = 0
for _, it in ipairs(decR) do
if type(it) == "table" and it.id and it.id ~= "" then
local nid = self:NormalizeJobId(it.id)
local t = tonumber(it.ts) or 0
if nid ~= "" and t >= pruneBefore then
ringMap[nid] = math.max(ringMap[nid] or 0, t)
end
end
end
else
anyTear = true
self._RecentRingReadFailCount = (self._RecentRingReadFailCount or 0) + 1
if self._RecentRingReadFailCount < 3 then
canWriteRing = false
else
self._RecentRingReadFailCount = 0
end
end
end
end
for _, it in ipairs(self.RecentHopRing or {}) do
if type(it) == "table" and it.id and it.id ~= "" then
local nid = self:NormalizeJobId(it.id)
local t = tonumber(it.ts) or 0
if nid ~= "" and t >= pruneBefore then
ringMap[nid] = math.max(ringMap[nid] or 0, t)
end
end
end
local flatRing = {}
for id, t in pairs(ringMap) do
flatRing[#flatRing + 1] = { id = id, ts = t }
end
table.sort(flatRing, function(a, b) return a.ts < b.ts end)
local maxR = self.MaxRecentRing or 150
if #flatRing > maxR then
local slicedRing = {}
local startIdx = #flatRing - maxR + 1
for idx = startIdx, #flatRing do
slicedRing[#slicedRing + 1] = flatRing[idx]
end
flatRing = slicedRing
end
self.RecentHopRing = flatRing
local newSet = {}
for idx = 1, #flatRing do
newSet[flatRing[idx].id] = flatRing[idx].ts
end
self.RecentHopSet = newSet
if canWriteRing then
local okRingEnc, ringEnc = pcall(HttpService.JSONEncode, HttpService, flatRing)
if okRingEnc and ringEnc then
safeWriteFile(self.RecentHopRingFile, ringEnc)
self._DirtyRing = false
end
end
end
if runTxt then
task.wait()
if getgenv()._TestHubBootGen ~= myFlushGen then return end
local skipMergeTxt = (self._SkipMergeTxtOnce == true)
self._SkipMergeTxtOnce = false
local seenTxt = {}
local cleanList = {}
if (not skipMergeTxt) and safeIsFile(self.VisitedServersFile) then
local rawTxtDisk = safeReadFile(self.VisitedServersFile)
for line in string.gmatch(rawTxtDisk or "", "[^\n]+") do
local ns = self:NormalizeJobId(line)
if ns ~= "" and not seenTxt[ns] then
seenTxt[ns] = true
cleanList[#cleanList + 1] = ns
end
end
end
for _, sId in ipairs(self.ServerList or {}) do
local ns = self:NormalizeJobId(sId)
if ns ~= "" and not seenTxt[ns] then
seenTxt[ns] = true
cleanList[#cleanList + 1] = ns
end
end
for sId, _ in pairs(mergedTs) do
if not seenTxt[sId] then
seenTxt[sId] = true
cleanList[#cleanList + 1] = sId
end
end
local maxKeep = self.MaxLocalServerList or 1000
if #cleanList > maxKeep then
local startIdx = #cleanList - maxKeep + 1
for idx = 1, startIdx - 1 do
local evicted = cleanList[idx]
if evicted and not mergedTs[evicted] then
self.VisitedServers[evicted] = nil
end
end
local slicedList = {}
for idx = startIdx, #cleanList do
slicedList[#slicedList + 1] = cleanList[idx]
end
cleanList = slicedList
end
self.ServerList = cleanList
safeWriteFile(self.VisitedServersFile, table.concat(cleanList, "\n"))
self._DirtyTxt = false
end
if runCleared then
if not isSync then
task.wait()
if getgenv()._TestHubBootGen ~= myFlushGen then return end
end
local mergedCleared = {}
local clearPrune = nowSec - 7200
local canWriteCleared = true
if safeIsFile(self.ClearedBossFile) then
local rawCl = safeReadFile(self.ClearedBossFile)
if rawCl and #rawCl > 2 then
local okCl, decCl = pcall(HttpService.JSONDecode, HttpService, rawCl)
if okCl and type(decCl) == "table" then
self._ClearedBossReadFailCount = 0
for k, v in pairs(decCl) do
local nk = self:NormalizeJobId(k)
local t = tonumber(v)
if nk ~= "" and t and t >= clearPrune then
mergedCleared[nk] = math.max(mergedCleared[nk] or 0, t)
end
end
else
anyTear = true
self._ClearedBossReadFailCount = (self._ClearedBossReadFailCount or 0) + 1
if self._ClearedBossReadFailCount < 3 then
canWriteCleared = false
else
self._ClearedBossReadFailCount = 0
end
end
end
end
for k, v in pairs(self.ClearedBossTimestamps or {}) do
local nk = self:NormalizeJobId(k)
local t = tonumber(v)
if nk ~= "" and t and t >= clearPrune then
mergedCleared[nk] = math.max(mergedCleared[nk] or 0, t)
end
end
local clArr = {}
for k, v in pairs(mergedCleared) do
clArr[#clArr + 1] = { k = k, v = v }
end
if #clArr > 500 then
table.sort(clArr, function(a, b) return a.v > b.v end)
local cappedCl = {}
for i = 1, 500 do
cappedCl[clArr[i].k] = clArr[i].v
end
mergedCleared = cappedCl
end
self.ClearedBossTimestamps = mergedCleared
if canWriteCleared then
local okClEnc, clEnc = pcall(HttpService.JSONEncode, HttpService, mergedCleared)
if okClEnc and clEnc then
safeWriteFile(self.ClearedBossFile, clEnc)
self._DirtyCleared = false
end
end
end
end)
if anyTear and not self._FlushTearRetryScheduled then
self._FlushTearRetryScheduled = true
task.delay(0.30, function()
self._FlushTearRetryScheduled = false
if getgenv()._TestHubBootGen == myFlushGen then
self:FlushVisitedFiles(false)
end
end)
end
return anyTear
end
if isSync then
doFlushBody()
if self._DirtyRing or self._DirtyTxt then
self:FlushVisitedFiles(false)
end
return
end
self._FlushVisitedInFlight = true
task.spawn(function()
local hadTear = doFlushBody()
self._FlushVisitedInFlight = false
if (not hadTear) and self._FlushVisitedPendingAgain and getgenv()._TestHubBootGen == myFlushGen then
self._FlushVisitedPendingAgain = false
self:FlushVisitedFiles(false)
end
end)
end
function ApiClient:MarkBossCleared(jobId)
local jid = self:NormalizeJobId(jobId or game.JobId)
if not self:IsValidJobId(jid) then return end
self.ClearedBossTimestamps = self.ClearedBossTimestamps or {}
self.ClearedBossTimestamps[jid] = ApiClient:GetNowEpoch()
self._DirtyCleared = true
local myClearGen = _myBootGen
task.defer(function()
if getgenv()._TestHubBootGen == myClearGen then
pcall(function() self:SaveVisitedServer(jid, true) end)
end
end)
end
function ApiClient:NormalizeJobId(v)
return (tostring(v or ""):match("^%s*(.-)%s*$") or ""):lower()
end
function ApiClient:IsValidJobId(v)
local n = self:NormalizeJobId(v)
return (#n >= 32 and #n <= 40 and n:match("^[0-9a-f%-]+$") ~= nil)
end
function ApiClient:_GetRawEpochMs()
local ok, st = pcall(workspace.GetServerTimeNow, workspace)
if ok and type(st) == "number" and st > 1000000000 then
return math.floor(st * 1000 + 0.5)
end
return math.floor(tick() * 1000)
end
function ApiClient:_GetRawEpoch()
return math.floor(self:_GetRawEpochMs() / 1000)
end
function ApiClient:GetTimeSource()
return (self._ApiMonoBaseServerMs ~= nil and self._ApiMonoBaseClockMs ~= nil) and "api_mono" or "roblox_server"
end
function ApiClient:GetNowEpochMs()
if self._ApiMonoBaseServerMs ~= nil and self._ApiMonoBaseClockMs ~= nil then
return math.floor(self._ApiMonoBaseServerMs + ((os.clock() * 1000) - self._ApiMonoBaseClockMs) + 0.5)
end
return self:_GetRawEpochMs()
end
function ApiClient:GetNowEpoch()
return math.floor(self:GetNowEpochMs() / 1000)
end
function ApiClient:_CalibrateClockFromHeaders(headers, reqStartMonoMs, responseData)
local apiUtcMs = nil
if type(headers) == "table" then
local srvMsRaw = headers["X-Server-Time-Ms"] or headers["x-server-time-ms"] or headers["X-SERVER-TIME-MS"]
if srvMsRaw == nil then
for hkC, hvC in pairs(headers) do
if type(hkC) == "string" and hkC:lower() == "x-server-time-ms" then
srvMsRaw = hvC
break
end
end
end
local srvMsNum = tonumber(srvMsRaw)
if srvMsNum and srvMsNum == srvMsNum and srvMsNum > 0 then
if srvMsNum < 1e11 then srvMsNum = srvMsNum * 1000 end
if srvMsNum >= 1700000000000 then
apiUtcMs = srvMsNum
end
end
end
if not apiUtcMs and type(responseData) == "table" then
local bodyMs = tonumber(responseData.serverTimeMs or responseData.serverTime)
if bodyMs and bodyMs == bodyMs and bodyMs > 0 then
if bodyMs < 1e11 then bodyMs = bodyMs * 1000 end
if bodyMs >= 1700000000000 then
apiUtcMs = bodyMs
end
end
end
local usedCoarseDate = false
if not apiUtcMs and ((self._ApiClockCalibrated ~= true) or self._ApiClockWasCoarse == true) and type(headers) == "table" then
local dateStr = headers["Date"] or headers["date"] or headers["DATE"]
if type(dateStr) ~= "string" or #dateStr < 20 then return end
local dStr, monStr, yStr, hStr, miStr, sStr = dateStr:match("%a+,%s+(%d%d?)%s+(%a%a%a)%s+(%d%d%d%d)%s+(%d%d):(%d%d):(%d%d)%s+GMT")
if not dStr then return end
local monMap = {
jan = 1, feb = 2, mar = 3, apr = 4, may = 5, jun = 6,
jul = 7, aug = 8, sep = 9, oct = 10, nov = 11, dec = 12
}
local mn = monMap[monStr:lower()]
local dy, yr = tonumber(dStr), tonumber(yStr)
local hr, mi, sc = tonumber(hStr), tonumber(miStr), tonumber(sStr)
if not (mn and dy and yr and hr and mi and sc) then return end
if mn <= 2 then yr = yr - 1; mn = mn + 9 else mn = mn - 3 end
local era = math.floor(yr / 400)
local yoe = yr - era * 400
local doy = math.floor((153 * mn + 2) / 5) + dy - 1
local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
local days = era * 146097 + doe - 719468
apiUtcMs = (days * 86400 + hr * 3600 + mi * 60 + sc) * 1000 + 500
usedCoarseDate = true
end
if not apiUtcMs or apiUtcMs < 1700000000000 then return end
local nowMonoMs = os.clock() * 1000
local rttMs = 0
if tonumber(reqStartMonoMs) ~= nil then
rttMs = math.clamp(nowMonoMs - tonumber(reqStartMonoMs), 0, 10000)
end
local wasCalibrated = (self._ApiClockCalibrated == true)
local wasCoarse = (self._ApiClockWasCoarse == true)
if wasCalibrated and (not wasCoarse) and rttMs > 2200 then
return
end
local targetServerMs = apiUtcMs + (rttMs * 0.5)
local nowRawMs = self:_GetRawEpochMs()
local newOffsetMs = targetServerMs - nowRawMs
if math.abs(newOffsetMs) > 86400000 then return end
local prevOffsetMs = tonumber(self._ClockOffsetMs)
if (not wasCalibrated) or (wasCoarse and not usedCoarseDate) or self._ApiMonoBaseServerMs == nil or self._ApiMonoBaseClockMs == nil then
self._ApiMonoBaseServerMs = targetServerMs
self._ApiMonoBaseClockMs = nowMonoMs
self._ApiClockCalibrated = true
self._ApiClockWasCoarse = usedCoarseDate
self._PendingClockSnapDeltaMs = nil
else
local predServerMs = self._ApiMonoBaseServerMs + (nowMonoMs - self._ApiMonoBaseClockMs)
local deltaMs = targetServerMs - predServerMs
if math.abs(deltaMs) > 500 then
if (not usedCoarseDate) and rttMs <= 1200 then
local prevPend = tonumber(self._PendingClockSnapDeltaMs)
if prevPend ~= nil and math.abs(deltaMs - prevPend) <= 400 then
self._ApiMonoBaseServerMs = targetServerMs
self._PendingClockSnapDeltaMs = nil
else
self._PendingClockSnapDeltaMs = deltaMs
local alphaBig = (rttMs <= 400) and 0.25 or 0.12
self._ApiMonoBaseServerMs = predServerMs + (deltaMs * alphaBig)
end
else
self._PendingClockSnapDeltaMs = nil
self._ApiMonoBaseServerMs = predServerMs + (deltaMs * 0.12)
end
else
self._PendingClockSnapDeltaMs = nil
local alphaSm = (rttMs <= 400) and 0.25 or 0.12
self._ApiMonoBaseServerMs = predServerMs + (deltaMs * alphaSm)
end
self._ApiMonoBaseClockMs = nowMonoMs
end
self._ClockOffsetMs = self._ApiMonoBaseServerMs - nowRawMs
self._ApiClockOffsetMs = self._ClockOffsetMs
self._ApiClockOffset = self._ClockOffsetMs / 1000
getgenv()._ApiClockOffsetMs = math.floor(self._ClockOffsetMs + 0.5)
getgenv()._ApiClockOffset = math.floor(self._ApiClockOffset + 0.5)
getgenv()._ApiTimeSource = "api_mono"
local shiftSec = math.abs(self._ClockOffsetMs - (prevOffsetMs or 0)) / 1000
local nowShiftTick = tick()
if shiftSec >= 1.0 and (nowShiftTick - (tonumber(self._LastClockShiftResyncTick) or 0)) >= 10.0 then
self._LastClockShiftResyncTick = nowShiftTick
local curJidCal = tostring(game.JobId or "")
if type(self._LastReportSpawnByKey) == "table" and #curJidCal >= 32 then
self._LastReportSpawnByKey[curJidCal .. "|Hydra"] = nil
self._LastReportSpawnByKey[curJidCal .. "|Sea King"] = nil
end
local myCalGen = _myBootGen
task.defer(function()
if getgenv()._TestHubBootGen == myCalGen and type(getgenv()._ForceResyncCurrentServerTimer) == "function" then
pcall(getgenv()._ForceResyncCurrentServerTimer)
end
end)
end
end
function ApiClient:ParseEpochSeconds(v)
if v == nil then return 0 end
local n = tonumber(v)
if n and n == n then
if n > 1e11 then return math.floor(n / 1000) end
return math.floor(n)
end
if type(v) == "string" then
local y, mo, d, h, mi, s = v:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)[T ](%d%d):(%d%d):(%d%d)")
if y then
local yr, mn, dy = tonumber(y), tonumber(mo), tonumber(d)
if yr and mn and dy then
if mn <= 2 then yr = yr - 1; mn = mn + 9 else mn = mn - 3 end
local era = math.floor(yr / 400)
local yoe = yr - era * 400
local doy = math.floor((153 * mn + 2) / 5) + dy - 1
local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
local days = era * 146097 + doe - 719468
return days * 86400 + (tonumber(h) or 0) * 3600 + (tonumber(mi) or 0) * 60 + (tonumber(s) or 0)
end
end
end
return 0
end
function ApiClient:IsServerVisited(jobId, cooldownSec, localOnly, allowRevisitForBoss, allowHydraChestRejoin, itemSpawnAtEpoch)
local rawJid = tostring(jobId or "")
local jid = self:NormalizeJobId(rawJid)
if jid == "" then return true end
local failedCooldown = getgenv()._FailedServersCooldown or {}
local fExp = failedCooldown[jid] or failedCooldown[rawJid]
if fExp and tick() < fExp then
return true
end
local nowSec = ApiClient:GetNowEpoch()
if type(self.GetSharedFailedServers) == "function" then
local sFailMap = self:GetSharedFailedServers(false)
local sfRec = type(sFailMap) == "table" and sFailMap[jid] or nil
if type(sfRec) == "table" and (tonumber(sfRec.exp) or 0) > nowSec then
return true
end
end
if allowHydraChestRejoin == true then
if type(self.HasAccountLootedHydraChest) == "function" and self:HasAccountLootedHydraChest(jid) then
return true
end
return false
end
local clearedTs = self.ClearedBossTimestamps and (self.ClearedBossTimestamps[jid] or self.ClearedBossTimestamps[rawJid])
if clearedTs and (nowSec - clearedTs) < 3600 then
local spawnEp = tonumber(itemSpawnAtEpoch)
if spawnEp and spawnEp > 1e11 then spawnEp = math.floor(spawnEp / 1000) end
if not (spawnEp and spawnEp > (clearedTs + 1800)) then
return true
end
end
local cd = tonumber(cooldownSec) or self.MinRevisitSeconds or 3600
local ts = self.VisitedTimestamps and (self.VisitedTimestamps[jid] or self.VisitedTimestamps[rawJid])
if ts then
local visitedGate = (allowRevisitForBoss == true) and 20 or cd
if (nowSec - ts) < visitedGate then
return true
end
end
local ringTs = self.RecentHopSet and (self.RecentHopSet[jid] or self.RecentHopSet[rawJid])
local ringCd = (allowRevisitForBoss == true) and 20 or math.max(cd, 3600)
if ringTs and (nowSec - ringTs) < ringCd then
return true
end
if localOnly == true then
return false
end
return self.VisitedServers and (self.VisitedServers[jid] == true or self.VisitedServers[rawJid] == true) and (not ts)
end
function ApiClient:Request(method, endpoint, body, customHeaders, timeoutSec)
local ep = tostring(endpoint or "")
local mUp = tostring(method or "GET"):upper()
local lpName = (game.Players and game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "ScoutBot"

if mUp == "POST" and ep:find("/api/boss/report", 1, true) and type(body) == "table" then
local jid = tostring(body.jobId or "")
local stLow = tostring(body.state or ""):lower()
local acc = tostring(body.account or body.user or lpName)
local chRem = tonumber(body.chestsRemaining or body.chestCount) or 0
if stLow == "full" then
return self:_RawRequest("POST", "/api/release", { jobId = jid, account = acc, reason = "full" }, customHeaders, timeoutSec)
elseif stLow == "shutdown" or stLow == "closed" or stLow == "crashed" or stLow == "removed" then
return self:_RawRequest("POST", "/api/release", { jobId = jid, account = acc, reason = "teleport_fail" }, customHeaders, timeoutSec)
elseif stLow == "cleared" or stLow == "completed" or stLow == "cooldown" or ((stLow == "defeated" or stLow == "killed" or stLow == "dead") and chRem == 0) then
return self:_RawRequest("POST", "/api/release", { jobId = jid, account = acc, reason = "chest_empty" }, customHeaders, timeoutSec)
else
local secRem = tonumber(body.secondsRemaining or body.secondsLeft)
local bTypeStr = tostring(body.bossType or "")
local isHydra = (bTypeStr:lower():find("hydra", 1, true) ~= nil) or (body.isConfirmedHydra == true)
local isAlive = (stLow == "alive" or stLow == "spawned" or stLow == "active" or stLow == "unleashed")
local mapped = {
jobId = jid,
placeId = tonumber(body.placeId) or 6381829480,
poseSec = secRem,
poseText = body.poseText or (secRem and string.format("%02d:%02d", math.floor(secRem / 60), secRem % 60) or "--:--"),
isHydra = isHydra,
bossAlive = isAlive,
hasChest = (chRem > 0) or (stLow == "chest_available"),
chestCount = chRem,
islandSpawned = isAlive or (secRem ~= nil and secRem <= 0),
players = tonumber(body.playerCount or body.players) or 0,
maxPlayers = tonumber(body.maxPlayers) or 12,
reporter = acc
}
return self:_RawRequest("POST", "/api/report", mapped, customHeaders, timeoutSec)
end
elseif mUp == "POST" and ep:find("/api/hydra/chests", 1, true) and type(body) == "table" then
local jid = tostring(body.jobId or "")
local acc = tostring(body.account or body.user or lpName)
local chRem = tonumber(body.chestsRemaining or body.chestsCount) or 0
if body.lootedByAccount == true or chRem == 0 then
return self:_RawRequest("POST", "/api/release", { jobId = jid, account = acc, reason = (chRem == 0 and "chest_empty" or "chest_looted") }, customHeaders, timeoutSec)
else
return self:_RawRequest("POST", "/api/report", {
jobId = jid,
placeId = tonumber(body.placeId) or 6381829480,
isHydra = true,
bossAlive = false,
hasChest = true,
chestCount = math.max(1, chRem),
reporter = acc
}, customHeaders, timeoutSec)
end
elseif mUp == "GET" and ep:find("/api/boss/queue", 1, true) then
local ok, res, code, etag = self:_RawRequest("GET", "/api/servers", customHeaders, timeoutSec)
if ok and type(res) == "table" and type(res.servers) == "table" then
local outList = {}
local nowEp = os.time()
for _, srv in ipairs(res.servers) do
if type(srv) == "table" and srv.jobId then
local isHy = (srv.bossType == "HYDRA")
table.insert(outList, {
jobId = srv.jobId,
placeId = srv.placeId or 6381829480,
bossType = isHy and "Hydra" or "Sea King",
isConfirmedHydra = isHy,
state = srv.bossAlive and "alive" or (srv.hasChest and "chest_available" or "spawning"),
secondsLeft = srv.remainingSec,
chestsRemaining = srv.hasChest and 1 or 0,
hasChest = srv.hasChest,
playerCount = srv.players or 0,
maxPlayers = srv.maxPlayers or 12,
lastUpdated = nowEp - (tonumber(srv.updatedAgoSec) or 0)
})
end
end
return true, { bosses = outList, activeBots = {} }, code, etag
end
return ok, res, code, etag
elseif mUp == "GET" and ep:find("/api/hydra/chests", 1, true) then
local ok, res, code, etag = self:_RawRequest("GET", "/api/servers", customHeaders, timeoutSec)
if ok and type(res) == "table" and type(res.servers) == "table" then
local outF = {}
local nowEp = os.time()
for _, srv in ipairs(res.servers) do
if type(srv) == "table" and srv.bossType == "HYDRA" and srv.hasChest then
local chSec = tonumber(srv.chestRemainingSec) or 0
table.insert(outF, {
jobId = srv.jobId,
placeId = srv.placeId or 6381829480,
chestsRemaining = 1,
sinkSeconds = chSec,
sinkAtMs = (nowEp + chSec) * 1000
})
end
end
return true, { floating = outF, serverTimeMs = nowEp * 1000 }, code, etag
end
return ok, res, code, etag
elseif mUp == "GET" and ep:find("/api/boss/target", 1, true) then
local lead = ep:match("leadTime=([^&]+)") or "120"
local acc = ep:match("account=([^&]+)") or lpName
local curJ = ep:match("currentJobId=([^&]+)") or ""
local assignEp = "/api/assign?account=" .. tostring(acc) .. "&leadSec=" .. tostring(lead) .. "&currentJobId=" .. tostring(curJ)
local ok, res, code, etag = self:_RawRequest("GET", assignEp, customHeaders, timeoutSec)
if ok and type(res) == "table" and res.assigned then
return true, {
success = true,
target = {
jobId = res.jobId,
placeId = res.placeId or 6381829480,
bossType = res.isHydra and "Hydra" or "Sea King",
secondsLeft = res.remainingSec or 0,
playerCount = res.players or 0,
maxPlayers = res.maxPlayers or 12
}
}, code, etag
end
return ok, { success = false, reason = (type(res) == "table" and res.reason) or "no_target" }, code, etag
elseif mUp == "GET" and ep:find("/api/servers/pool", 1, true) then
local ok, res, code, etag = self:_RawRequest("GET", "/api/servers", customHeaders, timeoutSec)
if ok and type(res) == "table" then
return true, { success = true, servers = res.servers or {} }, code, etag
end
return ok, res, code, etag
end
return self:_RawRequest(method, endpoint, body, customHeaders, timeoutSec)
end

function ApiClient:_RawRequest(method, endpoint, body, customHeaders, timeoutSec)
if self:_CheckAntiTamper(false) then
return false, { error = "blocked" }, 403
end
if type(customHeaders) == "number" then
timeoutSec = customHeaders
customHeaders = nil
end
if not httprequest then
warn("[ApiClient] Executor không hỗ trợ HTTP Request!")
return false, { error = "Unsupported executor" }, 0
end
local url = endpoint:match("^https?://") and endpoint or (self.BaseUrl .. (endpoint:sub(1, 1) == "/" and endpoint or ("/" .. endpoint)))
local headers = {
["Content-Type"] = "application/json",
["Accept-Encoding"] = "gzip",
["User-Agent"] = "KingLegacyHub/2.0 (Roblox; Luau; EchoClient)"
}
local isBaseUrlReq = false
if self.BaseUrl and self.BaseUrl ~= "" then
local bTrim = self.BaseUrl:gsub("/+$", "")
local nc = url:sub(#bTrim + 1, #bTrim + 1)
if #bTrim > 0 and url:sub(1, #bTrim) == bTrim and (nc == "" or nc == "/" or nc == "?" or nc == "#") then
isBaseUrlReq = true
headers[self:_GetBotAuthHeaderName()] = self:_GetBotAuth()
if self.ApiKey and self.ApiKey ~= "" then
headers["Authorization"] = "Bearer " .. self.ApiKey
headers["x-api-key"] = self.ApiKey
headers["X-Api-Token"] = self.ApiKey
end
end
end
if customHeaders and type(customHeaders) == "table" then
for k, v in pairs(customHeaders) do
headers[k] = v
end
end
local methodUpper = tostring(method or "GET"):upper()
local isPostMethod = (methodUpper == "POST")
local reqTimeout = (type(timeoutSec) == "number" and timeoutSec > 0) and timeoutSec or 8.0
local httpSvc = HttpService or game:GetService("HttpService")
local reqData = {
Url = url,
Method = methodUpper,
Headers = headers
}
if body ~= nil then
if type(body) == "table" then
local ok, encoded = pcall(function() return httpSvc:JSONEncode(body) end)
reqData.Body = ok and encoded or "{}"
else
reqData.Body = tostring(body)
end
end
local nowReqT = tick()
local isBossReportPost = isPostMethod and (tostring(endpoint or ""):find("/api/boss/report", 1, true) ~= nil)
if (self._RateLimitBreakerUntil or 0) > nowReqT then
return false, { error = "rate_limit_backoff" }, 429
end
if isPostMethod then
if isBossReportPost and (self._PostBreakerUntil or 0) > nowReqT then
return false, { error = "post_circuit_breaker_backoff" }, 503
end
else
if (self._GetBreakerUntil or 0) > nowReqT then
return false, { error = "get_circuit_breaker_backoff" }, 503
end
end
local reqStartMs = os.clock() * 1000
local done = false
local timedOut = false
local success, response = false, nil
task.spawn(function()
local okR, resR = pcall(httprequest, reqData)
success, response = okR, resR
done = true
end)
local tWait0 = os.clock()
while not done and (os.clock() - tWait0) < reqTimeout do
task.wait(0.03)
end
if not done then
timedOut = true
end
local function tripNon429Failure(is5xx)
local uidCb = (game.Players.LocalPlayer and tonumber(game.Players.LocalPlayer.UserId)) or 0
if isPostMethod then
if isBossReportPost then
self._ConsecPostFailures = (self._ConsecPostFailures or 0) + 1
if self._ConsecPostFailures >= 2 then
self._PostBreakerUntil = tick() + 3.5 + ((uidCb % 5) * 0.5)
self._ConsecPostFailures = 0
end
end
else
if is5xx then
self._GetBreakerUntil = tick() + 10 + ((uidCb % 5) * 1.2)
self._ConsecGetFailures = 0
else
self._ConsecGetFailures = (self._ConsecGetFailures or 0) + 1
if self._ConsecGetFailures >= 2 then
self._GetBreakerUntil = tick() + 10 + ((uidCb % 5) * 1.2)
self._ConsecGetFailures = 0
end
end
end
end
if timedOut or not done then
tripNon429Failure(false)
return false, { error = "http_timeout" }, 0
end
if not success or not response then
tripNon429Failure(false)
return false, { error = tostring(response) }, 0
end
local statusCode = tonumber(response.StatusCode) or (response.Success and 200 or 500)
local respEtag = nil
if type(response.Headers) == "table" then
for hkE, hvE in pairs(response.Headers) do
if type(hkE) == "string" and hkE:lower() == "etag" and type(hvE) == "string" and hvE ~= "" then
respEtag = hvE
break
end
end
end
self._LastResponseEtag = respEtag
if statusCode == 304 then
if isBaseUrlReq and type(response.Headers) == "table" then
pcall(self._CalibrateClockFromHeaders, self, response.Headers, reqStartMs, nil)
end
if not isPostMethod then
self._ConsecGetFailures = 0
end
return true, { _notModified = true }, 304, respEtag
end
local responseData = response.Body
if type(response.Body) == "string" and #response.Body > 0 then
pcall(function()
responseData = httpSvc:JSONDecode(response.Body)
end)
end
if isBaseUrlReq and statusCode >= 200 and statusCode < 500 then
pcall(self._CalibrateClockFromHeaders, self, response.Headers, reqStartMs, responseData)
end
if statusCode == 429 then
local uidCb = (game.Players.LocalPlayer and tonumber(game.Players.LocalPlayer.UserId)) or 0
local rlDur = 10 + ((uidCb % 5) * 1.2)
self._RateLimitBreakerUntil = tick() + rlDur
if type(self._NoteRateLimit429) == "function" then
self:_NoteRateLimit429(rlDur)
end
elseif statusCode >= 500 then
tripNon429Failure(true)
elseif statusCode == 0 then
tripNon429Failure(false)
elseif statusCode >= 200 and statusCode < 429 then
if isPostMethod then
if isBossReportPost then
self._ConsecPostFailures = 0
end
else
self._ConsecGetFailures = 0
end
end
local isOk = (response.Success == true) or (statusCode >= 200 and statusCode < 300)
return isOk, responseData, statusCode, respEtag
end
function ApiClient:Get(endpoint, headers, timeoutSec)
if type(headers) == "number" then
timeoutSec = headers
headers = nil
end
return self:Request("GET", endpoint, nil, headers, timeoutSec)
end
function ApiClient:Post(endpoint, body, headers, timeoutSec)
if type(headers) == "number" then
timeoutSec = headers
headers = nil
end
return self:Request("POST", endpoint, body, headers, timeoutSec)
end
function ApiClient:FetchVisitedServers(forceSync)
if type(self.SyncDiskVisited) == "function" then self:SyncDiskVisited(5) end
return true, #self.ServerList, 0
end
function ApiClient:FetchVisitedServersAsync()
if type(self.SyncDiskVisited) == "function" then
self:SyncDiskVisited(5)
end
return
end
function ApiClient:SaveVisitedServer(jobId, immediate)
jobId = self:NormalizeJobId(jobId)
if not self:IsValidJobId(jobId) then return end
local nowTs = ApiClient:GetNowEpoch()
self.VisitedTimestamps = self.VisitedTimestamps or {}
self.VisitedTimestamps[jobId] = nowTs
self._DirtyVisitedTs = true
self._DirtyRing = true
self._DirtyTxt = true
self.RecentHopRing = self.RecentHopRing or {}
self.RecentHopSet = self.RecentHopSet or {}
table.insert(self.RecentHopRing, { id = jobId, ts = nowTs })
local maxR = self.MaxRecentRing or 150
if #self.RecentHopRing > maxR then
local startR = #self.RecentHopRing - maxR + 1
for idxEv = 1, startR - 1 do
local evicted = self.RecentHopRing[idxEv]
if evicted and evicted.id and self.RecentHopSet[evicted.id] == evicted.ts then
self.RecentHopSet[evicted.id] = nil
end
end
local slicedRing = {}
for idxKeep = startR, #self.RecentHopRing do
slicedRing[#slicedRing + 1] = self.RecentHopRing[idxKeep]
end
self.RecentHopRing = slicedRing
end
self.RecentHopSet[jobId] = nowTs
if not self.VisitedServers[jobId] then
self.VisitedServers[jobId] = true
table.insert(self.ServerList, jobId)
local maxKeep = self.MaxLocalServerList or 1000
if #self.ServerList > maxKeep then
local startS = #self.ServerList - maxKeep + 1
for idxEv = 1, startS - 1 do
local old = self.ServerList[idxEv]
if old then
self.VisitedServers[old] = nil
end
end
local slicedSrv = {}
for idxKeep = startS, #self.ServerList do
slicedSrv[#slicedSrv + 1] = self.ServerList[idxKeep]
end
self.ServerList = slicedSrv
end
end
local now = tick()
if immediate == true then
self._LastVisitedDiskSaveTick = now
self:FlushVisitedFiles(true)
elseif not self._FlushVisitedScheduled then
self._FlushVisitedScheduled = true
local elapsed = now - (self._LastVisitedDiskSaveTick or 0)
local delaySec = math.max(0.25, 3 - elapsed)
task.spawn(function()
task.wait(delaySec)
if getgenv()._TestHubBootGen ~= _myBootGen then
self._FlushVisitedScheduled = false
return
end
self._LastVisitedDiskSaveTick = tick()
self._FlushVisitedScheduled = false
self:FlushVisitedFiles(false)
end)
end
end
function ApiClient:ReportServerVisitedAsync(jobId, placeId)
local jid = self:NormalizeJobId(jobId or game.JobId)
if #jid < 32 then return end
local nowEp = self:GetNowEpoch()
if not (self.VisitedTimestamps and self.VisitedTimestamps[jid] and (nowEp - self.VisitedTimestamps[jid]) < 10) then
self:SaveVisitedServer(jid, false)
end
if not (self.BaseUrl and self.BaseUrl ~= "") then return end
if jid ~= self:NormalizeJobId(game.JobId) then return end
local nowT = tick()
if type(self._LastReportSpawnByKey) == "table" then
local rawCurJ = tostring(game.JobId or "")
for _, kCand in ipairs({ rawCurJ .. "|Hydra", rawCurJ .. "|Sea King", jid .. "|Hydra", jid .. "|Sea King" }) do
local recS = self._LastReportSpawnByKey[kCand]
if type(recS) == "table" and (nowT - (tonumber(recS.t) or 0)) <= 8 then
return
end
end
end
self._LastCapUpdateByJob = self._LastCapUpdateByJob or {}
if (nowT - (tonumber(self._LastCapUpdateByJob[jid]) or 0)) <= 8 then return end
self._LastCapUpdateByJob[jid] = nowT
local pid = tonumber(placeId) or game.PlaceId
local myVisGen = _myBootGen
task.spawn(function()
if getgenv()._TestHubBootGen ~= myVisGen then return end
pcall(function()
local pCntV = 0
pcall(function() pCntV = #game:GetService("Players"):GetPlayers() end)
local lpV = game.Players.LocalPlayer
local lpNameV = (lpV and lpV.Name) or "Unknown"
local seaV = sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4))
local srvCodeV = jid:gsub("%-", ""):sub(1, 6)
local liveStatusV = (type(getgenv()._IsSeaMonsterClearedInServer) == "function" and getgenv()._IsSeaMonsterClearedInServer() == true) and "cleared" or "online"
self:Post("/api/boss/report", {
action = "capacity_update",
jobId = tostring(game.JobId or jid),
placeId = pid,
sea = seaV,
serverCode = srvCodeV,
liveStatus = liveStatusV,
playerCount = pCntV,
maxPlayers = 12,
user = lpNameV,
account = lpNameV,
build = TESTHUB_BUILD_VERSION
}, 3.5)
end)
end)
end
function ApiClient:RemoveOldestServer()
if #self.ServerList > 0 then
local removedId = table.remove(self.ServerList, 1)
if removedId then
removedId = self:NormalizeJobId(removedId)
self.VisitedServers[removedId] = nil
if self.VisitedTimestamps then
self.VisitedTimestamps[removedId] = nil
end
self._SkipMergeTsOnce = true
self._SkipMergeTxtOnce = true
self._DirtyVisitedTs = true
self._DirtyTxt = true
self:FlushVisitedFiles(true)
end
end
end
function ApiClient:ClearVisitedServers()
table.clear(self.VisitedServers)
table.clear(self.ServerList)
if self.VisitedTimestamps then
table.clear(self.VisitedTimestamps)
end
self._SkipMergeTsOnce = true
self._SkipMergeTxtOnce = true
self._DirtyVisitedTs = true
self._DirtyTxt = true
self:FlushVisitedFiles(true)
end
local servers = {}
local currentJobId = game.JobId
local uptime, serverName, jobId = nil, "Server", currentJobId
local scanPlayerInventorySnapshot
local checkAndReportInventoryChanges
local function getCurrentServerCode()
local s = serverName or ""
local code = s:match("#(%d%d%d%d)") or s:match("(%d%d%d%d)")
if code then return code end
if type(servers) == "table" then
for _, srv in pairs(servers) do
if type(srv) == "table" and srv.JobId == game.JobId then
local sn = srv.ServerName or srv.Name
if sn then
local c = tostring(sn):match("#(%d%d%d%d)") or tostring(sn):match("(%d%d%d%d)")
if c then return c end
end
end
end
end
local jId = game.JobId or ""
local h = 0
for i = 1, #jId do
h = (((h * 31) + string.byte(jId, i)) % 2147483647)
end
return string.format("%04d", math.abs(h) % 10000)
end
local BOSS_TIMERS_LOCAL_FILE = "TestHubSaveKingLegacy/BossTimers.json"
getgenv()._NormalizeSeaBossName = function(rawName)
local l = tostring(rawName or ""):lower():gsub("^%s*(.-)%s*$", "%1")
if l == "" or l == "unknown" then return nil end
if l:find("skull", 1, true) or l:find("minion", 1, true)
or l:find("mother", 1, true) or l:find("big mom", 1, true) or l:find("bigmom", 1, true)
or l:find("pteranodon", 1, true) or l:find("crew", 1, true) or l:find("pirate", 1, true)
or l:find("captain", 1, true) or l:find("soldier", 1, true) or l:find("guard", 1, true)
or l:find("skeleton", 1, true) or l:find("shark", 1, true) or l:find("serpent", 1, true)
or l:find("thirdseadragon", 1, true) or l:find("depthking", 1, true) or l:find("depth king", 1, true)
or l:find("leviathan", 1, true) or l:find("kraken", 1, true) or l:find("galleon", 1, true)
or l:find("pet", 1, true) or l:find("summon", 1, true) or l:find("clone", 1, true)
or l:find("dummy", 1, true) or l:find("vfx", 1, true) or l:find("effect", 1, true) then
return nil
end
if l == "gs" or l:find("ghost ship", 1, true) or l:find("ghostship", 1, true) then
return nil
end
if l:find("hydra", 1, true) or l:find("seadragon", 1, true) or l:find("sea dragon", 1, true) then
return "Hydra"
end
if l:find("seaking", 1, true) or l:find("sea king", 1, true) or l:find("seabeast", 1, true) or l:find("sea beast", 1, true) then
return "Sea King"
end
return nil
end
function ApiClient:GetLocalBossTimers(forceRefresh)
local nowT = tick()
if not forceRefresh and type(self._CachedBossTimers) == "table" and (nowT - (self._CachedBossTimersTick or 0)) < 4.0 then
return self._CachedBossTimers
end
local nowEpoch = self:GetNowEpoch()
local cleaned = {}
local hadLegacyGs = false
local rawCountBt, keptCountBt = 0, 0
if safeIsFile(BOSS_TIMERS_LOCAL_FILE) then
local raw = safeReadFile(BOSS_TIMERS_LOCAL_FILE)
if raw and #raw > 2 then
local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
if ok and type(decoded) == "table" then
self._BossTimersReadFailCount = 0
for key, rec in pairs(decoded) do
rawCountBt = rawCountBt + 1
local keyL = tostring(key or ""):lower()
local btRawL = (type(rec) == "table" and tostring(rec.bossType or ""):lower()) or ""
if keyL:find("ghost", 1, true) or btRawL:find("ghost", 1, true) or btRawL == "gs" then
hadLegacyGs = true
elseif type(rec) == "table" and type(rec.jobId) == "string" and self:IsValidJobId(rec.jobId) then
local normRecJid = self:NormalizeJobId(rec.jobId)
local normRecBt = getgenv()._NormalizeSeaBossName(rec.bossType)
if normRecBt then
local spawnAt = self:ParseEpochSeconds(rec.spawnAtEpoch)
local savedAt = self:ParseEpochSeconds(rec.savedAt)
local recStateL = tostring(rec.state or ""):lower()
local isChestRec = (recStateL == "chest_available")
local maxAgeAllowed = isChestRec and 150 or ((recStateL == "imminent" or recStateL == "spawned") and 600 or 4500)
local clockSane = (savedAt == 0) or ((nowEpoch - savedAt) >= -60 and (nowEpoch - savedAt) <= 86400)
local ageOk
if isChestRec then
ageOk = (savedAt > 0 and (nowEpoch - savedAt) <= 150)
else
ageOk = (savedAt == 0 or (nowEpoch - savedAt) <= maxAgeAllowed)
end
if clockSane and (spawnAt == 0 or ((nowEpoch - spawnAt) <= 300 and (spawnAt - nowEpoch) <= 14460)) and ageOk then
rec.jobId = normRecJid
rec.bossType = normRecBt
rec.spawnAtEpoch = spawnAt
if tonumber(rec.spawnAtMs) ~= nil and tonumber(rec.spawnAtMs) > 0 then
rec.spawnAtMs = tonumber(rec.spawnAtMs)
elseif spawnAt > 0 then
rec.spawnAtMs = spawnAt * 1000
end
rec.savedAt = savedAt
if normRecBt == "Hydra" then rec.isConfirmedHydra = true end
local normKey = normRecJid .. "_" .. normRecBt
local existing = cleaned[normKey]
if not existing then
cleaned[normKey] = rec
keptCountBt = keptCountBt + 1
else
local exSaved = tonumber(existing.savedAt) or 0
local exSpawn = tonumber(existing.spawnAtEpoch) or 0
local sameCyc = (exSpawn > 0 and spawnAt > 0 and math.abs(exSpawn - spawnAt) < 300)
local mergedConf = (existing.isConfirmedHydra == true or rec.isConfirmedHydra == true)
if savedAt >= exSaved then
if sameCyc and mergedConf then rec.isConfirmedHydra = true end
cleaned[normKey] = rec
elseif sameCyc and mergedConf then
existing.isConfirmedHydra = true
end
end
end
end
end
end
else
self._BossTimersReadFailCount = (self._BossTimersReadFailCount or 0) + 1
if self._BossTimersReadFailCount < 3 and type(self._CachedBossTimers) == "table" then
return self._CachedBossTimers
elseif self._BossTimersReadFailCount >= 3 then
self._BossTimersReadFailCount = 0
end
end
end
end
self._CachedBossTimers = cleaned
self._CachedBossTimersTick = nowT
local prunedBt = math.max(0, (rawCountBt or 0) - (keptCountBt or 0))
local shouldPruneWrite = (hadLegacyGs and not self._PrunedLegacyGsTimers)
or (prunedBt >= 15 and (nowT - (self._LastBossTimersPruneWriteTick or 0)) >= 60)
if shouldPruneWrite then
if hadLegacyGs then self._PrunedLegacyGsTimers = true end
self._LastBossTimersPruneWriteTick = nowT
local toWrite = cleaned
task.spawn(function()
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(BOSS_TIMERS_LOCAL_FILE, HttpService:JSONEncode(toWrite))
end)
end)
end
return cleaned
end
function ApiClient:SaveBossTimerLocal(jobId, bossType, secondsRemaining, gateNumber, seaNum, isConfirmedHydra, playerCount, serverCode, chestsRemaining, forceOverwrite)
local jid = self:NormalizeJobId(jobId or game.JobId)
if not self:IsValidJobId(jid) then return false end
local bType = getgenv()._NormalizeSeaBossName(bossType)
if not bType then return false end
local isHydra = (bType == "Hydra")
local isSK = (bType == "Sea King")
local cRemSave = math.max(0, math.floor(tonumber(chestsRemaining) or 0))
local rawSecsNum = tonumber(secondsRemaining)
if cRemSave == 0 then
if rawSecsNum == nil or rawSecsNum ~= rawSecsNum or rawSecsNum < 0 or rawSecsNum > 14400 then
return false
end
end
local secs = (cRemSave > 0) and 0 or math.max(0, math.floor(rawSecsNum or 0))
if secs <= 0 and cRemSave == 0 and jid == self:NormalizeJobId(game.JobId) then
if isHydra or isSK then
local smP = (type(getgenv()._ProbeSeaMonsterState) == "function") and getgenv()._ProbeSeaMonsterState(true) or nil
if not (smP and smP.hasAlive == true) then
return false
end
if smP.aliveType == "Hydra" or smP.aliveType == "Sea King" then
bType = smP.aliveType
isHydra = (bType == "Hydra")
isSK = (bType == "Sea King")
isConfirmedHydra = (bType == "Hydra")
end
end
end
local nowMsLoc = self:GetNowEpochMs()
local nowEpoch = math.floor(nowMsLoc / 1000)
local readAgeLoc = 0
if cRemSave == 0 and secs > 0 and jid == self:NormalizeJobId(game.JobId)
and getgenv()._SmTickEdgeJob == jid
and secs == getgenv()._SmTickEdgeSec and tonumber(getgenv()._SmTickEdgeClockMs) ~= nil then
readAgeLoc = math.clamp((os.clock() * 1000) - tonumber(getgenv()._SmTickEdgeClockMs), 0, 950)
end
local explicitNonHydra = (isConfirmedHydra == false) and (bType == "Sea King")
local baseConfirmedHd = (isConfirmedHydra == true) or (bType == "Hydra")
local confirmedHd = baseConfirmedHd
local finalType = confirmedHd and "Hydra" or bType
local key = jid .. "_" .. finalType
local newPCount = tonumber(playerCount)
local okSave = pcall(function()
local spawnAtMs = (cRemSave > 0) and nowMsLoc or (nowMsLoc + secs * 1000 - readAgeLoc)
local spawnAt = math.floor(spawnAtMs / 1000 + 0.5)
local newState = (cRemSave > 0) and "chest_available" or ((secs <= 0) and "spawned" or ((secs <= 120) and "imminent" or "scheduled"))
local function isPCountShift(prevP, curP)
if prevP == nil or curP == nil then return false end
return (prevP < 9 and curP >= 9)
or (prevP < 10 and curP >= 10)
or (prevP >= 9 and curP <= 8)
or (math.abs(curP - prevP) >= 2)
end
if (forceOverwrite ~= true) and type(self._CachedBossTimers) == "table" then
local cMap = self._CachedBossTimers
local cPrevHd = cMap[jid .. "_Hydra"]
local cPrevSk = cMap[jid .. "_Sea King"]
local cPrev = cMap[key] or cPrevHd or cPrevSk
local cSameCyc = (cPrev ~= nil) and (math.abs((tonumber(cPrev.spawnAtEpoch) or 0) - spawnAt) < 300)
local cSameCycHd = (cPrevHd ~= nil) and (math.abs((tonumber(cPrevHd.spawnAtEpoch) or 0) - spawnAt) < 300)
local cAllowInherit = (not explicitNonHydra) and (secs <= 2700)
local cConfHd = baseConfirmedHd or (cAllowInherit and ((cSameCyc and cPrev.isConfirmedHydra == true) or cSameCycHd))
local cFinalType = cConfHd and "Hydra" or bType
local cNeedPrune = (cConfHd and cPrevSk ~= nil) or ((not cConfHd) and cPrevHd ~= nil)
local cPShift = isPCountShift(cPrev and tonumber(cPrev.playerCount), newPCount)
local cPrevMs = cPrev and (tonumber(cPrev.spawnAtMs) or ((tonumber(cPrev.spawnAtEpoch) or 0) * 1000)) or 0
if cPrev and cPrev.bossType == cFinalType and cPrev.state == newState
and (tonumber(cPrev.chestsRemaining) or 0) == cRemSave
and (cPrev.isConfirmedHydra == true) == cConfHd
and (not cNeedPrune)
and (not cPShift)
and math.abs(cPrevMs - spawnAtMs) < 900
and (nowEpoch - (tonumber(cPrev.savedAt) or 0)) < 300 then
return
end
end
local map = self:GetLocalBossTimers(true)
if (self._BossTimersReadFailCount or 0) > 0 then
return
end
finalType = bType
key = jid .. "_" .. bType
local prevHd = map[jid .. "_Hydra"]
local prevSk = map[jid .. "_Sea King"]
local prev = map[key] or prevHd or prevSk
local sameCyclePrev = (prev ~= nil) and (math.abs((tonumber(prev.spawnAtEpoch) or 0) - spawnAt) < 300)
local sameCyclePrevHd = (prevHd ~= nil) and (math.abs((tonumber(prevHd.spawnAtEpoch) or 0) - spawnAt) < 300)
local allowInherit = (not explicitNonHydra) and (secs <= 2700)
confirmedHd = baseConfirmedHd or (allowInherit and ((sameCyclePrev and prev.isConfirmedHydra == true) or sameCyclePrevHd))
if confirmedHd then
finalType = "Hydra"
key = jid .. "_Hydra"
map[jid .. "_Sea King"] = nil
else
finalType = "Sea King"
key = jid .. "_Sea King"
map[jid .. "_Hydra"] = nil
end
local needOppositePrune = (confirmedHd and prevSk ~= nil) or ((not confirmedHd) and prevHd ~= nil)
local pShiftDisk = isPCountShift(prev and tonumber(prev.playerCount), newPCount)
local prevDiskMs = prev and (tonumber(prev.spawnAtMs) or ((tonumber(prev.spawnAtEpoch) or 0) * 1000)) or 0
if (forceOverwrite ~= true) and prev and prev.bossType == finalType and prev.state == newState
and (tonumber(prev.chestsRemaining) or 0) == cRemSave
and (prev.isConfirmedHydra == true) == confirmedHd
and (not needOppositePrune)
and (not pShiftDisk)
and math.abs(prevDiskMs - spawnAtMs) < 1800
and (nowEpoch - (tonumber(prev.savedAt) or 0)) < 300 then
return
end
map[key] = {
jobId = jid,
serverCode = tostring(serverCode or (prev and prev.serverCode) or getCurrentServerCode()),
placeId = tonumber(game.PlaceId) or 6381829480,
sea = tonumber(seaNum) or (sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4))),
bossType = finalType,
secondsRemaining = secs,
spawnAtEpoch = spawnAt,
spawnAtMs = spawnAtMs,
gateNumber = (gateNumber and gateNumber ~= "N/A" and gateNumber ~= "Không xác định") and gateNumber or (prev and prev.gateNumber) or "N/A",
playerCount = tonumber(playerCount) or (prev and prev.playerCount) or 2,
isConfirmedHydra = confirmedHd,
state = newState,
chestsRemaining = (cRemSave > 0) and cRemSave or nil,
savedAt = nowEpoch,
lastUpdated = nowEpoch * 1000
}
local hdSkLocal = {}
for k, v in pairs(map) do
table.insert(hdSkLocal, { k = k, v = v })
end
if #hdSkLocal > 250 then
table.sort(hdSkLocal, function(a, b)
local sa = (type(a.v) == "table" and tonumber(a.v.savedAt)) or 0
local sb = (type(b.v) == "table" and tonumber(b.v.savedAt)) or 0
return sa > sb
end)
local trimmed = {}
for i = 1, 250 do
trimmed[hdSkLocal[i].k] = hdSkLocal[i].v
end
map = trimmed
end
self._CachedBossTimers = map
self._CachedBossTimersTick = tick()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(BOSS_TIMERS_LOCAL_FILE, HttpService:JSONEncode(map))
end)
return okSave
end
function ApiClient:_DeleteLocalBossTimer(jId, bType)
local jidStr = self:NormalizeJobId(jId or game.JobId)
if #jidStr < 32 then return end
pcall(function()
local freshMap = self:GetLocalBossTimers(true)
if (self._BossTimersReadFailCount or 0) ~= 0 or type(freshMap) ~= "table" then
return
end
local normDel = getgenv()._NormalizeSeaBossName(bType)
local keysToDel = {}
if normDel == "Hydra" or normDel == "Sea King" then
keysToDel[#keysToDel + 1] = jidStr .. "_Hydra"
keysToDel[#keysToDel + 1] = jidStr .. "_Sea King"
end
if bType and tostring(bType) ~= "" and normDel ~= nil then
keysToDel[#keysToDel + 1] = jidStr .. "_" .. tostring(bType)
end
local changed = false
for i = 1, #keysToDel do
local dk = keysToDel[i]
if freshMap[dk] ~= nil then
freshMap[dk] = nil
changed = true
end
end
if changed then
self._CachedBossTimers = freshMap
self._CachedBossTimersTick = tick()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(BOSS_TIMERS_LOCAL_FILE, HttpService:JSONEncode(freshMap))
end
end)
end
function ApiClient:_DeleteLocalBossTimerAsync(jId, bType)
local jidStr = self:NormalizeJobId(jId or game.JobId)
if #jidStr < 32 then return end
local normDelA = getgenv()._NormalizeSeaBossName(bType)
if not normDelA then return end
if type(self._CachedBossTimers) == "table" then
self._CachedBossTimers[jidStr .. "_Hydra"] = nil
self._CachedBossTimers[jidStr .. "_Sea King"] = nil
self._CachedBossTimers[jidStr .. "_" .. normDelA] = nil
end
if type(self._CachedBossQueue) == "table" and type(self._CachedBossQueue.bosses) == "table" then
local bList = self._CachedBossQueue.bosses
for i = #bList, 1, -1 do
local it = bList[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jidStr then
table.remove(bList, i)
end
end
end
local rPool = getgenv()._RankedPriorityBossPool
if type(rPool) == "table" then
for i = #rPool, 1, -1 do
local it = rPool[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jidStr then
table.remove(rPool, i)
end
end
end
task.defer(function()
pcall(function() self:_DeleteLocalBossTimer(jidStr, bType) end)
end)
end
function ApiClient:_DeleteLocalBossTimersForJob(jId)
local jidStr = self:NormalizeJobId(jId or game.JobId)
if #jidStr < 32 then return end
if type(self._CachedBossTimers) == "table" then
self._CachedBossTimers[jidStr .. "_Hydra"] = nil
self._CachedBossTimers[jidStr .. "_Sea King"] = nil
end
if type(self._CachedBossQueue) == "table" and type(self._CachedBossQueue.bosses) == "table" then
local bList = self._CachedBossQueue.bosses
for i = #bList, 1, -1 do
local it = bList[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jidStr then
table.remove(bList, i)
end
end
end
local rPool = getgenv()._RankedPriorityBossPool
if type(rPool) == "table" then
for i = #rPool, 1, -1 do
local it = rPool[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jidStr then
table.remove(rPool, i)
end
end
end
task.defer(function()
pcall(function()
local freshMap = self:GetLocalBossTimers(true)
if (self._BossTimersReadFailCount or 0) ~= 0 or type(freshMap) ~= "table" then
return
end
local changed = false
for _, btDel in ipairs({"Hydra", "Sea King"}) do
local dk = jidStr .. "_" .. btDel
if freshMap[dk] ~= nil then
freshMap[dk] = nil
changed = true
end
end
if changed then
self._CachedBossTimers = freshMap
self._CachedBossTimersTick = tick()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(BOSS_TIMERS_LOCAL_FILE, HttpService:JSONEncode(freshMap))
end
end)
end)
end
function ApiClient:_PatchLocalQueueCache(jobId, mode, patchEntry)
local jid = self:NormalizeJobId(jobId)
if #jid < 32 then return end
local isRemove = (mode == "remove")
local isUpsert = (mode == "upsert" and type(patchEntry) == "table")
if not (isRemove or isUpsert) then return end
if isUpsert then
patchEntry.jobId = jid
end
if type(self._CachedBossQueue) == "table" then
local bList = self._CachedBossQueue.bosses
if type(bList) == "table" then
if isRemove then
for i = #bList, 1, -1 do
local it = bList[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jid then
table.remove(bList, i)
end
end
self._CachedBossQueue.rejectedJobs = self._CachedBossQueue.rejectedJobs or {}
self._CachedBossQueue.rejectedJobs[jid] = "dead"
else
local replaced = false
for i = 1, #bList do
local it = bList[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jid then
bList[i] = patchEntry
replaced = true
break
end
end
if not replaced then
table.insert(bList, 1, patchEntry)
end
if type(self._CachedBossQueue.rejectedJobs) == "table" then
self._CachedBossQueue.rejectedJobs[jid] = nil
end
end
end
end
if isRemove then
local rPool = getgenv()._RankedPriorityBossPool
if type(rPool) == "table" then
for i = #rPool, 1, -1 do
local it = rPool[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jid then
table.remove(rPool, i)
end
end
end
end
local myPatchGen = _myBootGen
task.defer(function()
if getgenv()._TestHubBootGen ~= myPatchGen then return end
pcall(function()
local cachePath = "TestHubSaveKingLegacy/boss_queue_cache.json"
if not safeIsFile(cachePath) then return end
local rawDisk = safeReadFile(cachePath)
if type(rawDisk) ~= "string" or #rawDisk <= 20 then return end
local okDec, parsed = pcall(HttpService.JSONDecode, HttpService, rawDisk)
if not (okDec and type(parsed) == "table" and type(parsed.data) == "table") then return end
local d = parsed.data
if type(d.bosses) ~= "table" then d.bosses = {} end
if type(d.rejectedJobs) ~= "table" then d.rejectedJobs = {} end
if isRemove then
for i = #d.bosses, 1, -1 do
local it = d.bosses[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jid then
table.remove(d.bosses, i)
end
end
d.rejectedJobs[jid] = "dead"
else
local replacedD = false
for i = 1, #d.bosses do
local it = d.bosses[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jid then
d.bosses[i] = patchEntry
replacedD = true
break
end
end
if not replacedD then
table.insert(d.bosses, 1, patchEntry)
end
d.rejectedJobs[jid] = nil
end
safeWriteFile(cachePath, HttpService:JSONEncode(parsed))
end)
end)
end
function ApiClient:_PostBossReportWithRetry(payload, allowRetry, shouldAbortRetryFn)
local okPost, resPost, codePost = self:Post("/api/boss/report", payload, 3.5)
local cNum = tonumber(codePost) or 0
local isBreakerSkip = type(resPost) == "table" and (resPost.error == "post_circuit_breaker_backoff" or resPost.error == "circuit_breaker_backoff")
if allowRetry and (not okPost) and (not isBreakerSkip) and (cNum == 0 or cNum >= 500) and cNum ~= 429 then
if type(shouldAbortRetryFn) == "function" and shouldAbortRetryFn() then
return okPost, resPost, codePost
end
local lp = game.Players.LocalPlayer
local uidR = (lp and tonumber(lp.UserId)) or 0
task.wait(0.40 + ((uidR % 3) * 0.05))
if getgenv()._TestHubBootGen == _myBootGen then
if type(shouldAbortRetryFn) == "function" and shouldAbortRetryFn() then
return okPost, resPost, codePost
end
okPost, resPost, codePost = self:Post("/api/boss/report", payload, 3.5)
end
end
return okPost, resPost, codePost
end
function ApiClient:_NoteRateLimit429(retrySec)
local dur = math.clamp(tonumber(retrySec) or 6.0, 3.0, 15.0)
self._GlobalRateLimitUntil = math.max(tonumber(self._GlobalRateLimitUntil) or 0, tick() + dur)
self._LiveRateLimitCount = (tonumber(self._LiveRateLimitCount) or 0) + 1
end
function ApiClient:_IsRateLimitedForHeartbeat()
return tick() < math.max(tonumber(self._GlobalRateLimitUntil) or 0, tonumber(self._RateLimitBreakerUntil) or 0)
end
function ApiClient:_BumpEvent0msStat(fieldName, eventLabel)
local st = getgenv()._Event0msPushStats
if type(st) ~= "table" then
st = {
bossSpawned = 0,
bossDied = 0,
hydraFloat0ms = 0,
hydraSunk0ms = 0,
chestLooted0ms = 0,
tierBorder0ms = 0,
lastEvent = "",
lastTick = 0
}
getgenv()._Event0msPushStats = st
end
if type(fieldName) == "string" and fieldName ~= "" then
st[fieldName] = (tonumber(st[fieldName]) or 0) + 1
end
st.lastEvent = tostring(eventLabel or fieldName or "")
st.lastTick = tick()
return st
end
function ApiClient:ReportBossSpawn(jobId, bossType, secondsRemaining, gateNumber, seaNum, isConfirmedHydra, playerCountOverride, forceEntry, extraOpts)
local targetJid = tostring(jobId or game.JobId or "")
local secNum = tonumber(secondsRemaining)
if secNum == nil or secNum ~= secNum or secNum < 0 or secNum > 14400 then
return false, { skipped = "invalid_seconds" }, 0
end
secNum = math.floor(secNum)
local normBossRep = getgenv()._NormalizeSeaBossName(bossType)
if not normBossRep then
return false, { skipped = "excluded_boss" }, 0
end
bossType = normBossRep
local isHydraRep = (normBossRep == "Hydra")
local isSkRep = (normBossRep == "Sea King")
local bossHpPctRep = nil
local bossHpRep = nil
local bossMaxHpRep = nil
if secNum <= 0 and self:NormalizeJobId(targetJid) == self:NormalizeJobId(game.JobId) then
if isHydraRep or isSkRep then
local smP = (type(getgenv()._ProbeSeaMonsterState) == "function") and getgenv()._ProbeSeaMonsterState(true) or nil
if not (smP and smP.hasAlive == true) then
return false, { skipped = "phantom_sm_unleashed" }, 0
end
bossHpPctRep = smP.aliveHpPct
bossHpRep = smP.aliveHp
bossMaxHpRep = smP.aliveMaxHp
if smP.aliveType == "Hydra" or smP.aliveType == "Sea King" then
bossType = smP.aliveType
isHydraRep = (bossType == "Hydra")
isSkRep = (bossType == "Sea King")
isConfirmedHydra = (bossType == "Hydra")
end
end
end
local pCount = 1
local maxPCount = 12
pcall(function()
local plrsRep = game:GetService("Players")
pCount = #plrsRep:GetPlayers()
maxPCount = tonumber(plrsRep.MaxPlayers) or 12
end)
if tonumber(playerCountOverride) ~= nil then
pCount = math.max(0, math.floor(tonumber(playerCountOverride)))
end
local bKey = targetJid .. "|" .. tostring(bossType or "")
local nowRep = tick()
local nowMsRep = self:GetNowEpochMs()
local nowEpochRep = math.floor(nowMsRep / 1000)
local readAgeMs = 0
local normTgtRep = self:NormalizeJobId(targetJid)
local normCurRep = self:NormalizeJobId(game.JobId)
local hasExactEdge = false
if secNum > 0 and normTgtRep == normCurRep
and getgenv()._SmTickEdgeJob == normCurRep
and secNum == getgenv()._SmTickEdgeSec and tonumber(getgenv()._SmTickEdgeClockMs) ~= nil then
readAgeMs = math.clamp((os.clock() * 1000) - tonumber(getgenv()._SmTickEdgeClockMs), 0, 950)
if getgenv()._SmTickEdgeVerified == true then
hasExactEdge = true
end
end
if readAgeMs == 0 and type(extraOpts) == "table" and tonumber(extraOpts.readAgeMsOverride) ~= nil then
readAgeMs = math.clamp(tonumber(extraOpts.readAgeMsOverride), 0, 950)
end
local spawnTimestampMs = (secNum > 0) and (nowMsRep + secNum * 1000 - readAgeMs) or nowMsRep
local spawnAtEpochRep = math.floor(spawnTimestampMs / 1000 + 0.5)
self._LastReportSpawnByKey = self._LastReportSpawnByKey or {}
local prevRep = self._LastReportSpawnByKey[bKey]
local isExactCalNow = (self._ApiClockCalibrated == true and self._ApiClockWasCoarse ~= true)
local curCalOffMs = tonumber(self._ClockOffsetMs) or 0
local firstExactEdgeUpgrade = (hasExactEdge == true) and (type(prevRep) ~= "table" or prevRep.exactClock ~= true)
local clockCalUpgrade = (type(prevRep) == "table") and isExactCalNow and (prevRep.calibrated ~= true or math.abs(curCalOffMs - (tonumber(prevRep.calOffsetMs) or 0)) >= 800)
local driftThresholdMs = (hasExactEdge and isExactCalNow) and 650 or 1000
local driftMs = 0
local isUrgentFlip = (forceEntry == true) or firstExactEdgeUpgrade or clockCalUpgrade
if type(prevRep) == "table" then
local elapsedRep = math.max(0, nowRep - prevRep.t)
local expectedSec = math.max(0, (tonumber(prevRep.sec) or 0) - elapsedRep)
local driftSec = math.abs(secNum - expectedSec)
driftMs = (tonumber(prevRep.spawnAtMs) ~= nil and secNum > 0 and (tonumber(prevRep.sec) or 0) > 0)
and math.abs(spawnTimestampMs - tonumber(prevRep.spawnAtMs))
or (driftSec * 1000)
local pCountCross = (prevRep.pCount ~= nil)
and (elapsedRep >= 1.2)
and (
(prevRep.pCount < 9 and pCount >= 9)
or (prevRep.pCount < 10 and pCount >= 10)
or (prevRep.pCount < 11 and pCount >= 11)
or (prevRep.pCount < 12 and pCount >= 12)
or (prevRep.pCount >= 9 and pCount <= 8)
or (math.abs(pCount - prevRep.pCount) >= 2)
)
local hpDropCross = (secNum <= 0 and bossHpPctRep ~= nil and (
prevRep.hpPct == nil
or math.abs(bossHpPctRep - prevRep.hpPct) >= 5
or (prevRep.hpPct > 35 and bossHpPctRep <= 35)
or (prevRep.hpPct > 25 and bossHpPctRep <= 25)
or (prevRep.hpPct > 20 and bossHpPctRep <= 20)
or (prevRep.hpPct > 10 and bossHpPctRep <= 10)
))
isUrgentFlip = (forceEntry == true)
or firstExactEdgeUpgrade
or clockCalUpgrade
or (prevRep.sec > 0 and secNum <= 0)
or (prevRep.sec <= 0 and secNum > 0)
or (isConfirmedHydra == true and not prevRep.confirmed)
or (prevRep.sec > 240 and secNum > 0 and secNum <= 240)
or (prevRep.sec > 210 and secNum > 0 and secNum <= 210)
or ((not isHydraRep) and prevRep.sec > 190 and secNum > 0 and secNum <= 190)
or (prevRep.sec > 150 and secNum > 0 and secNum <= 150)
or (prevRep.sec > 90 and secNum > 0 and secNum <= 90)
or (prevRep.sec > 60 and secNum > 0 and secNum <= 60)
or (prevRep.sec > 30 and secNum > 0 and secNum <= 30)
or (prevRep.sec > 15 and secNum > 0 and secNum <= 15)
or (driftMs >= driftThresholdMs)
or hpDropCross
or pCountCross
if prevRep.ok == true then
local dedupeSec = (secNum <= 0 and 0.50)
or (secNum <= 60 and 1.50)
or (secNum <= 240 and 3.00)
or 8.00
if (not isUrgentFlip) and elapsedRep < dedupeSec and driftMs < driftThresholdMs and prevRep.pCount == pCount and prevRep.confirmed == (isConfirmedHydra == true) and ((prevRep.sec > 0) == (secNum > 0)) then
self._LiveDedupedCount = (tonumber(self._LiveDedupedCount) or 0) + 1
return true, { deduped = true }, 200
end
else
local failWait = (prevRep.code == 429) and 10 or 2.5
if elapsedRep < failWait and not (prevRep.code ~= 429 and isUrgentFlip) then
return false, { deduped_fail = true }, prevRep.code or 0
end
end
end
if self:_IsRateLimitedForHeartbeat() and (not isUrgentFlip) and (forceEntry ~= true) and secNum > 0 then
return true, { rate_limit_deferred = true }, 200
end
local isTimeCorrectionFlag = (forceEntry == true) or firstExactEdgeUpgrade or clockCalUpgrade or (driftMs >= driftThresholdMs)
self._InFlightReportByKey = self._InFlightReportByKey or {}
local inFlight = self._InFlightReportByKey[bKey]
if (not isTimeCorrectionFlag) and type(inFlight) == "table" and (nowRep - inFlight.t) < 1.2 and inFlight.pCount == pCount then
local inFlightDriftMs = (tonumber(inFlight.spawnAtMs) ~= nil and secNum > 0 and (tonumber(inFlight.sec) or 0) > 0)
and math.abs(spawnTimestampMs - tonumber(inFlight.spawnAtMs))
or (math.abs(secNum - (tonumber(inFlight.sec) or 0)) * 1000)
if inFlightDriftMs < 1000 then
return true, { coalesced = true }, 200
end
end
local curRepEntry = { t = nowRep, sec = secNum, spawnAtMs = spawnTimestampMs, hpPct = bossHpPctRep, confirmed = (isConfirmedHydra == true), exactClock = hasExactEdge, calibrated = isExactCalNow, calOffsetMs = curCalOffMs, pCount = pCount, ok = false, code = 0 }
self._LastReportSpawnByKey[bKey] = curRepEntry
self._InFlightReportByKey[bKey] = { t = nowRep, sec = secNum, spawnAtMs = spawnTimestampMs, pCount = pCount }
local currentSea = seaNum or (sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4)))
local sCode = getCurrentServerCode()
local jidSave = jobId or game.JobId
task.defer(function()
pcall(function()
self:SaveBossTimerLocal(jidSave, bossType, secNum, gateNumber, currentSea, isConfirmedHydra, pCount, sCode, 0, isTimeCorrectionFlag)
end)
end)
local maxPatchSec = isHydraRep and 240 or 190
local rmPatchSec = isHydraRep and 260 or 210
if secNum <= maxPatchSec and pCount >= 1 and pCount <= 9 then
local stPatch = (secNum <= 0) and "spawned" or ((secNum <= (isHydraRep and 210 or 150)) and "imminent" or "scheduled")
self:_PatchLocalQueueCache(jidSave, "upsert", {
jobId = jidSave,
bossType = bossType,
secondsLeft = secNum,
spawnAtEpoch = (secNum > 0) and spawnAtEpochRep or nil,
spawnAtMs = (secNum > 0) and spawnTimestampMs or nil,
playerCount = pCount,
maxPlayers = maxPCount,
lastUpdated = nowEpochRep,
state = stPatch,
dispatchedCount = 0,
isConfirmedHydra = (isConfirmedHydra == true) or nil
})
elseif secNum > rmPatchSec then
self:_PatchLocalQueueCache(jidSave, "remove")
end
if not (self.BaseUrl and self.BaseUrl ~= "") then
if self._InFlightReportByKey[bKey] and self._InFlightReportByKey[bKey].t == nowRep then
self._InFlightReportByKey[bKey] = nil
end
self._LastReportSpawnByKey[bKey] = { t = tick(), sec = secNum, spawnAtMs = spawnTimestampMs, confirmed = (isConfirmedHydra == true), exactClock = hasExactEdge, pCount = pCount, ok = true, code = 200 }
return true, { offline = true }, 200
end
local invSnap = nil
local islTypeRep, islSinkSecRep, islSinkAtRep = nil, nil, nil
if self:NormalizeJobId(targetJid) == self:NormalizeJobId(game.JobId) and type(getgenv()._GetIslandInfo) == "function" then
local okIR, iTypeR, _, iTxtR = pcall(getgenv()._GetIslandInfo)
if okIR and (iTypeR == "Hydra" or iTypeR == "Sea King") then
islTypeRep = iTypeR
local pSR = (type(iTxtR) == "string" and iTxtR ~= "Không xác định" and type(getgenv()._ParseValidCountdownSeconds) == "function") and getgenv()._ParseValidCountdownSeconds(iTxtR) or nil
if pSR ~= nil and pSR > 0 and pSR <= 600 then
islSinkSecRep = math.floor(pSR)
local islReadAge = 0
local edgeIR = getgenv()._IslandSinkTickEdge
if type(edgeIR) == "table" and edgeIR.jobId == self:NormalizeJobId(game.JobId) and edgeIR.sec == islSinkSecRep and tonumber(edgeIR.edgeClockMs) ~= nil then
islReadAge = math.clamp((os.clock() * 1000) - tonumber(edgeIR.edgeClockMs), 0, 950)
end
islSinkAtRep = nowMsRep + islSinkSecRep * 1000 - islReadAge
end
end
end
local lpRep = game.Players.LocalPlayer
local lpNameRep = (lpRep and lpRep.Name) or "Unknown"
local payload = {
jobId = jidSave,
serverCode = sCode,
placeId = game.PlaceId,
sea = currentSea,
bossType = bossType or "Unknown",
secondsRemaining = secNum,
secondsLeft = secNum,
spawnAtEpoch = spawnAtEpochRep,
spawnTimestamp = spawnTimestampMs,
clientTimestampMs = nowMsRep,
readAgeMs = readAgeMs,
exactClock = hasExactEdge,
isEstimate = (type(extraOpts) == "table" and extraOpts.isEstimate == true) or false,
timerConfidence = (type(extraOpts) == "table" and type(extraOpts.timerConfidence) == "string" and extraOpts.timerConfidence)
or ((secNum > 0) and (hasExactEdge and "exact_edge" or "live_read") or "live_read"),
clockCalibrated = (self._ApiClockCalibrated == true),
clockOffsetMs = math.floor(tonumber(self._ClockOffsetMs) or 0),
isTimeCorrection = isTimeCorrectionFlag,
forceCorrect = isTimeCorrectionFlag,
reportedAt = nowEpochRep,
gateNumber = gateNumber or "N/A",
playerCount = pCount,
maxPlayers = maxPCount,
isConfirmedHydra = (isConfirmedHydra == true),
isConfirmedSeaKing = (bossType == "Sea King" and isHydraRep ~= true and isConfirmedHydra ~= true),
bossHpPct = bossHpPctRep,
bossHp = bossHpRep,
bossMaxHp = bossMaxHpRep,
islandType = islTypeRep,
islandSinkSec = islSinkSecRep,
islandSinkAt = islSinkAtRep,
liveStatus = (secNum <= 0) and "alive" or ((secNum <= (isHydraRep and 240 or 150)) and "imminent" or "scheduled"),
timeSource = self:GetTimeSource(),
build = TESTHUB_BUILD_VERSION,
user = lpNameRep,
account = lpNameRep,
inventory = invSnap
}
self._DeadBossSeqByKey = self._DeadBossSeqByKey or {}
self._InFlightSpawnZeroByKey = self._InFlightSpawnZeroByKey or {}
local grpKey = targetJid .. "_sm"
local startSeq = self._DeadBossSeqByKey[grpKey] or 0
local trackedZero = (secNum <= 0) and (isHydraRep or isSkRep)
local shouldAbortFn = nil
if trackedZero then
self._InFlightSpawnZeroByKey[grpKey] = (self._InFlightSpawnZeroByKey[grpKey] or 0) + 1
shouldAbortFn = function()
if (self._DeadBossSeqByKey[grpKey] or 0) ~= startSeq then
return true
end
if self:NormalizeJobId(targetJid) == self:NormalizeJobId(game.JobId) then
if isHydraRep or isSkRep then
return not (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(true).hasAlive == true)
end
end
return false
end
end
local allowRetryRep = trackedZero or (forceEntry == true) or isTimeCorrectionFlag or (secNum > 0 and secNum <= 300) or (isConfirmedHydra == true) or (prevRep == nil or prevRep.ok ~= true)
local okCallR, okPost, resPost, codePost = pcall(function()
return self:_PostBossReportWithRetry(payload, allowRetryRep, shouldAbortFn)
end)
if trackedZero then
self._InFlightSpawnZeroByKey[grpKey] = math.max(0, (self._InFlightSpawnZeroByKey[grpKey] or 1) - 1)
end
if self._InFlightReportByKey[bKey] and self._InFlightReportByKey[bKey].t == nowRep then
self._InFlightReportByKey[bKey] = nil
end
if not okCallR then
okPost, resPost, codePost = false, { error = tostring(okPost) }, 0
end
if tonumber(codePost) == 429 then
self:_NoteRateLimit429(6.0)
end
if self._LastReportSpawnByKey[bKey] == curRepEntry then
self._LastReportSpawnByKey[bKey] = { t = (okPost == true) and nowRep or tick(), sec = secNum, spawnAtMs = spawnTimestampMs, hpPct = bossHpPctRep, confirmed = (isConfirmedHydra == true), exactClock = hasExactEdge, calibrated = isExactCalNow, calOffsetMs = curCalOffMs, pCount = pCount, ok = (okPost == true), code = tonumber(codePost) or 0 }
end
do
local st5 = getgenv()._Boss5sSyncStats
if type(st5) ~= "table" then
st5 = { count = 0, okCount = 0, failCount = 0, lastTick = 0, prevOkTick = 0, lastIntervalMs = 0, avgIntervalMs = 0, lastCode = 0, lastBoss = "", lastSec = -1, lastState = "", lastJob = "" }
getgenv()._Boss5sSyncStats = st5
end
st5.count = (st5.count or 0) + 1
if okPost == true then
local nowOkT = tick()
st5.okCount = (st5.okCount or 0) + 1
local prevOk = tonumber(st5.lastTick) or 0
if prevOk > 0 then
st5.prevOkTick = prevOk
local dtMs = math.floor((nowOkT - prevOk) * 1000 + 0.5)
if dtMs >= 100 and dtMs <= 30000 then
st5.lastIntervalMs = dtMs
local prevAvg = tonumber(st5.avgIntervalMs) or 0
st5.avgIntervalMs = (prevAvg > 0) and math.floor(prevAvg * 0.7 + dtMs * 0.3 + 0.5) or dtMs
end
end
st5.lastTick = nowOkT
else
st5.failCount = (st5.failCount or 0) + 1
end
st5.lastCode = tonumber(codePost) or 0
st5.lastBoss = tostring(bossType or "")
st5.lastSec = secNum
st5.lastState = (secNum <= 0) and "spawned" or ((secNum <= (isHydraRep and 240 or 150)) and "imminent" or "scheduled")
st5.lastJob = tostring(jidSave or ""):sub(1, 8)
end
return okPost, resPost, codePost
end
function ApiClient:PushServerAndBossParallel(jobId, bossEntry, opts)
local jid = tostring(jobId or game.JobId or "")
if #jid < 32 then return end
local o = type(opts) == "table" and opts or {}
local myParGen = _myBootGen
if type(bossEntry) == "table" and bossEntry.bossType ~= nil and tonumber(bossEntry.secondsRemaining) ~= nil then
local btP = bossEntry.bossType
local secP = bossEntry.secondsRemaining
local gateP = bossEntry.gateNumber or "N/A"
local seaP = bossEntry.sea
local confP = bossEntry.isConfirmedHydra
local pOverP = o.playerCountOverride
local forceEntryP = (o.forceEntry == true)
local onDoneP = o.onDone
task.spawn(function()
if getgenv()._TestHubBootGen ~= myParGen then return end
local okC, okP, resP = pcall(function()
return self:ReportBossSpawn(jid, btP, secP, gateP, seaP, confP, pOverP, forceEntryP)
end)
if type(onDoneP) == "function" then
pcall(onDoneP, okC, okP, resP)
end
end)
end
if o.reportVisited ~= false then
self:ReportServerVisitedAsync(jid, o.placeId or game.PlaceId)
end
end
function ApiClient:PushDepartureSnapshotAsync(originJob)
local rawOrigJob = tostring(originJob or game.JobId or "")
local jid = self:NormalizeJobId(rawOrigJob)
if #jid < 32 then return end
self._DeparturePushedJobs = self._DeparturePushedJobs or {}
local nowDepT = tick()
if (nowDepT - (tonumber(self._DeparturePushedJobs[jid]) or 0)) < 5.0 then return end
self._DeparturePushedJobs[jid] = nowDepT
local myDepGen = _myBootGen
task.spawn(function()
if getgenv()._TestHubBootGen ~= myDepGen then return end
pcall(function()
local pCountDep = 0
pcall(function()
pCountDep = math.max(0, #game:GetService("Players"):GetPlayers() - 1)
end)
local seaDep = sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4))
local srvCodeDep = jid:gsub("%-", ""):sub(1, 6)
local smTxtDep = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
local clearedDep = (type(getgenv()._IsSeaMonsterClearedInServer) == "function" and getgenv()._IsSeaMonsterClearedInServer() == true) or false
local smPDep = nil
local bossEntryDep = nil
if not clearedDep and type(smTxtDep) == "string" and smTxtDep ~= "" then
local isUnlDep = (type(getgenv()._IsUnleashedTimerText) == "function" and getgenv()._IsUnleashedTimerText(smTxtDep) == true) or false
local secDep = (not isUnlDep and type(getgenv()._ParseValidCountdownSeconds) == "function") and getgenv()._ParseValidCountdownSeconds(smTxtDep) or nil
local hdAttrDep = game:GetService("ReplicatedStorage"):GetAttribute("Hydra")
local isHdDep = (hdAttrDep == true) or ((secDep ~= nil and secDep > 0 and type(getgenv()._DetectIsHydraInServer) == "function" and getgenv()._DetectIsHydraInServer(smTxtDep, secDep) == true) or false)
local confDep = nil
if isHdDep then
confDep = true
elseif hdAttrDep == false then
confDep = false
end
if secDep ~= nil and secDep > 0 then
bossEntryDep = {
bossType = isHdDep and "Hydra" or "Sea King",
secondsRemaining = secDep,
gateNumber = "N/A",
sea = seaDep,
isConfirmedHydra = confDep
}
elseif isUnlDep and type(getgenv()._ProbeSeaMonsterState) == "function" then
smPDep = getgenv()._ProbeSeaMonsterState(true)
if smPDep and smPDep.hasAlive == true then
local liveBtDep = (smPDep.aliveType == "Hydra" or smPDep.aliveType == "Sea King") and smPDep.aliveType or (isHdDep and "Hydra" or "Sea King")
bossEntryDep = {
bossType = liveBtDep,
secondsRemaining = 0,
gateNumber = "N/A",
sea = seaDep,
isConfirmedHydra = (liveBtDep == "Hydra")
}
end
end
end
if bossEntryDep ~= nil then
self:PushServerAndBossParallel(rawOrigJob, bossEntryDep, {
reportVisited = false,
placeId = game.PlaceId,
playerCountOverride = pCountDep,
forceEntry = true
})
elseif self.BaseUrl and self.BaseUrl ~= "" then
if smPDep == nil and type(getgenv()._ProbeSeaMonsterState) == "function" then
smPDep = getgenv()._ProbeSeaMonsterState(true)
end
local unopenedDep = (type(smPDep) == "table" and tonumber(smPDep.smUnopenedChests)) or 0
local liveStatusDep = "online"
if unopenedDep > 0 then
liveStatusDep = "chest_available"
local chBtDep = (smPDep.deadType == "Hydra" or smPDep.bossType == "Hydra") and "Hydra" or "Sea King"
if type(self.ReportBossDefeated) == "function" then
pcall(function() self:ReportBossDefeated(rawOrigJob, chBtDep, unopenedDep, seaDep, true) end)
end
elseif clearedDep then
liveStatusDep = "cleared"
end
local lpDep = game.Players.LocalPlayer
local lpNameDep = (lpDep and lpDep.Name) or "Unknown"
local depPayload = {
action = "capacity_update",
jobId = rawOrigJob,
placeId = game.PlaceId,
sea = seaDep,
serverCode = srvCodeDep,
liveStatus = liveStatusDep,
playerCount = pCountDep,
maxPlayers = 12,
user = lpNameDep,
account = lpNameDep,
build = TESTHUB_BUILD_VERSION
}
local okDepP, _, codeDepP = self:Post("/api/boss/report", depPayload, 3.5)
local cDepNum = tonumber(codeDepP) or 0
if (not okDepP) and (cDepNum == 0 or cDepNum >= 500) and cDepNum ~= 429 then
task.wait(0.35)
if getgenv()._TestHubBootGen == myDepGen then
pcall(function() self:Post("/api/boss/report", depPayload, 3.5) end)
end
end
end
end)
end)
end
local reportedKilledMap = {}
local reportedDefeatedMap = {}
local reportedChestCompletedMap = {}
function ApiClient:ReportBossKilled(jobId, bossType, seaNum, chestsRemaining, bypassDedupe)
local jId = jobId or game.JobId
local bType = getgenv()._NormalizeSeaBossName(bossType)
if not bType then return false, { skipped = "excluded_boss" }, 0 end
local cRem = tonumber(chestsRemaining) or 0
local key = tostring(jId) .. "_" .. tostring(bType)
local grpKey = tostring(jId) .. "_sm"
local nowK = tick()
self._DeadBossSeqByKey = self._DeadBossSeqByKey or {}
self._DeadBossSeqByKey[grpKey] = (self._DeadBossSeqByKey[grpKey] or 0) + 1
if cRem == 0 then
self._LocalPruneTs = self._LocalPruneTs or {}
if (nowK - (self._LocalPruneTs[key] or 0)) >= 30 then
self._LocalPruneTs[key] = nowK
self:_DeleteLocalBossTimerAsync(jId, bType)
self:_PatchLocalQueueCache(jId, "remove")
end
self._ClearedStampTs = self._ClearedStampTs or {}
local jidStrK = tostring(jId or "")
if (nowK - (self._ClearedStampTs[jidStrK] or 0)) >= 600 then
self._ClearedStampTs[jidStrK] = nowK
pcall(function() self:MarkBossCleared(jId) end)
end
end
if not (self.BaseUrl and self.BaseUrl ~= "") then return end
if bypassDedupe ~= true then
local prevK = reportedKilledMap[key]
if type(prevK) == "table" then
if prevK.ok and (nowK - prevK.t) < 600 then return true, { deduped = true }, 200 end
local failTtlK = (prevK.code == 429) and 15 or 3.5
if (not prevK.ok) and (nowK - prevK.t) < failTtlK then return false, { deduped_fail = true }, prevK.code or 0 end
end
reportedKilledMap[key] = { t = nowK, ok = false, code = 0 }
end
local hadInFlightZero = (type(self._InFlightSpawnZeroByKey) == "table" and (self._InFlightSpawnZeroByKey[grpKey] or 0) > 0)
if hadInFlightZero and bypassDedupe ~= true then
task.delay(2.0, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local stillAlive = false
if self:NormalizeJobId(jId) == self:NormalizeJobId(game.JobId) then
stillAlive = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(true).hasAlive == true)
end
if not stillAlive then
pcall(function() self:ReportBossKilled(jId, bType, seaNum, cRem, true) end)
end
end)
end
if cRem == 0 and bypassDedupe ~= true and type(self._LastReportSpawnByKey) == "table" then
local altType = (bType == "Hydra") and "Sea King" or "Hydra"
if self._LastReportSpawnByKey[tostring(jId) .. "|" .. altType] ~= nil then
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function() self:ReportBossKilled(jId, altType, seaNum, 0, true) end)
end)
end
end
local currentSea = seaNum or (sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4)))
local nextEstSec = 3900
local realRolloverSec = nil
local realRolloverBt = nil
local pCountK = nil
if self:NormalizeJobId(jId) == self:NormalizeJobId(game.JobId) then
pcall(function() pCountK = #game:GetService("Players"):GetPlayers() end)
local smTxtK = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function") and getgenv()._ReadSafeSeaMonsterTimerText() or nil
local smSecK = (type(smTxtK) == "string" and smTxtK ~= "" and type(getgenv()._ParseValidCountdownSeconds) == "function") and getgenv()._ParseValidCountdownSeconds(smTxtK) or nil
if smSecK ~= nil and smSecK > 1800 and smSecK <= 5400 then
nextEstSec = math.floor(smSecK)
realRolloverSec = math.floor(smSecK)
local hdAttrK = nil
pcall(function() hdAttrK = game:GetService("ReplicatedStorage"):GetAttribute("Hydra") end)
local isHdNextK = (hdAttrK == true) or ((type(getgenv()._DetectIsHydraInServer) == "function" and getgenv()._DetectIsHydraInServer(smTxtK, smSecK) == true) or false)
realRolloverBt = isHdNextK and "Hydra" or "Sea King"
elseif type(getgenv()._GetIslandInfo) == "function" then
local okIK, iTypeK, _, iTxtK = pcall(getgenv()._GetIslandInfo)
if okIK and (iTypeK == "Hydra" or iTypeK == "Sea King") and type(iTxtK) == "string" and iTxtK ~= "Không xác định" and type(getgenv()._ParseValidCountdownSeconds) == "function" then
local sinkSecK = getgenv()._ParseValidCountdownSeconds(iTxtK)
if sinkSecK ~= nil and sinkSecK > 0 and sinkSecK <= 300 then
nextEstSec = math.min(300, math.floor(sinkSecK)) + 3600
end
end
end
end
local payload = {
action = (cRem > 0 and "boss_defeated") or "remove",
status = (cRem > 0 and "chest_available") or "killed",
timeSource = self:GetTimeSource(),
build = TESTHUB_BUILD_VERSION,
nextSpawnEstimateSec = nextEstSec,
bossCycle = "3SK_1HD",
jobId = jId,
placeId = game.PlaceId,
sea = currentSea,
bossType = bType,
playerCount = pCountK,
user = (game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "Unknown",
account = (game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "Unknown"
}
if cRem > 0 then
payload.chestsRemaining = cRem
end
local okPost, resPost, codePost = self:_PostBossReportWithRetry(payload, true)
if tonumber(codePost) == 429 then
self:_NoteRateLimit429(6.0)
end
reportedKilledMap[key] = { t = tick(), ok = (okPost == true), code = tonumber(codePost) or 0 }
if cRem == 0 and realRolloverSec ~= nil and realRolloverBt ~= nil then
local myRollGen = _myBootGen
task.spawn(function()
if getgenv()._TestHubBootGen ~= myRollGen then return end
pcall(function()
self:ReportBossSpawn(jId, realRolloverBt, realRolloverSec, nil, currentSea, (realRolloverBt == "Hydra"), pCountK, true)
end)
end)
end
return okPost, resPost, codePost
end
function ApiClient:ReportHydraChestSink(jobId, chestsCount, sinkTimeText, sinkSec, statusOverride, playerCount, markAccountEntered, bossTypeOverride)
if not (self.BaseUrl and self.BaseUrl ~= "") then return false end
if bossTypeOverride ~= nil and bossTypeOverride ~= "Hydra" then return false end
local jid = tostring(jobId or game.JobId or "")
if #jid < 32 then return false end
local normJid = self:NormalizeJobId(jid)
local bTypeSink = "Hydra"
local statusStr = (statusOverride == "sunk") and "sunk" or "floating"
local cCount = math.max(0, math.floor(tonumber(chestsCount) or 0))
local sinkTxtStr = (type(sinkTimeText) == "string" and sinkTimeText ~= "Không xác định") and sinkTimeText or ""
local parsedSec = tonumber(sinkSec)
if (parsedSec == nil or parsedSec ~= parsedSec or parsedSec <= 0) and sinkTxtStr ~= "" and type(getgenv()._ParseValidCountdownSeconds) == "function" then
parsedSec = getgenv()._ParseValidCountdownSeconds(sinkTxtStr)
end
local hasExact = (parsedSec ~= nil and parsedSec == parsedSec and parsedSec > 0)
local nowMs = self:GetNowEpochMs()
local nowEpoch = math.floor(nowMs / 1000)
local nowT = tick()
local trackMap = getgenv()._HydraSinkTrackByJob
if type(trackMap) ~= "table" then
trackMap = {}
getgenv()._HydraSinkTrackByJob = trackMap
end
local prev = trackMap[normJid]
local isSameActiveWave = (type(prev) == "table" and prev.lastStatus == "floating" and tonumber(prev.killedAt) ~= nil and (nowEpoch - tonumber(prev.killedAt)) < 420)
local killedAtEpoch = isSameActiveWave and tonumber(prev.killedAt) or nowEpoch
local killedAtMs = isSameActiveWave and (tonumber(prev.killedAtMs) or (killedAtEpoch * 1000)) or nowMs
local seenHydraIsl = isSameActiveWave and (prev.seenHydraIsland == true) or false
if statusStr == "floating" and type(getgenv()._GetCurrentIsland) == "function" then
local okChkI, chkObj, chkType = pcall(getgenv()._GetCurrentIsland)
if okChkI and chkObj ~= nil and chkType == "Hydra" then
seenHydraIsl = true
end
end
local finalSinkSec
local sinkReadAgeMs = 0
if statusStr == "sunk" then
finalSinkSec = 0
hasExact = false
elseif hasExact then
finalSinkSec = math.max(1, math.floor(parsedSec))
local edgeRec = getgenv()._IslandSinkTickEdge
if type(edgeRec) == "table" and edgeRec.jobId == normJid and edgeRec.sec == finalSinkSec and tonumber(edgeRec.edgeClockMs) ~= nil then
sinkReadAgeMs = math.clamp((os.clock() * 1000) - tonumber(edgeRec.edgeClockMs), 0, 950)
end
else
local elapsedSinceKill = math.max(0, nowEpoch - killedAtEpoch)
finalSinkSec = math.max(1, 300 - elapsedSinceKill)
end
local sinkAtMs = (statusStr == "sunk") and nowMs or (nowMs + finalSinkSec * 1000 - sinkReadAgeMs)
local sinkAtEpoch = math.floor(sinkAtMs / 1000 + 0.5)
local pCount = tonumber(playerCount)
if pCount == nil then
pCount = 1
pcall(function() pCount = #game:GetService("Players"):GetPlayers() end)
end
local statusFlipToSunk = false
local freshWaveAfterSunk = false
local upgradingExact = false
local sinkDrift = false
local chestsChanged = false
local pCountChanged = false
if type(prev) == "table" then
local elapsedSend = nowT - (tonumber(prev.lastSentTick) or 0)
upgradingExact = hasExact and (prev.hasExact ~= true)
sinkDrift = (statusStr == "floating" and type(prev.sinkAtMs) == "number" and math.abs(sinkAtMs - prev.sinkAtMs) >= 800)
statusFlipToSunk = (statusStr == "sunk" and prev.lastStatus ~= "sunk")
freshWaveAfterSunk = (statusStr == "floating" and prev.lastStatus == "sunk")
chestsChanged = (prev.lastChests ~= cCount)
pCountChanged = (prev.lastPCount ~= nil and prev.lastPCount ~= pCount)
local flHeartbeatSec = (finalSinkSec <= 60) and 2.0 or 4.0
if (not statusFlipToSunk) and (not freshWaveAfterSunk) and (not upgradingExact) and (not sinkDrift) and (not chestsChanged) and (not pCountChanged) and prev.lastStatus == statusStr and prev.lastBossType == bTypeSink and elapsedSend < flHeartbeatSec then
return true
end
if statusStr == "sunk" and prev.lastStatus == "sunk" and elapsedSend < 600 then
return true
end
end
if self:_IsRateLimitedForHeartbeat() and statusStr == "floating" and (not statusFlipToSunk) and (not freshWaveAfterSunk) and (not upgradingExact) and (not sinkDrift) and (not chestsChanged) then
return true
end
do
local trCnt = 0
for _ in pairs(trackMap) do
trCnt = trCnt + 1
if trCnt > 64 then break end
end
if trCnt > 64 then
for tk, tv in pairs(trackMap) do
if tk ~= normJid and type(tv) == "table" and (tonumber(tv.sinkAt) or 0) < (nowEpoch - 1800) and (tonumber(tv.killedAt) or 0) < (nowEpoch - 1800) then
trackMap[tk] = nil
end
end
end
end
trackMap[normJid] = {
killedAt = killedAtEpoch,
killedAtMs = killedAtMs,
sinkAt = sinkAtEpoch,
sinkAtMs = sinkAtMs,
lastSentTick = nowT,
lastStatus = statusStr,
lastChests = cCount,
lastPCount = pCount,
lastBossType = bTypeSink,
hasExact = hasExact,
seenHydraIsland = seenHydraIsl
}
local lpH = game.Players.LocalPlayer
local lpNameH = (lpH and lpH.Name) or "Unknown"
local payloadH = {
jobId = jid,
serverCode = getCurrentServerCode(),
placeId = game.PlaceId,
sea = 2,
bossType = bTypeSink,
status = statusStr,
chestsRemaining = cCount,
sinkSeconds = finalSinkSec,
sinkTimeText = sinkTxtStr,
hasExactSinkClock = hasExact,
sinkReadAgeMs = sinkReadAgeMs,
clockCalibrated = (self._ApiClockCalibrated == true),
timeSource = self:GetTimeSource(),
build = TESTHUB_BUILD_VERSION,
clientTimestampMs = nowMs,
killedAt = killedAtMs,
sinkAt = sinkAtMs,
playerCount = pCount,
account = lpNameH,
user = lpNameH,
enteredByAccount = true,
lootedByAccount = (cCount == 0 or markAccountEntered == true)
}
if type(self.MarkHydraChestVisitedByAccount) == "function" then
self:MarkHydraChestVisitedByAccount(jid, sinkAtEpoch, false)
end
local mySinkGen = _myBootGen
task.spawn(function()
if getgenv()._TestHubBootGen ~= mySinkGen then return end
local okS, resS, codeS = self:Post("/api/hydra/chests", payloadH, 3.5)
local cNumS = tonumber(codeS) or 0
if cNumS == 429 then
self:_NoteRateLimit429(6.0)
elseif (not okS) and (cNumS == 0 or cNumS >= 500) then
task.wait(0.4)
if getgenv()._TestHubBootGen == mySinkGen then
local okSR, _, codeSR = self:Post("/api/hydra/chests", payloadH, 3.5)
if tonumber(codeSR) == 429 then
self:_NoteRateLimit429(6.0)
end
end
end
end)
return true
end
function ApiClient:GetHydraFloatingChests(forceRefresh)
if not (self.BaseUrl and self.BaseUrl ~= "") then
return {}, self:GetNowEpochMs()
end
local nowT = tick()
if not forceRefresh and type(self._HydraFloatingChestsCache) == "table" and (nowT - (tonumber(self._HydraFloatingChestsTick) or 0)) < 0.40 then
return self._HydraFloatingChestsCache.floating or {}, tonumber(self._HydraFloatingChestsCache.serverTimeMs) or self:GetNowEpochMs()
end
local hydraDiskPath = "TestHubSaveKingLegacy/hydra_chests_cache.json"
local nowEpH = self:GetNowEpoch()
if not forceRefresh and safeIsFile(hydraDiskPath) then
local okRD, rawRD = pcall(safeReadFile, hydraDiskPath)
if okRD and type(rawRD) == "string" and #rawRD > 2 then
local okDD, decDD = pcall(HttpService.JSONDecode, HttpService, rawRD)
if okDD and type(decDD) == "table" and type(decDD.floating) == "table" then
local diskTsH = tonumber(decDD.ts) or 0
if diskTsH > 0 and (nowEpH - diskTsH) <= 1 then
local diskSrvMs = tonumber(decDD.serverTimeMs) or self:GetNowEpochMs()
if type(decDD.etag) == "string" and decDD.etag ~= "" then
self._HydraChestsEtag = decDD.etag
end
self._HydraFloatingChestsCache = { floating = decDD.floating, serverTimeMs = diskSrvMs }
self._HydraFloatingChestsTick = nowT - math.max(0, nowEpH - diskTsH)
return decDD.floating, diskSrvMs
end
end
end
end
local hHeaders = { ["Cache-Control"] = "no-cache" }
if type(self._HydraFloatingChestsCache) == "table" and type(self._HydraChestsEtag) == "string" and self._HydraChestsEtag ~= "" then
hHeaders["If-None-Match"] = self._HydraChestsEtag
end
local okG, resG, codeG, etagG = false, nil, 0, nil
pcall(function()
local okReq, dataReq, cReq, eReq = self:Get("/api/hydra/chests?compact=1", hHeaders, 3.0)
okG, resG, codeG, etagG = okReq, dataReq, cReq or 0, eReq
end)
if codeG == 304 and type(self._HydraFloatingChestsCache) == "table" then
local srvMs304 = self:GetNowEpochMs()
if type(etagG) == "string" and etagG ~= "" then
self._HydraChestsEtag = etagG
end
self._HydraFloatingChestsCache.serverTimeMs = srvMs304
self._HydraFloatingChestsTick = tick()
pcall(safeWriteFile, hydraDiskPath, HttpService:JSONEncode({
ts = self:GetNowEpoch(),
floating = self._HydraFloatingChestsCache.floating or {},
serverTimeMs = srvMs304,
etag = self._HydraChestsEtag
}))
return self._HydraFloatingChestsCache.floating or {}, srvMs304
end
if okG and type(resG) == "table" then
local listF = resG.floating or resG.chests or resG.servers or (type(resG.data) == "table" and (resG.data.floating or resG.data.chests or resG.data.servers)) or {}
if type(listF) ~= "table" then listF = {} end
local srvMs = tonumber(resG.serverTimeMs or resG.serverTime) or self:GetNowEpochMs()
if srvMs > 0 and srvMs < 1e11 then srvMs = srvMs * 1000 end
if type(etagG) == "string" and etagG ~= "" then
self._HydraChestsEtag = etagG
end
self._HydraFloatingChestsCache = { floating = listF, serverTimeMs = srvMs }
self._HydraFloatingChestsTick = tick()
pcall(safeWriteFile, hydraDiskPath, HttpService:JSONEncode({
ts = self:GetNowEpoch(),
floating = listF,
serverTimeMs = srvMs,
etag = self._HydraChestsEtag
}))
return listF, srvMs
end
if type(self._HydraFloatingChestsCache) == "table" and (nowT - (tonumber(self._HydraFloatingChestsTick) or 0)) < 10.0 then
return self._HydraFloatingChestsCache.floating or {}, tonumber(self._HydraFloatingChestsCache.serverTimeMs) or self:GetNowEpochMs()
end
return {}, self:GetNowEpochMs()
end
function ApiClient:_GetHydraAccountInfo()
local lp = game.Players.LocalPlayer
local rawName = (lp and type(lp.Name) == "string" and lp.Name ~= "") and lp.Name or "unknown"
local rawLower = rawName:lower()
local safeName = rawLower:gsub("[^a-z0-9_%-]", "_")
if safeName == "" then safeName = "unknown" end
return safeName, rawLower, "TestHubSaveKingLegacy/HydraChestLooted_" .. safeName .. ".json"
end
function ApiClient:LoadHydraAccountDone(forceDisk)
local safeName, _, filePath = self:_GetHydraAccountInfo()
local nowT = tick()
local nowSec = self:GetNowEpoch()
local cached = self._HydraAccountDoneCache
local data = nil
if (not forceDisk) and type(cached) == "table" and cached.safeName == safeName and type(cached.data) == "table" and (nowT - (tonumber(cached.tick) or 0)) < 2.0 then
data = cached.data
else
data = { done = {}, pending = nil }
local fileExistedH = false
local decOkH = false
if safeIsFile(filePath) then
fileExistedH = true
local rawD = safeReadFile(filePath)
if type(rawD) == "string" and #rawD >= 2 then
local okDec, dec = pcall(HttpService.JSONDecode, HttpService, rawD)
if okDec and type(dec) == "table" then
decOkH = true
if type(dec.done) == "table" then data.done = dec.done end
if type(dec.pending) == "table" then data.pending = dec.pending end
end
end
end
if fileExistedH and (not decOkH) and type(cached) == "table" and cached.safeName == safeName and type(cached.data) == "table" then
data = cached.data
end
self._HydraAccountDoneCache = { safeName = safeName, tick = nowT, data = data }
end
local pruned = false
if type(data.done) == "table" then
for k, rec in pairs(data.done) do
if type(rec) ~= "table" or tonumber(rec.ts) == nil then
data.done[k] = nil
pruned = true
else
local recTs = tonumber(rec.ts) or 0
local recSink = tonumber(rec.sinkAt) or 0
local expSec = math.min(recTs + 1800, math.max(recTs + 900, recSink + 180))
if nowSec > expSec then
data.done[k] = nil
pruned = true
end
end
end
else
data.done = {}
end
if type(data.pending) == "table" and (nowSec - (tonumber(data.pending.ts) or 0)) > 180 then
data.pending = nil
pruned = true
end
if pruned then
self:_SaveHydraAccountDone(data)
end
return data
end
function ApiClient:_SaveHydraAccountDone(data)
if type(data) ~= "table" then return false end
local safeName, _, filePath = self:_GetHydraAccountInfo()
self._HydraAccountDoneCache = { safeName = safeName, tick = tick(), data = data }
local okSave = pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(filePath, HttpService:JSONEncode(data))
end)
return okSave
end
ApiClient._ChestResetTzOffsetSec = 7 * 3600
function ApiClient:_GetChestResetDayInfo(epochSecOverride)
local nowSec = tonumber(epochSecOverride) or self:GetNowEpoch()
if not nowSec or nowSec ~= nowSec or nowSec < 1700000000 then
return nil, nil, 0
end
local tzOff = tonumber(getgenv()._ChestResetTzOffsetSec) or tonumber(self._ChestResetTzOffsetSec) or 25200
local localSec = math.floor(nowSec + tzOff)
local dayId = math.floor(localSec / 86400)
local okFmt, dayKey = pcall(os.date, "!%Y-%m-%d", localSec)
if not okFmt or type(dayKey) ~= "string" or dayKey == "" then
dayKey = tostring(dayId)
end
local secUntilReset = 86400 - (localSec % 86400)
return dayKey, dayId, secUntilReset
end
function ApiClient:GetLootedChestTotals(forceDisk)
local safeName = self:_GetHydraAccountInfo()
local filePath = "TestHubSaveKingLegacy/ChestLootStats_" .. tostring(safeName or "unknown") .. ".json"
local curDayKey, curDayId = self:_GetChestResetDayInfo()
local cached = self._LootedChestTotalsCache
if not forceDisk and type(cached) == "table" and cached.safeName == safeName and cached.loaded == true then
if curDayId ~= nil and cached.dayId ~= nil and curDayId > cached.dayId then
self:_SaveLootedChestTotals(0, 0, curDayKey, curDayId)
getgenv()._LastChestDailyResetDayKey = curDayKey
getgenv()._LastChestDailyResetTick = tick()
return 0, 0
elseif not (curDayId ~= nil and cached.dayId == nil) then
return cached.hd, cached.sk
end
end
local hd, sk = 0, 0
local dec = nil
local fileExisted = false
if safeIsFile(filePath) then
fileExisted = true
local okR, raw = pcall(safeReadFile, filePath)
if okR and type(raw) == "string" and #raw >= 2 then
local okD, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
if okD and type(parsed) == "table" then
dec = parsed
hd = math.max(0, math.floor(tonumber(dec.hd) or 0))
sk = math.max(0, math.floor(tonumber(dec.sk) or 0))
end
end
end
local readFailed = fileExisted and (type(dec) ~= "table")
if readFailed and type(cached) == "table" and cached.safeName == safeName and cached.loaded == true then
hd = math.max(0, math.floor(tonumber(cached.hd) or 0))
sk = math.max(0, math.floor(tonumber(cached.sk) or 0))
end
local fileDayId, fileDayKey = nil, nil
if type(dec) == "table" then
local rawDayId = tonumber(dec.dayId)
if rawDayId and rawDayId >= 19000 then
fileDayId = math.floor(rawDayId)
end
if type(dec.dayKey) == "string" and dec.dayKey:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$") then
fileDayKey = dec.dayKey
end
if fileDayId == nil then
local updEp = tonumber(dec.updatedAt)
if updEp and updEp >= 1700000000 then
local legKey, legId = self:_GetChestResetDayInfo(updEp)
if fileDayKey == nil then
fileDayKey = legKey
fileDayId = legId
elseif legKey == fileDayKey then
fileDayId = legId
end
end
end
elseif readFailed and type(cached) == "table" and cached.safeName == safeName and cached.loaded == true then
fileDayId = cached.dayId
fileDayKey = cached.dayKey
end
local effDayKey, effDayId = curDayKey or fileDayKey, curDayId or fileDayId
local needSave = false
if curDayId ~= nil then
if fileDayId ~= nil then
if curDayId > fileDayId then
hd, sk = 0, 0
needSave = true
getgenv()._LastChestDailyResetDayKey = curDayKey
getgenv()._LastChestDailyResetTick = tick()
elseif curDayId < fileDayId then
effDayKey = fileDayKey or curDayKey
effDayId = fileDayId
else
if type(dec) == "table" and (dec.dayId == nil or dec.dayKey ~= curDayKey) then
needSave = true
end
end
elseif type(fileDayKey) == "string" and fileDayKey ~= "" then
if fileDayKey < curDayKey then
hd, sk = 0, 0
needSave = true
getgenv()._LastChestDailyResetDayKey = curDayKey
getgenv()._LastChestDailyResetTick = tick()
elseif fileDayKey == curDayKey then
needSave = true
else
effDayKey = fileDayKey
end
elseif fileExisted and (not readFailed) and (hd > 0 or sk > 0) then
hd, sk = 0, 0
needSave = true
getgenv()._LastChestDailyResetDayKey = curDayKey
getgenv()._LastChestDailyResetTick = tick()
end
end
self._LootedChestTotalsCache = { safeName = safeName, hd = hd, sk = sk, dayKey = effDayKey, dayId = effDayId, loaded = true }
getgenv()._LootedChestTotals = { hd = hd, sk = sk, dayKey = effDayKey, dayId = effDayId, safeName = safeName }
if needSave then
self:_SaveLootedChestTotals(hd, sk, effDayKey, effDayId)
end
return hd, sk
end
function ApiClient:_SaveLootedChestTotals(hd, sk, dayKeyOverride, dayIdOverride)
local safeName = self:_GetHydraAccountInfo()
local filePath = "TestHubSaveKingLegacy/ChestLootStats_" .. tostring(safeName or "unknown") .. ".json"
local hdClean = math.max(0, math.floor(tonumber(hd) or 0))
local skClean = math.max(0, math.floor(tonumber(sk) or 0))
local dKey, dId = dayKeyOverride, dayIdOverride
if dKey == nil or dId == nil then
local curK, curI = self:_GetChestResetDayInfo()
if dKey == nil then dKey = curK end
if dId == nil then dId = curI end
local prevC = self._LootedChestTotalsCache
if type(prevC) == "table" and prevC.safeName == safeName and type(prevC.dayId) == "number" and (dId == nil or (type(dId) == "number" and dId < prevC.dayId)) then
dId = prevC.dayId
dKey = prevC.dayKey or dKey
end
end
self._LootedChestTotalsCache = { safeName = safeName, hd = hdClean, sk = skClean, dayKey = dKey, dayId = dId, loaded = true }
getgenv()._LootedChestTotals = { hd = hdClean, sk = skClean, dayKey = dKey, dayId = dId, safeName = safeName }
local okSave = pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(filePath, HttpService:JSONEncode({
hd = hdClean,
sk = skClean,
dayKey = dKey,
dayId = dId,
tz = "UTC+7",
updatedAt = self:GetNowEpoch()
}))
end)
return okSave
end
function ApiClient:RecordLootedBossChest(bossType, dedupeKey)
local btLow = tostring(bossType or ""):lower()
local canonBoss = nil
if btLow:find("hydra", 1, true) ~= nil then
canonBoss = "Hydra"
elseif btLow:find("sea king", 1, true) ~= nil or btLow == "sk" or btLow:find("sk", 1, true) ~= nil then
canonBoss = "Sea King"
end
if not canonBoss then
local curHd, curSk = self:GetLootedChestTotals(false)
return curHd, curSk, false
end
local hasKey = (type(dedupeKey) == "string" and dedupeKey ~= "")
if hasKey then
local keysTbl = getgenv()._CountedChestTotalKeys
if type(keysTbl) ~= "table" then
keysTbl = {}
getgenv()._CountedChestTotalKeys = keysTbl
end
if keysTbl[dedupeKey] == true then
local curHd, curSk = self:GetLootedChestTotals(false)
return curHd, curSk, false
end
end
local hd, sk = self:GetLootedChestTotals(true)
if canonBoss == "Hydra" then
hd = hd + 1
else
sk = sk + 1
end
if hasKey then
local keysTbl = getgenv()._CountedChestTotalKeys
if type(keysTbl) ~= "table" then
keysTbl = {}
getgenv()._CountedChestTotalKeys = keysTbl
end
local keyCnt = 0
for _ in pairs(keysTbl) do
keyCnt = keyCnt + 1
if keyCnt > 256 then break end
end
if keyCnt > 256 then
local curJobPref = tostring(game.JobId or ""):lower()
local remCnt = 0
for k in pairs(keysTbl) do
if curJobPref == "" or not tostring(k):lower():find(curJobPref, 1, true) then
keysTbl[k] = nil
else
remCnt = remCnt + 1
end
end
if remCnt > 256 then
table.clear(keysTbl)
end
end
keysTbl[dedupeKey] = true
end
self:_SaveLootedChestTotals(hd, sk)
getgenv()._LastChestTilePulse = { bossType = canonBoss, t = tick() }
if type(getgenv().RefreshChestLootCounters) == "function" then
task.defer(function()
pcall(getgenv().RefreshChestLootCounters, true)
end)
end
return hd, sk, true
end
getgenv()._GetChestResetDayInfo = function(ep) return ApiClient:_GetChestResetDayInfo(ep) end
getgenv()._GetLootedChestTotals = function(forceDisk) return ApiClient:GetLootedChestTotals(forceDisk) end
getgenv()._RecordLootedBossChest = function(bossType, dedupeKey) return ApiClient:RecordLootedBossChest(bossType, dedupeKey) end
function ApiClient:SetPendingHydraChestTarget(jobId, sinkAtSec)
local normJid = self:NormalizeJobId(jobId)
if #normJid < 32 then return false end
local data = self:LoadHydraAccountDone(true)
local sSec = tonumber(sinkAtSec) or 0
if sSec > 1e11 then sSec = math.floor(sSec / 1000) end
data.pending = { jobId = normJid, ts = self:GetNowEpoch(), sinkAt = sSec }
return self:_SaveHydraAccountDone(data)
end
function ApiClient:MarkHydraChestVisitedByAccount(jobId, sinkAtSec, pushCloudEnter)
local rawJid = tostring(jobId or game.JobId or "")
local normJid = self:NormalizeJobId(rawJid)
if #normJid < 32 then return false end
local nowSec = self:GetNowEpoch()
local sSec = tonumber(sinkAtSec) or 0
if sSec > 1e11 then sSec = math.floor(sSec / 1000) end
local data = self:LoadHydraAccountDone(false)
local prevRec = type(data.done) == "table" and data.done[normJid] or nil
local prevSink = (type(prevRec) == "table" and tonumber(prevRec.sinkAt)) or 0
local prevTs = (type(prevRec) == "table" and tonumber(prevRec.ts)) or 0
local hasMatchingPending = (type(data.pending) == "table" and self:NormalizeJobId(data.pending.jobId) == normJid)
local needDiskWrite = (prevRec == nil) or (sSec > prevSink) or ((nowSec - prevTs) >= 60) or hasMatchingPending
if needDiskWrite then
data = self:LoadHydraAccountDone(true)
prevRec = type(data.done) == "table" and data.done[normJid] or nil
prevSink = (type(prevRec) == "table" and tonumber(prevRec.sinkAt)) or 0
data.done = type(data.done) == "table" and data.done or {}
data.done[normJid] = { ts = nowSec, sinkAt = math.max(sSec, prevSink) }
if type(data.pending) == "table" and self:NormalizeJobId(data.pending.jobId) == normJid then
data.pending = nil
end
self:_SaveHydraAccountDone(data)
end
if pushCloudEnter == true and self.BaseUrl and self.BaseUrl ~= "" then
self._HydraAccountEnterPushed = self._HydraAccountEnterPushed or {}
local lastPushT = tonumber(self._HydraAccountEnterPushed[normJid]) or 0
if (tick() - lastPushT) >= 600 then
self._HydraAccountEnterPushed[normJid] = tick()
local pCntE = 1
pcall(function() pCntE = #game:GetService("Players"):GetPlayers() end)
local lpE = game.Players.LocalPlayer
local lpNameE = (lpE and lpE.Name) or "Unknown"
local enterPayload = {
action = "account_entered",
jobId = rawJid,
placeId = game.PlaceId,
sea = 2,
playerCount = pCntE,
account = lpNameE,
user = lpNameE,
enteredByAccount = true,
lootedByAccount = true
}
local myEnterGen = _myBootGen
task.spawn(function()
if getgenv()._TestHubBootGen ~= myEnterGen then return end
pcall(function()
self:Post("/api/hydra/chests", enterPayload, 3.0)
end)
end)
end
end
return true
end
function ApiClient:PromotePendingHydraChestIfLanded(curJobId)
local rawCur = tostring(curJobId or game.JobId or "")
local normCur = self:NormalizeJobId(rawCur)
if #normCur < 32 then return false end
local data = self:LoadHydraAccountDone(true)
if type(data.pending) == "table" and self:NormalizeJobId(data.pending.jobId) == normCur then
local ageP = self:GetNowEpoch() - (tonumber(data.pending.ts) or 0)
if ageP <= 120 then
local pSink = tonumber(data.pending.sinkAt) or 0
data.pending = nil
self:_SaveHydraAccountDone(data)
return self:MarkHydraChestVisitedByAccount(rawCur, pSink, true)
else
data.pending = nil
self:_SaveHydraAccountDone(data)
end
end
return false
end
function ApiClient:HasAccountLootedHydraChest(jobId, itemSinkAtMs, cloudLootedAccounts)
local normJid = self:NormalizeJobId(jobId)
if #normJid < 32 then return false end
local _, rawLower = self:_GetHydraAccountInfo()
if type(cloudLootedAccounts) == "table" then
for kAcc, vAcc in pairs(cloudLootedAccounts) do
if type(vAcc) == "string" and vAcc:lower() == rawLower then
return true
elseif type(kAcc) == "string" and vAcc and kAcc:lower() == rawLower then
return true
end
end
end
local data = self:LoadHydraAccountDone(false)
local rec = type(data.done) == "table" and data.done[normJid] or nil
if type(rec) ~= "table" then return false end
local nowSec = self:GetNowEpoch()
local recTs = tonumber(rec.ts) or 0
local recSink = tonumber(rec.sinkAt) or 0
local itemSinkSec = tonumber(itemSinkAtMs) or 0
if itemSinkSec > 1e11 then itemSinkSec = math.floor(itemSinkSec / 1000) end
if itemSinkSec > 0 and recSink > 0 and (itemSinkSec - recSink) >= 600 and (nowSec - recTs) >= 600 then
return false
end
if (nowSec - recTs) < 900 or (recSink > 0 and nowSec < (recSink + 180)) then
return true
end
return false
end
function ApiClient:GetAvgTeleportLoadSec()
local cached = tonumber(getgenv()._AvgTeleportLoadSec)
if cached and cached == cached and cached >= 3.5 and cached <= 11.0 then
return cached
end
local seeded = 5.0
if not self._SeededAvgTpLoad then
self._SeededAvgTpLoad = true
pcall(function()
local safeName = self:_GetHydraAccountInfo()
local logPath = "TestHubSaveKingLegacy/JoinTimingLog_" .. safeName .. ".json"
if safeIsFile(logPath) then
local rawL = safeReadFile(logPath)
local okL, decL = pcall(HttpService.JSONDecode, HttpService, rawL or "")
if okL and type(decL) == "table" and #decL > 0 then
local sumT, cntT = 0, 0
for i = #decL, math.max(1, #decL - 9), -1 do
local row = decL[i]
local tVal = type(row) == "table" and tonumber(row.tpLoadSec) or nil
if tVal and tVal >= 2.0 and tVal <= 15.0 then
sumT = sumT + tVal
cntT = cntT + 1
end
end
if cntT > 0 then
seeded = math.clamp(sumT / cntT, 3.5, 11.0)
end
end
end
end)
end
getgenv()._AvgTeleportLoadSec = seeded
return seeded
end
function ApiClient:SaveJoinTimingIntent(jobId, bossType, tier, expectedSec, isIslandChest, expectedSpawnAtMs)
local normJid = self:NormalizeJobId(jobId)
if #normJid < 32 then return false end
local safeName = self:_GetHydraAccountInfo()
local intentPath = "TestHubSaveKingLegacy/LastJoinIntent_" .. safeName .. ".json"
local sentNowMs = self:GetNowEpochMs()
local expSpMs = tonumber(expectedSpawnAtMs)
if (not expSpMs or expSpMs <= 0) and tonumber(expectedSec) ~= nil and isIslandChest ~= true then
expSpMs = sentNowMs + (tonumber(expectedSec) * 1000)
end
local rec = {
jobId = normJid,
bossType = tostring(bossType or "Boss"),
tier = tonumber(tier) or 0,
expectedSec = (tonumber(expectedSec) ~= nil) and math.floor(tonumber(expectedSec) + 0.5) or nil,
expectedSpawnAtMs = (expSpMs and expSpMs > 0) and math.floor(expSpMs + 0.5) or nil,
isIslandChest = (isIslandChest == true),
sentAtMs = sentNowMs
}
return pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(intentPath, HttpService:JSONEncode(rec))
end)
end
function ApiClient:EvaluateJoinTimingOnLand(curJobId, actualSec, actualState, actualIsHydra)
local rawCur = tostring(curJobId or game.JobId or "")
local normCur = self:NormalizeJobId(rawCur)
if #normCur < 32 then return nil end
if self._EvaluatedJoinTimingJob == normCur then return nil end
local safeName = self:_GetHydraAccountInfo()
local intentPath = "TestHubSaveKingLegacy/LastJoinIntent_" .. safeName .. ".json"
if not safeIsFile(intentPath) then
self._EvaluatedJoinTimingJob = normCur
return nil
end
local rawI = safeReadFile(intentPath)
if type(rawI) ~= "string" or #rawI < 2 then
self._EvaluatedJoinTimingJob = normCur
return nil
end
local okDec, intent = pcall(HttpService.JSONDecode, HttpService, rawI)
if not (okDec and type(intent) == "table") then
self._EvaluatedJoinTimingJob = normCur
return nil
end
local nowMs = self:GetNowEpochMs()
local sentAtMs = tonumber(intent.sentAtMs) or 0
local ageMs = nowMs - sentAtMs
if self:NormalizeJobId(intent.jobId) ~= normCur or ageMs < 0 or ageMs > 60000 then
if ageMs > 60000 then
pcall(safeWriteFile, intentPath, "{}")
end
return nil
end
self._EvaluatedJoinTimingJob = normCur
pcall(safeWriteFile, intentPath, "{}")
local tpLoadSec = math.floor(ageMs / 100) / 10
local prevAvgTp = self:GetAvgTeleportLoadSec()
local nextAvgTp = prevAvgTp
if tpLoadSec >= 2.0 and tpLoadSec <= 15.0 then
nextAvgTp = math.clamp((prevAvgTp * 0.75) + (tpLoadSec * 0.25), 3.5, 11.0)
getgenv()._AvgTeleportLoadSec = nextAvgTp
end
local expRaw = tonumber(intent.expectedSec)
local expSpMsI = tonumber(intent.expectedSpawnAtMs)
if (not expSpMsI or expSpMsI <= 0) and expRaw ~= nil and intent.isIslandChest ~= true then
expSpMsI = sentAtMs + (expRaw * 1000)
end
local expectedAtLandSec = (expSpMsI and expSpMsI > 0) and ((expSpMsI - nowMs) / 1000) or ((expRaw ~= nil) and (expRaw - tpLoadSec) or nil)
local actNum = tonumber(actualSec)
local readAgeEv = 0
if actNum ~= nil and actNum > 0 and getgenv()._SmTickEdgeJob == normCur and actNum == getgenv()._SmTickEdgeSec and tonumber(getgenv()._SmTickEdgeClockMs) ~= nil then
readAgeEv = math.clamp((os.clock() * 1000) - tonumber(getgenv()._SmTickEdgeClockMs), 0, 950)
end
local actualSpawnAtMs = (actNum ~= nil and actNum > 0) and (nowMs + (actNum * 1000) - readAgeEv) or nil
local apiDriftSec
if intent.isIslandChest == true then
apiDriftSec = 0
elseif actualSpawnAtMs ~= nil and expSpMsI ~= nil and expSpMsI > 0 then
apiDriftSec = math.floor(((actualSpawnAtMs - expSpMsI) / 100) + 0.5) / 10
elseif actNum ~= nil and expectedAtLandSec ~= nil then
apiDriftSec = math.floor(((actNum - expectedAtLandSec) * 10) + 0.5) / 10
else
apiDriftSec = nil
end
local within2sApi = (apiDriftSec ~= nil) and (math.abs(apiDriftSec) <= 2.0) or nil
local driftSec = apiDriftSec
local isHdEval
if type(actualIsHydra) == "boolean" then
isHdEval = actualIsHydra
else
isHdEval = (tostring(intent.bossType or "") == "Hydra")
end
local effHoldE = (type(getgenv()._GetEffectiveBossHoldSeconds) == "function" and getgenv()._GetEffectiveBossHoldSeconds(isHdEval)) or (isHdEval and 210 or 150)
local verdict = "ON_TIME_ALIVE"
if actualState == "cleared" or actualState == "sunk" or (intent.isIslandChest == true and actualState == "countdown") then
verdict = "TOO_LATE"
elseif actualState == "countdown" and actNum ~= nil then
if actNum >= 3 and actNum <= 12 then
verdict = "SWEET_SPOT"
elseif actNum > 12 and actNum <= 30 then
verdict = "SLIGHT_EARLY"
elseif actNum > 30 and actNum <= 90 then
verdict = "EARLY"
elseif actNum > 90 then
verdict = "TOO_EARLY"
else
verdict = "ON_TIME_ALIVE"
end
end
local actualBt = isHdEval and "Hydra" or "Sea King"
local typeMismatch = (intent.bossType == "Hydra" or intent.bossType == "Sea King") and (intent.bossType ~= actualBt)
local absDrift = (apiDriftSec ~= nil) and math.abs(apiDriftSec) or 0
local webSaidLiveNow = (intent.isIslandChest ~= true) and (expRaw ~= nil and expRaw <= 0)
local needCdCorrect = (intent.isIslandChest ~= true) and (actualState == "countdown") and (actNum ~= nil and actNum > 0) and (absDrift >= 1.2 or typeMismatch or webSaidLiveNow)
local needClearedPurge = (actualState == "cleared") and (intent.isIslandChest ~= true)
local autoCorrected = needCdCorrect or needClearedPurge
local stat = {
jobId = normCur,
bossType = tostring(intent.bossType or "Boss"),
actualBossType = actualBt,
tier = tonumber(intent.tier) or 0,
isIslandChest = (intent.isIslandChest == true),
tpLoadSec = tpLoadSec,
avgTpLoadSec = math.floor(nextAvgTp * 10 + 0.5) / 10,
expectedSec = expRaw,
expectedAtLandSec = expectedAtLandSec and (math.floor(expectedAtLandSec * 10 + 0.5) / 10) or nil,
actualSec = actNum,
arrivalPreSpawnSec = actNum,
actualState = tostring(actualState or ""),
driftSec = driftSec,
apiDriftSec = apiDriftSec,
within2sApi = within2sApi,
typeMismatch = typeMismatch,
autoCorrected = autoCorrected,
verdict = verdict,
evaluatedAtMs = nowMs
}
getgenv()._JoinTimingStats = stat
if autoCorrected then
getgenv()._AutoTimeFixCount = (tonumber(getgenv()._AutoTimeFixCount) or 0) + 1
end
pcall(function()
local logPath = "TestHubSaveKingLegacy/JoinTimingLog_" .. safeName .. ".json"
local logArr = {}
if safeIsFile(logPath) then
local rawL = safeReadFile(logPath)
local okL, decL = pcall(HttpService.JSONDecode, HttpService, rawL or "")
if okL and type(decL) == "table" then logArr = decL end
end
table.insert(logArr, stat)
while #logArr > 20 do table.remove(logArr, 1) end
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(logPath, HttpService:JSONEncode(logArr))
end)
if intent.isIslandChest == true and verdict == "TOO_LATE" and (actualState == "countdown" or actualState == "cleared" or actualState == "sunk") then
local curIslHeal = nil
if type(getgenv()._GetCurrentIsland) == "function" then
local okIH, iObjH = pcall(getgenv()._GetCurrentIsland)
if okIH then curIslHeal = iObjH end
end
if curIslHeal == nil then
local pCntHealL = 1
pcall(function() pCntHealL = #game:GetService("Players"):GetPlayers() end)
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
self:ReportHydraChestSink(rawCur, 0, "00:00", 0, "sunk", pCntHealL, true, "Hydra")
end)
end)
end
end
local isDriftTooEarly = (verdict == "TOO_EARLY" and apiDriftSec ~= nil and apiDriftSec > 30 and actNum ~= nil and actNum > effHoldE)
if isDriftTooEarly then
getgenv()._LandedTooEarlyDrift = true
end
if needCdCorrect or isDriftTooEarly then
local actFloor = math.floor(actNum)
local pCntHeal = 1
pcall(function() pCntHeal = #game:GetService("Players"):GetPlayers() end)
pcall(function()
self:SaveBossTimerLocal(rawCur, actualBt, actFloor, "N/A", 2, isHdEval, pCntHeal, nil, 0, true)
local maxHealSec = isHdEval and 240 or 190
if actFloor <= maxHealSec and pCntHeal >= 1 and pCntHeal <= 9 then
local stFix = (actFloor <= (isHdEval and 210 or 150)) and "imminent" or "scheduled"
local readAgeFix = 0
if getgenv()._SmTickEdgeJob == normCur and actFloor == getgenv()._SmTickEdgeSec and tonumber(getgenv()._SmTickEdgeClockMs) ~= nil then
readAgeFix = math.clamp((os.clock() * 1000) - tonumber(getgenv()._SmTickEdgeClockMs), 0, 950)
end
local spMsFix = nowMs + actFloor * 1000 - readAgeFix
self:_PatchLocalQueueCache(rawCur, "upsert", {
jobId = rawCur,
bossType = actualBt,
secondsLeft = actFloor,
spawnAtEpoch = math.floor(spMsFix / 1000 + 0.5),
spawnAtMs = spMsFix,
playerCount = pCntHeal,
maxPlayers = 12,
lastUpdated = math.floor(nowMs / 1000),
state = stFix,
dispatchedCount = 0,
isConfirmedHydra = isHdEval or nil
})
else
self:_PatchLocalQueueCache(rawCur, "remove")
end
end)
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
self:ReportBossSpawn(rawCur, actualBt, actFloor, "N/A", 2, isHdEval, pCntHeal, true)
end)
end)
elseif needClearedPurge then
pcall(function()
if type(self._DeleteLocalBossTimersForJob) == "function" then
self:_DeleteLocalBossTimersForJob(rawCur)
end
self:_PatchLocalQueueCache(rawCur, "remove")
end)
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
self:ReportBossKilled(rawCur, actualBt, 2, 0, true)
end)
end)
end
return stat
end
function ApiClient:ReportBossDefeated(jobId, bossType, chestsCount, seaNum, forceEntry)
local jId = jobId or game.JobId
local bType = getgenv()._NormalizeSeaBossName(bossType)
if not bType then return false, { skipped = "excluded_boss" }, 0 end
local grpKeyDef = tostring(jId) .. "_sm"
self._DeadBossSeqByKey = self._DeadBossSeqByKey or {}
self._DeadBossSeqByKey[grpKeyDef] = (self._DeadBossSeqByKey[grpKeyDef] or 0) + 1
local key = tostring(jId) .. "_" .. tostring(bType)
local now = tick()
local cCount = (chestsCount ~= nil) and (tonumber(chestsCount) or 0) or 4
local pCount = 1
pcall(function() pCount = #game:GetService("Players"):GetPlayers() end)
local currentSea = seaNum or (sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4)))
if cCount > 0 then
task.defer(function()
pcall(function()
self:SaveBossTimerLocal(jId, bType, 0, "N/A", currentSea, bType == "Hydra", pCount, nil, cCount)
end)
end)
if pCount >= 1 and pCount <= 9 then
self:_PatchLocalQueueCache(jId, "upsert", {
jobId = jId,
bossType = bType,
secondsLeft = 0,
playerCount = pCount,
lastUpdated = self:GetNowEpoch(),
state = "chest_available",
action = "harvest_chests",
chestsRemaining = cCount,
dispatchedCount = 0,
isConfirmedHydra = (bType == "Hydra") or nil
})
end
else
self._LocalPruneTs = self._LocalPruneTs or {}
if (now - (self._LocalPruneTs[key] or 0)) >= 30 then
self._LocalPruneTs[key] = now
self:_DeleteLocalBossTimerAsync(jId, bType)
self:_PatchLocalQueueCache(jId, "remove")
end
self._ClearedStampTs = self._ClearedStampTs or {}
local jidStrD = tostring(jId or "")
if (now - (self._ClearedStampTs[jidStrD] or 0)) >= 600 then
self._ClearedStampTs[jidStrD] = now
pcall(function() self:MarkBossCleared(jId) end)
end
end
if not (self.BaseUrl and self.BaseUrl ~= "") then return end
local hdSinkTxt, hdSinkSec, hdSinkAtMs, hdKilledAtMs, hdHasExact, hdSinkReadAgeMs = nil, nil, nil, nil, false, 0
if bType == "Hydra" and cCount > 0 then
local curIslDef, curIslTypeDef = nil, nil
if type(getgenv()._GetCurrentIsland) == "function" then
local okIDef, iObjDef, iTypeDef = pcall(getgenv()._GetCurrentIsland)
if okIDef then curIslDef, curIslTypeDef = iObjDef, iTypeDef end
end
if curIslDef ~= nil and curIslTypeDef == "Hydra" then
local nowMsDef = self:GetNowEpochMs()
local nowEpDef = math.floor(nowMsDef / 1000)
local normDefJid = self:NormalizeJobId(jId)
local prevTrackDef = (type(getgenv()._HydraSinkTrackByJob) == "table") and getgenv()._HydraSinkTrackByJob[normDefJid] or nil
local sameActiveDef = (type(prevTrackDef) == "table" and prevTrackDef.lastStatus == "floating" and tonumber(prevTrackDef.killedAt) ~= nil and (nowEpDef - tonumber(prevTrackDef.killedAt)) < 420)
local hdKilledAtEp = sameActiveDef and tonumber(prevTrackDef.killedAt) or nowEpDef
hdKilledAtMs = sameActiveDef and (tonumber(prevTrackDef.killedAtMs) or (hdKilledAtEp * 1000)) or nowMsDef
if type(getgenv()._GetIslandInfo) == "function" then
local okIsl, islTypeDef, _, sTxt = pcall(getgenv()._GetIslandInfo)
if okIsl and islTypeDef == "Hydra" and type(sTxt) == "string" and sTxt ~= "Không xác định" then
hdSinkTxt = sTxt
if type(getgenv()._ParseValidCountdownSeconds) == "function" then
local pSec = getgenv()._ParseValidCountdownSeconds(sTxt)
if pSec and pSec > 0 then
hdSinkSec = math.floor(pSec)
hdHasExact = true
local edgeDef = getgenv()._IslandSinkTickEdge
if type(edgeDef) == "table" and edgeDef.jobId == normDefJid and edgeDef.sec == hdSinkSec and tonumber(edgeDef.edgeClockMs) ~= nil then
hdSinkReadAgeMs = math.clamp((os.clock() * 1000) - tonumber(edgeDef.edgeClockMs), 0, 950)
end
end
end
end
end
if not hdHasExact then
hdSinkSec = math.max(1, 300 - math.max(0, nowEpDef - hdKilledAtEp))
end
hdSinkAtMs = nowMsDef + hdSinkSec * 1000 - hdSinkReadAgeMs
self:ReportHydraChestSink(jId, cCount, hdSinkTxt, hdHasExact and hdSinkSec or nil, "floating", pCount, false, "Hydra")
elseif type(self.MarkHydraChestVisitedByAccount) == "function" then
self:MarkHydraChestVisitedByAccount(jId, nil, false)
end
elseif bType == "Hydra" and type(self.MarkHydraChestVisitedByAccount) == "function" then
self:MarkHydraChestVisitedByAccount(jId, nil, false)
end
local prev = reportedDefeatedMap[key]
if type(prev) == "table" then
local elapsedDef = math.max(0, now - (tonumber(prev.t) or 0))
if prev.ok and prev.count == cCount then
local dedupeDef = (forceEntry == true) and 1.2 or 1.3
if elapsedDef < dedupeDef then
return true, { deduped = true }, 200
end
end
local failTtlD = (prev.code == 429) and 10 or 2.5
if (not prev.ok) and prev.count == cCount and elapsedDef < failTtlD and not (forceEntry == true and prev.code ~= 429) then
return false, { deduped_fail = true }, prev.code or 0
end
end
reportedDefeatedMap[key] = { count = cCount, t = now, ok = false, code = 0 }
local defPayload = {
action = "boss_defeated",
status = "chest_available",
timeSource = self:GetTimeSource(),
build = TESTHUB_BUILD_VERSION,
jobId = jId,
placeId = game.PlaceId,
sea = currentSea,
bossType = bType,
chestsRemaining = cCount,
playerCount = pCount,
user = (game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "Unknown",
account = (game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "Unknown"
}
if bType == "Hydra" and cCount > 0 then
defPayload.sinkTime = hdSinkTxt or ""
defPayload.sinkSeconds = hdSinkSec
defPayload.islandSinkTimestamp = hdSinkAtMs
defPayload.killedAt = hdKilledAtMs
defPayload.hasExactSinkClock = hdHasExact
defPayload.sinkReadAgeMs = hdSinkReadAgeMs
end
local okPost, resPost, codePost = self:_PostBossReportWithRetry(defPayload, true)
if tonumber(codePost) == 429 then
self:_NoteRateLimit429(6.0)
end
reportedDefeatedMap[key] = { count = cCount, t = (okPost == true) and now or tick(), ok = (okPost == true), code = tonumber(codePost) or 0 }
do
local st5d = getgenv()._Boss5sSyncStats
if type(st5d) ~= "table" then
st5d = { count = 0, okCount = 0, failCount = 0, lastTick = 0, prevOkTick = 0, lastIntervalMs = 0, avgIntervalMs = 0, lastCode = 0, lastBoss = "", lastSec = -1, lastState = "", lastJob = "" }
getgenv()._Boss5sSyncStats = st5d
end
st5d.count = (st5d.count or 0) + 1
if okPost == true then
local nowOkD = tick()
st5d.okCount = (st5d.okCount or 0) + 1
local prevOkD = tonumber(st5d.lastTick) or 0
if prevOkD > 0 then
st5d.prevOkTick = prevOkD
local dtMsD = math.floor((nowOkD - prevOkD) * 1000 + 0.5)
if dtMsD >= 100 and dtMsD <= 30000 then
st5d.lastIntervalMs = dtMsD
local prevAvgD = tonumber(st5d.avgIntervalMs) or 0
st5d.avgIntervalMs = (prevAvgD > 0) and math.floor(prevAvgD * 0.7 + dtMsD * 0.3 + 0.5) or dtMsD
end
end
st5d.lastTick = nowOkD
else
st5d.failCount = (st5d.failCount or 0) + 1
end
st5d.lastCode = tonumber(codePost) or 0
st5d.lastBoss = tostring(bType or "")
st5d.lastSec = 0
st5d.lastState = "chest_available"
st5d.lastJob = tostring(jId or ""):sub(1, 8)
end
return okPost, resPost, codePost
end
function ApiClient:PurgeDeadServerAsync(jobId, errorCode)
local normJ = self:NormalizeJobId(jobId)
if #normJ < 32 then return end
local codeNum = (tonumber(errorCode) == 256) and 256 or 771
if type(getgenv()._HandleFullSniperResult) == "function" then
pcall(getgenv()._HandleFullSniperResult, normJ, "Abort")
end
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[normJ] = math.max(getgenv()._FailedServersCooldown[normJ] or 0, tick() + 1800)
if type(self.RecordSharedServerFailure) == "function" then
pcall(self.RecordSharedServerFailure, self, normJ, codeNum == 256 and "Error256" or "Error771", 1800, true)
end
if type(self._DeleteLocalBossTimersForJob) == "function" then
pcall(self._DeleteLocalBossTimersForJob, self, normJ)
end
if type(self._PatchLocalQueueCache) == "function" then
pcall(self._PatchLocalQueueCache, self, normJ, "remove")
end
if type(getgenv()._RankedPriorityBossPool) == "table" then
for i = #getgenv()._RankedPriorityBossPool, 1, -1 do
local it = getgenv()._RankedPriorityBossPool[i]
if it and self:NormalizeJobId(it.jobId) == normJ then
table.remove(getgenv()._RankedPriorityBossPool, i)
end
end
end
if getgenv()._CachedPriorityBossResult and self:NormalizeJobId(getgenv()._CachedPriorityBossResult.jobId) == normJ then
getgenv()._CachedPriorityBossResult = nil
end
if self.BaseUrl and self.BaseUrl ~= "" then
local myPurgeGen = _myBootGen
local lpP = game.Players.LocalPlayer
local lpNameP = (lpP and lpP.Name) or "Unknown"
local purgePayload = {
action = "dead_server_purge",
jobId = normJ,
errorCode = codeNum,
user = lpNameP,
account = lpNameP,
build = TESTHUB_BUILD_VERSION
}
task.spawn(function()
if getgenv()._TestHubBootGen ~= myPurgeGen then return end
pcall(function() self:Post("/api/boss/report", purgePayload, 3.5) end)
end)
end
end
function ApiClient:_GetPostLootEvacPath()
local safeName = self:_GetHydraAccountInfo()
return "TestHubSaveKingLegacy/PostLootEvac_" .. safeName .. ".json"
end
function ApiClient:SetPostLootEvac(fromJob)
local normJ = self:NormalizeJobId(fromJob or game.JobId)
if #normJ < 32 then return end
if getgenv()._PostLootEvacExhaustedJob == normJ then return end
getgenv()._NeedPostBossEvacJob = normJ
local cur = self._PostLootEvacCache
if type(cur) == "table" and cur.needEmptyHop == true and cur.fromJob == normJ then return end
local rec = { needEmptyHop = true, fromJob = normJ, ts = self:GetNowEpoch() }
self._PostLootEvacCache = rec
pcall(safeWriteFile, self:_GetPostLootEvacPath(), HttpService:JSONEncode(rec))
end
function ApiClient:GetPostLootEvac()
local nowEp = self:GetNowEpoch()
local rec = self._PostLootEvacCache
if type(rec) ~= "table" then
local path = self:_GetPostLootEvacPath()
if safeIsFile(path) then
local raw = safeReadFile(path)
local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw or "")
if okD and type(dec) == "table" then
rec = dec
self._PostLootEvacCache = rec
end
end
end
if type(rec) == "table" and rec.needEmptyHop == true and type(rec.fromJob) == "string" and #rec.fromJob >= 32 then
local age = nowEp - (tonumber(rec.ts) or 0)
if age >= -30 and age <= 180 then
return rec
end
self:ClearPostLootEvac()
end
return nil
end
function ApiClient:ClearPostLootEvac()
self._PostLootEvacCache = { needEmptyHop = false }
getgenv()._NeedPostBossEvacJob = nil
pcall(safeWriteFile, self:_GetPostLootEvacPath(), "{}")
end
function ApiClient:ReportChestCompleted(jobId, bossType, seaNum)
local jId = jobId or game.JobId
local bType = getgenv()._NormalizeSeaBossName(bossType)
if not bType then return false, { skipped = "excluded_boss" }, 0 end
if bType == "Hydra" and type(self.MarkHydraChestVisitedByAccount) == "function" then
self:MarkHydraChestVisitedByAccount(jId, nil, false)
end
if type(self.SetPostLootEvac) == "function" then
self:SetPostLootEvac(jId)
end
local grpKeyCh = tostring(jId) .. "_sm"
self._DeadBossSeqByKey = self._DeadBossSeqByKey or {}
self._DeadBossSeqByKey[grpKeyCh] = (self._DeadBossSeqByKey[grpKeyCh] or 0) + 1
local key = tostring(jId) .. "_" .. tostring(bType)
local nowC = tick()
self._LocalPruneTs = self._LocalPruneTs or {}
if (nowC - (self._LocalPruneTs[key] or 0)) >= 30 then
self._LocalPruneTs[key] = nowC
self:_DeleteLocalBossTimerAsync(jId, bType)
self:_PatchLocalQueueCache(jId, "remove")
end
self._ClearedStampTs = self._ClearedStampTs or {}
local jidStrC = tostring(jId or "")
if (nowC - (self._ClearedStampTs[jidStrC] or 0)) >= 600 then
self._ClearedStampTs[jidStrC] = nowC
pcall(function() self:MarkBossCleared(jId) end)
end
local currentSea = seaNum or (sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4)))
local realNextSec, realNextBt, isNextEstimate = nil, "Sea King", true
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and type(getgenv()._ParseValidCountdownSeconds) == "function" then
local okRm, rawNextTxt = pcall(getgenv()._ReadSafeSeaMonsterTimerText)
if okRm and type(rawNextTxt) == "string" and rawNextTxt ~= "" then
local pNext = getgenv()._ParseValidCountdownSeconds(rawNextTxt)
if pNext ~= nil and pNext > 1800 and pNext <= 5400 then
realNextSec = math.floor(pNext)
local isHdNext = (type(getgenv()._DetectIsHydraInServer) == "function" and getgenv()._DetectIsHydraInServer(rawNextTxt, realNextSec) == true) or false
realNextBt = isHdNext and "Hydra" or "Sea King"
isNextEstimate = false
end
end
end
local liveSinkSecNext = nil
local liveSinkReadAgeMs = 0
if isNextEstimate and type(getgenv()._GetIslandInfo) == "function" then
local okNextI, iTypeNext, _, sTxtNext = pcall(getgenv()._GetIslandInfo)
if okNextI and (iTypeNext == "Hydra" or iTypeNext == "Sea King") and type(sTxtNext) == "string" and sTxtNext ~= "Không xác định" then
if type(getgenv()._ParseValidCountdownSeconds) == "function" then
liveSinkSecNext = getgenv()._ParseValidCountdownSeconds(sTxtNext)
local edgeCh = getgenv()._IslandSinkTickEdge
if liveSinkSecNext ~= nil and type(edgeCh) == "table" and edgeCh.jobId == self:NormalizeJobId(game.JobId) and edgeCh.sec == math.floor(liveSinkSecNext) and tonumber(edgeCh.edgeClockMs) ~= nil then
liveSinkReadAgeMs = math.clamp((os.clock() * 1000) - tonumber(edgeCh.edgeClockMs), 0, 950)
end
end
end
end
local NEXT_BOSS_AFTER_CHEST_SEC = (not isNextEstimate and realNextSec)
or ((liveSinkSecNext ~= nil and liveSinkSecNext > 0 and liveSinkSecNext <= 360) and (math.min(300, math.floor(liveSinkSecNext)) + 3600) or 3900)
local nextSpawnMsCh = self:GetNowEpochMs() + (NEXT_BOSS_AFTER_CHEST_SEC * 1000) - (isNextEstimate and liveSinkReadAgeMs or 0)
local nextSpawnEpochCh = math.floor(nextSpawnMsCh / 1000 + 0.5)
local jidNormNext = self:NormalizeJobId(jId)
local function scheduleNextBoss65m(pushRemote, syncMode)
self._NextBoss65mByJob = self._NextBoss65mByJob or {}
if jidNormNext == "" or (tick() - (self._NextBoss65mByJob[jidNormNext] or 0)) < 600 then
return
end
self._NextBoss65mByJob[jidNormNext] = tick()
local function runPush()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
if pushRemote and self.BaseUrl and self.BaseUrl ~= "" then
self:ReportBossSpawn(jId, realNextBt, NEXT_BOSS_AFTER_CHEST_SEC, nil, currentSea, (realNextBt == "Hydra"), nil, (not isNextEstimate), {
isEstimate = isNextEstimate,
timerConfidence = isNextEstimate and "estimated" or nil,
readAgeMsOverride = isNextEstimate and liveSinkReadAgeMs or nil
})
else
local pCntLoc = 1
pcall(function() pCntLoc = #game:GetService("Players"):GetPlayers() end)
self:SaveBossTimerLocal(jId, realNextBt, NEXT_BOSS_AFTER_CHEST_SEC, nil, currentSea, (realNextBt == "Hydra"), pCntLoc, getCurrentServerCode())
end
end)
end
if syncMode then
runPush()
else
task.defer(runPush)
end
end
if not (self.BaseUrl and self.BaseUrl ~= "") then
scheduleNextBoss65m(false, false)
return
end
if bType == "Hydra" then
local pCntCh = 1
pcall(function() pCntCh = #game:GetService("Players"):GetPlayers() end)
local nowEpCh = self:GetNowEpoch()
local prevTrCh = (type(getgenv()._HydraSinkTrackByJob) == "table") and getgenv()._HydraSinkTrackByJob[jidNormNext] or nil
local sameActiveCh = (type(prevTrCh) == "table" and prevTrCh.lastStatus == "floating" and tonumber(prevTrCh.killedAt) ~= nil and (nowEpCh - tonumber(prevTrCh.killedAt)) < 420)
local killedAgeCh = sameActiveCh and math.max(0, nowEpCh - tonumber(prevTrCh.killedAt)) or 0
local curIslCh, curIslTypeCh = nil, nil
if type(getgenv()._GetCurrentIsland) == "function" then
local okIC0, iObj0, iType0 = pcall(getgenv()._GetCurrentIsland)
if okIC0 then curIslCh, curIslTypeCh = iObj0, iType0 end
end
if curIslCh ~= nil and curIslTypeCh == "Hydra" then
local sTxtCh, sSecCh = nil, nil
if type(getgenv()._GetIslandInfo) == "function" then
local okIC, iTypeInf, _, rawSinkCh = pcall(getgenv()._GetIslandInfo)
if okIC and iTypeInf == "Hydra" and type(rawSinkCh) == "string" and rawSinkCh ~= "Không xác định" then
local cleanSinkCh = rawSinkCh:gsub("^%s*(.-)%s*$", "%1")
sTxtCh = cleanSinkCh
if cleanSinkCh == "00:00" or cleanSinkCh == "00:00:00" then
sSecCh = 0
elseif type(getgenv()._ParseValidCountdownSeconds) == "function" then
sSecCh = getgenv()._ParseValidCountdownSeconds(cleanSinkCh)
end
end
end
if (sSecCh ~= nil and sSecCh > 5) or (sSecCh == nil and killedAgeCh < 270) then
self:ReportHydraChestSink(jId, 0, sTxtCh, (sSecCh ~= nil and sSecCh > 0) and sSecCh or nil, "floating", pCntCh, true, "Hydra")
else
self:ReportHydraChestSink(jId, 0, "00:00", 0, "sunk", pCntCh, true, "Hydra")
end
else
local inFloatingCacheCh = false
if type(self._HydraFloatingChestsCache) == "table" and type(self._HydraFloatingChestsCache.floating) == "table" then
for _, fCh in ipairs(self._HydraFloatingChestsCache.floating) do
if type(fCh) == "table" and tostring(fCh.status or "floating"):lower() ~= "sunk" and self:NormalizeJobId(fCh.jobId) == jidNormNext then
inFloatingCacheCh = true
break
end
end
end
if sameActiveCh or inFloatingCacheCh then
self:ReportHydraChestSink(jId, 0, "00:00", 0, "sunk", pCntCh, true, "Hydra")
elseif type(self.MarkHydraChestVisitedByAccount) == "function" then
self:MarkHydraChestVisitedByAccount(jId, nil, false)
end
end
end
local prevC = reportedChestCompletedMap[key]
if type(prevC) == "table" then
if prevC.ok and (nowC - prevC.t) < 600 then return true, { deduped = true }, 200 end
local failTtlC = (prevC.code == 429) and 15 or 3.5
if (not prevC.ok) and (nowC - prevC.t) < failTtlC then return false, { deduped_fail = true }, prevC.code or 0 end
end
reportedChestCompletedMap[key] = { t = nowC, ok = false, code = 0 }
self._PendingChestReportInFlight = (self._PendingChestReportInFlight or 0) + 1
local okPost, resPost, codePost = false, nil, 0
pcall(function()
okPost, resPost, codePost = self:_PostBossReportWithRetry({
action = "chest_completed",
jobId = jId,
placeId = game.PlaceId,
sea = currentSea,
bossType = bType,
chestsRemaining = 0,
nextSpawnSeconds = NEXT_BOSS_AFTER_CHEST_SEC,
nextSpawnEstimateSec = NEXT_BOSS_AFTER_CHEST_SEC,
nextSpawnTimestamp = math.floor(nextSpawnMsCh + 0.5),
isEstimate = isNextEstimate,
timerConfidence = isNextEstimate and "estimated" or "live_read",
user = (game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "Unknown",
account = (game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "Unknown"
}, true)
reportedChestCompletedMap[key] = { t = tick(), ok = (okPost == true), code = tonumber(codePost) or 0 }
scheduleNextBoss65m(true, true)
end)
self._PendingChestReportInFlight = math.max(0, (self._PendingChestReportInFlight or 1) - 1)
return okPost, resPost, codePost
end
function ApiClient:ReportInventory(payload)
return true, { disabled = true }, 200
end
function ApiClient:GetBossTarget(leadTime)
if not (self.BaseUrl and self.BaseUrl ~= "") then return false end
local accountName = (game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "ScoutBot"
local curJobId = tostring(game.JobId or "")
local endpoint = "/api/boss/target?leadTime=" .. tostring(leadTime or 120) .. "&account=" .. tostring(accountName) .. "&placeId=6381829480&excludeGS=1"
if curJobId ~= "" then
endpoint = endpoint .. "&currentJobId=" .. curJobId
end
return self:Get(endpoint)
end
function ApiClient:GetPoolServer(placeId, forceRefresh)
if not (self.BaseUrl and self.BaseUrl ~= "") then return false end
local targetPid = tonumber(placeId) or 6381829480
local nowT = tick()
local nowEpoch = ApiClient:GetNowEpoch()
if not forceRefresh and type(self._CachedPoolServer) == "table"
and self._CachedPoolServer.placeId == targetPid
and (nowT - (self._CachedPoolServerTick or 0)) < 10.0 then
return true, self._CachedPoolServer.data
end
local cachePath = "TestHubSaveKingLegacy/pool_servers_cache.json"
local lockPath = "TestHubSaveKingLegacy/pool_servers_cache.lock"
local staleData = nil
if not forceRefresh and safeIsFile(cachePath) then
local rawC = safeReadFile(cachePath)
if rawC and #rawC > 2 then
local okD, dec = pcall(HttpService.JSONDecode, HttpService, rawC)
if okD and type(dec) == "table" and tonumber(dec.placeId) == targetPid and type(dec.data) == "table" then
local ageC = nowEpoch - (tonumber(dec.fetchedAt) or 0)
if ageC >= -5 and ageC < 10 then
self._CachedPoolServer = { placeId = targetPid, data = dec.data }
self._CachedPoolServerTick = nowT
return true, dec.data
elseif ageC >= -5 and ageC < 30 then
staleData = dec.data
end
end
end
end
local myUidPool = tostring(tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0)
if not forceRefresh and safeIsFile(lockPath) then
local rawL = safeReadFile(lockPath) or ""
local lockOwnerP, lockTsStrP = rawL:match("^([^:]+):(%d+)$")
local lockTs = tonumber(lockTsStrP or rawL) or 0
if lockTs > 0 and lockOwnerP ~= myUidPool and (nowEpoch - lockTs) >= -2 and (nowEpoch - lockTs) < 3 then
if staleData then
self._CachedPoolServer = { placeId = targetPid, data = staleData }
self._CachedPoolServerTick = nowT - 7
return true, staleData
elseif type(self._CachedPoolServer) == "table" and self._CachedPoolServer.placeId == targetPid then
return true, self._CachedPoolServer.data
end
end
end
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(lockPath, myUidPool .. ":" .. tostring(nowEpoch))
end)
local accountName = (game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or "ScoutBot"
local curJobId = tostring(game.JobId or "")
local endpoint = "/api/servers/pool?placeId=" .. tostring(targetPid) .. "&account=" .. tostring(accountName)
if curJobId ~= "" then
endpoint = endpoint .. "&currentJobId=" .. curJobId
end
local ok, data = self:Get(endpoint)
if ok and type(data) == "table" and data.success then
self._CachedPoolServer = { placeId = targetPid, data = data }
self._CachedPoolServerTick = tick()
local toWritePool = { placeId = targetPid, fetchedAt = ApiClient:GetNowEpoch(), data = data }
task.spawn(function()
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(cachePath, HttpService:JSONEncode(toWritePool))
end)
end)
return true, data
end
if staleData then
return true, staleData
end
return ok, data
end
function ApiClient:HeartbeatActiveTab(state, syncWrite, targetJobOverride)
local myUidNum = tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0
if myUidNum <= 0 then return end
local myUid = tostring(myUidNum)
local jid = self:NormalizeJobId(targetJobOverride or game.JobId)
if #jid < 32 then return end
local activePath = "TestHubSaveKingLegacy/active_tabs.json"
local nowEpoch = ApiClient:GetNowEpoch()
if self._ActiveTabEnteredJob ~= jid or not self._ActiveTabEnteredEpoch then
self._ActiveTabEnteredJob = jid
self._ActiveTabEnteredEpoch = nowEpoch
end
local myEnteredTs = self._ActiveTabEnteredEpoch
local stateStr = tostring(state or "idle")
local function doWriteActive()
pcall(function()
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
local merged = {}
local canWrite = true
if safeIsFile(activePath) then
local function tryDecodeAct()
local okR, raw = pcall(safeReadFile, activePath)
if not okR or type(raw) ~= "string" or #raw < 2 then return nil end
local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
if okD and type(dec) == "table" then return dec end
return nil
end
local dec = tryDecodeAct()
if not dec then
task.wait(0.03)
dec = tryDecodeAct()
end
if dec then
self._ActiveTabReadFailCount = 0
for uidKey, rec in pairs(dec) do
if type(rec) == "table" and type(rec.jobId) == "string" and (nowEpoch - (tonumber(rec.ts) or 0)) <= 65 then
merged[tostring(uidKey)] = rec
if tostring(uidKey) == myUid and self:NormalizeJobId(rec.jobId) == jid then
local prevEnt = tonumber(rec.enteredTs) or myEnteredTs
if prevEnt < myEnteredTs then
myEnteredTs = prevEnt
self._ActiveTabEnteredEpoch = prevEnt
end
end
end
end
else
self._ActiveTabReadFailCount = (self._ActiveTabReadFailCount or 0) + 1
if self._ActiveTabReadFailCount < 3 then
canWrite = false
else
self._ActiveTabReadFailCount = 0
end
end
end
if not canWrite then return end
merged[myUid] = {
jobId = jid,
uid = myUidNum,
ts = nowEpoch,
enteredTs = myEnteredTs,
state = stateStr
}
safeWriteFile(activePath, HttpService:JSONEncode(merged))
if type(self._CachedOccupancy) == "table" then
local occC = self._CachedOccupancy
occC.liveUids = occC.liveUids or {}
occC.liveUids[jid] = occC.liveUids[jid] or {}
occC.liveUids[jid][myUid] = true
occC.liveEntries = occC.liveEntries or {}
occC.liveEntries[jid] = occC.liveEntries[jid] or {}
local foundMine = false
for _, ent in ipairs(occC.liveEntries[jid]) do
if type(ent) == "table" and (tostring(ent.uStr or "") == myUid or tonumber(ent.uid) == myUidNum) then
ent.ts = nowEpoch
ent.enteredTs = myEnteredTs
ent.state = stateStr
foundMine = true
break
end
end
if not foundMine then
table.insert(occC.liveEntries[jid], {
uid = myUidNum,
uStr = myUid,
enteredTs = myEnteredTs,
ts = nowEpoch,
state = stateStr
})
end
end
end)
end
if syncWrite then
doWriteActive()
else
task.spawn(doWriteActive)
end
end
function ApiClient:GetLocalServerOccupancy(forceRefresh, maxAgeSec)
local nowT = tick()
local ttlOcc = tonumber(maxAgeSec) or 1.5
if not forceRefresh and type(self._CachedOccupancy) == "table" and (nowT - (self._CachedOccupancyTick or 0)) < ttlOcc then
return self._CachedOccupancy
end
local claimPath = "TestHubSaveKingLegacy/claimed_jobs.json"
local activePath = "TestHubSaveKingLegacy/active_tabs.json"
local nowEpoch = ApiClient:GetNowEpoch()
local myUidNum = tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0
local myUid = tostring(myUidNum)
local function readJsonWithRetry(path)
if not safeIsFile(path) then return {}, false end
local function tryDec()
local okR, raw = pcall(safeReadFile, path)
if not okR or type(raw) ~= "string" or #raw < 2 then return nil end
local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
if okD and type(dec) == "table" then return dec end
return nil
end
local dec = tryDec()
if not dec and forceRefresh then
task.wait(0.04)
dec = tryDec()
end
if dec then return dec, false end
return nil, true
end
local activeDec, activeTear = readJsonWithRetry(activePath)
local claimDec, claimTear = readJsonWithRetry(claimPath)
if (activeTear or claimTear) and type(self._CachedOccupancy) == "table" then
return self._CachedOccupancy
end
local counts, uids = {}, {}
local liveCounts, liveUids, liveEntries = {}, {}, {}
local claimCounts, claimUids, pendingClaimCounts = {}, {}, {}
if type(activeDec) == "table" then
for uidKey, rec in pairs(activeDec) do
if type(rec) == "table" and type(rec.jobId) == "string" and (nowEpoch - (tonumber(rec.ts) or 0)) <= 65 then
local nJid = self:NormalizeJobId(rec.jobId)
local uStr = tostring(uidKey)
local uNum = tonumber(rec.uid) or tonumber(uidKey) or 0
if #nJid >= 32 then
liveEntries[nJid] = liveEntries[nJid] or {}
liveEntries[nJid][#liveEntries[nJid] + 1] = {
uid = uNum,
uStr = uStr,
enteredTs = tonumber(rec.enteredTs) or tonumber(rec.ts) or nowEpoch,
ts = tonumber(rec.ts) or nowEpoch,
state = tostring(rec.state or "idle")
}
liveUids[nJid] = liveUids[nJid] or {}
if not liveUids[nJid][uStr] then
liveUids[nJid][uStr] = true
if uStr ~= myUid then
liveCounts[nJid] = (liveCounts[nJid] or 0) + 1
uids[nJid] = uids[nJid] or {}
if not uids[nJid][uStr] then
uids[nJid][uStr] = true
counts[nJid] = (counts[nJid] or 0) + 1
end
end
end
end
end
end
end
if type(claimDec) == "table" then
for uidKey, rec in pairs(claimDec) do
if type(rec) == "table" and type(rec.jobId) == "string" and (nowEpoch - (tonumber(rec.ts) or 0)) <= 45 then
local nJid = self:NormalizeJobId(rec.jobId)
local uStr = tostring(uidKey)
if #nJid >= 32 then
claimUids[nJid] = claimUids[nJid] or {}
if not claimUids[nJid][uStr] then
claimUids[nJid][uStr] = true
if uStr ~= myUid then
claimCounts[nJid] = (claimCounts[nJid] or 0) + 1
if not (liveUids[nJid] and liveUids[nJid][uStr]) then
pendingClaimCounts[nJid] = (pendingClaimCounts[nJid] or 0) + 1
end
uids[nJid] = uids[nJid] or {}
if not uids[nJid][uStr] then
uids[nJid][uStr] = true
counts[nJid] = (counts[nJid] or 0) + 1
end
end
end
end
end
end
end
local occ = {
counts = counts,
uids = uids,
liveCounts = liveCounts,
liveUids = liveUids,
liveEntries = liveEntries,
claimCounts = claimCounts,
claimUids = claimUids,
pendingClaimCounts = pendingClaimCounts
}
self._CachedOccupancy = occ
self._CachedOccupancyTick = nowT
self._CachedClaimedJobs = pendingClaimCounts
self._CachedClaimedJobsTick = nowT
return occ
end
function ApiClient:GetClaimedJobs(forceRefresh)
local occ = self:GetLocalServerOccupancy(forceRefresh)
return (type(occ) == "table" and occ.pendingClaimCounts) or {}
end
function ApiClient:CheckLocalJoinSlot(jid, isBossPriority, maxLocalCap)
jid = self:NormalizeJobId(jid)
if #jid < 32 then return false, 99, 99 end
local cap = math.max(1, tonumber(maxLocalCap) or 1)
local needForceOcc = ((tick() - (tonumber(self._CachedOccupancyTick) or 0)) >= 0.35)
local occ = self:GetLocalServerOccupancy(needForceOcc)
local myUidNum = tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0
local myUid = tostring(myUidNum)
local liveOthers = (occ.liveCounts and tonumber(occ.liveCounts[jid])) or 0
local liveSet = (occ.liveUids and occ.liveUids[jid]) or {}
local claimSet = (occ.claimUids and occ.claimUids[jid]) or {}
local claimList = {}
local hasMe = false
for uStr, _ in pairs(claimSet) do
if not liveSet[uStr] or uStr == myUid then
claimList[#claimList + 1] = tonumber(uStr) or 0
if uStr == myUid then hasMe = true end
end
end
if not hasMe then
claimList[#claimList + 1] = myUidNum
end
table.sort(claimList, function(a, b) return a < b end)
local myClaimRank = #claimList
for i = 1, #claimList do
if claimList[i] == myUidNum then
myClaimRank = i
break
end
end
return ((liveOthers + myClaimRank) <= cap), liveOthers, myClaimRank
end
function ApiClient:GetMySeatedServerRank(jid, forceRefresh, maxAgeSec)
jid = self:NormalizeJobId(jid or game.JobId)
if #jid < 32 then return 1, 1 end
local occ = self:GetLocalServerOccupancy(forceRefresh, maxAgeSec or 8.0)
local entries = (occ and occ.liveEntries and occ.liveEntries[jid]) or {}
if #entries <= 1 then return 1, #entries end
local myUidNum = tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0
local sorted = {}
for i = 1, #entries do sorted[i] = entries[i] end
table.sort(sorted, function(a, b)
local ba = math.floor((tonumber(a.enteredTs) or 0) / 6)
local bb = math.floor((tonumber(b.enteredTs) or 0) / 6)
if ba ~= bb then
return ba < bb
end
return (tonumber(a.uid) or 0) < (tonumber(b.uid) or 0)
end)
for i = 1, #sorted do
if (tonumber(sorted[i].uid) or 0) == myUidNum then
return i, #sorted
end
end
return 1, #sorted
end
function ApiClient:ClaimJobId(jid, mode, syncWrite)
jid = self:NormalizeJobId(jid)
if #jid < 32 then return end
local claimPath = "TestHubSaveKingLegacy/claimed_jobs.json"
local nowEpoch = ApiClient:GetNowEpoch()
local myUidNum = tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0
local myUid = tostring(myUidNum)
local modeStr = tostring(mode or "scout")
self._LastMyClaimedJobId = jid
self._LastMyClaimedJobTick = tick()
local function doClaimWrite()
pcall(function()
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
local merged = {}
local canWrite = true
if safeIsFile(claimPath) then
local function tryDecodeClaim()
local okR, raw = pcall(safeReadFile, claimPath)
if not okR or type(raw) ~= "string" or #raw < 2 then return nil end
local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
if okD and type(dec) == "table" then return dec end
return nil
end
local dec = tryDecodeClaim()
if not dec then
task.wait(0.03)
dec = tryDecodeClaim()
end
if dec then
self._ClaimReadFailCount = 0
for uidKey, rec in pairs(dec) do
if type(rec) == "table" and type(rec.jobId) == "string" and (nowEpoch - (tonumber(rec.ts) or 0)) <= 45 then
merged[tostring(uidKey)] = rec
end
end
else
self._ClaimReadFailCount = (self._ClaimReadFailCount or 0) + 1
if self._ClaimReadFailCount < 3 then
canWrite = false
else
self._ClaimReadFailCount = 0
end
end
end
if not canWrite then return end
merged[myUid] = { jobId = jid, uid = myUidNum, ts = nowEpoch, mode = modeStr }
safeWriteFile(claimPath, HttpService:JSONEncode(merged))
self._LastClaimWriteJob = jid
self._LastClaimWriteTick = tick()
self._CachedOccupancyTick = 0
end)
end
if syncWrite then
doClaimWrite()
else
task.spawn(doClaimWrite)
end
end
function ApiClient:VerifyAndHealClaim(jid, mode)
jid = self:NormalizeJobId(jid)
if #jid < 32 then return end
local claimPath = "TestHubSaveKingLegacy/claimed_jobs.json"
local myUid = tostring(tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0)
local present = false
pcall(function()
if not safeIsFile(claimPath) then return end
local okR, raw = pcall(safeReadFile, claimPath)
if not (okR and type(raw) == "string" and #raw > 2) then return end
local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
if not (okD and type(dec) == "table") then return end
local mine = dec[myUid]
if type(mine) == "table" and self:NormalizeJobId(mine.jobId) == jid then
present = true
end
end)
if not present then
self:ClaimJobId(jid, mode, true)
end
end
function ApiClient:ReleaseClaimedJob(jid, syncWrite)
jid = self:NormalizeJobId(jid)
if #jid < 32 then return end
local claimPath = "TestHubSaveKingLegacy/claimed_jobs.json"
local nowEpoch = ApiClient:GetNowEpoch()
local myUid = tostring(tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0)
local myRelGen = _myBootGen
local function doRelease()
local tearRel = false
pcall(function()
if not safeIsFile(claimPath) then return end
local function tryDecodeRel()
local okR, raw = pcall(safeReadFile, claimPath)
if not (okR and type(raw) == "string" and #raw >= 2) then return nil end
local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
if okD and type(dec) == "table" then return dec end
return nil
end
local dec = tryDecodeRel()
if not dec then
task.wait(0.03)
dec = tryDecodeRel()
end
if not dec then
tearRel = true
return
end
local changed = false
local merged = {}
for uidKey, rec in pairs(dec) do
local uStr = tostring(uidKey)
if type(rec) == "table" and type(rec.jobId) == "string" and (nowEpoch - (tonumber(rec.ts) or 0)) <= 45 then
if uStr == myUid and self:NormalizeJobId(rec.jobId) == jid then
changed = true
else
merged[uStr] = rec
end
else
changed = true
end
end
if changed then
safeWriteFile(claimPath, HttpService:JSONEncode(merged))
self._CachedOccupancyTick = 0
end
end)
if tearRel then
task.delay(0.20, function()
if getgenv()._TestHubBootGen == myRelGen then
self:ReleaseClaimedJob(jid, false)
end
end)
end
end
if syncWrite then
doRelease()
else
task.spawn(doRelease)
end
end
function ApiClient:GetSharedFailedServers(forceRefresh)
local nowT = tick()
local nowEpoch = ApiClient:GetNowEpoch()
if not forceRefresh and self._SharedFailedCache and (nowT - (self._LastSharedFailedReadTick or 0)) < 2.5 then
return self._SharedFailedCache
end
local failPath = "TestHubSaveKingLegacy/failed_servers_shared.json"
local out = {}
local tearDetected = false
if safeIsFile(failPath) then
local function tryReadSharedFail()
local okR, raw = pcall(safeReadFile, failPath)
if not okR or type(raw) ~= "string" or #raw < 2 then return nil end
local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
if okD and type(dec) == "table" then return dec end
return nil
end
local dec = tryReadSharedFail()
if not dec and forceRefresh then
task.wait(0.04)
dec = tryReadSharedFail()
end
if dec then
for k, rec in pairs(dec) do
local nk = self:NormalizeJobId(k)
if #nk >= 32 and type(rec) == "table" then
local exp = tonumber(rec.exp) or 0
if exp > nowEpoch then
out[nk] = {
exp = exp,
reason = tostring(rec.reason or "Failure"),
strikes = tonumber(rec.strikes) or 1
}
end
end
end
else
tearDetected = true
end
end
if tearDetected and type(self._SharedFailedCache) == "table" then
for k, rec in pairs(self._SharedFailedCache) do
if type(rec) ~= "table" or (tonumber(rec.exp) or 0) <= nowEpoch then
self._SharedFailedCache[k] = nil
end
end
if not forceRefresh then
self._LastSharedFailedReadTick = nowT - 2.2
end
return self._SharedFailedCache
end
if type(self._SharedFailedCache) == "table" then
for k, rec in pairs(self._SharedFailedCache) do
if type(rec) == "table" and (tonumber(rec.exp) or 0) > nowEpoch then
local existing = out[k]
if not existing or (tonumber(rec.exp) or 0) > (tonumber(existing.exp) or 0) then
out[k] = rec
end
end
end
end
self._SharedFailedCache = out
self._LastSharedFailedReadTick = nowT
return out
end
function ApiClient:RecordSharedServerFailure(jid, reason, ttlSec, syncWrite)
jid = self:NormalizeJobId(jid)
if #jid < 32 then return end
local reasonStr = tostring(reason or "")
if reasonStr ~= "Error771" and reasonStr ~= "Error256" then
return
end
local nowEpoch = ApiClient:GetNowEpoch()
local function reasonRank(r)
local rl = tostring(r or ""):lower()
if rl == "gameended" or rl == "gamenotfound" or rl == "unauthorized" or rl == "restricted" or rl == "769" or rl == "shutdown" or rl == "kicked" then
return 3
elseif rl == "gamefull" then
return 1
end
return 2
end
self._SharedFailedCache = self._SharedFailedCache or {}
local prev = self._SharedFailedCache[jid]
local prevActive = (type(prev) == "table" and (tonumber(prev.exp) or 0) > nowEpoch)
local prevStrikes = (prevActive and tonumber(prev.strikes)) or 0
local newStrikes = prevStrikes + 1
local effectiveTtl = tonumber(ttlSec)
if reasonStr == "GameFull" then
effectiveTtl = (newStrikes >= 2) and 150 or (effectiveTtl or 90)
elseif reasonStr == "GameEnded" or reasonStr == "GameNotFound" then
effectiveTtl = effectiveTtl or 3600
elseif reasonStr == "Unauthorized" or reasonStr == "Restricted" then
effectiveTtl = effectiveTtl or 2700
elseif reasonStr == "769" then
effectiveTtl = effectiveTtl or 1800
else
effectiveTtl = effectiveTtl or 600
end
local newExp = nowEpoch + effectiveTtl
local prevExp = (prevActive and tonumber(prev.exp)) or 0
local finalExp = math.max(prevExp, newExp)
local finalReason = reasonStr
if prevActive and prev.reason and reasonRank(prev.reason) > reasonRank(reasonStr) then
finalReason = prev.reason
end
self._SharedFailedCache[jid] = {
exp = finalExp,
reason = finalReason,
strikes = newStrikes
}
if reasonStr ~= "GameFull" then
if type(self._CachedBossQueue) == "table" and type(self._CachedBossQueue.bosses) == "table" then
for i = #self._CachedBossQueue.bosses, 1, -1 do
local it = self._CachedBossQueue.bosses[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jid then
table.remove(self._CachedBossQueue.bosses, i)
end
end
end
if type(getgenv()._RankedPriorityBossPool) == "table" then
for i = #getgenv()._RankedPriorityBossPool, 1, -1 do
local it = getgenv()._RankedPriorityBossPool[i]
if type(it) == "table" and self:NormalizeJobId(it.jobId) == jid then
table.remove(getgenv()._RankedPriorityBossPool, i)
end
end
end
end
local failPath = "TestHubSaveKingLegacy/failed_servers_shared.json"
local myFailGen = _myBootGen
local function doWriteFailed()
local tearAbort = false
pcall(function()
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
local merged = {}
if safeIsFile(failPath) then
local function tryDecodeFailed()
local okR, raw = pcall(safeReadFile, failPath)
if not okR or type(raw) ~= "string" or #raw < 2 then return nil end
local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
if okD and type(dec) == "table" then return dec end
return nil
end
local dec = tryDecodeFailed()
if not dec then
task.wait(syncWrite and 0.04 or 0.08)
dec = tryDecodeFailed()
end
if dec then
self._FailedReadFailCount = 0
for k, rec in pairs(dec) do
local nk = self:NormalizeJobId(k)
if #nk >= 32 and type(rec) == "table" then
local exp = tonumber(rec.exp) or 0
if exp > nowEpoch and (not merged[nk] or exp > (merged[nk].exp or 0)) then
merged[nk] = {
exp = exp,
reason = tostring(rec.reason or "Failure"),
strikes = tonumber(rec.strikes) or 1
}
end
end
end
else
self._FailedReadFailCount = (self._FailedReadFailCount or 0) + 1
if self._FailedReadFailCount < 3 then
tearAbort = true
return
end
self._FailedReadFailCount = 0
end
end
local diskOnlyStrikes = (merged[jid] and tonumber(merged[jid].strikes)) or 0
if type(self._SharedFailedCache) == "table" then
for k, rec in pairs(self._SharedFailedCache) do
local nk = self:NormalizeJobId(k)
if #nk >= 32 and type(rec) == "table" then
local exp = tonumber(rec.exp) or 0
if exp > nowEpoch then
local dPrev = merged[nk]
if not dPrev then
merged[nk] = {
exp = exp,
reason = tostring(rec.reason or "Failure"),
strikes = tonumber(rec.strikes) or 1
}
else
local bestR = (reasonRank(rec.reason) >= reasonRank(dPrev.reason)) and tostring(rec.reason or dPrev.reason) or tostring(dPrev.reason)
merged[nk] = {
exp = math.max(exp, tonumber(dPrev.exp) or 0),
reason = bestR,
strikes = math.max(tonumber(rec.strikes) or 1, tonumber(dPrev.strikes) or 1)
}
end
end
end
end
end
local diskPrev = merged[jid]
local mergedStrikes = math.max(newStrikes, (diskOnlyStrikes > 0) and (diskOnlyStrikes + 1) or 0)
local mergedTtl = effectiveTtl
if reasonStr == "GameFull" and mergedStrikes >= 2 then
mergedTtl = math.max(effectiveTtl, 150)
end
local mergedReason = finalReason
if diskPrev and diskPrev.reason and reasonRank(diskPrev.reason) > reasonRank(mergedReason) then
mergedReason = diskPrev.reason
end
merged[jid] = {
exp = math.max(finalExp, (diskPrev and tonumber(diskPrev.exp) or 0), nowEpoch + mergedTtl),
reason = mergedReason,
strikes = mergedStrikes
}
local longList, shortList = {}, {}
for k, v in pairs(merged) do
if k ~= jid then
if ((tonumber(v.exp) or 0) - nowEpoch) > 300 then
longList[#longList + 1] = { k = k, v = v }
else
shortList[#shortList + 1] = { k = k, v = v }
end
end
end
if (#longList + #shortList + 1) > 600 then
local sortExpDesc = function(a, b) return (tonumber(a.v.exp) or 0) > (tonumber(b.v.exp) or 0) end
table.sort(longList, sortExpDesc)
table.sort(shortList, sortExpDesc)
local capped = { [jid] = merged[jid] }
local keepShort = math.min(150, #shortList)
for i = 1, keepShort do capped[shortList[i].k] = shortList[i].v end
local keepLong = math.min(450, 599 - keepShort, #longList)
for i = 1, keepLong do capped[longList[i].k] = longList[i].v end
merged = capped
end
safeWriteFile(failPath, HttpService:JSONEncode(merged))
end)
if tearAbort and not self._SharedFailRetryScheduled then
self._SharedFailRetryScheduled = true
task.delay(0.30, function()
self._SharedFailRetryScheduled = false
if getgenv()._TestHubBootGen == myFailGen then
doWriteFailed()
end
end)
end
end
if syncWrite then
doWriteFailed()
else
task.spawn(doWriteFailed)
end
end
function ApiClient:GetBossQueue(forceRefresh)
if not (self.BaseUrl and self.BaseUrl ~= "") then return false end
local nowT = tick()
if not forceRefresh and self._CachedBossQueue and (nowT - (self._LastBossQueueFetchTick or 0)) < 0.75 then
return true, self._CachedBossQueue, 200
end
local cachePath = "TestHubSaveKingLegacy/boss_queue_cache.json"
local lockPath = "TestHubSaveKingLegacy/boss_queue_cache.lock"
local nowMs = self:GetNowEpochMs()
local nowEpoch = math.floor(nowMs / 1000)
local myUid = tostring((game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0)
local function readDiskQueue(maxAgeSec)
if not safeIsFile(cachePath) then return nil, 0, 0 end
local okDisk, rawDisk = pcall(safeReadFile, cachePath)
if okDisk and type(rawDisk) == "string" and #rawDisk > 20 then
local okDec, parsed = pcall(HttpService.JSONDecode, HttpService, rawDisk)
if okDec and type(parsed) == "table" and type(parsed.data) == "table" then
local tsMs = tonumber(parsed.tsMs) or ((tonumber(parsed.ts) or 0) * 1000)
if tsMs > 0 and (nowMs - tsMs) < (maxAgeSec * 1000) then
if type(parsed.etag) == "string" and parsed.etag ~= "" then
self._BossQueueEtag = parsed.etag
end
return parsed.data, math.floor(tsMs / 1000), tsMs
end
end
end
return nil, 0, 0
end
local function syncRemoteActiveBots(qData)
if type(qData) ~= "table" then return end
local list = qData.activeBots
if type(list) ~= "table" then return end
local myAccLowD = tostring((game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or ""):lower()
local mapD = {}
local nowEpD = self:GetNowEpoch()
for _, bot in ipairs(list) do
if type(bot) == "table" then
local bJidD = self:NormalizeJobId(bot.jobId)
local bAccD = tostring(bot.account or bot.user or ""):lower()
if #bJidD >= 32 and (bAccD == "" or bAccD ~= myAccLowD) then
local lsD = self:ParseEpochSeconds(bot.lastSeen or bot.updatedAt or bot.ts)
if lsD > 0 and (nowEpD - lsD) <= 90 then
mapD[bJidD] = (mapD[bJidD] or 0) + 1
end
end
end
end
self._LastActiveBotsByJob = mapD
end
if not forceRefresh then
local freshData, freshTs, freshTsMs = readDiskQueue(0.5)
if freshData then
syncRemoteActiveBots(freshData)
self._CachedBossQueue = freshData
self._LastBossQueueFetchTick = nowT - math.max(0, (nowMs - freshTsMs) / 1000)
self._LastBossQueueEpoch = freshTs
return true, freshData, 200
end
end
local otherHoldingLock = false
if safeIsFile(lockPath) then
local okL, rawL = pcall(safeReadFile, lockPath)
if okL and type(rawL) == "string" and #rawL > 2 then
local okDL, decL = pcall(HttpService.JSONDecode, HttpService, rawL)
local lockTsMs = (okDL and type(decL) == "table") and (tonumber(decL.tsMs) or ((tonumber(decL.ts) or 0) * 1000)) or 0
if okDL and type(decL) == "table" and tostring(decL.owner or "") ~= myUid and lockTsMs > 0 and (nowMs - lockTsMs) < 1000 then
otherHoldingLock = true
end
end
end
if otherHoldingLock then
local staleData, staleTs = readDiskQueue(8)
if staleData then
syncRemoteActiveBots(staleData)
self._CachedBossQueue = staleData
self._LastBossQueueFetchTick = tick() - 1.5
self._LastBossQueueEpoch = staleTs
return true, staleData, 200
end
local uidJitter = ((tonumber(myUid) or 0) % 7) * 0.02
for _ = 1, 3 do
task.wait(0.15 + uidJitter)
uidJitter = 0
nowMs = self:GetNowEpochMs()
nowEpoch = math.floor(nowMs / 1000)
local retryData, retryTs = readDiskQueue(5)
if retryData then
syncRemoteActiveBots(retryData)
self._CachedBossQueue = retryData
self._LastBossQueueFetchTick = tick() - 1.5
self._LastBossQueueEpoch = retryTs
return true, retryData, 200
end
end
local lateStale, lateTs = readDiskQueue(8)
if lateStale then
syncRemoteActiveBots(lateStale)
self._CachedBossQueue = lateStale
self._LastBossQueueFetchTick = tick() - 1.5
self._LastBossQueueEpoch = lateTs
return true, lateStale, 200
end
end
pcall(function()
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
safeWriteFile(lockPath, HttpService:JSONEncode({ owner = myUid, ts = nowEpoch, tsMs = nowMs }))
end)
local qHeaders = { ["Cache-Control"] = "no-cache" }
if type(self._CachedBossQueue) == "table" and type(self._BossQueueEtag) == "string" and self._BossQueueEtag ~= "" then
qHeaders["If-None-Match"] = self._BossQueueEtag
end
local ok, res, code, qEtag = self:Get("/api/boss/queue?placeId=6381829480&excludeGS=1&compact=1&maxSec=480", qHeaders)
if code == 304 and type(self._CachedBossQueue) == "table" then
local ms304 = self:GetNowEpochMs()
local ep304 = math.floor(ms304 / 1000)
if type(qEtag) == "string" and qEtag ~= "" then
self._BossQueueEtag = qEtag
end
self._LastBossQueueFetchTick = tick()
self._LastBossQueueEpoch = ep304
pcall(safeWriteFile, cachePath, HttpService:JSONEncode({ ts = ep304, tsMs = ms304, data = self._CachedBossQueue, etag = self._BossQueueEtag }))
return true, self._CachedBossQueue, 304
end
if ok and type(res) == "table" then
if type(qEtag) == "string" and qEtag ~= "" then
self._BossQueueEtag = qEtag
end
local fetchedMsQ = self:GetNowEpochMs()
local fetchedEpoch = math.floor(fetchedMsQ / 1000)
local trimmed = { bosses = {}, activeBots = {}, rejectedJobs = {} }
local activeBotSet = {}
local remoteBotsByJobQ = {}
local myAccLowQ = tostring((game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or ""):lower()
local rawBots = res.activeBots or res.bots or (type(res.data) == "table" and res.data.activeBots)
if type(rawBots) == "table" then
for _, bot in ipairs(rawBots) do
if type(bot) == "table" then
local bJid = self:NormalizeJobId(bot.jobId)
local bAccLow = tostring(bot.account or bot.user or ""):lower()
if #bJid >= 32 and (bAccLow == "" or bAccLow ~= myAccLowQ) then
local ls = self:ParseEpochSeconds(bot.lastSeen or bot.updatedAt or bot.ts)
if ls > 0 and (fetchedEpoch - ls) <= 90 then
table.insert(trimmed.activeBots, { jobId = bJid, lastSeen = ls, account = bAccLow })
remoteBotsByJobQ[bJid] = (remoteBotsByJobQ[bJid] or 0) + 1
if ls > (activeBotSet[bJid] or 0) then
activeBotSet[bJid] = ls
end
end
end
end
end
end
self._LastActiveBotsByJob = remoteBotsByJobQ
local rawBosses = res.bosses or res.queue or res.servers or (type(res.data) == "table" and (res.data.bosses or res.data.queue or res.data.servers)) or res.data or (res[1] and res) or {}
local hdSkEntries = {}
if type(rawBosses) == "table" then
for _, item in ipairs(rawBosses) do
if type(item) == "table" then
local jid = self:NormalizeJobId(item.jobId)
if #jid >= 32 and jid:match("^[0-9a-f%-]+$") then
local pid = tonumber(item.placeId) or 6381829480
if pid == 6381829480 then
local btRaw = tostring(item.bossType or "")
local normBtQ = getgenv()._NormalizeSeaBossName(btRaw)
local isHydra = (normBtQ == "Hydra")
local isSK = (normBtQ == "Sea King")
if isHydra or isSK then
local stRaw = tostring(item.state or item.status or "")
local stLow = stRaw:lower()
local actLow = tostring(item.action or ""):lower()
local isChestState = (stLow == "chest_available" or stLow == "chest" or stLow == "chests" or stLow == "loot" or stLow == "lootable" or stLow == "chest_ready" or stLow == "dropped" or actLow == "harvest_chests")
local rawChNum = tonumber(item.chestsRemaining or item.chestsLeft or item.chestCount or item.unopenedChests)
local chRem
if rawChNum ~= nil then
chRem = math.max(0, math.floor(rawChNum))
else
chRem = (item.hasChest == true or item.hasChests == true or isChestState) and 1 or 0
end
local isTerminalBadState = (stLow == "cooldown" or stLow == "ended" or stLow == "removed" or stLow == "cleared" or stLow == "expired" or stLow == "completed" or stLow == "blacklisted" or stLow == "blocked" or stLow == "banned" or stLow == "full" or stLow == "shutdown" or stLow == "closed" or stLow == "crashed")
local isDeadBossState = (stLow == "defeated" or stLow == "killed" or stLow == "dead")
local isBadState = isTerminalBadState or (isDeadBossState and chRem == 0 and (not isChestState)) or (isChestState and chRem == 0)
local isExpAlive = (stLow == "alive" or stLow == "spawned" or stLow == "unleashed" or stLow == "active")
local isChestOnly = (not isBadState) and (not isExpAlive) and (chRem > 0)
local waveNum = tonumber(item.wave) or 1
local rawSec = tonumber(item.secondsLeft or item.secondsUntilSpawn or item.secondsRemaining or item.remainingSeconds)
local pCnt = tonumber(item.playerCount or item.players or item.playing) or 4
local maxP = tonumber(item.maxPlayers or item.MaxPlayers) or 12
local lu = self:ParseEpochSeconds(item.lastUpdated or item.reportedAt)
local repAge = (lu > 0) and math.max(0, fetchedEpoch - lu) or 9999
local remoteBotCntQ = remoteBotsByJobQ[jid] or 0
local hasActiveBot = (remoteBotCntQ > 0)
local coopCapQ = (isHydra or item.isConfirmedHydra == true) and 210 or 150
local allowCoopQ = (not isChestOnly) and (pCnt <= 7) and (isExpAlive or (rawSec ~= nil and rawSec <= coopCapQ))
local secRangeOk = isChestOnly or ((rawSec ~= nil or isExpAlive) and (rawSec == nil or (rawSec >= -240 and rawSec <= 480)))
local allowFullAnyQ = (not isBadState) and secRangeOk and (pCnt == maxP)
if isBadState then
trimmed.rejectedJobs[jid] = "dead"
elseif pCnt >= maxP and not allowFullAnyQ then
trimmed.rejectedJobs[jid] = "full"
end
local keepFresh
if isChestOnly then
keepFresh = (waveNum <= 1) and ((lu > 0 and repAge <= 180) or (lu == 0 and hasActiveBot))
elseif isExpAlive or (rawSec ~= nil and rawSec <= 0) then
keepFresh = (waveNum <= 1) and ((lu > 0 and repAge <= 180) or hasActiveBot)
else
keepFresh = (waveNum <= 1) and (lu > 0 and repAge <= 4200)
end
if (not isBadState)
and waveNum <= 1
and (remoteBotCntQ < 8)
and secRangeOk
and pCnt >= 1 and pCnt <= maxP
and keepFresh then
local dCnt = tonumber(item.dispatchedCount) or (type(item.dispatchedAccounts) == "table" and #item.dispatchedAccounts) or 0
local isHydraPromoted = isHydra or (isSK and item.isConfirmedHydra == true)
local btNorm = isHydraPromoted and "Hydra" or "Sea King"
local secVal = isChestOnly and 0 or (rawSec or 0)
local rawSpTs = tonumber(item.spawnAtMs or item.spawnTimestamp or item.spawnAtEpoch) or 0
local spawnMsQ = 0
if not isChestOnly then
if rawSpTs > 1e11 then
spawnMsQ = math.floor(rawSpTs + 0.5)
elseif rawSpTs > 0 then
spawnMsQ = math.floor(rawSpTs * 1000 + 0.5)
else
spawnMsQ = math.floor(fetchedMsQ + secVal * 1000 + 0.5)
end
end
local spawnEpQ = (spawnMsQ > 0) and math.floor(spawnMsQ / 1000) or 0
local entry = {
jobId = jid,
bossType = btNorm,
secondsLeft = secVal,
playerCount = pCnt,
lastUpdated = lu,
state = isChestOnly and "chest_available" or stRaw,
dispatchedCount = dCnt
}
if spawnEpQ > 0 then entry.spawnAtEpoch = spawnEpQ end
if spawnMsQ > 0 then entry.spawnAtMs = spawnMsQ end
if pid ~= 6381829480 then entry.placeId = pid end
if maxP ~= 12 then entry.maxPlayers = maxP end
if waveNum ~= 1 then entry.wave = waveNum end
if item.isConfirmedHydra == true then entry.isConfirmedHydra = true end
if isChestOnly then
entry.chestsRemaining = chRem
if actLow ~= "" then entry.action = item.action end
elseif chRem > 0 then
entry.chestsRemaining = chRem
end
local isConfHd = (item.isConfirmedHydra == true)
local classScore = isConfHd and -300 or (isHydra and -150 or 0)
local isOpenRoom = (pCnt <= 8)
local stateScore
if isChestOnly then
stateScore = isOpenRoom and 100 or 250
elseif (not isExpAlive) and secVal > 0 and secVal <= 90 then
stateScore = isOpenRoom and -1400 or -1000
elseif isExpAlive or secVal <= 0 then
stateScore = isOpenRoom and -900 or -500
elseif secVal <= 180 then
stateScore = isOpenRoom and -400 or 0
else
stateScore = 300
end
local freshScore = ((lu > 0 and repAge <= 300) and 0)
or ((lu > 0 and repAge <= 600) and 150)
or ((lu > 0 and repAge <= 900) and 350)
or 1500
local waveScore = (waveNum == 1 and 0) or 900
local botPopPenalty = (remoteBotCntQ * 180) + (pCnt >= 10 and 240 or 0)
local retentionScore = classScore + stateScore + freshScore + waveScore + botPopPenalty
table.insert(hdSkEntries, { score = retentionScore, sec = secVal, entry = entry })
end
end
end
end
end
end
end
local function sortBucket(a, b)
if a.score ~= b.score then return a.score < b.score end
return a.sec < b.sec
end
table.sort(hdSkEntries, sortBucket)
local keptHdSk = math.min(150, #hdSkEntries)
for i = 1, keptHdSk do
table.insert(trimmed.bosses, hdSkEntries[i].entry)
end
self._CachedBossQueue = trimmed
self._LastBossQueueFetchTick = tick()
self._LastBossQueueEpoch = fetchedEpoch
pcall(function()
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
safeWriteFile(cachePath, HttpService:JSONEncode({ ts = fetchedEpoch, tsMs = fetchedMsQ, data = trimmed, etag = self._BossQueueEtag }))
end)
return ok, trimmed, code
end
local fbData, fbTs = readDiskQueue(12)
if fbData then
self._CachedBossQueue = fbData
self._LastBossQueueFetchTick = tick() - 3
self._LastBossQueueEpoch = fbTs
return true, fbData, 200
end
return ok, res, code
end
ApiClient:LoadConfig()
do
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if game.PlaceId ~= 6381829480 then return end
local jidEarly = tostring(game.JobId or "")
if #jidEarly < 32 then return end
local repEarly = game:GetService("ReplicatedStorage")
local function parsePositiveCd(txt)
if type(txt) ~= "string" or txt == "" then return nil end
local clean = txt:gsub("^%[.-%]%s*", ""):gsub("^%s*(.-)%s*$", "%1")
local h, m, s = clean:match("^(%d%d?):(%d%d):(%d%d)$")
if h and m and s then
local nh, nm, ns = tonumber(h), tonumber(m), tonumber(s)
if nh and nm and ns and nh <= 4 and nm < 60 and ns < 60 then
local tot = nh * 3600 + nm * 60 + ns
return (tot >= 1 and tot <= 14400) and tot or nil
end
end
local m2, s2 = clean:match("^(%d%d?):(%d%d)$")
if m2 and s2 then
local nm2, ns2 = tonumber(m2), tonumber(s2)
if nm2 and ns2 and nm2 < 60 and ns2 < 60 then
local tot = nm2 * 60 + ns2
return (tot >= 1 and tot <= 14400) and tot or nil
end
end
return nil
end
local function hasBossIslandEarly()
local islF = workspace:FindFirstChild("Island")
if not islF then return false end
for _, n in ipairs({"Sea King Thunder", "Sea King Water", "Sea King Lava", "DragonLocation", "SeaDragonLocation", "Legacy Island1", "Legacy Island2", "Legacy Island3", "Legacy Island4", "Legacy Island5", "Legacy Island 1", "Legacy Island 2", "Legacy Island 3", "Legacy Island 4", "Legacy Island 5"}) do
if islF:FindFirstChild(n) then return true end
end
return false
end
local sentSmEarly = false
local tStartEarly = tick()
local earlyConns = {}
local function disconnectEarlyConns()
for i = 1, #earlyConns do
pcall(function() earlyConns[i]:Disconnect() end)
end
earlyConns = {}
end
local function tryPushEarly()
if sentSmEarly or getgenv()._TestHubBootGen ~= _myBootGen then return end
local areasEarly = workspace:FindFirstChild("Areas")
local smRawE = repEarly:GetAttribute("SeaMonsterSpawnText")
local smSecE = parsePositiveCd(smRawE)
local hdAttrEarly = repEarly:GetAttribute("Hydra")
local isHdE = (hdAttrEarly == true)
local smRawCleanE = (type(smRawE) == "string") and smRawE:gsub("^%s*(.-)%s*$", "%1") or ""
if (smRawCleanE == "") and not smSecE and areasEarly and (not hasBossIslandEarly()) then
local areaOrderE = (hdAttrEarly == true) and {"HydraIslandArea"} or ((hdAttrEarly == false) and {"LegacyIslandArea"} or {"LegacyIslandArea", "HydraIslandArea"})
for _, aNameE in ipairs(areaOrderE) do
local aObjE = areasEarly:FindFirstChild(aNameE)
local aTxtE = aObjE and aObjE:GetAttribute("Text")
local parsedAE = parsePositiveCd(aTxtE)
if parsedAE then
smSecE = parsedAE
if aNameE == "HydraIslandArea" and type(aTxtE) == "string" and aTxtE:upper():find("HYDRA", 1, true) ~= nil then
isHdE = true
end
break
end
end
end
if smSecE and smSecE > 0 then
sentSmEarly = true
disconnectEarlyConns()
local bTypeE = isHdE and "Hydra" or "Sea King"
local confEarly = nil
if isHdE then
confEarly = true
elseif hdAttrEarly == false then
confEarly = false
end
if smSecE > 0 and ApiClient then
local normEarlyJid = ApiClient:NormalizeJobId(jidEarly)
local wasFalseBoss = false
local wasDriftOver120 = false
pcall(function()
local qC = ApiClient._CachedBossQueue
local qList = (type(qC) == "table" and (qC.bosses or qC.queue)) or nil
if type(qList) ~= "table" and safeIsFile("TestHubSaveKingLegacy/boss_queue_cache.json") then
local rawQDisk = safeReadFile("TestHubSaveKingLegacy/boss_queue_cache.json")
if type(rawQDisk) == "string" and #rawQDisk > 10 then
local okDecQ, decQ = pcall(HttpService.JSONDecode, HttpService, rawQDisk)
if okDecQ and type(decQ) == "table" then
local qBody = (type(decQ.data) == "table" and decQ.data) or decQ
qList = qBody.bosses or qBody.queue
end
end
end
if type(qList) == "table" then
local nowEpM5 = (type(ApiClient.GetNowEpoch) == "function") and ApiClient:GetNowEpoch() or math.floor(workspace:GetServerTimeNow())
for _, qi in ipairs(qList) do
if type(qi) == "table" and ApiClient:NormalizeJobId(qi.jobId) == normEarlyJid then
local qSpEp = tonumber(qi.spawnAtEpoch or qi.spawnTimestamp) or 0
if qSpEp > 1e11 then qSpEp = math.floor(qSpEp / 1000) end
local qSec = (qSpEp > 0) and (qSpEp - nowEpM5) or tonumber(qi.secondsLeft or qi.secondsRemaining)
local qSt = tostring(qi.state or qi.status or ""):lower()
if qSec ~= nil and math.abs(smSecE - qSec) > 120 then
wasDriftOver120 = true
end
if smSecE > 180 and ((qSec ~= nil and qSec <= 120) or qSt == "alive" or qSt == "spawned" or qSt == "imminent" or qSt == "chest_available") then
wasFalseBoss = true
break
end
end
end
end
end)
if wasDriftOver120 or wasFalseBoss then
if type(ApiClient._LastReportSpawnByKey) == "table" then
ApiClient._LastReportSpawnByKey[jidEarly .. "|Hydra"] = nil
ApiClient._LastReportSpawnByKey[jidEarly .. "|Sea King"] = nil
end
if type(ApiClient._InFlightReportByKey) == "table" then
ApiClient._InFlightReportByKey[jidEarly .. "|Hydra"] = nil
ApiClient._InFlightReportByKey[jidEarly .. "|Sea King"] = nil
end
end
if wasFalseBoss then
if type(ApiClient._PatchLocalQueueCache) == "function" then
ApiClient:_PatchLocalQueueCache(normEarlyJid, "remove")
end
end
end
getgenv()._HasReportedCurrentServer = true
ApiClient:PushServerAndBossParallel(jidEarly, {
bossType = bTypeE,
secondsRemaining = smSecE,
gateNumber = "N/A",
sea = 2,
isConfirmedHydra = confEarly
}, {
reportVisited = false,
placeId = game.PlaceId,
forceEntry = true,
onDone = function(okC, okP)
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not (okC and okP == true) then
getgenv()._HasReportedCurrentServer = false
end
end
})
end
end
pcall(function()
table.insert(earlyConns, repEarly:GetAttributeChangedSignal("SeaMonsterSpawnText"):Connect(tryPushEarly))
table.insert(earlyConns, repEarly:GetAttributeChangedSignal("Hydra"):Connect(tryPushEarly))
end)
while getgenv()._TestHubBootGen == _myBootGen and (not sentSmEarly) and (tick() - tStartEarly) < 3.5 do
tryPushEarly()
if sentSmEarly then break end
task.wait(0.15)
end
disconnectEarlyConns()
end)
end
ApiClient:InitVisitedServers()
if _bootJobId ~= "" then
local normBootJid = ApiClient:NormalizeJobId(_bootJobId)
local myUidBoot = tostring(tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0)
local occBoot = ApiClient:GetLocalServerOccupancy(true)
local alreadySeatedBoot = (occBoot and occBoot.liveUids and occBoot.liveUids[normBootJid] and occBoot.liveUids[normBootJid][myUidBoot] == true) or false
local sFailBoot = ApiClient:GetSharedFailedServers(true)
local sfRecBoot = (type(sFailBoot) == "table" and sFailBoot[normBootJid]) or nil
local sfDead771_256Boot = (type(sfRecBoot) == "table" and (tostring(sfRecBoot.reason or "") == "Error771" or tostring(sfRecBoot.reason or "") == "Error256"))
getgenv()._BootLandedBlacklisted = sfDead771_256Boot
ApiClient:SaveVisitedServer(normBootJid, false)
ApiClient:HeartbeatActiveTab("idle", true, normBootJid)
if type(ApiClient.PromotePendingHydraChestIfLanded) == "function" then
ApiClient:PromotePendingHydraChestIfLanded(_bootJobId)
end
if type(ApiClient._HydraFloatingChestsCache) == "table" and type(ApiClient._HydraFloatingChestsCache.floating) == "table" then
for _, fItemB in ipairs(ApiClient._HydraFloatingChestsCache.floating) do
if type(fItemB) == "table" and tostring(fItemB.status or "floating"):lower() ~= "sunk" and ApiClient:NormalizeJobId(fItemB.jobId) == normBootJid then
local bSinkRaw = tonumber(fItemB.sinkAt) or 0
local bSinkSec = (bSinkRaw > 1e11) and math.floor(bSinkRaw / 1000) or bSinkRaw
ApiClient:MarkHydraChestVisitedByAccount(_bootJobId, bSinkSec, true)
break
end
end
end
end
task.spawn(function()
local myHbGen = _myBootGen
local hbUid = tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0
while getgenv()._TestHubBootGen == myHbGen do
task.wait(20 + (hbUid % 7))
if getgenv()._TestHubBootGen ~= myHbGen then break end
local stHb = (getgenv()._IsLootingChests and "loot")
or (getgenv()._InBossCombat and "combat")
or ((type(getgenv()._IsSeaMonsterHoldActive) == "function" and getgenv()._IsSeaMonsterHoldActive()) and "hold")
or "idle"
ApiClient:HeartbeatActiveTab(stHb, false)
end
end)
pcall(function()
getgenv().ApiClient = ApiClient
end)
local _origGetHui = nil
pcall(function()
local g = (type(getgenv) == "function" and getgenv()) or nil
if g and type(g._TestHubOrigGetHui) == "function" then
_origGetHui = g._TestHubOrigGetHui
elseif type(gethui) == "function" and (not g or gethui ~= g._TestHubSafeHUI) then
_origGetHui = gethui
if g then g._TestHubOrigGetHui = _origGetHui end
end
end)
local _inGetSafeHUI = false
local function getSafeHUI()
if not _inGetSafeHUI and type(_origGetHui) == "function" then
_inGetSafeHUI = true
local ok, res = pcall(_origGetHui)
_inGetSafeHUI = false
if ok and res then return res end
end
local coreOk, core = pcall(function()
return game:GetService("CoreGui")
end)
if coreOk and core then return core end
local lp = game:GetService("Players").LocalPlayer
return (lp and lp:WaitForChild("PlayerGui", 5)) or game:GetService("CoreGui")
end
pcall(function()
local g = getgenv()
g._TestHubSafeHUI = getSafeHUI
g.gethui = getSafeHUI
end)
local gethui = getSafeHUI
pcall(function()
local containers = {}
local hui = getSafeHUI()
if hui then table.insert(containers, hui) end
local okCg, cg = pcall(function() return game:GetService("CoreGui") end)
if okCg and cg and cg ~= hui then table.insert(containers, cg) end
for _, container in ipairs(containers) do
for _, child in ipairs(container:GetChildren()) do
if child.Name == "Orion" or child.Name == "TestHubMiniHud" or child.Name == "TestHubLabelV2" or child.Name == "ToggleUi" or child.Name == "BerusItemPanel" or child.Name == "TestHubBossTimerHud" or child.Name == "TestHubNotifHud" or child.Name == "TestHubUnifiedHud" then
pcall(function() child:Destroy() end)
end
end
end
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
if pg then
for _, uiName in ipairs({"ToggleUi", "TestHubMiniHud", "TestHubLabelV2", "NotificationGui", "BerusItemPanel", "TestHubBossTimerHud", "TestHubNotifHud", "TestHubUnifiedHud"}) do
local oldUi = pg:FindFirstChild(uiName)
if oldUi then
pcall(function() oldUi:Destroy() end)
end
end
end
end)
pcall(function()
local VirtualUser = game:GetService("VirtualUser")
trackConnection("AntiIdle", game:GetService("Players").LocalPlayer.Idled:Connect(function()
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new(0, 0))
end)
end))
end)
local userid = lplr.UserId
local RunService = game:GetService("RunService")
local FPS = 0
local HTTP = HttpService
local function getISOTime()
local ep = (ApiClient and type(ApiClient.GetNowEpoch) == "function") and ApiClient:GetNowEpoch() or math.floor(workspace:GetServerTimeNow())
return os.date("!%Y-%m-%dT%H:%M:%S.000Z", ep)
end
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local th = {}
do
local cachedSamaUri = nil
local cachedBgUri = nil
local function _resolveBerusSamaAsset()
if cachedSamaUri and cachedSamaUri ~= "" then return cachedSamaUri end
local assetFn = (type(getcustomasset) == "function" and getcustomasset)
or (type(getsynasset) == "function" and getsynasset)
if assetFn then
for _, p in ipairs({"TestHubSaveKingLegacy/berus_sama.png", "TestHubSaveKingLegacy/berus_sama.jpg", "berus_sama.png"}) do
if safeIsFile(p) then
local ok, uri = pcall(assetFn, p)
if ok and type(uri) == "string" and uri ~= "" then
cachedSamaUri = uri
return uri
end
end
end
end
return ""
end
local function _resolveBerusItemBgAsset()
if cachedBgUri and cachedBgUri ~= "" then return cachedBgUri end
local assetFn = (type(getcustomasset) == "function" and getcustomasset)
or (type(getsynasset) == "function" and getsynasset)
if assetFn then
for _, p in ipairs({
"TestHubSaveKingLegacy/berus_item_bg.png",
"TestHubSaveKingLegacy/berus_item_bg.jpg",
"berus_item_bg.png",
"TestHubSaveKingLegacy/berus_sama.png",
"TestHubSaveKingLegacy/berus_sama.jpg"
}) do
if safeIsFile(p) then
local ok, uri = pcall(assetFn, p)
if ok and type(uri) == "string" and uri ~= "" then
cachedBgUri = uri
return uri
end
end
end
end
local fallback = _resolveBerusSamaAsset()
if fallback ~= "" then cachedBgUri = fallback end
return fallback
end
getgenv()._GetBerusSamaAsset = _resolveBerusSamaAsset
getgenv()._GetBerusItemBgAsset = _resolveBerusItemBgAsset
local function showBerusNotif(title, body, duration, kind)
duration = math.clamp(tonumber(duration) or 3.0, 0.5, 3.5)
kind = tostring(kind or "chest"):lower()
local accent = Color3.fromRGB(250, 204, 21)
if kind == "hydra" then
accent = Color3.fromRGB(52, 211, 153)
elseif kind == "seaking" then
accent = Color3.fromRGB(163, 230, 53)
elseif kind == "error" or kind == "warn" then
accent = Color3.fromRGB(239, 68, 68)
elseif kind == "info" or kind == "boss" then
accent = Color3.fromRGB(251, 146, 60)
end
local tStr = tostring(title or "")
local bStr = tostring(body or "")
local msg = (bStr ~= "" and tStr ~= "") and (tStr .. " • " .. bStr) or (tStr ~= "" and tStr or bStr)
if msg ~= "" then
getgenv()._UnifiedToastText = msg
getgenv()._UnifiedToastColor = accent
getgenv()._UnifiedToastUntil = tick() + duration
if type(getgenv()._UpdateUnifiedStatusLine) == "function" then
pcall(getgenv()._UpdateUnifiedStatusLine)
end
end
end
getgenv().ShowBerusNotif = showBerusNotif
function th.New() end
end
local function formatNumber(value)
value = tonumber(value) or 0
if value >= 1e9 then
return string.format("%.1fB", value / 1e9)
elseif value >= 1e6 then
return string.format("%.1fM", value / 1e6)
elseif value >= 1e3 then
return string.format("%.1fK", value / 1e3)
else
return tostring(value)
end
end
getgenv().start = true
task.spawn(function()
local player = game.Players.LocalPlayer
local startTime = tick()
while getgenv().start and getgenv()._TestHubBootGen == _myBootGen do
task.wait(0.5)
local dl = player and player:FindFirstChild("DataLoaded")
local dlReady = dl and (not dl:IsA("ValueBase") or dl.Value == true)
if dlReady and (tick() - (getgenv()._ServerEntryTick or startTime)) >= 20 then
break
end
pcall(function()
local playerGui = player:FindFirstChild("PlayerGui")
if playerGui and playerGui:FindFirstChild("LoadingGUI") then
triggerEnterTheGame()
end
if playerGui and playerGui:FindFirstChild("ChooseMap") then
local chooseRemote = game:GetService("ReplicatedStorage"):FindFirstChild("ChooseMapRemote")
if chooseRemote then
chooseRemote:FireServer("Hard")
end
end
end)
end
end)
local player = game.Players.LocalPlayer
local workspace = game.Workspace
local RunService = game:GetService("RunService")
pcall(function()
task.spawn(function()
local emaDt = nil
while getgenv()._TestHubBootGen == _myBootGen do
local okDt, dt = pcall(function() return RunService.Heartbeat:Wait() end)
if okDt and type(dt) == "number" and dt > 0.001 and dt < 1.0 then
emaDt = emaDt and (emaDt * 0.8 + dt * 0.2) or dt
getgenv()._MeasuredFPS = math.clamp(math.floor((1 / emaDt) + 0.5), 1, 240)
end
task.wait(1.5)
end
end)
end)
local teleportService = game:GetService("TeleportService")
task.spawn(function()
if game.PlaceId ~= 9821272782 then
getgenv().Press = function(v)
pcall(function()
local kc = (typeof(v) == "EnumItem" and v) or (type(v) == "string" and Enum.KeyCode[v]) or Enum.KeyCode.RightBracket
local vim = game:GetService("VirtualInputManager")
vim:SendKeyEvent(true, kc, false, game)
task.wait(0.05)
vim:SendKeyEvent(false, kc, false, game)
end)
end
while getgenv()._TestHubBootGen == _myBootGen do
task.wait(500)
if getgenv()._TestHubBootGen ~= _myBootGen then break end
pcall(function() Press(Enum.KeyCode.RightBracket) end)
end
else
while getgenv()._TestHubBootGen == _myBootGen do
task.wait(500)
if getgenv()._TestHubBootGen ~= _myBootGen then break end
if type(keypress) == "function" then
pcall(function() keypress(0xDD) end)
end
end
end
end)
local FilePath = "TestHubSaveKingLegacy"
local SettingsFile = FilePath .. "/CombinedSettings.json"
local combinedData = {}
if not safeIsFolder(FilePath) then
safeMakeFolder(FilePath)
end
combinedData = {
Settings = {
autoDeleteEffects = true,
teleraid = false,
start = true,
opeskill = true,
kioru = true,
eff = true,
bankin = 100,
autoDodgeEnabled = true,
autoTeleport = false,
maxDistanceFromBoss = 190,
docao = 50,
autoWhitelist = false,
fpsbut = true,
jobId = "",
Webhook_URL2 = "",
enableChestWebhook = false,
AutoRejoin = false,
hub = 0.2,
alime = 0.7,
giaodien = false,
autobuy = true,
chonkey = "Copper Key",
KL = 1,
slkey = 10,
autoskhd = true,
autoskillsea = true,
autoskhdhop = true,
autocat = true,
HopThreshold = 150,
HydraHopThreshold = 210,
skJoinLeadTime = 190,
hdJoinLeadTime = 240,
dropfruit = false,
SpecialTraders = {""},
autochapnhan = false,
autotrade = false,
scoutMode = true,
hunterMode = true,
hunterLeadTime = 240,
maxLocalTabsPerBoss = 1,
maxFps = 30,
whiteScreen = false,
disable3DRender = false
}
}
local Settings = combinedData.Settings
getgenv()._TestHubSettings = Settings
local function deepMergeSettings(target, source)
if type(target) ~= "table" or type(source) ~= "table" then return target end
for k, v in pairs(source) do
if type(v) == "table" and type(target[k]) == "table" then
deepMergeSettings(target[k], v)
else
target[k] = v
end
end
return target
end
local _saveState = { pending = false, lastFp = nil }
function _saveState.canonicalFp(val, depth)
local t = type(val)
if t == "table" then
local d = (depth or 0) + 1
if d > 16 then return "{...}" end
local keys = {}
for k in pairs(val) do
table.insert(keys, k)
end
table.sort(keys, function(a, b)
local ta, tb = type(a), type(b)
if ta ~= tb then return ta < tb end
if ta == "number" or ta == "string" then return a < b end
return tostring(a) < tostring(b)
end)
local parts = {}
for i = 1, #keys do
local k = keys[i]
parts[i] = type(k) .. ":" .. tostring(k) .. "=" .. _saveState.canonicalFp(val[k], d)
end
return "{" .. table.concat(parts, ",") .. "}"
elseif t == "string" then
return "s:" .. string.format("%q", val)
elseif t == "number" then
if val ~= val then return "n:nan" end
return "n:" .. tostring(val)
elseif t == "boolean" then
return val and "b:1" or "b:0"
elseif t == "nil" then
return "nil"
end
return t .. ":" .. tostring(val)
end
local function loadSavedData()
if safeIsFile(SettingsFile) then
local raw = safeReadFile(SettingsFile)
if raw and raw ~= "" then
local decodeSuccess, decodedData = pcall(function()
return HttpService:JSONDecode(raw)
end)
if decodeSuccess and type(decodedData) == "table" then
_saveState.lastFp = _saveState.canonicalFp(decodedData)
deepMergeSettings(combinedData, decodedData)
if type(combinedData.Settings) ~= "table" then
combinedData.Settings = {}
end
Settings = combinedData.Settings
getgenv()._TestHubSettings = Settings
if Settings.chonkey == "Platinum Key" then
Settings.chonkey = "Copper Key"
combinedData.Settings.chonkey = "Copper Key"
end
local hopT = tonumber(Settings.HopThreshold)
if not hopT or hopT < 15 then
hopT = 120
end
Settings.HopThreshold = hopT
combinedData.Settings.HopThreshold = hopT
local clampedLead = math.clamp(tonumber(Settings.hunterLeadTime) or 120, 15, 240)
Settings.hunterLeadTime = clampedLead
combinedData.Settings.hunterLeadTime = clampedLead
local savedFps = tonumber(Settings.maxFps)
if not savedFps or savedFps < 0 then savedFps = 20 end
Settings.maxFps = savedFps
combinedData.Settings.maxFps = savedFps
Settings.manualDisableFarm = false
Settings.autoskhd = true
Settings.autoskhdhop = true
Settings.autoskillsea = true
Settings.scoutMode = true
Settings.hunterMode = true
combinedData.Settings.manualDisableFarm = false
combinedData.Settings.autoskhd = true
combinedData.Settings.autoskhdhop = true
combinedData.Settings.autoskillsea = true
combinedData.Settings.scoutMode = true
combinedData.Settings.hunterMode = true
if Settings.manualDisableAutocat ~= true then
Settings.autocat = true
combinedData.Settings.autocat = true
elseif Settings.autocat == nil then
Settings.autocat = true
end
else
warn("[TestHub Save] Không thể giải mã settings (sử dụng cấu hình mặc định an toàn): " .. tostring(decodedData))
end
else
warn("[TestHub Save] File settings rỗng hoặc không đọc được, giữ cấu hình mặc định")
end
end
end
local function _flushSettingsNow()
_saveState.pending = false
local fp = _saveState.canonicalFp(combinedData)
if fp == _saveState.lastFp and safeIsFile(SettingsFile) then
return
end
local success, json = pcall(function()
return HttpService:JSONEncode(combinedData)
end)
if not success then
warn("[TestHub Save] Lỗi mã hóa settings: " .. tostring(json))
return
end
safeWriteFile(SettingsFile, json)
_saveState.lastFp = fp
end
local function SaveSettings(immediate)
if immediate == true then
_flushSettingsNow()
return
end
if _saveState.pending then
return
end
_saveState.pending = true
task.delay(0.25, _flushSettingsNow)
end
loadSavedData()
do
local bootMigDirty = false
if Settings.whiteScreen ~= false or Settings.disable3DRender ~= false then
Settings.whiteScreen = false
Settings.disable3DRender = false
combinedData.Settings.whiteScreen = false
combinedData.Settings.disable3DRender = false
bootMigDirty = true
end
if Settings._fps30Default2026122255 ~= true then
Settings.maxFps = 30
Settings._fps30Default2026122255 = true
combinedData.Settings.maxFps = 30
combinedData.Settings._fps30Default2026122255 = true
bootMigDirty = true
end
if Settings._hunterLead300_2026120701 ~= true then
if (tonumber(Settings.hunterLeadTime) or 90) <= 90 then
Settings.hunterLeadTime = 300
end
Settings._hunterLead300_2026120701 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings.hunterLeadTime = Settings.hunterLeadTime
combinedData.Settings._hunterLead300_2026120701 = true
end
bootMigDirty = true
end
if Settings._lead5mPriority_2026122102 ~= true then
if (tonumber(Settings.hunterLeadTime) or 300) <= 300 then
Settings.hunterLeadTime = 330
end
if (tonumber(Settings.HopThreshold) or 300) <= 330 then
Settings.HopThreshold = 360
end
Settings._lead5mPriority_2026122102 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings.hunterLeadTime = Settings.hunterLeadTime
combinedData.Settings.HopThreshold = Settings.HopThreshold
combinedData.Settings._lead5mPriority_2026122102 = true
end
bootMigDirty = true
end
if Settings._maxLocal1_2026122103 ~= true then
Settings.maxLocalTabsPerBoss = 1
Settings._maxLocal1_2026122103 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings.maxLocalTabsPerBoss = 1
combinedData.Settings._maxLocal1_2026122103 = true
end
bootMigDirty = true
end
if Settings._lead120HdSkOnly_2026122201 ~= true then
Settings.hunterLeadTime = 120
Settings.HopThreshold = 120
Settings._lead120HdSkOnly_2026122201 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings.hunterLeadTime = 120
combinedData.Settings.HopThreshold = 120
combinedData.Settings._lead120HdSkOnly_2026122201 = true
end
bootMigDirty = true
end
if Settings._lead90Tier1_2026122223 ~= true then
Settings.hunterLeadTime = 90
Settings._lead90Tier1_2026122223 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings.hunterLeadTime = 90
combinedData.Settings._lead90Tier1_2026122223 = true
end
bootMigDirty = true
end
if Settings._hd300Sk150_2026122231 ~= true then
Settings.HopThreshold = 150
Settings.HydraHopThreshold = 300
Settings.skJoinLeadTime = 240
Settings.hdJoinLeadTime = 360
Settings.hunterLeadTime = 150
Settings._hd300Sk150_2026122231 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings.HopThreshold = 150
combinedData.Settings.HydraHopThreshold = 300
combinedData.Settings.skJoinLeadTime = 240
combinedData.Settings.hdJoinLeadTime = 360
combinedData.Settings.hunterLeadTime = 150
combinedData.Settings._hd300Sk150_2026122231 = true
end
bootMigDirty = true
end
if Settings._hd210Sk150_2026122239 ~= true then
Settings.HopThreshold = 150
Settings.HydraHopThreshold = 210
Settings.skJoinLeadTime = 150
Settings.hdJoinLeadTime = 210
Settings.hunterLeadTime = 210
Settings._hd210Sk150_2026122239 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings.HopThreshold = 150
combinedData.Settings.HydraHopThreshold = 210
combinedData.Settings.skJoinLeadTime = 150
combinedData.Settings.hdJoinLeadTime = 210
combinedData.Settings.hunterLeadTime = 210
combinedData.Settings._hd210Sk150_2026122239 = true
end
bootMigDirty = true
end
if Settings._5tierHydraFirst_2026122241 ~= true then
Settings.HopThreshold = 150
Settings.HydraHopThreshold = 240
Settings.skJoinLeadTime = 240
Settings.hdJoinLeadTime = 360
Settings.hunterLeadTime = 360
Settings._5tierHydraFirst_2026122241 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings.HopThreshold = 150
combinedData.Settings.HydraHopThreshold = 240
combinedData.Settings.skJoinLeadTime = 240
combinedData.Settings.hdJoinLeadTime = 360
combinedData.Settings.hunterLeadTime = 360
combinedData.Settings._5tierHydraFirst_2026122241 = true
end
bootMigDirty = true
end
if Settings._skStrictCap_2026122275 ~= true or (tonumber(Settings.HopThreshold) or 150) > 150 or (tonumber(Settings.skJoinLeadTime) or 240) > 240 then
if (tonumber(Settings.HopThreshold) or 150) > 150 then
Settings.HopThreshold = 150
if type(combinedData.Settings) == "table" then
combinedData.Settings.HopThreshold = 150
end
end
if (tonumber(Settings.skJoinLeadTime) or 240) > 240 then
Settings.skJoinLeadTime = 240
if type(combinedData.Settings) == "table" then
combinedData.Settings.skJoinLeadTime = 240
end
end
Settings._skStrictCap_2026122275 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings._skStrictCap_2026122275 = true
end
bootMigDirty = true
end
if Settings._hdStrictCap_2026122276 ~= true or (tonumber(Settings.HydraHopThreshold) or 210) > 210 or (tonumber(Settings.hdJoinLeadTime) or 240) > 240 or (tonumber(Settings.hunterLeadTime) or 240) > 240 then
if (tonumber(Settings.HydraHopThreshold) or 210) > 210 then
Settings.HydraHopThreshold = 210
if type(combinedData.Settings) == "table" then
combinedData.Settings.HydraHopThreshold = 210
end
end
if (tonumber(Settings.hdJoinLeadTime) or 240) > 240 then
Settings.hdJoinLeadTime = 240
if type(combinedData.Settings) == "table" then
combinedData.Settings.hdJoinLeadTime = 240
end
end
if (tonumber(Settings.hunterLeadTime) or 240) > 240 then
Settings.hunterLeadTime = 240
if type(combinedData.Settings) == "table" then
combinedData.Settings.hunterLeadTime = 240
end
end
Settings._hdStrictCap_2026122276 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings._hdStrictCap_2026122276 = true
end
bootMigDirty = true
end
if Settings._skEarlyCap190_2026122286 ~= true or (tonumber(Settings.skJoinLeadTime) or 190) > 190 then
if (tonumber(Settings.skJoinLeadTime) or 190) > 190 then
Settings.skJoinLeadTime = 190
if type(combinedData.Settings) == "table" then
combinedData.Settings.skJoinLeadTime = 190
end
end
Settings._skEarlyCap190_2026122286 = true
if type(combinedData.Settings) == "table" then
combinedData.Settings._skEarlyCap190_2026122286 = true
end
bootMigDirty = true
end
if bootMigDirty then
SaveSettings(true)
end
end
local function applyMaxFPS(targetFps, silent)
local cap = tonumber(targetFps)
if cap == nil then cap = tonumber(Settings.maxFps) end
if cap == nil or cap <= 0 then cap = 30 end
if getgenv()._AppliedFpsCap == cap then return end
pcall(function()
local setfps = (type(setfpscap) == "function" and setfpscap)
or (type(getgenv) == "function" and type(getgenv().setfpscap) == "function" and getgenv().setfpscap)
or (type(syn) == "table" and type(syn.setfpscap) == "function" and syn.setfpscap)
or (type(fluxus) == "table" and type(fluxus.setfpscap) == "function" and fluxus.setfpscap)
or (type(set_fps_cap) == "function" and set_fps_cap)
if setfps then
setfps(cap)
getgenv()._AppliedFpsCap = cap
if not silent then
print(string.format("[TestHub] 🔒 Đã khóa FPS: %d FPS", cap))
end
end
end)
end
local function getSafeMeasuredFPS()
local m = tonumber(getgenv()._MeasuredFPS)
if m and m > 0 then
return m
end
local ok, pFps = pcall(function()
return workspace:GetRealPhysicsFPS()
end)
if ok and type(pFps) == "number" and pFps > 0 then
return pFps
end
return 60
end
local function getAdaptiveSafeDwell()
local baseDwell = 0.5
local curFps = getSafeMeasuredFPS()
if curFps <= 6 then
return math.max(baseDwell, 3.5)
end
return baseDwell
end
local function getMultiBotStagger(multiplier, minRand, maxRand)
local pId = (game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0
local mult = multiplier or 0.4
local lo = minRand or 1
local hi = maxRand or 3
return ((pId % 6) * mult) + (math.random(lo * 10, hi * 10) / 10)
end
task.defer(function()
local cfgFps = tonumber(Settings.maxFps)
local wantInit = (cfgFps == nil or cfgFps <= 0 or cfgFps == 15 or cfgFps == 20) and 30 or cfgFps
applyMaxFPS(wantInit, false)
end)
task.spawn(function()
while getgenv()._TestHubBootGen == _myBootGen do
task.wait(3.0)
if getgenv()._TestHubBootGen ~= _myBootGen then break end
local cfgFps = tonumber(Settings.maxFps)
local wantFps = (cfgFps == nil or cfgFps <= 0 or cfgFps == 15 or cfgFps == 20) and 30 or cfgFps
if wantFps ~= getgenv()._AppliedFpsCap then
applyMaxFPS(wantFps, true)
end
end
end)
local function getServerUptime(servers, currentJobId)
if type(servers) ~= "table" then return nil, nil, nil end
for _, server in pairs(servers) do
if type(server) == "table" and server.JobId == currentJobId then
local sTime = server.ServerOsTime or server.CreatedAt
local uptime = sTime and (ApiClient:GetNowEpoch() - sTime) or nil
local sName = server.ServerName or server.Name or "Server"
return uptime, sName, server.JobId
end
end
return nil, nil, nil
end
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local function formatTime(seconds)
seconds = tonumber(seconds) or 0
local days = math.floor(seconds / 86400)
seconds = seconds % 86400
local hours = math.floor(seconds / 3600)
seconds = seconds % 3600
local minutes = math.floor(seconds / 60)
seconds = seconds % 60
return string.format("%d:%d:%d:%d", days, hours, minutes, seconds)
end
servers = servers or {}
currentJobId = game.JobId
uptime, serverName, jobId = nil, "Server", currentJobId
task.spawn(function()
pcall(function()
local networkModule = game.ReplicatedStorage:FindFirstChild("Chest")
and game.ReplicatedStorage.Chest:FindFirstChild("Assets")
and game.ReplicatedStorage.Chest.Assets:FindFirstChild("Modules")
and game.ReplicatedStorage.Chest.Assets.Modules:FindFirstChild("Network")
if networkModule and networkModule:FindFirstChild("ClientNetwork") and networkModule.ClientNetwork:FindFirstChild("GetServerLists") then
local res = nil
local _glDone = false
task.spawn(function() pcall(function() res = networkModule.ClientNetwork.GetServerLists:InvokeServer() end) _glDone = true end)
local _glT0 = tick()
while not _glDone and (tick() - _glT0) < 1.2 do task.wait(0.05) end
if _glDone and type(res) == "table" then
servers = res
getgenv()._CachedGetServerLists = { placeId = game.PlaceId, tick = tick(), servers = res }
local compactBootGl = {}
for _, sIt in pairs(res) do
if type(sIt) == "table" and (sIt.JobId or sIt.jobId) then
compactBootGl[#compactBootGl + 1] = {
JobId = sIt.JobId or sIt.jobId,
PlaceId = tonumber(sIt.PlaceId) or game.PlaceId,
PlayerCount = tonumber(sIt.PlayerCount or sIt.GetPlayers or sIt.Playing) or 0,
MaxPlayers = tonumber(sIt.MaxPlayers or sIt.maxPlayers) or 12,
CreatedAt = sIt.CreatedAt or sIt.ServerOsTime
}
end
end
if #compactBootGl > 0 then
local bootGlPid = game.PlaceId
task.spawn(function()
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile("TestHubSaveKingLegacy/server_lists_cache.json", HttpService:JSONEncode({
placeId = bootGlPid,
fetchedAt = ApiClient:GetNowEpoch(),
servers = compactBootGl
}))
end)
end)
end
local u, sName, jId = getServerUptime(servers, currentJobId)
uptime = u
if sName then serverName = sName end
if jId then jobId = jId end
end
end
end)
end)
local OrionLib
do
local _orionCachePath = "TestHubSaveKingLegacy/orion_lib.lua"
getgenv()._LoadRealOrionLib = function()
local loaded = nil
local function _saveOrionCache(src)
if type(loaded) == "table" and type(src) == "string" and #src > 500 then
pcall(function()
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
safeWriteFile(_orionCachePath, src)
end)
end
end
pcall(function()
for attempt = 1, 2 do
for _, p in ipairs({ _orionCachePath, "orion_lib.lua" }) do
if safeIsFile(p) then
local localCode = safeReadFile(p)
if localCode and #localCode > 500 then
local fn = loadstring(localCode)
if fn then
local okRun, res = pcall(fn)
if okRun and type(res) == "table" then
loaded = res
break
end
end
end
end
end
if loaded or attempt == 2 then break end
task.wait(0.15)
end
end)
if not loaded then
pcall(function()
local cfRaw = safeHttpGet(ApiClient:_GetDefaultUrl() .. "/orion")
if cfRaw and #cfRaw > 500 then
local fn = loadstring(cfRaw)
if fn then
local okRun, res = pcall(fn)
if okRun and type(res) == "table" then
loaded = res
_saveOrionCache(cfRaw)
end
end
end
end)
end
if not loaded then
pcall(function()
local jsRaw = safeHttpGet("https://cdn.jsdelivr.net/gh/shlexware/Orion@main/source")
if jsRaw and #jsRaw > 500 then
local fn = loadstring(jsRaw)
if fn then
local okRun, res = pcall(fn)
if okRun and type(res) == "table" then
loaded = res
_saveOrionCache(jsRaw)
end
end
end
end)
end
if not loaded then
pcall(function()
local fastlyRaw = safeHttpGet("https://fastly.jsdelivr.net/gh/shlexware/Orion@main/source")
if fastlyRaw and #fastlyRaw > 500 then
local fn = loadstring(fastlyRaw)
if fn then
local okRun, res = pcall(fn)
if okRun and type(res) == "table" then
loaded = res
_saveOrionCache(fastlyRaw)
end
end
end
end)
end
if not loaded then
pcall(function()
local ghRaw = safeHttpGet("https://raw.githubusercontent.com/NamG2657/Scripting/refs/heads/main/OrionLib.lua?t=" .. ApiClient:GetNowEpoch())
if ghRaw and #ghRaw > 500 then
local fn = loadstring(ghRaw)
if fn then
local okRun, res = pcall(fn)
if okRun and type(res) == "table" then
loaded = res
_saveOrionCache(ghRaw)
end
end
end
end)
end
return loaded
end
local lazySt = {
loaded = false,
loading = false,
tabs = {},
windowCfg = nil,
initDone = false,
realOrion = nil,
realWindow = nil
}
getgenv()._OrionLazyState = lazySt
local INIT_CALLBACK_METHODS = {
AddToggle = true,
AddSlider = true,
AddDropdown = true,
AddTextbox = true,
AddColorpicker = true
}
local function makeProxyTab(tabRec)
local pTab = {}
local methods = {
"AddToggle", "AddButton", "AddSlider", "AddDropdown",
"AddTextbox", "AddLabel", "AddSection", "AddParagraph",
"AddColorpicker", "AddBind"
}
for _, mName in ipairs(methods) do
pTab[mName] = function(_, cfg)
local ctrlObj = {
Value = (type(cfg) == "table") and cfg.Default or nil,
_pendingVal = nil,
_pendingRefresh = nil,
_real = nil
}
function ctrlObj:Set(v)
self.Value = v
self._pendingVal = v
if self._real and type(self._real.Set) == "function" then
pcall(self._real.Set, self._real, v)
elseif type(cfg) == "table" and type(cfg.Callback) == "function" and lazySt.initDone == true then
pcall(cfg.Callback, v)
end
end
function ctrlObj:Refresh(opts, keep)
self._pendingRefresh = { opts, keep }
if self._real and type(self._real.Refresh) == "function" then
pcall(self._real.Refresh, self._real, opts, keep)
end
end
table.insert(tabRec.controls, { method = mName, cfg = cfg, proxy = ctrlObj })
if lazySt.loaded and tabRec._realTab and type(tabRec._realTab[mName]) == "function" then
local okAdd, realCtrl = pcall(tabRec._realTab[mName], tabRec._realTab, cfg)
if okAdd and type(realCtrl) == "table" then
ctrlObj._real = realCtrl
end
elseif INIT_CALLBACK_METHODS[mName] and type(cfg) == "table" and type(cfg.Callback) == "function" then
pcall(cfg.Callback, ctrlObj.Value)
end
return ctrlObj
end
end
return pTab
end
getgenv()._MaterializeOrionUI = function()
if lazySt.loaded then return true end
if lazySt.loading then return false end
lazySt.loading = true
local okMat = pcall(function()
local realOrion = getgenv()._LoadRealOrionLib()
if type(realOrion) ~= "table" then return end
if type(realOrion.Themes) == "table" then
realOrion.Themes.Default = {
Main = Color3.fromRGB(5, 9, 7),
Second = Color3.fromRGB(10, 19, 14),
Stroke = Color3.fromRGB(18, 110, 58),
Divider = Color3.fromRGB(14, 72, 40),
Text = Color3.fromRGB(209, 250, 229),
TextDark = Color3.fromRGB(94, 176, 130)
}
end
local winCfg = lazySt.windowCfg or {
Name = "> TESTHUB // KL_TERMINAL",
IntroEnabled = false,
HidePremium = true,
SaveConfig = false,
ConfigFolder = "TestHubV2"
}
local realWin = realOrion:MakeWindow(winCfg)
if type(realWin) ~= "table" then return end
local replaying = true
for _, tabRec in ipairs(lazySt.tabs) do
local realTab = realWin:MakeTab(tabRec.cfg)
tabRec._realTab = realTab
if type(realTab) == "table" then
for _, ctrlRec in ipairs(tabRec.controls) do
local mName = ctrlRec.method
local origCfg = ctrlRec.cfg
local proxy = ctrlRec.proxy
local replayCfg = origCfg
if type(origCfg) == "table" then
replayCfg = {}
for k, v in pairs(origCfg) do replayCfg[k] = v end
if proxy._pendingVal ~= nil then
replayCfg.Default = proxy._pendingVal
end
if type(origCfg.Callback) == "function" then
local origCb = origCfg.Callback
replayCfg.Callback = function(...)
if replaying then return end
proxy.Value = select(1, ...)
return origCb(...)
end
end
end
if type(realTab[mName]) == "function" then
local okC, realCtrl = pcall(realTab[mName], realTab, replayCfg)
if okC and type(realCtrl) == "table" then
proxy._real = realCtrl
if proxy._pendingRefresh and type(realCtrl.Refresh) == "function" then
pcall(realCtrl.Refresh, realCtrl, proxy._pendingRefresh[1], proxy._pendingRefresh[2])
end
end
end
end
end
end
if type(realOrion.Init) == "function" then
pcall(realOrion.Init, realOrion)
end
replaying = false
lazySt.realOrion = realOrion
lazySt.realWindow = realWin
lazySt.loaded = true
if type(getgenv()._ApplyOrionThemeOnce) == "function" then
pcall(getgenv()._ApplyOrionThemeOnce)
end
if type(getgenv()._ApplyCompactOrionUI) == "function" then
pcall(getgenv()._ApplyCompactOrionUI, false)
end
if type(getgenv()._ApplyHubBackground) == "function" then
local bUri = (type(getgenv()._GetBerusSamaAsset) == "function" and getgenv()._GetBerusSamaAsset()) or getgenv()._BerusSamaAssetCache or ""
if type(bUri) == "string" and bUri ~= "" then
pcall(getgenv()._ApplyHubBackground, bUri)
end
end
end)
lazySt.loading = false
return okMat and lazySt.loaded == true
end
OrionLib = {
Themes = {
Default = {
Main = Color3.fromRGB(5, 9, 7),
Second = Color3.fromRGB(10, 19, 14),
Stroke = Color3.fromRGB(18, 110, 58),
Divider = Color3.fromRGB(14, 72, 40),
Text = Color3.fromRGB(209, 250, 229),
TextDark = Color3.fromRGB(94, 176, 130)
}
},
MakeWindow = function(_, cfg)
lazySt.windowCfg = cfg
local pWin = {}
function pWin:MakeTab(tabCfg)
local tabRec = { cfg = tabCfg, controls = {}, _realTab = nil }
table.insert(lazySt.tabs, tabRec)
if lazySt.loaded and lazySt.realWindow and type(lazySt.realWindow.MakeTab) == "function" then
local okT, rt = pcall(lazySt.realWindow.MakeTab, lazySt.realWindow, tabCfg)
if okT then tabRec._realTab = rt end
end
return makeProxyTab(tabRec)
end
return pWin
end,
Init = function(_)
if lazySt.loaded and lazySt.realOrion and type(lazySt.realOrion.Init) == "function" then
pcall(lazySt.realOrion.Init, lazySt.realOrion)
return
end
lazySt.initDone = true
end,
Destroy = function(_)
if lazySt.loaded and lazySt.realOrion and type(lazySt.realOrion.Destroy) == "function" then
pcall(lazySt.realOrion.Destroy, lazySt.realOrion)
end
lazySt.loaded = false
lazySt.tabs = {}
lazySt.realOrion = nil
lazySt.realWindow = nil
local connsD = getgenv()._TestHubConnections
if type(connsD) == "table" and connsD.HubHotkeyToggle then
pcall(function() connsD.HubHotkeyToggle:Disconnect() end)
connsD.HubHotkeyToggle = nil
end
end,
MakeNotification = function(_, cfg)
if lazySt.loaded and lazySt.realOrion and type(lazySt.realOrion.MakeNotification) == "function" then
pcall(lazySt.realOrion.MakeNotification, lazySt.realOrion, cfg)
end
end
}
end
local function ensureInGame()
local p = game:GetService("Players").LocalPlayer
local t0 = tick()
while getgenv()._TestHubBootGen == _myBootGen and tick() - t0 < 6 do
local pGui = p:FindFirstChild("PlayerGui")
local lGui = pGui and pGui:FindFirstChild("LoadingGUI")
if lGui and lGui:FindFirstChild("Play") and (tick() - (getgenv()._EnterGameFiredTick or 0)) >= 5.0 then
getgenv()._EnterGameFiredTick = tick()
pcall(function()
local playBtn = lGui.Play
if type(getconnections) == "function" then
for _, conn in pairs(getconnections(playBtn.MouseButton1Click or playBtn.Activated)) do
conn:Fire()
end
end
local chest = game:GetService("ReplicatedStorage"):FindFirstChild("Chest")
local etcFunc = chest and chest:FindFirstChild("Remotes") and chest.Remotes:FindFirstChild("Functions") and chest.Remotes.Functions:FindFirstChild("EtcFunction")
if etcFunc then
task.spawn(function()
pcall(function() etcFunc:InvokeServer("EnterTheGame", {}) end)
end)
end
end)
end
if p.Character and p.Character:FindFirstChild("HumanoidRootPart") and (not lGui or not lGui.Enabled) then
break
end
task.wait(0.25)
end
if not getgenv()._EnterGameDoneTick then
getgenv()._EnterGameDoneTick = tick()
end
end
task.spawn(ensureInGame)
local pe = game:GetService("Players").LocalPlayer.Name
local Window
pcall(function()
Window = OrionLib:MakeWindow({
Name = "> TESTHUB // KL_TERMINAL",
IntroEnabled = false,
IntroText = "Welcome to TESTHUB // KL_TERMINAL, "..pe.."!",
IntroIcon = "rbxassetid://6031094686",
HidePremium = true,
SaveConfig = false,
ConfigFolder = "TestHubV2"
})
end)
if not Window then
task.wait(1)
pcall(function()
Window = OrionLib:MakeWindow({
Name = "> TESTHUB // KL_TERMINAL",
IntroEnabled = false,
IntroText = "Welcome to TESTHUB // KL_TERMINAL, "..pe.."!",
IntroIcon = "rbxassetid://6031094686",
HidePremium = true,
SaveConfig = false,
ConfigFolder = "TestHubV2"
})
end)
end
if not Window then
if _bootJobId ~= "" and getgenv()._TestHubBootingJobId == _bootJobId then
getgenv()._TestHubBootingJobId = nil
end
getgenv()._TestHubInstanceLockJobId = nil
getgenv()._TestHubInstanceLockTick = 0
end
assert(Window, "[TestHubV2] FATAL: Không thể tạo cửa sổ OrionLib Window!")
if _bootJobId ~= "" then
getgenv()._TestHubBootingTick = tick()
end
function stop()
local root = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if not root then return end
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
local freeze = root:FindFirstChild("FreezeVelocity")
if not freeze then
freeze = Instance.new("BodyVelocity")
freeze.Name = "FreezeVelocity"
freeze:SetAttribute("DontClear", true)
freeze.P = 5000
freeze.MaxForce = Vector3.new(1e6, 1e6, 1e6)
freeze.Velocity = Vector3.zero
freeze.Parent = root
else
if freeze:GetAttribute("DontClear") ~= true then
freeze:SetAttribute("DontClear", true)
end
freeze.P = 5000
freeze.MaxForce = Vector3.new(1e6, 1e6, 1e6)
freeze.Velocity = Vector3.zero
end
end
function ngungstop()
local char = game.Players.LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if hum and not hum.AutoRotate then
hum.AutoRotate = true
end
if root and root:FindFirstChild("FreezeVelocity") then
root.FreezeVelocity:Destroy()
end
end
local function saveTeleportedServers(jobId, immediate)
ApiClient:SaveVisitedServer(jobId, immediate ~= false)
end
local function removeOldestServer()
ApiClient:RemoveOldestServer()
end
local function fetchVisitedServersFromApi()
return ApiClient:FetchVisitedServers()
end
local function calculateServerUptime(server)
local sRaw = server and (server.ServerOsTime or server.CreatedAt)
local sTime = (ApiClient and type(ApiClient.ParseEpochSeconds) == "function") and ApiClient:ParseEpochSeconds(sRaw) or (tonumber(sRaw) or 0)
if sTime <= 0 then return 0 end
local nowNtp = (ApiClient and type(ApiClient.GetNowEpoch) == "function") and ApiClient:GetNowEpoch() or math.floor(workspace:GetServerTimeNow())
return math.max(0, nowNtp - sTime)
end
local function getApiCursorFilePath()
local pname = "Default"
pcall(function()
local lp = game:GetService("Players").LocalPlayer
if lp and lp.Name and lp.Name ~= "" then
pname = lp.Name:gsub("[^%w_%-]", "_")
end
end)
return "TestHubSaveKingLegacy/ApiCursor_" .. pname .. ".json"
end
local function loadSavedApiCursor(placeId)
local saved = nil
pcall(function()
local path = getApiCursorFilePath()
if safeIsFile(path) then
local raw = safeReadFile(path)
if raw and raw ~= "" then
local okDec, dec = pcall(function()
return game:GetService("HttpService"):JSONDecode(raw)
end)
if okDec and type(dec) == "table" and tonumber(dec.placeId) == tonumber(placeId) then
local age = ApiClient:GetNowEpoch() - (tonumber(dec.savedAt) or 0)
if age >= 0 and age <= 300 then
saved = dec
end
end
end
end
end)
return saved
end
local function saveApiCursorState(placeId, cursor, sortOrder)
pcall(function()
if not safeIsFolder("TestHubSaveKingLegacy") then
safeMakeFolder("TestHubSaveKingLegacy")
end
local payload = game:GetService("HttpService"):JSONEncode({
placeId = tonumber(placeId) or 6381829480,
cursor = tostring(cursor or ""),
sortOrder = tostring(sortOrder or "Desc"),
savedAt = ApiClient:GetNowEpoch()
})
safeWriteFile(getApiCursorFilePath(), payload)
end)
end
local function queryRobloxGamesApi(targetPlaceId, forceResetCursor, flipSortOrder)
local placeId = tonumber(targetPlaceId) or game.PlaceId
local currentJobId = ApiClient:NormalizeJobId(game.JobId)
local failedCooldown = getgenv()._FailedServersCooldown or {}
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(2)
end
local sharedFailedApi = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
local occApi = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
local HttpService = game:GetService("HttpService")
local sharedPubPath = "TestHubSaveKingLegacy/roblox_public_servers_cache.json"
local sharedPubLock = "TestHubSaveKingLegacy/roblox_public_servers_cache.lock"
local nowEpochPub = ApiClient:GetNowEpoch()
local function filterCachedList(rawList)
local out = {}
local nowF = tick()
for _, srv in ipairs(rawList) do
local sJid = (type(srv) == "table" and ApiClient:NormalizeJobId(srv.JobId)) or ""
if sJid ~= "" and sJid ~= currentJobId then
local isVisited = ApiClient:IsServerVisited(sJid, 3600)
local isCooldown = (failedCooldown[sJid] and (nowF < failedCooldown[sJid]))
or (failedCooldown[srv.JobId] and (nowF < failedCooldown[srv.JobId]))
or (sharedFailedApi[sJid] ~= nil)
local isOccupied = ((occApi.counts and occApi.counts[sJid]) or 0) > 0
local isRemoteBotApi = (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[sJid] or 0) > 0)
if not isVisited and not isCooldown and not isOccupied and not isRemoteBotApi then
out[#out + 1] = srv
end
end
end
return out
end
if not forceResetCursor and not flipSortOrder then
local cachedPool = getgenv()._LocalRobloxApiPool
if type(cachedPool) == "table" and cachedPool.placeId == placeId and (tick() - (cachedPool.fetchedAt or 0)) < 30 and type(cachedPool.servers) == "table" then
local freshFromCache = filterCachedList(cachedPool.servers)
if #freshFromCache > 0 then
return freshFromCache
end
end
end
local sharedDiskData = nil
if safeIsFile(sharedPubPath) then
local rawPub = safeReadFile(sharedPubPath)
if rawPub and #rawPub > 2 then
local okPub, decPub = pcall(HttpService.JSONDecode, HttpService, rawPub)
if okPub and type(decPub) == "table" and tonumber(decPub.placeId) == placeId then
sharedDiskData = decPub
local diskBackoff = tonumber(decPub.backoffUntil) or 0
if diskBackoff > nowEpochPub then
getgenv()._RobloxApiBackoffUntil = math.max(getgenv()._RobloxApiBackoffUntil or 0, tick() + (diskBackoff - nowEpochPub))
end
local pubAge = nowEpochPub - (tonumber(decPub.fetchedAt) or 0)
if (not forceResetCursor and not flipSortOrder) and pubAge >= -5 and pubAge < 30 and type(decPub.servers) == "table" and #decPub.servers > 0 then
getgenv()._LocalRobloxApiPool = { placeId = placeId, fetchedAt = tick() - math.max(0, pubAge), servers = decPub.servers }
local freshDisk = filterCachedList(decPub.servers)
if #freshDisk > 0 then
return freshDisk
end
end
end
end
end
local pool = {}
if tick() < (getgenv()._RobloxApiBackoffUntil or 0) then
return pool
end
local myUidPub = tostring(tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0)
if (not forceResetCursor and not flipSortOrder) and safeIsFile(sharedPubLock) then
local rawLockPub = safeReadFile(sharedPubLock) or ""
local lockOwnerPub, lockTsStrPub = rawLockPub:match("^([^:]+):(%d+)$")
local lockTsPub = tonumber(lockTsStrPub or rawLockPub) or 0
if lockTsPub > 0 and lockOwnerPub ~= myUidPub and (nowEpochPub - lockTsPub) >= -2 and (nowEpochPub - lockTsPub) < 3 then
if type(sharedDiskData) == "table" and type(sharedDiskData.servers) == "table" then
local freshLocked = filterCachedList(sharedDiskData.servers)
if #freshLocked > 0 then
return freshLocked
end
end
return pool
end
end
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(sharedPubLock, myUidPub .. ":" .. tostring(nowEpochPub))
end)
if (not forceResetCursor and not flipSortOrder) and type(sharedDiskData) == "table" then
local diskFetchTs = tonumber(sharedDiskData.fetchedAt) or 0
if diskFetchTs > (tonumber(getgenv()._RobloxApiCursorEpoch) or 0) then
if sharedDiskData.sortOrder == "Asc" or sharedDiskData.sortOrder == "Desc" then
getgenv()._RobloxApiSortOrder = sharedDiskData.sortOrder
end
if type(sharedDiskData.cursor) == "string" then
getgenv()._RobloxApiCursor = sharedDiskData.cursor
getgenv()._RobloxApiCursorPlaceId = placeId
end
getgenv()._RobloxApiCursorEpoch = diskFetchTs
end
end
if not getgenv()._RobloxApiSortOrder then
local diskState = loadSavedApiCursor(placeId)
if diskState then
getgenv()._RobloxApiSortOrder = (diskState.sortOrder == "Asc") and "Asc" or "Desc"
if not forceResetCursor and (getgenv()._RobloxApiCursor or "") == "" then
getgenv()._RobloxApiCursor = tostring(diskState.cursor or "")
getgenv()._RobloxApiCursorPlaceId = placeId
end
else
local hopRngInit = getgenv()._HopRng
if not hopRngInit then
hopRngInit = Random.new()
getgenv()._HopRng = hopRngInit
end
getgenv()._RobloxApiSortOrder = (hopRngInit:NextInteger(0, 1) == 0) and "Desc" or "Asc"
end
end
if flipSortOrder then
getgenv()._RobloxApiSortOrder = (getgenv()._RobloxApiSortOrder == "Desc") and "Asc" or "Desc"
getgenv()._RobloxApiCursor = ""
getgenv()._RobloxApiCursorPlaceId = placeId
elseif forceResetCursor or (getgenv()._RobloxApiCursorPlaceId ~= placeId) then
getgenv()._RobloxApiCursor = ""
getgenv()._RobloxApiCursorPlaceId = placeId
end
local sortOrder = getgenv()._RobloxApiSortOrder or "Desc"
local http = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
local sharedCleanAll = {}
for pageStep = 1, 2 do
if tick() < (getgenv()._RobloxApiBackoffUntil or 0) then
break
end
local cursor = getgenv()._RobloxApiCursor or ""
local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100&excludeFullGames=true", placeId, sortOrder)
if cursor ~= "" then
url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
end
local rateLimited = false
local hasNextPage = false
pcall(function()
local resText = nil
local doneHttp = false
local httpRes, httpErr = nil, nil
local reqThread = task.spawn(function()
if http then
local okH, rH = pcall(http, { Url = url, Method = "GET" })
if okH then httpRes = rH else httpErr = rH end
elseif game.HttpGet then
local okG, bG = pcall(function() return game:HttpGet(url) end)
if okG then httpRes = { StatusCode = 200, Body = bG } else httpErr = bG end
end
doneHttp = true
end)
local tHttp0 = tick()
while not doneHttp and (tick() - tHttp0) < 4.5 do
task.wait(0.05)
end
if not doneHttp then
pcall(task.cancel, reqThread)
return
end
if http then
local statusCode = tonumber(httpRes and (httpRes.StatusCode or httpRes.Status)) or 0
if statusCode == 429 then
getgenv()._RobloxApiBackoffUntil = tick() + 45
rateLimited = true
warn("[TestHub] ⚠️ Roblox Public API HTTP 429! Backoff 45s toàn PC để tránh rate-limit.")
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(sharedPubPath, HttpService:JSONEncode({
placeId = placeId,
fetchedAt = ApiClient:GetNowEpoch(),
backoffUntil = ApiClient:GetNowEpoch() + 45,
cursor = getgenv()._RobloxApiCursor or "",
sortOrder = sortOrder,
servers = (type(sharedDiskData) == "table" and type(sharedDiskData.servers) == "table") and sharedDiskData.servers or {}
}))
end)
return
end
if httpRes and httpRes.Body then
resText = httpRes.Body
end
elseif httpRes and httpRes.Body then
resText = httpRes.Body
elseif httpErr and (tostring(httpErr):find("429") or tostring(httpErr):find("Too Many Requests")) then
getgenv()._RobloxApiBackoffUntil = tick() + 45
rateLimited = true
warn("[TestHub] ⚠️ Roblox Public API HTTP 429 (HttpGet)! Backoff 45s toàn PC.")
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(sharedPubPath, HttpService:JSONEncode({
placeId = placeId,
fetchedAt = ApiClient:GetNowEpoch(),
backoffUntil = ApiClient:GetNowEpoch() + 45,
cursor = getgenv()._RobloxApiCursor or "",
sortOrder = sortOrder,
servers = (type(sharedDiskData) == "table" and type(sharedDiskData.servers) == "table") and sharedDiskData.servers or {}
}))
end)
return
end
if resText and resText ~= "" then
local okDec, data = pcall(HttpService.JSONDecode, HttpService, resText)
if not okDec or type(data) ~= "table" then
return
end
if data.nextPageCursor and data.nextPageCursor ~= "" then
getgenv()._RobloxApiCursor = data.nextPageCursor
hasNextPage = true
else
getgenv()._RobloxApiCursor = ""
getgenv()._RobloxApiSortOrder = (sortOrder == "Desc") and "Asc" or "Desc"
sortOrder = getgenv()._RobloxApiSortOrder
hasNextPage = false
end
if data.data and type(data.data) == "table" then
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(2)
end
sharedFailedApi = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
occApi = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
for _, srv in ipairs(data.data) do
local sJid = (type(srv) == "table" and ApiClient:NormalizeJobId(srv.id)) or ""
if sJid ~= "" then
local playing = tonumber(srv.playing) or 0
local maxPlayers = tonumber(srv.maxPlayers) or 12
local maxSafePlayers = math.min(maxPlayers - 2, 9)
if playing >= 2 and playing <= maxPlayers - 2 and playing <= maxSafePlayers then
local entryPub = {
JobId = srv.id,
PlaceId = placeId,
PlayerCount = playing,
CreatedAt = ApiClient:GetNowEpoch(),
Ping = srv.ping
}
sharedCleanAll[#sharedCleanAll + 1] = entryPub
if sJid ~= currentJobId then
local isVisited = ApiClient:IsServerVisited(sJid, 3600)
local isCooldown = (failedCooldown[sJid] and (tick() < failedCooldown[sJid]))
or (failedCooldown[srv.id] and (tick() < failedCooldown[srv.id]))
or (sharedFailedApi[sJid] ~= nil)
local isOccupied = ((occApi.counts and occApi.counts[sJid]) or 0) > 0
local isRemoteBotLiveP = (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[sJid] or 0) > 0)
if not isVisited and not isCooldown and not isOccupied and not isRemoteBotLiveP then
table.insert(pool, entryPub)
end
end
end
end
end
end
end
end)
if rateLimited or #pool > 0 or not hasNextPage then
break
end
if pageStep < 2 then
task.wait(0.25)
end
end
saveApiCursorState(placeId, getgenv()._RobloxApiCursor, getgenv()._RobloxApiSortOrder)
if #sharedCleanAll > 0 then
getgenv()._LocalRobloxApiPool = {
placeId = placeId,
fetchedAt = tick(),
servers = sharedCleanAll
}
local toWritePub = {
placeId = placeId,
fetchedAt = ApiClient:GetNowEpoch(),
backoffUntil = 0,
cursor = getgenv()._RobloxApiCursor or "",
sortOrder = getgenv()._RobloxApiSortOrder or "Desc",
servers = sharedCleanAll
}
task.spawn(function()
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(sharedPubPath, HttpService:JSONEncode(toWritePub))
end)
end)
elseif #pool > 0 then
getgenv()._LocalRobloxApiPool = {
placeId = placeId,
fetchedAt = tick(),
servers = pool
}
end
return pool
end
local function findPriorityBossServer(leadTime, forceRefresh, freshAliveOnly, excludeGS, excludeSet, allowEarlyTiers)
if not (ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "") then
return nil
end
local allowEarlyT = (allowEarlyTiers ~= false)
if type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(5)
end
local reqMaxLead = math.clamp(tonumber(leadTime) or 120, 15, 480)
local nowT = tick()
local curJobId = ApiClient:NormalizeJobId(game.JobId)
local failedCooldown = getgenv()._FailedServersCooldown or {}
local sharedFailed = (type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers()) or {}
local consecFull = tonumber(getgenv()._ConsecutiveFullErrors) or 0
local maxBossPlayers = (consecFull >= 3) and 9 or ((consecFull >= 2) and 10 or 11)
local maxLocalBossTabs = math.max(1, tonumber(Settings and Settings.maxLocalTabsPerBoss) or 1)
local avgTp = (type(ApiClient.GetAvgTeleportLoadSec) == "function" and ApiClient:GetAvgTeleportLoadSec()) or 5.0
local targetJoinSec = avgTp + 7.5
local goldenLo = avgTp + 5.0
local goldenHi = avgTp + 10.0
local t2Lo = avgTp + 2.0
local t2Hi = avgTp + 20.0
local curSweepRounds = tonumber(getgenv()._WebApiSweepRounds) or 0
local function tierAllowedBySweep(tVal)
local tn = tonumber(tVal) or 5
if tn <= 3 then return true end
if not allowEarlyT then return false end
return curSweepRounds >= 1
end
local function isCandidateStillValid(cand, wantExcludeGS)
if not cand or not cand.jobId then return false end
local cJid = ApiClient:NormalizeJobId(cand.jobId)
if cJid == "" or cJid == curJobId then return false end
if excludeSet and (excludeSet[cJid] or excludeSet[cand.jobId]) then return false end
local isGsCand = (cand.bossType == "Ghost Ship")
if isGsCand then return false end
if (failedCooldown[cJid] and nowT < failedCooldown[cJid]) or (failedCooldown[cand.jobId] and nowT < failedCooldown[cand.jobId]) then return false end
if sharedFailed[cJid] or sharedFailed[cand.jobId] then return false end
local isT1Cand = (cand.isIslandChestTier1 == true or cand.isHydraChestTier0 == true or (cand.tier == 1 and cand.isChestHarvest == true))
if (isT1Cand or cand.isChestHarvest == true) and type(ApiClient.HasAccountLootedHydraChest) == "function" and ApiClient:HasAccountLootedHydraChest(cJid, cand.sinkAtMs, cand.lootedAccounts) then
return false
end
local allowRevCand = (cand.wave == 1 and (tonumber(cand.repAge) or 9999) <= 4200 and (cand.isChestHarvest ~= true or (tonumber(cand.repAge) or 9999) <= 180))
if ApiClient:IsServerVisited(cJid, 3600, true, allowRevCand, isT1Cand, cand.spawnAtMs) then return false end
local pCount = tonumber(cand.playerCount) or 99
local maxP = tonumber(cand.maxPlayers) or 12
if pCount < 1 or pCount > 12 or pCount > maxP then return false end
local elapsedCand = math.max(0, nowT - (tonumber(cand.scoredAt) or nowT))
if isT1Cand then
if freshAliveOnly then return false end
local nowMsC = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local sinkAtC = tonumber(cand.sinkAtMs) or 0
local liveSinkC = (sinkAtC > 0) and ((sinkAtC - nowMsC) / 1000) or ((tonumber(cand.sinkSec) or 0) - elapsedCand)
local minSinkC = (cand.hasExactSinkClock == true) and math.max(30, math.floor(avgTp + 18)) or math.max(40, math.floor(avgTp + 25))
if liveSinkC < minSinkC or liveSinkC > 380 then return false end
local killedMsC = tonumber(cand.killedAtMs) or 0
if cand.hasExactSinkClock ~= true and killedMsC > 0 and (nowMsC - killedMsC) > 260000 then
return false
end
return true
end
if cand.isChestHarvest == true then
if freshAliveOnly then return false end
local liveRepAge = (tonumber(cand.repAge) or 9999) + elapsedCand
if liveRepAge > 180 and not cand.hasRecentBotHeartbeat then return false end
return true
end
local liveSec = (tonumber(cand.secLeft) or 0) - elapsedCand
local minLive = (cand.bossType == "Hydra") and (cand.hasRecentBotHeartbeat and -30 or -18) or (cand.hasRecentBotHeartbeat and -20 or -12)
local candMaxLead = (cand.bossType == "Hydra") and math.min(240, math.max(210, tonumber(Settings and Settings.hdJoinLeadTime) or 240)) or math.min(190, math.max(150, tonumber(Settings and Settings.skJoinLeadTime) or 190))
if liveSec < minLive or liveSec > candMaxLead then return false end
if not tierAllowedBySweep(cand.tier) then return false end
if not (cand.isActiveBoss or cand.isImminent90 or cand.isWithinLead) then return false end
if freshAliveOnly and not cand.isFreshAlive then return false end
return true
end
local function selectBestFromList(list, uidSeed)
if not list or #list == 0 then return nil end
local top = list[1]
local topTier = top.tier
if topTier == 1 then
return top
end
local topBossType = top.bossType
local maxSpread = (topTier == 2 and 3) or (topTier == 3 and 8) or (topTier == 5 and 4) or 6
local weightBand = (topTier == 2 and 60) or (topTier == 3 and 180) or (topTier == 5 and 160) or 200
local goodSameTier = {}
local baseW = tonumber(top._weight) or 0
for i = 1, math.min(maxSpread, #list) do
local c = list[i]
if c.tier == topTier and c.bossType == topBossType and (tonumber(c._weight) or 0) <= (baseW + weightBand) then
table.insert(goodSameTier, c)
end
end
if #goodSameTier > 1 then
local hopRngSel = getgenv()._HopRng
if not hopRngSel then
hopRngSel = Random.new()
getgenv()._HopRng = hopRngSel
end
local slot = hopRngSel:NextInteger(1, #goodSameTier)
return goodSameTier[slot]
end
return top
end
local poolAge = nowT - (getgenv()._LastPriorityBossFetchTick or 0)
if not forceRefresh and poolAge < 0.45 then
local rankedPool = getgenv()._RankedPriorityBossPool
if type(rankedPool) == "table" and #rankedPool > 0 then
local occCached = (type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {}, pendingClaimCounts = {} }
local uidCached = (game.Players.LocalPlayer and tonumber(game.Players.LocalPlayer.UserId)) or 0
local eligibleCached = {}
for _, cand in ipairs(rankedPool) do
if isCandidateStillValid(cand, excludeGS == true) then
local isT1C = (cand.isIslandChestTier1 == true or cand.isHydraChestTier0 == true or (cand.tier == 1 and cand.isChestHarvest == true))
local cJidNorm = ApiClient:NormalizeJobId(cand.jobId)
local localOccC = (occCached.counts and tonumber(occCached.counts[cJidNorm])) or 0
local cClaims = (occCached.pendingClaimCounts and tonumber(occCached.pendingClaimCounts[cJidNorm])) or 0
local effP = (tonumber(cand.playerCount) or 0) + (isT1C and 0 or cClaims)
local maxP = tonumber(cand.maxPlayers) or 12
local liveSecC = (tonumber(cand.secLeft) or 0) - math.max(0, nowT - (tonumber(cand.scoredAt) or nowT))
local effCapOk = ((tonumber(cand.playerCount) or 99) >= 1 and (tonumber(cand.playerCount) or 99) <= maxP and (tonumber(cand.playerCount) or 99) <= 12)
local localTabOk = isT1C or (localOccC < maxLocalBossTabs)
local fullOk = true
if effCapOk and localTabOk and fullOk then
local dynW = (tonumber(cand._weight) or 0) + (isT1C and 0 or (localOccC * 600))
table.insert(eligibleCached, {
jobId = cand.jobId, placeId = cand.placeId, bossType = cand.bossType,
isConfirmedHydra = cand.isConfirmedHydra, secLeft = cand.secLeft, scoredAt = cand.scoredAt,
spawnAtMs = cand.spawnAtMs, bossHpPct = cand.bossHpPct, liveBotCount = cand.liveBotCount, dispatchedCount = cand.dispatchedCount,
playerCount = cand.playerCount, maxPlayers = cand.maxPlayers, chestsRemaining = cand.chestsRemaining,
tier = cand.tier, isActiveBoss = cand.isActiveBoss, isFreshAlive = cand.isFreshAlive,
isImminent90 = cand.isImminent90, is5mWindow = cand.is5mWindow, isWithinLead = cand.isWithinLead,
isScheduledState = cand.isScheduledState, hasRecentBotHeartbeat = cand.hasRecentBotHeartbeat,
isChestHarvest = cand.isChestHarvest, isIslandChestTier1 = cand.isIslandChestTier1,
isHydraChestTier0 = cand.isHydraChestTier0,
allowHydraChestRejoin = cand.allowHydraChestRejoin, sinkAtMs = cand.sinkAtMs,
sinkSec = cand.sinkSec, serverCode = cand.serverCode, hasExactSinkClock = cand.hasExactSinkClock,
killedAtMs = cand.killedAtMs, lootedAccounts = cand.lootedAccounts,
repAge = cand.repAge, wave = cand.wave, _weight = dynW
})
end
end
end
if #eligibleCached > 0 then
table.sort(eligibleCached, function(a, b)
if a.tier ~= b.tier then return a.tier < b.tier end
return a._weight < b._weight
end)
local chosen = selectBestFromList(eligibleCached, uidCached)
if chosen then
if not freshAliveOnly and not excludeGS and not excludeSet and reqMaxLead >= 90 then
getgenv()._CachedPriorityBossResult = chosen
end
return chosen
end
elseif poolAge < 1.0 and type(excludeSet) == "table" and next(excludeSet) ~= nil then
return nil
end
elseif getgenv()._LastPriorityBossFetchEmpty and poolAge < 0.75 then
return nil
end
end
local allCandidates = {}
local bestByJob = {}
local activeBotsByJob = {}
local occBoss = (type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {}, pendingClaimCounts = {} }
local claimedCounts = occBoss.pendingClaimCounts or {}
local nowEpoch = (type(ApiClient.GetNowEpoch) == "function") and ApiClient:GetNowEpoch() or math.floor(workspace:GetServerTimeNow())
local myUserId = (game.Players.LocalPlayer and tonumber(game.Players.LocalPlayer.UserId)) or 0
local queueFetchOk = false
local livePlayerMap = {}
local function collectLiveCounts(listSrc)
if type(listSrc) ~= "table" then return end
for _, srvL in pairs(listSrc) do
if type(srvL) == "table" then
local rawLJ = srvL.JobId or srvL.jobId or srvL.id
local lNorm = rawLJ and ApiClient:NormalizeJobId(rawLJ) or ""
local lP = tonumber(srvL.PlayerCount or srvL.GetPlayers or srvL.Playing or srvL.playing or srvL.players)
if #lNorm >= 32 and lP ~= nil and lP >= 0 then
if (livePlayerMap[lNorm] or -1) < lP then
livePlayerMap[lNorm] = lP
end
end
end
end
end
local cPubLive = getgenv()._LocalRobloxApiPool
if type(cPubLive) == "table" and (nowT - (tonumber(cPubLive.fetchedAt) or 0)) <= 25 then
collectLiveCounts(cPubLive.servers)
end
local cGlLive = getgenv()._CachedGetServerLists
if type(cGlLive) == "table" and (nowT - (tonumber(cGlLive.tick) or 0)) <= 25 then
collectLiveCounts(cGlLive.servers)
end
local cPoolLive = ApiClient and ApiClient._CachedPoolServer
if type(cPoolLive) == "table" and (nowT - (tonumber(cPoolLive.tick) or 0)) <= 25 and type(cPoolLive.data) == "table" then
collectLiveCounts(cPoolLive.data.candidates)
if type(cPoolLive.data.server) == "table" then
collectLiveCounts({ cPoolLive.data.server })
end
end
local function considerCandidate(jid, placeId, bossType, secLeft, pCnt, wNum, repAt, chestsRem, stateOrStatus, actionStr, isConfirmed, dispCount, maxPlayersRaw, bossHpPctRaw, spawnAtMsRaw)
jid = ApiClient:NormalizeJobId(jid)
if #jid < 32 or not jid:match("^[%x%-]+$") or jid == curJobId then return end
local pid = tonumber(placeId) or 6381829480
if pid ~= 6381829480 then return end
if failedCooldown[jid] and nowT < failedCooldown[jid] then return end
if sharedFailed[jid] then return end
local normCandBt = getgenv()._NormalizeSeaBossName(bossType)
if not normCandBt then return end
local isHydra = (normCandBt == "Hydra")
local isSK = (normCandBt == "Sea King")
local isGS = (normCandBt == "Ghost Ship")
if isGS then return end
if isSK and isConfirmed == true then
isHydra = true
isSK = false
end
local stateLow = tostring(stateOrStatus or ""):lower()
local actionLow = tostring(actionStr or ""):lower()
local isChestState = (stateLow == "chest_available" or stateLow == "chest" or stateLow == "chests" or stateLow == "loot" or stateLow == "lootable" or stateLow == "chest_ready" or stateLow == "dropped" or actionLow == "harvest_chests")
local rawChNum = tonumber(chestsRem)
local chests
if rawChNum ~= nil then
chests = math.max(0, math.floor(rawChNum))
else
chests = isChestState and 1 or 0
end
local isTerminalBadState = (stateLow == "cooldown" or stateLow == "ended" or stateLow == "removed" or stateLow == "cleared" or stateLow == "expired" or stateLow == "completed" or stateLow == "blacklisted" or stateLow == "blocked" or stateLow == "banned" or stateLow == "full" or stateLow == "shutdown" or stateLow == "closed" or stateLow == "crashed")
local isDeadBossState = (stateLow == "defeated" or stateLow == "killed" or stateLow == "dead")
if isTerminalBadState or (isDeadBossState and chests == 0 and (not isChestState)) or (isChestState and chests == 0) then
return
end
local players = tonumber(pCnt) or 4
local liveRobP = livePlayerMap[jid]
if liveRobP ~= nil and liveRobP > players then
players = liveRobP
end
local maxP = tonumber(maxPlayersRaw) or 12
local wave = tonumber(wNum) or 1
if wave > 1 then return end
local repSec = (type(ApiClient.ParseEpochSeconds) == "function") and ApiClient:ParseEpochSeconds(repAt) or (tonumber(repAt) or 0)
if repSec > 1e11 then repSec = math.floor(repSec / 1000) end
local repAge = (repSec > 0) and math.max(0, nowEpoch - repSec) or 9999
local parsedSecs = tonumber(secLeft)
if parsedSecs ~= nil and parsedSecs ~= parsedSecs then parsedSecs = nil end
local isExplicitAliveState = (stateLow == "alive") or (stateLow == "spawned") or (stateLow == "unleashed") or (stateLow == "active")
local isExplicitImminent = (stateLow == "imminent")
local isChestOnly = (not isExplicitAliveState) and (chests > 0)
local isScheduledState = (not isExplicitAliveState) and (not isExplicitImminent) and (not isChestOnly)
local botInfo = activeBotsByJob[jid]
local liveBotCount = (botInfo and botInfo.count) or 0
local hasRecentBotHeartbeat = (botInfo and botInfo.freshestAge <= 180) or false
local hasWarmBot = (botInfo and botInfo.freshestAge <= 300) or false
local candMaxLead = isHydra and math.min(240, math.max(210, tonumber(Settings and Settings.hdJoinLeadTime) or 240)) or math.min(190, math.max(150, tonumber(Settings and Settings.skJoinLeadTime) or 190))
local holdCapCand = isHydra and math.min(210, tonumber(Settings and Settings.HydraHopThreshold) or 210) or math.min(150, tonumber(Settings and Settings.HopThreshold) or 150)
local minAliveSec = isHydra and (hasRecentBotHeartbeat and -30 or -18) or (hasRecentBotHeartbeat and -20 or -12)
local secs = 0
local isActiveBoss = false
if isChestOnly then
if type(ApiClient.HasAccountLootedHydraChest) == "function" and ApiClient:HasAccountLootedHydraChest(jid) then
return
end
if not ((repSec > 0 and repAge <= 180) or (repSec == 0 and hasRecentBotHeartbeat)) then
return
end
secs = 0
isActiveBoss = false
else
if parsedSecs == nil then
if isExplicitAliveState then
parsedSecs = 0
else
return
end
end
secs = parsedSecs
if repSec <= 0 and (not hasRecentBotHeartbeat) then
return
end
if repSec > 0 and repAge > 4200 and (not hasRecentBotHeartbeat) then
return
end
if secs < minAliveSec or secs > candMaxLead then
return
end
if isScheduledState then
if secs <= 0 then
if ((repSec > 0 and repAge <= 180) or hasRecentBotHeartbeat) and secs >= minAliveSec then
isActiveBoss = true
else
return
end
end
else
isActiveBoss = isExplicitAliveState or (secs <= 0 and secs >= minAliveSec)
if isActiveBoss and (not ((repSec > 0 and repAge <= 180) or hasRecentBotHeartbeat)) then
return
end
end
end
local allowFreshBossRevisit = (wave == 1) and ((isChestOnly and repSec > 0 and repAge <= 180) or ((not isChestOnly) and repSec > 0 and repAge <= 4200 and ((secs > 0 and secs <= candMaxLead) or isActiveBoss)))
local candSpawnEpoch = tonumber(spawnAtMsRaw)
if candSpawnEpoch and candSpawnEpoch > 1e11 then
candSpawnEpoch = math.floor(candSpawnEpoch / 1000)
elseif not candSpawnEpoch then
candSpawnEpoch = nowEpoch + secs
end
if ApiClient:IsServerVisited(jid, 3600, true, allowFreshBossRevisit, nil, candSpawnEpoch) then
return
end
local localOccCnt = (occBoss.counts and tonumber(occBoss.counts[jid])) or 0
local localClaimed = tonumber(claimedCounts[jid]) or 0
local dispatchedCnt = tonumber(dispCount) or 0
local maxRemoteBossBots = (players <= 9) and 6 or ((players == 10) and 4 or 3)
local maxDispatchCap = 12
local effectivePlayers = players + localClaimed
if localOccCnt >= maxLocalBossTabs or localClaimed >= maxLocalBossTabs or (localOccCnt + liveBotCount) >= maxRemoteBossBots or dispatchedCnt >= maxDispatchCap then
return
end
if players < 1 or players > 12 or players > maxP then
return
end
local hpPctCand = tonumber(bossHpPctRaw)
if isActiveBoss and hpPctCand ~= nil and hpPctCand <= 20 then
return
end
local isVerifiedAlive = (not isChestOnly) and (
(isExplicitAliveState and secs <= 0 and secs >= minAliveSec)
or ((not isScheduledState) and secs <= 0 and secs >= minAliveSec and (hasRecentBotHeartbeat or (repSec > 0 and repAge <= 180)))
)
local isImminent90 = (not isActiveBoss) and (not isChestOnly) and (secs > 0 and secs <= 90)
local is5mWindow = (not isActiveBoss) and (not isChestOnly) and (secs > 0 and secs <= 120)
local isWithinLead = (not isActiveBoss) and (not isChestOnly) and (secs > 0 and secs <= candMaxLead)
if not (isActiveBoss or isImminent90 or isWithinLead or isChestOnly) then
return
end
local bossBonus = (isHydra and isConfirmed == true and -600)
or (isHydra and -500)
or (isSK and -100)
or 1800
local freshPenalty = 900
if repSec > 0 and repAge <= 180 then
freshPenalty = 0
elseif repSec > 0 and repAge <= 600 then
freshPenalty = 80
elseif repSec > 0 and repAge <= 1200 then
freshPenalty = 280
elseif repSec > 0 and repAge <= 1800 then
freshPenalty = 520
end
local heartbeatBonus = 0
local wavePenalty = (wave == 1 and 0) or 260
local openSlotBonus = (effectivePlayers <= 5 and -300)
or (effectivePlayers <= 7 and -220)
or (effectivePlayers == 8 and -160)
or (effectivePlayers <= 10 and -80)
or 480
local crowdPenalty = (liveBotCount * 240) + (dispatchedCnt * 180) + (localClaimed * 300) + (localOccCnt * 600)
local isOpenRoom = (players < maxP and players <= 11)
local isFreshEnoughTier2 = (repAge <= 420) or hasRecentBotHeartbeat
local isFreshEnoughTier3 = (repAge <= 1200) or hasRecentBotHeartbeat
local isFreshAliveTier2 = (not isChestOnly) and isActiveBoss and isOpenRoom
and (hpPctCand == nil or hpPctCand >= 25)
and (repAge <= 60 or hasRecentBotHeartbeat)
local hpHighBonus = (isActiveBoss and hpPctCand ~= nil and hpPctCand >= 35) and -150 or 0
local tier = 4
local weight = 1200
local fullSniperPenAll = (not isOpenRoom) and 1200 or 0
if (not isActiveBoss) and (not isChestOnly) and secs >= t2Lo and secs <= t2Hi then
local vCurvePen = (secs >= goldenLo and secs <= goldenHi) and 0 or (math.abs(secs - targetJoinSec) * 45)
if isOpenRoom and isFreshEnoughTier2 then
tier = 2
local baseSweet = isHydra and 100 or 320
weight = baseSweet + vCurvePen + bossBonus + (openSlotBonus * 0.25) + freshPenalty + wavePenalty + crowdPenalty
elseif isHydra and isFreshEnoughTier3 then
tier = 3
weight = 480 + vCurvePen + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty
else
tier = (isOpenRoom and isFreshEnoughTier3) and 3 or 4
weight = 560 + vCurvePen + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty
end
elseif (not isActiveBoss) and (not isChestOnly) and secs > 0 and secs < t2Lo then
if (not isHydra) and secs <= 6 and players >= 10 then
return
end
tier = (isOpenRoom and isFreshEnoughTier3) and 3 or 4
weight = 620 + ((t2Lo - secs) * 50) + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty
elseif isActiveBoss then
if isFreshAliveTier2 then
tier = 2
local baseOpenAlive = isHydra and 140 or 380
weight = baseOpenAlive + hpHighBonus + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty + (math.abs(secs) * 2.0)
elseif isOpenRoom and isFreshEnoughTier3 then
tier = 3
weight = 420 + hpHighBonus + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty + (math.abs(secs) * 2.0)
elseif isHydra and (hpPctCand == nil or hpPctCand >= 35) then
tier = 3
weight = 560 + hpHighBonus + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty + (math.abs(secs) * 2.2)
else
tier = 4
weight = 620 + hpHighBonus + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty + (math.abs(secs) * 2.2)
end
elseif isChestOnly then
local isFreshChestT3 = isOpenRoom and (repAge <= 120 or hasRecentBotHeartbeat)
tier = isFreshChestT3 and 3 or 4
local chestBonus = math.min(6, math.max(1, chests)) * 30
weight = 180 + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + crowdPenalty + (math.min(180, repAge) * 1.5) - chestBonus
elseif secs > t2Hi and secs <= 75 then
tier = (isOpenRoom and isFreshEnoughTier3) and 3 or 4
local nearCurve = (secs - t2Hi) * 12
weight = 220 + nearCurve + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty
elseif secs > 75 and secs <= 150 then
tier = (isOpenRoom and isFreshEnoughTier3) and 4 or 5
weight = 360 + ((secs - 75) * 4) + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty
else
local t5MaxSec = isHydra and 240 or 190
if secs > t5MaxSec then
return
end
if players < 1 or players > maxP or liveBotCount >= 3 or localOccCnt > 0 or localClaimed > 0 then
return
end
tier = 5
local baseT5 = isHydra and 140 or 380
weight = baseT5 + (players > 8 and 300 or 0) + fullSniperPenAll + bossBonus + openSlotBonus + freshPenalty + wavePenalty + crowdPenalty + (math.max(0, secs - 150) * 1.5)
end
local resolvedSpawnMsCand = tonumber(spawnAtMsRaw)
if (not resolvedSpawnMsCand or resolvedSpawnMsCand <= 0) and (not isChestOnly) then
local nowMsCand = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or (nowEpoch * 1000)
resolvedSpawnMsCand = nowMsCand + (secs * 1000)
end
local isFreshAlive = (not isChestOnly) and isVerifiedAlive
and secs >= minAliveSec
and (effectivePlayers <= 8)
and (hasRecentBotHeartbeat or (repSec > 0 and repAge <= 1800) or (wave == 1 and repSec == 0))
local candObj = {
jobId = jid,
placeId = pid,
bossType = isHydra and "Hydra" or "Sea King",
isConfirmedHydra = (isHydra and isConfirmed == true),
secLeft = secs,
spawnAtMs = resolvedSpawnMsCand,
bossHpPct = hpPctCand,
liveBotCount = liveBotCount,
dispatchedCount = dispatchedCnt,
scoredAt = nowT,
playerCount = players,
maxPlayers = maxP,
chestsRemaining = chests,
tier = tier,
isActiveBoss = isActiveBoss,
isFreshAlive = isFreshAlive,
isImminent90 = isImminent90,
is5mWindow = is5mWindow,
isWithinLead = isWithinLead,
isScheduledState = isScheduledState,
hasRecentBotHeartbeat = hasRecentBotHeartbeat,
isChestHarvest = isChestOnly,
repSec = repSec,
repAge = repAge,
wave = wave,
_weight = weight
}
local prevIdx = bestByJob[jid]
if not prevIdx then
table.insert(allCandidates, candObj)
bestByJob[jid] = #allCandidates
else
local prevCand = allCandidates[prevIdx]
local isStrictlyFresher = prevCand and (repSec > 0) and (repSec > ((tonumber(prevCand.repSec) or 0) + 3))
if prevCand and (isStrictlyFresher or (candObj.tier < prevCand.tier) or (candObj.tier == prevCand.tier and candObj._weight < prevCand._weight)) then
allCandidates[prevIdx] = candObj
end
end
end
local queueRejectedJobs = {}
local queueUpdatedAtByJob = {}
local queueActiveCountdownByJob = {}
pcall(function()
local okQ, qRes = ApiClient:GetBossQueue(forceRefresh)
nowT = tick()
nowEpoch = (type(ApiClient.GetNowEpoch) == "function") and ApiClient:GetNowEpoch() or math.floor(workspace:GetServerTimeNow())
if okQ and type(qRes) == "table" then
queueFetchOk = true
local cacheAge = math.max(0, nowEpoch - (tonumber(ApiClient._LastBossQueueEpoch) or nowEpoch))
if type(qRes.activeBots) == "table" then
local myAccLowP = tostring((game.Players.LocalPlayer and game.Players.LocalPlayer.Name) or ""):lower()
for _, bot in ipairs(qRes.activeBots) do
local bJid = (type(bot) == "table" and ApiClient:NormalizeJobId(bot.jobId)) or ""
local bAccP = (type(bot) == "table" and tostring(bot.account or bot.user or ""):lower()) or ""
if #bJid >= 32 and (bAccP == "" or bAccP ~= myAccLowP) then
local ls = (type(ApiClient.ParseEpochSeconds) == "function") and ApiClient:ParseEpochSeconds(bot.lastSeen) or (tonumber(bot.lastSeen) or 0)
local bAge = (ls > 0) and math.max(0, nowEpoch - ls) or 9999
if bAge <= 90 then
local info = activeBotsByJob[bJid]
if not info then
activeBotsByJob[bJid] = { count = 1, freshestAge = bAge }
else
info.count = info.count + 1
if bAge < info.freshestAge then info.freshestAge = bAge end
end
end
end
end
end
local queueSeenJobs = {}
if type(qRes.rejectedJobs) == "table" then
for rJidRaw, rReason in pairs(qRes.rejectedJobs) do
local rJid = ApiClient:NormalizeJobId(rJidRaw)
if #rJid >= 32 then
queueSeenJobs[rJid] = true
queueRejectedJobs[rJid] = rReason
if rReason == "dead" and type(ApiClient._DeleteLocalBossTimersForJob) == "function" then
ApiClient:_DeleteLocalBossTimersForJob(rJid)
end
end
end
end
local qList = qRes.bosses or qRes.queue or qRes.servers or (type(qRes.data) == "table" and (qRes.data.bosses or qRes.data.queue or qRes.data.servers)) or qRes.data or (qRes[1] and qRes) or {}
if type(qList) == "table" then
for _, item in ipairs(qList) do
if type(item) == "table" then
local qItemJid = ApiClient:NormalizeJobId(item.jobId)
local qStL = tostring(item.state or item.status or ""):lower()
local qActL = tostring(item.action or ""):lower()
local qIsChestSt = (qStL == "chest_available" or qStL == "chest" or qStL == "chests" or qStL == "loot" or qStL == "lootable" or qStL == "chest_ready" or qStL == "dropped" or qActL == "harvest_chests")
local qRawCh = tonumber(item.chestsRemaining or item.chestsLeft or item.chestCount or item.unopenedChests)
local qHasPosChest = (qRawCh ~= nil and qRawCh > 0) or (qRawCh == nil and (item.hasChest == true or item.hasChests == true or qIsChestSt))
local qUpdSec = 0
if #qItemJid >= 32 then
queueSeenJobs[qItemJid] = true
qUpdSec = (type(ApiClient.ParseEpochSeconds) == "function") and ApiClient:ParseEpochSeconds(item.lastUpdated or item.reportedAt) or (tonumber(item.lastUpdated or item.reportedAt) or 0)
if qUpdSec > (queueUpdatedAtByJob[qItemJid] or 0) then
queueUpdatedAtByJob[qItemJid] = qUpdSec
end
local qIsTermBad = (qStL == "ended" or qStL == "cooldown" or qStL == "cleared" or qStL == "expired" or qStL == "removed" or qStL == "completed" or qStL == "blacklisted" or qStL == "blocked" or qStL == "banned" or qStL == "full" or qStL == "shutdown" or qStL == "closed" or qStL == "crashed")
local qIsDeadBoss = (qStL == "killed" or qStL == "dead" or qStL == "defeated")
if qIsTermBad or (qIsDeadBoss and not qHasPosChest) or (qIsChestSt and not qHasPosChest) then
queueRejectedJobs[qItemJid] = "dead"
if type(ApiClient._DeleteLocalBossTimersForJob) == "function" then
ApiClient:_DeleteLocalBossTimersForJob(qItemJid)
end
end
end
do
local dCnt = tonumber(item.dispatchedCount) or (type(item.dispatchedAccounts) == "table" and #item.dispatchedAccounts) or 0
local rawSec = tonumber(item.secondsLeft or item.secondsUntilSpawn or item.secondsRemaining or item.remainingSeconds)
local itemSpawnMs = tonumber(item.spawnAtMs) or 0
if itemSpawnMs <= 0 then
local rawSpF = tonumber(item.spawnTimestamp or item.spawnAtEpoch) or 0
if rawSpF > 1e11 then
itemSpawnMs = rawSpF
elseif rawSpF > 0 then
itemSpawnMs = rawSpF * 1000
end
end
local adjSec
if itemSpawnMs > 0 and not qIsChestSt then
local nowMsF = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or (nowEpoch * 1000)
adjSec = (itemSpawnMs - nowMsF) / 1000
else
adjSec = (rawSec ~= nil) and (rawSec - cacheAge) or nil
end
local qRepAgeCd = (qUpdSec > 0) and math.max(0, nowEpoch - qUpdSec) or 9999
if #qItemJid >= 32 and (not qIsChestSt) and (not qHasPosChest) and qRepAgeCd <= 120 and adjSec ~= nil and adjSec > 0 and adjSec <= 3600 then
queueActiveCountdownByJob[qItemJid] = { sec = adjSec, repAge = qRepAgeCd, updatedAt = qUpdSec }
end
local qChests = (qRawCh ~= nil) and qRawCh or ((item.hasChest == true or item.hasChests == true) and 1 or nil)
considerCandidate(
item.jobId,
item.placeId,
item.bossType,
adjSec,
item.playerCount or item.players or item.playing,
item.wave,
item.lastUpdated or item.reportedAt,
qChests,
item.state or item.status,
item.action,
item.isConfirmedHydra,
dCnt,
item.maxPlayers or item.MaxPlayers,
item.bossHpPct,
(itemSpawnMs > 0) and itemSpawnMs or nil
)
end
end
end
end
getgenv()._LastQueueSeenJobsTmp = queueSeenJobs
end
end)
pcall(function()
local seenQ = getgenv()._LastQueueSeenJobsTmp or {}
getgenv()._LastQueueSeenJobsTmp = nil
if type(ApiClient.GetLocalBossTimers) == "function" then
local localTimers = ApiClient:GetLocalBossTimers()
for _, rec in pairs(localTimers) do
if type(rec) == "table" and rec.jobId then
local recJidNorm = ApiClient:NormalizeJobId(rec.jobId)
local savedAt = tonumber(rec.savedAt) or nowEpoch
local localAge = math.max(0, nowEpoch - savedAt)
local isFresherLocal = (not queueRejectedJobs[recJidNorm]) and (savedAt > ((queueUpdatedAtByJob[recJidNorm] or 0) + 3)) and (localAge <= 180)
if (not queueRejectedJobs[recJidNorm]) and ((not seenQ[recJidNorm]) or isFresherLocal) then
local spawnAtMsL = tonumber(rec.spawnAtMs) or 0
local spawnAt = tonumber(rec.spawnAtEpoch) or 0
if spawnAtMsL <= 0 and spawnAt > 0 then spawnAtMsL = spawnAt * 1000 end
local secRealtime = nil
if spawnAtMsL > 0 then
local nowMsL = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or (nowEpoch * 1000)
secRealtime = (spawnAtMsL - nowMsL) / 1000
elseif tonumber(rec.secondsRemaining) ~= nil then
secRealtime = tonumber(rec.secondsRemaining) - math.max(0, nowEpoch - savedAt)
end
if secRealtime ~= nil then
local bLowLocal = tostring(rec.bossType or ""):lower()
local isGsLocal = (bLowLocal:find("ghost", 1, true) ~= nil)
if not isGsLocal then
local botInfoLoc = activeBotsByJob[recJidNorm] or activeBotsByJob[rec.jobId]
local hasWarmBotLoc = (botInfoLoc and botInfoLoc.freshestAge <= 300) or false
local recChestsLoc = tonumber(rec.chestsRemaining) or 0
if tostring(rec.state or ""):lower() == "chest_available" and localAge <= 150 and recChestsLoc > 0 then
considerCandidate(
rec.jobId,
rec.placeId or 6381829480,
rec.bossType,
0,
rec.playerCount or 4,
1,
rec.savedAt or nowEpoch,
recChestsLoc,
"chest_available",
"harvest_chests",
rec.isConfirmedHydra,
0,
nil,
nil,
(spawnAtMsL > 0) and spawnAtMsL or nil
)
elseif tostring(rec.state or ""):lower() ~= "chest_available" then
local stAuto = (secRealtime <= 0)
and (((rec.state == "spawned" and localAge <= 120) or hasWarmBotLoc) and "spawned" or "scheduled")
or (((secRealtime <= 90) or (secRealtime <= 150 and localAge <= 1800)) and "imminent" or "scheduled")
considerCandidate(
rec.jobId,
rec.placeId or 6381829480,
rec.bossType,
secRealtime,
rec.playerCount or 4,
1,
rec.savedAt or nowEpoch,
0,
stAuto,
nil,
rec.isConfirmedHydra,
0,
nil,
nil,
(spawnAtMsL > 0) and spawnAtMsL or nil
)
end
end
end
end
end
end
end
end)
local hasTier1 = false
for _, c in ipairs(allCandidates) do
if c.tier == 1 or c.tier == 2 then hasTier1 = true break end
end
local allowTargetFallback = (not hasTier1 and not queueFetchOk)
or (#allCandidates == 0 and (nowT - (tonumber(getgenv()._LastBossTargetFallbackTick) or 0)) >= 12.0)
if allowTargetFallback then
getgenv()._LastBossTargetFallbackTick = nowT
pcall(function()
local okT, tRes = ApiClient:GetBossTarget(reqMaxLead)
nowT = tick()
nowEpoch = (type(ApiClient.GetNowEpoch) == "function") and ApiClient:GetNowEpoch() or math.floor(workspace:GetServerTimeNow())
if okT and type(tRes) == "table" and tRes.ready and type(tRes.target) == "table" then
local t = tRes.target
local dCnt = (type(t.dispatchedAccounts) == "table" and #t.dispatchedAccounts) or 0
local tRawCh = tonumber(t.chestsRemaining or t.chestsLeft or t.chestCount or t.unopenedChests)
local tChests = (tRawCh ~= nil) and tRawCh or ((t.hasChest == true or t.hasChests == true) and 1 or nil)
considerCandidate(
t.jobId,
t.placeId,
t.bossType,
tRes.secondsUntilSpawn or t.secondsLeft or t.secondsUntilSpawn,
t.playerCount or t.players or t.playing,
t.wave,
t.lastUpdated or t.reportedAt,
tChests,
t.state or t.status or tRes.action,
tRes.action,
t.isConfirmedHydra,
dCnt,
t.maxPlayers or t.MaxPlayers
)
end
end)
end
if not freshAliveOnly and type(ApiClient.GetHydraFloatingChests) == "function" then
pcall(function()
local floatingList = ApiClient:GetHydraFloatingChests(forceRefresh == true)
if type(floatingList) == "table" and #floatingList > 0 then
local nowMsT0 = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local validT0 = {}
local seenT0 = {}
for _, item in ipairs(floatingList) do
if type(item) == "table" then
local stT0 = tostring(item.status or "floating"):lower()
local rawJidT0 = tostring(item.jobId or "")
local jidT0 = ApiClient:NormalizeJobId(rawJidT0)
local pidT0 = tonumber(item.placeId) or 6381829480
local rawBtT1 = tostring(item.bossType or "Hydra")
local normBtT1 = (type(getgenv()._NormalizeSeaBossName) == "function" and getgenv()._NormalizeSeaBossName(rawBtT1)) or ((rawBtT1:lower():find("king", 1, true) ~= nil) and "Sea King" or "Hydra")
if stT0 ~= "sunk" and normBtT1 == "Hydra" and #jidT0 >= 32 and jidT0 ~= curJobId and pidT0 == 6381829480 and not seenT0[jidT0] then
local sinkAtRaw = tonumber(item.sinkAt) or 0
local sinkAtMsT0 = (sinkAtRaw > 0 and sinkAtRaw < 1e11) and (sinkAtRaw * 1000) or sinkAtRaw
local remSinkSec = (sinkAtMsT0 > 0) and ((sinkAtMsT0 - nowMsT0) / 1000) or (tonumber(item.secondsUntilSink or item.sinkSeconds) or 0)
local luRawT0 = tonumber(item.lastUpdated or item.updatedAt or item.killedAt) or 0
local luMsT0 = (luRawT0 > 0 and luRawT0 < 1e11) and (luRawT0 * 1000) or luRawT0
local killedRawT0 = tonumber(item.killedAt) or 0
local killedMsT0 = (killedRawT0 > 0 and killedRawT0 < 1e11) and (killedRawT0 * 1000) or killedRawT0
local freshOkT0 = not (luMsT0 > 0 and (nowMsT0 - luMsT0) > 380000)
if freshOkT0 and item.hasExactSinkClock ~= true and killedMsT0 > 0 and (nowMsT0 - killedMsT0) > 260000 then
freshOkT0 = false
end
local cdT0 = type(queueActiveCountdownByJob) == "table" and queueActiveCountdownByJob[jidT0] or nil
local isWrongTimeCountdown = (cdT0 ~= nil) and ((tonumber(cdT0.sec) or 9999) < 3000)
local pT0 = tonumber(item.playerCount or item.players) or 5
if livePlayerMap[jidT0] ~= nil then
pT0 = math.max(pT0, livePlayerMap[jidT0])
end
local isFailedT0 = (failedCooldown[jidT0] and nowT < failedCooldown[jidT0]) or (failedCooldown[rawJidT0] and nowT < failedCooldown[rawJidT0])
local isExcludedT0 = excludeSet and (excludeSet[jidT0] or excludeSet[rawJidT0])
local minSinkT0 = (item.hasExactSinkClock == true) and math.max(30, math.floor(avgTp + 18)) or math.max(40, math.floor(avgTp + 25))
if remSinkSec >= minSinkT0 and remSinkSec <= 380
and freshOkT0
and not isWrongTimeCountdown
and pT0 >= 1 and pT0 <= 12
and not isFailedT0
and not isExcludedT0
and not sharedFailed[jidT0]
and not (type(ApiClient.HasAccountLootedHydraChest) == "function" and ApiClient:HasAccountLootedHydraChest(jidT0, sinkAtMsT0, item.lootedAccounts)) then
seenT0[jidT0] = true
table.insert(validT0, {
jid = jidT0,
pid = pidT0,
bossType = normBtT1,
remSinkSec = remSinkSec,
sinkAtMs = (sinkAtMsT0 > 0) and sinkAtMsT0 or (nowMsT0 + remSinkSec * 1000),
killedAtMs = killedMsT0,
players = pT0,
chests = math.max(1, tonumber(item.chestsRemaining or item.chestsCount) or 1),
hasExact = (item.hasExactSinkClock == true),
lootedAccounts = item.lootedAccounts,
serverCode = tostring(item.serverCode or jidT0:gsub("%-", ""):sub(1, 6))
})
end
end
end
end
local lastT0Job = ApiClient:NormalizeJobId(getgenv()._LastTier0HydraJobId or "")
for _, v0 in ipairs(validT0) do
local isHydraT1 = (v0.bossType == "Hydra")
local w0 = 100 + (isHydraT1 and -1500 or -100) + (v0.players * 35)
if v0.players >= 12 then w0 = w0 + 1800 end
if v0.hasExact then w0 = w0 - 600 end
if v0.remSinkSec >= 35 and v0.remSinkSec <= 290 then w0 = w0 - 100 end
if #validT0 >= 2 and lastT0Job ~= "" and v0.jid == lastT0Job then
w0 = w0 + 200
end
local candT0 = {
jobId = v0.jid,
placeId = v0.pid,
bossType = v0.bossType,
isConfirmedHydra = isHydraT1,
secLeft = 0,
scoredAt = nowT,
playerCount = v0.players,
maxPlayers = 12,
chestsRemaining = v0.chests,
tier = 1,
isActiveBoss = false,
isFreshAlive = false,
isImminent90 = false,
is5mWindow = false,
isWithinLead = true,
isScheduledState = false,
hasRecentBotHeartbeat = true,
isChestHarvest = true,
isIslandChestTier1 = true,
isHydraChestTier0 = true,
allowHydraChestRejoin = true,
sinkAtMs = v0.sinkAtMs,
sinkSec = math.floor(v0.remSinkSec),
killedAtMs = v0.killedAtMs,
serverCode = v0.serverCode,
hasExactSinkClock = v0.hasExact,
lootedAccounts = v0.lootedAccounts,
repSec = nowEpoch,
repAge = 0,
wave = 1,
_weight = w0
}
local prevIdx0 = bestByJob[v0.jid]
if not prevIdx0 then
table.insert(allCandidates, candT0)
bestByJob[v0.jid] = #allCandidates
else
allCandidates[prevIdx0] = candT0
end
end
end
end)
end
table.sort(allCandidates, function(a, b)
if a.tier ~= b.tier then return a.tier < b.tier end
return a._weight < b._weight
end)
local topPool = {}
for i = 1, math.min(40, #allCandidates) do
table.insert(topPool, allCandidates[i])
end
local qTick = tonumber(ApiClient._LastBossQueueFetchTick)
getgenv()._LastPriorityBossFetchTick = (queueFetchOk and qTick and qTick > 0 and (nowT - qTick) < 5) and qTick or nowT
getgenv()._RankedPriorityBossPool = topPool
getgenv()._LastPriorityBossFetchEmpty = (#topPool == 0)
if type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(1)
end
sharedFailed = (type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
occBoss = (type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {}, pendingClaimCounts = {} }
local bestCand = nil
local filtered = {}
for _, c in ipairs(topPool) do
local isGsF = (c.bossType == "Ghost Ship")
local isT1F = (c.isIslandChestTier1 == true or c.isHydraChestTier0 == true or (c.tier == 1 and c.isChestHarvest == true))
local cMaxLeadF = (c.bossType == "Hydra") and math.min(240, math.max(210, tonumber(Settings and Settings.hdJoinLeadTime) or 240)) or math.min(190, math.max(150, tonumber(Settings and Settings.skJoinLeadTime) or 190))
local cLocalOccF = (occBoss.counts and tonumber(occBoss.counts[c.jobId])) or 0
local cClaimsF = (occBoss.pendingClaimCounts and tonumber(occBoss.pendingClaimCounts[c.jobId])) or 0
local rawPF = tonumber(c.playerCount) or 99
local effPF = (tonumber(c.playerCount) or 0) + (isT1F and 0 or cClaimsF)
local maxPF = tonumber(c.maxPlayers) or 12
local effCapOkF = (rawPF >= 1 and rawPF <= 12 and rawPF <= maxPF)
local localTabOkF = isT1F or (cLocalOccF < maxLocalBossTabs)
local fullOkF = true
local allowRevF = (c.wave == 1 and ((c.isChestHarvest == true and (tonumber(c.repAge) or 9999) <= 180) or (c.isChestHarvest ~= true and (tonumber(c.repAge) or 9999) <= 4200)))
local t1SinkOkF = true
if isT1F then
local nowMsF1 = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local sAtF1 = tonumber(c.sinkAtMs) or 0
local remSinkF1 = (sAtF1 > 0) and ((sAtF1 - nowMsF1) / 1000) or ((tonumber(c.sinkSec) or 0) - math.max(0, nowT - (tonumber(c.scoredAt) or nowT)))
local minSinkF1 = (c.hasExactSinkClock == true) and math.max(30, math.floor(avgTp + 18)) or math.max(40, math.floor(avgTp + 25))
if remSinkF1 < minSinkF1 or remSinkF1 > 315 then
t1SinkOkF = false
end
end
if (not isGsF)
and t1SinkOkF
and (not excludeSet or (not excludeSet[c.jobId]))
and (not sharedFailed[c.jobId])
and (not ((isT1F or c.isChestHarvest == true) and type(ApiClient.HasAccountLootedHydraChest) == "function" and ApiClient:HasAccountLootedHydraChest(c.jobId, c.sinkAtMs, c.lootedAccounts)))
and (not ApiClient:IsServerVisited(c.jobId, 3600, true, allowRevF, isT1F, c.spawnAtMs))
and localTabOkF
and effCapOkF and fullOkF
and (not freshAliveOnly or (c.isFreshAlive and not c.isChestHarvest))
and tierAllowedBySweep(c.tier)
and (c.isChestHarvest == true or (tonumber(c.secLeft) or 0) <= cMaxLeadF) then
table.insert(filtered, c)
end
end
if #filtered > 0 then
bestCand = selectBestFromList(filtered, myUserId)
end
if not freshAliveOnly and not excludeGS and not excludeSet and reqMaxLead >= 90 then
getgenv()._CachedPriorityBossResult = bestCand
end
return bestCand
end
local function findValidServer(targetPlaceId, allowFallback, excludeSet)
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(5)
end
if ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and ApiClient.SyncServers then
ApiClient:FetchVisitedServersAsync()
end
local currentJobId = ApiClient:NormalizeJobId(game.JobId)
local currentPlaceId = tonumber(targetPlaceId) or game.PlaceId
local myUidValid = tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0
local hopOffValid = tonumber(getgenv()._HopSlotOffset) or 0
local failedCooldown = getgenv()._FailedServersCooldown or {}
local sharedFailedValid = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
local occValid = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {}, pendingClaimCounts = {} }
local claimedValid = occValid.pendingClaimCounts or {}
if currentPlaceId == 6381829480 then
local prioSrv = findPriorityBossServer(math.clamp(tonumber(Settings and Settings.hdJoinLeadTime) or 240, 150, 240), false, false, true, excludeSet)
if prioSrv and prioSrv.jobId and ApiClient:NormalizeJobId(prioSrv.jobId) ~= currentJobId then
return {
JobId = prioSrv.jobId,
PlaceId = prioSrv.placeId,
PlayerCount = prioSrv.playerCount,
IsBossPriority = true,
IsSkHdBoss = (prioSrv.bossType == "Hydra" or prioSrv.bossType == "Sea King"),
BossType = prioSrv.bossType,
SecondsLeft = prioSrv.secLeft,
Tier = prioSrv.tier,
IsChestHarvest = (prioSrv.isChestHarvest == true),
IsIslandChestTier1 = (prioSrv.isIslandChestTier1 == true or prioSrv.isHydraChestTier0 == true),
IsHydraChestTier0 = (prioSrv.isIslandChestTier1 == true or prioSrv.isHydraChestTier0 == true),
SinkSeconds = tonumber(prioSrv.sinkSec) or nil,
ServerCode = prioSrv.serverCode,
ChestsRemaining = tonumber(prioSrv.chestsRemaining) or 0
}
end
end
local servers = {}
local fallbackServers = {}
if currentPlaceId == game.PlaceId then
local nowGl = tick()
local nowEpochGl = ApiClient:GetNowEpoch()
local cachedGl = getgenv()._CachedGetServerLists
local glCachePath = "TestHubSaveKingLegacy/server_lists_cache.json"
local glLockPath = "TestHubSaveKingLegacy/server_lists_cache.lock"
if type(cachedGl) == "table" and cachedGl.placeId == currentPlaceId and (nowGl - (cachedGl.tick or 0)) < 25 then
servers = cachedGl.servers or {}
else
local gotDiskGl = false
local staleDiskGl = nil
if safeIsFile(glCachePath) then
local rawGlD = safeReadFile(glCachePath)
if rawGlD and #rawGlD > 2 then
local okGlD, decGlD = pcall(HttpService.JSONDecode, HttpService, rawGlD)
if okGlD and type(decGlD) == "table" and tonumber(decGlD.placeId) == currentPlaceId and type(decGlD.servers) == "table" then
local ageGlD = nowEpochGl - (tonumber(decGlD.fetchedAt) or 0)
if ageGlD >= -5 and ageGlD < 25 and #decGlD.servers > 0 then
servers = decGlD.servers
getgenv()._CachedGetServerLists = { placeId = currentPlaceId, tick = nowGl - math.max(0, ageGlD), servers = servers }
gotDiskGl = true
elseif ageGlD >= -5 and ageGlD < 60 and #decGlD.servers > 0 then
staleDiskGl = decGlD.servers
end
end
end
end
if not gotDiskGl and nowGl >= (getgenv()._GetServerListsBackoffUntil or 0) then
local myUidGl = tostring(tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0)
local glLocked = false
if safeIsFile(glLockPath) then
local rawGlLock = safeReadFile(glLockPath) or ""
local glOwner, glTsStr = rawGlLock:match("^([^:]+):(%d+)$")
local glLockTs = tonumber(glTsStr or rawGlLock) or 0
if glLockTs > 0 and glOwner ~= myUidGl and (nowEpochGl - glLockTs) >= -2 and (nowEpochGl - glLockTs) < 3 then
glLocked = true
end
end
if glLocked then
if staleDiskGl then servers = staleDiskGl end
else
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(glLockPath, myUidGl .. ":" .. tostring(nowEpochGl))
end)
pcall(function()
local networkModule = game.ReplicatedStorage:FindFirstChild("Chest")
and game.ReplicatedStorage.Chest:FindFirstChild("Assets")
and game.ReplicatedStorage.Chest.Assets:FindFirstChild("Modules")
and game.ReplicatedStorage.Chest.Assets.Modules:FindFirstChild("Network")
if networkModule and networkModule:FindFirstChild("ClientNetwork") and networkModule.ClientNetwork:FindFirstChild("GetServerLists") then
local res = nil
local _glDone = false
task.spawn(function() pcall(function() res = networkModule.ClientNetwork.GetServerLists:InvokeServer() end) _glDone = true end)
local _glT0 = tick()
while not _glDone and (tick() - _glT0) < 1.2 do task.wait(0.05) end
if _glDone and type(res) == "table" then
servers = res
getgenv()._CachedGetServerLists = { placeId = currentPlaceId, tick = tick(), servers = res }
local compactGl = {}
for _, sIt in pairs(res) do
if type(sIt) == "table" and (sIt.JobId or sIt.jobId) then
compactGl[#compactGl + 1] = {
JobId = sIt.JobId or sIt.jobId,
PlaceId = tonumber(sIt.PlaceId) or currentPlaceId,
PlayerCount = tonumber(sIt.PlayerCount or sIt.GetPlayers or sIt.Playing) or 0,
MaxPlayers = tonumber(sIt.MaxPlayers or sIt.maxPlayers) or 12,
CreatedAt = sIt.CreatedAt or sIt.ServerOsTime
}
end
end
if #compactGl > 0 then
local glPidW = currentPlaceId
task.spawn(function()
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(glCachePath, HttpService:JSONEncode({
placeId = glPidW,
fetchedAt = ApiClient:GetNowEpoch(),
servers = compactGl
}))
end)
end)
end
elseif not _glDone then
getgenv()._GetServerListsBackoffUntil = tick() + 30
if staleDiskGl then servers = staleDiskGl end
end
end
end)
end
end
end
end
if type(servers) == "table" and next(servers) then
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(2)
end
sharedFailedValid = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
occValid = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {}, pendingClaimCounts = {} }
claimedValid = occValid.pendingClaimCounts or {}
local validServers = {
group1 = {}, group3 = {}, group4 = {}, group5 = {}, group6 = {}, group10 = {}, group9 = {}
}
for _, server in pairs(servers) do
if type(server) == "table"
and (server.CreatedAt or server.ServerOsTime)
and (server.JobId or server.jobId)
and (server.PlayerCount or server.GetPlayers or server.Playing) then
local rawGlJid = server.JobId or server.jobId
local srvPlaceId = tonumber(server.PlaceId) or currentPlaceId
local uptime = calculateServerUptime(server)
local jobId = ApiClient:NormalizeJobId(rawGlJid)
local players = tonumber(server.PlayerCount or server.GetPlayers or server.Playing) or 0
local maxP = tonumber(server.MaxPlayers or server.maxPlayers) or 12
local isVisited = ApiClient:IsServerVisited(jobId, 3600)
local isCooldown = (failedCooldown[jobId] and (tick() < failedCooldown[jobId])) or (failedCooldown[rawGlJid] and (tick() < failedCooldown[rawGlJid])) or (sharedFailedValid[jobId] ~= nil)
local isLocalOccGl = ((occValid.counts and occValid.counts[jobId]) or 0) > 0
local isRemoteBotGl = (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[jobId] or 0) > 0)
local effPGl = players + (tonumber(claimedValid[jobId]) or 0)
if srvPlaceId == currentPlaceId
and jobId ~= ""
and jobId ~= currentJobId
and not (excludeSet and (excludeSet[jobId] or excludeSet[rawGlJid]))
and not isVisited
and not isCooldown
and not isLocalOccGl
and not isRemoteBotGl
and players >= 2
and players < 12
and players < maxP
and players <= 9
and effPGl < 10
and effPGl < maxP
and uptime >= 0
and uptime < 28800 then
server.JobId = rawGlJid
server.PlaceId = srvPlaceId
table.insert(fallbackServers, server)
if uptime >= 4*60*60 + 14*60 and uptime <= 4*60*60 + 27*60 then
table.insert(validServers.group1, server)
elseif uptime >= 53*60 and uptime <= 1*60*60 + 4*60 then
table.insert(validServers.group3, server)
elseif uptime >= 1*60*60 + 59*60 and uptime <= 2*60*60 + 11*60 then
table.insert(validServers.group4, server)
elseif uptime >= 3*60*60 + 6*60 and uptime <= 3*60*60 + 18*60 then
table.insert(validServers.group5, server)
elseif uptime >= 5*60*60 + 21*60 and uptime <= 5*60*60 + 34*60 then
table.insert(validServers.group6, server)
elseif uptime >= 6*60*60 + 29*60 and uptime <= 6*60*60 + 42*60 then
table.insert(validServers.group10, server)
elseif uptime >= 7*60*60 + 36*60 and uptime <= 7*60*60 + 49*60 then
table.insert(validServers.group9, server)
end
end
end
end
local function pickSmartCandidate(list, idealUptimeSec)
if not list or #list == 0 then return nil end
local scored = {}
for _, srv in ipairs(list) do
local pCnt = tonumber(srv.PlayerCount or srv.GetPlayers or srv.Playing) or 5
local up = calculateServerUptime(srv)
local capScore = (pCnt <= 6 and 50) or (pCnt == 7 and 42) or (pCnt == 8 and 10) or (pCnt == 9 and -18) or -35
local ageScore = (up >= 1200 and up <= 21600) and 15 or 0
local timeScore = 0
if idealUptimeSec then
timeScore = math.max(0, 8 - (math.abs(up - idealUptimeSec) / 90))
end
table.insert(scored, { srv = srv, score = capScore + ageScore + timeScore })
end
table.sort(scored, function(a, b) return a.score > b.score end)
local topK = math.min(24, #scored)
local hopRngSc = getgenv()._HopRng
if not hopRngSc then hopRngSc = Random.new(); getgenv()._HopRng = hopRngSc end
return scored[hopRngSc:NextInteger(1, topK)].srv
end
local priorityGroups = {
{ name = "group1", ideal = 4*60*60 + 18*60 },
{ name = "group3", ideal = 55*60 },
{ name = "group4", ideal = 2*60*60 + 2*60 },
{ name = "group5", ideal = 3*60*60 + 9*60 },
{ name = "group6", ideal = 5*60*60 + 25*60 },
{ name = "group10", ideal = 6*60*60 + 32*60 },
{ name = "group9", ideal = 7*60*60 + 39*60 }
}
for _, grp in ipairs(priorityGroups) do
if #validServers[grp.name] > 0 then
return pickSmartCandidate(validServers[grp.name], grp.ideal)
end
end
end
if ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and type(ApiClient.GetPoolServer) == "function" then
local okPool, poolRes = pcall(function()
local ok, data = ApiClient:GetPoolServer(currentPlaceId)
return ok and data or nil
end)
if okPool and type(poolRes) == "table" and poolRes.success then
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(2)
end
sharedFailedValid = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
occValid = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {}, pendingClaimCounts = {} }
claimedValid = occValid.pendingClaimCounts or {}
local toTry = {}
if type(poolRes.server) == "table" and (poolRes.server.JobId or poolRes.server.jobId) then
table.insert(toTry, poolRes.server)
end
if type(poolRes.candidates) == "table" then
for _, cand in ipairs(poolRes.candidates) do
if type(cand) == "table" and (cand.JobId or cand.jobId) then
table.insert(toTry, cand)
end
end
end
local poolScored = {}
for _, srv in ipairs(toTry) do
local rawPJid = srv.JobId or srv.jobId
local jid = ApiClient:NormalizeJobId(rawPJid)
local isCooldown = (failedCooldown[jid] and (tick() < failedCooldown[jid])) or (failedCooldown[rawPJid] and (tick() < failedCooldown[rawPJid])) or (sharedFailedValid[jid] ~= nil)
local isVisited = ApiClient:IsServerVisited(jid, 3600)
local isLocalOccPool = ((occValid.counts and occValid.counts[jid]) or 0) > 0
local isRemoteBotPool = (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[jid] or 0) > 0)
local pCnt = tonumber(srv.PlayerCount or srv.playerCount or srv.players or srv.playing) or 99
local maxP = tonumber(srv.MaxPlayers or srv.maxPlayers) or 12
local effPPool = pCnt + (tonumber(claimedValid[jid]) or 0)
if jid ~= "" and jid ~= currentJobId and not (excludeSet and (excludeSet[jid] or excludeSet[rawPJid])) and not isVisited and not isCooldown and not isLocalOccPool and not isRemoteBotPool and pCnt >= 2 and pCnt < 12 and pCnt < maxP and pCnt <= 9 and effPPool < 10 and effPPool < maxP then
local sc = ((pCnt >= 3 and pCnt <= 7) and 20 or 10) - ((tonumber(srv.Ping) or 100) / 100)
table.insert(poolScored, { srv = srv, rawJid = rawPJid, sc = sc })
end
end
if #poolScored > 0 then
table.sort(poolScored, function(a, b) return a.sc > b.sc end)
local topP = math.min(24, #poolScored)
local hopRngP = getgenv()._HopRng
if not hopRngP then hopRngP = Random.new(); getgenv()._HopRng = hopRngP end
local pickIdx = (topP > 1) and hopRngP:NextInteger(1, topP) or 1
local bestPoolEntry = poolScored[pickIdx]
local bestPoolSrv = bestPoolEntry.srv
return {
JobId = tostring(bestPoolEntry.rawJid),
PlaceId = tonumber(bestPoolSrv.PlaceId or bestPoolSrv.placeId) or currentPlaceId,
PlayerCount = tonumber(bestPoolSrv.PlayerCount or bestPoolSrv.playerCount or bestPoolSrv.players or bestPoolSrv.playing) or 2,
CreatedAt = ApiClient:GetNowEpoch(),
Ping = bestPoolSrv.Ping
}
end
end
end
if #fallbackServers > 0 then
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(2)
end
sharedFailedValid = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
occValid = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
local fbScored = {}
for _, srv in ipairs(fallbackServers) do
local fbJid = ApiClient:NormalizeJobId(srv.JobId or srv.jobId)
local isRemoteBotFb = (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[fbJid] or 0) > 0)
if fbJid ~= "" and (not sharedFailedValid[fbJid]) and (not isRemoteBotFb) and (not ApiClient:IsServerVisited(fbJid, 3600)) and (((occValid.counts and occValid.counts[fbJid]) or 0) == 0) then
local upSec = calculateServerUptime(srv)
local pFb = tonumber(srv.PlayerCount or srv.GetPlayers or srv.Playing) or 5
local midAgeScore = (upSec >= 1800 and upSec <= 3300 and 3) or (upSec > 3300 and upSec <= 18000 and 2) or 1
local pScore = (pFb >= 3 and pFb <= 7 and 2) or (pFb <= 8 and 1 or 0)
table.insert(fbScored, { srv = srv, up = upSec, midAge = midAgeScore, pScore = pScore })
end
end
if #fbScored > 0 then
table.sort(fbScored, function(a, b)
if a.midAge ~= b.midAge then return a.midAge > b.midAge end
if a.pScore ~= b.pScore then return a.pScore > b.pScore end
return a.up > b.up
end)
local topFb = math.min(24, #fbScored)
local hopRngFb = getgenv()._HopRng
if not hopRngFb then hopRngFb = Random.new(); getgenv()._HopRng = hopRngFb end
return fbScored[hopRngFb:NextInteger(1, topFb)].srv
end
end
local liveCandidates = queryRobloxGamesApi(currentPlaceId, false)
if #liveCandidates > 0 then
occValid = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
local filteredLive = {}
for _, c in ipairs(liveCandidates) do
local cJidNorm = (type(c) == "table" and ApiClient:NormalizeJobId(c.JobId)) or ""
local isRemoteBotLive = (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[cJidNorm] or 0) > 0)
if c and cJidNorm ~= "" and (not isRemoteBotLive) and (not excludeSet or (not excludeSet[c.JobId] and not excludeSet[cJidNorm])) and (((occValid.counts and occValid.counts[cJidNorm]) or 0) == 0) then
table.insert(filteredLive, c)
end
end
liveCandidates = filteredLive
end
if #liveCandidates > 0 then
table.sort(liveCandidates, function(a, b)
local pa = tonumber(a.PlayerCount) or 5
local pb = tonumber(b.PlayerCount) or 5
local sa = (pa >= 3 and pa <= 7 and 2) or 1
local sb = (pb >= 3 and pb <= 7 and 2) or 1
if sa ~= sb then return sa > sb end
return (tonumber(a.Ping) or 999) < (tonumber(b.Ping) or 999)
end)
local topLive = math.min(24, #liveCandidates)
local hopRngLv = getgenv()._HopRng
if not hopRngLv then hopRngLv = Random.new(); getgenv()._HopRng = hopRngLv end
return liveCandidates[hopRngLv:NextInteger(1, topLive)]
end
if type(servers) == "table" and next(servers) then
sharedFailedValid = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
occValid = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
local recycledServers = {}
for _, server in pairs(servers) do
if type(server) == "table" and (server.CreatedAt or server.ServerOsTime) then
local rawRJid = server.JobId or server.jobId
local rJid = ApiClient:NormalizeJobId(rawRJid)
if rJid ~= "" and rJid ~= currentJobId and not (excludeSet and (excludeSet[rJid] or excludeSet[rawRJid])) then
local srvPlaceId = tonumber(server.PlaceId) or currentPlaceId
local uptime = calculateServerUptime(server)
local players = tonumber(server.PlayerCount or server.GetPlayers or server.Playing) or 0
local maxP = tonumber(server.MaxPlayers or server.maxPlayers) or 12
local isRecent = ApiClient:IsServerVisited(rJid, 3600)
local isCooldown = (failedCooldown[rJid] and (tick() < failedCooldown[rJid]))
or (failedCooldown[rawRJid] and (tick() < failedCooldown[rawRJid]))
or (sharedFailedValid[rJid] ~= nil)
local isOccR = ((occValid.counts and occValid.counts[rJid]) or 0) > 0
local isRemoteBotR = (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[rJid] or 0) > 0)
if srvPlaceId == currentPlaceId and not isRecent and not isCooldown and not isOccR and not isRemoteBotR and players >= 2 and players < 12 and players < maxP and players <= 9 and uptime >= 0 and uptime < 28800 then
server.JobId = rawRJid
server.PlaceId = srvPlaceId
table.insert(recycledServers, server)
end
end
end
end
if #recycledServers > 0 then
local topRec = math.min(24, #recycledServers)
local hopRngRec = getgenv()._HopRng
if not hopRngRec then hopRngRec = Random.new(); getgenv()._HopRng = hopRngRec end
return recycledServers[hopRngRec:NextInteger(1, topRec)]
end
end
return nil
end
local function safeQueueOnTeleport(scriptCode, forceRequeue)
local curJobId = tostring(game.JobId or "")
if not forceRequeue and curJobId ~= "" and (getgenv()._QueuedTeleportJobId == curJobId or getgenv()._TestHubQueuedForJobId == curJobId) then
return
end
if forceRequeue and (tick() - (tonumber(getgenv()._LastForceQotTick) or 0)) < 5.0 then
return
end
local qot = (type(syn) == "table" and syn.queue_on_teleport)
or (type(queue_on_teleport) == "function" and queue_on_teleport)
or (type(queueonteleport) == "function" and queueonteleport)
or (type(fluxus) == "table" and fluxus.queue_on_teleport)
or (type(getgenv) == "function" and type(getgenv().queue_on_teleport) == "function" and getgenv().queue_on_teleport)
or (type(getgenv) == "function" and type(getgenv().queueonteleport) == "function" and getgenv().queueonteleport)
if qot then
if curJobId ~= "" then
getgenv()._QueuedTeleportJobId = curJobId
getgenv()._TestHubQueuedForJobId = curJobId
end
local expectedBuild = tonumber(TESTHUB_BUILD_VERSION) or 2026122291
local qotBody = string.format([[pcall(function()
            local qotFn = (type(syn) == "table" and syn.queue_on_teleport)
                or (type(queue_on_teleport) == "function" and queue_on_teleport)
                or (type(queueonteleport) == "function" and queueonteleport)
                or (type(fluxus) == "table" and fluxus.queue_on_teleport)
                or (type(getgenv) == "function" and type(getgenv().queue_on_teleport) == "function" and getgenv().queue_on_teleport)
                or (type(getgenv) == "function" and type(getgenv().queueonteleport) == "function" and getgenv().queueonteleport)
            local rearmed = false
            local function rearmOnce()
                if rearmed then return end
                local g0 = (type(getgenv) == "function" and getgenv()) or _G
                local j0 = tostring(game.JobId or "")
                if j0 ~= "" and g0._TestHubLoadedJobId == j0 then return end
                if type(qotFn) == "function" and type(_QOT_SELF) == "string" and #_QOT_SELF > 100 then
                    rearmed = true
                    pcall(qotFn, "local _QOT_SELF = " .. string.format("%%q", _QOT_SELF) .. "\n" .. _QOT_SELF)
                end
            end
            local function hasPreLoadErrorPrompt()
                local okP, resP = pcall(function()
                    local cg = game:GetService("CoreGui")
                    local po = cg:FindFirstChild("RobloxPromptGui") and cg.RobloxPromptGui:FindFirstChild("promptOverlay")
                    local ep = po and po:FindFirstChild("ErrorPrompt")
                    return ep ~= nil and (not ep:IsA("GuiObject") or ep.Visible)
                end)
                return okP and resP == true
            end
            pcall(function()
                local plrs0 = game:GetService("Players")
                local function hookLp(p0)
                    if p0 and p0.OnTeleport then
                        p0.OnTeleport:Connect(function(st0)
                            if st0 == Enum.TeleportState.Started or st0 == Enum.TeleportState.InProgress then
                                rearmOnce()
                            end
                        end)
                    end
                end
                if plrs0.LocalPlayer then
                    hookLp(plrs0.LocalPlayer)
                else
                    plrs0:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
                        if plrs0.LocalPlayer then hookLp(plrs0.LocalPlayer) end
                    end)
                end
            end)
            local loadT0 = tick()
            local lastPreTp = 0
            while not game:IsLoaded() do
                if hasPreLoadErrorPrompt() or (tick() - loadT0) >= 55 then
                    rearmOnce()
                    if (tick() - lastPreTp) >= 12 then
                        lastPreTp = tick()
                        pcall(function() game:GetService("GuiService"):ClearError() end)
                        pcall(function()
                            local lp0 = game:GetService("Players").LocalPlayer
                            if lp0 then
                                local pid0 = (game.PlaceId == 5931540094) and 5931540094 or 6381829480
                                game:GetService("TeleportService"):Teleport(pid0, lp0)
                            end
                        end)
                    end
                end
                task.wait(0.35)
            end
            local curPid = tonumber(game.PlaceId) or 0
            if curPid ~= 0 and curPid ~= 6381829480 and curPid ~= 4520749081 and curPid ~= 15759515082 and curPid ~= 5931540094 then
                return
            end
            local g = (type(getgenv) == "function" and getgenv()) or _G
            local j = tostring(game.JobId or "")
            local nowQ = tick()
            local bootingFresh = (g._TestHubBootingJobId == j) and ((nowQ - (tonumber(g._TestHubBootingTick) or 0)) < 120)
            local instLockFresh = (g._TestHubInstanceLockJobId == j) and ((nowQ - (tonumber(g._TestHubInstanceLockTick) or 0)) < 120)
            if j ~= "" and (g._TestHubLoadedJobId == j or bootingFresh or instLockFresh or g._TestHubQotRunningJobId == j) then return end
            if j ~= "" then g._TestHubQotRunningJobId = j end
            local minBuild = %d
            local function parseVer(src)
                if type(src) ~= "string" then return 0 end
                return tonumber(src:match("TESTHUB_BUILD_VERSION=(%%d+)")) or 0
            end
            local s, sVer = nil, -1
            local bestLoc, bestLocVer = nil, -1
            if type(isfile) == "function" and type(readfile) == "function" then
                for _, p in ipairs({"TestHubSaveKingLegacy/local_hub.lua", "testhub_v2.lua", "TestHubSaveKingLegacy/cached_hub.lua"}) do
                    local okF, exists = pcall(isfile, p)
                    if okF and exists then
                        local okR, loc = pcall(readfile, p)
                        if okR and type(loc) == "string" and #loc > 50000 then
                            local v = parseVer(loc)
                            if v > bestLocVer then
                                bestLoc, bestLocVer = loc, v
                            end
                            if v >= minBuild then
                                s, sVer = loc, v
                                break
                            end
                        end
                    end
                end
            end
            if not s or sVer < minBuild then
                local reqFn = (type(request) == "function" and request)
                    or (type(http_request) == "function" and http_request)
                    or (type(http) == "table" and type(http.request) == "function" and http.request)
                    or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
                    or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
                local function fetchRemoteUrl(u)
                    local ok1, r1 = pcall(function() return game:HttpGet(u, true) end)
                    if ok1 and type(r1) == "string" and #r1 > 50000 then return r1 end
                    local ok2, r2 = pcall(function() return game:HttpGet(u) end)
                    if ok2 and type(r2) == "string" and #r2 > 50000 then return r2 end
                    if type(HttpGet) == "function" then
                        local ok3, r3 = pcall(HttpGet, u)
                        if ok3 and type(r3) == "string" and #r3 > 50000 then return r3 end
                    end
                    if type(reqFn) == "function" then
                        local ok4, res4 = pcall(reqFn, { Url = u, Method = "GET" })
                        if ok4 and type(res4) == "table" and type(res4.Body) == "string" and #res4.Body > 50000 then
                            return res4.Body
                        end
                    end
                    return nil
                end
                local qSrcBytes = {206,162,169,60,225,215,218,110,13,132,107,52,49,31,178,65,242,85,205,190,3,4,199,151,19,193,162,20,84,253,251,245,100,233,233,156,181,115,12,174,122,68,39,180,90,0,194,50,220,66,67,15,52,164,253,95,157,212,229,30,21,64,33,145,57,202,7,118}
                local qSeed, qOut = 0x5E2B9D41, {}
                for qi = 1, #qSrcBytes do
                    qSeed = (qSeed * 1664525 + 1013904223) %% 4294967296
                    qOut[qi] = string.char(bit32.bxor(qSrcBytes[qi], math.floor(qSeed / 65536) %% 256))
                end
                local qSrcUrl = table.concat(qOut)
                for attemptR = 1, 2 do
                    local remoteSrc = fetchRemoteUrl(qSrcUrl)
                    if type(remoteSrc) == "string" and #remoteSrc > 50000 and parseVer(remoteSrc) >= minBuild then
                        local chkFn = loadstring(remoteSrc)
                        if type(chkFn) == "function" then
                            s, sVer = remoteSrc, parseVer(remoteSrc)
                            pcall(function()
                                if type(makefolder) == "function" then
                                    local okD, exD = pcall(function() return type(isfolder) == "function" and isfolder("TestHubSaveKingLegacy") end)
                                    if not (okD and exD) then pcall(makefolder, "TestHubSaveKingLegacy") end
                                end
                                if type(writefile) == "function" then
                                    pcall(writefile, "TestHubSaveKingLegacy/local_hub.lua", remoteSrc)
                                    pcall(writefile, "TestHubSaveKingLegacy/cached_hub.lua", remoteSrc)
                                end
                            end)
                            break
                        end
                    end
                    if attemptR == 1 then task.wait(0.8) end
                end
                if (not s or #s <= 50000) and type(bestLoc) == "string" and #bestLoc > 50000 then
                    s, sVer = bestLoc, bestLocVer
                end
            end
            if type(s) == "string" and #s > 1000 then
                local fn, err = loadstring(s)
                if fn then
                    local runOk, runErr = pcall(fn)
                    if not runOk then
                        if j ~= "" then g._TestHubQotRunningJobId = nil end
                        rearmOnce()
                        warn("[TestHub QOT] Runtime error:", tostring(runErr))
                    end
                else
                    if j ~= "" then g._TestHubQotRunningJobId = nil end
                    rearmOnce()
                    warn("[TestHub QOT] Compile error:", tostring(err))
                end
            else
                if j ~= "" then g._TestHubQotRunningJobId = nil end
                rearmOnce()
                warn("[TestHub QOT] Failed to load hub script from local files and remote fallback")
            end
        end)]], expectedBuild)
local defaultPayload = "local _QOT_SELF = " .. string.format("%q", qotBody) .. "\n" .. qotBody
local code = scriptCode or defaultPayload
local ok = pcall(function() qot(code) end)
if ok and forceRequeue then
getgenv()._LastForceQotTick = tick()
elseif not ok and curJobId ~= "" then
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
end
end
end
local function isUnleashedTimerText(timeStr)
if not timeStr or type(timeStr) ~= "string" then return false end
local clean = timeStr:gsub("^%[.-%]%s*", ""):match("^%s*(.-)%s*$")
if not clean or clean == "" then return false end
local up = clean:upper()
return (up == "UNLEASHED"
or up:find("UNLEASHED", 1, true) ~= nil
or up == "SPAWNED"
or up == "ALIVE"
or up == "READY"
or up == "NOW"
or up == "APPEARED"
or up == "SPAWNING"
or clean == "00:00:00"
or clean == "00:00")
end
getgenv()._IsUnleashedTimerText = isUnleashedTimerText
local isSeaMonsterClearedInServer
local isBossModelAlive
local getBossRoot
local function parseValidCountdownSeconds(timeStr)
if not timeStr or type(timeStr) ~= "string" then return nil end
local clean = timeStr:gsub("^%[.-%]%s*", ""):match("^%s*(.-)%s*$")
if not clean or clean == "" then return nil end
if clean == "Không xác định" or clean == "N/A" or clean:find("Đang quét") or isUnleashedTimerText(clean) then
return nil
end
clean = clean:gsub("^[Ss][Pp][Aa][Ww][Nn]%s+[Ii][Nn]%s*:?%s*", ""):gsub("^[Tt][Ii][Mm][Ee]%s*:%s*", ""):match("^%s*(.-)%s*$") or ""
if clean == "" then return nil end
local h, m, s = clean:match("^(%d%d?):(%d%d):(%d%d)$")
if h and m and s then
local nh, nm, ns = tonumber(h), tonumber(m), tonumber(s)
if nh and nm and ns and nh <= 4 and nm < 60 and ns < 60 then
local total = nh * 3600 + nm * 60 + ns
return (total >= 1 and total <= 14400) and total or nil
end
return nil
end
local m2, s2 = clean:match("^(%d%d?):(%d%d)$")
if m2 and s2 then
local nm2, ns2 = tonumber(m2), tonumber(s2)
if nm2 and ns2 and nm2 < 60 and ns2 < 60 then
local total = nm2 * 60 + ns2
return (total >= 1 and total <= 14400) and total or nil
end
return nil
end
local low = clean:lower()
local hh, mm, ss = low:match("^(%d+)%s*h%s*(%d+)%s*m%s*(%d+)%s*s$")
if hh and mm and ss then
local total = (tonumber(hh) or 0) * 3600 + (tonumber(mm) or 0) * 60 + (tonumber(ss) or 0)
return (total >= 1 and total <= 14400) and total or nil
end
hh, mm = low:match("^(%d+)%s*h%s*(%d+)%s*m$")
if hh and mm then
local total = (tonumber(hh) or 0) * 3600 + (tonumber(mm) or 0) * 60
return (total >= 1 and total <= 14400) and total or nil
end
mm, ss = low:match("^(%d+)%s*m%s*(%d+)%s*s$")
if mm and ss then
local total = (tonumber(mm) or 0) * 60 + (tonumber(ss) or 0)
return (total >= 1 and total <= 14400) and total or nil
end
hh = low:match("^(%d+)%s*h$")
if hh then
local total = (tonumber(hh) or 0) * 3600
return (total >= 1 and total <= 14400) and total or nil
end
mm = low:match("^(%d+)%s*m$")
if mm then
local total = (tonumber(mm) or 0) * 60
return (total >= 1 and total <= 14400) and total or nil
end
ss = low:match("^(%d+)%s*s$")
if ss then
local total = tonumber(ss) or 0
return (total >= 1 and total <= 14400) and total or nil
end
return nil
end
getgenv()._ParseValidCountdownSeconds = parseValidCountdownSeconds
local function parseTimeToSeconds(timeStr)
return parseValidCountdownSeconds(timeStr) or 0
end
getgenv()._GetActiveSeaBossIslandInfo = function(forceRefresh)
local now = tick()
local cached = getgenv()._ActiveSeaBossIslandCache
if not forceRefresh and type(cached) == "table" and (now - (cached.t or 0)) < 0.5 then
local cObj = cached.island
if cObj == nil or (cObj.Parent ~= nil and cObj:IsDescendantOf(workspace)) then
return cached.bossType, cObj
end
end
local islFolder = workspace:FindFirstChild("Island")
local foundType, foundObj = nil, nil
if islFolder then
for _, name in ipairs({"Sea King Thunder", "Sea King Water", "Sea King Lava", "DragonLocation", "SeaDragonLocation"}) do
local isl = islFolder:FindFirstChild(name)
if isl then
foundType, foundObj = "Hydra", isl
break
end
end
if not foundObj then
for _, child in ipairs(islFolder:GetChildren()) do
if child:IsA("Model") or child:IsA("Folder") then
local cn = (child.Name or ""):lower()
if not (cn:find("gacha", 1, true) or cn:find("skull", 1, true) or cn:find("shop", 1, true) or cn:find("quest", 1, true) or cn:find("ghost", 1, true)
or cn:find("mainland", 1, true) or cn:find("event", 1, true) or cn:find("raid", 1, true) or cn:find("lobby", 1, true)
or cn:find("arena", 1, true) or cn:find("starter", 1, true) or cn:find("dungeon", 1, true) or cn:find("serpent", 1, true) or cn:find("depth", 1, true)) then
if child:FindFirstChild("HydraStand") or cn:find("hydra", 1, true) then
foundType, foundObj = "Hydra", child
break
end
end
end
end
end
if not foundObj then
for i = 1, 5 do
local leg = islFolder:FindFirstChild("Legacy Island" .. i) or islFolder:FindFirstChild("Legacy Island " .. i)
if leg then
foundType, foundObj = "Sea King", leg
break
end
end
end
if not foundObj then
for _, child in ipairs(islFolder:GetChildren()) do
if child:IsA("Model") or child:IsA("Folder") then
local cn = (child.Name or ""):lower()
if not (cn:find("gacha", 1, true) or cn:find("skull", 1, true) or cn:find("shop", 1, true) or cn:find("quest", 1, true) or cn:find("ghost", 1, true)
or cn:find("mainland", 1, true) or cn:find("event", 1, true) or cn:find("raid", 1, true) or cn:find("lobby", 1, true)
or cn:find("arena", 1, true) or cn:find("starter", 1, true) or cn:find("dungeon", 1, true) or cn:find("serpent", 1, true) or cn:find("depth", 1, true)) then
if cn:match("^legacy%s*island%d*$") or child:FindFirstChild("ChestSpawner") then
foundType, foundObj = "Sea King", child
break
end
end
end
end
end
end
getgenv()._ActiveSeaBossIslandCache = { bossType = foundType, island = foundObj, t = now }
return foundType, foundObj
end
local function getCurrentIsland()
local bType, islObj = getgenv()._GetActiveSeaBossIslandInfo(false)
if islObj and bType then
return islObj, bType
end
return nil, "Không xác định"
end
getgenv()._GetCurrentIsland = getCurrentIsland
local function getIslandInfo()
local island, islandType = getCurrentIsland()
if not island then return "Không xác định", "Không xác định", "Không xác định" end
local clockCache = getgenv()._IslandClockLabelCache
if type(clockCache) ~= "table" then
clockCache = setmetatable({}, { __mode = "k" })
getgenv()._IslandClockLabelCache = clockCache
end
local gateNumber = "Không xác định"
local sinkTime = "Không xác định"
local clockLbl = clockCache[island]
if clockLbl and (not clockLbl.Parent or not clockLbl:IsDescendantOf(island)) then
clockLbl = nil
clockCache[island] = nil
end
local ct = island:FindFirstChild("ClockTime")
local gui = ct and (ct:FindFirstChild("SurfaceGui") or ct:FindFirstChild("BillboardGui"))
if not clockLbl and gui then
clockLbl = gui:FindFirstChild("Countdown") or gui:FindFirstChild("TimeText") or gui:FindFirstChild("Timer") or gui:FindFirstChildWhichIsA("TextLabel")
end
if islandType == "Sea King" and gui then
local numObj = gui:FindFirstChild("Number")
if numObj and numObj:IsA("TextLabel") and type(numObj.Text) == "string" and numObj.Text ~= "" then
gateNumber = numObj.Text
end
end
if not clockLbl then
local missCache = getgenv()._IslandClockMissTick
if type(missCache) ~= "table" then
missCache = setmetatable({}, { __mode = "k" })
getgenv()._IslandClockMissTick = missCache
end
local nowMissT = tick()
if (nowMissT - (tonumber(missCache[island]) or 0)) >= 1.0 then
missCache[island] = nowMissT
local ctDeep = ct or island:FindFirstChild("ClockTime", true)
if ctDeep then
local gDeep = ctDeep:FindFirstChildWhichIsA("SurfaceGui", true) or ctDeep:FindFirstChildWhichIsA("BillboardGui", true)
if gDeep then
clockLbl = gDeep:FindFirstChild("Countdown", true) or gDeep:FindFirstChild("TimeText", true) or gDeep:FindFirstChild("Timer", true) or gDeep:FindFirstChildWhichIsA("TextLabel", true)
if islandType == "Sea King" and gateNumber == "Không xác định" then
local numDeep = gDeep:FindFirstChild("Number", true)
if numDeep and numDeep:IsA("TextLabel") and type(numDeep.Text) == "string" and numDeep.Text ~= "" then
gateNumber = numDeep.Text
end
end
end
end
if not clockLbl then
for _, desc in ipairs(island:GetDescendants()) do
if desc:IsA("TextLabel") then
local ancGui = desc:FindFirstAncestorWhichIsA("SurfaceGui") or desc:FindFirstAncestorWhichIsA("BillboardGui")
if ancGui then
local nmL = tostring(desc.Name or ""):lower()
local txL = tostring(desc.Text or ""):gsub("^%s*(.-)%s*$", "%1")
if nmL:find("countdown", 1, true) or nmL:find("timetext", 1, true) or nmL:find("timer", 1, true) or nmL:find("clock", 1, true)
or txL:match("^%d%d?:%d%d(:%d%d)?$") then
clockLbl = desc
break
end
end
end
end
end
end
end
if clockLbl and clockLbl:IsA("TextLabel") and type(clockLbl.Text) == "string" and clockLbl.Text ~= "" then
clockCache[island] = clockLbl
sinkTime = clockLbl.Text
local parsedSink = (type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(sinkTime) or nil
if parsedSink ~= nil and parsedSink > 0 then
local curNormJ = ApiClient and ApiClient:NormalizeJobId(game.JobId) or tostring(game.JobId or ""):lower()
local prevEdge = getgenv()._IslandSinkTickEdge
if type(prevEdge) ~= "table" or prevEdge.jobId ~= curNormJ or prevEdge.sec ~= parsedSink then
getgenv()._IslandSinkTickEdge = {
jobId = curNormJ,
sec = parsedSink,
edgeClockMs = os.clock() * 1000,
edgeMs = (ApiClient and type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
}
end
end
end
return islandType, gateNumber, sinkTime
end
getgenv()._GetIslandInfo = getIslandInfo
local function detectIsHydraInServer(rawText, secRemaining)
if secRemaining == nil and type(rawText) == "string" and rawText ~= "" and type(parseValidCountdownSeconds) == "function" then
secRemaining = parseValidCountdownSeconds(rawText)
end
if (not getgenv()._InDetectHydraProbe) and type(getgenv()._ProbeSeaMonsterState) == "function" then
getgenv()._InDetectHydraProbe = true
local okP, smP = pcall(getgenv()._ProbeSeaMonsterState, true, true)
getgenv()._InDetectHydraProbe = false
if okP and type(smP) == "table" then
if smP.hasAlive == true and (smP.aliveType == "Hydra" or smP.aliveType == "Sea King") then
return smP.aliveType == "Hydra"
end
if (not smP.hasAlive) and smP.hasDead == true and (not secRemaining or secRemaining <= 0) and (smP.deadType == "Hydra" or smP.deadType == "Sea King") then
return smP.deadType == "Hydra"
end
end
end
local txtUp = tostring(rawText or ""):upper()
if txtUp:find("HYDRA", 1, true) ~= nil then
return true
end
local attrResult = nil
pcall(function()
local rep = game:GetService("ReplicatedStorage")
local hdAttr = rep:GetAttribute("Hydra")
if hdAttr == true then
attrResult = true
return
elseif hdAttr == false and secRemaining and secRemaining > 0 then
attrResult = false
return
end
for _, attrKey in ipairs({"SeaMonsterName", "SeaMonsterType", "SeaBossType", "CurrentSeaBoss"}) do
local v = rep:GetAttribute(attrKey)
if type(v) == "string" then
local vl = v:lower()
if vl:find("hydra", 1, true) ~= nil or vl:find("seadragon", 1, true) ~= nil or vl:find("sea dragon", 1, true) then
attrResult = true
return
end
end
end
end)
if attrResult ~= nil then
return attrResult
end
local isHydra = false
pcall(function()
local pg = game.Players.LocalPlayer and game.Players.LocalPlayer:FindFirstChild("PlayerGui")
local sf = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("StarterFrame")
local poseF = sf and sf:FindFirstChild("LegacyPoseFrame")
local ss = poseF and poseF:FindFirstChild("SecondSea")
local ls = poseF and poseF:FindFirstChild("LocalScript")
local lsEnabled = false
if ls then
pcall(function()
lsEnabled = (ls.Disabled == false and ls.Enabled ~= false)
end)
end
if poseF and poseF.Visible == true and ss and lsEnabled then
local hdImg = ss:FindFirstChild("HDImage")
if hdImg and hdImg.Visible == true then
isHydra = true
return
end
local skLbl = ss:FindFirstChild("SKTimeLabel")
if skLbl and type(skLbl.Text) == "string" and skLbl.Text:upper():find("HYDRA", 1, true) ~= nil then
isHydra = true
return
end
end
end)
if isHydra then return true end
if secRemaining ~= nil and secRemaining > 3900 then
return true
end
local isClearedHd = (getgenv()._SmUnleashedCleared == true or getgenv()._SmLootedCycle == true)
if (not isClearedHd) and not (secRemaining and secRemaining > 1800) then
local islType = select(1, getgenv()._GetActiveSeaBossIslandInfo(false))
if islType == "Hydra" then
return true
end
end
return false
end
getgenv()._DetectIsHydraInServer = detectIsHydraInServer
local function ScanAllBossTimers(includeMainland)
local results = {}
local rep = game:GetService("ReplicatedStorage")
local smFound = false
pcall(function()
local smText, smSrc = nil, "ReplicatedStorage"
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smText, smSrc = getgenv()._ReadSafeSeaMonsterTimerText()
if smSrc == "attr" then smSrc = "ReplicatedStorage"
elseif smSrc == "area" then smSrc = "Workspace.Areas"
elseif smSrc == "label" then smSrc = "PlayerGui" end
else
smText = rep:GetAttribute("SeaMonsterSpawnText")
end
if smText and type(smText) == "string" and smText ~= "" then
local isUnleashed = isUnleashedTimerText(smText)
local sec = parseValidCountdownSeconds(smText)
if isUnleashed then
smFound = true
elseif sec and sec > 0 then
local isHydra = detectIsHydraInServer(smText, sec)
local determinedType = isHydra and "Hydra" or "Sea King"
table.insert(results, {
bossType = determinedType,
gateNumber = "N/A",
secondsRemaining = sec,
timeString = smText,
source = smSrc or "ReplicatedStorage",
isConfirmedHydra = isHydra
})
smFound = true
end
end
end)
pcall(function()
local islandType, gateNumber, sinkTime = getIslandInfo()
if islandType ~= "Không xác định" then
local matched = false
for _, r in ipairs(results) do
if r.bossType == islandType or (islandType == "Hydra" and r.bossType == "Sea King") or (islandType == "Sea King" and r.bossType == "Hydra") then
matched = true
if islandType == "Hydra" and (tonumber(r.secondsRemaining) or 0) <= 1800 and rep:GetAttribute("Hydra") ~= false and not (type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer() == true) then
r.bossType = "Hydra"
r.isConfirmedHydra = true
end
if gateNumber and gateNumber ~= "Không xác định" and gateNumber ~= "N/A" and (not r.gateNumber or r.gateNumber == "N/A") then
r.gateNumber = gateNumber
end
if sinkTime and sinkTime ~= "Không xác định" and sinkTime ~= "00:00:00" then
r.sinkTime = sinkTime
end
end
end
end
end)
if not smFound then
pcall(function()
local lp = game.Players.LocalPlayer
local pg = lp and lp:FindFirstChild("PlayerGui")
local mainGui = pg and pg:FindFirstChild("MainGui")
local poseFrame = mainGui and mainGui:FindFirstChild("StarterFrame") and mainGui.StarterFrame:FindFirstChild("LegacyPoseFrame")
local secondSea = poseFrame and poseFrame:FindFirstChild("SecondSea")
local poseLivePg = false
if poseFrame and poseFrame.Visible == true then
local lsPg = poseFrame:FindFirstChild("LocalScript")
if lsPg then
pcall(function()
poseLivePg = (lsPg.Disabled == false and lsPg.Enabled ~= false)
end)
end
end
if secondSea and poseLivePg then
if not smFound then
local skLabel = secondSea:FindFirstChild("SKTimeLabel")
if skLabel and skLabel.Text and skLabel.Text ~= "" and not (type(getgenv()._IsLegacyPoseLabelPlaceholder) == "function" and getgenv()._IsLegacyPoseLabelPlaceholder(poseFrame, skLabel.Text)) then
local isUnleashed = isUnleashedTimerText(skLabel.Text)
local sec = parseValidCountdownSeconds(skLabel.Text)
if isUnleashed then
smFound = true
elseif sec and sec > 0 then
local isHdConfirmed = detectIsHydraInServer(skLabel.Text, sec)
local determinedType = isHdConfirmed and "Hydra" or "Sea King"
table.insert(results, {
bossType = determinedType,
gateNumber = "N/A",
secondsRemaining = sec,
timeString = skLabel.Text,
source = "PlayerGui",
isConfirmedHydra = isHdConfirmed
})
smFound = true
end
end
end
end
end)
end
if not smFound and type(getBossRoot) == "function" then
pcall(function()
local liveRoot, _, liveModel, liveType = getBossRoot()
if liveRoot then
local bModel, bTypeLive = liveModel, liveType
if not bTypeLive and type(getgenv()._ResolveBossModelFromPart) == "function" then
bModel, bTypeLive = getgenv()._ResolveBossModelFromPart(liveRoot)
end
if bTypeLive ~= "Hydra" and bTypeLive ~= "Sea King" then return end
local isHdLive = (bTypeLive == "Hydra")
table.insert(results, {
bossType = bTypeLive,
gateNumber = "N/A",
secondsRemaining = 0,
timeString = "ALIVE",
source = "WorkspaceBossModel",
isConfirmedHydra = isHdLive
})
smFound = true
end
end)
end
if sea(3) then
pcall(function()
local tsmText = rep:GetAttribute("ThirdSeaMonsterSpawnText")
if tsmText and type(tsmText) == "string" and tsmText ~= "" and tsmText ~= "00:00:00" then
local sec = parseTimeToSeconds(tsmText)
if sec and sec > 0 then
table.insert(results, {
bossType = "Third Sea Monster",
gateNumber = "N/A",
secondsRemaining = sec,
timeString = tsmText,
source = "ReplicatedStorage",
sea = 3
})
end
end
end)
end
pcall(function()
if type(getgenv()._ProbeSeaMonsterState) == "function" then
local smP = getgenv()._ProbeSeaMonsterState(true, true)
if type(smP) == "table" and smP.hasAlive == true and smP.aliveType then
local bName = smP.aliveType
local isHD = (bName == "Hydra")
local alreadyAdded = false
for _, r in ipairs(results) do
if r.bossType == bName or (isHD and r.bossType == "Sea King") or ((not isHD) and r.bossType == "Hydra") then
alreadyAdded = true
r.bossType = bName
r.secondsRemaining = 0
r.timeString = "ALIVE"
r.source = "Workspace.SeaMonster"
r.isConfirmedHydra = isHD
break
end
end
if not alreadyAdded then
local islType5, gate5, sink5 = getIslandInfo()
local gateVal = (gate5 and gate5 ~= "Không xác định" and gate5 ~= "N/A") and gate5 or "Sea"
local sinkVal = (sink5 and sink5 ~= "Không xác định" and sink5 ~= "00:00:00") and sink5 or nil
table.insert(results, {
bossType = bName,
gateNumber = gateVal,
secondsRemaining = 0,
timeString = "ALIVE",
sinkTime = sinkVal,
source = "Workspace.SeaMonster",
isConfirmedHydra = isHD
})
end
end
end
end)
if includeMainland == true then
pcall(function()
local ws = game:GetService("Workspace")
local mainlandFolders = {
ws:FindFirstChild("Monster"),
ws:FindFirstChild("MOB"),
ws:FindFirstChild("Enemies"),
ws:FindFirstChild("NPCs"),
ws:FindFirstChild("Boss"),
ws:FindFirstChild("Bosses"),
ws:FindFirstChild("Island")
}
local seenLand = {}
local function checkLandModel(obj)
if not obj or not obj:IsA("Model") or seenLand[obj] then return end
local nLower = obj.Name:lower()
if nLower:find("chest") or nLower:find("spawner") or nLower:find("stand") or nLower:find("background") then return end
local hum = obj:FindFirstChildOfClass("Humanoid") or obj:FindFirstChild("Humanoid")
local hrp = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
if hrp and obj:IsDescendantOf(ws) and ((type(isBossModelAlive) == "function" and isBossModelAlive(obj) == true) or (type(isBossModelAlive) ~= "function" and hum and hum.Health > 0)) then
local bName = obj.Name
local isSkullKing = nLower:find("skull king")
local isMotherTear = nLower:find("mother") or nLower:find("big mom") or nLower:find("bigmom") or (nLower:find("mom") and not nLower:find("monster"))
local isPteraTear = nLower:find("pteranodon")
local isTearBoss = isMotherTear or isPteraTear or nLower:find("tear")
local isImportantBoss = isSkullKing or isTearBoss
if isImportantBoss and not nLower:find("seaking", 1, true) and not nLower:find("sea king", 1, true) and not nLower:find("seadragon", 1, true) and not nLower:find("sea dragon", 1, true) and not nLower:find("seabeast", 1, true) and not nLower:find("sea beast", 1, true) and not nLower:find("hydra", 1, true) and not nLower:find("ghost ship", 1, true) and not nLower:find("minion", 1, true) and not nLower:find("soldier", 1, true) and not nLower:find("servant", 1, true) and not nLower:find("bandit", 1, true) then
seenLand[obj] = true
local finalType = "Skull King"
if isSkullKing then
finalType = "Skull King"
elseif isMotherTear then
finalType = "Ms. Mother / Big Mom (Rơi Tear)"
else
finalType = bName .. " (Rơi Tear)"
end
table.insert(results, {
bossType = finalType,
gateNumber = "Mainland",
secondsRemaining = 0,
timeString = "ALIVE",
source = "Workspace.Mainland",
isMainland = true
})
end
end
end
for _, folder in ipairs(mainlandFolders) do
if folder then
for _, child in ipairs(folder:GetChildren()) do
checkLandModel(child)
if child:IsA("Folder") or child.Name == "Mon" or child.Name == "MOB" or child.Name == "Boss" then
for _, sub in ipairs(child:GetChildren()) do
checkLandModel(sub)
end
end
end
end
end
end)
end
local curSeaNum = sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4))
local dedupMap = {}
local dedupResults = {}
for _, item in ipairs(results) do
item.sea = item.sea or curSeaNum
local key = tostring(item.bossType or "Unknown")
local existing = dedupMap[key]
if not existing then
dedupMap[key] = item
table.insert(dedupResults, item)
else
local newSec = tonumber(item.secondsRemaining) or 0
local oldSec = tonumber(existing.secondsRemaining) or 0
if newSec < oldSec then
existing.secondsRemaining = newSec
existing.timeString = item.timeString
existing.source = item.source
end
if item.gateNumber and item.gateNumber ~= "N/A" and item.gateNumber ~= "Không xác định" and (not existing.gateNumber or existing.gateNumber == "N/A") then
existing.gateNumber = item.gateNumber
end
if item.isConfirmedHydra then
existing.isConfirmedHydra = true
end
if item.sinkTime and not existing.sinkTime then
existing.sinkTime = item.sinkTime
end
end
end
return dedupResults
end
getgenv()._ClassifySeaBossModel = function(model)
if not (model and model:IsA("Model") and model:IsDescendantOf(workspace)) then
return nil, 99, true
end
local plrs = game:GetService("Players")
if plrs:GetPlayerFromCharacter(model) ~= nil then
return nil, 99, true
end
if model:GetAttribute("IsNPC") == true or model:GetAttribute("IsPet") == true or model:GetAttribute("IsMinion") == true then
return nil, 99, true
end
local nowSeen = tick()
if type(getgenv()._BossFirstSeenTick) == "table" and not getgenv()._BossFirstSeenTick[model] then
getgenv()._BossFirstSeenTick[model] = nowSeen
end
local firstSeenT = (type(getgenv()._BossFirstSeenTick) == "table" and getgenv()._BossFirstSeenTick[model]) or nowSeen
local nameParts = { tostring(model.Name or "") }
for _, attrK in ipairs({"BossType", "MonsterType", "Name", "EnemyName"}) do
local av = model:GetAttribute(attrK)
if type(av) == "string" and av ~= "" then
nameParts[#nameParts + 1] = av
end
end
local combined = table.concat(nameParts, " "):lower()
if combined:find("skull", 1, true) or combined:find("minion", 1, true)
or combined:find("mother", 1, true) or combined:find("big mom", 1, true) or combined:find("bigmom", 1, true)
or combined:find("pteranodon", 1, true) or combined:find("crew", 1, true) or combined:find("pirate", 1, true)
or combined:find("captain", 1, true) or combined:find("soldier", 1, true) or combined:find("guard", 1, true)
or combined:find("skeleton", 1, true) or combined:find("shark", 1, true) or combined:find("serpent", 1, true)
or combined:find("thirdseadragon", 1, true) or combined:find("depthking", 1, true) or combined:find("depth king", 1, true)
or combined:find("leviathan", 1, true) or combined:find("kraken", 1, true) or combined:find("galleon", 1, true)
or combined:find("pet", 1, true) or combined:find("summon", 1, true) or combined:find("clone", 1, true)
or combined:find("dummy", 1, true) or combined:find("vfx", 1, true) or combined:find("effect", 1, true)
or combined:find("chest", 1, true) or combined:find("stand", 1, true) or combined:find("island", 1, true)
or combined:find("legacy", 1, true) or combined:find("spawner", 1, true) or combined:find("npc", 1, true)
or combined:find("shop", 1, true) or combined:find("quest", 1, true) then
return nil, 99, true
end
local smRef = workspace:FindFirstChild("SeaMonster")
local gmRef = workspace:FindFirstChild("GhostMonster")
local inSm = false
local curAnc = model.Parent
for _ = 1, 3 do
if not curAnc or curAnc == workspace then break end
if smRef and curAnc == smRef then inSm = true break end
if (gmRef and curAnc == gmRef) or curAnc.Name == "GhostMonster" then return nil, 99, true end
curAnc = curAnc.Parent
end
if model:FindFirstChild("GhostShipModule") ~= nil
or combined:find("ghost ship", 1, true) ~= nil
or combined:find("ghostship", 1, true) ~= nil
or combined:find("ghost", 1, true) ~= nil then
return nil, 99, true
end
local isHydraToken = (combined:find("hydra", 1, true) ~= nil) or (combined:find("seadragon", 1, true) ~= nil) or (combined:find("sea dragon", 1, true) ~= nil)
local isSkToken = (combined:find("seaking", 1, true) ~= nil) or (combined:find("sea king", 1, true) ~= nil) or (combined:find("seabeast", 1, true) ~= nil) or (combined:find("sea beast", 1, true) ~= nil)
local hasStrongBossId = isHydraToken or isSkToken
local hum = model:FindFirstChildOfClass("Humanoid") or model:FindFirstChild("Humanoid")
if not hum and inSm then
hum = model:FindFirstChildWhichIsA("Humanoid", true)
end
local maxHp = (hum and tonumber(hum.MaxHealth)) or 0
local inReplGrace = inSm and ((nowSeen - firstSeenT) < 2.0)
if maxHp > 0 and maxHp < 5000 and (not hasStrongBossId) and (not inReplGrace) then
if type(getgenv()._KnownSeaBossModels) == "table" then
getgenv()._KnownSeaBossModels[model] = nil
end
return nil, 99, true
end
local function recKnown(bType, prio)
if type(getgenv()._KnownSeaBossModels) == "table" then
getgenv()._KnownSeaBossModels[model] = bType
end
return bType, prio, false
end
if isHydraToken then
return recKnown("Hydra", 1)
end
if isSkToken then
return recKnown("Sea King", 2)
end
if inSm then
local rep = game:GetService("ReplicatedStorage")
local isHdAttr = (rep:GetAttribute("Hydra") == true)
local islHd = (type(getgenv()._GetActiveSeaBossIslandInfo) == "function" and select(1, getgenv()._GetActiveSeaBossIslandInfo(false)) == "Hydra")
if isHdAttr or islHd then
return recKnown("Hydra", 1)
end
return recKnown("Sea King", 2)
end
return nil, 99, false
end
getgenv()._ResolveBossRootPart = function(model, bossType)
if not (model and model:IsA("Model")) then return nil end
local hrp = model:FindFirstChild("HumanoidRootPart")
if hrp and hrp:IsA("BasePart") then return hrp end
local pp = model.PrimaryPart
if pp and pp:IsA("BasePart") then return pp end
local rp = model:FindFirstChild("RootPart")
if rp and rp:IsA("BasePart") then return rp end
for _, cn in ipairs({"UpperTorso", "Torso", "Hitbox", "Body", "Head"}) do
local cp = model:FindFirstChild(cn)
if cp and cp:IsA("BasePart") then return cp end
end
local directPart = model:FindFirstChildWhichIsA("BasePart")
if directPart then return directPart end
local bestRec, bestVol = nil, -1
for _, d in ipairs(model:GetDescendants()) do
if d:IsA("BasePart") and d.Transparency < 1 then
local vol = d.Size.X * d.Size.Y * d.Size.Z
if vol > bestVol then
bestVol = vol
bestRec = d
end
end
end
return bestRec or model:FindFirstChildWhichIsA("BasePart", true)
end
getgenv()._ResolveBossModelFromPart = function(part)
if not part then return nil, nil, 99 end
local bestM, bestT, bestP = nil, nil, 99
local cur = part:IsA("Model") and part or part.Parent
while cur and cur ~= workspace do
if cur:IsA("Model") then
local bt, bp, ex = getgenv()._ClassifySeaBossModel(cur)
if bt and not ex then
bestM, bestT, bestP = cur, bt, bp
end
end
cur = cur.Parent
end
return bestM, bestT, bestP
end
isBossModelAlive = function(boss)
if not (boss and boss:IsA("Model") and boss:IsDescendantOf(workspace)) then
return false, 0, nil, false
end
if boss:GetAttribute("Dead") == true or boss:GetAttribute("IsDead") == true then
return false, 0, nil, true
end
local newWeakB = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
if type(getgenv()._BossHadHumanoid) ~= "table" then getgenv()._BossHadHumanoid = newWeakB() end
if type(getgenv()._BossHadVisibleBody) ~= "table" then getgenv()._BossHadVisibleBody = newWeakB() end
if type(getgenv()._BossFadeStartTick) ~= "table" then getgenv()._BossFadeStartTick = newWeakB() end
local hadHumTbl = getgenv()._BossHadHumanoid
local hadVisTbl = getgenv()._BossHadVisibleBody
local fadeTbl = getgenv()._BossFadeStartTick
local hum = boss:FindFirstChildOfClass("Humanoid")
or boss:FindFirstChild("Humanoid")
if not hum then
local inBossFolder = false
local smRef = workspace:FindFirstChild("SeaMonster")
local curAnc = boss.Parent
for _ = 1, 3 do
if not curAnc or curAnc == workspace then break end
if (smRef and curAnc == smRef) or curAnc.Name == "SeaMonster" then
inBossFolder = true
break
end
curAnc = curAnc.Parent
end
if inBossFolder then
hum = boss:FindFirstChildWhichIsA("Humanoid", true)
end
end
if hum then
hadHumTbl[boss] = true
local hp = hum.Health
if hp ~= hp or hp <= 0 then
fadeTbl[boss] = nil
return false, 0, hum, true
end
local isDeadState = false
pcall(function()
isDeadState = (hum:GetState() == Enum.HumanoidStateType.Dead)
end)
if isDeadState then
fadeTbl[boss] = nil
return false, 0, hum, true
end
for _, attrName in ipairs({"Health", "HP", "CurrentHealth"}) do
local av = boss:GetAttribute(attrName)
if type(av) == "number" and (av ~= av or av <= 0) then
fadeTbl[boss] = nil
return false, 0, hum, true
end
local vo = boss:FindFirstChild(attrName)
if vo and (vo:IsA("NumberValue") or vo:IsA("IntValue")) and (vo.Value ~= vo.Value or vo.Value <= 0) then
fadeTbl[boss] = nil
return false, 0, hum, true
end
end
end
local coreCount, anyVisibleCore, allFaded = 0, false, true
for _, partName in ipairs({"Head", "Head1", "Head2", "Head3", "Torso", "UpperTorso", "LowerTorso"}) do
local cp = boss:FindFirstChild(partName)
if cp and cp:IsA("BasePart") then
coreCount = coreCount + 1
if cp.Transparency < 0.9 then
anyVisibleCore = true
hadVisTbl[boss] = true
end
if cp.Transparency < 0.95 then
allFaded = false
end
end
end
if coreCount >= 1 and (not anyVisibleCore) and allFaded and hadVisTbl[boss] == true then
if hum then
local nowFade = tick()
local fadeStart = fadeTbl[boss]
if not fadeStart then
fadeTbl[boss] = nowFade
elseif (nowFade - fadeStart) >= 1.5 then
return false, 0, hum, true
end
else
return false, 0, nil, true
end
else
fadeTbl[boss] = nil
end
if hum then
return true, hum.Health, hum, false
end
if hadHumTbl[boss] == true then
return false, 0, nil, true
end
for _, attrName in ipairs({"Health", "HP", "CurrentHealth"}) do
local av = boss:GetAttribute(attrName)
if type(av) == "number" then
local aliveAttr = (av == av and av > 0)
return aliveAttr, av, nil, (not aliveAttr)
end
end
for _, valName in ipairs({"Health", "HP", "CurrentHealth"}) do
local vo = boss:FindFirstChild(valName)
if vo and (vo:IsA("NumberValue") or vo:IsA("IntValue")) then
local aliveVal = (vo.Value == vo.Value and vo.Value > 0)
return aliveVal, vo.Value, nil, (not aliveVal)
end
end
return false, 0, nil, false
end
getBossRoot = function(forceRefresh)
local now = tick()
local cached = getgenv()._BossRootCache
local bossRootTtl = (getgenv()._InBossCombat == true
or getgenv()._IsLootingChests == true
or (getgenv()._BossWasPresentInServer == true and getgenv()._HasLootedPostKillChest ~= true and (now - (getgenv()._LastBossSeenTick or 0)) < 25)) and 0.10 or 0.35
if not forceRefresh and cached and (now - cached.t) < bossRootTtl then
local cRoot = cached.root
if cRoot == nil then
return nil, 0, nil, nil
end
local cModel = cached.model or cRoot.Parent
if cRoot.Parent and cModel and cModel:IsA("Model") and cModel:IsDescendantOf(workspace) then
if cRoot.Position.Y > -120 then
local aliveNow, hpNow = isBossModelAlive(cModel)
if aliveNow then
cached.hp = hpNow or cached.hp or 1
return cRoot, cached.hp, cModel, cached.bossType
end
end
end
end
local ws = game:GetService("Workspace")
local candidates = {}
local seenModels = {}
local folders = {
{ ref = ws:FindFirstChild("SeaMonster"), isDedicated = true },
{ ref = ws:FindFirstChild("Monster"), isDedicated = false },
{ ref = ws:FindFirstChild("Monsters"), isDedicated = false },
{ ref = ws:FindFirstChild("Mob"), isDedicated = false },
{ ref = ws:FindFirstChild("Mobs"), isDedicated = false }
}
local function passesMainlandBossPreFilter(m)
local cn = (m.Name or ""):lower()
return cn:find("hydra", 1, true) ~= nil
or cn:find("seaking", 1, true) ~= nil
or cn:find("sea king", 1, true) ~= nil
or cn:find("seadragon", 1, true) ~= nil
or cn:find("sea dragon", 1, true) ~= nil
or cn:find("seabeast", 1, true) ~= nil
or cn:find("sea beast", 1, true) ~= nil
end
local function checkModel(boss)
if not (boss and boss:IsA("Model") and boss:IsDescendantOf(ws)) or seenModels[boss] then return end
seenModels[boss] = true
local bossType, prio, isExcluded = getgenv()._ClassifySeaBossModel(boss)
if not bossType or isExcluded or bossType == "Ghost Ship" then return end
local root = getgenv()._ResolveBossRootPart(boss, bossType)
if not root then return end
if root.Position.Y <= -120 then return end
local isAlive, hpVal = isBossModelAlive(boss)
if isAlive then
table.insert(candidates, { root = root, model = boss, bossType = bossType, prio = prio, hp = hpVal or 1 })
end
end
for _, entry in ipairs(folders) do
local folder = entry.ref
if folder then
for _, child in ipairs(folder:GetChildren()) do
if child:IsA("Model") then
if entry.isDedicated or passesMainlandBossPreFilter(child) then
checkModel(child)
end
elseif child:IsA("Folder") then
for _, sub in ipairs(child:GetChildren()) do
if sub:IsA("Model") and (entry.isDedicated or passesMainlandBossPreFilter(sub)) then
checkModel(sub)
end
end
end
end
end
end
for _, child in ipairs(ws:GetChildren()) do
if child:IsA("Model") then
local cn = child.Name:lower()
if cn:find("hydra", 1, true) or cn:find("seaking", 1, true) or cn:find("sea king", 1, true)
or cn:find("seadragon", 1, true) or cn:find("sea dragon", 1, true)
or cn:find("seabeast", 1, true) or cn:find("sea beast", 1, true) then
checkModel(child)
end
end
end
if #candidates > 0 then
local activeModel = getgenv()._ActiveM1Boss
table.sort(candidates, function(a, b)
if a.prio ~= b.prio then return a.prio < b.prio end
local aSticky = (activeModel ~= nil and a.model == activeModel)
local bSticky = (activeModel ~= nil and b.model == activeModel)
if aSticky ~= bSticky then return aSticky end
return (a.hp or 0) < (b.hp or 0)
end)
local top = candidates[1]
getgenv()._BossRootCache = { root = top.root, model = top.model, bossType = top.bossType, hp = top.hp, t = now }
return top.root, top.hp, top.model, top.bossType
end
getgenv()._BossRootCache = { root = nil, model = nil, bossType = nil, hp = 0, t = now }
return nil, 0, nil, nil
end
pcall(function()
local rep = game:GetService("ReplicatedStorage")
local lastAutoSavedByType = {}
local function syncCurrentServerBossTimers(forceEntryFlag)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local detected = ScanAllBossTimers()
if #detected == 0 then return end
local curJid = tostring(game.JobId or "")
if #curJid < 32 then return end
local nowT = tick()
local curPCount = 1
pcall(function() curPCount = #game:GetService("Players"):GetPlayers() end)
for _, b in ipairs(detected) do
if b.bossType == "Sea King" or b.bossType == "Hydra" then
local secRem = tonumber(b.secondsRemaining) or 0
local bucketStr = (secRem <= 0) and "ALIVE" or tostring(math.floor(secRem / 30))
local sig = curJid .. "|" .. tostring(b.bossType) .. "|" .. bucketStr
local prevEntry = lastAutoSavedByType[b.bossType]
local elapsedAuto = prevEntry and math.max(0, nowT - prevEntry.t) or 9999
local expectedAutoSec = prevEntry and math.max(0, (tonumber(prevEntry.sec) or 0) - elapsedAuto) or secRem
local driftAutoSec = prevEntry and math.abs(secRem - expectedAutoSec) or 0
local pCountCrossAuto = (prevEntry ~= nil and prevEntry.pCount ~= nil and elapsedAuto >= 6.0)
and (
(prevEntry.pCount < 9 and curPCount >= 9)
or (prevEntry.pCount < 10 and curPCount >= 10)
or (prevEntry.pCount >= 9 and curPCount <= 8)
or (math.abs(curPCount - prevEntry.pCount) >= 3)
)
local autoDedupeSec = (secRem <= 180) and 20 or 45
local shouldFire = (not prevEntry)
or (sig ~= prevEntry.sig)
or (elapsedAuto >= autoDedupeSec)
or (b.isConfirmedHydra == true and not prevEntry.confirmed)
or (prevEntry.sec > 120 and secRem > 0 and secRem <= 120)
or (prevEntry.sec > 90 and secRem > 0 and secRem <= 90)
or (prevEntry.sec > 0 and secRem <= 0)
or (driftAutoSec >= 4)
or pCountCrossAuto
if shouldFire then
local curEntry = { sig = sig, t = nowT, sec = secRem, confirmed = (b.isConfirmedHydra == true), pCount = curPCount }
lastAutoSavedByType[b.bossType] = curEntry
if b.bossType == "Sea King" or b.bossType == "Hydra" then
getgenv()._HasReportedCurrentServer = true
end
local bCopy = b
ApiClient:PushServerAndBossParallel(curJid, bCopy, {
reportVisited = false,
placeId = game.PlaceId,
forceEntry = (forceEntryFlag == true),
onDone = function(okC, okP, resP)
local isPhantomSkip = (type(resP) == "table" and resP.skipped == "phantom_sm_unleashed")
if (not (okC and okP == true)) and (not isPhantomSkip) and lastAutoSavedByType[bCopy.bossType] == curEntry then
lastAutoSavedByType[bCopy.bossType] = nil
end
end
})
end
end
end
end
getgenv()._ForceResyncCurrentServerTimer = function()
lastAutoSavedByType = {}
syncCurrentServerBossTimers(true)
end
local lastSmAttrScanTick = 0
local prevSmUnl, prevSmSec, prevSmTick = nil, nil, 0
local anchorSmSpawnJob, anchorSmSpawnMs = "", 0
trackConnection("SeaMonsterAttrSave", rep:GetAttributeChangedSignal("SeaMonsterSpawnText"):Connect(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local attr = rep:GetAttribute("SeaMonsterSpawnText")
local isUnlNow = (type(isUnleashedTimerText) == "function" and isUnleashedTimerText(attr)) or false
local secNow = (not isUnlNow and type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(attr) or nil
local edgeMsNow = nil
local nowA = tick()
getgenv()._LastSmAttrChangedTick = nowA
local wasUnl, wasSec, wasTick = prevSmUnl, prevSmSec, prevSmTick
local curJobAttr = tostring(game.JobId or "")
local curJobNormA = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(curJobAttr) or curJobAttr:lower()
local isVerifiedEdge = false
if secNow ~= nil and secNow > 0 then
edgeMsNow = (ApiClient and type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local dtEdge = nowA - (wasTick or 0)
isVerifiedEdge = (wasSec ~= nil and wasSec == (secNow + 1) and dtEdge >= 0.45 and dtEdge <= 1.85)
getgenv()._SmTickEdgeSec = secNow
getgenv()._SmTickEdgeMs = edgeMsNow
getgenv()._SmTickEdgeClockMs = os.clock() * 1000
getgenv()._SmTickEdgeVerified = isVerifiedEdge
getgenv()._SmTickEdgeJob = curJobNormA
if isVerifiedEdge == true and #curJobNormA >= 32 and getgenv()._ExactEdgeUpgradedJob ~= curJobNormA then
getgenv()._ExactEdgeUpgradedJob = curJobNormA
local secEdgeCap = secNow
local attrEdgeCap = attr
local rawJobEdgeCap = curJobAttr
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if not (ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "") then return end
if game.PlaceId ~= 6381829480 then return end
local isHdEdge = (type(detectIsHydraInServer) == "function" and detectIsHydraInServer(attrEdgeCap, secEdgeCap) == true) or false
local btEdge = isHdEdge and "Hydra" or "Sea King"
local prevEdgeRec = type(ApiClient._LastReportSpawnByKey) == "table" and ApiClient._LastReportSpawnByKey[rawJobEdgeCap .. "|" .. btEdge] or nil
if type(prevEdgeRec) ~= "table" or prevEdgeRec.exactClock ~= true then
pcall(ApiClient.ReportBossSpawn, ApiClient, rawJobEdgeCap, btEdge, secEdgeCap, "N/A", 2, isHdEdge, nil, false)
end
end)
end
end
prevSmUnl, prevSmSec, prevSmTick = isUnlNow, secNow, nowA
if isUnlNow then
anchorSmSpawnMs = 0
if not wasUnl then
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local smP0 = (type(getgenv()._ProbeSeaMonsterState) == "function") and getgenv()._ProbeSeaMonsterState(true) or nil
if smP0 and smP0.hasAlive == true then
syncCurrentServerBossTimers()
else
task.delay(0.10, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local smPUnl = (type(getgenv()._ProbeSeaMonsterState) == "function") and getgenv()._ProbeSeaMonsterState(true) or nil
if smPUnl and smPUnl.hasAlive == true then
syncCurrentServerBossTimers()
end
end)
end
end)
end
return
end
local isFirstCd = (wasSec == nil and secNow ~= nil and secNow > 0)
local isRollover = (wasUnl == true and secNow ~= nil and secNow > 0)
local isImminentCross = false
if wasSec ~= nil and secNow ~= nil and secNow > 0 then
isImminentCross = (wasSec > 240 and secNow <= 240)
or (wasSec > 210 and secNow <= 210)
or (wasSec > 190 and secNow <= 190)
or (wasSec > 150 and secNow <= 150)
or (wasSec > 90 and secNow <= 90)
or (wasSec > 60 and secNow <= 60)
or (wasSec > 30 and secNow <= 30)
or (wasSec > 15 and secNow <= 15)
if isImminentCross and ApiClient and type(ApiClient._BumpEvent0msStat) == "function" then
ApiClient:_BumpEvent0msStat("tierBorder0ms", "border_" .. tostring(secNow) .. "s")
end
end
local isTimerDrift = (wasSec ~= nil and secNow ~= nil and secNow > 0 and math.abs(secNow - math.max(0, wasSec - math.max(0, nowA - wasTick))) >= 2)
if isRollover and ApiClient and type(ApiClient._LastReportSpawnByKey) == "table" and #curJobAttr >= 32 then
ApiClient._LastReportSpawnByKey[curJobAttr .. "|Hydra"] = nil
ApiClient._LastReportSpawnByKey[curJobAttr .. "|Sea King"] = nil
end
local isFirstVerifiedEdge = (isVerifiedEdge and #curJobNormA >= 32 and getgenv()._ExactEdgePushedJob ~= curJobNormA)
if isFirstVerifiedEdge then
getgenv()._ExactEdgePushedJob = curJobNormA
end
if secNow ~= nil and secNow > 0 and edgeMsNow ~= nil then
local curAnchorMs = edgeMsNow + secNow * 1000
local attrDriftThresh = (isVerifiedEdge and ApiClient and ApiClient._ApiClockCalibrated == true) and 650 or 1000
if anchorSmSpawnJob ~= curJobAttr or anchorSmSpawnMs <= 0 then
anchorSmSpawnJob = curJobAttr
anchorSmSpawnMs = curAnchorMs
elseif math.abs(curAnchorMs - anchorSmSpawnMs) >= attrDriftThresh then
isTimerDrift = true
anchorSmSpawnMs = curAnchorMs
end
end
if isFirstVerifiedEdge or isRollover then
lastSmAttrScanTick = nowA
task.defer(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if type(getgenv()._ForceResyncCurrentServerTimer) == "function" then
pcall(getgenv()._ForceResyncCurrentServerTimer)
else
syncCurrentServerBossTimers()
end
end)
elseif isFirstCd or isImminentCross or isTimerDrift or (nowA - lastSmAttrScanTick) >= 15 then
lastSmAttrScanTick = nowA
task.defer(syncCurrentServerBossTimers)
end
end))
local function syncOnHydraAttrFlip()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local hdVal = rep:GetAttribute("Hydra")
local curJidHd = tostring(game.JobId or "")
if hdVal == true then
lastAutoSavedByType["Sea King"] = nil
task.defer(syncCurrentServerBossTimers)
elseif hdVal == false and #curJidHd >= 32 then
local repMapHd = ApiClient and ApiClient._LastReportSpawnByKey
if (type(repMapHd) == "table" and repMapHd[curJidHd .. "|Hydra"] ~= nil) or lastAutoSavedByType["Hydra"] ~= nil then
lastAutoSavedByType["Hydra"] = nil
lastAutoSavedByType["Sea King"] = nil
task.defer(syncCurrentServerBossTimers)
end
end
end
trackConnection("HydraAttrSave", rep:GetAttributeChangedSignal("Hydra"):Connect(syncOnHydraAttrFlip))
if rep:GetAttribute("Hydra") == true then
local curJidHdBoot = tostring(game.JobId or "")
local repMapBoot = ApiClient and ApiClient._LastReportSpawnByKey
if #curJidHdBoot >= 32 and (type(repMapBoot) ~= "table" or repMapBoot[curJidHdBoot .. "|Hydra"] == nil) then
task.defer(syncCurrentServerBossTimers)
end
end
local function isDepth2BossModel(f, ch)
return ch and ch:IsA("Model") and (ch.Parent == f or (ch.Parent and ch.Parent.Parent == f and ch.Parent:IsA("Folder")))
end
local function resolveAddedBossModel(f, ch)
if not ch then return nil end
if isDepth2BossModel(f, ch) then return ch end
if ch:IsA("Humanoid") then
local p1 = ch.Parent
if isDepth2BossModel(f, p1) then return p1 end
local p2 = p1 and p1.Parent
if isDepth2BossModel(f, p2) then return p2 end
end
return nil
end
local deathHookSeq = 0
local function attachBossDeath0ms(modelObj, bossTypeStr)
if not (modelObj and (bossTypeStr == "Hydra" or bossTypeStr == "Sea King")) then return end
local hookedTbl = getgenv()._HookedBossDeathModels
if type(hookedTbl) ~= "table" then
hookedTbl = setmetatable({}, { __mode = "k" })
getgenv()._HookedBossDeathModels = hookedTbl
end
if hookedTbl[modelObj] == _myBootGen then return end
hookedTbl[modelObj] = _myBootGen
deathHookSeq = deathHookSeq + 1
local myHookId = deathHookSeq
local hkSuffix = tostring(bossTypeStr) .. "_" .. tostring(myHookId)
local diedConn, hpConn, subConn, ancConn = nil, nil, nil, nil
local function disconnectDeathConns()
if diedConn then pcall(function() diedConn:Disconnect() end); diedConn = nil end
if hpConn then pcall(function() hpConn:Disconnect() end); hpConn = nil end
if subConn then pcall(function() subConn:Disconnect() end); subConn = nil end
if ancConn then pcall(function() ancConn:Disconnect() end); ancConn = nil end
local cTbl = getgenv()._TestHubConnections
if type(cTbl) == "table" then
cTbl["BossDeathDied_" .. hkSuffix] = nil
cTbl["BossDeathHp_" .. hkSuffix] = nil
cTbl["BossDeathAnc_" .. hkSuffix] = nil
cTbl["BossDeathSub_" .. hkSuffix] = nil
end
end
local function fireBossDeathOnce()
disconnectDeathConns()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local firedTbl = getgenv()._FiredBossDeathModels
if type(firedTbl) ~= "table" then
firedTbl = setmetatable({}, { __mode = "k" })
getgenv()._FiredBossDeathModels = firedTbl
end
if firedTbl[modelObj] then return end
firedTbl[modelObj] = true
getgenv()._SmProbeCache = nil
getgenv()._BossRootCache = nil
getgenv()._HudBossCheckCache = nil
if type(getgenv()._InvalidateSeaBossChestsCache) == "function" then
pcall(getgenv()._InvalidateSeaBossChestsCache)
else
getgenv()._SeaBossChestsCache = nil
end
if getgenv()._SmWasPresentInServer == true and bossTypeStr ~= "Hydra" then
getgenv()._LastSmKilledTick = tick()
getgenv()._LastKilledBossType = bossTypeStr
getgenv()._SmKilledType = bossTypeStr
end
if ApiClient and type(ApiClient._BumpEvent0msStat) == "function" then
ApiClient:_BumpEvent0msStat("bossDied", "died_" .. bossTypeStr)
end
local myDeathGen = _myBootGen
local deathJid = tostring(game.JobId or "")
task.spawn(function()
if getgenv()._TestHubBootGen ~= myDeathGen then return end
if not (ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and #deathJid >= 32) then return end
if bossTypeStr == "Hydra" and type(ApiClient.ReportHydraChestSink) == "function" and type(getIslandInfo) == "function" then
local okID, iTD, _, iTxtD = pcall(getIslandInfo)
if okID and iTD == "Hydra" and type(iTxtD) == "string" and iTxtD ~= "Không xác định" and type(parseValidCountdownSeconds) == "function" then
local pSD = parseValidCountdownSeconds(iTxtD)
if pSD and pSD > 0 and pSD <= 360 then
pcall(ApiClient.ReportHydraChestSink, ApiClient, deathJid, 3, iTxtD, pSD, "floating", nil, false, "Hydra")
if type(ApiClient._BumpEvent0msStat) == "function" then
ApiClient:_BumpEvent0msStat("hydraFloat0ms", "hydra_float_0ms")
end
end
end
end
task.wait(0.25)
if getgenv()._TestHubBootGen ~= myDeathGen then return end
local smPD = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(false, true, true)) or nil
local remChD = (type(smPD) == "table" and tonumber(smPD.smUnopenedChests)) or 0
if remChD <= 0 then
task.wait(0.65)
if getgenv()._TestHubBootGen ~= myDeathGen then return end
smPD = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(false, true, true)) or nil
remChD = (type(smPD) == "table" and tonumber(smPD.smUnopenedChests)) or 0
end
if remChD > 0 then
if bossTypeStr == "Hydra" and getgenv()._SmWasPresentInServer == true and getgenv()._LastSmKilledTick == nil then
getgenv()._LastSmKilledTick = tick()
getgenv()._LastKilledBossType = "Hydra"
getgenv()._SmKilledType = "Hydra"
end
if type(ApiClient.ReportBossDefeated) == "function" then
pcall(ApiClient.ReportBossDefeated, ApiClient, deathJid, bossTypeStr, remChD, 2, true)
end
if bossTypeStr == "Hydra" and type(ApiClient.ReportHydraChestSink) == "function" then
local sTxtD2, sSecD2 = nil, nil
if type(getIslandInfo) == "function" then
local okID2, iTD2, _, iTxtD2 = pcall(getIslandInfo)
if okID2 and iTD2 == "Hydra" and type(iTxtD2) == "string" and iTxtD2 ~= "Không xác định" then
sTxtD2 = iTxtD2
if type(parseValidCountdownSeconds) == "function" then
local pSD2 = parseValidCountdownSeconds(iTxtD2)
if pSD2 and pSD2 > 0 and pSD2 <= 360 then sSecD2 = pSD2 end
end
end
end
pcall(ApiClient.ReportHydraChestSink, ApiClient, deathJid, remChD, sTxtD2, sSecD2, "floating", nil, false, "Hydra")
end
end
end)
end
local function bindHumDeath(humObj)
if not (humObj and humObj:IsA("Humanoid")) then return end
if humObj.Health <= 0 then
disconnectDeathConns()
return
end
diedConn = humObj.Died:Connect(fireBossDeathOnce)
hpConn = humObj:GetPropertyChangedSignal("Health"):Connect(function()
if getgenv()._TestHubBootGen ~= _myBootGen then
disconnectDeathConns()
return
end
if humObj.Health <= 0 then
fireBossDeathOnce()
end
end)
trackConnection("BossDeathDied_" .. hkSuffix, diedConn)
trackConnection("BossDeathHp_" .. hkSuffix, hpConn)
end
ancConn = modelObj.AncestryChanged:Connect(function(_, newParent)
if newParent == nil or getgenv()._TestHubBootGen ~= _myBootGen then
disconnectDeathConns()
end
end)
trackConnection("BossDeathAnc_" .. hkSuffix, ancConn)
local humNow = modelObj:FindFirstChildOfClass("Humanoid") or modelObj:FindFirstChildWhichIsA("Humanoid", true)
if humNow then
bindHumDeath(humNow)
else
subConn = modelObj.ChildAdded:Connect(function(subCh)
if getgenv()._TestHubBootGen ~= _myBootGen then
disconnectDeathConns()
return
end
if subCh and subCh:IsA("Humanoid") then
if subConn then pcall(function() subConn:Disconnect() end); subConn = nil end
bindHumDeath(subCh)
end
end)
trackConnection("BossDeathSub_" .. hkSuffix, subConn)
end
end
local lastSmModelSyncTick = 0
local lastSmErrLogTick = 0
local function attachBossFolderListeners(f)
if not f then return end
local onSmRemoved
local function onSmAdded(ch)
local okSmA, errSmA = pcall(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if ch and ch:IsA("Folder") then
trackConnection("SeaMonsterSubAdded_" .. ch.Name, ch.ChildAdded:Connect(onSmAdded))
trackConnection("SeaMonsterSubRemoved_" .. ch.Name, ch.ChildRemoved:Connect(onSmRemoved))
for _, exCh in ipairs(ch:GetChildren()) do
onSmAdded(exCh)
end
return
end
local mObj = resolveAddedBossModel(f, ch)
if not mObj then return end
local bt, _, ex = getgenv()._ClassifySeaBossModel(mObj)
if (bt == "Hydra" or bt == "Sea King") and not ex then
getgenv()._BossRootCache = nil
getgenv()._HudBossCheckCache = nil
getgenv()._ActiveSeaBossIslandCache = nil
getgenv()._SmProbeCache = nil
if bt == "Hydra" then
getgenv()._LastHydraZeroHpTick = nil
end
attachBossDeath0ms(mObj, bt)
local nowS = tick()
if (nowS - lastSmModelSyncTick) >= 1.0 then
lastSmModelSyncTick = nowS
local humAliveNow = mObj:FindFirstChildOfClass("Humanoid") or mObj:FindFirstChildWhichIsA("Humanoid", true)
if humAliveNow and humAliveNow.Health > 0 and ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" then
local spawnJid0 = tostring(game.JobId or "")
local spawnBt0 = bt
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if #spawnJid0 >= 32 then
pcall(ApiClient.ReportBossSpawn, ApiClient, spawnJid0, spawnBt0, 0, "N/A", 2, spawnBt0 == "Hydra", nil, true)
if type(ApiClient._BumpEvent0msStat) == "function" then
ApiClient:_BumpEvent0msStat("bossSpawned", "spawn_" .. spawnBt0)
end
end
end)
else
task.delay(0.15, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local aliveNow = (type(getgenv()._ProbeSeaMonsterState) == "function") and (getgenv()._ProbeSeaMonsterState(true, false, true).hasAlive == true)
syncCurrentServerBossTimers()
if not aliveNow then
task.delay(0.75, syncCurrentServerBossTimers)
end
end)
end
end
end
end)
if not okSmA and (tick() - lastSmErrLogTick) >= 5.0 then
lastSmErrLogTick = tick()
getgenv()._LastLoopError = { loop = "onSmAdded", err = tostring(errSmA), t = lastSmErrLogTick }
end
end
onSmRemoved = function(ch)
local okSmR, errSmR = pcall(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if ch and ch:IsA("Model") then
getgenv()._SmProbeCache = nil
local knownT = (type(getgenv()._KnownSeaBossModels) == "table" and getgenv()._KnownSeaBossModels[ch]) or nil
local isSmMatch = (knownT == "Hydra" or knownT == "Sea King")
if (not isSmMatch) and (not knownT) and isDepth2BossModel(f, ch) then
local bt, _, ex = getgenv()._ClassifySeaBossModel(ch)
isSmMatch = (bt == "Hydra" or bt == "Sea King") and (not ex)
end
if isSmMatch and getgenv()._SmWasPresentInServer == true and getgenv()._LastSmKilledTick == nil then
getgenv()._LastSmModelRemovedTick = tick()
end
end
end)
if not okSmR and (tick() - lastSmErrLogTick) >= 5.0 then
lastSmErrLogTick = tick()
getgenv()._LastLoopError = { loop = "onSmRemoved", err = tostring(errSmR), t = lastSmErrLogTick }
end
end
if f.Name == "SeaMonster" then
trackConnection("SeaMonsterAddedSync", f.ChildAdded:Connect(onSmAdded))
trackConnection("SeaMonsterRemovedKill", f.ChildRemoved:Connect(onSmRemoved))
for _, sub in ipairs(f:GetChildren()) do
if sub:IsA("Folder") then
trackConnection("SeaMonsterSubAdded_" .. sub.Name, sub.ChildAdded:Connect(onSmAdded))
trackConnection("SeaMonsterSubRemoved_" .. sub.Name, sub.ChildRemoved:Connect(onSmRemoved))
for _, exSubCh in ipairs(sub:GetChildren()) do
local btEx, _, exFlag = getgenv()._ClassifySeaBossModel(exSubCh)
if (btEx == "Hydra" or btEx == "Sea King") and not exFlag then
attachBossDeath0ms(exSubCh, btEx)
end
end
elseif sub:IsA("Model") then
local btEx, _, exFlag = getgenv()._ClassifySeaBossModel(sub)
if (btEx == "Hydra" or btEx == "Sea King") and not exFlag then
attachBossDeath0ms(sub, btEx)
end
end
end
end
end
local smF = workspace:FindFirstChild("SeaMonster")
if smF then attachBossFolderListeners(smF) end
if not smF then
trackConnection("BossFolderWatch", workspace.ChildAdded:Connect(function(ch)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if ch and ch.Name == "SeaMonster" then
attachBossFolderListeners(ch)
end
end))
end
local function isRealHydraIslandName(nl)
return (nl:find("hydra", 1, true) ~= nil)
or (nl:find("sea king thunder", 1, true) ~= nil)
or (nl:find("sea king water", 1, true) ~= nil)
or (nl:find("sea king lava", 1, true) ~= nil)
or (nl:find("dragonlocation", 1, true) ~= nil)
or (nl:find("seadragonlocation", 1, true) ~= nil)
end
local function attachIslandFolderListeners(islF)
if not islF then return end
trackConnection("IslandFolderAdded", islF.ChildAdded:Connect(function(ch)
if getgenv()._TestHubBootGen ~= _myBootGen or not ch then return end
local nl = tostring(ch.Name or ""):lower()
if nl:find("hydra", 1, true) or nl:find("king", 1, true) or nl:find("legacy", 1, true) or nl:find("dragon", 1, true) or nl:find("chest", 1, true) then
getgenv()._ActiveSeaBossIslandCache = nil
if type(getgenv()._InvalidateSeaBossChestsCache) == "function" then
pcall(getgenv()._InvalidateSeaBossChestsCache)
else
getgenv()._SeaBossChestsCache = nil
end
end
end))
trackConnection("IslandFolderRemoved", islF.ChildRemoved:Connect(function(ch)
if getgenv()._TestHubBootGen ~= _myBootGen or not ch then return end
getgenv()._ActiveSeaBossIslandCache = nil
if type(getgenv()._InvalidateSeaBossChestsCache) == "function" then
pcall(getgenv()._InvalidateSeaBossChestsCache)
else
getgenv()._SeaBossChestsCache = nil
end
if game.PlaceId ~= 6381829480 then return end
local nl = tostring(ch.Name or ""):lower()
if not isRealHydraIslandName(nl) then return end
local curI, curIT = nil, nil
if type(getCurrentIsland) == "function" then
local okCI, ciObj, ciType = pcall(getCurrentIsland)
if okCI then curI, curIT = ciObj, ciType end
end
if curI ~= nil and curIT == "Hydra" then return end
local curJidSunk = tostring(game.JobId or "")
local normJidSunk = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(curJidSunk) or curJidSunk:lower()
if #normJidSunk < 32 then return end
local smPSunk = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(false, true, true)) or nil
if type(smPSunk) == "table" and (smPSunk.hasAlive == true or (tonumber(smPSunk.smUnopenedChests) or 0) > 0) then
return
end
local trEntrySunk = (type(getgenv()._HydraSinkTrackByJob) == "table") and getgenv()._HydraSinkTrackByJob[normJidSunk] or nil
local hasFloatTrack = (type(trEntrySunk) == "table" and trEntrySunk.lastStatus == "floating")
local matchedCacheItem = nil
if ApiClient and type(ApiClient._HydraFloatingChestsCache) == "table" and type(ApiClient._HydraFloatingChestsCache.floating) == "table" then
for _, fItS in ipairs(ApiClient._HydraFloatingChestsCache.floating) do
if type(fItS) == "table" and tostring(fItS.status or "floating"):lower() ~= "sunk" and ApiClient:NormalizeJobId(fItS.jobId) == normJidSunk then
matchedCacheItem = fItS
break
end
end
end
if not (hasFloatTrack or matchedCacheItem ~= nil) then return end
if workspace.StreamingEnabled then
local nowMsSunk = (ApiClient and type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local sinkMsKnown = (type(trEntrySunk) == "table" and tonumber(trEntrySunk.sinkAtMs)) or 0
if sinkMsKnown <= 0 and type(matchedCacheItem) == "table" then
local rawS = tonumber(matchedCacheItem.sinkAt) or 0
sinkMsKnown = (rawS > 0 and rawS < 1e11) and (rawS * 1000) or rawS
end
local expiredSunk = (sinkMsKnown > 0 and sinkMsKnown <= (nowMsSunk + 15000))
local nearBossSunk = false
pcall(function()
local lpS = game.Players.LocalPlayer
local hrpS = lpS and lpS.Character and lpS.Character:FindFirstChild("HumanoidRootPart")
local lastPosS = getgenv()._LastSmBossPos or getgenv()._LastSeaBossPos
if hrpS and lastPosS then
nearBossSunk = ((hrpS.Position - lastPosS).Magnitude < 650)
end
end)
if not (expiredSunk or nearBossSunk) then
return
end
end
if matchedCacheItem then
matchedCacheItem.status = "sunk"
end
local mySunkGen = _myBootGen
task.spawn(function()
if getgenv()._TestHubBootGen ~= mySunkGen then return end
if ApiClient and type(ApiClient.ReportHydraChestSink) == "function" then
pcall(ApiClient.ReportHydraChestSink, ApiClient, curJidSunk, 0, "00:00", 0, "sunk", nil, true, "Hydra")
end
if ApiClient and type(ApiClient._BumpEvent0msStat) == "function" then
ApiClient:_BumpEvent0msStat("hydraSunk0ms", "island_removed_sunk")
end
end)
end))
end
local islFNow = workspace:FindFirstChild("Island")
if islFNow then
attachIslandFolderListeners(islFNow)
else
trackConnection("IslandFolderWatch", workspace.ChildAdded:Connect(function(ch)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if ch and ch.Name == "Island" then
attachIslandFolderListeners(ch)
end
end))
end
if game.PlaceId ~= 6381829480 then
task.defer(syncCurrentServerBossTimers)
end
end)
local function getBossCombatAimPart(bossRoot, refPos)
if not bossRoot then return nil end
local model = (type(getgenv()._ResolveBossModelFromPart) == "function" and select(1, getgenv()._ResolveBossModelFromPart(bossRoot))) or bossRoot.Parent
if not (model and model:IsA("Model")) then return bossRoot end
local aimCache = getgenv()._BossAimPartCache
if not aimCache then
aimCache = setmetatable({}, { __mode = "k" })
getgenv()._BossAimPartCache = aimCache
end
local now = tick()
local cached = aimCache[model]
if cached and cached.part and cached.part.Parent and (now - cached.t) < 2.0
and (cached.part.Position.Y + (cached.part.Size.Y * 0.35)) >= -6 then
return cached.part
end
local bestPart = nil
local coreNames = getgenv()._BossAimCoreNames
if not coreNames then
coreNames = {"HumanoidRootPart", "Main", "Hull", "UpperTorso", "Torso", "Hitbox", "Body", "RootPart"}
getgenv()._BossAimCoreNames = coreNames
end
for _, pname in ipairs(coreNames) do
local p = model:FindFirstChild(pname) or model:FindFirstChild(pname, true)
if p and p:IsA("BasePart") and (p.Position.Y + (p.Size.Y * 0.35)) >= -6 then
bestPart = p
break
end
end
if not bestPart then
local headNames = getgenv()._BossAimHeadNames
if not headNames then
headNames = {"Head", "Head1", "Head2", "Head3"}
getgenv()._BossAimHeadNames = headNames
end
local bestHeadDist = math.huge
local hasRef = (typeof(refPos) == "Vector3")
for _, hname in ipairs(headNames) do
local hp = model:FindFirstChild(hname) or model:FindFirstChild(hname, true)
if hp and hp:IsA("BasePart") and (hp.Position.Y + (hp.Size.Y * 0.35)) >= -6 then
if hasRef then
local dH = (hp.Position - refPos).Magnitude
if dH < bestHeadDist then
bestHeadDist = dH
bestPart = hp
end
else
bestPart = hp
break
end
end
end
end
local resolved = bestPart or bossRoot
aimCache[model] = { part = resolved, t = now }
return resolved
end
local function getChestLootPart(chest)
if not chest then return nil end
if chest:IsA("BasePart") then return chest end
local bestTouch, bestPrompt, bestClick = nil, nil, nil
for _, d in ipairs(chest:GetDescendants()) do
if not bestTouch and d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") then
bestTouch = d.Parent
elseif not bestPrompt and d:IsA("ProximityPrompt") and d.Parent and d.Parent:IsA("BasePart") then
bestPrompt = d.Parent
elseif not bestClick and d:IsA("ClickDetector") and d.Parent and d.Parent:IsA("BasePart") then
bestClick = d.Parent
end
if bestTouch then break end
end
if bestTouch then return bestTouch end
if bestPrompt then return bestPrompt end
if bestClick then return bestClick end
return chest:FindFirstChild("TopPart")
or chest:FindFirstChild("Top")
or chest:FindFirstChild("ChestTop")
or chest:FindFirstChild("RootPart")
or chest:FindFirstChild("BottumPart")
or chest:FindFirstChild("Bottum")
or chest:FindFirstChild("KeyPart")
or (chest:IsA("Model") and chest.PrimaryPart)
or chest:FindFirstChildWhichIsA("BasePart")
or chest:FindFirstChild("TopPart", true)
or chest:FindFirstChild("Top", true)
or chest:FindFirstChild("ChestTop", true)
or chest:FindFirstChild("RootPart", true)
or chest:FindFirstChildWhichIsA("BasePart", true)
end
getgenv()._GetObjWorldPos = function(obj)
if not obj then return nil end
if obj:IsA("BasePart") then
return obj.Position
elseif obj:IsA("Model") then
local ok, cf = pcall(obj.GetPivot, obj)
if ok and cf then return cf.Position end
end
local bp = obj:FindFirstChildWhichIsA("BasePart", true)
return bp and bp.Position or nil
end
getgenv()._GetChestPersistKey = function(chest)
if not chest then return nil end
local getPosFn = getgenv()._GetObjWorldPos
local pos = type(getPosFn) == "function" and getPosFn(chest) or nil
if not pos then return nil end
local attrNm = tostring(chest:GetAttribute("Name") or ""):lower()
return string.format("%s|%s@%d,%d,%d", tostring(chest.Name or ""):lower(), attrNm, math.floor(pos.X + 0.5), math.floor(pos.Y / 6 + 0.5), math.floor(pos.Z + 0.5))
end
getgenv()._MarkChestLootedPersist = function(chest, extraPart1, extraPart2)
local newWeakM = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
getgenv()._LootedChests = getgenv()._LootedChests or newWeakM()
if chest then
getgenv()._LootedChests[chest] = true
local par = chest.Parent
if par and par ~= workspace and par:IsA("Folder") then
local pLow = (par.Name or ""):lower()
if pLow:match("^chest%d+$") and pLow ~= "chests" and pLow ~= "seachests" and pLow ~= "worldchests" and pLow ~= "chestspawner" then
getgenv()._LootedChests[par] = true
end
end
end
if extraPart1 then getgenv()._LootedChests[extraPart1] = true end
if extraPart2 then getgenv()._LootedChests[extraPart2] = true end
local curJid = tostring(game.JobId or "")
if curJid ~= "" and chest and type(getgenv()._GetChestPersistKey) == "function" then
local pKey = getgenv()._GetChestPersistKey(chest)
if pKey then
local byJob = getgenv()._LootedChestKeysByJob
if type(byJob) ~= "table" then
byJob = {}
getgenv()._LootedChestKeysByJob = byJob
end
for k in pairs(byJob) do
if k ~= curJid then byJob[k] = nil end
end
byJob[curJid] = byJob[curJid] or {}
byJob[curJid][pKey] = true
end
end
end
getgenv()._GetChestOpenAnimState = function(chest)
if not chest then return false, false end
local animPlay, animDone = false, false
pcall(function()
local ac = chest:FindFirstChildOfClass("AnimationController") or chest:FindFirstChildWhichIsA("AnimationController", true)
if not ac then return end
local animator = ac:FindFirstChildOfClass("Animator") or ac
local tracks = animator:GetPlayingAnimationTracks()
if type(tracks) ~= "table" then return end
for i = 1, #tracks do
local tr = tracks[i]
if tr then
local aNm = tostring((tr.Animation and tr.Animation.Name) or ""):lower()
local tNm = tostring(tr.Name or ""):lower()
local isIdle = (aNm:find("chestanimidle", 1, true) ~= nil) or (tNm:find("chestanimidle", 1, true) ~= nil)
local isOpenAnim = (aNm:find("chestanim", 1, true) ~= nil) or (tNm:find("chestanim", 1, true) ~= nil)
or (aNm:find("chestopen", 1, true) ~= nil) or (tNm:find("chestopen", 1, true) ~= nil)
or (aNm == "open") or (tNm == "open")
if isIdle then
animPlay = true
animDone = true
return
elseif isOpenAnim then
animPlay = true
local len = tonumber(tr.Length) or 0
local pos = tonumber(tr.TimePosition) or 0
local spd = tonumber(tr.Speed) or 1
if len > 0 and pos >= (len - 0.06) and spd == 0 then
animDone = true
return
end
end
end
end
end)
return animPlay, animDone
end
getgenv()._GetChestCoinsTransparency = function(chest)
if not chest then return nil, false end
local minTr = nil
local foundAny = false
local function inspectCoinPart(part)
foundAny = true
local tr = math.max(part.Transparency, part.LocalTransparencyModifier or 0)
if minTr == nil or tr < minTr then
minTr = tr
end
end
for _, d in ipairs(chest:GetDescendants()) do
if d.Name == "Coins" then
if d:IsA("BasePart") then
inspectCoinPart(d)
elseif d:IsA("Model") or d:IsA("Folder") then
for _, sub in ipairs(d:GetDescendants()) do
if sub:IsA("BasePart") then
inspectCoinPart(sub)
end
end
end
end
end
if foundAny then
local hadTbl = getgenv()._ChestHadCoins
if type(hadTbl) ~= "table" then
local nw = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
hadTbl = nw()
getgenv()._ChestHadCoins = hadTbl
end
hadTbl[chest] = true
return minTr, true
end
if type(getgenv()._ChestHadCoins) == "table" and getgenv()._ChestHadCoins[chest] == true then
return 1.0, false
end
return nil, false
end
getgenv()._IsChestVisuallyOpened = function(chest)
if not chest then return true end
for _, attrName in ipairs({"Opened", "Looted", "Taken", "Claimed", "Collected", "Open", "IsOpened"}) do
if chest:GetAttribute(attrName) == true then
return true
end
end
local minTr = nil
local foundAnyCoins = false
local hasEnabledPrompt = false
for _, d in ipairs(chest:GetDescendants()) do
if d:IsA("BoolValue") then
local dn = d.Name
if (dn == "Opened" or dn == "Looted" or dn == "Taken" or dn == "Claimed" or dn == "Collected" or dn == "IsOpened") and d.Value == true then
return true
end
elseif d:IsA("ProximityPrompt") and d.Enabled then
hasEnabledPrompt = true
elseif d.Name == "Coins" then
if d:IsA("BasePart") then
foundAnyCoins = true
local tr = math.max(d.Transparency, d.LocalTransparencyModifier or 0)
if minTr == nil or tr < minTr then minTr = tr end
elseif d:IsA("Model") or d:IsA("Folder") then
for _, sub in ipairs(d:GetDescendants()) do
if sub:IsA("BasePart") then
foundAnyCoins = true
local tr = math.max(sub.Transparency, sub.LocalTransparencyModifier or 0)
if minTr == nil or tr < minTr then minTr = tr end
end
end
end
end
end
if hasEnabledPrompt or (foundAnyCoins and minTr ~= nil and minTr < 0.5) then
if foundAnyCoins then
local hadTbl = getgenv()._ChestHadCoins
if type(hadTbl) ~= "table" then
local nw = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
hadTbl = nw()
getgenv()._ChestHadCoins = hadTbl
end
hadTbl[chest] = true
end
return false
end
if foundAnyCoins then
local hadTbl = getgenv()._ChestHadCoins
if type(hadTbl) ~= "table" then
local nw = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
hadTbl = nw()
getgenv()._ChestHadCoins = hadTbl
end
hadTbl[chest] = true
if minTr ~= nil and minTr >= 0.85 then
return true
end
elseif type(getgenv()._ChestHadCoins) == "table" and getgenv()._ChestHadCoins[chest] == true then
local lpVis = game:GetService("Players").LocalPlayer
local hrpVis = lpVis and lpVis.Character and lpVis.Character:FindFirstChild("HumanoidRootPart")
local cPosVis = (type(getgenv()._GetObjWorldPos) == "function") and getgenv()._GetObjWorldPos(chest) or nil
if hrpVis and cPosVis and (hrpVis.Position - cPosVis).Magnitude <= 45 then
return true
end
end
if type(getgenv()._GetChestOpenAnimState) == "function" then
local aPlay, aDone = getgenv()._GetChestOpenAnimState(chest)
if aDone then
return true
end
end
return false
end
getgenv()._IsChestAlreadyLooted = function(chest, usePromptCache)
if not chest then return true end
local ws = game:GetService("Workspace")
local looted = getgenv()._LootedChests
if looted then
local cur = chest
while cur and cur ~= ws do
if looted[cur] then return true end
cur = cur.Parent
end
end
local curJid = tostring(game.JobId or "")
if curJid ~= "" and type(getgenv()._LootedChestKeysByJob) == "table" then
local jobSet = getgenv()._LootedChestKeysByJob[curJid]
if type(jobSet) == "table" and type(getgenv()._GetChestPersistKey) == "function" then
local pKey = getgenv()._GetChestPersistKey(chest)
if pKey and jobSet[pKey] == true then
return true
end
end
end
local hasInteracted = (type(getgenv()._ChestInteractions) == "table" and getgenv()._ChestInteractions[chest] ~= nil)
if hasInteracted and type(getgenv()._IsChestVisuallyOpened) == "function" and getgenv()._IsChestVisuallyOpened(chest) then
return true
end
local promptCache = getgenv()._ChestPromptCache
if not promptCache then
promptCache = setmetatable({}, { __mode = "k" })
getgenv()._ChestPromptCache = promptCache
end
local prevEntry = promptCache[chest]
local entry = usePromptCache and prevEntry or nil
if entry then
if entry.none then return false end
local anyP, anyEn = false, false
for i = 1, #entry.list do
local pr = entry.list[i]
if pr and pr.Parent then
anyP = true
if pr.Enabled then
anyEn = true
entry.hadEnabledPrompt = true
break
end
end
end
if not anyP and entry.hadEnabledPrompt then
return true
end
return anyP and (not anyEn) and (entry.hadEnabledPrompt == true)
end
local plist = {}
local anyP, anyEn = false, false
for _, pr in ipairs(chest:GetDescendants()) do
if pr:IsA("ProximityPrompt") then
anyP = true
plist[#plist + 1] = pr
if pr.Enabled then
anyEn = true
end
end
end
local hadEnabledBefore = (type(prevEntry) == "table" and prevEntry.hadEnabledPrompt == true)
if anyP then
local seenEnabled = hadEnabledBefore or anyEn
promptCache[chest] = { list = plist, hadPrompt = true, hadEnabledPrompt = seenEnabled }
return seenEnabled and (not anyEn)
elseif hadEnabledBefore then
promptCache[chest] = { list = {}, hadPrompt = true, hadEnabledPrompt = true }
return true
end
promptCache[chest] = { none = true, hadPrompt = false, hadEnabledPrompt = false }
return false
end
getgenv()._GetChestBoardLabel = function(chest)
if not chest then return "" end
local nowB = tick()
local bCache = getgenv()._ChestBoardCache
local function extractBoardText(gui)
if not gui then return "" end
local parts = {}
local gAttr = gui:GetAttribute("Name")
if type(gAttr) == "string" and gAttr ~= "" then
local ga = gAttr:gsub("^%s*(.-)%s*$", "%1")
if ga ~= "" then parts[#parts + 1] = ga end
end
for _, d in ipairs(gui:GetDescendants()) do
if d:IsA("TextLabel") and type(d.Text) == "string" then
local dt = d.Text:gsub("^%s*(.-)%s*$", "%1")
if dt ~= "" then
parts[#parts + 1] = dt
end
end
end
return table.concat(parts, " | ")
end
local function storeBillboard(mapB, gui)
if not (gui and gui:IsA("BillboardGui") and gui.Adornee ~= nil) then return end
local txt = extractBoardText(gui)
if txt == "" then return end
local ad = gui.Adornee
if not mapB[ad] then mapB[ad] = txt end
local anc = ad.Parent
for _ = 1, 2 do
if anc and anc ~= workspace and (anc:IsA("Model") or anc:IsA("Folder")) then
if not mapB[anc] then mapB[anc] = txt end
anc = anc.Parent
else
break
end
end
end
if type(bCache) ~= "table" or (nowB - (bCache.t or 0)) >= 0.4 then
local newWeakB = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
local mapB = newWeakB()
pcall(function()
local lp = game:GetService("Players").LocalPlayer
local pg = lp and lp:FindFirstChild("PlayerGui")
if not pg then return end
for _, gui in ipairs(pg:GetChildren()) do
if gui:IsA("BillboardGui") then
storeBillboard(mapB, gui)
elseif gui:IsA("ScreenGui") or gui:IsA("Folder") then
local gLow = (gui.Name or ""):lower()
if gLow:find("board", 1, true) or gLow:find("chest", 1, true) or gLow:find("reward", 1, true) then
for _, sub in ipairs(gui:GetChildren()) do
if sub:IsA("BillboardGui") then
storeBillboard(mapB, sub)
end
end
end
end
end
end)
bCache = { t = nowB, map = mapB }
getgenv()._ChestBoardCache = bCache
end
local lbl = bCache.map[chest]
if type(lbl) == "string" then
if lbl ~= "" then return lbl end
return ""
end
if chest:IsA("Model") and chest.PrimaryPart and type(bCache.map[chest.PrimaryPart]) == "string" and bCache.map[chest.PrimaryPart] ~= "" then
return bCache.map[chest.PrimaryPart]
end
local directTxt = ""
pcall(function()
local bb = chest:FindFirstChildWhichIsA("BillboardGui", true)
if bb then
directTxt = extractBoardText(bb)
end
end)
bCache.map[chest] = directTxt
return directTxt
end
getgenv()._IdentifyChestTier = function(chest)
if not chest then return 0, "", "" end
local function stripStrictPrefix(raw)
local s = tostring(raw or ""):gsub("^%s*(.-)%s*$", "%1")
local p3 = s:sub(1, 3):upper()
if p3 == "HD_" or p3 == "SK_" or p3 == "GS_" then
s = s:sub(4):gsub("^%s*(.-)%s*$", "%1")
end
return s
end
local candidates = {}
pcall(function()
for _, ak in ipairs({"Name", "ChestName", "ChestType", "Tier", "Rarity"}) do
local av = chest:GetAttribute(ak)
if av ~= nil then
local avs = tostring(av)
if avs ~= "" then candidates[#candidates + 1] = avs end
end
end
if chest.Parent then
local pLow = (chest.Parent.Name or ""):lower()
if pLow ~= "chestspawner" and pLow ~= "island" and pLow ~= "workspace" then
for _, ak in ipairs({"Name", "ChestName", "ChestType", "Tier", "Rarity"}) do
local pav = chest.Parent:GetAttribute(ak)
if pav ~= nil then
local pavs = tostring(pav)
if pavs ~= "" then candidates[#candidates + 1] = pavs end
end
end
end
end
end)
if type(chest.Name) == "string" and chest.Name ~= "" then
candidates[#candidates + 1] = chest.Name
end
if type(getgenv()._GetChestBoardLabel) == "function" then
local bLbl = getgenv()._GetChestBoardLabel(chest)
if type(bLbl) == "string" and bLbl ~= "" then
for seg in bLbl:gmatch("[^|]+") do
local st = seg:gsub("^%s*(.-)%s*$", "%1")
if st ~= "" then candidates[#candidates + 1] = st end
end
end
end
local function tierTuple(n)
if n == 4 then return 4, "T4", "HydraChest" end
if n == 3 then return 3, "T3", "DragonChest" end
if n == 2 then return 2, "T2", "SeaBeastChest" end
if n == 1 then return 1, "T1", "EpicChest" end
return nil
end
for _, raw in ipairs(candidates) do
local stripped = stripStrictPrefix(raw)
local low = stripped:lower()
if low:find("hydrachest", 1, true) or low:find("hydra chest", 1, true) then
return 4, "T4", "HydraChest"
elseif low:find("dragonchest", 1, true) or low:find("dragon chest", 1, true) then
return 3, "T3", "DragonChest"
elseif low:find("seabeastchest", 1, true) or low:find("sea beast", 1, true) then
return 2, "T2", "SeaBeastChest"
elseif low:find("epicchest", 1, true) or low:find("epic chest", 1, true) then
return 1, "T1", "EpicChest"
end
end
for _, raw in ipairs(candidates) do
local stripped = stripStrictPrefix(raw)
local low = stripped:lower()
local tStr = low:match("^t([1-4])$") or low:match("^t([1-4])%f[%W]") or low:match("%f[%w]t([1-4])%f[%W]")
if tStr then
local n = math.clamp(tonumber(tStr) or 0, 1, 4)
return tierTuple(n)
end
local ssStr = low:match("^ss([1-4])$") or low:match("^ss([1-4])%f[%W]") or low:match("%f[%w]ss([1-4])%f[%W]")
if ssStr then
local n = math.clamp(tonumber(ssStr) or 0, 1, 4)
return tierTuple(n)
end
local gsIdx = low:match("^chest(%d+)$")
if gsIdx then
return 0, "#" .. gsIdx, "Chest" .. gsIdx
end
end
return 0, "", tostring(chest.Name or "")
end
getgenv()._IdentifyChestBossType = function(obj, part, isTaggedReward, forceReeval)
if not obj then return "Sea King" end
local newWeak = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
if type(getgenv()._ChestBossTypeByObj) ~= "table" then
getgenv()._ChestBossTypeByObj = newWeak()
end
local cache = getgenv()._ChestBossTypeByObj
local function matchPrefixStr(s)
if type(s) ~= "string" or #s < 3 then return nil end
local p3 = s:sub(1, 3):upper()
if p3 == "HD_" then return "Hydra" end
if p3 == "SK_" then return "Sea King" end
if p3 == "GS_" then return "Ghost Ship" end
return nil
end
local function resolveConf1Prefix(targetObj)
local wsRef = game:GetService("Workspace")
local islRef = wsRef:FindFirstChild("Island")
local allStrs = {}
local cur = targetObj
local steps = 0
while cur and cur ~= wsRef and cur ~= islRef and steps < 3 do
local nLow = (cur.Name or ""):lower()
if nLow == "chestspawner" or nLow == "island" then break end
local aName = cur:GetAttribute("Name")
if type(aName) == "string" and aName ~= "" then
local mp = matchPrefixStr(aName)
if mp then return mp end
allStrs[#allStrs + 1] = aName
end
local cMp = matchPrefixStr(cur.Name)
if cMp then return cMp end
allStrs[#allStrs + 1] = tostring(cur.Name or "")
for _, ak in ipairs({"BossType", "EntityLoot", "ChestName", "ChestType", "Owner", "Boss"}) do
local av = cur:GetAttribute(ak)
if type(av) == "string" and av ~= "" then
local mp = matchPrefixStr(av)
if mp then return mp end
if type(getgenv()._NormalizeSeaBossName) == "function" then
local nm = getgenv()._NormalizeSeaBossName(av)
if nm then return nm end
end
allStrs[#allStrs + 1] = av
end
end
if cur:IsA("Model") then break end
cur = cur.Parent
steps = steps + 1
end
if type(getgenv()._GetChestBoardLabel) == "function" then
local bLbl = getgenv()._GetChestBoardLabel(targetObj)
if bLbl ~= "" then
for seg in bLbl:gmatch("[^|]+") do
local st = seg:gsub("^%s*(.-)%s*$", "%1")
if st ~= "" then
local bp = matchPrefixStr(st)
if bp then return bp end
allStrs[#allStrs + 1] = st
end
end
end
end
for _, s in ipairs(allStrs) do
local sl = tostring(s):lower()
if sl:find("hydrachest", 1, true) or sl:find("hydra chest", 1, true) then
return "Hydra"
elseif sl:find("ghostship", 1, true) or sl:find("ghost ship", 1, true) then
return "Ghost Ship"
end
end
return nil
end
local cached = cache[obj]
if not forceReeval and type(cached) == "table" and type(cached.boss) == "string" and cached.boss ~= "" and (cached.conf or 5) <= 3 then
local liveP1 = resolveConf1Prefix(obj)
if liveP1 then
cache[obj] = { boss = liveP1, conf = 1 }
return liveP1
end
return cached.boss
end
local ws = game:GetService("Workspace")
local getPosFn = getgenv()._GetObjWorldPos
local islandFolder = ws:FindFirstChild("Island")
local function isHydraIslandInst(isl)
if not isl then return false end
local n = isl.Name or ""
if n == "Sea King Thunder" or n == "Sea King Water" or n == "Sea King Lava" or n == "DragonLocation" or n == "SeaDragonLocation" then
return true
end
local nl = n:lower()
if nl:find("hydra", 1, true) ~= nil then
return true
end
if isl:FindFirstChild("HydraStand") ~= nil or isl:FindFirstChild("HydraStand", true) ~= nil then
return true
end
return false
end
local function isLegacyIslandInst(isl)
if not isl or isHydraIslandInst(isl) then return false end
local nl = (isl.Name or ""):lower()
return nl:match("^legacy%s*island%d*$") ~= nil or nl:find("legacy island", 1, true) ~= nil
end
local result, conf = nil, 5
result = resolveConf1Prefix(obj)
if result then
conf = 1
end
local inSeaMonsterAnc = false
local inGenericBossIslAnc = false
if not result then
local gmFolder = ws:FindFirstChild("GhostMonster")
local smFolder = ws:FindFirstChild("SeaMonster")
local cur = obj
while cur and cur ~= ws do
if gmFolder and cur == gmFolder then
result, conf = "Ghost Ship", 2
break
end
if smFolder and cur == smFolder then
inSeaMonsterAnc = true
end
local cLow = (cur.Name or ""):lower()
if cLow:find("ghost", 1, true) or cLow:find("ship", 1, true) or cLow:find("galleon", 1, true) then
result, conf = "Ghost Ship", 2
break
end
if islandFolder and cur.Parent == islandFolder then
if isHydraIslandInst(cur) then
result, conf = "Hydra", 2
elseif isLegacyIslandInst(cur) then
result, conf = "Sea King", 2
else
inGenericBossIslAnc = true
end
break
end
cur = cur.Parent
end
end
local pos = (part and part:IsA("BasePart") and part.Position) or (type(getPosFn) == "function" and getPosFn(obj)) or nil
if not result and pos then
local minDistHydra, minDistSk, minDistGs = math.huge, math.huge, math.huge
if islandFolder then
for _, isl in ipairs(islandFolder:GetChildren()) do
if isl:IsA("Model") or isl:IsA("Folder") then
local isHd = isHydraIslandInst(isl)
local isSk = (not isHd) and isLegacyIslandInst(isl)
if isHd or isSk then
local anchor = isl:FindFirstChild("HydraStand")
or isl:FindFirstChild("ChestSpawner")
or (isl:IsA("Model") and isl.PrimaryPart)
or isl:FindFirstChildWhichIsA("BasePart")
or isl
local iPos = (type(getPosFn) == "function" and getPosFn(anchor)) or (anchor:IsA("BasePart") and anchor.Position) or nil
if iPos then
local d = (pos - iPos).Magnitude
if d <= 320 then
if isHd and d < minDistHydra then minDistHydra = d end
if isSk and d < minDistSk then minDistSk = d end
end
end
end
end
end
end
local function scanBossFolderDist(folderRef, isGhostF)
if not folderRef then return end
local function checkM(m)
if not (m and m:IsA("Model")) then return end
local bt = (type(getgenv()._ClassifySeaBossModel) == "function" and select(1, getgenv()._ClassifySeaBossModel(m))) or nil
if not bt then
if isGhostF then bt = "Ghost Ship" else return end
end
local mPos = type(getPosFn) == "function" and getPosFn(m) or nil
if not mPos then return end
local d = (pos - mPos).Magnitude
if bt == "Ghost Ship" and d <= 500 and d < minDistGs then
minDistGs = d
elseif bt == "Hydra" and d <= 260 and d < minDistHydra then
minDistHydra = d
elseif bt == "Sea King" and d <= 260 and d < minDistSk then
minDistSk = d
end
end
for _, ch in ipairs(folderRef:GetChildren()) do
if ch:IsA("Model") then
checkM(ch)
elseif ch:IsA("Folder") then
for _, sub in ipairs(ch:GetChildren()) do
if sub:IsA("Model") then checkM(sub) end
end
end
end
end
scanBossFolderDist(ws:FindFirstChild("GhostMonster"), true)
scanBossFolderDist(ws:FindFirstChild("SeaMonster"), false)
if getgenv()._SmWasPresentInServer and getgenv()._LastSmBossPos then
local dSmLast = (pos - getgenv()._LastSmBossPos).Magnitude
if dSmLast <= 240 then
local lastSmT = getgenv()._SmKilledType or getgenv()._LastKilledBossType
if lastSmT == "Hydra" then
if dSmLast < minDistHydra then minDistHydra = dSmLast end
elseif lastSmT == "Sea King" then
if dSmLast < minDistSk then minDistSk = dSmLast end
end
end
end
local isBareWsChest = (obj.Parent == ws and (obj.Name or ""):lower():match("^chest%d+$") ~= nil)
local bestSm = math.min(minDistHydra, minDistSk)
local bestDist = math.min(minDistHydra, minDistSk, minDistGs)
if bestDist < math.huge then
if isBareWsChest then
if bestSm <= 120 and minDistGs == math.huge then
conf = 3
result = (minDistHydra == bestSm) and "Hydra" or "Sea King"
elseif minDistGs < math.huge then
conf = 3
result = "Ghost Ship"
end
else
conf = 3
if minDistHydra == bestDist or minDistSk == bestDist then
result = (minDistHydra == bestDist) and "Hydra" or "Sea King"
else
result = "Ghost Ship"
end
end
end
end
if not result then
local objLow = (obj.Name or ""):lower()
if obj.Parent == ws and objLow:match("^chest%d+$") ~= nil then
result, conf = "Ghost Ship", 4
end
end
if not result then
conf = 5
if isTaggedReward == nil then
pcall(function()
isTaggedReward = game:GetService("CollectionService"):HasTag(obj, "ChestReward")
end)
end
local repC = game:GetService("ReplicatedStorage")
local smK = getgenv()._SmKilledType
if inSeaMonsterAnc or inGenericBossIslAnc or isTaggedReward then
if smK == "Hydra" or smK == "Sea King" then
result = smK
elseif repC:GetAttribute("Hydra") == true then
result = "Hydra"
else
result = (type(detectIsHydraInServer) == "function" and detectIsHydraInServer()) and "Hydra" or "Sea King"
end
else
if smK == "Hydra" or smK == "Sea King" then
result = smK
elseif repC:GetAttribute("Hydra") == true then
result = "Hydra"
else
local lastK = getgenv()._LastKilledBossType
if lastK == "Hydra" or lastK == "Sea King" then
result = lastK
else
result = (type(detectIsHydraInServer) == "function" and detectIsHydraInServer()) and "Hydra" or "Sea King"
end
end
end
end
cache[obj] = { boss = result, conf = conf }
return result
end
getgenv()._InvalidateSeaBossChestsCache = function()
getgenv()._SeaBossChestsCache = nil
getgenv()._SeaBossChestSummaryCache = nil
end
local function getSeaBossChests(forceRefresh)
local nowC = tick()
local ws = game:GetService("Workspace")
local isAlreadyLootedFn = getgenv()._IsChestAlreadyLooted
local getPosFn = getgenv()._GetObjWorldPos
local cached = getgenv()._SeaBossChestsCache
local chestCacheTtl = (getgenv()._IsLootingChests == true
or (getgenv()._PostLootMultiChestGraceUntil ~= nil and nowC < getgenv()._PostLootMultiChestGraceUntil)
or (getgenv()._PostBossKillWaitStart ~= nil)) and 0.35 or 1.20
if not forceRefresh and type(cached) == "table" and (nowC - (cached.t or 0)) < chestCacheTtl then
local valid = {}
for _, c in ipairs(cached.list) do
if c and c:IsDescendantOf(ws) and not (isAlreadyLootedFn and isAlreadyLootedFn(c, true)) then
table.insert(valid, c)
end
end
return valid
end
local chests = {}
local seen = {}
local sumHdTotal, sumHdLooted, sumHdUnopened = 0, 0, 0
local sumSkTotal, sumSkLooted, sumSkUnopened = 0, 0, 0
pcall(function()
local cs = game:GetService("CollectionService")
local newWeak = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
getgenv()._BossIslandClassCache = getgenv()._BossIslandClassCache or newWeak()
local islMetaCache = getgenv()._BossIslandClassCache
local seaBossIslands = {}
local seaBossIslandList = {}
local islandFolder = ws:FindFirstChild("Island")
if islandFolder then
for _, isl in ipairs(islandFolder:GetChildren()) do
if isl:IsA("Model") or isl:IsA("Folder") then
local lowerName = (isl.Name or ""):lower()
local isExcludedIsland =
lowerName:find("gacha", 1, true) ~= nil
or lowerName:find("shop", 1, true) ~= nil
or lowerName:find("quest", 1, true) ~= nil
or lowerName:find("raid", 1, true) ~= nil
or lowerName:find("dungeon", 1, true) ~= nil
or lowerName:find("arena", 1, true) ~= nil
or lowerName:find("colosseum", 1, true) ~= nil
or lowerName:find("halloween", 1, true) ~= nil
or lowerName:find("event", 1, true) ~= nil
or lowerName:find("starter", 1, true) ~= nil
or lowerName:find("town", 1, true) ~= nil
or lowerName:find("village", 1, true) ~= nil
or lowerName:find("castle", 1, true) ~= nil
or lowerName:find("soldier", 1, true) ~= nil
or lowerName:find("headquarter", 1, true) ~= nil
or lowerName:find("floresco", 1, true) ~= nil
or lowerName:find("flor", 1, true) ~= nil
or lowerName:find("hibiscus", 1, true) ~= nil
or lowerName:find("tundra", 1, true) ~= nil
or lowerName:find("marineford", 1, true) ~= nil
or lowerName:find("fiore", 1, true) ~= nil
or lowerName:find("loaf", 1, true) ~= nil
or lowerName:find("loa", 1, true) ~= nil
or lowerName:find("bubble", 1, true) ~= nil
or lowerName:find("skull", 1, true) ~= nil
or lowerName:find("sky", 1, true) ~= nil
or lowerName:find("snow", 1, true) ~= nil
or lowerName:find("ice", 1, true) ~= nil
or lowerName:find("desert", 1, true) ~= nil
or lowerName:find("lava", 1, true) ~= nil
or lowerName:find("japan", 1, true) ~= nil
or lowerName:find("pirate", 1, true) ~= nil
or lowerName:find("lobby", 1, true) ~= nil
or lowerName:find("war", 1, true) ~= nil
or lowerName:find("graveyard", 1, true) ~= nil
or lowerName:find("stone", 1, true) ~= nil
or lowerName:find("prison", 1, true) ~= nil
or lowerName:find("port", 1, true) ~= nil
or lowerName:find("shark", 1, true) ~= nil
or lowerName:find("fishman", 1, true) ~= nil
or lowerName:find("sabaody", 1, true) ~= nil
or lowerName:find("punk", 1, true) ~= nil
or lowerName:find("dressrosa", 1, true) ~= nil
or lowerName:find("zou", 1, true) ~= nil
or lowerName:find("whole", 1, true) ~= nil
or lowerName:find("wano", 1, true) ~= nil
or lowerName:find("oni", 1, true) ~= nil
or lowerName:find("mother", 1, true) ~= nil
or lowerName:find("big mom", 1, true) ~= nil
or lowerName:find("bigmom", 1, true) ~= nil
or lowerName:find("ghost", 1, true) ~= nil
if not isExcludedIsland then
local meta = islMetaCache[isl]
local ttl = 60.0
if not meta or (nowC - (meta.t or 0)) >= ttl then
local nameMatch = lowerName:match("^legacy%s*island%d*$") ~= nil
or lowerName:find("legacy island", 1, true) ~= nil
or lowerName:find("sea king", 1, true) ~= nil
or lowerName:find("seaking", 1, true) ~= nil
or lowerName:find("hydra", 1, true) ~= nil
or lowerName == "dragonlocation"
or lowerName == "seadragonlocation"
local hdStand = isl:FindFirstChild("HydraStand")
local chSpawner = (not hdStand) and isl:FindFirstChild("ChestSpawner") or nil
local hasSpawnOrQuest = (isl:FindFirstChild("SpawnLocation") ~= nil) or (isl:FindFirstChild("Quest") ~= nil)
if (not hdStand) and (not chSpawner) and (not hasSpawnOrQuest) then
for _, c1 in ipairs(isl:GetChildren()) do
if c1:IsA("Model") or c1:IsA("Folder") then
if c1:FindFirstChild("SpawnLocation") or c1:FindFirstChild("Quest") then
hasSpawnOrQuest = true
break
end
if not hdStand then
hdStand = c1:FindFirstChild("HydraStand")
end
if not hdStand and not chSpawner then
chSpawner = c1:FindFirstChild("ChestSpawner")
end
end
end
end
local genericSpawnerOk = (chSpawner ~= nil) and (not hasSpawnOrQuest)
local anchorObj = hdStand or (genericSpawnerOk and chSpawner or nil)
local isBossIsl = nameMatch or (hdStand ~= nil) or genericSpawnerOk
if isBossIsl and not anchorObj then
anchorObj = (isl:IsA("Model") and isl.PrimaryPart) or isl:FindFirstChildWhichIsA("BasePart")
end
meta = { isBoss = isBossIsl, group = "sm", anchor = anchorObj, t = nowC }
islMetaCache[isl] = meta
end
if meta.isBoss and not seaBossIslands[isl] then
seaBossIslands[isl] = "sm"
table.insert(seaBossIslandList, { isl = isl, anchor = meta.anchor, group = "sm" })
end
end
end
end
end
local smFolderRef = ws:FindFirstChild("SeaMonster")
local function classifyChestHierarchy(obj)
local bossIslGroup = nil
local inOtherIsland = false
local inSeaMonster = false
local cur = obj
while cur and cur ~= ws do
if cur == smFolderRef then
inSeaMonster = true
end
if seaBossIslands[cur] then
bossIslGroup = seaBossIslands[cur]
break
end
if islandFolder and cur.Parent == islandFolder and not seaBossIslands[cur] then
inOtherIsland = true
break
end
cur = cur.Parent
end
return bossIslGroup, inOtherIsland, inSeaMonster
end
local function hasStrictGhostNameOrParent(obj)
if not obj then return false end
local nLow = (obj.Name or ""):lower()
if nLow:find("ghost", 1, true) or nLow:find("ship", 1, true) or nLow:find("galleon", 1, true) then
return true
end
if obj:FindFirstAncestor("GhostMonster") then
return true
end
if obj.Parent and obj.Parent ~= ws then
local pLow = (obj.Parent.Name or ""):lower()
if pLow:find("ghost", 1, true) or pLow:find("ship", 1, true) then
return true
end
end
return false
end
local function hasInteractiveOrCoins(obj)
if not obj then return false end
if obj:FindFirstChild("Coins") or obj:FindFirstChild("Coins", true) then return true end
if obj:FindFirstChildWhichIsA("TouchTransmitter", true) then return true end
if obj:FindFirstChildWhichIsA("ProximityPrompt", true) then return true end
if obj:FindFirstChildWhichIsA("ClickDetector", true) then return true end
return false
end
local function getMinDistToSmBossIsland(part)
if not part then return math.huge end
local best = math.huge
for _, entry in ipairs(seaBossIslandList) do
if entry.group ~= "gs" then
local anchorPos = getPosFn(entry.anchor or entry.isl)
if anchorPos then
local d = (part.Position - anchorPos).Magnitude
if d <= 320 and d < best then best = d end
end
end
end
if getgenv()._SmWasPresentInServer and getgenv()._LastSmBossPos then
local d = (part.Position - getgenv()._LastSmBossPos).Magnitude
if d <= 240 and d < best then best = d end
end
return best
end
local function classifySeaBossChestContext(obj, part, isTaggedReward)
if not obj then return false, nil end
local nLow = (obj.Name or ""):lower()
local attrName = tostring(obj:GetAttribute("Name") or "")
local attrLow = attrName:lower()
if sea(2) and (nLow:match("^t%d+$") or attrLow:match("^t%d+$")) and not (nLow:find("hd_", 1, true) or nLow:find("sk_", 1, true) or attrLow:find("hd_", 1, true) or attrLow:find("sk_", 1, true)) then
return false, nil
end
local prefA = attrName:sub(1, 3):upper()
local prefN = (obj.Name or ""):sub(1, 3):upper()
if prefA == "HD_" or prefA == "SK_" or prefN == "HD_" or prefN == "SK_" then
return true, "sm"
elseif prefA == "GS_" or prefN == "GS_" then
return false, nil
end
local function hasNonBossChestToken(sLow)
return sLow:find("skull", 1, true) ~= nil
or sLow:find("mother", 1, true) ~= nil
or sLow:find("bigmom", 1, true) ~= nil
or sLow:find("big mom", 1, true) ~= nil
or sLow:find("ptera", 1, true) ~= nil
or sLow:find("raid", 1, true) ~= nil
or sLow:find("gacha", 1, true) ~= nil
or sLow:find("event", 1, true) ~= nil
or sLow:find("halloween", 1, true) ~= nil
or sLow:find("quest", 1, true) ~= nil
or sLow:find("daily", 1, true) ~= nil
or sLow:find("free", 1, true) ~= nil
or sLow:find("starter", 1, true) ~= nil
or sLow:find("bronze", 1, true) ~= nil
or sLow:find("silver", 1, true) ~= nil
or sLow:find("goldchest", 1, true) ~= nil
or sLow:find("diamondchest", 1, true) ~= nil
or sLow:find("woodchest", 1, true) ~= nil
end
if hasNonBossChestToken(nLow) or hasNonBossChestToken(attrLow) then
return false, nil
end
if obj:FindFirstAncestor("GhostMonster") then
return false, nil
end
local bossIslGroup, inOtherIsland, inSeaMonster = classifyChestHierarchy(obj)
if inOtherIsland then
return false, nil
end
if nLow:find("ghostshipchest", 1, true) or nLow:find("ghostchest", 1, true)
or (nLow:find("ghost", 1, true) and nLow:find("chest", 1, true)) or nLow:find("shipchest", 1, true)
or hasStrictGhostNameOrParent(obj) then
return false, nil
end
if isTaggedReward then
return true, "sm"
end
if obj.Parent == ws and nLow:match("^chest%d+$") ~= nil then
if not hasInteractiveOrCoins(obj) then
return false, nil
end
local dSm = getMinDistToSmBossIsland(part)
if dSm <= 120 then
return true, "sm"
end
return false, nil
end
if bossIslGroup then
return true, "sm"
end
if inSeaMonster then
return true, "sm"
end
local dSm = getMinDistToSmBossIsland(part)
if dSm < math.huge then
return true, "sm"
end
return false, nil
end
local function isRejectedSpawnerOrPropName(nameLow)
return nameLow:find("spawner", 1, true) ~= nil
or nameLow:find("chestspawn", 1, true) ~= nil
or nameLow:find("spawnpoint", 1, true) ~= nil
or nameLow:find("spawnloc", 1, true) ~= nil
or nameLow:find("stand", 1, true) ~= nil
or nameLow:find("point", 1, true) ~= nil
or nameLow:find("pad", 1, true) ~= nil
or nameLow:find("holder", 1, true) ~= nil
or nameLow:find("zone", 1, true) ~= nil
or nameLow:find("gacha", 1, true) ~= nil
or nameLow:find("shop", 1, true) ~= nil
or nameLow:find("display", 1, true) ~= nil
or nameLow:find("template", 1, true) ~= nil
or nameLow:find("board", 1, true) ~= nil
or nameLow:find("sign", 1, true) ~= nil
or nameLow:find("gui", 1, true) ~= nil
or nameLow:find("label", 1, true) ~= nil
or nameLow:find("statue", 1, true) ~= nil
or nameLow:find("decor", 1, true) ~= nil
or nameLow:find("prop", 1, true) ~= nil
or nameLow:find("effect", 1, true) ~= nil
or nameLow:find("vfx", 1, true) ~= nil
or nameLow:find("fx", 1, true) ~= nil
or nameLow:find("particle", 1, true) ~= nil
or nameLow:find("beam", 1, true) ~= nil
or nameLow:find("ring", 1, true) ~= nil
or nameLow:find("marker", 1, true) ~= nil
or nameLow:find("hitbox", 1, true) ~= nil
or nameLow:find("dummy", 1, true) ~= nil
or nameLow:find("fake", 1, true) ~= nil
or nameLow:find("visual", 1, true) ~= nil
or nameLow:find("glow", 1, true) ~= nil
or nameLow:find("aura", 1, true) ~= nil
or nameLow:find("dealer", 1, true) ~= nil
or nameLow:find("mimic", 1, true) ~= nil
or nameLow:find("skull", 1, true) ~= nil
or nameLow:find("mother", 1, true) ~= nil
or nameLow:find("bigmom", 1, true) ~= nil
or nameLow:find("big mom", 1, true) ~= nil
or nameLow:find("ptera", 1, true) ~= nil
or nameLow:find("raid", 1, true) ~= nil
or nameLow:find("event", 1, true) ~= nil
or nameLow:find("halloween", 1, true) ~= nil
or nameLow:find("quest", 1, true) ~= nil
or nameLow:find("daily", 1, true) ~= nil
or nameLow:find("free", 1, true) ~= nil
or nameLow:find("starter", 1, true) ~= nil
or nameLow:find("bronze", 1, true) ~= nil
or nameLow:find("silver", 1, true) ~= nil
or nameLow:find("goldchest", 1, true) ~= nil
or nameLow:find("diamondchest", 1, true) ~= nil
or nameLow:find("woodchest", 1, true) ~= nil
end
local function addChestIfValid(rawDesc, requireSeaBossContext)
if not rawDesc or not rawDesc:IsDescendantOf(ws) then return end
local desc = rawDesc
if desc:IsA("BasePart") then
local curP = desc.Parent
while curP and curP ~= ws do
if curP:IsA("Model") then
local pTag = false
pcall(function() pTag = cs:HasTag(curP, "ChestReward") end)
local pLow = (curP.Name or ""):lower()
if pTag or (pLow:find("chest", 1, true) ~= nil and not isRejectedSpawnerOrPropName(pLow)) then
desc = curP
break
end
elseif curP:IsA("Folder") then
local pLow = (curP.Name or ""):lower()
local isContainerF = (pLow == "chests" or pLow == "chest" or pLow == "seachests" or pLow == "worldchests" or pLow == "chestspawner" or pLow == "drops" or pLow == "loot" or pLow == "rewards")
if not isContainerF then
local pAttrP = tostring(curP:GetAttribute("Name") or ""):sub(1, 3):upper()
local pNameP = (curP.Name or ""):sub(1, 3):upper()
local pHasPref = (pAttrP == "HD_" or pAttrP == "SK_" or pNameP == "HD_" or pNameP == "SK_")
if pLow:match("^chest%d+$") ~= nil or pHasPref then
desc = curP
break
end
end
end
curP = curP.Parent
end
end
local curCheck = desc
while curCheck and curCheck ~= ws do
if seen[curCheck] then
return
end
curCheck = curCheck.Parent
end
local dLow = (desc.Name or ""):lower()
local dAttrRaw = tostring(desc:GetAttribute("Name") or "")
local dAttrLow = dAttrRaw:lower()
local dAttrPref = dAttrRaw:sub(1, 3):upper()
local dNamePref = (desc.Name or ""):sub(1, 3):upper()
if dAttrPref == "GS_" or dNamePref == "GS_" or dLow:find("ghostchest", 1, true) ~= nil then return end
local hasExplicitBossPref = (dAttrPref == "HD_" or dAttrPref == "SK_" or dNamePref == "HD_" or dNamePref == "SK_")
if (not hasExplicitBossPref) and isRejectedSpawnerOrPropName(dLow) then return end
if desc:FindFirstAncestor("Gacha Background")
or (desc.Parent and (desc.Parent.Name or ""):lower():find("gacha", 1, true)) then
return
end
local isTaggedReward = false
pcall(function()
isTaggedReward = cs:HasTag(desc, "ChestReward")
end)
local isChestNameOrAttr = (dLow:find("chest", 1, true) ~= nil)
or (dAttrLow:find("chest", 1, true) ~= nil)
or hasExplicitBossPref
local isCandidate = false
if isTaggedReward and (desc:IsA("Model") or desc:IsA("BasePart") or desc:IsA("Folder")) then
isCandidate = true
elseif desc:IsA("Model") and isChestNameOrAttr then
isCandidate = true
elseif desc:IsA("BasePart") and isChestNameOrAttr then
if hasInteractiveOrCoins(desc) then
isCandidate = true
end
elseif desc:IsA("Folder") and (dLow:match("^chest%d+$") ~= nil or hasExplicitBossPref) then
isCandidate = true
end
if not isCandidate then return end
local p = getChestLootPart(desc)
if not (p and p.Position.Y > -8 and p.Position.Y < 350 and not seen[p]) then return end
local acceptedForLoot, chestGroup = true, "sm"
if requireSeaBossContext then
acceptedForLoot, chestGroup = classifySeaBossChestContext(desc, p, isTaggedReward)
end
if not acceptedForLoot or not chestGroup then return end
seen[desc] = true
seen[p] = true
local alreadyLooted = (isAlreadyLootedFn and isAlreadyLootedFn(desc, true))
or (getgenv()._LootedChests and getgenv()._LootedChests[p] == true)
or false
local idFn = getgenv()._IdentifyChestBossType
local bType = (type(idFn) == "function" and idFn(desc, p, isTaggedReward)) or ((chestGroup == "gs") and "Ghost Ship" or "Sea King")
if bType == "Ghost Ship" then
return
elseif bType == "Hydra" then
sumHdTotal = sumHdTotal + 1
if alreadyLooted then
sumHdLooted = sumHdLooted + 1
else
sumHdUnopened = sumHdUnopened + 1
if acceptedForLoot then
table.insert(chests, desc)
end
end
else
sumSkTotal = sumSkTotal + 1
if alreadyLooted then
sumSkLooted = sumSkLooted + 1
else
sumSkUnopened = sumSkUnopened + 1
if acceptedForLoot then
table.insert(chests, desc)
end
end
end
end
local function matchesChestPreFilter(inst)
if not inst then return false end
local nl = (inst.Name or ""):lower()
if nl:find("chest", 1, true) or nl:find("hd_", 1, true) or nl:find("sk_", 1, true) then
return true
end
local al = tostring(inst:GetAttribute("Name") or ""):lower()
return (al:find("chest", 1, true) ~= nil)
or (al:find("hd_", 1, true) ~= nil)
or (al:find("sk_", 1, true) ~= nil)
end
for _, entry in ipairs(seaBossIslandList) do
local spawner = entry.isl:FindFirstChild("ChestSpawner") or entry.isl:FindFirstChild("ChestSpawner", true)
if spawner then
for _, desc in ipairs(spawner:GetDescendants()) do
if not seen[desc] and matchesChestPreFilter(desc) then
addChestIfValid(desc, true)
end
end
end
for _, ch in ipairs(entry.isl:GetChildren()) do
local chLow = (ch.Name or ""):lower()
if not seen[ch] and matchesChestPreFilter(ch) then
addChestIfValid(ch, true)
end
if (ch:IsA("Folder") or ch:IsA("Model")) and (chLow:find("chest", 1, true) or chLow:find("reward", 1, true) or chLow:find("loot", 1, true) or chLow:find("drop", 1, true) or chLow:find("hydrastand", 1, true) or chLow:find("spawner", 1, true)) then
for _, sub in ipairs(ch:GetChildren()) do
if not seen[sub] and matchesChestPreFilter(sub) then
addChestIfValid(sub, true)
end
if sub:IsA("Folder") or sub:IsA("Model") then
for _, sub2 in ipairs(sub:GetChildren()) do
if not seen[sub2] and matchesChestPreFilter(sub2) then
addChestIfValid(sub2, true)
end
end
end
end
end
end
end
if smFolderRef then
for _, desc in ipairs(smFolderRef:GetDescendants()) do
if not seen[desc] and matchesChestPreFilter(desc) then
addChestIfValid(desc, true)
end
end
end
for _, folderName in ipairs({"Chests", "Chest", "SeaChests", "WorldChests", "Drops", "Loot", "Rewards"}) do
local folder = ws:FindFirstChild(folderName)
if folder then
for _, desc in ipairs(folder:GetDescendants()) do
if not seen[desc] then
addChestIfValid(desc, true)
end
end
end
end
for _, child in ipairs(ws:GetChildren()) do
if not seen[child] then
local cLow = (child.Name or ""):lower()
if matchesChestPreFilter(child) or cLow:find("hydra", 1, true) or cLow:find("seaking", 1, true)
or cLow:find("sea king", 1, true) or cLow:find("seabeast", 1, true) or cLow:find("dragon", 1, true) then
addChestIfValid(child, true)
end
end
end
pcall(function()
for _, tagged in ipairs(cs:GetTagged("ChestReward")) do
if tagged and tagged:IsDescendantOf(ws) and not seen[tagged] then
addChestIfValid(tagged, true)
end
end
end)
end)
local sumSmTotal = sumHdTotal + sumSkTotal
local sumSmLooted = sumHdLooted + sumSkLooted
local sumSmUnopened = sumHdUnopened + sumSkUnopened
getgenv()._SeaBossChestsCache = { t = nowC, list = chests }
getgenv()._SeaBossChestSummaryCache = {
t = nowC,
hdTotal = sumHdTotal,
hdLooted = sumHdLooted,
hdUnopened = sumHdUnopened,
skTotal = sumSkTotal,
skLooted = sumSkLooted,
skUnopened = sumSkUnopened,
smTotal = sumSmTotal,
smLooted = sumSmLooted,
smUnopened = sumSmUnopened,
gsTotal = 0,
gsLooted = 0,
gsUnopened = 0,
total = sumSmTotal,
looted = sumSmLooted,
unopened = sumSmUnopened
}
if type(getgenv()._WaveChestTotalByBoss) ~= "table" then
getgenv()._WaveChestTotalByBoss = { ["Hydra"] = 0, ["Sea King"] = 0 }
end
local wSeed = getgenv()._WaveChestTotalByBoss
if sumHdTotal > 0 then wSeed["Hydra"] = math.max(tonumber(wSeed["Hydra"]) or 0, sumHdTotal) end
if sumSkTotal > 0 then wSeed["Sea King"] = math.max(tonumber(wSeed["Sea King"]) or 0, sumSkTotal) end
return chests
end
getgenv()._GetSeaBossChests = getSeaBossChests
getgenv()._SortSeaBossChests = function(chests, refPos)
if type(chests) ~= "table" or #chests <= 1 then return chests end
local idBossFn = getgenv()._IdentifyChestBossType
local idTierFn = getgenv()._IdentifyChestTier
local getPosFn = getgenv()._GetObjWorldPos
local scored = {}
for i = 1, #chests do
local c = chests[i]
local bt = (type(idBossFn) == "function" and idBossFn(c, nil, nil)) or "Sea King"
local bPrio = (bt == "Hydra" and 1) or (bt == "Sea King" and 2) or 3
local tierNum = (type(idTierFn) == "function" and select(1, idTierFn(c))) or 0
if type(tierNum) ~= "number" or tierNum ~= tierNum then tierNum = 0 end
local p = (refPos and type(getPosFn) == "function") and getPosFn(c) or nil
local dist = (p and refPos) and (p - refPos).Magnitude or math.huge
if type(dist) ~= "number" or dist ~= dist then dist = math.huge end
scored[i] = { chest = c, bPrio = bPrio, tier = tierNum, dist = dist, idx = i }
end
table.sort(scored, function(a, b)
if a.bPrio ~= b.bPrio then return a.bPrio < b.bPrio end
if a.tier ~= b.tier then return a.tier > b.tier end
if a.dist ~= b.dist then return a.dist < b.dist end
return a.idx < b.idx
end)
for i = 1, #scored do
chests[i] = scored[i].chest
end
return chests
end
getgenv()._GetBossChestDisplayCounts = function(bType, sum)
local liveLooted, liveTotal, liveUnopened = 0, 0, 0
if type(sum) == "table" then
if bType == "Hydra" then
liveLooted = tonumber(sum.hdLooted) or 0
liveTotal = tonumber(sum.hdTotal) or 0
liveUnopened = tonumber(sum.hdUnopened) or 0
elseif bType == "Sea King" then
liveLooted = tonumber(sum.skLooted) or 0
liveTotal = tonumber(sum.skTotal) or 0
liveUnopened = tonumber(sum.skUnopened) or 0
elseif bType == "Ghost Ship" then
liveLooted = tonumber(sum.gsLooted) or 0
liveTotal = tonumber(sum.gsTotal) or 0
liveUnopened = tonumber(sum.gsUnopened) or 0
else
liveLooted = tonumber(sum.looted) or 0
liveTotal = tonumber(sum.total) or 0
liveUnopened = tonumber(sum.unopened) or 0
end
end
local confTbl = getgenv()._ConfirmedLootCountByBoss
local waveTbl = getgenv()._WaveChestTotalByBoss
local confVal = 0
local waveVal = 0
if bType == "Hydra" or bType == "Sea King" or bType == "Ghost Ship" then
confVal = (type(confTbl) == "table" and tonumber(confTbl[bType])) or 0
waveVal = (type(waveTbl) == "table" and tonumber(waveTbl[bType])) or 0
else
confVal = tonumber(getgenv()._ConfirmedLootCount) or 0
waveVal = tonumber(getgenv()._CurrentWaveChestTotal) or 0
end
local dispLooted = math.max(liveLooted, confVal)
local dispTotal = math.max(liveTotal, waveVal, dispLooted + liveUnopened)
return dispLooted, dispTotal
end
getgenv()._GetSeaBossChestSummary = function(forceRefresh)
local nowS = tick()
local cachedSum = getgenv()._SeaBossChestSummaryCache
if not forceRefresh and type(cachedSum) == "table" and (nowS - (cachedSum.t or 0)) < 0.35 then
return cachedSum
end
getSeaBossChests(forceRefresh == true)
return getgenv()._SeaBossChestSummaryCache or {
t = nowS,
hdTotal = 0, hdLooted = 0, hdUnopened = 0,
skTotal = 0, skLooted = 0, skUnopened = 0,
smTotal = 0, smLooted = 0, smUnopened = 0,
gsTotal = 0, gsLooted = 0, gsUnopened = 0,
total = 0, looted = 0, unopened = 0
}
end
getgenv()._IsServerReadyForChestLoot = function(player)
if not player then return false, "no_player" end
local char = player.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (char and hrp and hum and hum.Health > 0) then
return false, "no_character"
end
local function isTruthyVal(v)
if v == true then return true end
local n = tonumber(v)
return n ~= nil and n >= 1
end
local dataLoaded = player:FindFirstChild("DataLoaded")
if not dataLoaded or (dataLoaded:IsA("ValueBase") and not isTruthyVal(dataLoaded.Value)) then
return false, "data_not_loaded"
end
local ps = player:FindFirstChild("PlayerStats")
if not ps then
return false, "no_stats"
end
local spawned = ps:FindFirstChild("spawned")
if spawned and spawned:IsA("ValueBase") and not isTruthyVal(spawned.Value) then
return false, "not_spawned"
end
local spawnAttr = char:GetAttribute("SpawnSuccess")
if spawnAttr ~= nil and spawnAttr ~= true then
return false, "spawn_attr_false"
end
local pg = player:FindFirstChildOfClass("PlayerGui")
if not (pg and pg:FindFirstChild("MainGui")) then
return false, "no_maingui"
end
local loadingGui = pg:FindFirstChild("LoadingGUI")
if loadingGui and loadingGui:IsA("ScreenGui") and loadingGui.Enabled == true then
return false, "loading_gui_active"
end
if not getgenv()._EnterGameDoneTick then
getgenv()._EnterGameDoneTick = tick()
end
local now = tick()
if (now - (getgenv()._LastRespawnTick or 0)) < 1.5 then
return false, "respawn_settling"
end
if getgenv()._BossWasPresentInServer ~= true then
if (now - (getgenv()._ServerEntryTick or 0)) < 4.0 then
return false, "entry_dwell"
end
if (now - (getgenv()._EnterGameDoneTick or getgenv()._ServerEntryTick or 0)) < 1.8 then
return false, "enter_game_settling"
end
end
return true, "ready"
end
local function hasActiveSeaBossIsland()
local active = false
if type(getgenv()._GetActiveSeaBossIslandInfo) == "function" then
local bType, islObj = getgenv()._GetActiveSeaBossIslandInfo(false)
active = (bType ~= nil and islObj ~= nil)
end
if active then
if getgenv()._BossIslandFirstSeenTick == nil then
getgenv()._BossIslandFirstSeenTick = tick()
end
else
getgenv()._BossIslandFirstSeenTick = nil
end
return active
end
getgenv()._HasActiveSeaBossIsland = hasActiveSeaBossIsland
local function lootSingleChest(chest, player)
if not chest or not player or not player.Character then return false, false, nil end
if type(getgenv()._IsServerReadyForChestLoot) == "function" then
local ready = getgenv()._IsServerReadyForChestLoot(player)
if not ready then
return false, false, nil
end
end
local hrp = player.Character:FindFirstChild("HumanoidRootPart")
local targetPart = getChestLootPart(chest)
if not hrp or not targetPart then
getgenv()._CurrentLootingChestBossType = nil
if not getgenv()._InBossCombat and type(ngungstop) == "function" then ngungstop() end
return false, false, nil
end
if targetPart.Position.Y <= -8 then
if type(getgenv()._MarkChestLootedPersist) == "function" then
getgenv()._MarkChestLootedPersist(chest, targetPart)
elseif type(getgenv()._LootedChests) == "table" then
getgenv()._LootedChests[chest] = true
getgenv()._LootedChests[targetPart] = true
end
if type(getgenv()._InvalidateSeaBossChestsCache) == "function" then
getgenv()._InvalidateSeaBossChestsCache()
end
getgenv()._CurrentLootingChestBossType = nil
if not getgenv()._InBossCombat and type(ngungstop) == "function" then ngungstop() end
return false, true, nil
end
local callStartTick = tick()
getgenv()._IsLootingChestsTick = callStartTick
local isChestRewardTagged = false
pcall(function()
isChestRewardTagged = game:GetService("CollectionService"):HasTag(chest, "ChestReward")
end)
local ra = chest:FindFirstChild("RootPart") or chest:FindFirstChild("ChestTop")
local hasInteractiveOnTarget = targetPart:FindFirstChildOfClass("TouchTransmitter") ~= nil
or targetPart:FindFirstChildOfClass("ProximityPrompt") ~= nil
or targetPart:FindFirstChildOfClass("ClickDetector") ~= nil
local rootAnchor = (hasInteractiveOnTarget and targetPart) or ((ra and ra:IsA("BasePart")) and ra) or targetPart
local chestBossType = (type(getgenv()._IdentifyChestBossType) == "function" and getgenv()._IdentifyChestBossType(chest, rootAnchor, isChestRewardTagged)) or "Sea King"
local preTierNum, preTierTag, preTierName = 0, "", tostring(chest.Name or "")
if type(getgenv()._IdentifyChestTier) == "function" then
preTierNum, preTierTag, preTierName = getgenv()._IdentifyChestTier(chest)
end
getgenv()._CurrentLootingChestBossType = chestBossType
local newWeak = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
getgenv()._ChestInteractions = getgenv()._ChestInteractions or newWeak()
getgenv()._LootedChests = getgenv()._LootedChests or newWeak()
getgenv()._ChestLootFirstSeenTick = getgenv()._ChestLootFirstSeenTick or newWeak()
getgenv()._ChestInitialStats = getgenv()._ChestInitialStats or newWeak()
getgenv()._ChestActiveLootElapsed = getgenv()._ChestActiveLootElapsed or newWeak()
getgenv()._ChestTimeoutCount = getgenv()._ChestTimeoutCount or newWeak()
getgenv()._ChestTimedOutUntil = getgenv()._ChestTimedOutUntil or newWeak()
getgenv()._ChestPromptOrigHold = getgenv()._ChestPromptOrigHold or newWeak()
if not getgenv()._ChestLootFirstSeenTick[chest] then
getgenv()._ChestLootFirstSeenTick[chest] = callStartTick
end
local function parseMatStats(rawStr)
if not rawStr or rawStr == "" then return 0, 0 end
local mc = getgenv()._LootMatParseCache
if mc and mc.raw == rawStr then
return mc.sum, mc.keys
end
local sum, keys = 0, 0
local ok, tbl = pcall(function() return HttpService:JSONDecode(rawStr) end)
if ok and type(tbl) == "table" then
for _, v in pairs(tbl) do
keys = keys + 1
local n = tonumber(v)
if n then sum = sum + n end
end
end
getgenv()._LootMatParseCache = { raw = rawStr, sum = sum, keys = keys }
return sum, keys
end
local function getLootStatSnapshot()
local ps = player:FindFirstChild("PlayerStats")
local b = tonumber(ps and ps:FindFirstChild("beli") and ps.beli.Value) or 0
local g = tonumber(ps and ps:FindFirstChild("Gem") and ps.Gem.Value) or 0
local matObjS = ps and (ps:FindFirstChild("Material") or ps:FindFirstChild("Materials"))
local m = (matObjS and matObjS:IsA("ValueBase") and tostring(matObjS.Value or "")) or ""
local fs = (ps and ps:FindFirstChild("FruitStore") and tostring(ps.FruitStore.Value or "")) or ""
local bty = tonumber(ps and ps:FindFirstChild("Bounty") and ps.Bounty.Value) or 0
local expObj = ps and (ps:FindFirstChild("Exp") or ps:FindFirstChild("EXP"))
local expV = tonumber(expObj and expObj.Value) or 0
local lvlObj = ps and (ps:FindFirstChild("lvl") or ps:FindFirstChild("Level"))
local lvlV = tonumber(lvlObj and lvlObj.Value) or 0
local mSum, mKeys = parseMatStats(m)
if matObjS and (matObjS:IsA("Folder") or matObjS:IsA("Configuration")) then
for _, mc in ipairs(matObjS:GetChildren()) do
mKeys = mKeys + 1
if mc:IsA("ValueBase") and tonumber(mc.Value) then
mSum = mSum + tonumber(mc.Value)
end
end
end
local tc = 0
if player.Character then
for _, ch in ipairs(player.Character:GetChildren()) do
if ch:IsA("Tool") then tc = tc + 1 end
end
end
local bp = player:FindFirstChild("Backpack")
if bp then
for _, ch in ipairs(bp:GetChildren()) do
if ch:IsA("Tool") then tc = tc + 1 end
end
end
local invCount = lvlV
local accObj = ps and (ps:FindFirstChild("Accessories") or ps:FindFirstChild("Accessory"))
if accObj and accObj:IsA("ValueBase") then
invCount = invCount + #tostring(accObj.Value or "")
end
local swObj = ps and (ps:FindFirstChild("Swords") or ps:FindFirstChild("Sword"))
if swObj and swObj:IsA("ValueBase") then
invCount = invCount + #tostring(swObj.Value or "")
end
local invFolder = player:FindFirstChild("Inventory")
if invFolder then
invCount = invCount + #invFolder:GetChildren()
end
return b, g, m, tc, invCount, mSum, mKeys, fs, bty, expV
end
local function getCoinsTransparency(obj)
if type(getgenv()._GetChestCoinsTransparency) == "function" then
return getgenv()._GetChestCoinsTransparency(obj)
end
if not obj then return nil, false end
local coins = obj:FindFirstChild("Coins") or obj:FindFirstChild("Coins", true)
if coins and coins:IsA("BasePart") then
return math.max(coins.Transparency, coins.LocalTransparencyModifier or 0), true
end
return nil, false
end
local function hasOpenedAttrOrBool(obj)
if not obj then return false end
for _, aName in ipairs({"Opened", "Looted", "Taken", "Claimed", "Collected", "Open", "IsOpened"}) do
if obj:GetAttribute(aName) == true then return true end
end
for _, vName in ipairs({"Opened", "Looted", "Taken", "Claimed", "Collected", "IsOpened"}) do
local bv = obj:FindFirstChild(vName) or obj:FindFirstChild(vName, true)
if bv and bv:IsA("BoolValue") and bv.Value == true then return true end
end
return false
end
local preSettleCoinsTr, preHadCoins = getCoinsTransparency(chest)
local preAttrOpened = hasOpenedAttrOrBool(chest)
local preAnimPlay, preAnimDone = false, false
if type(getgenv()._GetChestOpenAnimState) == "function" then
preAnimPlay, preAnimDone = getgenv()._GetChestOpenAnimState(chest)
end
local preVisualOpened = (type(getgenv()._IsChestVisuallyOpened) == "function" and getgenv()._IsChestVisuallyOpened(chest)) or false
local anchorPos = rootAnchor.Position
local interactivePos = (targetPart and targetPart:IsA("BasePart")) and targetPart.Position or anchorPos
local nextAttempt = (getgenv()._ChestInteractions[chest] or 0) + 1
local standPos
if nextAttempt == 1 then
standPos = Vector3.new(anchorPos.X, anchorPos.Y + 1.2, anchorPos.Z)
elseif nextAttempt == 2 then
standPos = Vector3.new(interactivePos.X, interactivePos.Y + 0.4, interactivePos.Z)
else
local stepSign = (nextAttempt % 2 == 0) and 1.2 or -1.2
standPos = Vector3.new(anchorPos.X + stepSign, anchorPos.Y + 2.2, anchorPos.Z + (stepSign * 0.6))
end
local preDist = (hrp.Position - standPos).Magnitude
if nextAttempt == 1 and preDist > 40 then
pcall(function()
player:RequestStreamAroundAsync(anchorPos, 0.35)
end)
if preSettleCoinsTr == nil then
preSettleCoinsTr, preHadCoins = getCoinsTransparency(chest)
end
if not preAnimPlay and type(getgenv()._GetChestOpenAnimState) == "function" then
preAnimPlay, preAnimDone = getgenv()._GetChestOpenAnimState(chest)
end
if not preVisualOpened and type(getgenv()._IsChestVisuallyOpened) == "function" then
preVisualOpened = getgenv()._IsChestVisuallyOpened(chest)
end
end
pcall(function()
if hrp.Anchored then hrp.Anchored = false end
local humL = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
if humL then
if humL.Sit then humL.Sit = false end
if humL.PlatformStand then humL.PlatformStand = false end
local stL = humL:GetState()
if stL == Enum.HumanoidStateType.Ragdoll or stL == Enum.HumanoidStateType.FallingDown or stL == Enum.HumanoidStateType.Physics then
humL:ChangeState(Enum.HumanoidStateType.Running)
end
end
end)
if type(getOrCreatePlatform) == "function" then
local lootPlat = getOrCreatePlatform()
lootPlat.Size = Vector3.new(28, 2, 28)
lootPlat.CFrame = CFrame.new(anchorPos.X, anchorPos.Y - 3.0, anchorPos.Z)
lootPlat.CanCollide = true
end
if type(stop) == "function" then
stop()
end
local preSnap = nil
if not getgenv()._ChestInitialStats[chest] then
local pb, pg, pm, ptc, pinv, pmSum, pmKeys, pfs, pbty, pexp = getLootStatSnapshot()
preSnap = { beli = pb, gem = pg, mat = pm, tools = ptc, inv = pinv, matSum = pmSum, matKeys = pmKeys, fruitStore = pfs, bounty = pbty, exp = pexp, startTick = tick() }
end
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
if (hrp.Position - standPos).Magnitude > 2.0 then
hrp.CFrame = CFrame.new(standPos) * (hrp.CFrame - hrp.CFrame.Position)
end
if preDist > 25 then
for _ = 1, 2 do
task.wait(0.08)
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
getgenv()._CurrentLootingChestBossType = nil
return false, false, chestBossType
end
if not (hrp and hrp.Parent and chest and chest:IsDescendantOf(workspace)) then break end
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
if (hrp.Position - standPos).Magnitude > 2.0 then
hrp.CFrame = CFrame.new(standPos) * (hrp.CFrame - hrp.CFrame.Position)
end
end
else
for _ = 1, 1 do
task.wait(0.08)
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
getgenv()._CurrentLootingChestBossType = nil
return false, false, chestBossType
end
if not (hrp and hrp.Parent and chest and chest:IsDescendantOf(workspace)) then break end
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
if (hrp.Position - standPos).Magnitude > 2.0 then
hrp.CFrame = CFrame.new(standPos) * (hrp.CFrame - hrp.CFrame.Position)
end
end
end
if (getgenv()._ChestInteractions[chest] or 0) == 0 and preSettleCoinsTr == nil and chest:IsDescendantOf(workspace) then
local settleCoinsTr = getCoinsTransparency(chest)
if settleCoinsTr ~= nil and settleCoinsTr >= 0.85 then
task.wait(0.25)
local sb, sg, _, stc, sinv, smSum, smKeys, sfs, sbty, sexp = getLootStatSnapshot()
local statChangedSettle = preSnap ~= nil and (
sb > preSnap.beli or sg > preSnap.gem or stc > preSnap.tools or sinv > (preSnap.inv or 0)
or smSum > (preSnap.matSum or 0) or smKeys > (preSnap.matKeys or 0)
or (sfs ~= "" and sfs ~= preSnap.fruitStore) or sbty > (preSnap.bounty or 0) or sexp > (preSnap.exp or 0)
or ((getgenv()._LastAutoStoredFruitTick or 0) > (preSnap.startTick or 0))
)
if not statChangedSettle then
preVisualOpened = true
end
end
end
if (type(getBossRoot) == "function" and getBossRoot() ~= nil) or not (hrp and hrp.Parent) then
getgenv()._CurrentLootingChestBossType = nil
return false, false, chestBossType
end
if not getgenv()._ChestInitialStats[chest] then
local b0, g0, m0, tc0, inv0, mSum0, mKeys0, fs0, bty0, exp0 = getLootStatSnapshot()
local postSettleGone = not chest:IsDescendantOf(workspace)
local curCoins = (not postSettleGone) and getCoinsTransparency(chest) or nil
local curAnimP0, curAnimD0 = false, false
if (not postSettleGone) and type(getgenv()._GetChestOpenAnimState) == "function" then
curAnimP0, curAnimD0 = getgenv()._GetChestOpenAnimState(chest)
end
local animStartedOpening = (not preAnimPlay) and (curAnimP0 or curAnimD0)
local coinsStartedOpening = (preSettleCoinsTr ~= nil and curCoins ~= nil and curCoins > preSettleCoinsTr + 0.05)
local noPromptRewardArrived = false
local cleanFromPrevChest = (((preSnap and preSnap.startTick) or tick()) - (getgenv()._LastChestRewardTick or 0)) >= 0.15
if preSnap and cleanFromPrevChest and not postSettleGone and not chest:FindFirstChildWhichIsA("ProximityPrompt", true) then
noPromptRewardArrived = (b0 > preSnap.beli) or (g0 > preSnap.gem) or (tc0 > preSnap.tools) or (inv0 > preSnap.inv)
or (mSum0 > preSnap.matSum) or (mKeys0 > preSnap.matKeys)
or (fs0 ~= "" and fs0 ~= preSnap.fruitStore) or (bty0 > (preSnap.bounty or 0)) or (exp0 > (preSnap.exp or 0))
or ((getgenv()._LastAutoStoredFruitTick or 0) > (preSnap.startTick or 0))
end
if preSnap and (postSettleGone or animStartedOpening or coinsStartedOpening or noPromptRewardArrived) then
getgenv()._ChestInitialStats[chest] = {
beli = preSnap.beli, gem = preSnap.gem, mat = preSnap.mat, tools = preSnap.tools,
inv = preSnap.inv, matSum = preSnap.matSum, matKeys = preSnap.matKeys,
fruitStore = preSnap.fruitStore, bounty = preSnap.bounty, exp = preSnap.exp, startTick = preSnap.startTick,
initCoinsTr = preSettleCoinsTr, preAttrOpened = preAttrOpened, preAnimPlay = preAnimPlay
}
else
getgenv()._ChestInitialStats[chest] = {
beli = b0, gem = g0, mat = m0, tools = tc0,
inv = inv0, matSum = mSum0, matKeys = mKeys0,
fruitStore = fs0, bounty = bty0, exp = exp0, startTick = tick(),
initCoinsTr = (preSettleCoinsTr ~= nil) and preSettleCoinsTr or ((curCoins ~= nil and curCoins < 0.5) and curCoins or nil),
preAttrOpened = preAttrOpened, preAnimPlay = preAnimPlay
}
end
end
local initStats = getgenv()._ChestInitialStats[chest]
local attempt = (getgenv()._ChestInteractions[chest] or 0) + 1
getgenv()._ChestInteractions[chest] = attempt
local prompts = {}
local touchTargets = {}
local hasInteractive = false
local anyPromptInitiallyEnabled = false
local function fireTouchAll()
if not (firetouchinterest and hrp and hrp.Parent and chest and chest:IsDescendantOf(workspace)) then return end
local charT = player.Character
local torsoT = charT and (charT:FindFirstChild("LowerTorso") or charT:FindFirstChild("Torso"))
for _, part in ipairs(touchTargets) do
if not (hrp and hrp.Parent and chest:IsDescendantOf(workspace)) then break end
pcall(function()
firetouchinterest(hrp, part, 0)
if torsoT and torsoT:IsA("BasePart") then firetouchinterest(torsoT, part, 0) end
task.wait(0.04)
firetouchinterest(hrp, part, 1)
if torsoT and torsoT:IsA("BasePart") then firetouchinterest(torsoT, part, 1) end
end)
end
end
if chest and chest:IsDescendantOf(workspace) then
local promptRoots = { chest }
if chest:IsA("BasePart") and chest.Parent and chest.Parent:IsA("Model") then
local pLow = (chest.Parent.Name or ""):lower()
local isContainerModel = pLow:find("island", 1, true) ~= nil
or pLow:find("spawner", 1, true) ~= nil
or pLow:find("chestspawn", 1, true) ~= nil
or pLow:find("stand", 1, true) ~= nil
or pLow == "chests" or pLow == "drops" or pLow == "loot" or pLow == "rewards"
or pLow == "seamonster" or pLow == "ghostmonster"
if not isContainerModel then
promptRoots = { chest.Parent }
end
end
local clickDetectors = {}
local seenTouch = {}
local function addTouchPart(part)
if part and part:IsA("BasePart") and not seenTouch[part] then
seenTouch[part] = true
table.insert(touchTargets, part)
end
end
for _, rObj in ipairs(promptRoots) do
if rObj:IsA("BasePart") and rObj:FindFirstChildOfClass("TouchTransmitter") then
addTouchPart(rObj)
end
for _, d in ipairs(rObj:GetDescendants()) do
if d:IsA("ClickDetector") then
table.insert(clickDetectors, d)
elseif d:IsA("ProximityPrompt") then
table.insert(prompts, d)
if d.Enabled then
anyPromptInitiallyEnabled = true
end
elseif d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") then
addTouchPart(d.Parent)
end
end
end
for _, cd in ipairs(clickDetectors) do
if not chest:IsDescendantOf(workspace) then break end
pcall(function()
if fireclickdetector then fireclickdetector(cd) end
end)
end
for _, prompt in ipairs(prompts) do
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
getgenv()._CurrentLootingChestBossType = nil
return false, false, chestBossType
end
if not chest:IsDescendantOf(workspace) then break end
if prompt.Parent and prompt.Enabled then
pcall(function()
local origHoldMap = getgenv()._ChestPromptOrigHold
if origHoldMap[prompt] == nil then
origHoldMap[prompt] = tonumber(prompt.HoldDuration) or 0
end
local origHold = origHoldMap[prompt]
prompt.RequiresLineOfSight = false
prompt.MaxActivationDistance = math.max(prompt.MaxActivationDistance or 10, 65)
if hrp and hrp.Parent and not (type(getBossRoot) == "function" and getBossRoot() ~= nil) then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
if (hrp.Position - standPos).Magnitude > 2.0 then
hrp.CFrame = CFrame.new(standPos) * (hrp.CFrame - hrp.CFrame.Position)
end
end
if fireproximityprompt then
pcall(fireproximityprompt, prompt)
task.wait(0.16)
end
if prompt.Parent and prompt.Enabled and prompt.InputHoldBegin and prompt.InputHoldEnd then
prompt.HoldDuration = origHold
prompt:InputHoldBegin()
task.wait(math.max(0.08, math.min(origHold, 0.8) + 0.05))
prompt:InputHoldEnd()
if prompt.Parent then
prompt.HoldDuration = origHold
end
end
end)
end
end
hasInteractive = (#clickDetectors > 0) or (#prompts > 0) or (#touchTargets > 0)
if #touchTargets == 0 and rootAnchor and rootAnchor:IsA("BasePart") then
addTouchPart(rootAnchor)
end
fireTouchAll()
end
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
getgenv()._CurrentLootingChestBossType = nil
return false, false, chestBossType
end
if hrp and hrp.Parent and chest:IsDescendantOf(workspace) and rootAnchor and rootAnchor.Parent then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
if (hrp.Position - standPos).Magnitude > 2.0 then
hrp.CFrame = CFrame.new(standPos) * (hrp.CFrame - hrp.CFrame.Position)
end
task.wait(0.22)
end
local isChestDestroyed = false
local coinsOpened = false
local attrOpenedFlipped = false
local animOpenedFlipped = false
local rewardGranted = false
local allPromptsDisabled = true
local function evaluateConfirmNow()
isChestDestroyed = not chest:IsDescendantOf(workspace)
local postBeli, postGem, postMat, postTools, postInv, postMatSum, postMatKeys, postFs, postBty, postExp = getLootStatSnapshot()
local serverReadyForStats = (type(getgenv()._IsServerReadyForChestLoot) == "function" and getgenv()._IsServerReadyForChestLoot(player))
if (not serverReadyForStats) and initStats.beli == 0 and initStats.gem == 0 and initStats.mat == ""
and (postBeli > 0 or postGem > 0 or postMat ~= "") then
initStats.beli = postBeli
initStats.gem = postGem
initStats.mat = postMat
initStats.matSum = postMatSum
initStats.matKeys = postMatKeys
initStats.fruitStore = postFs
initStats.bounty = postBty
initStats.exp = postExp
elseif (not serverReadyForStats) and initStats.mat == "" and postMat ~= "" then
initStats.mat = postMat
initStats.matSum = postMatSum
initStats.matKeys = postMatKeys
end
local postCoinsTr, postHasCoins = nil, false
if not isChestDestroyed then
postCoinsTr, postHasCoins = getCoinsTransparency(chest)
end
coinsOpened = (initStats.initCoinsTr ~= nil and postCoinsTr ~= nil and (
(initStats.initCoinsTr < 0.2 and postCoinsTr >= 0.35)
or (postCoinsTr > initStats.initCoinsTr + 0.15)
or (initStats.initCoinsTr < 0.5 and postCoinsTr >= 0.85)
)) or (preHadCoins and (not isChestDestroyed) and (not postHasCoins))
local attrOpenedNow = (not isChestDestroyed) and hasOpenedAttrOrBool(chest)
attrOpenedFlipped = (not initStats.preAttrOpened) and attrOpenedNow
local curAnimP, curAnimD = false, false
if (not isChestDestroyed) and type(getgenv()._GetChestOpenAnimState) == "function" then
curAnimP, curAnimD = getgenv()._GetChestOpenAnimState(chest)
end
animOpenedFlipped = (not initStats.preAnimPlay) and (curAnimP or curAnimD)
local matIncreased = (postMatSum > (initStats.matSum or 0)) or (postMatKeys > (initStats.matKeys or 0))
rewardGranted = (postBeli > initStats.beli)
or (postGem > initStats.gem)
or (postTools > initStats.tools)
or (postInv > (initStats.inv or 0))
or matIncreased
or (postFs ~= "" and postFs ~= (initStats.fruitStore or ""))
or (postBty > (initStats.bounty or 0))
or (postExp > (initStats.exp or 0))
or ((getgenv()._LastAutoStoredFruitTick or 0) > (initStats.startTick or 0))
allPromptsDisabled = true
for _, _p in ipairs(prompts) do
if _p.Parent and _p.Enabled then
allPromptsDisabled = false
break
end
end
local coinsStillOpaque = (initStats.initCoinsTr ~= nil and initStats.initCoinsTr < 0.5)
and (postHasCoins and postCoinsTr ~= nil and postCoinsTr < 0.35)
local rewardOnlySafe = rewardGranted
and (not anyPromptInitiallyEnabled or allPromptsDisabled)
and (not coinsStillOpaque)
and ((tick() - (getgenv()._LastChestConfirmedTick or 0)) >= 1.0)
return isChestDestroyed or coinsOpened or animOpenedFlipped or attrOpenedFlipped
or (anyPromptInitiallyEnabled and allPromptsDisabled)
or rewardOnlySafe
end
local quickConfirmed = evaluateConfirmNow()
if (not quickConfirmed) and (attempt == 1 or attempt == 2) and (not anyPromptInitiallyEnabled) and chest:IsDescendantOf(workspace) then
local maxPolls = (preVisualOpened and attempt == 1) and 8 or 6
for pollIdx = 1, maxPolls do
task.wait(0.12)
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
getgenv()._CurrentLootingChestBossType = nil
return false, false, chestBossType
end
if not (hrp and hrp.Parent) then
getgenv()._CurrentLootingChestBossType = nil
if not getgenv()._InBossCombat and type(ngungstop) == "function" then ngungstop() end
return false, false, chestBossType
end
if chest:IsDescendantOf(workspace) then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
if (hrp.Position - standPos).Magnitude > 2.0 then
hrp.CFrame = CFrame.new(standPos) * (hrp.CFrame - hrp.CFrame.Position)
end
if pollIdx == 2 or pollIdx == 4 or pollIdx == 6 then
fireTouchAll()
end
end
if evaluateConfirmNow() then
break
end
end
end
local activePrev = tonumber(getgenv()._ChestActiveLootElapsed[chest]) or 0
local activeElapsed = activePrev + math.max(0, tick() - callStartTick)
getgenv()._ChestActiveLootElapsed[chest] = activeElapsed
local chestNameLow = (chest.Name or ""):lower()
local isBareWsChest = (chest.Parent == workspace and chestNameLow:match("^chest%d+$") ~= nil)
local isOwnedChest = isChestRewardTagged
or (not isBareWsChest and (
(getgenv()._BossWasPresentInServer == true)
or chestNameLow:find("hydra", 1, true) ~= nil
or chestNameLow:find("dragon", 1, true) ~= nil
or chestNameLow:find("seabeast", 1, true) ~= nil
or chestNameLow:find("seaking", 1, true) ~= nil
or chestNameLow:find("sea king", 1, true) ~= nil
or (chest:FindFirstAncestor("Island") ~= nil)
))
or isBareWsChest
local timeBudget, minAttempts
if anyPromptInitiallyEnabled then
timeBudget = 5.0
minAttempts = 2
elseif not hasInteractive then
timeBudget = isOwnedChest and 4.0 or 3.0
minAttempts = 2
else
timeBudget = isOwnedChest and 4.0 or 3.0
minAttempts = 2
end
local postCoinsFinal, postHasCoinsFinal = nil, false
if not isChestDestroyed then
postCoinsFinal, postHasCoinsFinal = getCoinsTransparency(chest)
end
local coinsStillOpaqueFinal = (initStats.initCoinsTr ~= nil and initStats.initCoinsTr < 0.5)
and (postHasCoinsFinal and postCoinsFinal ~= nil and postCoinsFinal < 0.35)
local rewardOnlyConfirmFinal = rewardGranted
and (not anyPromptInitiallyEnabled or allPromptsDisabled)
and (not coinsStillOpaqueFinal)
and ((tick() - (getgenv()._LastChestConfirmedTick or 0)) >= 1.0)
local nonDestroyConfirm = coinsOpened
or animOpenedFlipped
or (anyPromptInitiallyEnabled and allPromptsDisabled)
or attrOpenedFlipped
or rewardOnlyConfirmFinal
local isSilentIslandDespawn = isChestDestroyed and (not nonDestroyConfirm) and (attempt >= 3) and (not hasActiveSeaBossIsland())
local isConfirmed = (isChestDestroyed and not isSilentIslandDespawn) or nonDestroyConfirm
local isPreOpenedNoReward = (not isConfirmed) and preVisualOpened and (attempt >= 2) and (not rewardGranted)
local isTimedOut = (not isConfirmed) and (isPreOpenedNoReward or isSilentIslandDespawn or ((activeElapsed >= timeBudget) and (attempt >= minAttempts)))
if isConfirmed or isTimedOut then
if isConfirmed then
if not rewardGranted then
local waitRewT0 = tick()
while (tick() - waitRewT0) < 2.5 do
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
break
end
getgenv()._IsLootingChests = true
getgenv()._IsLootingChestsTick = tick()
if hrp and hrp.Parent then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
end
task.wait(0.15)
evaluateConfirmNow()
if rewardGranted then
break
end
end
end
if getgenv().AutoStoreFruit == true and type(getgenv()._RunFastStoreFruits) == "function" then
pcall(getgenv()._RunFastStoreFruits, true)
local stLootT0 = tick()
while getgenv()._IsStoringFruit == true and (tick() - stLootT0) < 1.2 do
task.wait(0.05)
end
end
getgenv()._LastChestConfirmedTick = tick()
if type(getgenv()._MarkChestLootedPersist) == "function" then
getgenv()._MarkChestLootedPersist(chest, targetPart, rootAnchor)
else
getgenv()._LootedChests[chest] = true
getgenv()._LootedChests[targetPart] = true
getgenv()._LootedChests[rootAnchor] = true
end
else
local toCnt = (tonumber(getgenv()._ChestTimeoutCount[chest]) or 0) + 1
getgenv()._ChestTimeoutCount[chest] = toCnt
if preVisualOpened or isSilentIslandDespawn or toCnt >= 1 then
if type(getgenv()._MarkChestLootedPersist) == "function" then
getgenv()._MarkChestLootedPersist(chest, targetPart, rootAnchor)
else
getgenv()._LootedChests[chest] = true
getgenv()._LootedChests[targetPart] = true
getgenv()._LootedChests[rootAnchor] = true
end
end
end
if type(getgenv()._InvalidateSeaBossChestsCache) == "function" then
getgenv()._InvalidateSeaBossChestsCache()
end
if isConfirmed then
if rewardGranted then
getgenv()._LastChestRewardTick = tick()
end
local newWeakN = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
getgenv()._NotifiedLootedChests = getgenv()._NotifiedLootedChests or newWeakN()
local curJidNotif = tostring(game.JobId or "")
local pKeyNotif = (type(getgenv()._GetChestPersistKey) == "function" and getgenv()._GetChestPersistKey(chest)) or nil
local jobNotifMap = (curJidNotif ~= "" and type(getgenv()._NotifiedChestKeysByJob) == "table" and getgenv()._NotifiedChestKeysByJob[curJidNotif]) or nil
local alreadyNotified = getgenv()._NotifiedLootedChests[chest]
or (targetPart and getgenv()._NotifiedLootedChests[targetPart])
or (rootAnchor and getgenv()._NotifiedLootedChests[rootAnchor])
or (pKeyNotif and jobNotifMap and jobNotifMap[pKeyNotif] == true)
if not alreadyNotified then
getgenv()._NotifiedLootedChests[chest] = true
if targetPart then getgenv()._NotifiedLootedChests[targetPart] = true end
if rootAnchor then getgenv()._NotifiedLootedChests[rootAnchor] = true end
if pKeyNotif and curJidNotif ~= "" then
getgenv()._NotifiedChestKeysByJob = getgenv()._NotifiedChestKeysByJob or {}
getgenv()._NotifiedChestKeysByJob[curJidNotif] = getgenv()._NotifiedChestKeysByJob[curJidNotif] or {}
getgenv()._NotifiedChestKeysByJob[curJidNotif][pKeyNotif] = true
end
local lootNum = (getgenv()._ConfirmedLootCount or 0) + 1
getgenv()._ConfirmedLootCount = lootNum
if type(getgenv()._ConfirmedLootCountByBoss) ~= "table" then
getgenv()._ConfirmedLootCountByBoss = { ["Hydra"] = 0, ["Sea King"] = 0 }
end
if type(getgenv()._WaveChestTotalByBoss) ~= "table" then
getgenv()._WaveChestTotalByBoss = { ["Hydra"] = 0, ["Sea King"] = 0 }
end
local byBoss = getgenv()._ConfirmedLootCountByBoss
local waveByBoss = getgenv()._WaveChestTotalByBoss
local bossLootNum = (byBoss[chestBossType] or 0) + 1
byBoss[chestBossType] = bossLootNum
if ApiClient and type(ApiClient.RecordLootedBossChest) == "function" then
local chestDedupeKey = (curJidNotif ~= "" and pKeyNotif) and (curJidNotif .. "|" .. tostring(pKeyNotif)) or nil
pcall(ApiClient.RecordLootedBossChest, ApiClient, chestBossType, chestDedupeKey)
end
local liveSumNow = (type(getgenv()._GetSeaBossChestSummary) == "function" and getgenv()._GetSeaBossChestSummary(false)) or nil
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and curJidNotif ~= "" then
local remAfterLoot = (type(liveSumNow) == "table") and ((chestBossType == "Hydra" and (tonumber(liveSumNow.hdUnopened) or 0)) or (tonumber(liveSumNow.skUnopened) or 0)) or 0
local btLoot0 = chestBossType
local jidLoot0 = curJidNotif
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if type(ApiClient._BumpEvent0msStat) == "function" then
ApiClient:_BumpEvent0msStat("chestLooted0ms", "loot_" .. tostring(btLoot0) .. "_rem" .. tostring(remAfterLoot))
end
if remAfterLoot > 0 then
if type(ApiClient.ReportBossDefeated) == "function" then
pcall(ApiClient.ReportBossDefeated, ApiClient, jidLoot0, btLoot0, remAfterLoot, 2, false)
end
if btLoot0 == "Hydra" and type(ApiClient.ReportHydraChestSink) == "function" and type(getIslandInfo) == "function" then
local okIL, iTL, _, iTxtL = pcall(getIslandInfo)
if okIL and iTL == "Hydra" and type(iTxtL) == "string" and iTxtL ~= "Không xác định" and type(parseValidCountdownSeconds) == "function" then
local sSecL = parseValidCountdownSeconds(iTxtL)
if sSecL and sSecL > 0 and sSecL <= 360 then
pcall(ApiClient.ReportHydraChestSink, ApiClient, jidLoot0, remAfterLoot, iTxtL, sSecL, "floating", nil, false, "Hydra")
end
end
end
end
end)
end
local liveBossTot = 0
if type(liveSumNow) == "table" then
if chestBossType == "Hydra" then
liveBossTot = liveSumNow.hdTotal or 0
else
liveBossTot = liveSumNow.skTotal or 0
end
end
local bossWaveTotal = math.max(tonumber(waveByBoss[chestBossType]) or 0, liveBossTot, bossLootNum)
waveByBoss[chestBossType] = bossWaveTotal
local tierNumN, tierTagN, tierNameN = preTierNum, preTierTag, preTierName
if (tierTagN == "" or tierNumN == 0) and type(getgenv()._IdentifyChestTier) == "function" then
local liveTNum, liveTTag, liveTName = getgenv()._IdentifyChestTier(chest)
if (type(liveTTag) == "string" and liveTTag ~= "") or (tonumber(liveTNum) or 0) > (tonumber(tierNumN) or 0) then
tierNumN, tierTagN, tierNameN = liveTNum, liveTTag, liveTName
end
end
local notifTitle = string.format("🏆 Rương %d/%d", bossLootNum, bossWaveTotal)
local bossKind = (chestBossType == "Hydra" and "hydra") or "seaking"
local shortBoss = (chestBossType == "Hydra" and "Hydra") or "SK"
local notifBody = (type(tierTagN) == "string" and tierTagN ~= "") and (shortBoss .. " • " .. tierTagN) or chestBossType
getgenv()._LastLootedChestBossType = chestBossType
getgenv()._LastChestLootNotif = notifTitle .. " • " .. notifBody
getgenv()._LastLootedChestInfo = {
bossType = chestBossType,
chestName = tostring(chest.Name or ""),
attrName = tostring(chest:GetAttribute("Name") or ""),
tier = tierNumN,
tierTag = tierTagN,
tierName = tierNameN,
count = bossLootNum,
total = bossWaveTotal,
t = tick()
}
if type(getgenv().ShowBerusNotif) == "function" then
getgenv().ShowBerusNotif(notifTitle, notifBody, 4.5, bossKind)
end
end
getgenv()._HasLootedPostKillChest = true
getgenv()._PostBossKillWaitStart = nil
local hdLootedCntNow = (type(getgenv()._ConfirmedLootCountByBoss) == "table" and tonumber(getgenv()._ConfirmedLootCountByBoss["Hydra"])) or (tonumber(getgenv()._ConfirmedLootCount) or 0)
local graceDurLoot = (chestBossType == "Hydra" and hdLootedCntNow < 3) and 2.0 or 0
if graceDurLoot > 0 then
getgenv()._PostLootMultiChestGraceUntil = tick() + graceDurLoot
else
getgenv()._PostLootMultiChestGraceUntil = nil
end
markPostBossKillHopCooldown(2.0)
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, tick() + 2.0)
if type(getgenv().RefreshBerusItemPanel) == "function" then
task.defer(function() pcall(getgenv().RefreshBerusItemPanel, true) end)
end
if type(getgenv()._ScheduleInventorySync) == "function" then
pcall(getgenv()._ScheduleInventorySync, 1.0)
end
else
if not isSilentIslandDespawn then
print(string.format("[TestHub] ⏱️ Bỏ qua rương kẹt sau %.1fs: %s (%s)", activeElapsed, tostring(chest.Name), tostring(chestBossType)))
end
if (getgenv()._ConfirmedLootCount or 0) > 0 then
getgenv()._HasLootedPostKillChest = true
end
end
end
getgenv()._CurrentLootingChestBossType = nil
if (isConfirmed or isTimedOut or not (hrp and hrp.Parent)) and not getgenv()._InBossCombat and type(ngungstop) == "function" then
ngungstop()
end
return isConfirmed, isTimedOut, chestBossType
end
local function isTeleportLocked()
local snpLock = getgenv()._FullSniperState
if type(snpLock) == "table" and snpLock.active == true then
local snpElapsed = tick() - (tonumber(snpLock.lastAttemptTick) or 0)
if snpElapsed >= 35 then
snpLock.active = false
else
return true
end
end
if getgenv()._IsTeleporting then
local elapsed = tick() - (getgenv()._LastTeleportTick or 0)
if elapsed >= 30 then
warn(string.format("[TestHub] 🔓 Auto-unlocking stale _IsTeleporting lock after %.1fs!", elapsed))
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
return false
end
return true
end
return false
end
getgenv()._HandleFullSniperResult = function(jobId, resultKind)
local snp = getgenv()._FullSniperState
if type(snp) ~= "table" or snp.active ~= true or snp.bootGen ~= _myBootGen then
return false
end
local normJ = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(jobId) or tostring(jobId or ""):lower()
if normJ == "" or snp.jobId ~= normJ then
return false
end
if resultKind == "GameFull" or resultKind == "Flooded" then
snp.lastResult = resultKind
snp.lastResultTick = tick()
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._TeleportAttemptSeq = (getgenv()._TeleportAttemptSeq or 0) + 1
pcall(function() game:GetService("GuiService"):ClearError() end)
if resultKind == "GameFull" and (tonumber(snp.attempt) or 1) == 1 and ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" then
local myCapGenS = _myBootGen
local lpS = game.Players.LocalPlayer
local lpNameS = (lpS and lpS.Name) or "Unknown"
task.spawn(function()
if getgenv()._TestHubBootGen ~= myCapGenS then return end
pcall(function()
ApiClient:Post("/api/boss/report", {
action = "capacity_update",
jobId = normJ,
placeId = snp.placeId or 6381829480,
playerCount = 12,
maxPlayers = 12,
reason = "full_sniper_attempt1",
user = lpNameS,
account = lpNameS
}, 3.0)
end)
end)
end
return true
end
snp.lastResult = "Abort"
snp.lastResultTick = tick()
snp.active = false
if type(getgenv()._SetJoinStatusPill) == "function" then
pcall(getgenv()._SetJoinStatusPill, "")
end
return false
end
getgenv()._CheckLootingWatchdog = function()
if getgenv()._IsLootingChests and getgenv()._IsLootingChestsTick and (tick() - getgenv()._IsLootingChestsTick) > 25.0 then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
if not getgenv()._InBossCombat and type(ngungstop) == "function" then
ngungstop()
end
end
end
local function isBossFightOrTransitionActive(skipGsHoldCheck)
if type(getgenv()._CheckLootingWatchdog) == "function" then
getgenv()._CheckLootingWatchdog()
end
if getgenv()._InBossCombat or getgenv()._IsLootingChests or getgenv()._IsEmergencyHealing then
return true
end
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
return true
end
if getgenv()._BossWasPresentInServer and not getgenv()._HasLootedPostKillChest then
local nowFight = tick()
local sinceSeen = nowFight - (getgenv()._LastBossSeenTick or 0)
local smAttrFight = nil
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smAttrFight = getgenv()._ReadSafeSeaMonsterTimerText()
else
pcall(function() smAttrFight = game:GetService("ReplicatedStorage"):GetAttribute("SeaMonsterSpawnText") end)
end
local isNormalCountdown = (type(smAttrFight) == "string" and smAttrFight ~= "" and not isUnleashedTimerText(smAttrFight))
if isNormalCountdown then
return false
end
local lp = game:GetService("Players").LocalPlayer
local ch = lp and lp.Character
local h = ch and ch:FindFirstChildOfClass("Humanoid")
if sinceSeen < 35.0 and (not ch or not h or h.Health <= 0 or ((nowFight - (getgenv()._LastRespawnTick or 0)) < 12.0)) then
return true
end
local smAliveTransition = false
if getgenv()._SmWasPresentInServer and (not getgenv()._SmLootedCycle) and not isNormalCountdown then
local smDoneF = (getgenv()._SmUnleashedCleared == true) or (getgenv()._SmKilledType == "Sea King" and getgenv()._LastSmKilledTick ~= nil)
if (not smDoneF) and type(getgenv()._ProbeSeaMonsterState) == "function" then
local smPF = getgenv()._ProbeSeaMonsterState(true)
if smPF and not smPF.hasAlive and smPF.hasDead then
if smPF.deadType == "Sea King" then
smDoneF = true
elseif smPF.deadType == "Hydra" then
getgenv()._LastHydraZeroHpTick = getgenv()._LastHydraZeroHpTick or nowFight
local hasSmChestF = (type(getgenv()._GetSeaBossChestSummary) == "function" and ((getgenv()._GetSeaBossChestSummary(false).smTotal or 0) > 0)) or false
local hdPhaseGuard = (hasActiveSeaBossIsland() and not hasSmChestF)
local hdElF = nowFight - getgenv()._LastHydraZeroHpTick
if ((not hdPhaseGuard) and smPF.deadSunk) or (hdPhaseGuard and smPF.deadSunk and hdElF >= 12.0) or hdElF >= 15.0 then
smDoneF = true
end
end
end
end
if not smDoneF then
local sinceSmSeenF = nowFight - (getgenv()._LastSmSeenTick or getgenv()._LastBossSeenTick or 0)
if sinceSmSeenF < 35.0 and ((nowFight - (getgenv()._LastRespawnTick or 0)) < 35.0) then
smAliveTransition = true
elseif getgenv()._SmKilledType == "Hydra" then
if hasActiveSeaBossIsland() then
smAliveTransition = (sinceSmSeenF < 22.0)
else
smAliveTransition = (sinceSmSeenF < 15.0)
end
elseif sinceSmSeenF < 1.8 then
smAliveTransition = true
end
end
end
if smAliveTransition then
return true
end
return false
end
return false
end
getgenv()._IsBossFightOrTransitionActive = isBossFightOrTransitionActive
isSeaMonsterClearedInServer = function()
local smAttr = nil
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smAttr = getgenv()._ReadSafeSeaMonsterTimerText()
else
pcall(function() smAttr = game:GetService("ReplicatedStorage"):GetAttribute("SeaMonsterSpawnText") end)
end
local smP = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState()) or {
hasAlive = false, hasDead = false, hasAnySmChest = false, hasUnopenedSmChest = false,
smTotalChests = 0, smLootedChests = 0, smUnopenedChests = 0,
bossType = (detectIsHydraInServer(smAttr) and "Hydra" or "Sea King")
}
if smP.hasAlive then
return false
end
if smP.unstreamedPos ~= nil then
return false
end
if smP.hasUnopenedSmChest and not getgenv()._ChestReadyTimedOut then
return false
end
if getgenv()._IsLootingChests then
return false
end
if isBossFightOrTransitionActive(true) then
if getgenv()._SmWasPresentInServer and not getgenv()._SmLootedCycle then
return false
end
end
if (type(smAttr) ~= "string" or smAttr == "") and not smP.hasDead and not smP.hasAnySmChest then
return false
end
if type(smAttr) == "string" and smAttr ~= "" and not isUnleashedTimerText(smAttr) then
getgenv()._UnleashedAmbushStartTick = nil
getgenv()._EmptyUnleashedReported = false
local nowClr = tick()
local sinceBossSeenClr = nowClr - math.max(getgenv()._LastBossSeenTick or 0, getgenv()._LastChestConfirmedTick or 0, getgenv()._ServerEntryTick or 0)
local inPostLootGraceClr = (getgenv()._PostLootMultiChestGraceUntil ~= nil and nowClr < getgenv()._PostLootMultiChestGraceUntil)
local islandUpClr = hasActiveSeaBossIsland()
if not inPostLootGraceClr and nowClr >= (getgenv()._PostBossKillHopReadyTick or 0) then
getgenv()._SmWasPresentInServer = false
getgenv()._SmLootedCycle = false
getgenv()._SmUnleashedCleared = false
getgenv()._LastSmKilledTick = nil
getgenv()._SmKilledType = nil
getgenv()._LastHydraZeroHpTick = nil
getgenv()._LastSkCorpseTick = nil
getgenv()._LastSmModelRemovedTick = nil
getgenv()._LastSmBossPos = nil
getgenv()._HasLootedPostKillChest = false
getgenv()._BossWasPresentInServer = false
getgenv()._PostBossKillWaitStart = nil
getgenv()._LastBossKilledTick = nil
getgenv()._PostLootMultiChestGraceUntil = nil
local newWeak = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
if sinceBossSeenClr >= 25.0 then
getgenv()._CountedDeadBoss = newWeak()
getgenv()._ReportedDeadBoss = newWeak()
getgenv()._LastKilledBossType = nil
end
end
if ((getgenv()._ConfirmedLootCount or 0) > 0 or (getgenv()._CurrentWaveChestTotal or 0) > 0)
and not islandUpClr and sinceBossSeenClr >= 60.0
and not (type(getgenv()._GetSeaBossChestSummary) == "function" and ((getgenv()._GetSeaBossChestSummary(true).smTotal or 0) > 0)) then
local newWeakR = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
getgenv()._ConfirmedLootCount = 0
getgenv()._CurrentWaveChestTotal = 0
getgenv()._ConfirmedLootCountByBoss = { ["Hydra"] = 0, ["Sea King"] = 0 }
getgenv()._WaveChestTotalByBoss = { ["Hydra"] = 0, ["Sea King"] = 0 }
getgenv()._LastLootedChestBossType = nil
getgenv()._CurrentLootingChestBossType = nil
getgenv()._ChestBossTypeByObj = newWeakR()
getgenv()._NotifiedLootedChests = newWeakR()
getgenv()._LastChestLootNotif = ""
getgenv()._LootedChests = newWeakR()
getgenv()._ChestInteractions = newWeakR()
getgenv()._ChestLootFirstSeenTick = newWeakR()
getgenv()._ChestInitialStats = newWeakR()
local curJidReset = tostring(game.JobId or "")
if curJidReset ~= "" then
if type(getgenv()._LootedChestKeysByJob) == "table" then
getgenv()._LootedChestKeysByJob[curJidReset] = nil
end
if type(getgenv()._NotifiedChestKeysByJob) == "table" then
getgenv()._NotifiedChestKeysByJob[curJidReset] = nil
end
end
end
return false
end
local function reportSmKilledOnce(deadTypeStr)
if not getgenv()._EmptyUnleashedReported then
getgenv()._EmptyUnleashedReported = true
local dType = deadTypeStr or smP.bossType or (detectIsHydraInServer(smAttr) and "Hydra" or "Sea King")
local curJidSm = game.JobId
task.spawn(function()
local okCall, okPost = pcall(function()
return ApiClient:ReportBossKilled(curJidSm, dType, nil, 0)
end)
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not (okCall and okPost == true) then
getgenv()._EmptyUnleashedReported = false
end
end)
end
end
local smReadyTimedOut = (getgenv()._ChestReadyTimedOut == true)
local inPostLootGraceCaseA = (getgenv()._PostLootMultiChestGraceUntil ~= nil and tick() < getgenv()._PostLootMultiChestGraceUntil)
if not inPostLootGraceCaseA and (getgenv()._SmLootedCycle == true
or smReadyTimedOut
or (smP.hasAnySmChest and not smP.hasUnopenedSmChest)) then
reportSmKilledOnce(getgenv()._SmKilledType or smP.bossType)
getgenv()._SmUnleashedCleared = true
getgenv()._LastImminentBossTick = nil
getgenv()._ZeroPlaceholderSeenTick = nil
return true
end
local hasBossIsland = hasActiveSeaBossIsland()
local emptyKilledLimit = hasBossIsland and 10 or 6
local smKillRefTick = getgenv()._LastSmKilledTick or getgenv()._LastSmModelRemovedTick or (((getgenv()._LastSmSeenTick or 0) > 0) and getgenv()._LastSmSeenTick or nil)
if getgenv()._SmWasPresentInServer == true and smKillRefTick ~= nil and (tick() - smKillRefTick) >= emptyKilledLimit then
reportSmKilledOnce(getgenv()._SmKilledType or smP.bossType)
getgenv()._SmUnleashedCleared = true
getgenv()._HasLootedPostKillChest = true
getgenv()._SmLootedCycle = true
getgenv()._LastImminentBossTick = nil
getgenv()._ZeroPlaceholderSeenTick = nil
if ApiClient and type(ApiClient.SetPostLootEvac) == "function" then
ApiClient:SetPostLootEvac(game.JobId)
end
return true
end
if not getgenv()._SmWasPresentInServer then
if smP.hasDead and not smP.hasUnopenedSmChest then
if smP.deadType == "Sea King" then
if smP.hasAnySmChest then
reportSmKilledOnce("Sea King")
getgenv()._SmUnleashedCleared = true
return true
end
getgenv()._LastSkCorpseTick = getgenv()._LastSkCorpseTick or tick()
if (tick() - getgenv()._LastSkCorpseTick) >= 5.0 then
reportSmKilledOnce("Sea King")
getgenv()._SmUnleashedCleared = true
return true
end
return false
elseif smP.deadType == "Hydra" then
local dwellHydraClr = tick() - (getgenv()._ServerEntryTick or tick())
if dwellHydraClr < 10.0 and not getgenv()._HasLootedPostKillChest then
local isFloatingHydraClr = false
if hasBossIsland and type(getCurrentIsland) == "function" then
local okCiC, _, ciTypeC = pcall(getCurrentIsland)
if okCiC and ciTypeC == "Hydra" then
local islSinkC = nil
if type(getIslandInfo) == "function" then
local okIiC, iiTypeC, _, iiTxtC = pcall(getIslandInfo)
if okIiC and iiTypeC == "Hydra" and type(iiTxtC) == "string" and iiTxtC ~= "Không xác định" and type(parseValidCountdownSeconds) == "function" then
islSinkC = parseValidCountdownSeconds(iiTxtC)
end
end
if islSinkC == nil or islSinkC > 5 then
isFloatingHydraClr = true
end
end
end
if not isFloatingHydraClr and ApiClient then
local curNormClr = ApiClient:NormalizeJobId(game.JobId)
local nowMsClr = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local trClr = (type(getgenv()._HydraSinkTrackByJob) == "table") and getgenv()._HydraSinkTrackByJob[curNormClr] or nil
if type(trClr) == "table" and trClr.lastStatus == "floating" and ((tonumber(trClr.sinkAtMs) or ((tonumber(trClr.sinkAt) or 0) * 1000)) > nowMsClr + 5000) then
isFloatingHydraClr = true
elseif type(ApiClient._HydraFloatingChestsCache) == "table" and type(ApiClient._HydraFloatingChestsCache.floating) == "table" then
for _, fItemC in ipairs(ApiClient._HydraFloatingChestsCache.floating) do
if type(fItemC) == "table" and tostring(fItemC.status or "floating"):lower() ~= "sunk" and ApiClient:NormalizeJobId(fItemC.jobId) == curNormClr then
local fSinkRaw = tonumber(fItemC.sinkAt) or 0
local fSinkMs = (fSinkRaw > 0 and fSinkRaw < 1e11) and (fSinkRaw * 1000) or fSinkRaw
if (fSinkMs > 0 and fSinkMs > nowMsClr + 5000) or (fSinkMs <= 0 and (tonumber(fItemC.secondsUntilSink or fItemC.sinkSeconds) or 0) > 5) then
isFloatingHydraClr = true
break
end
end
end
end
end
if isFloatingHydraClr then
return false
end
end
if smP.deadSunk or smP.hasAnySmChest then
reportSmKilledOnce("Hydra")
getgenv()._SmUnleashedCleared = true
return true
end
getgenv()._LastHydraZeroHpTick = getgenv()._LastHydraZeroHpTick or tick()
if (tick() - getgenv()._LastHydraZeroHpTick) >= 5.0 then
reportSmKilledOnce("Hydra")
getgenv()._SmUnleashedCleared = true
return true
end
return false
end
end
if getgenv()._LastImminentBossTick ~= nil and (tick() - getgenv()._LastImminentBossTick) < 10.0 then
return false
end
local lpClr = game:GetService("Players").LocalPlayer
local hrpClr = lpClr and lpClr.Character and lpClr.Character:FindFirstChild("HumanoidRootPart")
local dwellClr = tick() - (getgenv()._ServerEntryTick or tick())
if (not hrpClr) or ((not hasBossIsland) and dwellClr < 4.0) then
return false
end
local lateJoinEmptyLimit = 5
getgenv()._UnleashedAmbushStartTick = getgenv()._UnleashedAmbushStartTick or tick()
if (tick() - getgenv()._UnleashedAmbushStartTick) >= lateJoinEmptyLimit then
local deadType = smP.bossType or (detectIsHydraInServer(smAttr) and "Hydra" or "Sea King")
if not getgenv()._EmptyUnleashedReported then
reportSmKilledOnce(deadType)
print(string.format("[TestHub] 🧹 Đảo %s UNLEASHED đã trống > %ds (0 Boss, 0 Rương) -> Báo xóa queue & mở khóa hop!", deadType, lateJoinEmptyLimit))
end
getgenv()._SmUnleashedCleared = true
getgenv()._LastImminentBossTick = nil
getgenv()._ZeroPlaceholderSeenTick = nil
return true
end
end
return false
end
getgenv()._IsSeaMonsterClearedInServer = isSeaMonsterClearedInServer
getgenv()._IsLegacyPoseLabelPlaceholder = function(poseFrame, text)
local clean = tostring(text or ""):gsub("^%[.-%]%s*", ""):gsub("^%s*(.-)%s*$", "%1")
if clean ~= "00:00:00" and clean ~= "00:00" then
return false
end
if not poseFrame then
return true
end
local ls = poseFrame:FindFirstChild("LocalScript")
if not ls then
return true
end
local isDisabled = false
pcall(function()
if ls.Disabled == true or ls.Enabled == false then
isDisabled = true
end
end)
return isDisabled
end
getgenv()._ReadSafeGhostShipTimerText = function()
return nil, "none"
end
getgenv()._ReadSafeSeaMonsterTimerText = function()
local attrTxt = nil
local repSm = game:GetService("ReplicatedStorage")
pcall(function()
attrTxt = repSm:GetAttribute("SeaMonsterSpawnText")
end)
local attrClean = (type(attrTxt) == "string") and attrTxt:gsub("^%[.-%]%s*", ""):gsub("^%s*(.-)%s*$", "%1") or ""
local attrIsZeroPlaceholder = (attrClean == "00:00:00" or attrClean == "00:00")
if attrClean ~= "" and not attrIsZeroPlaceholder then
local parsedAttrSec = (type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(attrTxt) or nil
if parsedAttrSec ~= nil and parsedAttrSec > 0 then
if parsedAttrSec <= 30 then
getgenv()._LastImminentBossTick = tick()
elseif parsedAttrSec > 60 then
getgenv()._LastImminentBossTick = nil
getgenv()._ZeroPlaceholderSeenTick = nil
end
end
return attrTxt, "attr"
end
local areaTxt = nil
local smClearedRead = (getgenv()._SmUnleashedCleared == true or getgenv()._SmLootedCycle == true)
local smSinkingIsland = (getgenv()._SmWasPresentInServer == true or getgenv()._HasLootedPostKillChest == true)
and (type(hasActiveSeaBossIsland) == "function" and hasActiveSeaBossIsland() == true)
and (type(getBossRoot) ~= "function" or getBossRoot() == nil)
if (not attrIsZeroPlaceholder) and (not smClearedRead) and (not smSinkingIsland) then
pcall(function()
local areas = workspace:FindFirstChild("Areas")
if areas then
local hdAttrRead = repSm:GetAttribute("Hydra")
local areaOrder = (hdAttrRead == true) and {"HydraIslandArea"} or ((hdAttrRead == false) and {"LegacyIslandArea"} or {"LegacyIslandArea", "HydraIslandArea"})
for _, aName in ipairs(areaOrder) do
local areaObj = areas:FindFirstChild(aName)
local t = areaObj and areaObj:GetAttribute("Text")
if type(t) == "string" and t ~= "" then
local cleanA = t:gsub("^%[.-%]%s*", ""):gsub("^%s*(.-)%s*$", "%1")
if cleanA ~= "" and cleanA ~= "00:00:00" and cleanA ~= "00:00"
and ((type(parseValidCountdownSeconds) == "function" and parseValidCountdownSeconds(cleanA) ~= nil)
or (type(isUnleashedTimerText) == "function" and isUnleashedTimerText(cleanA))) then
areaTxt = cleanA
break
end
end
end
end
end)
end
if areaTxt then
return areaTxt, "area"
end
local lblTxt = nil
pcall(function()
local lp = game:GetService("Players").LocalPlayer
local pg = lp and lp:FindFirstChild("PlayerGui")
local sf = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("StarterFrame")
local pose = sf and sf:FindFirstChild("LegacyPoseFrame")
local ss = pose and pose:FindFirstChild("SecondSea")
local skLbl = ss and ss:FindFirstChild("SKTimeLabel")
if pose and skLbl and type(skLbl.Text) == "string" and skLbl.Text ~= "" then
local ls = pose:FindFirstChild("LocalScript")
local lsLive = false
if ls then
pcall(function()
lsLive = (ls.Disabled == false and ls.Enabled ~= false)
end)
end
if lsLive then
local clean = skLbl.Text:gsub("^%[.-%]%s*", ""):gsub("^%s*(.-)%s*$", "%1")
if clean ~= "" and clean ~= "00:00:00" and clean ~= "00:00"
and ((type(parseValidCountdownSeconds) == "function" and parseValidCountdownSeconds(clean) ~= nil)
or (type(isUnleashedTimerText) == "function" and isUnleashedTimerText(clean))) then
lblTxt = clean
end
end
end
end)
if lblTxt then
return lblTxt, "label"
end
if attrIsZeroPlaceholder then
getgenv()._ZeroPlaceholderSeenTick = getgenv()._ZeroPlaceholderSeenTick or tick()
if getgenv()._LastImminentBossTick ~= nil and (tick() - getgenv()._LastImminentBossTick) <= 30.0 then
return "00:00:00", "spawn_transition"
end
local smLiveConfirm = (type(hasActiveSeaBossIsland) == "function" and hasActiveSeaBossIsland() == true)
or (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(true, true).hasAlive == true)
if smLiveConfirm then
return attrTxt, "attr"
end
return nil, "placeholder"
end
return nil, "none"
end
getgenv()._GetEffectiveBossHoldSeconds = function(isHydraLocal)
if isHydraLocal == true then
return math.clamp(tonumber(Settings and Settings.HydraHopThreshold) or 210, 60, 210)
end
return math.clamp(tonumber(Settings and Settings.HopThreshold) or 150, 30, 150)
end
getgenv()._GetEffectiveEarlySeatSeconds = function(isHydraLocal)
if isHydraLocal == true then
return math.clamp(math.max(getgenv()._GetEffectiveBossHoldSeconds(true), math.clamp(tonumber(Settings and Settings.hdJoinLeadTime) or 240, 120, 240)), 120, 240)
end
return math.clamp(math.max(getgenv()._GetEffectiveBossHoldSeconds(false), math.clamp(tonumber(Settings and Settings.skJoinLeadTime) or 190, 90, 190)), 90, 190)
end
getgenv()._IsSeaMonsterHoldActive = function()
local nowHold = tick()
if getgenv()._LastImminentBossTick ~= nil and (nowHold - getgenv()._LastImminentBossTick) < 10.0 and getgenv()._SmUnleashedCleared ~= true then
return true
end
local txt = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
if type(txt) ~= "string" or txt == "" then
return false
end
if type(isUnleashedTimerText) == "function" and isUnleashedTimerText(txt) then
return not (type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer() == true)
end
local sec = (type(parseValidCountdownSeconds) == "function" and parseValidCountdownSeconds(txt)) or nil
if sec and sec > 0 then
if sec <= 30 then
getgenv()._LastImminentBossTick = nowHold
elseif sec > 60 then
getgenv()._LastImminentBossTick = nil
getgenv()._ZeroPlaceholderSeenTick = nil
end
local isHd = (type(detectIsHydraInServer) == "function" and detectIsHydraInServer(txt, sec) == true) or false
local effHold = getgenv()._GetEffectiveBossHoldSeconds(isHd)
if sec <= effHold then
return true
end
end
return false
end
getgenv()._IsBossScanOrSpawnHoldActive = function(allowBootDupBypass, allowTier0Preempt)
local nowH = tick()
local smCleared = (type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer() == true) or false
if getgenv()._InBossCombat == true
or getgenv()._IsLootingChests == true
or (type(getBossRoot) == "function" and getBossRoot() ~= nil)
or (type(isBossFightOrTransitionActive) == "function" and isBossFightOrTransitionActive() == true)
or (getgenv()._PostKillVerifyUntil ~= nil and nowH < getgenv()._PostKillVerifyUntil)
or (getgenv()._PostLootMultiChestGraceUntil ~= nil and nowH < getgenv()._PostLootMultiChestGraceUntil) then
return true
end
if smCleared then
return false
end
if getgenv()._LastImminentBossTick ~= nil and (nowH - getgenv()._LastImminentBossTick) < 10.0 then
return true
end
if type(getgenv()._ProbeSeaMonsterState) == "function" then
local smPH = getgenv()._ProbeSeaMonsterState(true, true)
if type(smPH) == "table" and (smPH.hasAlive == true or smPH.unstreamedPos ~= nil) then
return true
end
end
if getgenv()._IsAmbushingBoss == true and getgenv()._IsAmbushingBossTick ~= nil and (nowH - getgenv()._IsAmbushingBossTick) < 10.0 then
return true
end
local hasIslH = (type(hasActiveSeaBossIsland) == "function" and hasActiveSeaBossIsland() == true) or false
if hasIslH and (not getgenv()._HasLootedPostKillChest) and getgenv()._BossIslandFirstSeenTick ~= nil and (nowH - getgenv()._BossIslandFirstSeenTick) < 10.0 then
return true
end
local smTxtH, smSrcH = nil, nil
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smTxtH, smSrcH = getgenv()._ReadSafeSeaMonsterTimerText()
end
local isUnlH = (type(smTxtH) == "string" and type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smTxtH)) or false
if isUnlH then
return true
end
local smSecH = (type(smTxtH) == "string" and type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(smTxtH) or nil
if smSecH == nil then
local dwellH = nowH - (getgenv()._ServerEntryTick or nowH)
local zeroHold = (smSrcH == "placeholder") and getgenv()._ZeroPlaceholderSeenTick ~= nil and ((nowH - getgenv()._ZeroPlaceholderSeenTick) < 10.0)
if dwellH < 10.0 or zeroHold then
return true
end
return false
end
if smSecH > 0 then
if smSecH <= 30 then
getgenv()._LastImminentBossTick = nowH
end
local isHdH = (type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smTxtH, smSecH) == true) or false
local effHold = (type(getgenv()._GetEffectiveBossHoldSeconds) == "function" and getgenv()._GetEffectiveBossHoldSeconds(isHdH)) or 120
if smSecH <= effHold then
if allowBootDupBypass == true and smSecH > 45 then
return false
end
if allowTier0Preempt == true and smSecH > (isHdH and 40 or 30) then
return false
end
return true
end
end
return false
end
getgenv()._StartPostKill3sVerify = function(bossTypeLabel, customWaitSec)
local nowV = tick()
local durV = math.clamp(tonumber(customWaitSec) or 2.0, 2.0, 3.0)
local curJobV = tostring(game.JobId or "")
local prevV = getgenv()._PostKillVerifyStats
local latestAct = math.max(tonumber(getgenv()._LastChestConfirmedTick) or 0, tonumber(getgenv()._LastSmKilledTick) or 0)
if type(prevV) == "table" and prevV.jobId == curJobV and (tonumber(prevV.startedAt) or 0) >= latestAct and (nowV - (tonumber(prevV.startedAt) or 0)) < 10.0 then
local stillRunningV = (not prevV.completed) and nowV < (tonumber(getgenv()._PostKillVerifyUntil) or 0)
local alreadyCleanDoneV = (prevV.completed == true) and ((tonumber(prevV.extraChestsFound) or 0) == 0)
if stillRunningV or alreadyCleanDoneV then
return
end
end
local btV = tostring(bossTypeLabel or getgenv()._LastKilledBossType or getgenv()._SmKilledType or "Sea King")
getgenv()._PostKillVerifyUntil = math.max(tonumber(getgenv()._PostKillVerifyUntil) or 0, nowV + durV)
if type(markPostBossKillHopCooldown) == "function" then
markPostBossKillHopCooldown(durV)
end
getgenv()._NextAllowedTeleportTick = math.max(tonumber(getgenv()._NextAllowedTeleportTick) or 0, nowV + durV)
getgenv()._PostKillVerifyGen = (tonumber(getgenv()._PostKillVerifyGen) or 0) + 1
local myVGen = getgenv()._PostKillVerifyGen
local myVBoot = _myBootGen
local statsV = {
jobId = curJobV,
bossType = btV,
startedAt = nowV,
targetSec = durV,
completedAt = 0,
durationSec = 0,
passes = 0,
extraChestsFound = 0,
completed = false
}
getgenv()._PostKillVerifyStats = statsV
task.spawn(function()
local deadlineV = nowV + durV
while getgenv()._TestHubBootGen == myVBoot and getgenv()._PostKillVerifyGen == myVGen do
statsV.passes = statsV.passes + 1
if type(getgenv()._InvalidateSeaBossChestsCache) == "function" then
pcall(getgenv()._InvalidateSeaBossChestsCache)
end
local foundExtraCh = false
if (not getgenv()._ChestReadyTimedOut) and type(getSeaBossChests) == "function" then
local okChV, chListV = pcall(getSeaBossChests, true)
if okChV and type(chListV) == "table" and #chListV > 0 then
statsV.extraChestsFound = statsV.extraChestsFound + #chListV
foundExtraCh = true
end
end
local liveBossV = false
if type(getgenv()._ProbeSeaMonsterState) == "function" then
local okPrV, smPV = pcall(getgenv()._ProbeSeaMonsterState, false, true, true)
if okPrV and type(smPV) == "table" and smPV.hasAlive == true then
liveBossV = true
end
end
if foundExtraCh or liveBossV then
statsV.completedAt = tick()
statsV.durationSec = math.floor((statsV.completedAt - nowV) * 1000) / 1000
statsV.completed = false
return
end
local remV = deadlineV - tick()
if remV <= 0 then
break
end
task.wait(math.min(0.4, remV))
end
if getgenv()._TestHubBootGen ~= myVBoot or getgenv()._PostKillVerifyGen ~= myVGen then
return
end
if getgenv().AutoStoreFruit == true and type(getgenv()._RunFastStoreFruits) == "function" then
pcall(getgenv()._RunFastStoreFruits)
end
if type(checkAndReportInventoryChanges) == "function" then
task.spawn(pcall, checkAndReportInventoryChanges)
end
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not getgenv()._HasReportedCurrentServer and #curJobV >= 32 then
pcall(function() ApiClient:ReportServerVisitedAsync(curJobV, game.PlaceId) end)
end
local endV = tick()
statsV.completedAt = endV
statsV.durationSec = math.floor((endV - nowV) * 1000) / 1000
statsV.completed = true
if #curJobV >= 32 and getgenv()._UserHopPaused ~= true then
local normEvV = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(curJobV) or curJobV:lower()
getgenv()._PostLootEvacExhaustedJob = nil
getgenv()._NeedPostBossEvacJob = normEvV
if type(getgenv()._FullSniperState) == "table" then
getgenv()._FullSniperState.active = false
getgenv()._FullSniperState = nil
end
if ApiClient and type(ApiClient.SetPostLootEvac) == "function" then
pcall(function() ApiClient:SetPostLootEvac(curJobV) end)
end
task.spawn(function()
local evStartV = tick()
while getgenv()._TestHubBootGen == myVBoot and (tick() - evStartV) < 35.0 do
if getgenv()._UserHopPaused == true then
break
end
local liveJobNowV = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(game.JobId) or tostring(game.JobId or ""):lower()
if liveJobNowV ~= normEvV then
break
end
if getgenv()._NeedPostBossEvacJob ~= normEvV then
break
end
if (type(getBossRoot) == "function" and getBossRoot() ~= nil)
or getgenv()._InBossCombat == true
or getgenv()._IsLootingChests == true
or (not getgenv()._ChestReadyTimedOut and type(getSeaBossChests) == "function" and #getSeaBossChests(true) > 0) then
break
end
local nowDrvV = tick()
local remReadyV = (tonumber(getgenv()._PostBossKillHopReadyTick) or 0) - nowDrvV
local remNextV = (tonumber(getgenv()._NextAllowedTeleportTick) or 0) - nowDrvV
local remGraceV = (tonumber(getgenv()._PostLootMultiChestGraceUntil) or 0) - nowDrvV
local maxRemV = math.max(remReadyV, remNextV, remGraceV)
if maxRemV > 0 then
task.wait(math.min(0.25, maxRemV + 0.03))
else
if type(getgenv()._RunTestHubTeleport) == "function" and not isTeleportLocked() and not getgenv()._TeleportEnteringMutex and not getgenv()._SafeJoinMutex then
local okEvDrv, resEvDrv = pcall(getgenv()._RunTestHubTeleport, { forcePostBossEvac = true })
if not okEvDrv then
getgenv()._LastLoopError = { loop = "PostBossEvacDriver", err = tostring(resEvDrv), t = tick() }
end
end
task.wait(0.5)
end
end
end)
end
end)
end
getgenv()._ProbeSeaMonsterState = function(skipChestSummary, skipFallbackBossType, forceRefresh)
local nowSmP = tick()
local isFightTransSm = (getgenv()._InBossCombat == true)
or (getgenv()._IsLootingChests == true)
or (getgenv()._IsAmbushingBoss == true)
or (getgenv()._LastImminentBossTick ~= nil and (nowSmP - getgenv()._LastImminentBossTick) < 25.0)
or (getgenv()._BossWasPresentInServer == true and getgenv()._HasLootedPostKillChest ~= true and (nowSmP - (getgenv()._LastBossSeenTick or 0)) < 25)
local smCache = getgenv()._SmProbeCache
if (not forceRefresh) and type(smCache) == "table" and type(smCache.res) == "table" then
local smTtl = (isFightTransSm or smCache.res.hasAlive == true) and 0.20 or 0.80
local aliveValid = (not smCache.res.hasAlive) or (smCache.res.aliveModel ~= nil and smCache.res.aliveModel.Parent ~= nil)
local chestOk = (skipChestSummary == true) or (smCache.hasChestSum == true) or (smCache.res.hasAlive == true) or (smCache.res.unstreamedPos ~= nil) or (getgenv()._InBossCombat == true)
local fallbackOk = (skipFallbackBossType == true) or (smCache.hasFallbackType == true)
if aliveValid and chestOk and fallbackOk and (nowSmP - (smCache.t or 0)) < smTtl then
return smCache.res
end
end
local res = {
hasAlive = false,
aliveModel = nil,
aliveRoot = nil,
aliveHp = nil,
aliveMaxHp = nil,
aliveHpPct = nil,
aliveType = nil,
hasDead = false,
deadModel = nil,
deadType = nil,
deadSunk = false,
unstreamedPos = nil,
hasAnySmChest = false,
hasUnopenedSmChest = false,
hdTotal = 0,
hdLooted = 0,
hdUnopened = 0,
skTotal = 0,
skLooted = 0,
skUnopened = 0,
smTotalChests = 0,
smLootedChests = 0,
smUnopenedChests = 0,
bossType = nil
}
local ws = game:GetService("Workspace")
local sm = ws:FindFirstChild("SeaMonster")
local function inspectSmModel(m)
if not (m and m:IsA("Model") and m:IsDescendantOf(ws)) then return end
local mType, _, isEx = getgenv()._ClassifySeaBossModel(m)
if isEx or (mType ~= "Hydra" and mType ~= "Sea King") then return end
local root = getgenv()._ResolveBossRootPart(m, mType)
local isAlive, hpVal, humOrMaxHp, isConfDead = false, nil, nil, false
local maxHpVal = nil
if type(isBossModelAlive) == "function" then
isAlive, hpVal, humOrMaxHp, isConfDead = isBossModelAlive(m)
if typeof(humOrMaxHp) == "Instance" and humOrMaxHp:IsA("Humanoid") then
maxHpVal = tonumber(humOrMaxHp.MaxHealth)
elseif type(humOrMaxHp) == "number" then
maxHpVal = humOrMaxHp
end
if isAlive and (not maxHpVal or maxHpVal <= 0) then
local humFb = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildWhichIsA("Humanoid", true)
if humFb then
maxHpVal = tonumber(humFb.MaxHealth)
end
end
if isAlive and (not maxHpVal or maxHpVal <= 0) then
for _, mhKey in ipairs({"MaxHealth", "MaxHP"}) do
local avM = tonumber(m:GetAttribute(mhKey))
if avM and avM > 0 then maxHpVal = avM break end
local voM = m:FindFirstChild(mhKey)
if voM and voM:IsA("ValueBase") then
local nvM = tonumber(voM.Value)
if nvM and nvM > 0 then maxHpVal = nvM break end
end
end
end
else
local hum = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildWhichIsA("Humanoid", true)
if hum and hum.Health > 0 then
isAlive = true
hpVal = hum.Health
maxHpVal = tonumber(hum.MaxHealth)
end
end
local numHp = tonumber(hpVal)
local numMaxHp = tonumber(maxHpVal)
if isAlive then
if root and root.Position.Y > -120 then
if (not res.hasAlive) or (mType == "Hydra" and res.aliveType ~= "Hydra") then
res.hasAlive = true
res.aliveModel = m
res.aliveRoot = root
res.aliveHp = numHp or 1
res.aliveMaxHp = (numMaxHp and numMaxHp > 0) and numMaxHp or nil
res.aliveHpPct = (numMaxHp and numMaxHp > 0 and numHp ~= nil) and math.clamp(math.floor((numHp / numMaxHp) * 100 + 0.5), 0, 100) or nil
res.aliveType = mType
end
elseif root and root.Position.Y <= -120 then
res.hasDead = true
res.deadModel = res.deadModel or m
res.deadType = res.deadType or mType
res.deadSunk = true
elseif not root then
local okPiv, piv = pcall(m.GetPivot, m)
if okPiv and piv then
local p = piv.Position
if p.Magnitude > 1 and p.Y > -120 then
res.unstreamedPos = res.unstreamedPos or p
end
end
end
else
local deadFound = (isConfDead == true)
if not deadFound then
local hum = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildWhichIsA("Humanoid", true)
if hum then
local deadSt = false
pcall(function() deadSt = (hum:GetState() == Enum.HumanoidStateType.Dead) end)
if hum.Health <= 0 or deadSt then
deadFound = true
end
end
end
if not deadFound then
for _, attrName in ipairs({ "Health", "HP", "CurrentHealth" }) do
local av = m:GetAttribute(attrName)
if type(av) == "number" and av <= 0 then
deadFound = true
break
end
local vo = m:FindFirstChild(attrName)
if vo and vo:IsA("ValueBase") and type(vo.Value) == "number" and vo.Value <= 0 then
deadFound = true
break
end
end
end
if not deadFound and root and root.Position.Y <= -120 then
deadFound = true
end
if deadFound then
res.hasDead = true
if (not res.deadModel) or (mType == "Hydra" and res.deadType ~= "Hydra") then
res.deadModel = m
res.deadType = mType
end
if root and root.Position.Y <= -120 then
res.deadSunk = true
end
end
end
end
if sm then
for _, child in ipairs(sm:GetChildren()) do
if child:IsA("Model") then
inspectSmModel(child)
elseif child:IsA("Folder") then
for _, sub in ipairs(child:GetChildren()) do
if sub:IsA("Model") then
inspectSmModel(sub)
end
end
end
end
end
if not res.hasAlive then
local function passesSmPreFilter(m)
local cn = (m.Name or ""):lower()
return cn:find("hydra", 1, true) ~= nil
or cn:find("seaking", 1, true) ~= nil
or cn:find("sea king", 1, true) ~= nil
or cn:find("seadragon", 1, true) ~= nil
or cn:find("sea dragon", 1, true) ~= nil
or cn:find("seabeast", 1, true) ~= nil
or cn:find("sea beast", 1, true) ~= nil
end
for _, fName in ipairs({"Monster", "Monsters", "Mob", "Mobs"}) do
local fRef = ws:FindFirstChild(fName)
if fRef then
for _, ch in ipairs(fRef:GetChildren()) do
if ch:IsA("Model") then
if passesSmPreFilter(ch) then inspectSmModel(ch) end
elseif ch:IsA("Folder") then
for _, sub in ipairs(ch:GetChildren()) do
if sub:IsA("Model") and passesSmPreFilter(sub) then inspectSmModel(sub) end
end
end
end
end
end
if not res.hasAlive then
for _, ch in ipairs(ws:GetChildren()) do
if ch:IsA("Model") and passesSmPreFilter(ch) then
inspectSmModel(ch)
end
end
end
end
local didChestSum = false
if (not skipChestSummary) and (not res.hasAlive) and (res.unstreamedPos == nil) and (getgenv()._InBossCombat ~= true) and type(getgenv()._GetSeaBossChestSummary) == "function" then
didChestSum = true
local sum = getgenv()._GetSeaBossChestSummary(false)
if type(sum) == "table" then
res.hasAnySmChest = (sum.smTotal or 0) > 0
res.hasUnopenedSmChest = (sum.smUnopened or 0) > 0
res.hdTotal = sum.hdTotal or 0
res.hdLooted = sum.hdLooted or 0
res.hdUnopened = sum.hdUnopened or 0
res.skTotal = sum.skTotal or 0
res.skLooted = sum.skLooted or 0
res.skUnopened = sum.skUnopened or 0
res.smTotalChests = sum.smTotal or 0
res.smLootedChests = sum.smLooted or 0
res.smUnopenedChests = sum.smUnopened or 0
end
end
if not skipFallbackBossType then
res.bossType = res.aliveType or res.deadType or (detectIsHydraInServer() and "Hydra" or "Sea King")
else
res.bossType = res.aliveType or res.deadType
end
getgenv()._SmProbeCache = {
t = nowSmP,
res = res,
hasChestSum = didChestSum,
hasFallbackType = (not skipFallbackBossType)
}
return res
end
getgenv()._ProbeGhostShipState = function(forceRefresh)
return {
hasAlive = false,
aliveModel = nil,
aliveRoot = nil,
aliveHp = nil,
hasDead = false,
deadModel = nil,
unstreamedPos = nil
}
end
getgenv()._IsGhostShipHoldActive = function()
return false, nil, false, "none", 0
end
local GLOBAL_MIN_HOP_INTERVAL = 0.5
local function getLastHopStampFile()
local lp = game.Players.LocalPlayer
local pName = (lp and lp.Name and lp.Name:gsub("[^%w_%-]", "_")) or "Default"
return "TestHubSaveKingLegacy/LastHop_" .. pName .. ".txt"
end
local function getCrossServerHopRemaining()
local remTick = 0
local lastT = tonumber(getgenv()._LastGlobalHopTick) or 0
if lastT > 0 then
local elT = tick() - lastT
if elT >= 0 and elT < GLOBAL_MIN_HOP_INTERVAL then
remTick = GLOBAL_MIN_HOP_INTERVAL - elT
end
end
local nowEpoch = ApiClient:GetNowEpoch()
local lastEpoch = tonumber(getgenv()._LastGlobalHopEpoch) or 0
if not getgenv()._LastGlobalHopLoaded then
getgenv()._LastGlobalHopLoaded = true
if lastEpoch == 0 then
local f = getLastHopStampFile()
if safeIsFile(f) then
lastEpoch = tonumber(safeReadFile(f)) or 0
getgenv()._LastGlobalHopEpoch = lastEpoch
end
end
end
local remEp = 0
if lastEpoch > 0 and lastEpoch <= nowEpoch + 5 then
local elapsed = nowEpoch - lastEpoch
if elapsed < GLOBAL_MIN_HOP_INTERVAL then
remEp = GLOBAL_MIN_HOP_INTERVAL - elapsed
end
end
return math.max(remTick, remEp)
end
local function markCrossServerHopNow()
local nowEpoch = ApiClient:GetNowEpoch()
getgenv()._LastGlobalHopTick = tick()
getgenv()._LastGlobalHopEpoch = nowEpoch
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(getLastHopStampFile(), tostring(nowEpoch))
end)
end
local function safeJoinServer(targetPlaceId, targetJobId, reasonLabel, isBossPriority, metaInfo, isSkHdBoss, relaxedVisitedCd)
local lp = game.Players.LocalPlayer
if not lp then getgenv()._LastHopDebugReason = "no_localplayer" return false end
if getgenv()._UserHopPaused == true then getgenv()._LastHopDebugReason = "user_hop_paused" return false end
local rawPid = tonumber(targetPlaceId) or 6381829480
local pid = (not sea(4) and 6381829480) or rawPid
local jid = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(targetJobId) or tostring(targetJobId or ""):lower()
local originJob = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(game.JobId) or tostring(game.JobId or ""):lower()
if #jid < 32 or not jid:match("^[%x%-]+$") or jid == originJob then
getgenv()._LastHopDebugReason = "invalid_or_same_jobid"
return false
end
local nowMut = tick()
if getgenv()._HandlingErrorPrompt and (nowMut - (getgenv()._HandlingErrorPromptTick or 0)) > 15 then
getgenv()._HandlingErrorPrompt = false
end
if getgenv()._SafeJoinMutex and (nowMut - (getgenv()._SafeJoinMutexTick or 0)) > 15 then
getgenv()._SafeJoinMutex = false
end
if getgenv()._HandlingErrorPrompt or getgenv()._SafeJoinMutex then
getgenv()._LastHopDebugReason = getgenv()._HandlingErrorPrompt and "handling_error_prompt" or "safe_join_mutex"
return false
end
local isTier0Hydra = (reasonLabel == "Tier0HydraChest" or tostring(reasonLabel or ""):find("HydraChest", 1, true) ~= nil)
local isEvacJoin = (reasonLabel == "PostLootEmptyEvac")
local isHydraChestJoin = isTier0Hydra or (tostring(reasonLabel or ""):find("Chest", 1, true) ~= nil)
local isCrossSeaReturn = (reasonLabel == "ReturnSea2" or reasonLabel == "ReturnSea2Paginated") and (not sea(2))
if not isCrossSeaReturn then
local maxCapPreJ = math.max(1, tonumber(Settings and Settings.maxLocalTabsPerBoss) or 1)
local myRankPreJ = (ApiClient and type(ApiClient.GetMySeatedServerRank) == "function" and ApiClient:GetMySeatedServerRank(game.JobId, false)) or 1
local allowDupPreJ = (getgenv()._BootLandedBlacklisted == true) or (getgenv()._LandedTooEarlyDrift == true) or (myRankPreJ > maxCapPreJ)
local allowPreemptPreJ = isTier0Hydra or (reasonLabel == "HunterLiveBoss") or (reasonLabel == "HunterImminent90") or (reasonLabel == "HunterPriority120s") or (reasonLabel == "BossPriorityHop") or (reasonLabel == "Boss90sHop") or (reasonLabel == "HunterBossChest")
if type(getgenv()._IsBossScanOrSpawnHoldActive) == "function" and getgenv()._IsBossScanOrSpawnHoldActive(allowDupPreJ, allowPreemptPreJ) then
getgenv()._LastHopDebugReason = "boss_scan_or_spawn_hold"
return false
end
end
local lastChestFloorPreJ = math.max(tonumber(getgenv()._LastChestRewardTick) or 0, tonumber(getgenv()._LastChestConfirmedTick) or 0)
if lastChestFloorPreJ > 0 and (tick() - lastChestFloorPreJ) < 2.0 then
getgenv()._LastHopDebugReason = "post_chest_item_settle_2s"
return false
end
local crossRem = getCrossServerHopRemaining()
if crossRem > 0 then
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, tick() + crossRem)
getgenv()._LastHopDebugReason = "cross_server_hop_rem"
return false
end
local hasOpenErrorModal = false
pcall(function()
local cg = game:GetService("CoreGui")
local po = cg:FindFirstChild("RobloxPromptGui") and cg.RobloxPromptGui:FindFirstChild("promptOverlay")
local ep = po and po:FindFirstChild("ErrorPrompt")
if ep and (not ep:IsA("GuiObject") or ep.Visible) then
local modalAge = tick() - (getgenv()._HandlingErrorPromptTick or 0)
if not getgenv()._HandlingErrorPrompt and modalAge >= 8 then
pcall(function() game:GetService("GuiService"):ClearError() end)
else
hasOpenErrorModal = true
end
end
end)
if hasOpenErrorModal then
getgenv()._LastHopDebugReason = "open_error_modal"
return false
end
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(1)
end
local isRelaxedAnyEvac = isEvacJoin and (relaxedVisitedCd == 0)
local reqCd = isRelaxedAnyEvac and 0 or (isEvacJoin and 180 or ((tonumber(relaxedVisitedCd) and tonumber(relaxedVisitedCd) >= 1800) and tonumber(relaxedVisitedCd) or (isBossPriority and 2700 or 3600)))
local maxLocalCap = isBossPriority and math.max(1, tonumber(Settings and Settings.maxLocalTabsPerBoss) or 1) or 1
local myUidJoin = tonumber(lp and lp.UserId) or 0
local claimMode = isBossPriority and "boss" or "scout"
local failedCd = getgenv()._FailedServersCooldown or {}
if failedCd[jid] and tick() < failedCd[jid] then
getgenv()._LastHopDebugReason = "failed_cooldown"
return false
end
if (not isRelaxedAnyEvac) and ApiClient and type(ApiClient.GetSharedFailedServers) == "function" then
local sharedFailMap = ApiClient:GetSharedFailedServers(false)
if type(sharedFailMap) == "table" and sharedFailMap[jid] then
getgenv()._LastHopDebugReason = "shared_failed_cooldown"
return false
end
end
if isHydraChestJoin and ApiClient and type(ApiClient.HasAccountLootedHydraChest) == "function" and ApiClient:HasAccountLootedHydraChest(jid) then
getgenv()._LastHopDebugReason = "hydra_chest_account_done"
return false
end
if (not isRelaxedAnyEvac) and ApiClient and type(ApiClient.IsServerVisited) == "function" then
local visitedCheck = ApiClient:IsServerVisited(jid, reqCd, isBossPriority == true, isBossPriority == true, isTier0Hydra)
if visitedCheck then
getgenv()._LastHopDebugReason = "visited_2700s"
return false
end
end
if (not isTier0Hydra) and (not isRelaxedAnyEvac) and ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" then
local occPre = ApiClient:GetLocalServerOccupancy(false)
local occCntPre = (type(occPre) == "table" and type(occPre.counts) == "table" and tonumber(occPre.counts[jid])) or 0
if occCntPre >= maxLocalCap then
getgenv()._LastHopDebugReason = "occupied_or_claimed_local"
return false
end
end
local lastChestLootFloor = math.max(tonumber(getgenv()._LastChestRewardTick) or 0, tonumber(getgenv()._LastChestConfirmedTick) or 0)
if lastChestLootFloor > 0 and (tick() - lastChestLootFloor) < 2.0 then
getgenv()._LastHopDebugReason = "post_chest_item_settle_2s"
return false
end
if isTeleportLocked() or (tick() - (getgenv()._TeleportInvokeLockTick or 0)) < 0.5 or tick() < (getgenv()._NextAllowedTeleportTick or 0) then
getgenv()._LastHopDebugReason = "tp_locked_or_cooldown"
return false
end
local prevInvokeLock = getgenv()._TeleportInvokeLockTick or 0
local prevNextAllowed = getgenv()._NextAllowedTeleportTick or 0
getgenv()._SafeJoinMutexSeq = (getgenv()._SafeJoinMutexSeq or 0) + 1
local mySafeJoinSeq = getgenv()._SafeJoinMutexSeq
getgenv()._SafeJoinMutex = true
getgenv()._SafeJoinMutexTick = tick()
local joinedOk = false
local okRun, runErr = pcall(function()
getgenv()._TeleportInvokeLockTick = tick()
getgenv()._TeleportAttemptSeq = (getgenv()._TeleportAttemptSeq or 0) + 1
local mySeq = getgenv()._TeleportAttemptSeq
getgenv()._IsTeleporting = true
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._LastTeleportTick = tick()
getgenv()._NextAllowedTeleportTick = tick() + 0.5
getgenv()._LastAttemptedJobId = jid
getgenv()._HopSlotOffset = (getgenv()._HopSlotOffset or 0) + 1
getgenv()._LastHopDebugReason = "joining_" .. jid:sub(1, 8)
if type(getgenv()._PruneFailedServersCooldown) == "function" then
getgenv()._PruneFailedServersCooldown(false)
end
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
local prePoolCand = nil
if getgenv()._CachedPriorityBossResult and ApiClient:NormalizeJobId(getgenv()._CachedPriorityBossResult.jobId) == jid then
prePoolCand = getgenv()._CachedPriorityBossResult
getgenv()._CachedPriorityBossResult = nil
end
if type(getgenv()._RankedPriorityBossPool) == "table" then
for i = #getgenv()._RankedPriorityBossPool, 1, -1 do
local item = getgenv()._RankedPriorityBossPool[i]
if item and ApiClient:NormalizeJobId(item.jobId) == jid then
if not prePoolCand then prePoolCand = item end
table.remove(getgenv()._RankedPriorityBossPool, i)
end
end
end
if ApiClient and type(ApiClient.ClaimJobId) == "function" then
ApiClient:ClaimJobId(jid, claimMode, true)
end
if isTier0Hydra then
getgenv()._LastTier0HydraJobId = jid
end
if type(getgenv()._SetJoinStatusPill) == "function" then
local shortCodeP = jid:gsub("%-", ""):sub(1, 6)
local mStrP = tostring(metaInfo or "")
local rStrP = tostring(reasonLabel or "")
local pNumAll = tonumber(mStrP:match("(%d+)%s*p"))
local pTagAll = pNumAll and string.format(" (%d/12)", pNumAll) or ""
local targetLbl, statusLblTxt = "", "Đang nối" .. pTagAll
if isTier0Hydra then
local mmssP = mStrP:match("(%d%d:%d%d)")
targetLbl = mmssP and string.format("Đảo Hydra Chìm #%s (%s)", shortCodeP, mmssP) or string.format("Đảo Hydra Chìm #%s", shortCodeP)
elseif rStrP:find("Chest", 1, true) then
local bLblC = mStrP:find("Hydra", 1, true) and "Hydra" or "Sea King"
targetLbl = string.format("Rương Boss %s #%s", bLblC, shortCodeP)
elseif isEvacJoin then
local pTagE = pNumAll and string.format("%d/12", pNumAll) or "Trống"
targetLbl = string.format("Server Trống Nhường Chỗ #%s (%s)", shortCodeP, pTagE)
statusLblTxt = "Thoát phòng"
elseif isBossPriority then
local isHdLbl = mStrP:find("Hydra", 1, true) ~= nil
local bFull = isHdLbl and "Hydra" or "Sea King"
local secValP = tonumber(mStrP:match("(%-?%d+)s"))
local tNumB = tonumber(mStrP:match("|%s*T(%d)"))
if rStrP == "HunterLiveBoss" or (secValP ~= nil and secValP <= 0) then
targetLbl = string.format("Boss %s Đang Sống #%s", bFull, shortCodeP)
elseif tNumB == 5 or (isHdLbl and secValP ~= nil and secValP > 300) or ((not isHdLbl) and secValP ~= nil and secValP > 150) then
local mmssE = (secValP and secValP > 0) and string.format(" (%02d:%02d)", math.floor(secValP / 60), secValP % 60) or ""
targetLbl = string.format("Đặt Ghế Đón Sớm %s #%s%s", bFull, shortCodeP, mmssE)
elseif secValP ~= nil and secValP > 0 then
local mmssB = string.format("%02d:%02d", math.floor(secValP / 60), secValP % 60)
targetLbl = string.format("Boss %s Sắp Ra Gần #%s (%s)", bFull, shortCodeP, mmssB)
else
targetLbl = string.format("Boss %s #%s", bFull, shortCodeP)
end
else
targetLbl = string.format("Quét Server Thường #%s%s", shortCodeP, pTagAll)
statusLblTxt = "Tìm boss mới"
end
getgenv()._ActiveHopTargetLabel = targetLbl
getgenv()._ActiveHopStateLabel = statusLblTxt
pcall(getgenv()._SetJoinStatusPill, string.format("Hop: %s | %s", targetLbl, statusLblTxt))
end
print(string.format("[TestHub] ⚡ Đang chuyển server mục tiêu: %s (%s%s)",
jid,
tostring(metaInfo or reasonLabel or "SmartHop"),
isBossPriority and " | BossAPI" or ""))
pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(true) end)
task.wait(0.03 + ((myUidJoin % 5) * 0.0075))
if ApiClient and type(ApiClient.VerifyAndHealClaim) == "function" then
ApiClient:VerifyAndHealClaim(jid, claimMode)
end
task.wait(0.05 + (((myUidJoin + 2) % 5) * 0.0075))
local preTpAbortReason = nil
if (not isRelaxedAnyEvac) and ApiClient and type(ApiClient.GetSharedFailedServers) == "function" then
local sharedFailPost = ApiClient:GetSharedFailedServers(true)
if type(sharedFailPost) == "table" and sharedFailPost[jid] then
preTpAbortReason = "shared_failed_cooldown"
end
end
if not preTpAbortReason and ApiClient then
if type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(1)
end
if isHydraChestJoin and type(ApiClient.HasAccountLootedHydraChest) == "function" and ApiClient:HasAccountLootedHydraChest(jid) then
preTpAbortReason = "hydra_chest_account_done"
elseif (not isRelaxedAnyEvac) and type(ApiClient.IsServerVisited) == "function" and ApiClient:IsServerVisited(jid, reqCd, isBossPriority == true, isBossPriority == true, isTier0Hydra) then
preTpAbortReason = "visited_post_wait"
end
end
if (not isTier0Hydra) and (not isRelaxedAnyEvac) and not preTpAbortReason and ApiClient and type(ApiClient.CheckLocalJoinSlot) == "function" then
local slotAllowed = ApiClient:CheckLocalJoinSlot(jid, isBossPriority == true, maxLocalCap)
if not slotAllowed then
preTpAbortReason = "claim_collision"
end
end
if preTpAbortReason then
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._TeleportInvokeLockTick = prevInvokeLock
getgenv()._NextAllowedTeleportTick = prevNextAllowed
getgenv()._LastHopDebugReason = preTpAbortReason
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
ApiClient:ReleaseClaimedJob(jid, true)
end
joinedOk = false
return
end
if originJob ~= "" and getgenv()._SavedOriginJobThisBoot ~= originJob then
getgenv()._SavedOriginJobThisBoot = originJob
saveTeleportedServers(originJob, true)
end
if originJob ~= "" and ApiClient and type(ApiClient.PushDepartureSnapshotAsync) == "function" then
ApiClient:PushDepartureSnapshotAsync(originJob)
end
if (not isCrossSeaReturn) and getgenv().AutoStoreFruit == true and type(getgenv()._RunFastStoreFruits) == "function" then
pcall(getgenv()._RunFastStoreFruits)
local stWaitT0 = tick()
while getgenv()._IsStoringFruit == true and (tick() - stWaitT0) < 2.0 do
task.wait(0.05)
end
end
if ApiClient and (ApiClient._PendingChestReportInFlight or 0) > 0 then
local chDrainT0 = tick()
while (ApiClient._PendingChestReportInFlight or 0) > 0 and (tick() - chDrainT0) < 0.9 do
task.wait(0.05)
end
end
if isTier0Hydra and type(prePoolCand) == "table" and (tonumber(prePoolCand.sinkAtMs) or 0) > 0 then
local nowMsPostW = (ApiClient and type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local remPostW = ((tonumber(prePoolCand.sinkAtMs) or 0) - nowMsPostW) / 1000
if remPostW < 30 or remPostW > 315 then
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._TeleportInvokeLockTick = prevInvokeLock
getgenv()._NextAllowedTeleportTick = prevNextAllowed
getgenv()._LastHopDebugReason = "hydra_sink_under_30s"
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
ApiClient:ReleaseClaimedJob(jid, true)
end
joinedOk = false
return
end
end
safeQueueOnTeleport(nil, false)
local useRandomFallback769 = ((getgenv()._ConsecutiveTpErrors or 0) >= 3) and ((tick() - (getgenv()._LastTpErrorTick or 0)) <= 120)
if useRandomFallback769 then
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
ApiClient:ReleaseClaimedJob(jid, true)
end
getgenv()._ConsecutiveTpErrors = 0
getgenv()._LastHopDebugReason = "fallback_random_tp_after_769"
if type(getgenv()._SetJoinStatusPill) == "function" then
pcall(getgenv()._SetJoinStatusPill, "> Join Random • 🧭 Scout")
end
elseif isHydraChestJoin and ApiClient and type(ApiClient.SetPendingHydraChestTarget) == "function" then
local pendSinkSec = 0
local mmP, ssP = tostring(metaInfo or ""):match("(%d%d):(%d%d)")
if mmP and ssP then
pendSinkSec = ApiClient:GetNowEpoch() + (tonumber(mmP) or 0) * 60 + (tonumber(ssP) or 0)
end
pcall(function() ApiClient:SetPendingHydraChestTarget(jid, pendSinkSec) end)
end
local mStrI = tostring(metaInfo or "")
local btI = mStrI:find("Hydra", 1, true) and "Hydra" or "Sea King"
local tierI = tonumber(mStrI:match("|%s*T(%d)")) or (isTier0Hydra and 2 or 3)
local expSecI = tonumber(mStrI:match("(%-?%d+)s"))
if expSecI == nil then
local mmI, ssI = mStrI:match("(%d%d):(%d%d)")
if mmI and ssI then
expSecI = (tonumber(mmI) or 0) * 60 + (tonumber(ssI) or 0)
end
end
local expSpawnAtMsI = nil
if not isTier0Hydra then
if type(prePoolCand) == "table" and tonumber(prePoolCand.spawnAtMs) ~= nil and tonumber(prePoolCand.spawnAtMs) > 0 then
expSpawnAtMsI = tonumber(prePoolCand.spawnAtMs)
elseif ApiClient and type(ApiClient._CachedBossQueue) == "table" and type(ApiClient._CachedBossQueue.bosses) == "table" then
for _, qItI in ipairs(ApiClient._CachedBossQueue.bosses) do
if type(qItI) == "table" and ApiClient:NormalizeJobId(qItI.jobId) == jid then
local qSpI = tonumber(qItI.spawnAtMs or qItI.spawnTimestamp or qItI.spawnAtEpoch) or 0
if qSpI > 0 then
expSpawnAtMsI = (qSpI > 1e11) and qSpI or (qSpI * 1000)
end
break
end
end
end
end
if (not useRandomFallback769) and isBossPriority and ApiClient and type(ApiClient.SaveJoinTimingIntent) == "function" then
pcall(function() ApiClient:SaveJoinTimingIntent(jid, btI, tierI, expSecI, isTier0Hydra, expSpawnAtMsI) end)
end
local isSniperTarget = (not useRandomFallback769) and (isBossPriority == true or isTier0Hydra == true)
local function startFullSniperDriver(initialSyncErrKind)
local nowMsInit = (ApiClient and type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local snpSinkAtMs, snpHasExact, snpSpawnAtMs, snpHasHb = 0, false, 0, false
if isTier0Hydra then
if type(prePoolCand) == "table" and tonumber(prePoolCand.sinkAtMs) ~= nil and tonumber(prePoolCand.sinkAtMs) > 0 then
snpSinkAtMs = tonumber(prePoolCand.sinkAtMs)
snpHasExact = (prePoolCand.hasExactSinkClock == true)
elseif ApiClient and type(ApiClient._HydraFloatingChestsCache) == "table" and type(ApiClient._HydraFloatingChestsCache.floating) == "table" then
for _, fS in ipairs(ApiClient._HydraFloatingChestsCache.floating) do
if type(fS) == "table" and ApiClient:NormalizeJobId(fS.jobId) == jid then
local sRawS = tonumber(fS.sinkAt) or 0
snpSinkAtMs = (sRawS > 0 and sRawS < 1e11) and (sRawS * 1000) or sRawS
snpHasExact = (fS.hasExactSinkClock == true)
break
end
end
end
if snpSinkAtMs <= 0 and expSecI ~= nil and expSecI > 0 then
snpSinkAtMs = nowMsInit + expSecI * 1000
end
else
if type(prePoolCand) == "table" then
local elS = math.max(0, tick() - (tonumber(prePoolCand.scoredAt) or tick()))
snpSpawnAtMs = nowMsInit + ((tonumber(prePoolCand.secLeft) or 0) - elS) * 1000
snpHasHb = (prePoolCand.hasRecentBotHeartbeat == true)
end
if snpSpawnAtMs <= 0 then
snpSpawnAtMs = nowMsInit + (tonumber(expSecI) or 0) * 1000
end
end
local isAliveSnp = (type(prePoolCand) == "table" and prePoolCand.isActiveBoss == true) or (reasonLabel == "HunterLiveBoss") or (expSecI ~= nil and expSecI <= 0)
local snpMode = isTier0Hydra and "hydra_island" or (isAliveSnp and "alive_unleashed" or "countdown_boss")
local snp = {
active = true,
jobId = jid,
placeId = pid,
originJob = originJob,
mode = snpMode,
bossType = btI,
tier = tierI,
isTier0Hydra = (isTier0Hydra == true),
isHydra = (btI == "Hydra"),
claimMode = claimMode,
sinkAtMs = snpSinkAtMs,
hasExactSinkClock = snpHasExact,
spawnAtMs = snpSpawnAtMs,
hasRecentBotHeartbeat = snpHasHb,
attempt = 1,
fullFails = 0,
floodFails = 0,
startedTick = tick(),
lastResult = initialSyncErrKind,
lastResultTick = initialSyncErrKind and tick() or 0,
lastAttemptTick = tick(),
bootGen = _myBootGen
}
getgenv()._FullSniperState = snp
local mySniperGen = _myBootGen
task.spawn(function()
local function abortSniper(reason, addShortCd)
snp.active = false
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._LastHopDebugReason = reason
if addShortCd then
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[jid] = math.max(getgenv()._FailedServersCooldown[jid] or 0, tick() + 30)
end
if type(getgenv()._SetJoinStatusPill) == "function" then
pcall(getgenv()._SetJoinStatusPill, "")
end
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
pcall(function() ApiClient:ReleaseClaimedJob(jid, true) end)
end
end
local okSnpDrv, errSnpDrv = pcall(function()
local function checkAbortNow()
if getgenv()._TestHubBootGen ~= mySniperGen or snp.active ~= true then
return true
end
if ApiClient:NormalizeJobId(game.JobId) ~= originJob then
snp.active = false
return true
end
if snp.lastResult == "Abort" then
abortSniper("sniper_aborted", false)
return true
end
if getgenv()._UserHopPaused == true then
abortSniper("user_hop_paused", false)
return true
end
if (tick() - (tonumber(snp.startedTick) or 0)) >= 45.0 then
abortSniper("sniper_hard_45s_cap", true)
return true
end
if (tick() - (tonumber(snp.lastAttemptTick) or 0)) >= 28.0 then
abortSniper("sniper_attempt_timeout", true)
return true
end
if not (getgenv().SeaKinghop or getgenv().AutoHop or getgenv().AutoHydra or (Settings and Settings.AutoHop)) then
abortSniper("sniper_hop_off", false)
return true
end
local localBusy = isBossFightOrTransitionActive()
or (type(getBossRoot) == "function" and getBossRoot() ~= nil)
or (type(getgenv()._IsSeaMonsterHoldActive) == "function" and getgenv()._IsSeaMonsterHoldActive())
if localBusy then
abortSniper("sniper_local_boss_hold", false)
return true
end
return false
end
while snp.active == true and getgenv()._TestHubBootGen == mySniperGen do
if checkAbortNow() then return end
if snp.lastResult == "GameFull" or snp.lastResult == "Flooded" then
if snp.lastResult == "GameFull" then
snp.fullFails = (tonumber(snp.fullFails) or 0) + 1
if snp.fullFails >= 3 then
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
local skipDurSnp = (snp.isTier0Hydra or (tonumber(snp.tier) or 5) <= 2) and 35 or 45
getgenv()._FailedServersCooldown[jid] = math.max(getgenv()._FailedServersCooldown[jid] or 0, tick() + skipDurSnp)
abortSniper("sniper_3_full_skip", false)
return
end
elseif snp.lastResult == "Flooded" then
snp.floodFails = (tonumber(snp.floodFails) or 0) + 1
if snp.floodFails >= 2 then
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, tick() + 15)
abortSniper("sniper_flooded_abort", false)
return
end
end
if type(getgenv()._RankedPriorityBossPool) == "table" then
local nowPreS = tick()
local nowMsPreS = (ApiClient and type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local failPreS = getgenv()._FailedServersCooldown or {}
for _, pCandS in ipairs(getgenv()._RankedPriorityBossPool) do
if type(pCandS) == "table" and pCandS.jobId then
local pJidS = ApiClient:NormalizeJobId(pCandS.jobId)
local pCntS = tonumber(pCandS.playerCount) or 99
local pTierS = tonumber(pCandS.tier) or 5
local isOpenHydraPre = false
if pTierS == 1 and pCntS <= 9 then
local sAtPreS = tonumber(pCandS.sinkAtMs) or 0
local remPreS = (sAtPreS > 0) and ((sAtPreS - nowMsPreS) / 1000) or ((tonumber(pCandS.sinkSec) or 0) - math.max(0, nowPreS - (tonumber(pCandS.scoredAt) or nowPreS)))
isOpenHydraPre = (remPreS >= 30 and remPreS <= 380)
end
local isOpenBossPre = (pTierS < (tonumber(snp.tier) or 5) and pTierS > 1 and pCntS <= 10)
if pJidS ~= "" and pJidS ~= jid and pJidS ~= originJob
and (isOpenHydraPre or isOpenBossPre)
and not (failPreS[pJidS] and nowPreS < failPreS[pJidS]) then
if snp.lastResult == "GameFull" then
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[jid] = math.max(getgenv()._FailedServersCooldown[jid] or 0, tick() + 35)
end
abortSniper("sniper_preempt_open_room", false)
return
end
end
end
end
local spacing = (snp.lastResult == "Flooded") and 3.5 or 0.5
if type(getgenv()._SetJoinStatusPill) == "function" then
local snpKind
if snp.mode == "hydra_island" then
snpKind = "Đảo Hydra Chìm"
elseif snp.mode == "alive_unleashed" then
snpKind = snp.isHydra and "Boss Hydra Đang Sống" or "Boss Sea King Đang Sống"
elseif tonumber(snp.tier) == 5 then
snpKind = snp.isHydra and "Đặt Ghế Đón Sớm Hydra" or "Đặt Ghế Đón Sớm Sea King"
else
snpKind = snp.isHydra and "Boss Hydra Sắp Ra Gần" or "Boss Sea King Sắp Ra Gần"
end
local snpCode6 = tostring(jid or ""):gsub("%-", ""):sub(1, 6)
local snpTag = string.format("%s #%s", snpKind, snpCode6)
local snpStat = string.format("Thử #%d/3 (Đầy 12/12 • %.1fs)", math.min(3, (tonumber(snp.fullFails) or 1)), spacing)
getgenv()._ActiveHopTargetLabel = snpTag
getgenv()._ActiveHopStateLabel = snpStat
pcall(getgenv()._SetJoinStatusPill, string.format("Hop: %s | %s", snpTag, snpStat))
end
local nowMsChk = (ApiClient and type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
if snp.mode == "hydra_island" then
local minS = snp.hasExactSinkClock and 30 or 40
if snp.sinkAtMs > 0 then
local remLoc = (snp.sinkAtMs - nowMsChk) / 1000
if remLoc < minS or remLoc > 380 then
abortSniper("sniper_island_expired", true)
return
end
end
elseif snp.mode == "alive_unleashed" then
local minA = snp.isHydra and (snp.hasRecentBotHeartbeat and -55 or -40) or (snp.hasRecentBotHeartbeat and -35 or -25)
if snp.spawnAtMs > 0 then
local liveLoc = (snp.spawnAtMs - nowMsChk) / 1000
if liveLoc < minA or liveLoc > 10 then
abortSniper("sniper_boss_ended", true)
return
end
end
elseif snp.mode == "countdown_boss" then
if snp.spawnAtMs > 0 then
local liveLocC = (snp.spawnAtMs - nowMsChk) / 1000
if liveLocC < -45 or liveLocC > (snp.isHydra and 250 or 200) then
abortSniper("sniper_boss_ended", true)
return
end
end
end
if (tonumber(snp.attempt) or 1) % 2 == 0 and ApiClient then
if snp.mode == "hydra_island" and type(ApiClient.GetHydraFloatingChests) == "function" then
local okFl, flList = pcall(ApiClient.GetHydraFloatingChests, ApiClient, true)
if okFl and type(flList) == "table" then
local foundFl = nil
for _, itF in ipairs(flList) do
if type(itF) == "table" and ApiClient:NormalizeJobId(itF.jobId) == jid then
foundFl = itF
break
end
end
if (not foundFl) or tostring(foundFl.status or "floating"):lower() == "sunk" then
abortSniper("sniper_island_expired", true)
return
end
local nowMsRe = ApiClient:GetNowEpochMs()
local sRawRe = tonumber(foundFl.sinkAt) or 0
local sMsRe = (sRawRe > 0 and sRawRe < 1e11) and (sRawRe * 1000) or sRawRe
local remRe = (sMsRe > 0) and ((sMsRe - nowMsRe) / 1000) or (tonumber(foundFl.secondsUntilSink or foundFl.sinkSeconds) or 0)
local exRe = (foundFl.hasExactSinkClock == true)
local minRe = exRe and 30 or 40
if remRe < minRe or remRe > 315 then
abortSniper("sniper_island_expired", true)
return
end
if sMsRe > 0 then snp.sinkAtMs = sMsRe end
snp.hasExactSinkClock = exRe
end
elseif (snp.mode == "alive_unleashed" or snp.mode == "countdown_boss") and type(ApiClient.GetBossQueue) == "function" then
local okCallQ, okQ, qRes = pcall(ApiClient.GetBossQueue, ApiClient, true)
if okCallQ and okQ and type(qRes) == "table" then
if type(qRes.rejectedJobs) == "table" and qRes.rejectedJobs[jid] == "dead" then
abortSniper("sniper_boss_ended", true)
return
end
local foundB = nil
local bList = qRes.bosses or {}
for _, itB in ipairs(bList) do
if type(itB) == "table" and ApiClient:NormalizeJobId(itB.jobId) == jid then
foundB = itB
break
end
end
if not foundB then
abortSniper("sniper_boss_ended", true)
return
end
local nowMsReB = ApiClient:GetNowEpochMs()
local spMsReB = tonumber(foundB.spawnAtMs) or 0
if spMsReB <= 0 then
local rawSpB = tonumber(foundB.spawnTimestamp or foundB.spawnAtEpoch) or 0
spMsReB = (rawSpB > 1e11) and rawSpB or (rawSpB * 1000)
end
local adjReB = (spMsReB > 0) and ((spMsReB - nowMsReB) / 1000) or (tonumber(foundB.secondsLeft) or 0)
if snp.mode == "alive_unleashed" then
local minReB = snp.isHydra and (snp.hasRecentBotHeartbeat and -55 or -40) or (snp.hasRecentBotHeartbeat and -35 or -25)
if adjReB > 10 or adjReB < minReB then
abortSniper("sniper_boss_ended", true)
return
end
else
if adjReB < -45 or adjReB > (snp.isHydra and 250 or 200) then
abortSniper("sniper_boss_ended", true)
return
end
end
if spMsReB > 0 then snp.spawnAtMs = spMsReB end
end
end
end
while (tick() - math.max(tonumber(snp.lastAttemptTick) or 0, tonumber(snp.lastResultTick) or 0)) < spacing do
task.wait(0.10)
if checkAbortNow() then return end
end
pcall(function() game:GetService("GuiService"):ClearError() end)
pcall(safeQueueOnTeleport, nil, false)
local nowMsFire = (ApiClient and type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local freshExpSec = (snp.mode == "hydra_island")
and ((snp.sinkAtMs > 0) and math.floor((snp.sinkAtMs - nowMsFire) / 1000 + 0.5) or expSecI)
or ((snp.mode == "countdown_boss" and snp.spawnAtMs > 0) and math.floor((snp.spawnAtMs - nowMsFire) / 1000 + 0.5) or 0)
if ApiClient and type(ApiClient.SaveJoinTimingIntent) == "function" then
local expSpMsRetry = (not snp.isTier0Hydra and tonumber(snp.spawnAtMs) and snp.spawnAtMs > 0) and snp.spawnAtMs or nil
pcall(function() ApiClient:SaveJoinTimingIntent(jid, snp.bossType, snp.tier, freshExpSec, snp.isTier0Hydra, expSpMsRetry) end)
end
if ((tonumber(snp.attempt) or 1) % 12 == 0) and ApiClient and type(ApiClient.ClaimJobId) == "function" then
ApiClient:ClaimJobId(jid, snp.claimMode, false)
end
snp.attempt = (tonumber(snp.attempt) or 1) + 1
snp.lastResult = nil
snp.lastAttemptTick = tick()
getgenv()._IsTeleporting = true
getgenv()._LastTeleportTick = tick()
getgenv()._TeleportAttemptSeq = (getgenv()._TeleportAttemptSeq or 0) + 1
getgenv()._LastAttemptedJobId = jid
local okR, errR = pcall(function()
TeleportService:TeleportToPlaceInstance(pid, jid, lp)
end)
if not okR then
local errRLow = tostring(errR):lower()
if errRLow:find("771", 1, true) ~= nil or errRLow:find("256", 1, true) ~= nil then
if ApiClient and type(ApiClient.PurgeDeadServerAsync) == "function" then
ApiClient:PurgeDeadServerAsync(jid, errRLow:find("256", 1, true) and 256 or 771)
end
abortSniper("sniper_dead_771_256", false)
return
elseif errRLow:find("full", 1, true) ~= nil then
snp.lastResult = "GameFull"
snp.lastResultTick = tick()
getgenv()._IsTeleporting = false
elseif errRLow:find("flood", 1, true) ~= nil then
snp.lastResult = "Flooded"
snp.lastResultTick = tick()
getgenv()._IsTeleporting = false
else
abortSniper("sniper_tp_pcall_err", true)
return
end
end
end
task.wait(0.10)
end
end)
if not okSnpDrv then
getgenv()._LastLoopError = { loop = "FullSniperDriver", err = tostring(errSnpDrv), t = tick() }
if snp.active then
abortSniper("sniper_exception", false)
end
end
end)
end
local ok, err = pcall(function()
if useRandomFallback769 then
TeleportService:Teleport(pid, lp)
else
TeleportService:TeleportToPlaceInstance(pid, jid, lp)
end
end)
if not ok then
local errStrLow = tostring(err):lower()
local isSync771 = (errStrLow:find("771", 1, true) ~= nil)
local isSync256 = (errStrLow:find("256", 1, true) ~= nil)
if (isSync771 or isSync256) and ApiClient and type(ApiClient.PurgeDeadServerAsync) == "function" then
ApiClient:PurgeDeadServerAsync(jid, isSync256 and 256 or 771)
end
local isSyncFull = (errStrLow:find("full", 1, true) ~= nil)
local isSyncFlood = (errStrLow:find("flood", 1, true) ~= nil)
if isSniperTarget and (isSyncFull or isSyncFlood) then
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
startFullSniperDriver(isSyncFull and "GameFull" or "Flooded")
joinedOk = true
return
end
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
warn(string.format("[TestHub Join] ⚠️ Lỗi Join %s (%s): %s", jid:sub(1, 8), tostring(reasonLabel or "Auto"), tostring(err)))
local isSkipErrPersist = isSyncFlood
or (errStrLow:find("isteleporting", 1, true) ~= nil)
or (errStrLow:find("previous teleport", 1, true) ~= nil)
local isPermErr = isSyncFull
or (errStrLow:find("restricted", 1, true) ~= nil)
or (errStrLow:find("unauthorized", 1, true) ~= nil)
or (errStrLow:find("ended", 1, true) ~= nil)
or (errStrLow:find("closed", 1, true) ~= nil)
or (errStrLow:find("shutdown", 1, true) ~= nil)
or (errStrLow:find("not found", 1, true) ~= nil)
or (errStrLow:find("invalid", 1, true) ~= nil)
if not isSkipErrPersist then
local syncCd = (isSync771 or isSync256) and 1800 or 25
getgenv()._FailedServersCooldown[jid] = math.max(getgenv()._FailedServersCooldown[jid] or 0, tick() + syncCd)
end
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._TeleportInvokeLockTick = tick()
getgenv()._NextAllowedTeleportTick = tick() + 1.0
getgenv()._LastHopDebugReason = "tp_pcall_err"
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
ApiClient:ReleaseClaimedJob(jid, true)
end
joinedOk = false
return
end
getgenv()._ConsecutiveTpErrors = 0
markCrossServerHopNow()
if isSniperTarget then
startFullSniperDriver(nil)
end
task.delay(28.0, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local snpW = getgenv()._FullSniperState
if type(snpW) == "table" and snpW.active == true and snpW.jobId == jid then
return
end
if getgenv()._TeleportAttemptSeq == mySeq and getgenv()._IsTeleporting and ApiClient:NormalizeJobId(game.JobId) == originJob then
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
warn(string.format("[TestHub Join] ⏱️ Watchdog 28.0s: Treo khi join %s (%s) -> Mở khóa an toàn sau 5s!", jid:sub(1, 8), tostring(reasonLabel or "Auto")))
if type(getgenv()._PruneFailedServersCooldown) == "function" then
getgenv()._PruneFailedServersCooldown(false)
end
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[jid] = math.max(getgenv()._FailedServersCooldown[jid] or 0, tick() + 25)
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._TeleportInvokeLockTick = tick()
getgenv()._NextAllowedTeleportTick = tick() + 1.0
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
ApiClient:ReleaseClaimedJob(jid, true)
end
end
end)
joinedOk = true
end)
if getgenv()._SafeJoinMutexSeq == mySafeJoinSeq then
getgenv()._SafeJoinMutex = false
end
if not okRun then
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
warn("[TestHub Join] ⚠️ Exception trong safeJoinServer: " .. tostring(runErr))
if getgenv()._SafeJoinMutexSeq == mySafeJoinSeq then
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
end
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
pcall(function() ApiClient:ReleaseClaimedJob(jid, true) end)
end
getgenv()._LastHopDebugReason = "safe_join_exception"
return false
end
return joinedOk
end
local function Teleport(opts)
local isManualHop = (type(opts) == "table" and opts.isManual == true)
local allowFallback = (type(opts) == "table" and opts.allowFallback == true)
if (not isManualHop) and getgenv()._UserHopPaused == true then
getgenv()._LastHopDebugReason = "user_hop_paused"
return false
end
if not isManualHop then
local isSmHoldT = (type(getgenv()._IsSeaMonsterHoldActive) == "function" and getgenv()._IsSeaMonsterHoldActive()) or false
local hasLiveOrTransT = (type(getBossRoot) == "function" and getBossRoot() ~= nil) or isBossFightOrTransitionActive()
local hasChestsT = (not hasLiveOrTransT) and (getgenv()._ChestReadyTimedOut ~= true) and (type(getSeaBossChests) == "function" and #getSeaBossChests() > 0 or false)
local smTxtT = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
local smSecT = (type(smTxtT) == "string" and type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(smTxtT) or nil
local isSmUnlT = (type(smTxtT) == "string" and type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smTxtT) and (not isSeaMonsterClearedInServer())) or false
local isIdleCountdownT = (not isSmUnlT) and isSmHoldT and (smSecT ~= nil and smSecT > 45)
local maxCapT = isSmHoldT and math.max(1, tonumber(Settings and Settings.maxLocalTabsPerBoss) or 1) or 1
local myRankT = (ApiClient and type(ApiClient.GetMySeatedServerRank) == "function" and ApiClient:GetMySeatedServerRank(game.JobId, false)) or 1
local dwellT = tick() - (getgenv()._ServerEntryTick or tick())
local bootOrDupBypassT = isIdleCountdownT and (dwellT >= 5.0) and (not hasLiveOrTransT) and (not hasChestsT) and (not getgenv()._IsLootingChests) and ((getgenv()._BootLandedBlacklisted == true) or (getgenv()._LandedTooEarlyDrift == true) or (myRankT > maxCapT))
if (type(getgenv()._IsBossScanOrSpawnHoldActive) == "function" and getgenv()._IsBossScanOrSpawnHoldActive(bootOrDupBypassT)) or hasLiveOrTransT or (isSmHoldT and not bootOrDupBypassT) then
getgenv()._LastHopDebugReason = "boss_fight_hard_lock"
return false
end
end
local nowMut = tick()
if getgenv()._TeleportEnteringMutex and (nowMut - (getgenv()._TeleportEnteringMutexTick or 0)) > 15 then
getgenv()._TeleportEnteringMutex = false
end
if getgenv()._SafeJoinMutex and (nowMut - (getgenv()._SafeJoinMutexTick or 0)) > 15 then
getgenv()._SafeJoinMutex = false
end
if getgenv()._HandlingErrorPrompt and (nowMut - (getgenv()._HandlingErrorPromptTick or 0)) > 15 then
getgenv()._HandlingErrorPrompt = false
end
local snpChkT = getgenv()._FullSniperState
if type(snpChkT) == "table" and snpChkT.active == true then
if snpChkT.bootGen ~= _myBootGen or (nowMut - (tonumber(snpChkT.lastAttemptTick) or 0)) >= 35 then
snpChkT.active = false
getgenv()._FullSniperState = nil
else
getgenv()._LastHopDebugReason = "full_sniper_active"
return false
end
end
if getgenv()._IsLootingChests or getgenv()._TeleportEnteringMutex or getgenv()._SafeJoinMutex then
getgenv()._LastHopDebugReason = getgenv()._IsLootingChests and "looting" or "entering_or_safe_mutex"
return false
end
if not isManualHop then
local entryDwell = tick() - (getgenv()._ServerEntryTick or tick())
local reqEntryDwell = (type(getAdaptiveSafeDwell) == "function" and getAdaptiveSafeDwell()) or 0.5
if entryDwell < reqEntryDwell then
getgenv()._LastHopDebugReason = "entry_dwell_0_5s"
return false
end
if getgenv()._PostBossKillHopReadyTick and tick() < getgenv()._PostBossKillHopReadyTick then
getgenv()._LastHopDebugReason = "post_boss_kill_3s"
return false
end
end
local crossRem = getCrossServerHopRemaining()
if crossRem > 0 then
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, tick() + crossRem)
getgenv()._LastHopDebugReason = "cross_hop_rem"
return false
end
local nowTick = tick()
if isTeleportLocked() or (nowTick - (getgenv()._TeleportInvokeLockTick or 0)) < 0.5 then
getgenv()._LastHopDebugReason = "tp_locked"
return false
end
if nowTick < (getgenv()._NextAllowedTeleportTick or 0) then
getgenv()._LastHopDebugReason = "next_allowed_cd"
return false
end
if not game:IsLoaded() or getgenv()._HandlingErrorPrompt then
getgenv()._LastHopDebugReason = "not_loaded_or_error_prompt"
return false
end
local player = game.Players.LocalPlayer
local _hrpUptime = tick() - (getgenv()._ServerEntryTick or tick())
if not (player and (_hrpUptime >= 25 or (player.Character and player.Character:FindFirstChild("HumanoidRootPart")))) then
getgenv()._LastHopDebugReason = "no_hrp"
return false
end
getgenv()._TeleportEnteringMutexSeq = (getgenv()._TeleportEnteringMutexSeq or 0) + 1
local myEnteringSeq = getgenv()._TeleportEnteringMutexSeq
getgenv()._TeleportEnteringMutex = true
getgenv()._TeleportEnteringMutexTick = tick()
local tpResult = false
local okBody, bodyErr = pcall(function()
local originJob = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(game.JobId) or tostring(game.JobId or ""):lower()
local desiredPlaceId = sea(4) and game.PlaceId or 6381829480
local evacRec = (not isManualHop) and ApiClient and type(ApiClient.GetPostLootEvac) == "function" and ApiClient:GetPostLootEvac() or nil
local needMemEvac = (not isManualHop) and (getgenv()._NeedPostBossEvacJob == originJob)
local forceEvacOpt = (type(opts) == "table" and opts.forcePostBossEvac == true)
if (type(evacRec) == "table" and evacRec.fromJob == originJob) or needMemEvac or forceEvacOpt then
local evacFailsMap = getgenv()._PostLootEvacFailsByJob
if type(evacFailsMap) ~= "table" then
evacFailsMap = {}
getgenv()._PostLootEvacFailsByJob = evacFailsMap
end
local evacFails = tonumber(evacFailsMap[originJob]) or 0
local evacTsVal = (type(evacRec) == "table" and tonumber(evacRec.ts)) or ApiClient:GetNowEpoch()
local evacAge = ApiClient:GetNowEpoch() - evacTsVal
local function executeGuaranteedRandomEvac()
local lastChestFloorEv = math.max(tonumber(getgenv()._LastChestRewardTick) or 0, tonumber(getgenv()._LastChestConfirmedTick) or 0)
if lastChestFloorEv > 0 and (tick() - lastChestFloorEv) < 2.0 then
getgenv()._LastHopDebugReason = "post_chest_item_settle_2s"
return false
end
if originJob ~= "" then
saveTeleportedServers(originJob, true)
end
if originJob ~= "" and ApiClient and type(ApiClient.PushDepartureSnapshotAsync) == "function" then
ApiClient:PushDepartureSnapshotAsync(originJob)
end
if getgenv().AutoStoreFruit == true and type(getgenv()._RunFastStoreFruits) == "function" then
pcall(getgenv()._RunFastStoreFruits)
local stWaitEv = tick()
while getgenv()._IsStoringFruit == true and (tick() - stWaitEv) < 1.5 do
task.wait(0.05)
end
end
safeQueueOnTeleport(nil, false)
getgenv()._TeleportInvokeLockTick = tick()
getgenv()._TeleportAttemptSeq = (getgenv()._TeleportAttemptSeq or 0) + 1
local evSeq = getgenv()._TeleportAttemptSeq
getgenv()._IsTeleporting = true
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._LastTeleportTick = tick()
getgenv()._NextAllowedTeleportTick = tick() + 4.0
getgenv()._LastAttemptedJobId = ""
getgenv()._LastHopDebugReason = "post_boss_evac_random_place"
getgenv()._ConsecutiveTpErrors = 0
markCrossServerHopNow()
pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(true) end)
getgenv()._ActiveHopTargetLabel = "Server Bất Kỳ Không Full"
getgenv()._ActiveHopStateLabel = "Thoát phòng Boss"
if type(getgenv()._SetJoinStatusPill) == "function" then
pcall(getgenv()._SetJoinStatusPill, "Hop: Server Bất Kỳ Không Full | Thoát phòng Boss")
end
local okRandEv = pcall(function()
TeleportService:Teleport(desiredPlaceId, player)
end)
if not okRandEv then
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._NextAllowedTeleportTick = tick() + 1.5
return false
end
task.delay(14.5, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if getgenv()._TeleportAttemptSeq == evSeq and getgenv()._IsTeleporting and ApiClient:NormalizeJobId(game.JobId) == originJob then
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._NextAllowedTeleportTick = tick() + 1.5
end
end)
return true
end
if evacFails >= 2 or evacAge >= 12 then
tpResult = executeGuaranteedRandomEvac()
return
end
if desiredPlaceId == 6381829480 and evacFails == 0 and ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and type(findPriorityBossServer) == "function" then
local exclEv0 = { [originJob] = true }
for evTry = 1, 5 do
local directOpen = findPriorityBossServer(240, (evTry == 1), false, true, exclEv0, false)
if not (type(directOpen) == "table" and directOpen.jobId) then
break
end
local dJid0 = ApiClient:NormalizeJobId(directOpen.jobId)
if #dJid0 < 32 or dJid0 == originJob or exclEv0[dJid0] then
break
end
exclEv0[dJid0] = true
exclEv0[directOpen.jobId] = true
local dP0 = tonumber(directOpen.playerCount) or 99
local dMax0 = tonumber(directOpen.maxPlayers) or 12
local isT1Dir = (directOpen.isIslandChestTier1 == true or directOpen.isHydraChestTier0 == true or (directOpen.tier == 1 and directOpen.isChestHarvest == true))
local maxOpenP0 = (isT1Dir or tonumber(directOpen.tier) == 2) and 11 or 10
if dP0 >= 1 and dP0 <= maxOpenP0 and dP0 < dMax0 then
local dirReason = isT1Dir and "Tier0HydraChest" or (directOpen.isActiveBoss and "HunterLiveBoss" or "BossPriorityHop")
local dirMeta
if isT1Dir then
local nowMsEv0 = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local remSinkEv0 = math.max(0, math.floor((((tonumber(directOpen.sinkAtMs) or 0) > 0 and (((tonumber(directOpen.sinkAtMs) or 0) - nowMsEv0) / 1000) or (tonumber(directOpen.sinkSec) or 0)) + 0.5)))
local mmssEv0 = (remSinkEv0 > 0) and string.format("%02d:%02d", math.floor(remSinkEv0 / 60), remSinkEv0 % 60) or "1c"
dirMeta = string.format("%dp | %s | %s | T1", dP0, tostring(directOpen.bossType or "Hydra"), mmssEv0)
else
dirMeta = string.format("%dp | %s | %ds | T%d", dP0, tostring(directOpen.bossType or "Hydra"), math.floor(tonumber(directOpen.secLeft) or 0), tonumber(directOpen.tier) or 2)
end
if safeJoinServer(directOpen.placeId or desiredPlaceId, directOpen.jobId, dirReason, true, dirMeta, true) then
tpResult = true
return
end
local dbgEv0 = tostring(getgenv()._LastHopDebugReason or "")
if dbgEv0 == "handling_error_prompt" or dbgEv0 == "safe_join_mutex" or dbgEv0 == "cross_server_hop_rem" or dbgEv0 == "open_error_modal" or dbgEv0 == "tp_locked_or_cooldown" or dbgEv0 == "no_localplayer" or dbgEv0 == "boss_scan_or_spawn_hold"
or isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getCrossServerHopRemaining() > 0 then
tpResult = false
return
end
end
end
end
getgenv()._ActiveHopTargetLabel = "Server Bất Kỳ Không Full"
getgenv()._ActiveHopStateLabel = "Đang tìm phòng trống"
if type(getgenv()._SetJoinStatusPill) == "function" then
pcall(getgenv()._SetJoinStatusPill, "Hop: Server Bất Kỳ Không Full | Đang tìm phòng trống")
end
local failedEv = getgenv()._FailedServersCooldown or {}
local sharedEv = (type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
local occEv = (type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
local nowEv = tick()
local seenEv = {}
local seenAnyEv = {}
local b4, b8, b10, bAny = {}, {}, {}, {}
local function collectEvacFrom(srcList)
if type(srcList) ~= "table" then return end
for _, svE in pairs(srcList) do
if type(svE) == "table" then
local jE = ApiClient:NormalizeJobId(svE.JobId or svE.jobId or svE.id)
local pidE = tonumber(svE.PlaceId or svE.placeId) or desiredPlaceId
local pE = tonumber(svE.Playing or svE.playing or svE.PlayerCount or svE.playerCount or svE.GetPlayers or svE.Players) or 99
local maxPE = tonumber(svE.MaxPlayers or svE.maxPlayers) or 12
if #jE >= 32 and jE ~= originJob and pidE == desiredPlaceId
and pE >= 1 and pE < maxPE
and not (failedEv[jE] and nowEv < failedEv[jE]) then
local entryEv = { jobId = jE, placeId = pidE, players = pE }
if not seenAnyEv[jE] then
seenAnyEv[jE] = true
bAny[#bAny + 1] = entryEv
end
if pE <= 10 and not seenEv[jE]
and not sharedEv[jE]
and ((occEv.counts and tonumber(occEv.counts[jE])) or 0) == 0
and not (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[jE] or 0) > 0)
and not (type(ApiClient.IsServerVisited) == "function" and ApiClient:IsServerVisited(jE, 180, false)) then
seenEv[jE] = true
if pE <= 4 then
b4[#b4 + 1] = entryEv
elseif pE <= 8 then
b8[#b8 + 1] = entryEv
else
b10[#b10 + 1] = entryEv
end
end
end
end
end
end
local cGlEv = getgenv()._CachedGetServerLists
if type(cGlEv) == "table" and cGlEv.placeId == desiredPlaceId and (nowEv - (tonumber(cGlEv.tick) or 0)) < 300 then
collectEvacFrom(cGlEv.servers)
end
local cAscEv = getgenv()._LocalEvacAscPool
if type(cAscEv) == "table" and cAscEv.placeId == desiredPlaceId and (nowEv - (tonumber(cAscEv.fetchedAt) or 0)) < 25 then
collectEvacFrom(cAscEv.servers)
end
local cPubEv = getgenv()._LocalRobloxApiPool
if type(cPubEv) == "table" and cPubEv.placeId == desiredPlaceId then
collectEvacFrom(cPubEv.servers)
end
local cPoolEv = ApiClient and ApiClient._CachedPoolServer
if type(cPoolEv) == "table" and cPoolEv.placeId == desiredPlaceId and type(cPoolEv.data) == "table" then
collectEvacFrom(cPoolEv.data.candidates)
if type(cPoolEv.data.server) == "table" then collectEvacFrom({ cPoolEv.data.server }) end
end
if #b4 < 3 and safeIsFile("TestHubSaveKingLegacy/server_lists_cache.json") then
local rawGlEv = safeReadFile("TestHubSaveKingLegacy/server_lists_cache.json")
local okDGl, decGl = pcall(HttpService.JSONDecode, HttpService, rawGlEv or "")
if okDGl and type(decGl) == "table" and tonumber(decGl.placeId) == desiredPlaceId and (ApiClient:GetNowEpoch() - (tonumber(decGl.fetchedAt) or 0)) < 600 then
collectEvacFrom(decGl.servers)
end
end
if #b4 < 3 and desiredPlaceId == game.PlaceId then
pcall(function()
local netM = game.ReplicatedStorage:FindFirstChild("Chest")
and game.ReplicatedStorage.Chest:FindFirstChild("Assets")
and game.ReplicatedStorage.Chest.Assets:FindFirstChild("Modules")
and game.ReplicatedStorage.Chest.Assets.Modules:FindFirstChild("Network")
local rfGl = netM and netM:FindFirstChild("ClientNetwork") and netM.ClientNetwork:FindFirstChild("GetServerLists")
if rfGl then
local resGlEv, doneGlEv = nil, false
task.spawn(function()
pcall(function() resGlEv = rfGl:InvokeServer() end)
doneGlEv = true
end)
local tGlEv0 = tick()
while not doneGlEv and (tick() - tGlEv0) < 1.2 do task.wait(0.05) end
if doneGlEv and type(resGlEv) == "table" then
getgenv()._CachedGetServerLists = { placeId = desiredPlaceId, tick = tick(), servers = resGlEv }
collectEvacFrom(resGlEv)
end
end
end)
end
if #b4 < 3 and tick() >= (getgenv()._RobloxApiBackoffUntil or 0) then
pcall(function()
local reqFnEv = (syn and syn.request) or http_request or request or (http and http.request)
local ascUrlEv = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", desiredPlaceId)
local resAscEv, doneAscEv = nil, false
if type(reqFnEv) == "function" then
task.spawn(function()
local okR, rObj = pcall(reqFnEv, { Url = ascUrlEv, Method = "GET" })
if okR and type(rObj) == "table" then resAscEv = rObj end
doneAscEv = true
end)
local tAsc0 = tick()
while not doneAscEv and (tick() - tAsc0) < 3.5 do task.wait(0.05) end
if doneAscEv and type(resAscEv) == "table" then
local scAsc = tonumber(resAscEv.StatusCode) or 0
if scAsc == 429 then
getgenv()._RobloxApiBackoffUntil = math.max(getgenv()._RobloxApiBackoffUntil or 0, tick() + 30)
elseif scAsc == 200 and type(resAscEv.Body) == "string" then
local okJA, decJA = pcall(HttpService.JSONDecode, HttpService, resAscEv.Body)
if okJA and type(decJA) == "table" and type(decJA.data) == "table" then
getgenv()._LocalEvacAscPool = { placeId = desiredPlaceId, fetchedAt = tick(), servers = decJA.data }
collectEvacFrom(decJA.data)
end
end
end
end
end)
end
local hopRngEv = getgenv()._HopRng
if not hopRngEv then hopRngEv = Random.new(); getgenv()._HopRng = hopRngEv end
local orderedEv = {}
local useRelaxedAnyEv = false
for _, bkt in ipairs({ b4, b8, b10 }) do
local nB = #bkt
if nB > 0 then
local stB = hopRngEv:NextInteger(1, nB)
for kB = 0, nB - 1 do
orderedEv[#orderedEv + 1] = bkt[((stB - 1 + kB) % nB) + 1]
if #orderedEv >= 5 then break end
end
end
if #orderedEv >= 5 then break end
end
if #orderedEv == 0 and #bAny > 0 then
useRelaxedAnyEv = true
table.sort(bAny, function(a, b) return (a.players or 99) < (b.players or 99) end)
local capAny = math.min(#bAny, 15)
local stAny = hopRngEv:NextInteger(1, capAny)
for kA = 0, capAny - 1 do
orderedEv[#orderedEv + 1] = bAny[((stAny - 1 + kA) % capAny) + 1]
if #orderedEv >= 5 then break end
end
end
local transientEvBlock = false
for idxE = 1, #orderedEv do
local candE = orderedEv[idxE]
local evCdArg = useRelaxedAnyEv and 0 or 180
if safeJoinServer(candE.placeId, candE.jobId, "PostLootEmptyEvac", false, string.format("%dp | Evac", candE.players), false, evCdArg) then
tpResult = true
return
end
local dbgEv = tostring(getgenv()._LastHopDebugReason or "")
if dbgEv == "handling_error_prompt" or dbgEv == "safe_join_mutex" or dbgEv == "cross_server_hop_rem" or dbgEv == "open_error_modal" or dbgEv == "tp_locked_or_cooldown" or dbgEv == "no_localplayer" or dbgEv == "boss_scan_or_spawn_hold" then
transientEvBlock = true
tpResult = false
return
end
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getCrossServerHopRemaining() > 0 or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true then
transientEvBlock = true
tpResult = false
return
end
end
if not transientEvBlock then
evacFails = evacFails + 1
evacFailsMap[originJob] = evacFails
tpResult = executeGuaranteedRandomEvac()
return
end
end
local triedP1 = {}
local hasWebApi = (ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "")
if getgenv()._WebApiSweepJobId ~= originJob then
getgenv()._WebApiSweepJobId = originJob
getgenv()._WebApiSweepRounds = 0
getgenv()._WebApiLastSweepTick = 0
end
if desiredPlaceId == 6381829480 and hasWebApi then
local apiLeadTp = math.clamp(tonumber(Settings and Settings.hdJoinLeadTime) or 240, 150, 240)
local allowEarlyTp = true
for _apiTry = 1, 12 do
local prioApi = findPriorityBossServer(apiLeadTp, (_apiTry == 1), false, true, triedP1, allowEarlyTp)
if not (prioApi and prioApi.jobId) then
break
end
local apiJidNorm = ApiClient:NormalizeJobId(prioApi.jobId)
if apiJidNorm == "" or apiJidNorm == originJob or triedP1[apiJidNorm] then
break
end
triedP1[apiJidNorm] = true
triedP1[prioApi.jobId] = true
local isT1Api = (prioApi.isIslandChestTier1 == true or prioApi.isHydraChestTier0 == true or (prioApi.tier == 1 and prioApi.isChestHarvest == true))
if (not isManualHop) and (not isT1Api) and (not prioApi.isChestHarvest) and (not prioApi.isActiveBoss) then
local hasInstantInPoolT = false
if type(getgenv()._RankedPriorityBossPool) == "table" then
for _, pcT in ipairs(getgenv()._RankedPriorityBossPool) do
if type(pcT) == "table" and pcT.jobId and ApiClient:NormalizeJobId(pcT.jobId) ~= originJob then
local ptT = tonumber(pcT.tier) or 5
if ptT == 1 or (ptT == 2 and pcT.isActiveBoss == true) then
hasInstantInPoolT = true
break
end
end
end
end
local avgTpH = (type(ApiClient.GetAvgTeleportLoadSec) == "function" and ApiClient:GetAvgTeleportLoadSec()) or 5.0
local liveSecH = (tonumber(prioApi.secLeft) or 0) - math.max(0, tick() - (tonumber(prioApi.scoredAt) or tick()))
local pCntH = tonumber(prioApi.playerCount) or 99
local lbH = tonumber(prioApi.liveBotCount) or 0
local dcH = tonumber(prioApi.dispatchedCount) or 0
if (not hasInstantInPoolT) and liveSecH > (avgTpH + 10.5) and liveSecH <= 45 and pCntH <= 8 and lbH <= 1 and dcH <= 1 then
local hopAtH = math.floor(avgTpH + 10.0 + 0.5)
local codeH = apiJidNorm:gsub("%-", ""):sub(1, 6)
local holdMsgH = string.format("Chờ Sweet-Spot %s #%s (%ds -> hop ~%ds)", tostring(prioApi.bossType or "Boss"), codeH, math.floor(liveSecH + 0.5), hopAtH)
getgenv()._ActiveHopTargetLabel = string.format("%s #%s", tostring(prioApi.bossType or "Boss"), codeH)
getgenv()._ActiveHopStateLabel = holdMsgH
if type(getgenv()._SetJoinStatusPill) == "function" then
pcall(getgenv()._SetJoinStatusPill, holdMsgH)
end
getgenv()._LastHopDebugReason = "sweet_spot_hold_" .. tostring(math.floor(liveSecH)) .. "s"
tpResult = false
return
end
end
local apiSecStr
if isT1Api then
local nowMsA0 = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local sSecA0 = math.max(0, math.floor((((tonumber(prioApi.sinkAtMs) or 0) > 0 and (((tonumber(prioApi.sinkAtMs) or 0) - nowMsA0) / 1000) or (tonumber(prioApi.sinkSec) or 0)) + 0.5)))
apiSecStr = (sSecA0 > 0) and string.format(" | %02d:%02d", math.floor(sSecA0 / 60), sSecA0 % 60) or (" | " .. tostring(math.max(1, tonumber(prioApi.chestsRemaining) or 1)) .. "c")
elseif prioApi.isChestHarvest then
apiSecStr = " | " .. tostring(math.max(1, tonumber(prioApi.chestsRemaining) or 1)) .. "c"
else
apiSecStr = (prioApi.secLeft ~= nil and (" | " .. tostring(math.floor(tonumber(prioApi.secLeft) or 0)) .. "s")) or ""
end
local apiMeta = string.format("%sp%s%s | T%s",
tostring(prioApi.playerCount or 0),
prioApi.bossType and (" | " .. tostring(prioApi.bossType)) or "",
apiSecStr,
tostring(prioApi.tier or 2))
local apiReason = isT1Api and "Tier0HydraChest"
or (prioApi.isChestHarvest and "BossChestHop" or ((prioApi.tier == 3 and (tonumber(prioApi.secLeft) or 0) > 0) and "Boss90sHop" or "BossPriorityHop"))
local joinedApi = safeJoinServer(prioApi.placeId or desiredPlaceId, prioApi.jobId, apiReason, true, apiMeta, (prioApi.bossType == "Hydra" or prioApi.bossType == "Sea King"))
if joinedApi then
getgenv()._WebApiSweepRounds = 0
tpResult = true
return
end
local dbgA = tostring(getgenv()._LastHopDebugReason or "")
local isLockA = (dbgA == "handling_error_prompt" or dbgA == "safe_join_mutex" or dbgA == "cross_server_hop_rem" or dbgA == "open_error_modal" or dbgA == "tp_locked_or_cooldown" or dbgA == "no_localplayer" or dbgA == "boss_scan_or_spawn_hold" or dbgA == "post_chest_item_settle_2s")
local isSkipA = (dbgA == "shared_failed_cooldown" or dbgA == "visited_2700s" or dbgA == "visited_post_wait" or dbgA == "failed_cooldown" or dbgA == "blacklisted" or dbgA == "claim_collision" or dbgA == "occupied_or_claimed_local" or dbgA == "hydra_chest_account_done" or dbgA == "hydra_sink_under_30s")
if isSkipA and type(getgenv()._RankedPriorityBossPool) == "table" then
for i = #getgenv()._RankedPriorityBossPool, 1, -1 do
local itm = getgenv()._RankedPriorityBossPool[i]
if itm and ApiClient:NormalizeJobId(itm.jobId) == apiJidNorm then
table.remove(getgenv()._RankedPriorityBossPool, i)
end
end
end
if not (isLockA or isSkipA) then
if type(getgenv()._PruneFailedServersCooldown) == "function" then
getgenv()._PruneFailedServersCooldown(false)
end
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[apiJidNorm] = math.max(getgenv()._FailedServersCooldown[apiJidNorm] or 0, tick() + 120)
end
if isLockA or dbgA == "tp_pcall_err" or isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getCrossServerHopRemaining() > 0 or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true then
tpResult = false
return
end
if not isSkipA then
break
end
end
end
if (not isManualHop) and hasWebApi then
local nowSwTp = tick()
local hasCoolingWebApiJob = false
local failSw = getgenv()._FailedServersCooldown or {}
local sharedSw = (type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
local function checkCoolingList(listChk, isHydraFl)
if type(listChk) ~= "table" then return end
local nowMsSw = (type(ApiClient.GetNowEpochMs) == "function" and ApiClient:GetNowEpochMs()) or math.floor(workspace:GetServerTimeNow() * 1000)
for _, itSw in ipairs(listChk) do
if type(itSw) == "table" and itSw.jobId then
local jSw = ApiClient:NormalizeJobId(itSw.jobId)
local expFail = failSw[jSw]
if #jSw >= 32 and jSw ~= originJob and expFail and nowSwTp < expFail and (expFail - nowSwTp) <= 45
and not sharedSw[jSw] then
local entryOkSw = true
if isHydraFl then
local sRawSw = tonumber(itSw.sinkAt) or 0
local sMsSw = (sRawSw > 0 and sRawSw < 1e11) and (sRawSw * 1000) or sRawSw
local remSw = (sMsSw > 0) and ((sMsSw - nowMsSw) / 1000) or (tonumber(itSw.secondsUntilSink or itSw.sinkSeconds) or 0)
if remSw < 30 or remSw > 315 then
entryOkSw = false
end
else
local stSw = tostring(itSw.state or itSw.status or ""):lower()
if stSw == "cleared" or stSw == "cooldown" or stSw == "removed" or stSw == "ended" or stSw == "dead" or stSw == "killed" or stSw == "defeated" then
entryOkSw = false
else
local spRawSw = tonumber(itSw.spawnAtMs) or 0
if spRawSw <= 0 then
local spEpSw = tonumber(itSw.spawnTimestamp or itSw.spawnAtEpoch) or 0
spRawSw = (spEpSw > 1e11) and spEpSw or (spEpSw * 1000)
end
local liveSecSw = (spRawSw > 0) and ((spRawSw - nowMsSw) / 1000) or (tonumber(itSw.secondsLeft or itSw.secondsRemaining) or 999)
local btSwLow = tostring(itSw.bossType or itSw.boss or itSw.name or ""):lower()
local isHdSw = (itSw.isConfirmedHydra == true) or (btSwLow:find("hydra", 1, true) ~= nil)
if liveSecSw < -25 or liveSecSw > (isHdSw and 240 or 190) then
entryOkSw = false
end
end
end
if entryOkSw and ((not isHydraFl) or not (type(ApiClient.HasAccountLootedHydraChest) == "function" and ApiClient:HasAccountLootedHydraChest(jSw, tonumber(itSw.sinkAt), itSw.lootedAccounts))) then
hasCoolingWebApiJob = true
return
end
end
end
end
end
if type(ApiClient._HydraFloatingChestsCache) == "table" then
checkCoolingList(ApiClient._HydraFloatingChestsCache.floating, true)
end
if (not hasCoolingWebApiJob) and type(ApiClient._CachedBossQueue) == "table" then
checkCoolingList(ApiClient._CachedBossQueue.bosses, false)
end
if hasCoolingWebApiJob then
if (nowSwTp - (tonumber(getgenv()._WebApiLastSweepTick) or 0)) >= 0.5 then
getgenv()._WebApiSweepRounds = math.min((tonumber(getgenv()._WebApiSweepRounds) or 0) + 1, 1)
getgenv()._WebApiLastSweepTick = nowSwTp
end
getgenv()._LastHopDebugReason = "web_api_focus_cooling_wait"
tpResult = false
return
end
if (nowSwTp - (tonumber(getgenv()._WebApiLastSweepTick) or 0)) >= 0.5 then
getgenv()._WebApiSweepRounds = (tonumber(getgenv()._WebApiSweepRounds) or 0) + 1
getgenv()._WebApiLastSweepTick = nowSwTp
end
local curRoundsTp = tonumber(getgenv()._WebApiSweepRounds) or 0
local webApiOnly = (type(opts) == "table" and opts.webApiOnly == true)
if webApiOnly or curRoundsTp < 2 then
getgenv()._LastHopDebugReason = "web_api_sweep_" .. tostring(curRoundsTp) .. "_of_2"
tpResult = false
return
end
end
for _p1Try = 1, 5 do
local selectedServer = findValidServer(desiredPlaceId, true, triedP1)
if not (selectedServer and selectedServer.JobId) then
break
end
local selJidNorm = ApiClient:NormalizeJobId(selectedServer.JobId)
if selJidNorm == "" or triedP1[selJidNorm] then
break
end
triedP1[selJidNorm] = true
triedP1[selectedServer.JobId] = true
local isT0Sel = (selectedServer.IsIslandChestTier1 == true or selectedServer.IsHydraChestTier0 == true or (selectedServer.Tier == 1 and selectedServer.IsChestHarvest == true))
local selSecStr
if isT0Sel then
local sSecT0 = math.max(0, math.floor(tonumber(selectedServer.SinkSeconds) or 0))
selSecStr = (sSecT0 > 0) and string.format(" | %02d:%02d", math.floor(sSecT0 / 60), sSecT0 % 60) or (" | " .. tostring(math.max(1, tonumber(selectedServer.ChestsRemaining) or 1)) .. "c")
elseif selectedServer.IsChestHarvest then
selSecStr = " | " .. tostring(math.max(1, tonumber(selectedServer.ChestsRemaining) or 1)) .. "c"
else
selSecStr = (selectedServer.SecondsLeft ~= nil and (" | " .. tostring(math.floor(tonumber(selectedServer.SecondsLeft) or 0)) .. "s")) or ""
end
local selTierStr = (selectedServer.Tier ~= nil and (" | T" .. tostring(selectedServer.Tier))) or ""
local metaStr = string.format("%sp%s%s%s",
tostring(selectedServer.PlayerCount or selectedServer.Playing or 0),
selectedServer.BossType and (" | " .. tostring(selectedServer.BossType)) or "",
selSecStr,
selTierStr)
local hopReason = isT0Sel and "Tier0HydraChest"
or ((selectedServer.IsBossPriority and (selectedServer.IsChestHarvest and "BossChestHop" or ((selectedServer.Tier == 3 and (tonumber(selectedServer.SecondsLeft) or 0) > 0) and "Boss90sHop" or "BossPriorityHop"))) or "SmartHop")
local joined = safeJoinServer(selectedServer.PlaceId or desiredPlaceId, selectedServer.JobId, hopReason, selectedServer.IsBossPriority == true, metaStr, selectedServer.IsSkHdBoss == true)
if joined then
getgenv()._WebApiSweepRounds = 0
if selectedServer.IsBossPriority ~= true then
getgenv()._LastScoutBlindHopTick = tick()
end
tpResult = true
return
end
local dbg = tostring(getgenv()._LastHopDebugReason or "")
local isLockTransient = (dbg == "handling_error_prompt" or dbg == "safe_join_mutex" or dbg == "cross_server_hop_rem" or dbg == "open_error_modal" or dbg == "tp_locked_or_cooldown" or dbg == "no_localplayer" or dbg == "boss_scan_or_spawn_hold" or dbg == "post_chest_item_settle_2s")
local isSkipCandidate = (dbg == "shared_failed_cooldown" or dbg == "visited_2700s" or dbg == "visited_post_wait" or dbg == "failed_cooldown" or dbg == "blacklisted" or dbg == "claim_collision" or dbg == "occupied_or_claimed_local" or dbg == "hydra_chest_account_done" or dbg == "hydra_sink_under_30s")
local isTransient = isLockTransient or isSkipCandidate
if isSkipCandidate and type(getgenv()._RankedPriorityBossPool) == "table" then
for i = #getgenv()._RankedPriorityBossPool, 1, -1 do
local itm = getgenv()._RankedPriorityBossPool[i]
if itm and ApiClient:NormalizeJobId(itm.jobId) == selJidNorm then
table.remove(getgenv()._RankedPriorityBossPool, i)
end
end
end
if not isTransient then
if type(getgenv()._PruneFailedServersCooldown) == "function" then
getgenv()._PruneFailedServersCooldown(false)
end
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[selJidNorm] = math.max(getgenv()._FailedServersCooldown[selJidNorm] or 0, tick() + 120)
end
if isLockTransient or dbg == "tp_pcall_err" or isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getCrossServerHopRemaining() > 0 or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true then
tpResult = false
return
end
if not isSkipCandidate then
break
end
end
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getCrossServerHopRemaining() > 0 or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true then
tpResult = false
return
end
if tick() >= (getgenv()._RobloxApiBackoffUntil or 0) then
local deepCandidates = queryRobloxGamesApi(desiredPlaceId, false, false)
if type(deepCandidates) ~= "table" or #deepCandidates == 0 then
deepCandidates = queryRobloxGamesApi(desiredPlaceId, true, true)
end
if type(deepCandidates) == "table" and #deepCandidates > 0 then
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(1)
end
local sharedDeep = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
local occDeep = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
local failedDeep = getgenv()._FailedServersCooldown or {}
local nowDeep = tick()
local cleanDeep = {}
for i = 1, #deepCandidates do
local picked = deepCandidates[i]
local pNorm = picked and picked.JobId and ApiClient:NormalizeJobId(picked.JobId) or ""
if picked and #pNorm >= 32 and pNorm ~= originJob and not triedP1[pNorm]
and not (failedDeep[pNorm] and nowDeep < failedDeep[pNorm])
and not sharedDeep[pNorm]
and ((occDeep.counts and tonumber(occDeep.counts[pNorm])) or 0) == 0
and not (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[pNorm] or 0) > 0)
and not (ApiClient and type(ApiClient.IsServerVisited) == "function" and ApiClient:IsServerVisited(pNorm, 3600, false)) then
cleanDeep[#cleanDeep + 1] = picked
end
end
if #cleanDeep > 0 then
local hopRngD = getgenv()._HopRng
if not hopRngD then hopRngD = Random.new(); getgenv()._HopRng = hopRngD end
local startDeep = hopRngD:NextInteger(1, #cleanDeep)
local maxDeepTry = math.min(3, #cleanDeep)
for stepD = 0, maxDeepTry - 1 do
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true then
tpResult = false
return
end
local idxD = ((startDeep - 1 + stepD) % #cleanDeep) + 1
local picked = cleanDeep[idxD]
local joinedDeep = safeJoinServer(picked.PlaceId or desiredPlaceId, picked.JobId, "DeepPaginatedHop", false, tostring(picked.PlayerCount or 0) .. " players | Paginated")
if joinedDeep then
getgenv()._WebApiSweepRounds = 0
getgenv()._LastScoutBlindHopTick = tick()
tpResult = true
return
end
local dbg2 = tostring(getgenv()._LastHopDebugReason or "")
if dbg2 == "handling_error_prompt" or dbg2 == "safe_join_mutex" or dbg2 == "cross_server_hop_rem" or dbg2 == "open_error_modal" or dbg2 == "tp_locked_or_cooldown" or dbg2 == "no_localplayer" or dbg2 == "tp_pcall_err" then
tpResult = false
return
end
end
end
end
end
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getCrossServerHopRemaining() > 0 or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true then
tpResult = false
return
end
do
local relaxedPool = {}
local seenRelax = {}
local sharedRel = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
local occRel = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
local failedRel = getgenv()._FailedServersCooldown or {}
local nowRel = tick()
local function collectRelaxed(listSrc)
if type(listSrc) ~= "table" then return end
for _, srvR in pairs(listSrc) do
if type(srvR) == "table" then
local rawRJ = srvR.JobId or srvR.jobId
local rNorm = rawRJ and ApiClient:NormalizeJobId(rawRJ) or ""
local rPid = tonumber(srvR.PlaceId or srvR.placeId) or desiredPlaceId
local rP = tonumber(srvR.PlayerCount or srvR.GetPlayers or srvR.Playing) or 0
local rMax = tonumber(srvR.MaxPlayers or srvR.maxPlayers) or 12
if #rNorm >= 32 and rNorm ~= originJob and rPid == desiredPlaceId and not seenRelax[rNorm] and not triedP1[rNorm]
and rP >= 2 and rP <= 9 and rP < rMax
and not (failedRel[rNorm] and nowRel < failedRel[rNorm])
and not sharedRel[rNorm]
and ((occRel.counts and tonumber(occRel.counts[rNorm])) or 0) == 0
and not (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[rNorm] or 0) > 0)
and not (ApiClient and type(ApiClient.IsServerVisited) == "function" and ApiClient:IsServerVisited(rNorm, 1800, false)) then
seenRelax[rNorm] = true
relaxedPool[#relaxedPool + 1] = { JobId = rawRJ, PlaceId = rPid, PlayerCount = rP }
end
end
end
end
local cGl2b = getgenv()._CachedGetServerLists
if type(cGl2b) == "table" and cGl2b.placeId == desiredPlaceId then
collectRelaxed(cGl2b.servers)
end
local cPub2b = getgenv()._LocalRobloxApiPool
if type(cPub2b) == "table" and cPub2b.placeId == desiredPlaceId then
collectRelaxed(cPub2b.servers)
end
local cPool2b = ApiClient and ApiClient._CachedPoolServer
if type(cPool2b) == "table" and cPool2b.placeId == desiredPlaceId and type(cPool2b.data) == "table" then
if type(cPool2b.data.candidates) == "table" then
collectRelaxed(cPool2b.data.candidates)
end
if type(cPool2b.data.server) == "table" then
collectRelaxed({ cPool2b.data.server })
end
end
if #relaxedPool > 0 then
local hopRngR = getgenv()._HopRng
if not hopRngR then hopRngR = Random.new(); getgenv()._HopRng = hopRngR end
local startRel = hopRngR:NextInteger(1, #relaxedPool)
for stepR = 0, math.min(2, #relaxedPool) - 1 do
local idxR = ((startRel - 1 + stepR) % #relaxedPool) + 1
local pickedR = relaxedPool[idxR]
local joinedRel = safeJoinServer(pickedR.PlaceId, pickedR.JobId, "RelaxedSafeHop", false, tostring(pickedR.PlayerCount or 0) .. "p | Relaxed1800", false, 1800)
if joinedRel then
getgenv()._WebApiSweepRounds = 0
getgenv()._LastScoutBlindHopTick = tick()
tpResult = true
return
end
local dbg2b = tostring(getgenv()._LastHopDebugReason or "")
if dbg2b == "handling_error_prompt" or dbg2b == "safe_join_mutex" or dbg2b == "cross_server_hop_rem" or dbg2b == "open_error_modal" or dbg2b == "tp_locked_or_cooldown" or dbg2b == "no_localplayer" or dbg2b == "tp_pcall_err" then
tpResult = false
return
end
end
end
end
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getCrossServerHopRemaining() > 0 or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true then
tpResult = false
return
end
local lastChestFloorP3 = math.max(tonumber(getgenv()._LastChestRewardTick) or 0, tonumber(getgenv()._LastChestConfirmedTick) or 0)
if lastChestFloorP3 > 0 and (tick() - lastChestFloorP3) < 2.0 then
getgenv()._LastHopDebugReason = "post_chest_item_settle_2s"
tpResult = false
return
end
if originJob ~= "" then
saveTeleportedServers(originJob, true)
end
local fallbackPlaceId = sea(4) and game.PlaceId or 6381829480
print("[TestHub] ⚠️ Các pool JobId tạm thời cạn -> Fallback chuyển server Roblox Public (PlaceId: " .. tostring(fallbackPlaceId) .. ")...")
getgenv()._TeleportInvokeLockTick = tick()
getgenv()._TeleportAttemptSeq = (getgenv()._TeleportAttemptSeq or 0) + 1
local fbSeq = getgenv()._TeleportAttemptSeq
getgenv()._IsTeleporting = true
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._LastTeleportTick = tick()
getgenv()._NextAllowedTeleportTick = tick() + 6
getgenv()._LastAttemptedJobId = ""
getgenv()._LastHopDebugReason = "fallback_place_tp"
getgenv()._ConsecutiveTpErrors = 0
markCrossServerHopNow()
pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(true) end)
if originJob ~= "" and ApiClient and type(ApiClient.PushDepartureSnapshotAsync) == "function" then
ApiClient:PushDepartureSnapshotAsync(originJob)
end
if getgenv().AutoStoreFruit == true and type(getgenv()._RunFastStoreFruits) == "function" then
pcall(getgenv()._RunFastStoreFruits)
local stWaitP3 = tick()
while getgenv()._IsStoringFruit == true and (tick() - stWaitP3) < 2.0 do
task.wait(0.05)
end
end
if ApiClient and (ApiClient._PendingChestReportInFlight or 0) > 0 then
local chDrainT0 = tick()
while (ApiClient._PendingChestReportInFlight or 0) > 0 and (tick() - chDrainT0) < 0.9 do
task.wait(0.05)
end
end
safeQueueOnTeleport(nil, false)
if type(getgenv()._SetJoinStatusPill) == "function" then
pcall(getgenv()._SetJoinStatusPill, "> Join Random • 🧭 Scout")
end
local fbOk = pcall(function()
TeleportService:Teleport(fallbackPlaceId, player)
end)
if not fbOk then
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._NextAllowedTeleportTick = tick() + 1.0
else
getgenv()._WebApiSweepRounds = 0
getgenv()._LastScoutBlindHopTick = tick()
task.delay(14.5, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if getgenv()._TeleportAttemptSeq == fbSeq and getgenv()._IsTeleporting and ApiClient:NormalizeJobId(game.JobId) == originJob then
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
warn("[TestHub Fallback] ⏱️ Watchdog 14.5s: Fallback Teleport treo -> Mở khóa an toàn sau 3s!")
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._TeleportInvokeLockTick = tick() - 2
getgenv()._NextAllowedTeleportTick = tick() + 3
end
end)
end
tpResult = fbOk
end)
if getgenv()._TeleportEnteringMutexSeq == myEnteringSeq then
getgenv()._TeleportEnteringMutex = false
end
if not okBody then
warn("[TestHub Teleport] ⚠️ Exception trong Teleport(): " .. tostring(bodyErr))
getgenv()._LastLoopError = { loop = "Teleport", err = tostring(bodyErr), t = tick() }
getgenv()._LastHopDebugReason = "teleport_exception"
return false
end
return tpResult
end
getgenv()._RunTestHubTeleport = Teleport
task.spawn(function()
if not (sea(1) or sea(3)) then
return
end
local initDelay = 3.0 + getMultiBotStagger(0.4, 0.5, 1.5)
print(string.format("[TestHub] 🌊 Phát hiện đang ở Sea %d (PlaceId: %d) — tự động quay về Second Sea (6381829480) sau %.1fs...", sea(3) and 3 or 1, game.PlaceId, initDelay))
task.wait(initDelay)
while getgenv()._TestHubBootGen == _myBootGen and (sea(1) or sea(3)) do
local lp = game.Players.LocalPlayer
local canTp = game:IsLoaded()
and lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
and not isTeleportLocked()
and tick() >= (getgenv()._NextAllowedTeleportTick or 0)
and getgenv()._UserHopPaused ~= true
if canTp then
pcall(function()
local triedR2 = {}
for _r2Try = 1, 3 do
local sea2Srv = findValidServer(6381829480, true, triedR2)
if not (sea2Srv and sea2Srv.JobId) then
break
end
local r2Norm = ApiClient:NormalizeJobId(sea2Srv.JobId)
if r2Norm == "" or triedR2[r2Norm] then
break
end
triedR2[r2Norm] = true
triedR2[sea2Srv.JobId] = true
print(string.format("[TestHub] 🌊 Đưa tài khoản về Second Sea (6381829480) server %s (%d players)...", tostring(sea2Srv.JobId):sub(1, 8), tonumber(sea2Srv.PlayerCount or sea2Srv.Playing) or 0))
if safeJoinServer(6381829480, sea2Srv.JobId, "ReturnSea2", sea2Srv.IsBossPriority == true, nil, sea2Srv.IsSkHdBoss == true) then
return
end
local dbgR2 = tostring(getgenv()._LastHopDebugReason or "")
local isSkipR2 = (dbgR2 == "shared_failed_cooldown" or dbgR2 == "visited_2700s" or dbgR2 == "visited_post_wait" or dbgR2 == "failed_cooldown" or dbgR2 == "blacklisted" or dbgR2 == "claim_collision" or dbgR2 == "occupied_or_claimed_local")
if not isSkipR2 or isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true or getCrossServerHopRemaining() > 0 or dbgR2 == "open_error_modal" then
break
end
end
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true or getCrossServerHopRemaining() > 0 or getgenv()._LastHopDebugReason == "open_error_modal" then
return
end
if tick() >= (getgenv()._RobloxApiBackoffUntil or 0) then
local deepSea2 = queryRobloxGamesApi(6381829480, false, false)
if type(deepSea2) ~= "table" or #deepSea2 == 0 then
deepSea2 = queryRobloxGamesApi(6381829480, true, true)
end
if type(deepSea2) == "table" and #deepSea2 > 0 then
if ApiClient and type(ApiClient.SyncDiskVisited) == "function" then
ApiClient:SyncDiskVisited(1)
end
local sharedR2 = (ApiClient and type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
local occR2 = (ApiClient and type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {} }
local failedR2 = getgenv()._FailedServersCooldown or {}
local nowR2 = tick()
local cleanDeep2 = {}
for i = 1, #deepSea2 do
local c2 = deepSea2[i]
local n2 = c2 and c2.JobId and ApiClient:NormalizeJobId(c2.JobId) or ""
if c2 and #n2 >= 32 and not triedR2[n2]
and not (failedR2[n2] and nowR2 < failedR2[n2])
and not sharedR2[n2]
and ((occR2.counts and tonumber(occR2.counts[n2])) or 0) == 0
and not (ApiClient and type(ApiClient.IsServerVisited) == "function" and ApiClient:IsServerVisited(n2, 3600, false)) then
cleanDeep2[#cleanDeep2 + 1] = c2
end
end
if #cleanDeep2 > 0 then
local uidR2 = (lp and tonumber(lp.UserId)) or 0
local hopOffR2 = tonumber(getgenv()._HopSlotOffset) or 0
local startR2 = ((uidR2 + hopOffR2) % #cleanDeep2) + 1
for stepR2 = 0, math.min(3, #cleanDeep2) - 1 do
local pick2 = cleanDeep2[((startR2 - 1 + stepR2) % #cleanDeep2) + 1]
if pick2 and pick2.JobId and safeJoinServer(6381829480, pick2.JobId, "ReturnSea2Paginated") then
return
end
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true or getCrossServerHopRemaining() > 0 or getgenv()._LastHopDebugReason == "open_error_modal" then
return
end
end
end
end
end
if getgenv()._UserHopPaused == true or isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true or getCrossServerHopRemaining() > 0 or getgenv()._LastHopDebugReason == "open_error_modal" then
return
end
print("[TestHub] 🌊 Chuyển trực tiếp về Second Sea (6381829480)...")
local r2OriginJob = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(game.JobId) or tostring(game.JobId or ""):lower()
getgenv()._TeleportInvokeLockTick = tick()
getgenv()._TeleportAttemptSeq = (getgenv()._TeleportAttemptSeq or 0) + 1
local r2Seq = getgenv()._TeleportAttemptSeq
getgenv()._IsTeleporting = true
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._LastTeleportTick = tick()
getgenv()._NextAllowedTeleportTick = tick() + 14
getgenv()._LastAttemptedJobId = ""
getgenv()._ConsecutiveTpErrors = 0
markCrossServerHopNow()
pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(true) end)
if ApiClient and (ApiClient._PendingChestReportInFlight or 0) > 0 then
local chDrainT0 = tick()
while (ApiClient._PendingChestReportInFlight or 0) > 0 and (tick() - chDrainT0) < 0.9 do
task.wait(0.05)
end
end
safeQueueOnTeleport(nil, false)
local okTp = pcall(function()
TeleportService:Teleport(6381829480, lp)
end)
if not okTp then
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._NextAllowedTeleportTick = tick() + 8
else
task.delay(18.0, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if getgenv()._TeleportAttemptSeq == r2Seq and getgenv()._IsTeleporting and ApiClient:NormalizeJobId(game.JobId) == r2OriginJob then
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
getgenv()._TeleportInvokeLockTick = tick()
getgenv()._NextAllowedTeleportTick = tick() + 5
end
end)
end
end)
end
task.wait(6.0)
end
end)
local startAutoAimSkillLoop
local startAutoSeaKingLoop
local startSeaKingHopLoop
local startAutoStoreFruitLoop
local _lockedOnToggles = {}
local function addLockedOnToggle(tab, opts)
local settingKey = opts.SettingKey
local globalKey = opts.GlobalKey
local onActive = opts.OnActive
local function enforceState()
Settings[settingKey] = true
Settings.manualDisableFarm = false
if type(combinedData) == "table" and type(combinedData.Settings) == "table" then
combinedData.Settings[settingKey] = true
combinedData.Settings.manualDisableFarm = false
end
getgenv()[globalKey] = true
end
enforceState()
local toggleObj
local isSnappingBack = false
toggleObj = tab:AddToggle({
Name = opts.Name,
Default = true,
Callback = function(value)
enforceState()
SaveSettings()
if not value then
if not isSnappingBack and toggleObj and type(toggleObj.Set) == "function" then
isSnappingBack = true
task.defer(function()
pcall(function()
toggleObj:Set(true)
end)
isSnappingBack = false
end)
end
if type(onActive) == "function" then
onActive(false)
end
return
end
if type(onActive) == "function" then
onActive(not isSnappingBack)
end
end
})
if toggleObj then
table.insert(_lockedOnToggles, toggleObj)
if toggleObj.Value ~= true and type(toggleObj.Set) == "function" then
task.defer(function()
pcall(function()
toggleObj:Set(true)
end)
end)
end
end
return toggleObj
end
if sea(2) then
local sTab = Window:MakeTab({
Name = "Sea Hop Beta ",
Icon = "rbxassetid://4483345998",
PremiumOnly = false
})
if servers then
local Section = sTab:AddSection({Name = serverName})
end
local function getToolCategory(tool)
if not tool or not tool:IsA("Tool") then return "OTHER" end
local tip = (tool.ToolTip or ""):lower()
local name = tool.Name or ""
if name == "LegacyPose" or name == "Cyborg" or name == "None" then return "OTHER" end
local nLow = name:lower()
if tip:find("sword", 1, true) or tip == "sw" then return "SW" end
local lpCat = Players and Players.LocalPlayer
local psCat = lpCat and lpCat:FindFirstChild("PlayerStats")
local swNameVal = psCat and psCat:FindFirstChild("SwordName")
if swNameVal and tostring(swNameVal.Value or "") == name then return "SW" end
local dfNameVal = psCat and psCat:FindFirstChild("DFName")
if dfNameVal and tostring(dfNameVal.Value or "") == name and name ~= "None" and name ~= "" then return "DF" end
local fsNameVal = psCat and psCat:FindFirstChild("FightingStyle")
if fsNameVal and tostring(fsNameVal.Value or "") == name and name ~= "None" and name ~= "" then return "FS" end
if tip:find("combat", 1, true) or tip:find("melee", 1, true) or tip:find("fighting", 1, true) or tip == "fs" then return "FS" end
if tip:find("fruit", 1, true) or tip == "df" then return "DF" end
if tool:FindFirstChild("SwordClient") or tool:FindFirstChild("SwordServer") or tool:GetAttribute("IsWeapon") == true then return "SW" end
if nLow:find("sword", 1, true) or nLow:find("blade", 1, true) or nLow:find("katana", 1, true) or nLow:find("scyth", 1, true)
or nLow:find("trident", 1, true) or nLow:find("bisento", 1, true) or nLow:find("saber", 1, true) or nLow:find("yoru", 1, true)
or nLow:find("kioru", 1, true) or nLow:find("muramasa", 1, true) or nLow:find("avalon", 1, true) or nLow:find("pole", 1, true)
or nLow:find("spear", 1, true) or nLow:find("staff", 1, true) or nLow:find("stick", 1, true) or nLow:find("axe", 1, true)
or nLow:find("knife", 1, true) or nLow:find("mace", 1, true) or nLow:find("jitte", 1, true) or nLow:find("hook", 1, true)
or nLow:find("scepter", 1, true) or nLow:find("cane", 1, true) or nLow:find("cleaver", 1, true) or nLow:find("slayer", 1, true)
or nLow:find("reaper", 1, true) or nLow:find("anchor", 1, true) or nLow:find("ethereal", 1, true) or nLow:find("longaevus", 1, true)
or nLow:find("shisui", 1, true) or nLow:find("enma", 1, true) or nLow:find("dagger", 1, true) or nLow:find("halberd", 1, true)
or nLow:find("glaive", 1, true) or nLow:find("cutlass", 1, true) or nLow:find("rapier", 1, true) then
return "SW"
end
if tool:FindFirstChild("DevilFruit") or tool:FindFirstChild("Fruit") then return "DF" end
if name:find("Combat", 1, true) or name:find("Fist", 1, true) or name:find("Leg", 1, true) or name:find("Fishman", 1, true)
or name:find("Electro", 1, true) or name:find("Claw", 1, true) or name:find("Bloodmoon", 1, true) or name:find("Acrobatic", 1, true) then
return "FS"
end
if name:find("Fruit", 1, true) or name:find("Demon", 1, true) or name:find("Op", 1, true) or name:find("Dragon", 1, true)
or name:find("Dough", 1, true) or name:find("Phoenix", 1, true) or name:find("Rumble", 1, true) or name:find("Magma", 1, true)
or name:find("Flame", 1, true) or name:find("Light", 1, true) or name:find("Dark", 1, true) or name:find("Ice", 1, true)
or name:find("Snow", 1, true) or name:find("Quake", 1, true) or name:find("Gravity", 1, true) or name:find("Venom", 1, true)
or name:find("Leopard", 1, true) or name:find("Magnet", 1, true) or name:find("Spirit", 1, true) or name:find("Buddha", 1, true)
or name:find("String", 1, true) or name:find("Shadow", 1, true) or name:find("Spike", 1, true) or name:find("Gas", 1, true)
or name:find("Smoke", 1, true) or name:find("Bomb", 1, true) or name:find("Spin", 1, true) or name:find("Paw", 1, true) then
return "DF"
end
return "OTHER"
end
getgenv()._GetToolCategory = getToolCategory
local function findPreferredCombatTool(player, preferCategory, strictOnly)
if not player then return nil end
local char = player.Character
local bp = player:FindFirstChild("Backpack")
local pref = preferCategory or "SW"
local bestTool, bestRank = nil, 999
local function scan(cont)
if not cont then return end
for _, t in ipairs(cont:GetChildren()) do
if t:IsA("Tool") then
local tn = t.Name or ""
if tn ~= "Cyborg" and tn ~= "None" and tn ~= "LegacyPose" and not tn:match("Fruit$") and not t:FindFirstChild("DevilFruit") then
local cat = getToolCategory(t)
if not strictOnly or cat == pref then
local rank = (cat == pref and 1) or (cat == "SW" and 2) or (cat == "FS" and 3) or 4
if rank < bestRank or (rank == bestRank and t.Parent == char) then
bestRank = rank
bestTool = t
end
end
end
end
end
end
scan(char)
scan(bp)
return bestTool
end
do
local _m1ModuleHasFuncCache = {}
local _bestWeaponCacheTick = 0
local _bestWeaponCacheVal = nil
local _clientSkillHandlerRoot = nil
local function getClientSkillHandlerRoot()
if _clientSkillHandlerRoot and _clientSkillHandlerRoot.Parent then
return _clientSkillHandlerRoot
end
pcall(function()
local lp = game:GetService("Players").LocalPlayer
local ps = lp and lp:FindFirstChildOfClass("PlayerScripts")
local svcs = ps and ps:FindFirstChild("Services")
local csh = svcs and svcs:FindFirstChild("ClientSkillHandler")
if csh then
_clientSkillHandlerRoot = csh
return
end
local rs = game:GetService("ReplicatedStorage")
local chest = rs:FindFirstChild("Chest")
local mods = chest and chest:FindFirstChild("Modules")
_clientSkillHandlerRoot = (mods and mods:FindFirstChild("ClientSkillHandler"))
or rs:FindFirstChild("ClientSkillHandler")
end)
return _clientSkillHandlerRoot
end
local function weaponHasClientM1(folderName, toolName)
if not toolName or toolName == "" then return false end
local cacheKey = folderName .. "/" .. toolName
local cached = _m1ModuleHasFuncCache[cacheKey]
if cached ~= nil then return cached end
local failRetryMap = getgenv()._M1ModFailRetryTick
if failRetryMap and (tick() - (failRetryMap[cacheKey] or 0)) < 15.0 then
return false
end
local root = getClientSkillHandlerRoot()
if not root then return false end
local hasM1 = false
local canCacheFalse = false
local reqFailed = false
pcall(function()
local folder = root:FindFirstChild(folderName)
if not folder then return end
local mod = folder:FindFirstChild(toolName .. "_Client")
if not mod then
canCacheFalse = true
return
end
if mod:IsA("ModuleScript") then
local ok, tbl = pcall(require, mod)
if ok then
if type(tbl) == "table" and type(tbl.M1) == "function" then
hasM1 = true
else
canCacheFalse = true
end
else
reqFailed = true
end
end
end)
if hasM1 or canCacheFalse then
_m1ModuleHasFuncCache[cacheKey] = hasM1
elseif reqFailed then
if not failRetryMap then
failRetryMap = {}
getgenv()._M1ModFailRetryTick = failRetryMap
end
failRetryMap[cacheKey] = tick()
end
return hasM1
end
getgenv()._WeaponHasClientM1 = weaponHasClientM1
getgenv()._InvalidateBestWeaponCache = function()
_bestWeaponCacheTick = 0
_bestWeaponCacheVal = nil
end
getgenv()._GetBestBossPrimaryWeapon = function(player, forceRefresh)
if not player then return nil end
local char = player.Character
local bp = player:FindFirstChild("Backpack")
local now = tick()
if not forceRefresh and _bestWeaponCacheTick > 0 then
if _bestWeaponCacheVal and _bestWeaponCacheVal.tool
and _bestWeaponCacheVal.cat == "SW"
and (_bestWeaponCacheVal.tool.Parent == char or _bestWeaponCacheVal.tool.Parent == bp)
and (now - _bestWeaponCacheTick) < 3.0 then
return _bestWeaponCacheVal
elseif (now - _bestWeaponCacheTick) < 1.0 then
if not _bestWeaponCacheVal or (_bestWeaponCacheVal.tool and (_bestWeaponCacheVal.tool.Parent == char or _bestWeaponCacheVal.tool.Parent == bp)) then
return _bestWeaponCacheVal
end
end
end
local swStatP, dfStatP, fsStatP = 0, 0, 0
pcall(function()
local ps = player:FindFirstChild("PlayerStats")
local swV = ps and (ps:FindFirstChild("sword") or ps:FindFirstChild("Sword"))
local dfV = ps and ps:FindFirstChild("DF")
local mlV = ps and ps:FindFirstChild("Melee")
swStatP = (swV and tonumber(swV.Value)) or 0
dfStatP = (dfV and tonumber(dfV.Value)) or 0
fsStatP = (mlV and tonumber(mlV.Value)) or 0
end)
local swordTool = findPreferredCombatTool(player, "SW", true)
local swordHasM1 = (swordTool ~= nil) and (weaponHasClientM1("SwordSkills", swordTool.Name) == true)
if swordTool and swStatP >= 50 and swordHasM1 then
local chosenSw = {
tool = swordTool,
cat = "SW",
m1Key = "SW_" .. tostring(swordTool.Name) .. "_M1",
m1WithMouse = false
}
_bestWeaponCacheTick = now
_bestWeaponCacheVal = chosenSw
return chosenSw
end
local dfTool, fsTool = nil, nil
local function scanFallbackTools(cont)
if not cont then return end
for _, t in ipairs(cont:GetChildren()) do
if t:IsA("Tool") then
local tn = t.Name or ""
local nLow = tn:lower()
if tn ~= "" and tn ~= "Cyborg" and tn ~= "None" and tn ~= "LegacyPose"
and not tn:match("Fruit$") and not t:FindFirstChild("DevilFruit") then
local cat = getToolCategory(t)
if cat == "FS" and nLow ~= "none" and nLow ~= "combat" and (not fsTool or t.Parent == char) then
fsTool = t
elseif cat == "DF" and (not dfTool or t.Parent == char) then
dfTool = t
end
end
end
end
end
scanFallbackTools(char)
scanFallbackTools(bp)
local dfKeyName = dfTool and ((dfTool.Name == "DragonOldDragonOld") and "DragonDragon" or dfTool.Name) or nil
local dfOk = (dfTool ~= nil and dfKeyName ~= nil and weaponHasClientM1("FruitSkills", dfKeyName) == true)
local fsOk = (fsTool ~= nil and weaponHasClientM1("FightingStyleSkills", fsTool.Name) == true)
local chosen = nil
if dfOk and fsOk then
if dfStatP >= fsStatP then
chosen = { tool = dfTool, cat = "DF", m1Key = "DF_" .. dfKeyName .. "_M1", m1WithMouse = true }
else
chosen = { tool = fsTool, cat = "FS", m1Key = "FS_" .. fsTool.Name .. "_M1", m1WithMouse = true }
end
elseif dfOk then
chosen = { tool = dfTool, cat = "DF", m1Key = "DF_" .. dfKeyName .. "_M1", m1WithMouse = true }
elseif fsOk then
chosen = { tool = fsTool, cat = "FS", m1Key = "FS_" .. fsTool.Name .. "_M1", m1WithMouse = true }
elseif swordTool then
chosen = { tool = swordTool, cat = "SW", m1Key = "SW_" .. tostring(swordTool.Name) .. "_M1", m1WithMouse = false }
end
_bestWeaponCacheTick = now
_bestWeaponCacheVal = chosen
return chosen
end
end
local function ensureSwordEquippedForBoss(player)
if not player or getgenv()._IsLootingChests then return nil end
local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (char and hum and hum.Health > 0) then return nil end
local equipped = char:FindFirstChildOfClass("Tool")
if equipped and equipped.Parent == char then
if getgenv()._IsStoringFruit and ((equipped.Name or ""):match("Fruit$") or equipped:FindFirstChild("DevilFruit")) then
return equipped
end
end
local best = (type(getgenv()._GetBestBossPrimaryWeapon) == "function" and getgenv()._GetBestBossPrimaryWeapon(player)) or nil
local targetTool = (best and best.tool) or findPreferredCombatTool(player, "SW", true)
if not targetTool then return equipped end
if equipped == targetTool and equipped.Parent == char then
return equipped
end
local nowTick = tick()
local minThrottle = (equipped == nil or equipped ~= targetTool) and 0.35 or 2.0
if (nowTick - (getgenv()._LastWeaponEquipTick or 0)) >= minThrottle then
getgenv()._LastWeaponEquipTick = nowTick
pcall(function()
hum:EquipTool(targetTool)
end)
equipped = char:FindFirstChildOfClass("Tool")
end
return equipped
end
getgenv()._EnsureSwordEquippedForBoss = ensureSwordEquippedForBoss
pcall(function()
local lp = game:GetService("Players").LocalPlayer
if lp and sea(2) then
local function bindBpSword(bp)
if not bp then return end
trackConnection("Sea2BpSword", bp.ChildAdded:Connect(function(child)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if child:IsA("Tool") then
local cCat = getToolCategory(child)
if cCat == "SW" or cCat == "DF" or cCat == "FS" then
if type(getgenv()._InvalidateBestWeaponCache) == "function" then
getgenv()._InvalidateBestWeaponCache()
end
if type(getgenv()._ResetCombatSkillCaches) == "function" then
getgenv()._ResetCombatSkillCaches(true)
end
task.delay(0.12, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function() ensureSwordEquippedForBoss(lp) end)
end)
end
end
end))
end
trackConnection("Sea2PlayerBpAdded", lp.ChildAdded:Connect(function(child)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if child:IsA("Backpack") then
bindBpSword(child)
end
end))
trackConnection("Sea2CharSword", lp.CharacterAdded:Connect(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
getgenv()._LastRespawnTick = tick()
getgenv()._LastArmamentFireTick = 0
getgenv()._LastWeaponEquipTick = 0
getgenv()._IsEmergencyHealing = false
if type(getgenv()._InvalidateBestWeaponCache) == "function" then
getgenv()._InvalidateBestWeaponCache()
end
if type(getgenv()._ResetCombatSkillCaches) == "function" then
getgenv()._ResetCombatSkillCaches(false)
end
if type(getgenv()._DismissRespawnLoading) == "function" then
getgenv()._DismissRespawnLoading()
end
task.delay(0.10, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if type(getgenv()._EnsureBossAimHooks) == "function" then
pcall(getgenv()._EnsureBossAimHooks)
end
end)
task.delay(0.12, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
bindBpSword(lp:FindFirstChild("Backpack"))
ensureSwordEquippedForBoss(lp)
end)
end)
task.delay(0.15, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if type(getgenv()._DismissRespawnLoading) == "function" then
getgenv()._DismissRespawnLoading()
end
end)
task.delay(0.35, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
bindBpSword(lp:FindFirstChild("Backpack"))
ensureSwordEquippedForBoss(lp)
if type(ensureHakiState) == "function" then
ensureHakiState(true)
end
end)
end)
task.delay(0.45, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if type(getgenv()._DismissRespawnLoading) == "function" then
getgenv()._DismissRespawnLoading()
end
end)
task.delay(0.50, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if type(getgenv()._EnsureBossAimHooks) == "function" then
pcall(getgenv()._EnsureBossAimHooks)
end
end)
task.delay(1.0, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
ensureSwordEquippedForBoss(lp)
if type(ensureHakiState) == "function" then
ensureHakiState(true)
end
end)
end)
task.delay(1.50, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if type(getgenv()._EnsureBossAimHooks) == "function" then
pcall(getgenv()._EnsureBossAimHooks)
end
end)
end))
bindBpSword(lp:FindFirstChild("Backpack"))
end
end)
task.spawn(function()
local okVim, VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end)
if not okVim then VirtualInputManager = nil end
local lastGuiCheckTick, cachedGuiClear, cachedSafeX, cachedSafeY, cachedVpX, cachedVpY = 0, false, 0, 0, 0, 0
local lastAnimBoostTick = 0
local function isPositionClearOfGui(player, x, y)
local pg = player and player:FindFirstChildOfClass("PlayerGui")
if not pg then return true end
local ok, objs = pcall(function()
return pg:GetGuiObjectsAtPosition(x, y)
end)
if not ok or type(objs) ~= "table" then return true end
for _, obj in ipairs(objs) do
local sg = obj:FindFirstAncestorOfClass("ScreenGui")
if (not sg or sg.Enabled) and obj.Visible and (obj:IsA("GuiButton") or obj.Active) then
return false
end
end
return true
end
local function findSafeClickPosition(player, vp)
if not vp or vp.X <= 30 or vp.Y <= 30 then
return false, 0, 0
end
local now = tick()
if (now - lastGuiCheckTick) < 0.5 and cachedVpX == vp.X and cachedVpY == vp.Y then
return cachedGuiClear, cachedSafeX, cachedSafeY
end
lastGuiCheckTick = now
cachedVpX, cachedVpY = vp.X, vp.Y
local candidates = {
{ math.floor(vp.X - 10), math.floor(vp.Y * 0.50) },
{ 12, math.floor(vp.Y * 0.35) },
{ math.floor(vp.X - 12), math.floor(vp.Y * 0.72) },
{ math.floor(vp.X * 0.5), 18 },
{ math.floor(vp.X - 14), math.max(215, math.floor(vp.Y * 0.42)) },
{ math.floor(vp.X * 0.5), 46 },
{ 14, math.floor(vp.Y * 0.65) },
{ math.floor(vp.X - 14), math.floor(vp.Y * 0.60) }
}
for _, pt in ipairs(candidates) do
if isPositionClearOfGui(player, pt[1], pt[2]) then
cachedGuiClear, cachedSafeX, cachedSafeY = true, pt[1], pt[2]
return true, pt[1], pt[2]
end
end
cachedGuiClear, cachedSafeX, cachedSafeY = false, 0, 0
return false, 0, 0
end
local function clickMouseAtSafeEdge(player)
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize
local okPos, safeX, safeY = findSafeClickPosition(player, vp)
if okPos and VirtualInputManager then
pcall(function()
VirtualInputManager:SendMouseButtonEvent(safeX, safeY, 0, true, game, 0)
VirtualInputManager:SendMouseButtonEvent(safeX, safeY, 0, false, game, 0)
end)
end
end
local function isSwordSwingTrack(track)
if not track then return false end
local prio = track.Priority
if prio == Enum.AnimationPriority.Action
or prio == Enum.AnimationPriority.Action2
or prio == Enum.AnimationPriority.Action3
or prio == Enum.AnimationPriority.Action4 then
return true
end
local anim = track.Animation
local aName = ((anim and anim.Name) or track.Name or ""):lower()
return aName:find("attack", 1, true) or aName:find("slash", 1, true) or aName:find("swing", 1, true)
or aName:find("sword", 1, true) or aName:find("m1", 1, true) or aName:find("hit", 1, true)
or aName:find("combo", 1, true) or aName:find("greatsword", 1, true) or aName:find("blade", 1, true)
or aName:find("katana", 1, true) or aName:find("strike", 1, true) or aName:find("cleave", 1, true)
or aName:find("fruit", 1, true) or aName:find("punch", 1, true) or aName:find("kick", 1, true)
or aName:find("claw", 1, true) or aName:find("erebus", 1, true) or aName:find("dark", 1, true)
or aName:find("cast", 1, true)
end
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local cachedSkillAction = nil
local function getSkillActionRemote()
if cachedSkillAction and cachedSkillAction.Parent then
return cachedSkillAction
end
local chest = ReplicatedStorage:FindFirstChild("Chest")
local remotes = chest and chest:FindFirstChild("Remotes")
local funcs = remotes and remotes:FindFirstChild("Functions")
local sa = funcs and funcs:FindFirstChild("SkillAction")
if sa and sa:IsA("RemoteFunction") then
cachedSkillAction = sa
return sa
end
return nil
end
local function ensureBossAimCallbacksHooked()
pcall(function()
local rs = game:GetService("ReplicatedStorage")
local chest = rs:FindFirstChild("Chest")
local remotes = chest and chest:FindFirstChild("Remotes")
local funcs = remotes and remotes:FindFirstChild("Functions")
if not funcs then return end
local newWeak = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
getgenv()._BossAimWrappers = getgenv()._BossAimWrappers or newWeak()
getgenv()._BossAimOrigCallbacks = getgenv()._BossAimOrigCallbacks or newWeak()
getgenv()._BossAimKnownWrappers = getgenv()._BossAimKnownWrappers or newWeak()
getgenv()._BossAimBuilders = getgenv()._BossAimBuilders or {}
local wrappers = getgenv()._BossAimWrappers
local origs = getgenv()._BossAimOrigCallbacks
local knownWrappers = getgenv()._BossAimKnownWrappers
local builders = getgenv()._BossAimBuilders
local function getCurrentCb(rf)
if type(getcallbackvalue) == "function" then
local ok, cb = pcall(getcallbackvalue, rf, "OnClientInvoke")
if ok and type(cb) == "function" then
return cb
end
end
return nil
end
local function hookRf(rfName, buildReturn)
builders[rfName] = buildReturn
local rf = funcs:FindFirstChild(rfName)
if not (rf and rf:IsA("RemoteFunction")) then return end
local curCb = getCurrentCb(rf)
local existingWrapper = wrappers[rf]
if existingWrapper and curCb == existingWrapper then
return
end
if curCb and not knownWrappers[curCb] then
origs[rf] = curCb
end
local wrapper = existingWrapper
if not wrapper then
wrapper = function(...)
local cf = getgenv()._BossAimHitCF
if (getgenv()._InBossCombat == true or getgenv()._ActiveM1BossAlive == true) and typeof(cf) == "CFrame" then
local b = getgenv()._BossAimBuilders and getgenv()._BossAimBuilders[rfName]
if b then return b(cf) end
end
local orig = origs[rf]
if orig and not knownWrappers[orig] then
return orig(...)
end
return nil
end
wrappers[rf] = wrapper
knownWrappers[wrapper] = true
end
rf.OnClientInvoke = wrapper
end
hookRf("GetMouse", function(cf) return { Hit = cf, Hit2 = cf.Position, Target = getgenv()._BossAimPart } end)
hookRf("GetMouseMobile", function(cf) return { Hit = cf, Hit2 = cf.Position, Target = getgenv()._BossAimPart } end)
hookRf("RemoteClient", function(cf) return cf end)
hookRf("GetMTarget", function(cf) return cf, getgenv()._BossAimPart end)
getgenv()._BossAimCallbacksHooked = true
end)
end
getgenv()._EnsureBossAimHooks = ensureBossAimCallbacksHooked
ensureBossAimCallbacksHooked()
local gameEnvG = (type(getrenv) == "function") and select(2, pcall(function() return getrenv()._G end)) or nil
local targetHps = 18
local maxInFlightM1 = 22
local m1BudgetCap = 3
local M1_FIRE_INTERVAL = 0.0
local m1Budget = 0
local inFlightM1 = 0
local inFlightPrimaryM1 = 0
local inFlightSecM1 = 0
local activeM1Flights = {}
local lastPingMs = 150
local lastM1DispatchTick = 0
local lastFallbackClickTick = 0
local lastPingSampleTick = 0
local lastBossHakiTick = 0
local lastAimRehookTick = 0
local lastRaceV3Tick = 0
local lastConquerorTick = 0
local cachedSwordTool = nil
local cachedSwordM1Key = ""
local cachedPrimaryWithMouse = false
local lastErebusUntransformTick = 0
local m1Stats = { fires = 0, secFires = 0, dfM1Fires = 0, fsM1Fires = 0, skillFires = 0, swSkillFires = 0, dfSkillFires = 0, fsSkillFires = 0, buffFires = 0, skillRetries = 0, lastFireTick = 0, lastSkillKey = "", inFlight = 0, liveFlights = 0, targetHps = 18, maxInFlight = 22 }
getgenv()._SwordM1Stats = m1Stats
getgenv()._SlowSkillBlacklist = {}
getgenv()._SlowSkillStrikes = {}
local function updateAdaptiveM1Pipeline(now)
if (now - lastPingSampleTick) < 1.0 then return end
lastPingSampleTick = now
pcall(function()
local pingMs = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
if type(pingMs) == "number" and pingMs == pingMs then
lastPingMs = pingMs
if pingMs <= 240 then
targetHps = 18
maxInFlightM1 = 22
m1BudgetCap = 3
elseif pingMs <= 380 then
if targetHps == 18 and pingMs <= 265 then
elseif targetHps == 10 and pingMs > 360 then
else
targetHps = 14
maxInFlightM1 = 18
m1BudgetCap = 2
end
else
if targetHps == 14 and pingMs <= 410 then
else
targetHps = 10
maxInFlightM1 = 12
m1BudgetCap = 1
end
end
m1Stats.targetHps = targetHps
m1Stats.maxInFlight = maxInFlightM1
m1Stats.inFlight = inFlightM1
m1Stats.liveFlights = #activeM1Flights
end
end)
end
local function sweepActiveM1Flights(now)
local safePing = tonumber(lastPingMs)
if not safePing or safePing ~= safePing then safePing = 150 end
local wdSec = math.clamp((safePing / 1000) * 1.8, 0.9, 2.0)
for i = #activeM1Flights, 1, -1 do
local f = activeM1Flights[i]
if f.done then
table.remove(activeM1Flights, i)
else
local age = now - f.startT
if age >= 2.2 then
if f.co then pcall(task.cancel, f.co) end
if not f.softDone then
f.softDone = true
inFlightM1 = math.max(0, inFlightM1 - 1)
if f.isSec then
inFlightSecM1 = math.max(0, inFlightSecM1 - 1)
else
inFlightPrimaryM1 = math.max(0, inFlightPrimaryM1 - 1)
end
end
f.done = true
table.remove(activeM1Flights, i)
elseif not f.softDone and age >= wdSec then
f.softDone = true
inFlightM1 = math.max(0, inFlightM1 - 1)
if f.isSec then
inFlightSecM1 = math.max(0, inFlightSecM1 - 1)
else
inFlightPrimaryM1 = math.max(0, inFlightPrimaryM1 - 1)
end
end
end
end
m1Stats.inFlight = inFlightM1
m1Stats.liveFlights = #activeM1Flights
end
local boundAnimators = setmetatable({}, { __mode = "k" })
local function ensureAnimatorTurboBound(charHum)
local animator = charHum and charHum:FindFirstChildOfClass("Animator")
if animator and not boundAnimators[animator] then
boundAnimators[animator] = true
trackConnection("SwordM1AnimTurbo", animator.AnimationPlayed:Connect(function(track)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if (getgenv()._InBossCombat or getgenv()._ActiveM1Boss ~= nil) and isSwordSwingTrack(track) then
pcall(function() track:AdjustSpeed(8) end)
end
end))
end
return animator
end
local VERIFIED_DAMAGE_DF_E = {
ErebusErebus = true,
BuddhaBuddha = true,
MelodyMelody = true,
BarrierBarrier = true
}
local DF_V_TRANSFORM_OR_PORTAL_SKIP = {
ErebusErebus = true, DragonDragon = true, DragonOldDragonOld = true,
AcroAcro = true, BuddhaBuddha = true, MammothMammoth = true,
TreeTree = true, LeopardLeopard = true, WolfWolf = true,
GiraffeGiraffe = true, DemonDemon = true, VenomVenom = true,
PhoenixPhoenix = true, AlloAllo = true, SpinoSpino = true,
BrachioBrachio = true, PterPter = true, GumGum = true,
GateGate = true
}
local function normalizeDfSkillKeyName(dfName)
if dfName == "DragonOldDragonOld" then
return "DragonDragon"
end
return dfName
end
local lastSkillCastByKey = {}
local lastBurstByCat = { SW = 0, DF = 0, FS = 0 }
local skillPermRejects = {}
local skillSuccessSeen = {}
local skillBackoffUntil = {}
local m1RejectStreak = {}
local m1SuccessSeen = {}
local m1BackoffUntil = {}
local liveCdCache = {}
local cachedLoadoutTick = 0
local cachedDfToolName = nil
local cachedSwToolName = nil
local cachedFsToolName = nil
local cachedDfHasM1 = false
local cachedFsHasM1 = false
local cachedDfStat = 0
local cachedSwStat = 0
local cachedFsStat = 0
local cachedHasConqueror = false
local skillDataCdCache = {}
local skillDataRootRef = nil
getgenv()._ResetCombatSkillCaches = function(loadoutOnly)
cachedLoadoutTick = 0
cachedSwordTool = nil
cachedSwordM1Key = ""
if not loadoutOnly then
skillPermRejects = {}
skillSuccessSeen = {}
skillBackoffUntil = {}
m1RejectStreak = {}
m1SuccessSeen = {}
m1BackoffUntil = {}
liveCdCache = {}
getgenv()._SlowSkillBlacklist = {}
getgenv()._SlowSkillStrikes = {}
end
end
local function getSkillMeta(cat, weaponName)
if not weaponName or weaponName == "" then return nil end
local weaponKey = cat .. "/" .. weaponName
local meta = skillDataCdCache[weaponKey]
if meta == nil then
if not (skillDataRootRef and skillDataRootRef.Parent) then
pcall(function()
local rs = game:GetService("ReplicatedStorage")
local chest = rs:FindFirstChild("Chest")
local mods = chest and chest:FindFirstChild("Modules")
skillDataRootRef = mods and mods:FindFirstChild("SkillData")
end)
end
if not skillDataRootRef then return nil end
local built = { cd = {}, rawCd = {}, req = {}, exists = {}, hasModule = false }
local shouldCache = false
pcall(function()
local folder = nil
if cat == "DF" then
folder = skillDataRootRef:FindFirstChild("Fruits")
elseif cat == "SW" then
folder = skillDataRootRef:FindFirstChild("Swords")
elseif cat == "FS" then
folder = skillDataRootRef:FindFirstChild("Styles") or skillDataRootRef:FindFirstChild("FightingStyles")
end
local mod = folder and folder:FindFirstChild(weaponName .. "_Data")
if not mod and cat == "DF" and weaponName == "DragonDragon" then
mod = folder and folder:FindFirstChild("DragonOldDragonOld_Data")
end
if not mod then
shouldCache = true
return
end
if mod:IsA("ModuleScript") then
local ok, data = pcall(require, mod)
if ok and type(data) == "table" then
shouldCache = true
built.hasModule = true
local src = (type(data.Skills) == "table" and data.Skills) or data
for _, k in ipairs({ "Z", "X", "C", "V", "E", "B" }) do
local entry = src[k] or data[k]
local rawReq = nil
if type(entry) == "table" then
local rawCd = tonumber(entry.Cooldown or entry.CD or entry.cd or entry.cooldown)
if rawCd and rawCd > 0 then
built.rawCd[k] = rawCd
built.cd[k] = math.max(1.25, rawCd)
end
rawReq = tonumber(entry.Require or entry.Req or entry.StatRequire or data[k .. "Require"] or src[k .. "Require"])
if rawReq and rawReq > 0 then
built.req[k] = rawReq
end
else
if type(entry) == "number" and entry > 0 then
built.rawCd[k] = entry
built.cd[k] = math.max(1.25, entry)
end
rawReq = tonumber(data[k .. "Require"] or src[k .. "Require"])
if rawReq and rawReq > 0 then
built.req[k] = rawReq
end
end
if entry ~= nil or rawReq ~= nil then
built.exists[k] = true
end
end
end
end
end)
if shouldCache then
skillDataCdCache[weaponKey] = built
end
meta = built
end
return meta
end
local function getRealSkillCooldown(cat, weaponName, slot, fallbackCd)
local safePingCd = tonumber(lastPingMs)
if not safePingCd or safePingCd ~= safePingCd then safePingCd = 150 end
local rttLead = math.clamp((safePingCd / 2000) * 0.75, 0.015, 0.08)
local nowCd = tick()
local cacheKey = cat .. slot
local cachedCd = liveCdCache[cacheKey]
if cachedCd and (nowCd - cachedCd.t) < 1.0 then
return math.max(1.25, cachedCd.raw - rttLead), cachedCd.raw
end
if type(gameEnvG) == "table" and type(gameEnvG.GetCooldownClient) == "function" then
local okCd, liveCd = pcall(gameEnvG.GetCooldownClient, cacheKey)
local cdNum = okCd and tonumber(liveCd) or nil
if cdNum and cdNum >= 1.0 and cdNum <= 90 then
liveCdCache[cacheKey] = { raw = cdNum, t = nowCd }
return math.max(1.25, cdNum - rttLead), cdNum
end
end
local meta = getSkillMeta(cat, weaponName)
local rawMeta = (meta and (meta.rawCd[slot] or meta.cd[slot])) or fallbackCd
return math.max(1.25, rawMeta - rttLead), rawMeta
end
local function isSafeDfVNuke(dfName)
if not dfName or dfName == "" or DF_V_TRANSFORM_OR_PORTAL_SKIP[dfName] then
return false
end
local meta = getSkillMeta("DF", dfName)
if not (meta and meta.hasModule and meta.exists["V"]) then
return false
end
local rawV = meta.rawCd["V"] or meta.cd["V"] or 0
return rawV >= 4.5
end
local function isSafeFsESkill(fsName)
if not fsName or fsName == "" then return false end
local meta = getSkillMeta("FS", fsName)
if not (meta and meta.hasModule and meta.exists["E"]) then
return false
end
local liveCd = getRealSkillCooldown("FS", fsName, "E", meta.rawCd["E"] or 0)
return liveCd >= 4.0
end
local function hasSkillStatReq(cat, weaponName, slot, statVal)
local meta = getSkillMeta(cat, weaponName)
if meta and meta.hasModule and not meta.exists[slot] then
return false
end
local req = meta and meta.req[slot]
if req and req > 0 and (tonumber(statVal) or 0) < req then
return false
end
return true
end
local function refreshCombatLoadoutCache(player, now)
if cachedLoadoutTick > 0 and (now - cachedLoadoutTick) < 2.0 then return end
cachedLoadoutTick = now
cachedDfToolName = nil
cachedSwToolName = nil
cachedFsToolName = nil
cachedDfHasM1 = false
cachedFsHasM1 = false
cachedHasConqueror = false
pcall(function()
local ps = player and player:FindFirstChild("PlayerStats")
local dfVal = ps and ps:FindFirstChild("DF")
local swVal = ps and (ps:FindFirstChild("sword") or ps:FindFirstChild("Sword"))
local mlVal = ps and ps:FindFirstChild("Melee")
cachedDfStat = (dfVal and tonumber(dfVal.Value)) or 0
cachedSwStat = (swVal and tonumber(swVal.Value)) or 0
cachedFsStat = (mlVal and tonumber(mlVal.Value)) or 0
local hao1 = ps and ps:FindFirstChild("HAOHAKI")
local hao2 = ps and ps:FindFirstChild("haogamepass")
cachedHasConqueror = ((hao1 and tostring(hao1.Value) == "HAOYOUHAVEIT") or (hao2 and tostring(hao2.Value) == "HAOYOUHAVEIT")) == true
end)
local function scanContainer(cont)
if not cont then return end
for _, t in ipairs(cont:GetChildren()) do
if t:IsA("Tool") then
local tn = t.Name or ""
if tn ~= "" and tn ~= "Cyborg" and tn ~= "None" and tn ~= "LegacyPose"
and not tn:match("Fruit$") and not t:FindFirstChild("DevilFruit") then
local cat = getToolCategory(t)
if cat == "DF" and not cachedDfToolName then
cachedDfToolName = normalizeDfSkillKeyName(tn)
elseif cat == "SW" and not cachedSwToolName then
cachedSwToolName = tn
elseif cat == "FS" and not cachedFsToolName then
local nLow = tn:lower()
if nLow ~= "none" and nLow ~= "combat" then
cachedFsToolName = tn
end
end
end
end
end
end
pcall(function()
scanContainer(player and player.Character)
scanContainer(player and player:FindFirstChild("Backpack"))
end)
local hasM1Fn = getgenv()._WeaponHasClientM1
if type(hasM1Fn) == "function" then
if cachedDfToolName then
cachedDfHasM1 = (hasM1Fn("FruitSkills", cachedDfToolName) == true)
end
if cachedFsToolName then
cachedFsHasM1 = (hasM1Fn("FightingStyleSkills", cachedFsToolName) == true)
end
end
end
task.delay(0.45, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
local lpPre = Players.LocalPlayer
if not lpPre then return end
refreshCombatLoadoutCache(lpPre, tick())
if cachedSwToolName then getSkillMeta("SW", cachedSwToolName) end
if cachedDfToolName then getSkillMeta("DF", cachedDfToolName) end
if cachedFsToolName then getSkillMeta("FS", cachedFsToolName) end
end)
end)
local function triggerAllCombatBurstSkills(player, hrp, equippedTool, aimPos)
local skillAction = getSkillActionRemote()
if not skillAction or not hrp or not aimPos then return end
local now = tick()
refreshCombatLoadoutCache(player, now)
local charNow = player and player.Character
if charNow and charNow:FindFirstChild("Erebus_KL") and (now - lastErebusUntransformTick) >= 5.0 then
lastErebusUntransformTick = now
local dirU = aimPos - hrp.Position
local hitU = (dirU.Magnitude > 0.1) and CFrame.new(aimPos, aimPos + dirU.Unit) or CFrame.new(aimPos)
task.spawn(function()
pcall(function()
skillAction:InvokeServer("DF_ErebusErebus_V", { MouseHit = hitU })
end)
end)
end
local dir = aimPos - hrp.Position
local bossDistBurst = dir.Magnitude
local hitCF = (bossDistBurst > 0.1) and CFrame.new(aimPos, aimPos + dir.Unit) or CFrame.new(aimPos)
local camCF = (bossDistBurst > 0.1) and CFrame.lookAt(hrp.Position, aimPos) or hrp.CFrame
if bossDistBurst <= 65 then
local cdTblRc = (type(gameEnvG) == "table" and type(gameEnvG.Cooldowns) == "table") and gameEnvG.Cooldowns or nil
local hasRcFlag = (cdTblRc ~= nil and cdTblRc.RACEAWAKEN ~= nil)
local rcOnCd = (hasRcFlag and cdTblRc.RACEAWAKEN == true)
local rcMinGap = hasRcFlag and 12.0 or 45.0
if (not rcOnCd) and (now - lastRaceV3Tick) >= rcMinGap then
local humRc = charNow and charNow:FindFirstChildOfClass("Humanoid")
if humRc and not humRc.Sit then
lastRaceV3Tick = now
m1Stats.buffFires = (m1Stats.buffFires or 0) + 1
task.spawn(function()
local okRc, resRc = pcall(skillAction.InvokeServer, skillAction, "RC")
if okRc and resRc == false then
lastRaceV3Tick = tick() - rcMinGap + 5.0
end
end)
end
end
if cachedHasConqueror and bossDistBurst <= 55 and (now - lastConquerorTick) >= 61.0 then
local chestC = ReplicatedStorage:FindFirstChild("Chest")
local remsC = chestC and chestC:FindFirstChild("Remotes")
local evsC = remsC and remsC:FindFirstChild("Events")
local conqEv = evsC and evsC:FindFirstChild("Conqueror")
if conqEv then
lastConquerorTick = now
m1Stats.buffFires = (m1Stats.buffFires or 0) + 1
pcall(function() conqEv:FireServer() end)
end
end
end
local function tryFireSkill(cat, slot, skillKey, cdSec, rawCdSec)
if (now - (lastBurstByCat[cat] or 0)) < 0.04 then return false end
if (skillBackoffUntil[skillKey] or 0) > now then return false end
local bl = getgenv()._SlowSkillBlacklist
if bl and (bl[skillKey] or 0) > now then return false end
local prev = lastSkillCastByKey[skillKey] or 0
if (now - prev) < cdSec then return false end
lastSkillCastByKey[skillKey] = now
lastBurstByCat[cat] = now
m1Stats.skillFires = (m1Stats.skillFires or 0) + 1
if cat == "SW" then
m1Stats.swSkillFires = (m1Stats.swSkillFires or 0) + 1
elseif cat == "DF" then
m1Stats.dfSkillFires = (m1Stats.dfSkillFires or 0) + 1
elseif cat == "FS" then
m1Stats.fsSkillFires = (m1Stats.fsSkillFires or 0) + 1
end
local holdSec = (cat == "DF" and (slot == "C" or slot == "V" or slot == "B") and (tonumber(rawCdSec) or cdSec) >= 8.0) and 0.16 or 0.06
task.spawn(function()
local st = tick()
local downRejected = false
task.delay(holdSec, function()
if downRejected then return end
pcall(function()
local upHit = getgenv()._BossAimHitCF or hitCF
local upCam = (hrp and hrp.Parent and typeof(upHit) == "CFrame" and (upHit.Position - hrp.Position).Magnitude > 0.1)
and CFrame.lookAt(hrp.Position, upHit.Position) or camCF
skillAction:InvokeServer(skillKey, { Type = "Up", MouseHit = upHit, CameraCF = upCam })
end)
end)
local okDown, resDown = pcall(function()
return skillAction:InvokeServer(skillKey, { Type = "Down", MouseHit = hitCF, CameraCF = camCF })
end)
if okDown and resDown == false then
downRejected = true
skillPermRejects[skillKey] = (skillPermRejects[skillKey] or 0) + 1
if skillPermRejects[skillKey] >= 5 and not skillSuccessSeen[skillKey] then
skillBackoffUntil[skillKey] = tick() + 60.0
skillPermRejects[skillKey] = 0
else
lastSkillCastByKey[skillKey] = tick() - cdSec + 0.20
end
m1Stats.skillRetries = (m1Stats.skillRetries or 0) + 1
elseif okDown then
skillSuccessSeen[skillKey] = true
skillPermRejects[skillKey] = 0
end
local durMs = (tick() - st) * 1000
local netMs = durMs - math.clamp(tonumber(lastPingMs) or 120, 0, 1500)
getgenv()._SlowSkillStrikes = getgenv()._SlowSkillStrikes or {}
local strikes = getgenv()._SlowSkillStrikes
if netMs > 4500 then
strikes[skillKey] = (strikes[skillKey] or 0) + 1
if strikes[skillKey] >= 4 then
getgenv()._SlowSkillBlacklist = getgenv()._SlowSkillBlacklist or {}
getgenv()._SlowSkillBlacklist[skillKey] = tick() + 45
strikes[skillKey] = 0
end
else
strikes[skillKey] = 0
end
end)
return true
end
local swName = (equippedTool and getToolCategory(equippedTool) == "SW" and tostring(equippedTool.Name)) or cachedSwToolName
local swReady = (swName ~= nil and swName ~= "" and cachedSwStat >= 50)
local dfNameKey = normalizeDfSkillKeyName(cachedDfToolName)
local dfReady = (dfNameKey ~= nil and cachedDfStat >= 50)
local fsReady = (cachedFsToolName ~= nil and cachedFsStat >= 100)
local function fireBestSw()
if not swReady or (now - (lastBurstByCat.SW or 0)) < 0.04 then return end
if hasSkillStatReq("SW", swName, "X", cachedSwStat) then
local cd, rCd = getRealSkillCooldown("SW", swName, "X", 8.5)
if tryFireSkill("SW", "X", "SW_" .. swName .. "_X", cd, rCd) then return end
end
if hasSkillStatReq("SW", swName, "Z", cachedSwStat) then
local cd, rCd = getRealSkillCooldown("SW", swName, "Z", 5.5)
if tryFireSkill("SW", "Z", "SW_" .. swName .. "_Z", cd, rCd) then return end
end
end
local function fireBestDf()
if not dfReady or (now - (lastBurstByCat.DF or 0)) < 0.04 then return end
local isGatePortal = (dfNameKey == "GateGate")
if isSafeDfVNuke(dfNameKey) and hasSkillStatReq("DF", dfNameKey, "V", cachedDfStat) then
local cd, rCd = getRealSkillCooldown("DF", dfNameKey, "V", 14.0)
if tryFireSkill("DF", "V", "DF_" .. dfNameKey .. "_V", cd, rCd) then return end
end
if hasSkillStatReq("DF", dfNameKey, "B", cachedDfStat) then
local cd, rCd = getRealSkillCooldown("DF", dfNameKey, "B", 15.0)
if tryFireSkill("DF", "B", "DF_" .. dfNameKey .. "_B", cd, rCd) then return end
end
if not isGatePortal and hasSkillStatReq("DF", dfNameKey, "C", cachedDfStat) then
local cd, rCd = getRealSkillCooldown("DF", dfNameKey, "C", 8.5)
if tryFireSkill("DF", "C", "DF_" .. dfNameKey .. "_C", cd, rCd) then return end
end
if not isGatePortal and hasSkillStatReq("DF", dfNameKey, "X", cachedDfStat) then
local cd, rCd = getRealSkillCooldown("DF", dfNameKey, "X", 7.0)
if tryFireSkill("DF", "X", "DF_" .. dfNameKey .. "_X", cd, rCd) then return end
end
if not isGatePortal and hasSkillStatReq("DF", dfNameKey, "Z", cachedDfStat) then
local cd, rCd = getRealSkillCooldown("DF", dfNameKey, "Z", 5.5)
if tryFireSkill("DF", "Z", "DF_" .. dfNameKey .. "_Z", cd, rCd) then return end
end
if VERIFIED_DAMAGE_DF_E[dfNameKey] and hasSkillStatReq("DF", dfNameKey, "E", cachedDfStat) then
local cd, rCd = getRealSkillCooldown("DF", dfNameKey, "E", 10.0)
if tryFireSkill("DF", "E", "DF_" .. dfNameKey .. "_E", cd, rCd) then return end
end
end
local function fireBestFs()
if not fsReady or (now - (lastBurstByCat.FS or 0)) < 0.04 then return end
if hasSkillStatReq("FS", cachedFsToolName, "V", cachedFsStat) then
local cd, rCd = getRealSkillCooldown("FS", cachedFsToolName, "V", 14.0)
if tryFireSkill("FS", "V", "FS_" .. cachedFsToolName .. "_V", cd, rCd) then return end
end
if hasSkillStatReq("FS", cachedFsToolName, "C", cachedFsStat) then
local cd, rCd = getRealSkillCooldown("FS", cachedFsToolName, "C", 10.0)
if tryFireSkill("FS", "C", "FS_" .. cachedFsToolName .. "_C", cd, rCd) then return end
end
if hasSkillStatReq("FS", cachedFsToolName, "X", cachedFsStat) then
local cd, rCd = getRealSkillCooldown("FS", cachedFsToolName, "X", 7.5)
if tryFireSkill("FS", "X", "FS_" .. cachedFsToolName .. "_X", cd, rCd) then return end
end
if hasSkillStatReq("FS", cachedFsToolName, "Z", cachedFsStat) then
local cd, rCd = getRealSkillCooldown("FS", cachedFsToolName, "Z", 5.0)
if tryFireSkill("FS", "Z", "FS_" .. cachedFsToolName .. "_Z", cd, rCd) then return end
end
if isSafeFsESkill(cachedFsToolName) and hasSkillStatReq("FS", cachedFsToolName, "E", cachedFsStat) then
local cd, rCd = getRealSkillCooldown("FS", cachedFsToolName, "E", 12.0)
if tryFireSkill("FS", "E", "FS_" .. cachedFsToolName .. "_E", cd, rCd) then return end
end
end
if cachedDfStat >= cachedSwStat and cachedDfStat >= cachedFsStat then
fireBestDf()
fireBestSw()
fireBestFs()
elseif cachedFsStat > cachedSwStat and cachedFsStat > cachedDfStat then
fireBestFs()
fireBestDf()
fireBestSw()
else
fireBestSw()
fireBestDf()
fireBestFs()
end
end
local function fireSecondaryM1(skillKey, hitCF, catTag)
local skillAction = getSkillActionRemote()
if not skillAction or not skillKey or skillKey == "" then return false end
local now = tick()
if (m1BackoffUntil[skillKey] or 0) > now then
return false
end
local capM1 = math.min(maxInFlightM1, 24)
if inFlightM1 >= capM1 or #activeM1Flights >= 24 then
return false
end
inFlightM1 = inFlightM1 + 1
inFlightSecM1 = inFlightSecM1 + 1
m1Stats.secFires = (m1Stats.secFires or 0) + 1
if catTag == "DF" then
m1Stats.dfM1Fires = (m1Stats.dfM1Fires or 0) + 1
elseif catTag == "FS" then
m1Stats.fsM1Fires = (m1Stats.fsM1Fires or 0) + 1
end
m1Stats.fires = m1Stats.fires + 1
m1Stats.lastFireTick = now
m1Stats.inFlight = inFlightM1
local flight = { co = nil, startT = now, softDone = false, done = false, isSec = true }
table.insert(activeM1Flights, flight)
m1Stats.liveFlights = #activeM1Flights
flight.co = task.spawn(function()
local okM1, resM1
if typeof(hitCF) == "CFrame" then
okM1, resM1 = pcall(skillAction.InvokeServer, skillAction, skillKey, { MouseHit = hitCF })
else
okM1, resM1 = pcall(skillAction.InvokeServer, skillAction, skillKey)
end
if okM1 and resM1 == false then
m1RejectStreak[skillKey] = (m1RejectStreak[skillKey] or 0) + 1
if m1RejectStreak[skillKey] >= 6 and not m1SuccessSeen[skillKey] then
m1BackoffUntil[skillKey] = tick() + 12.0
m1RejectStreak[skillKey] = 0
end
elseif okM1 then
m1SuccessSeen[skillKey] = true
m1RejectStreak[skillKey] = 0
end
if not flight.softDone then
flight.softDone = true
inFlightM1 = math.max(0, inFlightM1 - 1)
inFlightSecM1 = math.max(0, inFlightSecM1 - 1)
m1Stats.inFlight = inFlightM1
end
flight.done = true
end)
return true
end
local function triggerSingleSwordM1(player, char, equippedTool, bossModel, bypassInterval, bestOverride, primaryCapOverride)
local isStoringFresh = (getgenv()._IsStoringFruit == true and (tick() - (getgenv()._IsStoringFruitTick or 0)) < 10.0)
if getgenv()._TestHubBootGen ~= _myBootGen
or getgenv()._IsEmergencyHealing
or isStoringFresh
or getgenv()._IsLootingChests
or not equippedTool or equippedTool.Parent ~= char
or not bossModel or not bossModel.Parent then
return false
end
local tn = tostring(equippedTool.Name or "")
if tn == "LegacyPose" or tn == "Cyborg" or tn == "None" or tn:match("Fruit$") or equippedTool:FindFirstChild("DevilFruit") then
if cachedSwordTool == equippedTool then
cachedSwordTool = nil
cachedSwordM1Key = ""
end
return false
end
local best = bestOverride or (type(getgenv()._GetBestBossPrimaryWeapon) == "function" and getgenv()._GetBestBossPrimaryWeapon(player)) or nil
if best and best.tool and equippedTool ~= best.tool then
pcall(function() ensureSwordEquippedForBoss(player) end)
return false
end
local skillKey = (equippedTool == cachedSwordTool and cachedSwordM1Key ~= "") and cachedSwordM1Key or nil
if not skillKey then
if best and best.tool == equippedTool then
cachedSwordTool = equippedTool
cachedSwordM1Key = best.m1Key
cachedPrimaryWithMouse = (best.m1WithMouse == true)
else
local cat = getToolCategory(equippedTool)
if cat == "SW" then
cachedSwordTool = equippedTool
cachedSwordM1Key = "SW_" .. tn .. "_M1"
cachedPrimaryWithMouse = false
elseif cat == "DF" then
cachedSwordTool = equippedTool
cachedSwordM1Key = "DF_" .. normalizeDfSkillKeyName(tn) .. "_M1"
cachedPrimaryWithMouse = true
elseif cat == "FS" then
cachedSwordTool = equippedTool
cachedSwordM1Key = "FS_" .. tn .. "_M1"
cachedPrimaryWithMouse = true
else
return false
end
end
skillKey = cachedSwordM1Key
end
local now = tick()
if (m1BackoffUntil[skillKey] or 0) > now then
return false
end
if not bypassInterval and (now - lastM1DispatchTick) < M1_FIRE_INTERVAL then
return false
end
local skillAction = getSkillActionRemote()
if skillAction then
local capM1 = math.min(maxInFlightM1, 24)
local priCap = primaryCapOverride or capM1
if inFlightM1 >= capM1 or inFlightPrimaryM1 >= priCap or #activeM1Flights >= 24 then
return false
end
lastM1DispatchTick = now
inFlightM1 = inFlightM1 + 1
inFlightPrimaryM1 = inFlightPrimaryM1 + 1
m1Stats.fires = m1Stats.fires + 1
m1Stats.lastFireTick = now
m1Stats.lastSkillKey = skillKey
m1Stats.inFlight = inFlightM1
local withMouse = cachedPrimaryWithMouse
local m1HitCF = nil
if withMouse then
m1HitCF = getgenv()._BossAimHitCF
if typeof(m1HitCF) ~= "CFrame" then
local bPart = bossModel:FindFirstChild("HumanoidRootPart") or bossModel.PrimaryPart or bossModel:FindFirstChildWhichIsA("BasePart")
if bPart then
m1HitCF = CFrame.new(bPart.Position)
end
end
end
local flight = { co = nil, startT = now, softDone = false, done = false, isSec = false }
table.insert(activeM1Flights, flight)
m1Stats.liveFlights = #activeM1Flights
flight.co = task.spawn(function()
local okM1, resM1
if withMouse and typeof(m1HitCF) == "CFrame" then
okM1, resM1 = pcall(skillAction.InvokeServer, skillAction, skillKey, { MouseHit = m1HitCF })
else
okM1, resM1 = pcall(skillAction.InvokeServer, skillAction, skillKey)
end
if okM1 and resM1 == false then
m1RejectStreak[skillKey] = (m1RejectStreak[skillKey] or 0) + 1
if m1RejectStreak[skillKey] >= 6 and not m1SuccessSeen[skillKey] then
m1BackoffUntil[skillKey] = tick() + 12.0
m1RejectStreak[skillKey] = 0
end
elseif okM1 then
m1SuccessSeen[skillKey] = true
m1RejectStreak[skillKey] = 0
end
if not flight.softDone then
flight.softDone = true
inFlightM1 = math.max(0, inFlightM1 - 1)
inFlightPrimaryM1 = math.max(0, inFlightPrimaryM1 - 1)
m1Stats.inFlight = inFlightM1
end
flight.done = true
end)
return true
else
if (now - lastFallbackClickTick) >= 0.25 then
lastFallbackClickTick = now
lastM1DispatchTick = now
pcall(function() clickMouseAtSafeEdge(player) end)
return true
end
return false
end
end
if getgenv()._TestHubConnections then
for _, legacyKey in ipairs({ "SwordM1Heartbeat", "BossMeleeLockHeartbeat" }) do
if getgenv()._TestHubConnections[legacyKey] then
pcall(function() getgenv()._TestHubConnections[legacyKey]:Disconnect() end)
getgenv()._TestHubConnections[legacyKey] = nil
end
end
end
local lastHbEquipTick = 0
local lastHbBurstTick = 0
local lastValidBossTick = 0
local lastLockDirXZ = nil
local lastLockBossModel = nil
local smoothedAimPos = nil
local lastFlankAdjustTick = 0
local loadoutInitPending = false
local boundHrpMovers = setmetatable({}, { __mode = "k" })
local function stripHrpMoversOnce(hrpObj)
if not hrpObj then return end
for _, chObj in ipairs(hrpObj:GetChildren()) do
if (chObj:IsA("BodyVelocity") or chObj:IsA("LinearVelocity") or chObj:IsA("BodyPosition"))
and chObj.Name ~= "FreezeVelocity"
and chObj:GetAttribute("DontClear") ~= true then
pcall(chObj.Destroy, chObj)
end
end
end
local function ensureHrpMoverStripBound(hrpObj)
if not hrpObj or boundHrpMovers[hrpObj] then return end
boundHrpMovers[hrpObj] = true
stripHrpMoversOnce(hrpObj)
trackConnection("BossHrpMoverStrip", hrpObj.ChildAdded:Connect(function(chObj)
if getgenv()._TestHubBootGen ~= _myBootGen or getgenv()._InBossCombat ~= true then return end
if chObj:IsA("BodyVelocity") or chObj:IsA("LinearVelocity") or chObj:IsA("BodyPosition") then
task.defer(function()
if chObj and chObj.Parent
and getgenv()._TestHubBootGen == _myBootGen
and getgenv()._InBossCombat == true
and chObj.Name ~= "FreezeVelocity"
and chObj:GetAttribute("DontClear") ~= true then
pcall(chObj.Destroy, chObj)
end
end)
end
end))
end
local lastHbBossModel, lastHbBossType, lastHbBossRoot = nil, nil, nil
local lastHbErrTick = 0
trackConnection("BossCombatHeartbeat", RunService.Heartbeat:Connect(function(dt)
local okHb, errHb = pcall(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local now = tick()
sweepActiveM1Flights(now)
local activeBoss = getgenv()._ActiveM1Boss
if not (activeBoss and activeBoss.Parent) then
if lastHbBossModel ~= nil then
local lpEnd = Players.LocalPlayer
local humEnd = lpEnd and lpEnd.Character and lpEnd.Character:FindFirstChildOfClass("Humanoid")
if humEnd and not humEnd.AutoRotate then humEnd.AutoRotate = true end
getgenv()._InBossCombat = false
getgenv()._ActiveM1Boss = nil
getgenv()._ActiveM1BossAlive = false
end
lastHbBossModel, lastHbBossType, lastHbBossRoot = nil, nil, nil
smoothedAimPos = nil
m1Budget = 0
return
end
local bAliveHb = true
local cAliveC = getgenv()._CombatAliveCache
if type(cAliveC) == "table" and cAliveC.model == activeBoss and (now - (cAliveC.t or 0)) < 0.15
and (cAliveC.hum == nil or (cAliveC.hum.Parent ~= nil and cAliveC.hum.Health > 0)) then
bAliveHb = (cAliveC.alive == true)
else
local cHumHb = nil
if type(isBossModelAlive) == "function" then
local alv, _, hObj = isBossModelAlive(activeBoss)
bAliveHb = (alv == true)
cHumHb = hObj
else
cHumHb = activeBoss:FindFirstChildOfClass("Humanoid") or activeBoss:FindFirstChildWhichIsA("Humanoid", true)
if cHumHb and cHumHb.Health <= 0 then
bAliveHb = false
end
end
getgenv()._CombatAliveCache = { model = activeBoss, hum = cHumHb, alive = bAliveHb, t = now }
end
if not bAliveHb then
getgenv()._ActiveM1Boss = nil
getgenv()._ActiveM1BossAlive = false
getgenv()._InBossCombat = false
getgenv()._BossRootCache = nil
getgenv()._HudBossCheckCache = nil
getgenv()._BossAimPart = nil
getgenv()._BossAimHitCF = nil
local lpDead = Players.LocalPlayer
local humDead = lpDead and lpDead.Character and lpDead.Character:FindFirstChildOfClass("Humanoid")
if humDead and not humDead.AutoRotate then humDead.AutoRotate = true end
lastHbBossModel, lastHbBossType, lastHbBossRoot = nil, nil, nil
smoothedAimPos = nil
m1Budget = 0
return
end
if getgenv()._ActiveM1BossAlive == true then
lastValidBossTick = now
elseif (now - lastValidBossTick) >= 0.35 then
m1Budget = 0
return
end
local lp = Players.LocalPlayer
local ch = lp and lp.Character
local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if not (hrp and hum and hum.Health > 0) then
m1Budget = 0
return
end
local isFrame1Boss = false
if activeBoss ~= lastHbBossModel or lastHbBossType == nil then
isFrame1Boss = true
lastHbBossModel = activeBoss
lastHbBossType = (type(getgenv()._ClassifySeaBossModel) == "function" and select(1, getgenv()._ClassifySeaBossModel(activeBoss))) or nil
lastHbBossRoot = nil
m1Budget = math.max(m1Budget, 3)
end
local bossTypeHb = lastHbBossType
local bRoot = lastHbBossRoot
if not (bRoot and bRoot.Parent and bRoot:IsDescendantOf(activeBoss)) then
bRoot = (type(getgenv()._ResolveBossRootPart) == "function" and getgenv()._ResolveBossRootPart(activeBoss, bossTypeHb))
or activeBoss:FindFirstChild("HumanoidRootPart")
or activeBoss.PrimaryPart
or activeBoss:FindFirstChild("RootPart")
or activeBoss:FindFirstChildWhichIsA("BasePart")
lastHbBossRoot = bRoot
end
if not bRoot then return end
if bRoot.Position.Y <= -120 then
getgenv()._ActiveM1Boss = nil
getgenv()._ActiveM1BossAlive = false
getgenv()._InBossCombat = false
getgenv()._BossRootCache = nil
getgenv()._HudBossCheckCache = nil
getgenv()._BossAimPart = nil
getgenv()._BossAimHitCF = nil
if hum and not hum.AutoRotate then hum.AutoRotate = true end
lastHbBossModel, lastHbBossType, lastHbBossRoot = nil, nil, nil
smoothedAimPos = nil
m1Budget = 0
return
end
local aimPart = (type(getBossCombatAimPart) == "function" and getBossCombatAimPart(bRoot, hrp.Position)) or bRoot
local aimPos = aimPart.Position
if getgenv().AutoSeaKing == true and not getgenv()._IsLootingChests then
if hrp.Anchored then hrp.Anchored = false end
if hum.Sit then hum.Sit = false end
if hum.PlatformStand then hum.PlatformStand = false end
if hum.AutoRotate then hum.AutoRotate = false end
local humSt = hum:GetState()
if humSt == Enum.HumanoidStateType.Physics or humSt == Enum.HumanoidStateType.FallingDown or humSt == Enum.HumanoidStateType.Ragdoll then
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
end
ensureHrpMoverStripBound(hrp)
local freeze = hrp:FindFirstChild("FreezeVelocity")
if not freeze then
freeze = Instance.new("BodyVelocity")
freeze.Name = "FreezeVelocity"
freeze:SetAttribute("DontClear", true)
freeze.P = 5000
freeze.MaxForce = Vector3.new(1e6, 1e6, 1e6)
freeze.Velocity = Vector3.zero
freeze.Parent = hrp
else
if freeze:GetAttribute("DontClear") ~= true then
freeze:SetAttribute("DontClear", true)
end
freeze.P = 5000
freeze.MaxForce = Vector3.new(1e6, 1e6, 1e6)
freeze.Velocity = Vector3.zero
end
local dtSmooth = math.clamp(dt or 0.033, 0.008, 0.08)
if lastLockBossModel ~= activeBoss then
stripHrpMoversOnce(hrp)
smoothedAimPos = aimPos
elseif not smoothedAimPos or (smoothedAimPos - aimPos).Magnitude > 22 then
smoothedAimPos = aimPos
else
smoothedAimPos = smoothedAimPos:Lerp(aimPos, math.clamp(dtSmooth * 16, 0.12, 0.55))
end
local smoothPos = smoothedAimPos or aimPos
local curDXZ = Vector3.new(hrp.Position.X - smoothPos.X, 0, hrp.Position.Z - smoothPos.Z)
local rearDirXZ = nil
local lv = bRoot.CFrame.LookVector
local rVec = Vector3.new(-lv.X, 0, -lv.Z)
if rVec.X == rVec.X and rVec.Z == rVec.Z and rVec.Magnitude > 0.2 then
rearDirXZ = rVec.Unit
end
if lastLockBossModel ~= activeBoss or not lastLockDirXZ or curDXZ.Magnitude > 28 then
lastLockDirXZ = rearDirXZ or ((curDXZ.Magnitude > 0.5) and curDXZ.Unit or Vector3.new(0, 0, 1))
lastLockBossModel = activeBoss
lastFlankAdjustTick = now
elseif rearDirXZ and (now - lastFlankAdjustTick) >= 0.4 and lastLockDirXZ:Dot(rearDirXZ) < 0.7 then
local blendedDir = lastLockDirXZ:Lerp(rearDirXZ, math.clamp(dtSmooth * 6, 0.08, 0.35))
if blendedDir.Magnitude > 0.1 then
lastLockDirXZ = blendedDir.Unit
end
lastFlankAdjustTick = now
end
local halfExtent = math.max(aimPart.Size.X, aimPart.Size.Z) * 0.5
local distOffset, targetY
if bossTypeHb == "Hydra" then
distOffset = math.clamp(halfExtent * 0.48, 5.0, 8.2)
targetY = math.max(smoothPos.Y + 2.0, 12)
else
distOffset = math.clamp(halfExtent * 0.42, 3.8, 6.2)
targetY = math.max(smoothPos.Y, 9)
end
local desiredPos = Vector3.new(smoothPos.X + lastLockDirXZ.X * distOffset, targetY, smoothPos.Z + lastLockDirXZ.Z * distOffset)
local lookPt = Vector3.new(smoothPos.X, desiredPos.Y, smoothPos.Z)
local targetCF = ((lookPt - desiredPos).Magnitude > 0.05) and CFrame.lookAt(desiredPos, lookPt) or CFrame.new(desiredPos)
local posErr = (hrp.Position - desiredPos).Magnitude
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
if posErr > 22 then
hrp.CFrame = targetCF
elseif posErr > 0.25 or hrp.CFrame.LookVector:Dot(targetCF.LookVector) < 0.996 then
hrp.CFrame = hrp.CFrame:Lerp(targetCF, math.clamp(dtSmooth * 20, 0.18, 0.65))
end
local leadPos = aimPos
local okVel, aimVel = pcall(function() return aimPart.AssemblyLinearVelocity end)
if okVel and typeof(aimVel) == "Vector3" then
local spd = aimVel.Magnitude
if spd >= 2 then
local clampedVel = (spd > 80) and (aimVel.Unit * 80) or aimVel
local leadT = math.clamp((tonumber(lastPingMs) or 150) / 2000, 0.02, 0.14)
leadPos = aimPos + (clampedVel * leadT)
end
end
local aimDir = leadPos - desiredPos
local aimHitCF = (aimDir.Magnitude > 0.1) and CFrame.new(leadPos, leadPos + aimDir.Unit) or CFrame.new(leadPos)
getgenv()._BossAimHitCF = aimHitCF
getgenv()._BossAimPart = aimPart
getgenv()._BossAimHitCFTick = now
getgenv()._BossAimHitCFBoss = activeBoss
_G.MouseHit = aimHitCF
if type(gameEnvG) == "table" then
gameEnvG.MouseHit = aimHitCF
end
end
local isStoringHb = (getgenv()._IsStoringFruit == true and (now - (getgenv()._IsStoringFruitTick or 0)) < 10.0)
if isStoringHb or getgenv()._IsLootingChests or getgenv()._IsEmergencyHealing then
m1Budget = 0
return
end
local bossDist = (hrp.Position - aimPos).Magnitude
local halfExtentHb = math.max(aimPart.Size.X, aimPart.Size.Z) * 0.5
local surfaceDist = math.max(0, bossDist - halfExtentHb)
local tool = (cachedSwordTool and cachedSwordTool.Parent == ch) and cachedSwordTool or ch:FindFirstChildOfClass("Tool")
local best = (type(getgenv()._GetBestBossPrimaryWeapon) == "function" and getgenv()._GetBestBossPrimaryWeapon(lp)) or nil
local wantTool = best and best.tool or nil
local toolMismatch = (not tool) or (wantTool and tool ~= wantTool) or (not wantTool and tool ~= cachedSwordTool and getToolCategory(tool) ~= "SW")
if toolMismatch then
if (now - lastHbEquipTick) >= 0.25 then
lastHbEquipTick = now
pcall(function() tool = ensureSwordEquippedForBoss(lp) end)
end
end
if bossDist <= 95 and (isFrame1Boss or (now - lastHbBurstTick) >= 0.045) then
lastHbBurstTick = now
local burstAimPos = (typeof(getgenv()._BossAimHitCF) == "CFrame" and getgenv()._BossAimHitCF.Position) or aimPos
triggerAllCombatBurstSkills(lp, hrp, tool, burstAimPos)
end
if surfaceDist > 52 then
return
end
updateAdaptiveM1Pipeline(now)
if cachedLoadoutTick == 0 and not loadoutInitPending then
loadoutInitPending = true
task.spawn(function()
pcall(refreshCombatLoadoutCache, lp, tick())
loadoutInitPending = false
end)
end
m1Budget = math.min(m1Budget + (math.clamp(dt or 0.05, 0.005, 0.15) * targetHps), m1BudgetCap)
local toFire = math.floor(m1Budget)
if toFire < 1 then return end
local curAimHitCF = getgenv()._BossAimHitCF
local primaryCat = (best and best.cat) or (tool and getToolCategory(tool)) or "SW"
local dfKeyHb = normalizeDfSkillKeyName(cachedDfToolName)
local canWeaveDf = (primaryCat ~= "DF") and dfKeyHb ~= nil and cachedDfHasM1 == true and cachedDfStat >= 100 and surfaceDist <= 52
local canWeaveFs = (primaryCat ~= "FS") and cachedFsToolName ~= nil and cachedFsHasM1 == true and cachedFsStat >= 100 and surfaceDist <= 32
local hasAnyWeave = (canWeaveDf or canWeaveFs)
local capM1Now = math.min(maxInFlightM1, 24)
local skipWeakSwM1 = (primaryCat == "SW" and cachedSwStat < 50 and hasAnyWeave)
local dominantDf = (canWeaveDf and primaryCat == "SW" and cachedDfStat >= (math.max(1, cachedSwStat) * 1.5))
local dominantFs = (canWeaveFs and primaryCat == "SW" and cachedFsStat >= (math.max(1, cachedSwStat) * 1.5))
local primarySlotCap = (dominantDf or dominantFs)
and math.max(4, math.floor(capM1Now * 0.25))
or (hasAnyWeave and math.max(6, math.floor(capM1Now * 0.60)) or capM1Now)
local dfStrongerThanPrimary = (canWeaveDf and primaryCat == "SW" and cachedDfStat >= cachedSwStat)
local fsStrongerThanPrimary = (canWeaveFs and primaryCat == "SW" and cachedFsStat >= cachedSwStat)
local firedPrimary = 0
local firedSec = 0
if dfStrongerThanPrimary then
local dfShots = dominantDf and toFire or math.max(1, math.ceil(toFire * 0.5))
for _ = 1, dfShots do
if inFlightM1 >= capM1Now or #activeM1Flights >= 24 then break end
if fireSecondaryM1("DF_" .. dfKeyHb .. "_M1", curAimHitCF, "DF") then
firedSec = firedSec + 1
else
break
end
end
end
if fsStrongerThanPrimary then
local fsShots = dominantFs and toFire or math.max(1, math.ceil(toFire * 0.5))
for _ = 1, fsShots do
if inFlightM1 >= capM1Now or #activeM1Flights >= 24 then break end
if fireSecondaryM1("FS_" .. cachedFsToolName .. "_M1", curAimHitCF, "FS") then
firedSec = firedSec + 1
else
break
end
end
end
local primaryRangeOk = (primaryCat == "DF" and surfaceDist <= 52)
or (primaryCat == "FS" and surfaceDist <= 32)
or (surfaceDist <= 36)
if not skipWeakSwM1 and primaryRangeOk and tool and tool.Parent == ch then
for _ = 1, toFire do
if inFlightM1 >= capM1Now or inFlightPrimaryM1 >= primarySlotCap or #activeM1Flights >= 24 then break end
if triggerSingleSwordM1(lp, ch, tool, activeBoss, true, best, primarySlotCap) then
firedPrimary = firedPrimary + 1
else
break
end
end
end
if not dfStrongerThanPrimary and canWeaveDf then
local remDf = math.max(1, toFire - firedSec)
for _ = 1, remDf do
if inFlightM1 >= capM1Now or #activeM1Flights >= 24 then break end
if fireSecondaryM1("DF_" .. dfKeyHb .. "_M1", curAimHitCF, "DF") then
firedSec = firedSec + 1
else
break
end
end
end
if not fsStrongerThanPrimary and canWeaveFs then
local remFs = math.max(1, toFire - firedSec)
for _ = 1, remFs do
if inFlightM1 >= capM1Now or #activeM1Flights >= 24 then break end
if fireSecondaryM1("FS_" .. cachedFsToolName .. "_M1", curAimHitCF, "FS") then
firedSec = firedSec + 1
else
break
end
end
end
local firedAny = firedPrimary + firedSec
if firedAny > 0 then
m1Budget = math.max(0, m1Budget - math.min(toFire, firedAny))
end
end)
if not okHb and (tick() - lastHbErrTick) >= 5.0 then
lastHbErrTick = tick()
getgenv()._LastLoopError = { loop = "BossCombatHeartbeat", err = tostring(errHb), t = lastHbErrTick }
end
end))
local lastBossAliveTick = 0
while getgenv()._TestHubBootGen == _myBootGen do
local isEnabled = (getgenv().AutoSeaKing == true or getgenv().AutoS == true or Settings.autoskhd == true or Settings.autoskillsea == true)
local skRoot, bossHpNow, bossModel = nil, 0, nil
if type(getBossRoot) == "function" then
skRoot, bossHpNow, bossModel = getBossRoot()
end
if skRoot and not bossModel then
bossModel = (type(getgenv()._ResolveBossModelFromPart) == "function" and select(1, getgenv()._ResolveBossModelFromPart(skRoot))) or skRoot.Parent
end
local bossAlive = (skRoot ~= nil and bossModel ~= nil)
if bossAlive then
lastBossAliveTick = tick()
getgenv()._ActiveM1BossAlive = true
elseif (tick() - lastBossAliveTick) >= 0.35 then
getgenv()._ActiveM1BossAlive = false
end
if bossAlive and getgenv()._IsLootingChests then
getgenv()._IsLootingChests = false
end
local isStoringLoop = (getgenv()._IsStoringFruit == true and (tick() - (getgenv()._IsStoringFruitTick or 0)) < 10.0)
if isEnabled and bossAlive and not isStoringLoop then
pcall(function()
local player = game.Players.LocalPlayer
local char = player.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if char and hrp then
local charHum = char:FindFirstChildOfClass("Humanoid")
if not charHum or charHum.Health <= 0 then
getgenv()._ActiveM1Boss = nil
getgenv()._ActiveM1BossAlive = false
return
end
getgenv()._IsEmergencyHealing = false
local isNewBoss = (getgenv()._ActiveM1Boss ~= bossModel)
getgenv()._ActiveM1Boss = bossModel
local nowT = tick()
if cachedLoadoutTick == 0 or (nowT - cachedLoadoutTick) >= 2.0 then
refreshCombatLoadoutCache(player, nowT)
end
if (nowT - lastAimRehookTick) >= 5.0 then
lastAimRehookTick = nowT
ensureBossAimCallbacksHooked()
end
local best = (type(getgenv()._GetBestBossPrimaryWeapon) == "function" and getgenv()._GetBestBossPrimaryWeapon(player)) or nil
local prevEq = char:FindFirstChildOfClass("Tool")
local equippedTool = prevEq
local needEquip = (not equippedTool) or (equippedTool.Parent ~= char)
or (best and best.tool and equippedTool ~= best.tool)
or ((not best or not best.tool) and equippedTool ~= cachedSwordTool and getToolCategory(equippedTool) ~= "SW")
if needEquip then
equippedTool = ensureSwordEquippedForBoss(player)
if equippedTool ~= prevEq and equippedTool ~= nil and type(ensureHakiState) == "function" then
pcall(ensureHakiState, true)
lastBossHakiTick = nowT
end
end
if equippedTool and equippedTool.Parent == char then
local eqName = tostring(equippedTool.Name or "")
local isNonCombatTool = (eqName == "LegacyPose" or eqName == "Cyborg" or eqName == "None"
or eqName:match("Fruit$") ~= nil or equippedTool:FindFirstChild("DevilFruit") ~= nil)
if isNonCombatTool then
if cachedSwordTool == equippedTool then
cachedSwordTool = nil
cachedSwordM1Key = ""
end
elseif equippedTool ~= cachedSwordTool then
if best and best.tool == equippedTool then
cachedSwordTool = equippedTool
cachedSwordM1Key = best.m1Key
cachedPrimaryWithMouse = (best.m1WithMouse == true)
else
local cat = getToolCategory(equippedTool)
if cat == "SW" or cat == "DF" or cat == "FS" then
cachedSwordTool = equippedTool
local eqKeyName = (cat == "DF") and normalizeDfSkillKeyName(eqName) or eqName
cachedSwordM1Key = cat .. "_" .. eqKeyName .. "_M1"
cachedPrimaryWithMouse = (cat == "DF" or cat == "FS")
end
end
end
local aimPart = (type(getBossCombatAimPart) == "function" and getBossCombatAimPart(skRoot, hrp.Position)) or skRoot
local aimPos = aimPart.Position
local hbFresh = (getgenv()._BossAimHitCFBoss == bossModel) and ((nowT - (getgenv()._BossAimHitCFTick or 0)) < 0.15) and (typeof(getgenv()._BossAimHitCF) == "CFrame")
if not hbFresh then
local aimDir = aimPos - hrp.Position
local aimHitCF = (aimDir.Magnitude > 0.1) and CFrame.new(aimPos, aimPos + aimDir.Unit) or CFrame.new(aimPos)
getgenv()._BossAimHitCF = aimHitCF
getgenv()._BossAimPart = aimPart
_G.MouseHit = aimHitCF
if type(gameEnvG) == "table" then
gameEnvG.MouseHit = aimHitCF
end
end
getgenv()._ActiveBossLastHp = bossHpNow
local animator = ensureAnimatorTurboBound(charHum)
if animator and (nowT - lastAnimBoostTick) >= 0.5 then
lastAnimBoostTick = nowT
pcall(function()
for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
if track.Speed < 7 and isSwordSwingTrack(track) then
track:AdjustSpeed(8)
end
end
end)
end
local bossDist = (hrp.Position - aimPos).Magnitude
if type(ensureHakiState) == "function" and (isNewBoss or (bossDist <= 75 and (nowT - lastBossHakiTick) >= 8.0)) then
lastBossHakiTick = nowT
pcall(ensureHakiState, true)
end
if bossDist <= 55 then
pcall(function()
local cam = workspace.CurrentCamera
if cam and cam.CameraType == Enum.CameraType.Custom then
local camPos = cam.CFrame.Position
if (camPos - aimPos).Magnitude >= 3 then
cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(camPos, aimPos), 0.25)
end
end
end)
end
if bossDist <= 95 then
local burstAimPos = (typeof(getgenv()._BossAimHitCF) == "CFrame" and getgenv()._BossAimHitCF.Position) or aimPos
triggerAllCombatBurstSkills(player, hrp, equippedTool, burstAimPos)
end
end
else
getgenv()._ActiveM1Boss = nil
getgenv()._ActiveM1BossAlive = false
end
end)
task.wait(0.05)
else
local nowIdle = tick()
if (nowIdle - lastBossAliveTick) >= 0.35 then
getgenv()._ActiveM1Boss = nil
getgenv()._ActiveM1BossAlive = false
getgenv()._BossAimPart = nil
getgenv()._BossAimHitCF = nil
end
local sinceBossSeen = nowIdle - math.max(lastBossAliveTick, getgenv()._LastBossSeenTick or 0)
local entryIdleC = nowIdle - (getgenv()._ServerEntryTick or nowIdle)
local imminentIdleC = (getgenv()._LastImminentBossTick ~= nil and (nowIdle - getgenv()._LastImminentBossTick) < 25.0)
if sinceBossSeen < 12.0 or entryIdleC < 10.0 or imminentIdleC then
task.wait(0.08)
else
task.wait(0.30)
end
end
end
end)
startAutoAimSkillLoop = function(forceRestart)
getgenv().AutoS = true
Settings.autoskillsea = true
if not forceRestart and getgenv()._AutoSkillLoopAlive and getgenv()._AutoSkillLoopBootGen == _myBootGen then
return
end
getgenv()._AutoSkillLoopGen = (getgenv()._AutoSkillLoopGen or 0) + 1
local myGen = getgenv()._AutoSkillLoopGen
getgenv()._AutoSkillLoopAlive = true
getgenv()._AutoSkillLoopBootGen = _myBootGen
task.spawn(function()
while Settings.autoskillsea and getgenv()._AutoSkillLoopGen == myGen and getgenv()._TestHubBootGen == _myBootGen do
task.wait(0.45)
pcall(function()
local player = game.Players.LocalPlayer
local char = player.Character
if not char or not char:FindFirstChild("HumanoidRootPart") then return end
local hum = char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then return end
getgenv()._IsEmergencyHealing = false
ensureSwordEquippedForBoss(player)
local skRoot = getBossRoot()
if not skRoot then return end
if type(ensureHakiState) == "function" then
ensureHakiState()
end
end)
end
if getgenv()._AutoSkillLoopGen == myGen then
getgenv()._AutoSkillLoopAlive = false
end
end)
end
addLockedOnToggle(sTab, {
Name = "Auto Sword M1 HD+SK [Locked ON]",
SettingKey = "autoskillsea",
GlobalKey = "AutoS",
OnActive = function(allowForce)
startAutoAimSkillLoop(allowForce)
end
})
Settings.autoskhd = true
getgenv().AutoSeaKing = true
startAutoSeaKingLoop = function(forceRestart)
getgenv().AutoSeaKing = true
Settings.autoskhd = true
if not forceRestart and getgenv()._AutoSeaKingLoopAlive and getgenv()._AutoSeaKingLoopBootGen == _myBootGen then
return
end
getgenv()._AutoSeaKingLoopGen = (getgenv()._AutoSeaKingLoopGen or 0) + 1
local myGen = getgenv()._AutoSeaKingLoopGen
getgenv()._AutoSeaKingLoopAlive = true
getgenv()._AutoSeaKingLoopBootGen = _myBootGen
task.spawn(function()
local _configuredCombatHum = nil
local _lastSeenBossModel = nil
local _lastEngagedBossType = nil
local _lastStreamPos = nil
local _lastStreamTick = 0
local _streamInFlight = false
local function requestStreamNonBlocking(pl, pos)
if _streamInFlight or not pl or not pos then return end
local nowS = tick()
if (nowS - _lastStreamTick) < 4.0 and _lastStreamPos and (pos - _lastStreamPos).Magnitude <= 120 then
return
end
_streamInFlight = true
_lastStreamTick = nowS
_lastStreamPos = pos
task.spawn(function()
pcall(function() pl:RequestStreamAroundAsync(pos, 1.5) end)
_streamInFlight = false
end)
end
local _landRayParams = RaycastParams.new()
_landRayParams.FilterType = Enum.RaycastFilterType.Exclude
local _ambOverlapParams = OverlapParams.new()
_ambOverlapParams.FilterType = Enum.RaycastFilterType.Exclude
local _waitReadyStartTick = nil
local newWeak = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
while getgenv().AutoSeaKing and getgenv()._AutoSeaKingLoopGen == myGen and getgenv()._TestHubBootGen == _myBootGen do
local _hadBossThisTick = false
pcall(function()
local player = game.Players.LocalPlayer
getgenv()._CountedDeadBoss = getgenv()._CountedDeadBoss or newWeak()
getgenv()._ReportedDeadBoss = getgenv()._ReportedDeadBoss or newWeak()
local ws = game:GetService("Workspace")
local workspaceIsland = ws:FindFirstChild("Island")
local smP = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(false)) or {
hasAlive = false, hasDead = false, hasAnySmChest = false, hasUnopenedSmChest = false,
smTotalChests = 0, smLootedChests = 0, smUnopenedChests = 0, bossType = "Sea King"
}
local seaKing = (smP.aliveType == "Sea King" and smP.aliveModel) or (smP.deadType == "Sea King" and smP.deadModel) or nil
local hydra = (smP.aliveType == "Hydra" and smP.aliveModel) or (smP.deadType == "Hydra" and smP.deadModel) or nil
local skHealth = (smP.hasAlive and smP.aliveType == "Sea King") and (smP.aliveHp or 1) or 0
local hydraHealth = (smP.hasAlive and smP.aliveType == "Hydra") and (smP.aliveHp or 1) or 0
if seaKing and skHealth > 0 then
getgenv()._CountedDeadBoss[seaKing] = nil
getgenv()._ReportedDeadBoss[seaKing] = nil
end
if hydra and hydraHealth > 0 then
getgenv()._CountedDeadBoss[hydra] = nil
getgenv()._ReportedDeadBoss[hydra] = nil
getgenv()._LastHydraZeroHpTick = nil
end
local bossRoot, _, bossModelNow, bossTypeNow = getBossRoot()
_hadBossThisTick = (bossRoot ~= nil)
local seaChests = {}
if not bossRoot then
seaChests = getSeaBossChests()
end
if bossRoot and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
stop()
local nowEng = tick()
getgenv()._InBossCombat = true
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
_waitReadyStartTick = nil
getgenv()._BossWasPresentInServer = true
getgenv()._LastBossSeenTick = nowEng
getgenv()._LastBossKilledTick = nil
getgenv()._PostBossKillWaitStart = nil
getgenv()._PostBossKillHopReadyTick = nil
local engagedBossTypeNow = bossTypeNow
if not bossModelNow or not engagedBossTypeNow then
local resM, resT = nil, nil
if type(getgenv()._ResolveBossModelFromPart) == "function" then
resM, resT = getgenv()._ResolveBossModelFromPart(bossRoot)
end
bossModelNow = bossModelNow or resM or bossRoot.Parent
engagedBossTypeNow = engagedBossTypeNow or resT
end
getgenv()._LastSmBossPos = bossRoot.Position
getgenv()._LastSeaBossPos = bossRoot.Position
if bossModelNow then
local smTypeNow = (engagedBossTypeNow == "Hydra") and "Hydra" or "Sea King"
engagedBossTypeNow = smTypeNow
getgenv()._LastKilledBossType = smTypeNow
getgenv()._SmWasPresentInServer = true
getgenv()._LastSmSeenTick = nowEng
getgenv()._LastSmKilledTick = nil
getgenv()._LastHydraZeroHpTick = nil
getgenv()._LastSkCorpseTick = nil
getgenv()._LastSmModelRemovedTick = nil
getgenv()._SmLootedCycle = false
getgenv()._SmUnleashedCleared = false
getgenv()._UnleashedAmbushStartTick = nil
getgenv()._EmptyUnleashedReported = false
getgenv()._SmKilledType = smTypeNow
end
if bossModelNow ~= _lastSeenBossModel then
local prevEngagedType = _lastEngagedBossType
local sameBossGroup = (prevEngagedType ~= nil)
_lastSeenBossModel = bossModelNow
_lastEngagedBossType = engagedBossTypeNow
local inGraceSwitch = (getgenv()._PostLootMultiChestGraceUntil ~= nil and nowEng < getgenv()._PostLootMultiChestGraceUntil)
if not getgenv()._IsLootingChests and #seaChests == 0 then
getgenv()._HasLootedPostKillChest = false
if engagedBossTypeNow then
if type(getgenv()._ConfirmedLootCountByBoss) == "table" then
getgenv()._ConfirmedLootCountByBoss[engagedBossTypeNow] = 0
end
if type(getgenv()._WaveChestTotalByBoss) == "table" then
getgenv()._WaveChestTotalByBoss[engagedBossTypeNow] = 0
end
end
if sameBossGroup and not inGraceSwitch then
getgenv()._ConfirmedLootCount = 0
getgenv()._CurrentWaveChestTotal = 0
if type(getgenv()._LootedChestKeysByJob) == "table" then
local jRawClr = tostring(game.JobId or "")
getgenv()._LootedChestKeysByJob[jRawClr] = nil
local jNormClr = (ApiClient and type(ApiClient.NormalizeJobId) == "function" and ApiClient:NormalizeJobId(jRawClr)) or jRawClr:lower()
if jNormClr ~= "" then
getgenv()._LootedChestKeysByJob[jNormClr] = nil
end
end
getgenv()._NotifiedLootedChests = newWeak()
getgenv()._LastChestLootNotif = ""
getgenv()._PostLootMultiChestGraceUntil = nil
getgenv()._PendingLootedBossTypes = nil
end
end
end
local charHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
if bossModelNow and charHum and charHum.Health > 0 then
getgenv()._ActiveM1Boss = bossModelNow
getgenv()._ActiveM1BossAlive = true
end
local hrp = player.Character.HumanoidRootPart
local aimPart = (type(getBossCombatAimPart) == "function" and getBossCombatAimPart(bossRoot, hrp.Position)) or bossRoot
local aimPos = aimPart.Position
getgenv()._LastSmBossPos = aimPos
getgenv()._LastSeaBossPos = aimPos
local halfExtent = math.max(aimPart.Size.X, aimPart.Size.Z) * 0.5
local distOffset, targetY
if engagedBossTypeNow == "Hydra" then
distOffset = math.clamp(halfExtent * 0.48, 5.0, 8.2)
targetY = math.max(aimPos.Y + 2.0, 12)
else
distOffset = math.clamp(halfExtent * 0.42, 3.8, 6.2)
targetY = math.max(aimPos.Y, 9)
end
if charHum and charHum.MaxHealth > 0 then
if _configuredCombatHum ~= charHum then
_configuredCombatHum = charHum
pcall(function()
charHum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
charHum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
end)
end
end
getgenv()._IsEmergencyHealing = false
if getgenv()._ActiveM1Boss ~= bossModelNow or (hrp.Position - aimPos).Magnitude > 35 then
local targetPos = Vector3.new(aimPos.X, targetY, aimPos.Z + distOffset)
local targetCombatCF = CFrame.lookAt(targetPos, Vector3.new(aimPos.X, targetPos.Y, aimPos.Z))
hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
hrp.CFrame = targetCombatCF
end
else
if type(getgenv()._CheckLootingWatchdog) == "function" then
getgenv()._CheckLootingWatchdog()
end
local nowPre = tick()
local sinceSeenPre = nowPre - (getgenv()._LastBossSeenTick or 0)
local recentlyRespawned = (nowPre - (getgenv()._LastRespawnTick or 0)) < 35.0
local repPre = game:GetService("ReplicatedStorage")
local smAttrPre = nil
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smAttrPre = getgenv()._ReadSafeSeaMonsterTimerText()
else
smAttrPre = repPre:GetAttribute("SeaMonsterSpawnText")
end
local smUnleashedPre = isUnleashedTimerText(smAttrPre)
local isHydraContext = (getgenv()._LastKilledBossType == "Hydra" or getgenv()._SmKilledType == "Hydra")
local respawnFastChase = recentlyRespawned and (sinceSeenPre < 12.0)
local smHasValidCountdownPre = (not respawnFastChase) and (not smUnleashedPre) and (parseValidCountdownSeconds(smAttrPre) ~= nil)
if smP.hasDead and smP.deadType == "Hydra" and not getgenv()._LastHydraZeroHpTick then
getgenv()._LastHydraZeroHpTick = nowPre
end
local skDiedNow = (smP.hasDead and smP.deadType == "Sea King")
local hdPhaseGuardLoop = (getgenv()._SmWasPresentInServer == true and hasActiveSeaBossIsland() and not smP.hasAnySmChest)
local hdElLoop = (getgenv()._LastHydraZeroHpTick ~= nil) and (nowPre - getgenv()._LastHydraZeroHpTick) or 0
local hdDiedDoneNow = (smP.hasDead and smP.deadType == "Hydra" and (smP.smUnopenedChests > 0 or ((not hdPhaseGuardLoop) and smP.deadSunk) or (hdPhaseGuardLoop and smP.deadSunk and hdElLoop >= 12.0) or hdElLoop >= 15.0))
local smHydraWindow = hasActiveSeaBossIsland() and 22.0 or 15.0
local smHydraTransLoop = (getgenv()._SmWasPresentInServer == true)
and (not getgenv()._SmLootedCycle)
and (getgenv()._SmUnleashedCleared ~= true)
and (getgenv()._SmKilledType == "Hydra")
and (not smHasValidCountdownPre)
and (not hdDiedDoneNow)
and ((nowPre - (getgenv()._LastSmSeenTick or 0)) < smHydraWindow)
local maxChaseWindow = 1.8
if smHydraTransLoop or isHydraContext then
maxChaseWindow = smHydraWindow
elseif recentlyRespawned and workspace.StreamingEnabled then
maxChaseWindow = 35.0
end
local transAnchorPos = getgenv()._LastSmBossPos or getgenv()._LastSeaBossPos
local nonHydraTransOk = (not smHasValidCountdownPre)
and (not skDiedNow)
and (not hdDiedDoneNow)
and (sinceSeenPre < maxChaseWindow)
local recentBossTransition = getgenv()._BossWasPresentInServer
and (not getgenv()._HasLootedPostKillChest)
and (smHydraTransLoop or nonHydraTransOk)
and (#seaChests == 0)
and (transAnchorPos ~= nil)
if recentBossTransition and (smHydraTransLoop or smUnleashedPre or hasActiveSeaBossIsland() or recentlyRespawned) and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
stop()
local holdY = isHydraContext and math.max(transAnchorPos.Y + 8, 18) or math.clamp(transAnchorPos.Y + 4, 12, 22)
local holdPos = Vector3.new(transAnchorPos.X, holdY, transAnchorPos.Z + 8)
local holdLook = Vector3.new(transAnchorPos.X, holdY, transAnchorPos.Z)
requestStreamNonBlocking(player, holdPos)
local inFlickerGrace = (sinceSeenPre < 0.35 and getgenv()._ActiveM1Boss ~= nil and getgenv()._ActiveM1Boss.Parent ~= nil)
if not inFlickerGrace then
local cHold = player.Character
local hrpHold = cHold and cHold:FindFirstChild("HumanoidRootPart")
if hrpHold and hrpHold.Parent then
hrpHold.AssemblyLinearVelocity = Vector3.zero
hrpHold.AssemblyAngularVelocity = Vector3.zero
if (hrpHold.Position - holdPos).Magnitude > 2.5 then
hrpHold.CFrame = CFrame.lookAt(holdPos, holdLook)
end
end
end
getgenv()._InBossCombat = false
return
end
if getgenv()._InBossCombat or (getgenv()._BossWasPresentInServer and not getgenv()._HasLootedPostKillChest) then
getgenv()._InBossCombat = false
local lastSeenRef = getgenv()._LastBossSeenTick or nowPre
local nowKill = math.max(nowPre - 2.0, math.min(nowPre, lastSeenRef))
if not getgenv()._PostBossKillWaitStart then
getgenv()._PostBossKillWaitStart = nowKill
getgenv()._LastBossKilledTick = nowKill
markPostBossKillHopCooldown(3.0)
end
if getgenv()._SmWasPresentInServer and (not getgenv()._SmLootedCycle) and getgenv()._SmUnleashedCleared ~= true and (not smP.hasAlive) then
getgenv()._LastSmKilledTick = getgenv()._LastSmKilledTick or nowKill
end
end
getgenv()._InBossCombat = false
getgenv()._IsEmergencyHealing = false
if sinceSeenPre >= 0.35 then
getgenv()._BossAimPart = nil
getgenv()._BossAimHitCF = nil
end
local timeSinceBossKillPre = tick() - (getgenv()._PostBossKillWaitStart or 0)
local isWaitingChestPre = (getgenv()._PostBossKillWaitStart ~= nil and timeSinceBossKillPre < 12 and not getgenv()._HasLootedPostKillChest)
local smAttr = smAttrPre
local isSmUnleashed = isUnleashedTimerText(smAttr)
local smClearedLoop = (type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer()) or false
local shouldKeepChasingBoss = (not smClearedLoop)
and (getgenv()._SmWasPresentInServer == true)
and (not getgenv()._SmLootedCycle)
and hasActiveSeaBossIsland()
and ((tick() - (getgenv()._LastSmSeenTick or 0)) < 22.0)
if smClearedLoop and not shouldKeepChasingBoss then
isSmUnleashed = false
end
local isSeaBossUnleashed = isSmUnleashed or shouldKeepChasingBoss
local charHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local isOverSafeLand = false
if charHrp and charHrp.Position.Y >= 6 then
pcall(function()
local nowRayL = tick()
local gRayL = getgenv()._GroundRayCache
if type(gRayL) == "table" and gRayL.hrp == charHrp and (nowRayL - (gRayL.t or 0)) < 0.35 and (charHrp.Position - gRayL.pos).Magnitude < 4 then
isOverSafeLand = (gRayL.solid == true)
else
local ignoreList = {player.Character}
if safePlatform and safePlatform.Parent then
table.insert(ignoreList, safePlatform)
end
_landRayParams.FilterDescendantsInstances = ignoreList
local rayResult = ws:Raycast(charHrp.Position, Vector3.new(0, -30, 0), _landRayParams)
if rayResult and rayResult.Instance and ((rayResult.Instance:IsA("Terrain") and rayResult.Material ~= Enum.Material.Water) or (not rayResult.Instance:IsA("Terrain") and rayResult.Instance.CanCollide)) then
isOverSafeLand = true
end
getgenv()._GroundRayCache = { hrp = charHrp, pos = charHrp.Position, solid = isOverSafeLand, t = nowRayL }
end
end)
end
if isOverSafeLand then
getgenv()._LastSolidLandTick = tick()
end
local stableOnLand = isOverSafeLand or ((tick() - (tonumber(getgenv()._LastSolidLandTick) or 0)) < 1.5 and charHrp and charHrp.Position.Y >= 15)
if stableOnLand and #seaChests == 0 and not getgenv()._IsLootingChests and not isSeaBossUnleashed and not isWaitingChestPre then
ngungstop()
elseif not isOverSafeLand then
stop()
end
local hasBossIslAmb = hasActiveSeaBossIsland()
local smSecPre = (not isSmUnleashed and not smClearedLoop and type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(smAttrPre) or nil
local isImminentPreArm = (smSecPre ~= nil and smSecPre > 0 and smSecPre <= 18 and not getgenv()._IsLootingChests and not smClearedLoop)
if isImminentPreArm then
getgenv()._LastImminentBossTick = nowPre
if type(ensureSwordEquippedForBoss) == "function" then
pcall(ensureSwordEquippedForBoss, player)
end
if type(ensureHakiState) == "function" then
pcall(ensureHakiState)
end
end
local isImminentPreAmbush = (isImminentPreArm and hasBossIslAmb)
local shouldStreamBossIsland = hasBossIslAmb and not getgenv()._HasLootedPostKillChest and getgenv()._BossIslandFirstSeenTick ~= nil and ((tick() - getgenv()._BossIslandFirstSeenTick) < 15.0)
if isSeaBossUnleashed or shouldStreamBossIsland or isImminentPreAmbush then
getgenv()._AmbushFastCadenceTick = tick()
end
if smP.unstreamedPos then
requestStreamNonBlocking(player, smP.unstreamedPos)
end
if not bossRoot and (isSeaBossUnleashed or isWaitingChestPre or shouldStreamBossIsland or isImminentPreAmbush or smP.unstreamedPos ~= nil) and not getgenv()._IsLootingChests and #seaChests == 0 and workspaceIsland then
getgenv()._IsAmbushingBoss = true
getgenv()._IsAmbushingBossTick = getgenv()._IsAmbushingBossTick or tick()
if isSmUnleashed and not getgenv()._UnleashedAmbushStartTick then
getgenv()._UnleashedAmbushStartTick = tick()
end
local targetAmbushVec = nil
local _, activeIslObj = nil, nil
if type(getgenv()._GetActiveSeaBossIslandInfo) == "function" then
_, activeIslObj = getgenv()._GetActiveSeaBossIslandInfo(false)
end
local isSkAmbushWait = (not isHydraContext) and (
activeIslObj == nil
or tostring(activeIslObj.Name or ""):lower():find("legacy", 1, true) ~= nil
or smP.deadType == "Sea King"
or getgenv()._LastKilledBossType == "Sea King"
or getgenv()._SmKilledType == "Sea King"
)
local safeAmbushY = isSkAmbushWait and 20 or 36
local foundIslandPart = activeIslObj and (
activeIslObj:FindFirstChild("HydraStand")
or activeIslObj:FindFirstChild("HydraStand", true)
or activeIslObj:FindFirstChild("ChestSpawner")
or (activeIslObj:IsA("Model") and activeIslObj.PrimaryPart)
or activeIslObj:FindFirstChildWhichIsA("BasePart", true)
) or nil
local getPosFn = getgenv()._GetObjWorldPos
local islPos = foundIslandPart and (type(getPosFn) == "function" and getPosFn(foundIslandPart) or (foundIslandPart:IsA("BasePart") and foundIslandPart.Position)) or nil
targetAmbushVec = islPos or smP.unstreamedPos or (isWaitingChestPre and (getgenv()._LastSmBossPos or getgenv()._LastSeaBossPos)) or nil
if targetAmbushVec then
if isSkAmbushWait then
safeAmbushY = math.clamp(targetAmbushVec.Y + 5, 14, 24)
else
safeAmbushY = math.clamp(targetAmbushVec.Y + 12, 26, 44)
end
end
if targetAmbushVec and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
requestStreamNonBlocking(player, targetAmbushVec)
local cAmb = player.Character
local hAmb = cAmb and cAmb:FindFirstChild("HumanoidRootPart")
if hAmb and hAmb.Parent then
local ambDest = Vector3.new(targetAmbushVec.X, safeAmbushY, targetAmbushVec.Z)
pcall(function()
local ignoreAmb = { cAmb }
if safePlatform and safePlatform.Parent then
table.insert(ignoreAmb, safePlatform)
end
_ambOverlapParams.FilterDescendantsInstances = ignoreAmb
local boxSizeAmb = Vector3.new(3.5, 5.5, 3.5)
local function getBlockingTopY(pt)
local hits = ws:GetPartBoundsInBox(CFrame.new(pt), boxSizeAmb, _ambOverlapParams)
local topY = nil
for _, hp in ipairs(hits) do
if hp:IsA("BasePart") and (not hp:IsA("Terrain")) and hp.CanCollide then
local hy = hp.Position.Y + (hp.Size.Y * 0.5)
if topY == nil or hy > topY then topY = hy end
end
end
return topY
end
local hitTopY = getBlockingTopY(ambDest)
if hitTopY ~= nil then
local clearedPt = nil
local maxTopY = hitTopY
for _, off in ipairs({ Vector3.new(6, 0, 0), Vector3.new(-6, 0, 0), Vector3.new(0, 0, 6), Vector3.new(0, 0, -6) }) do
local candPt = ambDest + off
local cTopY = getBlockingTopY(candPt)
if cTopY == nil then
clearedPt = candPt
break
elseif cTopY > maxTopY then
maxTopY = cTopY
end
end
if clearedPt ~= nil then
ambDest = clearedPt
else
local liftCapY = isSkAmbushWait and 34 or 48
ambDest = Vector3.new(ambDest.X, math.min(liftCapY, maxTopY + 3.2), ambDest.Z)
end
end
end)
hAmb.AssemblyLinearVelocity = Vector3.zero
hAmb.AssemblyAngularVelocity = Vector3.zero
if (hAmb.Position - ambDest).Magnitude > 3.5 then
hAmb.CFrame = CFrame.new(ambDest) * (hAmb.CFrame - hAmb.CFrame.Position)
end
if (not isOverSafeLand) and safePlatform and safePlatform.Parent then
safePlatform.CFrame = CFrame.new(ambDest.X, ambDest.Y - 3.2, ambDest.Z)
end
end
if tick() - (getgenv()._LastAmbushNotifyTick or 0) >= 5 then
getgenv()._LastAmbushNotifyTick = tick()
th.New("👑 Đang phục kích tại đảo chờ Boss trồi lên!", 3)
print("[TestHub] 👑 [UNLEASHED] Đã bay ra đảo phục kích, đang quét tìm vị trí Boss...")
end
end
else
getgenv()._IsAmbushingBoss = false
getgenv()._IsAmbushingBossTick = nil
end
local inPostLootGraceLift = (getgenv()._PostLootMultiChestGraceUntil ~= nil and tick() < getgenv()._PostLootMultiChestGraceUntil)
if not bossRoot and #seaChests == 0 and not getgenv()._IsLootingChests and not inPostLootGraceLift and not isOverSafeLand and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
local hrp = player.Character.HumanoidRootPart
local minWaterY = 12
if hrp.Position.Y < minWaterY then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
hrp.CFrame = CFrame.new(hrp.Position.X, 24, hrp.Position.Z) * (hrp.CFrame - hrp.CFrame.Position)
stop()
end
end
local chestSumNow = (type(getgenv()._GetSeaBossChestSummary) == "function" and getgenv()._GetSeaBossChestSummary(false)) or {
hdTotal = 0, hdUnopened = 0, skTotal = 0, skUnopened = 0, smTotal = 0, smLooted = 0, smUnopened = 0, gsTotal = 0, gsLooted = 0, gsUnopened = 0, total = 0
}
local hdChestsCnt = chestSumNow.hdUnopened or 0
local skChestsCnt = chestSumNow.skUnopened or 0
local smChestsCnt = chestSumNow.smUnopened or 0
if smP.hasDead and smP.deadType == "Sea King" and smP.deadModel then
local _bRef = smP.deadModel
if not getgenv()._CountedDeadBoss[_bRef] then
getgenv()._CountedDeadBoss[_bRef] = true
if getgenv()._SmWasPresentInServer == true then
getgenv()._LastBossKilledTick = tick()
getgenv()._LastSmKilledTick = tick()
getgenv()._LastKilledBossType = "Sea King"
getgenv()._SmKilledType = "Sea King"
markPostBossKillHopCooldown(3.0)
end
end
local _skDeadElapsed = tick() - (getgenv()._LastSmKilledTick or tick())
local _skLateReadyLoop = false
if not getgenv()._SmWasPresentInServer then
getgenv()._LastSkCorpseTick = getgenv()._LastSkCorpseTick or tick()
_skLateReadyLoop = ((tick() - getgenv()._LastSkCorpseTick) >= 5.0) or ((chestSumNow.smTotal or 0) > 0 and (chestSumNow.smUnopened or 0) == 0)
end
if not getgenv()._ReportedDeadBoss[_bRef] then
if skChestsCnt > 0 then
getgenv()._ReportedDeadBoss[_bRef] = true
task.spawn(function()
local okC, okP = pcall(function() return ApiClient:ReportBossDefeated(game.JobId, "Sea King", skChestsCnt) end)
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not (okC and okP == true) then
getgenv()._ReportedDeadBoss[_bRef] = nil
end
end)
elseif _skLateReadyLoop or (getgenv()._SmWasPresentInServer == true and _skDeadElapsed >= 2.5) then
getgenv()._ReportedDeadBoss[_bRef] = true
if getgenv()._SmWasPresentInServer == true then
if ApiClient and type(ApiClient.SetPostLootEvac) == "function" then
ApiClient:SetPostLootEvac(game.JobId)
end
if type(getgenv()._StartPostKill3sVerify) == "function" then
getgenv()._StartPostKill3sVerify("Sea King", 3.0)
end
end
task.spawn(function()
local okC, okP = pcall(function() return ApiClient:ReportBossKilled(game.JobId, "Sea King", nil, 0) end)
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not (okC and okP == true) then
getgenv()._ReportedDeadBoss[_bRef] = nil
end
end)
end
end
end
if smP.hasDead and smP.deadType == "Hydra" and smP.deadModel then
if not getgenv()._LastHydraZeroHpTick then
getgenv()._LastHydraZeroHpTick = tick()
end
local _hdDeadElapsed = tick() - getgenv()._LastHydraZeroHpTick
local _hdWaitLimit = (getgenv()._SmWasPresentInServer == true)
and (hasActiveSeaBossIsland() and 10.0 or 8.0)
or ((smP.deadSunk or smP.hasAnySmChest) and 0 or 5.0)
if hdChestsCnt > 0 or _hdDeadElapsed >= _hdWaitLimit then
local _bRef = smP.deadModel
if not getgenv()._CountedDeadBoss[_bRef] then
getgenv()._CountedDeadBoss[_bRef] = true
if getgenv()._SmWasPresentInServer == true then
getgenv()._LastBossKilledTick = tick()
getgenv()._LastSmKilledTick = tick()
getgenv()._LastKilledBossType = "Hydra"
getgenv()._SmKilledType = "Hydra"
markPostBossKillHopCooldown(3.0)
end
end
if not getgenv()._ReportedDeadBoss[_bRef] then
getgenv()._ReportedDeadBoss[_bRef] = true
if hdChestsCnt == 0 and getgenv()._SmWasPresentInServer == true then
if ApiClient and type(ApiClient.SetPostLootEvac) == "function" then
ApiClient:SetPostLootEvac(game.JobId)
end
if type(getgenv()._StartPostKill3sVerify) == "function" then
getgenv()._StartPostKill3sVerify("Hydra", 3.0)
end
end
task.spawn(function()
local okC, okP = pcall(function()
if hdChestsCnt > 0 then
return ApiClient:ReportBossDefeated(game.JobId, "Hydra", hdChestsCnt)
else
return ApiClient:ReportBossKilled(game.JobId, "Hydra", nil, 0)
end
end)
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not (okC and okP == true) then
getgenv()._ReportedDeadBoss[_bRef] = nil
end
end)
end
end
end
if #seaChests > 0 then
local repMapDef = getgenv()._LastChestDefeatedReportByType
if type(repMapDef) ~= "table" then
repMapDef = {}
getgenv()._LastChestDefeatedReportByType = repMapDef
end
local curJidDef = tostring(game.JobId or "")
local nowDefTick = tick()
local function reportChestDefeatedOnce(bTypeDef, cntDef)
if cntDef <= 0 then return end
local sigDef = curJidDef .. "|" .. bTypeDef .. "|" .. tostring(cntDef)
local prevDef = repMapDef[bTypeDef]
if not (prevDef and prevDef.sig == sigDef and (nowDefTick - (prevDef.t or 0)) < 25) then
local curDefRec = { sig = sigDef, t = nowDefTick }
repMapDef[bTypeDef] = curDefRec
task.spawn(function()
local okC, okP = pcall(function() return ApiClient:ReportBossDefeated(curJidDef, bTypeDef, cntDef) end)
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not (okC and okP == true) and repMapDef[bTypeDef] == curDefRec then
repMapDef[bTypeDef] = nil
end
end)
end
end
if not smP.hasAlive then
if hdChestsCnt > 0 then
reportChestDefeatedOnce("Hydra", hdChestsCnt)
end
if skChestsCnt > 0 then
reportChestDefeatedOnce("Sea King", skChestsCnt)
end
if hdChestsCnt == 0 and skChestsCnt == 0 and smChestsCnt > 0 then
reportChestDefeatedOnce(smP.bossType or "Sea King", smChestsCnt)
end
end
if type(getgenv()._WaveChestTotalByBoss) ~= "table" then
getgenv()._WaveChestTotalByBoss = { ["Hydra"] = 0, ["Sea King"] = 0 }
end
local wByBoss = getgenv()._WaveChestTotalByBoss
if (chestSumNow.hdTotal or 0) > 0 then
wByBoss["Hydra"] = math.max(tonumber(wByBoss["Hydra"]) or 0, chestSumNow.hdTotal)
end
if (chestSumNow.skTotal or 0) > 0 then
wByBoss["Sea King"] = math.max(tonumber(wByBoss["Sea King"]) or 0, chestSumNow.skTotal)
end
local waveSumTotal = chestSumNow.smTotal or #seaChests
getgenv()._CurrentWaveChestTotal = math.max(tonumber(getgenv()._CurrentWaveChestTotal) or 0, waveSumTotal, #seaChests)
local waitTimedOut = (_waitReadyStartTick ~= nil and (tick() - _waitReadyStartTick) >= 12.0)
getgenv()._ChestReadyTimedOut = waitTimedOut
if not waitTimedOut and not getgenv()._IsLootingChests then
getgenv()._IsLootingChests = true
getgenv()._IsLootingChestsTick = tick()
end
getgenv()._UnleashedAmbushStartTick = nil
if type(getgenv()._IsServerReadyForChestLoot) == "function" and not getgenv()._IsServerReadyForChestLoot(player) then
if not _waitReadyStartTick then
_waitReadyStartTick = tick()
end
if (tick() - _waitReadyStartTick) >= 12.0 then
getgenv()._ChestReadyTimedOut = true
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
else
task.wait(0.25)
end
else
_waitReadyStartTick = nil
getgenv()._ChestReadyTimedOut = false
if not getgenv()._IsLootingChests then
getgenv()._IsLootingChests = true
getgenv()._IsLootingChestsTick = tick()
end
local storedFruitsThisPass = false
local reportedChestDone = false
local scheduledInvSyncThisPass = false
local lootedBossTypesThisPass = {}
local reportedChestDoneByBoss = {}
local brokeOnZero = false
local brokeOnBoss = false
local function flushCompletedBossReports(remSumCheck)
local _curJidDone = game.JobId
for bTypeDone in pairs(lootedBossTypesThisPass) do
if not reportedChestDoneByBoss[bTypeDone] then
local bUnopened = 0
if type(remSumCheck) == "table" then
if bTypeDone == "Hydra" then
bUnopened = remSumCheck.hdUnopened or 0
else
bUnopened = remSumCheck.skUnopened or 0
end
end
if bUnopened == 0 then
reportedChestDoneByBoss[bTypeDone] = true
reportedChestDone = true
local _bDoneCopy = bTypeDone
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
ApiClient:ReportChestCompleted(_curJidDone, _bDoneCopy)
end)
end)
if not scheduledInvSyncThisPass then
scheduledInvSyncThisPass = true
task.delay(2.5, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
if type(checkAndReportInventoryChanges) == "function" then
checkAndReportInventoryChanges()
end
end)
end)
end
end
end
end
end
local sortHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if #seaChests > 1 and type(getgenv()._SortSeaBossChests) == "function" then
getgenv()._SortSeaBossChests(seaChests, sortHrp and sortHrp.Position or nil)
end
local anyCoolingDownPass = false
local toUntilPass = getgenv()._ChestTimedOutUntil
for _, chest in ipairs(seaChests) do
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
brokeOnBoss = true
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
break
end
if type(toUntilPass) == "table" and toUntilPass[chest] and tick() < toUntilPass[chest] then
anyCoolingDownPass = true
continue
end
getgenv()._IsLootingChestsTick = tick()
local isConfirmed, isTimedOut, cBossType = lootSingleChest(chest, player)
if isConfirmed then
if type(cBossType) == "string" and cBossType ~= "" then
lootedBossTypesThisPass[cBossType] = true
if type(getgenv()._PendingLootedBossTypes) ~= "table" then
getgenv()._PendingLootedBossTypes = {}
end
getgenv()._PendingLootedBossTypes[cBossType] = true
if cBossType == "Hydra" and ApiClient and type(ApiClient.MarkHydraChestVisitedByAccount) == "function" then
pcall(function() ApiClient:MarkHydraChestVisitedByAccount(game.JobId, nil, false) end)
end
end
local remSum = (type(getgenv()._GetSeaBossChestSummary) == "function" and getgenv()._GetSeaBossChestSummary(false)) or { hdUnopened = 0, skUnopened = 0, gsUnopened = 0, smUnopened = 0, unopened = 0 }
if (remSum.smUnopened or 0) == 0 then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
if not storedFruitsThisPass and getgenv().AutoStoreFruit and type(getgenv()._RunFastStoreFruits) == "function" then
storedFruitsThisPass = true
task.spawn(pcall, getgenv()._RunFastStoreFruits)
end
markPostBossKillHopCooldown(2.0)
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, tick() + 2.0)
if type(getgenv()._StartPostKill3sVerify) == "function" then
getgenv()._StartPostKill3sVerify(cBossType or getgenv()._LastKilledBossType or "Sea King", 2.0)
end
brokeOnZero = true
break
end
end
if not (not isConfirmed and isTimedOut) then
task.wait(0.06)
end
end
if anyCoolingDownPass and not brokeOnBoss and not brokeOnZero then
getgenv()._IsLootingChests = true
getgenv()._IsLootingChestsTick = tick()
task.wait(0.25)
else
local remSumAfter = (not brokeOnZero and not brokeOnBoss and type(getgenv()._GetSeaBossChestSummary) == "function") and getgenv()._GetSeaBossChestSummary(true) or nil
local remAfterPass = (brokeOnZero and 0) or (brokeOnBoss and 1) or (remSumAfter and (remSumAfter.smUnopened or 0) or 0)
local inGraceAfterPass = (getgenv()._PostLootMultiChestGraceUntil ~= nil and tick() < getgenv()._PostLootMultiChestGraceUntil)
if remAfterPass == 0 then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
if not getgenv()._InBossCombat and type(ngungstop) == "function" then
ngungstop()
end
if not storedFruitsThisPass and getgenv().AutoStoreFruit and type(getgenv()._RunFastStoreFruits) == "function" then
task.spawn(pcall, getgenv()._RunFastStoreFruits)
end
if (not inGraceAfterPass) or ((tonumber(getgenv()._ConfirmedLootCount) or 0) >= 3) then
if type(getgenv()._PendingLootedBossTypes) == "table" then
for pbType in pairs(getgenv()._PendingLootedBossTypes) do
lootedBossTypesThisPass[pbType] = true
end
getgenv()._PendingLootedBossTypes = nil
end
flushCompletedBossReports(remSumAfter or { hdUnopened = 0, skUnopened = 0, gsUnopened = 0, unopened = 0 })
if not inGraceAfterPass then
getgenv()._HasLootedPostKillChest = true
getgenv()._SmLootedCycle = true
if ApiClient and type(ApiClient.SetPostLootEvac) == "function" then
ApiClient:SetPostLootEvac(game.JobId)
end
if not reportedChestDone then
markPostBossKillHopCooldown(2.0)
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, tick() + 2.0)
if type(getgenv()._StartPostKill3sVerify) == "function" then
getgenv()._StartPostKill3sVerify(lootedBossTypesThisPass["Hydra"] and "Hydra" or "Sea King", 2.0)
end
end
end
end
end
end
end
else
local wasLootingNoChest = (getgenv()._IsLootingChests == true)
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
if wasLootingNoChest and not getgenv()._InBossCombat and type(ngungstop) == "function" then
ngungstop()
end
getgenv()._ChestReadyTimedOut = false
_waitReadyStartTick = nil
if type(getgenv()._PendingLootedBossTypes) == "table" and next(getgenv()._PendingLootedBossTypes) ~= nil
and (getgenv()._PostLootMultiChestGraceUntil == nil or tick() >= getgenv()._PostLootMultiChestGraceUntil) then
local pendingDoneMap = getgenv()._PendingLootedBossTypes
getgenv()._PendingLootedBossTypes = nil
local _curJidGraceDone = game.JobId
local didFlushGrace = false
for bTypeGrace in pairs(pendingDoneMap) do
didFlushGrace = true
local _bGraceCopy = bTypeGrace
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
ApiClient:ReportChestCompleted(_curJidGraceDone, _bGraceCopy)
end)
end)
end
if didFlushGrace then
task.delay(2.5, function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
if type(checkAndReportInventoryChanges) == "function" then
checkAndReportInventoryChanges()
end
end)
end)
end
getgenv()._HasLootedPostKillChest = true
getgenv()._SmLootedCycle = true
if ApiClient and type(ApiClient.SetPostLootEvac) == "function" then
ApiClient:SetPostLootEvac(game.JobId)
end
if (getgenv()._ConfirmedLootCount or 0) > 0 then
local prevVGrace = getgenv()._PostKillVerifyStats
local alreadyDoneVGrace = (type(prevVGrace) == "table" and prevVGrace.jobId == tostring(game.JobId or "") and prevVGrace.completed == true)
if not alreadyDoneVGrace then
if type(getgenv()._StartPostKill3sVerify) == "function" then
getgenv()._StartPostKill3sVerify(pendingDoneMap["Hydra"] and "Hydra" or "Sea King", 2.0)
else
markPostBossKillHopCooldown(2.0)
end
end
end
end
end
end
end)
local nowCad = tick()
local inGraceCad = (getgenv()._PostLootMultiChestGraceUntil ~= nil and nowCad < getgenv()._PostLootMultiChestGraceUntil)
local entryCad = nowCad - (getgenv()._ServerEntryTick or nowCad)
local imminentCad = (getgenv()._LastImminentBossTick ~= nil and (nowCad - getgenv()._LastImminentBossTick) < 25.0)
if _hadBossThisTick or getgenv()._InBossCombat or (nowCad - (getgenv()._LastBossSeenTick or 0)) < 12.0 or entryCad < 10.0 or imminentCad then
task.wait(0.08)
elseif inGraceCad or (nowCad - (getgenv()._AmbushFastCadenceTick or 0)) < 1.5 then
task.wait(0.15)
else
task.wait(0.40)
end
end
if getgenv()._AutoSeaKingLoopGen == myGen then
getgenv()._AutoSeaKingLoopAlive = false
end
end)
end
addLockedOnToggle(sTab, {
Name = "Auto Teleport SK+HD [Locked ON]",
SettingKey = "autoskhd",
GlobalKey = "AutoSeaKing",
OnActive = function(allowForce)
startAutoSeaKingLoop(allowForce and (getgenv()._BootCompleted == true))
end
})
task.spawn(function()
task.wait(4)
if getgenv()._TestHubBootGen == _myBootGen and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and ApiClient.SyncServers then
ApiClient:FetchVisitedServersAsync()
end
end)
startSeaKingHopLoop = function(forceRestart)
getgenv().SeaKinghop = true
Settings.autoskhdhop = true
if not forceRestart and getgenv()._SeaKingHopLoopAlive and getgenv()._SeaKingHopLoopBootGen == _myBootGen then
return
end
getgenv()._SeaKingHopLoopGen = (getgenv()._SeaKingHopLoopGen or 0) + 1
local myGen = getgenv()._SeaKingHopLoopGen
getgenv()._SeaKingHopLoopAlive = true
getgenv()._SeaKingHopLoopBootGen = _myBootGen
task.spawn(function()
local MIN_HOP_DWELL_TIME = 0.5
local _lastHopBossModel = nil
local _lastHopBossType = nil
local newWeakHop = getgenv()._NewWeakKeyTable or function() return setmetatable({}, { __mode = "k" }) end
local function isBusyFightingOrLooting()
if type(getgenv()._CheckLootingWatchdog) == "function" then
getgenv()._CheckLootingWatchdog()
end
if getgenv()._IsLootingChests or getgenv()._InBossCombat or isBossFightOrTransitionActive()
or (getgenv()._IsStoringFruit == true and (tick() - (getgenv()._IsStoringFruitTick or 0)) < 10.0) then
return true
end
if getgenv()._PostBossKillHopReadyTick and tick() < getgenv()._PostBossKillHopReadyTick then
return true
end
if getgenv()._PostLootMultiChestGraceUntil and tick() < getgenv()._PostLootMultiChestGraceUntil then
return true
end
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
return true
end
local nowB = tick()
local dwellB = nowB - (getgenv()._ServerEntryTick or nowB)
local hasIslB = hasActiveSeaBossIsland()
local smTxtBPre = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
local smSecBPre = (type(smTxtBPre) == "string" and type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(smTxtBPre) or nil
local islStreamLimB = (smSecBPre ~= nil and smSecBPre > 300) and 1.5 or 5.0
if hasIslB and not getgenv()._HasLootedPostKillChest and getgenv()._BossIslandFirstSeenTick ~= nil and (nowB - getgenv()._BossIslandFirstSeenTick) < islStreamLimB then
return true
end
if getgenv()._LastImminentBossTick ~= nil and (nowB - getgenv()._LastImminentBossTick) < 10.0 and getgenv()._SmUnleashedCleared ~= true then
return true
end
if getgenv()._IsAmbushingBoss == true and getgenv()._IsAmbushingBossTick ~= nil and (nowB - getgenv()._IsAmbushingBossTick) < 10.0 then
return true
end
if type(getgenv()._ProbeSeaMonsterState) == "function" then
local smPB = getgenv()._ProbeSeaMonsterState(true, true)
if type(smPB) == "table" and (smPB.hasAlive == true or smPB.unstreamedPos ~= nil) then
return true
end
end
local smTxtB = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
local smSecB = (type(smTxtB) == "string" and type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(smTxtB) or nil
local isSmUnlB = (type(smTxtB) == "string" and type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smTxtB) and (not isSeaMonsterClearedInServer())) or false
local isSmLoadedB = (smSecB ~= nil and smSecB > 0) or isSmUnlB or (isSeaMonsterClearedInServer() == true)
if (not isSmLoadedB) and dwellB < 5.0 then
return true
end
if getgenv()._PostKillVerifyUntil ~= nil and tick() < getgenv()._PostKillVerifyUntil then
return true
end
local isSmHoldB = (type(getgenv()._IsSeaMonsterHoldActive) == "function" and getgenv()._IsSeaMonsterHoldActive()) or false
local isHdBusyB = (smSecB ~= nil and smSecB > 0 and type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smTxtB, smSecB) == true) or false
local effEarlyBusyB = (type(getgenv()._GetEffectiveEarlySeatSeconds) == "function" and getgenv()._GetEffectiveEarlySeatSeconds(isHdBusyB)) or (isHdBusyB and 240 or 190)
local isEarlySeatBusy = (not isSmUnlB) and (not isSeaMonsterClearedInServer()) and (smSecB ~= nil and smSecB > 0 and smSecB <= effEarlyBusyB)
if isSmHoldB or isEarlySeatBusy then
local isIdleCountdownB = (not isSmUnlB) and (smSecB ~= nil and smSecB > 45)
local maxCapB = math.max(1, tonumber(Settings and Settings.maxLocalTabsPerBoss) or 1)
local myRankB = (ApiClient and type(ApiClient.GetMySeatedServerRank) == "function" and ApiClient:GetMySeatedServerRank(game.JobId, false)) or 1
local hasChestsB = (not getgenv()._ChestReadyTimedOut) and (type(getSeaBossChests) == "function" and #getSeaBossChests() > 0 or false)
local bootOrDupBypassB = isIdleCountdownB and (dwellB >= 5.0) and (not hasChestsB) and ((getgenv()._BootLandedBlacklisted == true) or (getgenv()._LandedTooEarlyDrift == true) or (myRankB > maxCapB))
if not bootOrDupBypassB then
return true
end
end
if not getgenv()._ChestReadyTimedOut and type(getSeaBossChests) == "function" and #getSeaBossChests() > 0 then
return true
end
local lkBusy = getgenv()._LastKilledBossType
local postKillLimitBusy = 10
local clearedBusy = (getgenv()._SmUnleashedCleared == true)
if not getgenv()._ChestReadyTimedOut and not clearedBusy then
if getgenv()._PostBossKillWaitStart and (tick() - getgenv()._PostBossKillWaitStart < postKillLimitBusy) and not getgenv()._HasLootedPostKillChest then
return true
end
if getgenv()._LastBossKilledTick and (tick() - getgenv()._LastBossKilledTick < postKillLimitBusy) and not getgenv()._HasLootedPostKillChest then
return true
end
end
return false
end
local function spamTeleport()
if isBusyFightingOrLooting() then
return
end
local requiredDwell = math.max(MIN_HOP_DWELL_TIME, getAdaptiveSafeDwell())
local currentDwell = tick() - (getgenv()._ServerEntryTick or tick())
if currentDwell < requiredDwell then
return
end
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) then
return
end
if getgenv()._SpamTeleportRunning and (tick() - (getgenv()._SpamTeleportStartedTick or 0) > 30) then
getgenv()._SpamTeleportRunning = false
end
if getgenv()._SpamTeleportRunning then
return
end
getgenv()._SpamTeleportGen = (getgenv()._SpamTeleportGen or 0) + 1
local mySpamGen = getgenv()._SpamTeleportGen
getgenv()._SpamTeleportRunning = true
getgenv()._SpamTeleportStartedTick = tick()
coroutine.wrap(function()
while getgenv().SeaKinghop and getgenv()._SeaKingHopLoopGen == myGen and getgenv()._SpamTeleportGen == mySpamGen and getgenv()._TestHubBootGen == _myBootGen do
if isBusyFightingOrLooting() then
break
end
if getgenv()._UserHopPaused == true then
task.wait(0.5)
continue
end
local reqDwell = math.max(MIN_HOP_DWELL_TIME, getAdaptiveSafeDwell())
local d = tick() - (getgenv()._ServerEntryTick or tick())
if d >= reqDwell and not isTeleportLocked() and tick() >= (getgenv()._NextAllowedTeleportTick or 0) then
local okSpam, errSpam = pcall(function()
local pendingPreHop = 0
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not getgenv()._HasReportedCurrentServer then
local detected = ScanAllBossTimers()
if #detected > 0 then
local hasSmDet = false
for _, bChk in ipairs(detected) do
if bChk.bossType == "Sea King" or bChk.bossType == "Hydra" then
hasSmDet = true
break
end
end
if hasSmDet then
getgenv()._HasReportedCurrentServer = true
end
local curJidSnap = game.JobId
local smDet = {}
for _, b in ipairs(detected) do
if b.bossType == "Sea King" or b.bossType == "Hydra" then
table.insert(smDet, b)
end
end
pendingPreHop = #smDet
for _, b in ipairs(smDet) do
local bCopy = b
task.spawn(function()
if getgenv()._TestHubBootGen == _myBootGen then
pcall(function()
ApiClient:ReportBossSpawn(curJidSnap, bCopy.bossType, bCopy.secondsRemaining, bCopy.gateNumber, bCopy.sea, bCopy.isConfirmedHydra, nil, true)
end)
end
pendingPreHop = math.max(0, pendingPreHop - 1)
end)
end
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
if type(checkAndReportInventoryChanges) == "function" then
checkAndReportInventoryChanges()
end
end)
end)
elseif type(ApiClient.PushDepartureSnapshotAsync) == "function" then
ApiClient:PushDepartureSnapshotAsync(game.JobId)
end
end
local shouldWaitPreHop = (pendingPreHop > 0) and (getgenv()._PreHopReportAttempted ~= true)
if pendingPreHop > 0 then
getgenv()._PreHopReportAttempted = true
end
if shouldWaitPreHop then
local staggerDelay = getMultiBotStagger(0.10, 0.10, 0.30)
local tPreWait = tick()
task.wait(staggerDelay)
while pendingPreHop > 0 and (tick() - tPreWait) < 0.35 do
task.wait(0.05)
end
end
if getgenv()._TestHubBootGen == _myBootGen and getgenv().SeaKinghop and getgenv()._SeaKingHopLoopGen == myGen and getgenv()._SpamTeleportGen == mySpamGen and getgenv()._UserHopPaused ~= true and not isBusyFightingOrLooting() and not isTeleportLocked() then
Teleport()
end
end)
if not okSpam then
warn("[TestHub SpamTP] ⚠️ Lỗi trong spamTeleport: " .. tostring(errSpam))
end
end
local dbgSpam = tostring(getgenv()._LastHopDebugReason or "")
local retryWait = (dbgSpam:find("web_api_sweep_", 1, true) ~= nil) and 0.5 or 0.35
getgenv()._NextHopAttemptTick = tick() + retryWait
task.wait(retryWait)
end
if getgenv()._SpamTeleportGen == mySpamGen then
getgenv()._NextHopAttemptTick = nil
getgenv()._SpamTeleportRunning = false
end
end)()
end
while getgenv().SeaKinghop and getgenv()._SeaKingHopLoopGen == myGen and getgenv()._TestHubBootGen == _myBootGen do
task.wait(0.25)
getgenv()._SeaKingHopHeartbeatTick = tick()
local okSkIter, errSkIter = pcall(function()
local Workspace = game:GetService("Workspace")
local workspaceIsland = Workspace:FindFirstChild("Island")
if not workspaceIsland then
pcall(function()
workspaceIsland = Workspace:WaitForChild("Island", 10)
end)
if getgenv()._TestHubBootGen ~= _myBootGen or getgenv()._SeaKingHopLoopGen ~= myGen then
return
end
end
local LocalPlayer = Players.LocalPlayer
local rep = ReplicatedStorage
local skSpawnTime = 9999
local isSmUnleashed = false
local hasSmAttrHop = false
local smAttrHop = nil
pcall(function()
local smAttr = nil
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smAttr = getgenv()._ReadSafeSeaMonsterTimerText()
else
smAttr = rep:GetAttribute("SeaMonsterSpawnText")
end
smAttrHop = smAttr
if smAttr and type(smAttr) == "string" and smAttr ~= "" then
hasSmAttrHop = true
if isUnleashedTimerText(smAttr) then
isSmUnleashed = true
skSpawnTime = 0
else
local sec = parseValidCountdownSeconds(smAttr)
if sec and sec > 0 then skSpawnTime = sec end
end
end
end)
local smClearedHop = (type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer()) or false
if smClearedHop and isSmUnleashed then
isSmUnleashed = false
skSpawnTime = 9998
end
local currentBossRoot, _, currentBossModel, currentBossType = getBossRoot()
local seaBossChests = (not currentBossRoot and type(getSeaBossChests) == "function" and getSeaBossChests()) or {}
local hasRemainingChests = (not getgenv()._ChestReadyTimedOut) and (#seaBossChests > 0)
if currentBossRoot then
getgenv()._BossWasPresentInServer = true
getgenv()._LastBossSeenTick = tick()
getgenv()._LastBossKilledTick = nil
getgenv()._PostBossKillWaitStart = nil
getgenv()._PostBossKillHopReadyTick = nil
local bmHopNow = currentBossModel
local spawnTypeHop = currentBossType
if not bmHopNow or not spawnTypeHop then
if type(getgenv()._ResolveBossModelFromPart) == "function" then
local rm, rt = getgenv()._ResolveBossModelFromPart(currentBossRoot)
bmHopNow = bmHopNow or rm
spawnTypeHop = spawnTypeHop or rt
end
bmHopNow = bmHopNow or currentBossRoot.Parent
end
if bmHopNow ~= _lastHopBossModel then
local prevHopType = _lastHopBossType
local sameHopBossGroup = (prevHopType ~= nil)
_lastHopBossModel = bmHopNow
_lastHopBossType = spawnTypeHop
local inGraceHopSwitch = (getgenv()._PostLootMultiChestGraceUntil ~= nil and tick() < getgenv()._PostLootMultiChestGraceUntil)
if not getgenv()._IsLootingChests and not hasRemainingChests then
getgenv()._HasLootedPostKillChest = false
if spawnTypeHop then
if type(getgenv()._ConfirmedLootCountByBoss) == "table" then
getgenv()._ConfirmedLootCountByBoss[spawnTypeHop] = 0
end
if type(getgenv()._WaveChestTotalByBoss) == "table" then
getgenv()._WaveChestTotalByBoss[spawnTypeHop] = 0
end
end
if sameHopBossGroup and not inGraceHopSwitch then
getgenv()._ConfirmedLootCount = 0
getgenv()._CurrentWaveChestTotal = 0
if type(getgenv()._LootedChestKeysByJob) == "table" then
local jRawHopClr = tostring(game.JobId or "")
getgenv()._LootedChestKeysByJob[jRawHopClr] = nil
local jNormHopClr = (ApiClient and type(ApiClient.NormalizeJobId) == "function" and ApiClient:NormalizeJobId(jRawHopClr)) or jRawHopClr:lower()
if jNormHopClr ~= "" then
getgenv()._LootedChestKeysByJob[jNormHopClr] = nil
end
end
getgenv()._NotifiedLootedChests = newWeakHop()
getgenv()._LastChestLootNotif = ""
getgenv()._PostLootMultiChestGraceUntil = nil
getgenv()._PendingLootedBossTypes = nil
end
end
end
elseif getgenv()._BossWasPresentInServer and not getgenv()._HasLootedPostKillChest then
local nowKillHop = tick()
if not getgenv()._PostBossKillWaitStart then
getgenv()._PostBossKillWaitStart = nowKillHop
getgenv()._LastBossKilledTick = nowKillHop
markPostBossKillHopCooldown(3.0)
end
if getgenv()._SmWasPresentInServer and (not getgenv()._SmLootedCycle) and getgenv()._SmUnleashedCleared ~= true then
getgenv()._LastSmKilledTick = getgenv()._LastSmKilledTick or nowKillHop
end
end
local timeSinceKill = tick() - (getgenv()._PostBossKillWaitStart or 0)
local lkHop = getgenv()._LastKilledBossType
local waitChestLimitHop = 10
local lastBossClearedHop = (getgenv()._SmUnleashedCleared == true)
local isWaitingForChestSummon = (not getgenv()._ChestReadyTimedOut and not lastBossClearedHop and getgenv()._PostBossKillWaitStart ~= nil and timeSinceKill < waitChestLimitHop and not getgenv()._HasLootedPostKillChest)
local isHdHopHold = (skSpawnTime > 0 and skSpawnTime < 9999 and type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smAttrHop, skSpawnTime)) or false
local effHoldHop = (type(getgenv()._GetEffectiveBossHoldSeconds) == "function" and getgenv()._GetEffectiveBossHoldSeconds(isHdHopHold)) or (Settings.HopThreshold or 120)
local effEarlyHop = (type(getgenv()._GetEffectiveEarlySeatSeconds) == "function" and getgenv()._GetEffectiveEarlySeatSeconds(isHdHopHold)) or (isHdHopHold and 240 or 190)
local dwellNowHop = tick() - (getgenv()._ServerEntryTick or tick())
local isIdleCountdownHoldHop = (not isSmUnleashed) and (skSpawnTime > 45 and skSpawnTime <= math.max(effHoldHop, effEarlyHop))
local maxLocalCapHop = (skSpawnTime > 0 and skSpawnTime <= effHoldHop) and math.max(1, tonumber(Settings and Settings.maxLocalTabsPerBoss) or 1) or 1
local myRankHop = (ApiClient and type(ApiClient.GetMySeatedServerRank) == "function" and ApiClient:GetMySeatedServerRank(game.JobId, false)) or 1
local bootOrDupBypassHop = isIdleCountdownHoldHop
and (dwellNowHop >= 5.0)
and (not currentBossRoot)
and (not isBossFightOrTransitionActive())
and (not isWaitingForChestSummon)
and (not hasRemainingChests)
and (not getgenv()._IsLootingChests)
and ((getgenv()._BootLandedBlacklisted == true) or (getgenv()._LandedTooEarlyDrift == true) or (myRankHop > maxLocalCapHop))
if currentBossRoot then
elseif isWaitingForChestSummon or hasRemainingChests or getgenv()._IsLootingChests or (getgenv()._PostKillVerifyUntil ~= nil and tick() < getgenv()._PostKillVerifyUntil) then
elseif isSmUnleashed or ((skSpawnTime >= 0 and skSpawnTime <= math.max(effHoldHop, effEarlyHop)) and not bootOrDupBypassHop) then
else
local chestSumHop = (type(getgenv()._GetSeaBossChestSummary) == "function" and getgenv()._GetSeaBossChestSummary(false)) or { hdUnopened = 0, skUnopened = 0, gsUnopened = 0, smUnopened = 0 }
local hasSeaKingChest = (chestSumHop.skUnopened or 0) > 0
local hasHydraChest = (chestSumHop.hdUnopened or 0) > 0
local hasHydraStand = hasHydraChest
local remainingChestsCount = getgenv()._ChestReadyTimedOut and 0 or #seaBossChests
local timeSinceBossKilled = tick() - (getgenv()._LastBossKilledTick or 0)
local inPostLootGraceHop = (getgenv()._PostLootMultiChestGraceUntil ~= nil and tick() < getgenv()._PostLootMultiChestGraceUntil)
local nowHopW = tick()
local dwellTime = nowHopW - (getgenv()._ServerEntryTick or nowHopW)
local hasIslHopW = hasActiveSeaBossIsland()
local islStreamLimHop = (skSpawnTime ~= 9999 and skSpawnTime > 300 and not isSmUnleashed and remainingChestsCount == 0) and 1.5 or 5.0
local streamingIslandWait = hasIslHopW and not getgenv()._HasLootedPostKillChest and getgenv()._BossIslandFirstSeenTick ~= nil and ((nowHopW - getgenv()._BossIslandFirstSeenTick) < islStreamLimHop)
local imminentTransitionHop = (getgenv()._LastImminentBossTick ~= nil and (nowHopW - getgenv()._LastImminentBossTick) < 10.0 and not smClearedHop)
local ambushingBossHop = (getgenv()._IsAmbushingBoss == true and getgenv()._IsAmbushingBossTick ~= nil and (nowHopW - getgenv()._IsAmbushingBossTick) < 10.0)
local postKillCooldownActive = (getgenv()._PostBossKillHopReadyTick ~= nil and nowHopW < getgenv()._PostBossKillHopReadyTick)
local waitingForPostKillChests = isBossFightOrTransitionActive() or inPostLootGraceHop or streamingIslandWait or imminentTransitionHop or ambushingBossHop or postKillCooldownActive or (getgenv()._LastBossKilledTick ~= nil and not getgenv()._HasLootedPostKillChest and not getgenv()._ChestReadyTimedOut and not lastBossClearedHop and (timeSinceBossKilled < waitChestLimitHop or remainingChestsCount > 0 or getgenv()._IsLootingChests))
local isAnyBossAlive = (currentBossRoot ~= nil)
local isSmTimerLoaded = (skSpawnTime ~= 9999 or isSmUnleashed or smClearedHop)
if not isSmTimerLoaded and dwellTime < 5.0 then
task.wait(0.25)
return
end
if remainingChestsCount == 0 and (getgenv()._ChestReadyTimedOut == true or (not hasSeaKingChest and not hasHydraChest)) and not getgenv()._IsLootingChests and not waitingForPostKillChests and not isAnyBossAlive and not isSmUnleashed then
local dwell = tick() - (getgenv()._ServerEntryTick or tick())
local requiredDwell = math.max(MIN_HOP_DWELL_TIME, getAdaptiveSafeDwell())
if dwell >= requiredDwell then
spamTeleport()
else
task.wait(1)
end
else
local function hasCollectedChest()
local timeout = 25
local startTick = tick()
local latchedBossType = getgenv()._LastLootedChestBossType
or getgenv()._LastKilledBossType
or ((hasHydraStand or hasHydraChest) and "Hydra")
or (detectIsHydraInServer() and "Hydra")
or "Sea King"
getgenv()._ChestInteractions = getgenv()._ChestInteractions or newWeakHop()
getgenv()._LootedChests = getgenv()._LootedChests or newWeakHop()
local lootedTypesNonAuto = {}
while getgenv().SeaKinghop
and getgenv()._SeaKingHopLoopGen == myGen
and getgenv()._TestHubBootGen == _myBootGen
and (tick() - startTick) < timeout do
task.wait(0.8)
if getgenv()._ChestReadyTimedOut == true then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
return true
end
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
return false
end
local autoSkOwnsLoot = (getgenv().AutoSeaKing == true and getgenv()._AutoSeaKingLoopAlive == true)
local scannedZeroNonAuto = false
if not autoSkOwnsLoot then
pcall(function()
local seaChests = (type(getSeaBossChests) == "function" and getSeaBossChests()) or {}
if #seaChests > 0 then
if #seaChests > 1 and type(getgenv()._SortSeaBossChests) == "function" then
local hrpNonAuto = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
getgenv()._SortSeaBossChests(seaChests, hrpNonAuto and hrpNonAuto.Position or nil)
end
if not getgenv()._IsLootingChests then
getgenv()._IsLootingChests = true
getgenv()._IsLootingChestsTick = tick()
end
if type(getgenv()._IsServerReadyForChestLoot) == "function" and not getgenv()._IsServerReadyForChestLoot(LocalPlayer) then
task.wait(0.25)
else
local anyCoolingNonAuto = false
local toUntilNonAuto = getgenv()._ChestTimedOutUntil
for _, chest in ipairs(seaChests) do
if type(toUntilNonAuto) == "table" and toUntilNonAuto[chest] and tick() < toUntilNonAuto[chest] then
anyCoolingNonAuto = true
continue
end
getgenv()._IsLootingChestsTick = tick()
local confNA, _, btNA = lootSingleChest(chest, LocalPlayer)
if confNA and type(btNA) == "string" and btNA ~= "" then
lootedTypesNonAuto[btNA] = true
end
task.wait(0.15)
end
if anyCoolingNonAuto then
getgenv()._IsLootingChests = true
getgenv()._IsLootingChestsTick = tick()
task.wait(0.25)
end
end
else
scannedZeroNonAuto = true
end
end)
end
local remainingChests = (scannedZeroNonAuto and {}) or (type(getSeaBossChests) == "function" and getSeaBossChests(not autoSkOwnsLoot)) or {}
local inPostLootGrace = (getgenv()._PostLootMultiChestGraceUntil ~= nil and tick() < getgenv()._PostLootMultiChestGraceUntil)
if #remainingChests == 0 and not inPostLootGrace then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
if not getgenv()._InBossCombat and type(ngungstop) == "function" then
ngungstop()
end
if getgenv().AutoStoreFruit and type(getgenv()._RunFastStoreFruits) == "function" then
task.spawn(pcall, getgenv()._RunFastStoreFruits)
end
if type(getgenv()._StartPostKill3sVerify) == "function" then
getgenv()._StartPostKill3sVerify(getgenv()._LastLootedChestBossType or latchedBossType or "Sea King", 2.0)
else
markPostBossKillHopCooldown(2.0)
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, tick() + 2.0)
end
local curJidDone = game.JobId
local finalDoneType = getgenv()._LastLootedChestBossType or latchedBossType
getgenv()._HasLootedPostKillChest = true
getgenv()._SmLootedCycle = true
if ApiClient and type(ApiClient.SetPostLootEvac) == "function" then
ApiClient:SetPostLootEvac(curJidDone)
end
if (getgenv()._ConfirmedLootCount or 0) > 0 then
if not autoSkOwnsLoot then
if next(lootedTypesNonAuto) ~= nil then
for btDoneNA in pairs(lootedTypesNonAuto) do
getgenv()._SmLootedCycle = true
local btCopyNA = btDoneNA
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
ApiClient:ReportChestCompleted(curJidDone, btCopyNA)
end)
end)
end
else
getgenv()._SmLootedCycle = true
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
ApiClient:ReportChestCompleted(curJidDone, finalDoneType)
end)
end)
end
else
local pendingDone = getgenv()._PendingLootedBossTypes
if type(pendingDone) == "table" and next(pendingDone) ~= nil then
getgenv()._PendingLootedBossTypes = nil
for btPend in pairs(pendingDone) do
getgenv()._SmLootedCycle = true
local btPendCopy = btPend
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
ApiClient:ReportChestCompleted(curJidDone, btPendCopy)
end)
end)
end
else
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
ApiClient:ReportChestCompleted(curJidDone, finalDoneType)
end)
end)
end
end
end
if type(checkAndReportInventoryChanges) == "function" then
task.spawn(checkAndReportInventoryChanges)
end
return true
end
end
local autoSkOwnsLootExit = (getgenv().AutoSeaKing == true and getgenv()._AutoSeaKingLoopAlive == true)
if not (autoSkOwnsLootExit and (tick() - (getgenv()._IsLootingChestsTick or 0)) < 15) then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
getgenv()._CurrentLootingChestBossType = nil
end
return false
end
if isSmUnleashed or isAnyBossAlive or waitingForPostKillChests or (skSpawnTime >= 0 and skSpawnTime <= math.max(effHoldHop, effEarlyHop) and not bootOrDupBypassHop) then
task.wait(1)
else
local lootedOk = hasCollectedChest()
if not lootedOk then
local finalChestCheck6 = (type(getSeaBossChests) == "function" and #getSeaBossChests(true)) or 0
if finalChestCheck6 == 0 then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
end
end
local dwell = tick() - (getgenv()._ServerEntryTick or tick())
local reqDwellPostLoot = math.max(MIN_HOP_DWELL_TIME, getAdaptiveSafeDwell())
if dwell >= reqDwellPostLoot and tick() >= (getgenv()._PostBossKillHopReadyTick or 0) then
spamTeleport()
else
task.wait(1)
end
end
end
end
end)
if not okSkIter then
warn("[TestHub SeaKingHop] ⚠️ Lỗi vòng lặp tự phục hồi: " .. tostring(errSkIter))
getgenv()._LastLoopError = { loop = "SeaKingHop", err = tostring(errSkIter), t = tick() }
end
end
if getgenv()._SeaKingHopLoopGen == myGen then
getgenv()._SeaKingHopLoopAlive = false
end
end)
end
addLockedOnToggle(sTab, {
Name = "Auto Hop Thông Minh | Beta (Sea King, Hydra) [Locked ON]",
SettingKey = "autoskhdhop",
GlobalKey = "SeaKinghop",
OnActive = function(allowForce)
startSeaKingHopLoop(allowForce)
end
})
sTab:AddSlider({
Name = "Thời gian Chờ HD+SK (giây)",
Min = 30,
Max = 150,
Default = math.clamp(tonumber(Settings.HopThreshold) or 150, 30, 150),
Increment = 5,
ValueName = "giây",
Callback = function(value)
local clampedSkHold = math.clamp(tonumber(value) or 150, 30, 150)
Settings.HopThreshold = clampedSkHold
Settings.hunterLeadTime = math.clamp(clampedSkHold, 30, 150)
SaveSettings()
end
})
local player = game:GetService("Players").LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local fruitStorage = replicatedStorage:FindFirstChild("Chest") and replicatedStorage.Chest:FindFirstChild("Fruits")
getgenv().AutoStoreFruit = (Settings.autocat ~= false)
local function ClickButton(path)
if path then
local guiSvc = game:GetService("GuiService")
pcall(function()
guiSvc.SelectedObject = path
if guiSvc.SelectedObject == path then
local vim = game:GetService("VirtualInputManager")
vim:SendKeyEvent(true, 13, false, game)
task.wait()
vim:SendKeyEvent(false, 13, false, game)
end
end)
task.wait()
pcall(function() guiSvc.SelectedObject = nil end)
end
end
local function triggerCollectButton()
local efb = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("EatFruitBecky")
local button = efb and efb:FindFirstChild("Dialogue") and efb.Dialogue:FindFirstChild("Collect")
if button then
pcall(function()
ClickButton(button)
if firesignal and button.MouseButton1Click then
firesignal(button.MouseButton1Click)
end
end)
return true
end
return false
end
local function EatFruit()
local character = player.Character
if not character then return end
local tool = character:FindFirstChildOfClass("Tool")
if tool then
pcall(function()
triggerCollectButton()
end)
end
end
local function storeSingleFruit(fruitTool)
if not fruitTool or not fruitTool.Parent then return false end
local fruitName = fruitTool.Name
local character = player.Character
if not character then return false end
pcall(function()
local rem = replicatedStorage:FindFirstChild("Chest")
and replicatedStorage.Chest:FindFirstChild("Remotes")
and replicatedStorage.Chest.Remotes:FindFirstChild("Events")
and replicatedStorage.Chest.Remotes.Events:FindFirstChild("CollectFruit")
if rem then
rem:FireServer(fruitTool)
rem:FireServer(fruitName)
end
end)
task.wait(0.05)
local bpNow = player:FindFirstChild("Backpack")
if not fruitTool.Parent or (fruitTool.Parent ~= character and fruitTool.Parent ~= bpNow) then
return true
end
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
return false
end
local function unequipFruitToBackpack()
local bpBack = player and player:FindFirstChildOfClass("Backpack")
if fruitTool and fruitTool.Parent == character and bpBack then
pcall(function() fruitTool.Parent = bpBack end)
end
end
pcall(function()
fruitTool.Parent = character
end)
task.wait(0.05)
if not fruitTool.Parent then return true end
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
unequipFruitToBackpack()
return false
end
pcall(function()
fruitTool:Activate()
end)
pcall(function()
local vu = game:GetService("VirtualUser")
vu:Button1Down(Vector2.new(0, 0))
task.wait(0.02)
vu:Button1Up(Vector2.new(0, 0))
end)
local deadline = tick() + 0.8
while tick() < deadline do
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
unequipFruitToBackpack()
return false
end
bpNow = player:FindFirstChild("Backpack")
if not fruitTool.Parent or (fruitTool.Parent ~= character and fruitTool.Parent ~= bpNow) then
return true
end
if triggerCollectButton() then
task.wait(0.05)
break
end
task.wait(0.05)
end
local checkDeadline = tick() + 0.6
while tick() < checkDeadline do
if type(getBossRoot) == "function" and getBossRoot() ~= nil then
unequipFruitToBackpack()
return false
end
bpNow = player:FindFirstChild("Backpack")
if not fruitTool.Parent or (fruitTool.Parent ~= character and fruitTool.Parent ~= bpNow) then
return true
end
task.wait(0.05)
end
bpNow = player:FindFirstChild("Backpack")
local storedRes = (not fruitTool.Parent) or (fruitTool.Parent ~= character and fruitTool.Parent ~= bpNow)
if not storedRes then
unequipFruitToBackpack()
end
return storedRes
end
local _cachedFruitStoreRaw = nil
local _cachedStoredFruitsTbl = {}
local function FastStoreAllFruits(allowDuringLoot)
if getgenv()._IsStoringFruit and (tick() - (getgenv()._IsStoringFruitTick or 0)) < 10 then
return
end
local backpack = player:FindFirstChild("Backpack")
local character = player.Character
if not backpack or not character then return end
if not fruitStorage then
fruitStorage = replicatedStorage:FindFirstChild("Chest") and replicatedStorage.Chest:FindFirstChild("Fruits")
end
local psPre = player:FindFirstChild("PlayerStats")
local eatenDfName = (psPre and psPre:FindFirstChild("DFName") and tostring(psPre.DFName.Value or "")) or ""
local candidates = {}
local function checkContainer(cont)
if not cont then return end
for _, item in ipairs(cont:GetChildren()) do
if item:IsA("Tool") then
local tipLow = (item.ToolTip or ""):lower()
if (eatenDfName ~= "" and item.Name == eatenDfName)
or tipLow == "fruit power"
or tipLow:find("power", 1, true)
or tipLow:find("sword", 1, true)
or tipLow:find("combat", 1, true)
or tipLow:find("melee", 1, true)
or tipLow:find("fighting", 1, true)
or item:FindFirstChild("SwordClient")
or item:FindFirstChild("SwordServer")
or item:FindFirstChild("MeleeClient")
or item:FindFirstChild("CombatClient") then
continue
end
local isFruit = (fruitStorage and fruitStorage:FindFirstChild(item.Name) ~= nil)
or (item.Name:match("Fruit$") ~= nil)
or (item:FindFirstChild("DevilFruit") ~= nil or item:FindFirstChild("Fruit") ~= nil)
if isFruit and item.Name ~= "SnowSnow" and item.Name ~= "Cyborg" and item.Name ~= "None" then
table.insert(candidates, item)
end
end
end
end
checkContainer(backpack)
checkContainer(character)
if #candidates == 0 then return end
if getgenv()._InBossCombat or getgenv()._ActiveM1Boss ~= nil or ((not allowDuringLoot) and getgenv()._IsLootingChests) or (type(getBossRoot) == "function" and getBossRoot() ~= nil) then
return
end
local ps = player:FindFirstChild("PlayerStats")
local fruitStore = ps and ps:FindFirstChild("FruitStore")
local fruitStorageLimit = ps and ps:FindFirstChild("FruitStorage")
if not fruitStore or not fruitStorageLimit then return end
local rawStr = tostring(fruitStore.Value or "")
if rawStr ~= _cachedFruitStoreRaw then
local decodedTbl = {}
if rawStr ~= "" then
local okDec, dec = pcall(HttpService.JSONDecode, HttpService, rawStr)
if okDec and type(dec) == "table" then
decodedTbl = dec
end
end
_cachedFruitStoreRaw = rawStr
_cachedStoredFruitsTbl = decodedTbl
end
local storedFruits = _cachedStoredFruitsTbl
local storageLimit = tonumber(fruitStorageLimit.Value) or 1
getgenv()._IsStoringFruit = true
getgenv()._IsStoringFruitTick = tick()
pcall(function()
for _, fruitTool in ipairs(candidates) do
if not getgenv().AutoStoreFruit or getgenv()._TestHubBootGen ~= _myBootGen then break end
if getgenv()._InBossCombat or getgenv()._ActiveM1Boss ~= nil or ((not allowDuringLoot) and getgenv()._IsLootingChests) or (type(getBossRoot) == "function" and getBossRoot() ~= nil) then break end
local fruitName = fruitTool.Name
local currentAmount = tonumber(storedFruits[fruitName]) or 0
if currentAmount < storageLimit then
local storedOk = storeSingleFruit(fruitTool)
if storedOk then
storedFruits[fruitName] = currentAmount + 1
_cachedFruitStoreRaw = nil
getgenv()._LastAutoStoredFruitTick = tick()
end
task.wait(0.05)
end
end
end)
getgenv()._IsStoringFruit = false
getgenv()._IsStoringFruitTick = nil
pcall(function()
if sea(2) and type(ensureSwordEquippedForBoss) == "function" then
ensureSwordEquippedForBoss(player)
end
end)
end
getgenv()._RunFastStoreFruits = FastStoreAllFruits
local _fruitConn = nil
startAutoStoreFruitLoop = function(forceRestart)
getgenv().AutoStoreFruit = true
Settings.autocat = true
if not forceRestart and getgenv()._AutoStoreLoopAlive and getgenv()._AutoStoreLoopBootGen == _myBootGen then
return
end
getgenv()._AutoStoreLoopGen = (getgenv()._AutoStoreLoopGen or 0) + 1
local myGen = getgenv()._AutoStoreLoopGen
getgenv()._AutoStoreLoopAlive = true
getgenv()._AutoStoreLoopBootGen = _myBootGen
task.spawn(function()
while getgenv().AutoStoreFruit and getgenv()._AutoStoreLoopGen == myGen and getgenv()._TestHubBootGen == _myBootGen do
pcall(FastStoreAllFruits)
task.wait(2.0)
end
if getgenv()._AutoStoreLoopGen == myGen then
getgenv()._AutoStoreLoopAlive = false
end
end)
local function bindAutoStoreBackpack(bp)
if not bp then return end
_fruitConn = trackConnection("AutoStoreBpAdded", bp.ChildAdded:Connect(function(child)
if not getgenv().AutoStoreFruit or getgenv()._TestHubBootGen ~= _myBootGen then return end
if not child:IsA("Tool") then return end
task.wait(0.05)
if getgenv().AutoStoreFruit and getgenv()._TestHubBootGen == _myBootGen then
pcall(FastStoreAllFruits)
end
end))
end
pcall(function()
bindAutoStoreBackpack(player:FindFirstChild("Backpack"))
trackConnection("AutoStorePlayerChild", player.ChildAdded:Connect(function(child)
if getgenv()._TestHubBootGen ~= _myBootGen or not getgenv().AutoStoreFruit then return end
if child:IsA("Backpack") then
bindAutoStoreBackpack(child)
end
end))
end)
end
local function StoreFruit()
startAutoStoreFruitLoop(false)
end
sTab:AddToggle({
Name = "Auto Cất Fruit",
Default = (Settings.autocat ~= false),
Callback = function(Value)
Settings.autocat = Value
if getgenv()._BootCompleted then
Settings.manualDisableAutocat = (not Value)
end
SaveSettings()
getgenv().AutoStoreFruit = Value
if Value then
startAutoStoreFruitLoop(true)
else
getgenv()._AutoStoreLoopGen = (getgenv()._AutoStoreLoopGen or 0) + 1
getgenv()._AutoStoreLoopAlive = false
if _fruitConn then
pcall(function() _fruitConn:Disconnect() end)
_fruitConn = nil
end
end
end
})
end
local Tab = Window:MakeTab({
Name = "Tối Ưu & FPS",
Icon = "rbxassetid://4483345998",
PremiumOnly = false
})
local Webhook_URL = ""
local httprequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
local avatarUrls = {
"https://i.imgur.com/CLXQeH6.jpeg",
"https://i.imgur.com/XCawMZG.png",
"https://i.imgur.com/h1iPjBY.jpeg",
"https://i.imgur.com/gtePhRZ.jpeg"
}
local function getRandomAvatarUrl()
local randomIndex = math.random(1, #avatarUrls)
local selectedUrl = avatarUrls[randomIndex]
return selectedUrl
end
local function sendTeleportErrorWebhook(reason, targetJob)
if Settings.enableErrorWebhook ~= true then return end
local rKey = tostring(reason or "unknown")
getgenv()._LastErrorWebhookTicks = getgenv()._LastErrorWebhookTicks or {}
local nowW = tick()
if (nowW - (getgenv()._LastErrorWebhookTicks[rKey] or 0)) < 60 then return end
getgenv()._LastErrorWebhookTicks[rKey] = nowW
local jobLabel = tostring(targetJob or getgenv()._LastAttemptedJobId or Settings.jobId or "N/A")
task.spawn(function()
pcall(function()
if not httprequest or not Webhook_URL or Webhook_URL == "" then return end
local payload = {
content = "``` " .. tostring(game.Players.LocalPlayer and game.Players.LocalPlayer.Name or "Player") .. " | " .. jobLabel .. " - " .. rKey .. "```",
username = "🔴 Lỗi Tele",
avatar_url = getRandomAvatarUrl()
}
local jsonPayload = HttpService:JSONEncode(payload)
httprequest({
Url = Webhook_URL,
Method = "POST",
Headers = { ["Content-Type"] = "application/json" },
Body = jsonPayload
})
end)
end)
end
local function onTeleportFailed(failedPlayer, teleportResult, errorMessage, placeId)
local resName = ""
pcall(function()
resName = tostring((teleportResult and teleportResult.Name) or teleportResult or "")
end)
local resLow = resName:lower()
local errLow = tostring(errorMessage or ""):lower()
local isInProgressErr = (resName == "IsTeleporting") or (resLow:find("isteleporting") ~= nil) or (errLow:find("previous teleport") ~= nil)
if not isInProgressErr then
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
getgenv()._TeleportAttemptSeq = (getgenv()._TeleportAttemptSeq or 0) + 1
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
else
local nowExt = tick()
getgenv()._IsTeleportingExtendStartTick = getgenv()._IsTeleportingExtendStartTick or (getgenv()._LastTeleportTick or nowExt)
if (nowExt - getgenv()._IsTeleportingExtendStartTick) >= 45.0 then
if type(getgenv()._SetJoinStatusPill) == "function" then pcall(getgenv()._SetJoinStatusPill, "") end
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
else
getgenv()._LastTeleportTick = nowExt
end
end
local isUnauthorizedErr = (resName == "Unauthorized")
or (resName == "Restricted")
or (errLow:find("unauthorized", 1, true) ~= nil)
or (errLow:find("restricted", 1, true) ~= nil)
or (errLow:find("không có quyền", 1, true) ~= nil)
local isError769 = isUnauthorizedErr
or (resName == "Failure")
or (errLow:find("769", 1, true) ~= nil)
or (errLow:find("http error", 1, true) ~= nil)
local isFullErr = (resName == "GameFull")
local isFloodedErr = (resName == "Flooded")
local isDeadServerErr = (resName == "GameNotFound")
or (resName == "GameEnded")
or isUnauthorizedErr
or (not isFullErr and not isFloodedErr and (
((errLow:find("772", 1, true) ~= nil) and (errLow:find("full", 1, true) == nil and errLow:find("đầy", 1, true) == nil))
or (errLow:find("773", 1, true) ~= nil)
or (errLow:find("524", 1, true) ~= nil)
or (errLow:find("closed", 1, true) ~= nil)
or (errLow:find("ended", 1, true) ~= nil)
or (errLow:find("not found", 1, true) ~= nil)
or (errLow:find("shut", 1, true) ~= nil)
or (errLow:find("đã đóng", 1, true) ~= nil)
or (errLow:find("kết thúc", 1, true) ~= nil)
or (errLow:find("không tìm thấy", 1, true) ~= nil)
))
local isExact771 = (errLow:find("771", 1, true) ~= nil)
local isExact256 = (errLow:find("256", 1, true) ~= nil)
local lastJobPre = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(getgenv()._LastAttemptedJobId) or tostring(getgenv()._LastAttemptedJobId or ""):lower()
if lastJobPre ~= "" and (isExact771 or isExact256) and ApiClient and type(ApiClient.PurgeDeadServerAsync) == "function" then
ApiClient:PurgeDeadServerAsync(lastJobPre, isExact256 and 256 or 771)
end
if lastJobPre ~= "" and type(getgenv()._HandleFullSniperResult) == "function" then
if isFullErr and getgenv()._HandleFullSniperResult(lastJobPre, "GameFull") then
return
elseif isFloodedErr and getgenv()._HandleFullSniperResult(lastJobPre, "Flooded") then
return
elseif isDeadServerErr or isError769 or isUnauthorizedErr then
getgenv()._HandleFullSniperResult(lastJobPre, "Abort")
end
end
if (isError769 or isUnauthorizedErr) and not isInProgressErr and not isFullErr and not isFloodedErr and not isDeadServerErr then
getgenv()._ConsecutiveTpErrors = (getgenv()._ConsecutiveTpErrors or 0) + 1
getgenv()._LastTpErrorTick = tick()
elseif not isInProgressErr then
getgenv()._LastTpErrorTick = tick()
end
if isError769 or isDeadServerErr then
getgenv()._CachedPriorityBossResult = nil
getgenv()._LocalRobloxApiPool = nil
end
getgenv()._SafeJoinMutex = false
getgenv()._TeleportEnteringMutex = false
if isFloodedErr then
getgenv()._ConsecutiveFlooded = (getgenv()._ConsecutiveFlooded or 0) + 1
else
getgenv()._ConsecutiveFlooded = 0
end
if isFullErr then
getgenv()._ConsecutiveFullErrors = (getgenv()._ConsecutiveFullErrors or 0) + 1
getgenv()._HopSlotOffset = (getgenv()._HopSlotOffset or 0) + 1
else
getgenv()._ConsecutiveFullErrors = 0
end
local uidTp = (game.Players.LocalPlayer and tonumber(game.Players.LocalPlayer.UserId)) or 0
local fullRetrySec = 0.5 + ((uidTp % 5) * 0.05)
local retryBackoff = (isFloodedErr and (((getgenv()._ConsecutiveFlooded or 0) >= 2) and 35 or 24))
or (isInProgressErr and 12)
or (isError769 and (((getgenv()._ConsecutiveTpErrors or 0) >= 2) and 10 or 8))
or (isFullErr and fullRetrySec)
or (isDeadServerErr and 3.0)
or 5
if not isInProgressErr then
pcall(function() game:GetService("GuiService"):ClearError() end)
end
if (isFullErr or isDeadServerErr) and not isError769 and retryBackoff < GLOBAL_MIN_HOP_INTERVAL then
getgenv()._TeleportInvokeLockTick = tick() - (GLOBAL_MIN_HOP_INTERVAL - retryBackoff)
getgenv()._LastGlobalHopTick = tick() - (GLOBAL_MIN_HOP_INTERVAL - retryBackoff)
local backEpoch = ApiClient:GetNowEpoch() - math.max(0, math.floor(GLOBAL_MIN_HOP_INTERVAL - retryBackoff))
getgenv()._LastGlobalHopEpoch = backEpoch
task.spawn(function()
pcall(function() safeWriteFile(getLastHopStampFile(), tostring(backEpoch)) end)
end)
else
getgenv()._TeleportInvokeLockTick = tick()
if isFloodedErr or isError769 then
markCrossServerHopNow()
end
end
getgenv()._NextAllowedTeleportTick = tick() + retryBackoff
if getgenv()._IsLootingChests and not (type(getSeaBossChests) == "function" and #getSeaBossChests() > 0) then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
end
local lastJob = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(getgenv()._LastAttemptedJobId) or tostring(getgenv()._LastAttemptedJobId or ""):lower()
if not isInProgressErr and lastJob ~= "" and ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
ApiClient:ReleaseClaimedJob(lastJob, true)
end
if not isInProgressErr and lastJob ~= "" then
if type(getgenv()._PruneFailedServersCooldown) == "function" then
getgenv()._PruneFailedServersCooldown(false)
end
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
local gfJitter = (tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0) % 7
local cdSec = ((isExact771 or isExact256) and 1800) or (isFullErr and (35 + gfJitter)) or 25
if not isFloodedErr then
getgenv()._FailedServersCooldown[lastJob] = math.max(getgenv()._FailedServersCooldown[lastJob] or 0, tick() + cdSec)
end
if isExact771 or isExact256 then
saveTeleportedServers(lastJob, true)
if ApiClient then
if type(ApiClient._DeleteLocalBossTimersForJob) == "function" then
ApiClient:_DeleteLocalBossTimersForJob(lastJob)
elseif type(ApiClient._DeleteLocalBossTimerAsync) == "function" then
ApiClient:_DeleteLocalBossTimerAsync(lastJob, "Hydra")
ApiClient:_DeleteLocalBossTimerAsync(lastJob, "Sea King")
end
end
end
if type(getgenv()._RankedPriorityBossPool) == "table" then
for i = #getgenv()._RankedPriorityBossPool, 1, -1 do
local item = getgenv()._RankedPriorityBossPool[i]
if item and ApiClient:NormalizeJobId(item.jobId) == lastJob then
table.remove(getgenv()._RankedPriorityBossPool, i)
end
end
end
if not isFloodedErr then
warn(string.format("[TeleportFailed] Ghi nhận cooldown cục bộ %ds cho server: %s (%s)", cdSec, tostring(lastJob), resName))
end
end
warn(string.format("[TeleportFailed] PlaceId: %s | Result: %s | Error: %s", tostring(placeId), resName, tostring(errorMessage)))
local reason = "❌ Xảy Ra Lỗi Bất Thường (" .. resName .. ")"
local shouldDeleteJobId = true
if isFullErr then
reason = "🟡 Server Full Không Thể Join (Capacity Guard)"
shouldDeleteJobId = false
elseif resName == "GameNotFound" or resName == "GameEnded" then
reason = "🚫 Server Không Tồn Tại / Đã Đóng"
elseif resName == "Failure" then
reason = "⚠️ Lỗi 769 / HTTP Teleport Failure"
elseif resName == "Unauthorized" then
reason = "⛔ Không Có Quyền Vào Server Này (769/Unauthorized)"
elseif isInProgressErr then
reason = "🔄 Đang Trong Quá Trình Dịch Chuyển (IsTeleporting)"
shouldDeleteJobId = false
elseif isFloodedErr then
reason = "🌊 Spam Dịch Chuyển Quá Nhiều (Flooded)"
shouldDeleteJobId = false
end
if lastJob and lastJob ~= "" and ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" then
if isFullErr then
task.spawn(function()
pcall(function()
local lpRep = game.Players.LocalPlayer
ApiClient:Post("/api/boss/report", {
action = "capacity_update",
status = "full",
jobId = lastJob,
playerCount = 12,
reason = "GameFull",
user = (lpRep and lpRep.Name) or "Unknown"
})
end)
end)
end
end
if not isInProgressErr then
warn("[TestHub] ⚠️ Teleport fail: " .. tostring(reason))
sendTeleportErrorWebhook(reason, lastJob)
end
if shouldDeleteJobId and not isInProgressErr and Settings.jobId and Settings.jobId ~= "" then
Settings.jobId = ""
SaveSettings()
end
end
trackConnection("TeleportFailed", game:GetService("TeleportService").TeleportInitFailed:Connect(onTeleportFailed))
task.spawn(function()
pcall(function()
local cg = game:GetService("CoreGui")
local promptOverlay = cg:WaitForChild("RobloxPromptGui", 10) and cg.RobloxPromptGui:WaitForChild("promptOverlay", 10)
if not promptOverlay or getgenv()._TestHubBootGen ~= _myBootGen then return end
local function firePromptButton(btn)
if not btn then return end
pcall(function()
if type(getconnections) == "function" then
if btn.MouseButton1Click then
for _, conn in ipairs(getconnections(btn.MouseButton1Click)) do
pcall(function() conn:Fire() end)
end
end
if btn.Activated then
for _, conn in ipairs(getconnections(btn.Activated)) do
pcall(function() conn:Fire() end)
end
end
elseif type(firesignal) == "function" then
if btn.MouseButton1Click then pcall(firesignal, btn.MouseButton1Click) end
if btn.Activated then pcall(firesignal, btn.Activated) end
end
end)
end
local function handlePrompt(child)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if not child or child.Name ~= "ErrorPrompt" then return end
if child:IsA("GuiObject") and not child.Visible then return end
local now = tick()
if getgenv()._DisconnectRetryActive and (now - (getgenv()._DisconnectRetryTick or 0)) < 20 then
return
end
if getgenv()._HandlingErrorPrompt and (now - (getgenv()._HandlingErrorPromptTick or 0) < 10) then
return
end
getgenv()._HandlingErrorPrompt = true
getgenv()._HandlingErrorPromptTick = now
local myPromptSeq = (getgenv()._HandlingErrorPromptSeq or 0) + 1
getgenv()._HandlingErrorPromptSeq = myPromptSeq
task.spawn(function()
local okModal, modalErr = pcall(function()
task.wait(0.4)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if not child.Parent or (child:IsA("GuiObject") and not child.Visible) then
return
end
local promptText = ""
pcall(function()
for _, desc in ipairs(child:GetDescendants()) do
if desc:IsA("TextLabel") and type(desc.Text) == "string" and desc.Text ~= "" then
promptText = promptText .. " " .. desc.Text
end
end
end)
local lowerText = promptText:lower()
local isSameAccount273 = (lowerText:find("273", 1, true) ~= nil)
local isDisconnectError = (lowerText:find("256", 1, true) ~= nil)
or (lowerText:find("277", 1, true) ~= nil)
or (lowerText:find("279", 1, true) ~= nil)
or (lowerText:find("266", 1, true) ~= nil)
or (lowerText:find("267", 1, true) ~= nil)
or (lowerText:find("268", 1, true) ~= nil)
or (lowerText:find("274", 1, true) ~= nil)
or (lowerText:find("288", 1, true) ~= nil)
or (lowerText:find("291", 1, true) ~= nil)
or (lowerText:find("292", 1, true) ~= nil)
or (lowerText:find("disconnected", 1, true) ~= nil)
or (lowerText:find("lost connection", 1, true) ~= nil)
or (lowerText:find("mất kết nối", 1, true) ~= nil)
or (lowerText:find("kicked", 1, true) ~= nil)
or (lowerText:find("bị đuổi", 1, true) ~= nil)
or (lowerText:find("shutdown", 1, true) ~= nil)
or (lowerText:find("shut down", 1, true) ~= nil)
local isInProgressModal = (lowerText:find("previous teleport", 1, true) ~= nil)
or (lowerText:find("isteleporting", 1, true) ~= nil)
local isFullModal = (lowerText:find("server is full", 1, true) ~= nil)
or (lowerText:find("gamefull", 1, true) ~= nil)
or (lowerText:find("experience is full", 1, true) ~= nil)
or ((lowerText:find("772", 1, true) ~= nil) and (lowerText:find("đầy", 1, true) ~= nil or lowerText:find("full", 1, true) ~= nil))
local isUnauthorizedModal = (lowerText:find("unauthorized", 1, true) ~= nil)
or (lowerText:find("restricted", 1, true) ~= nil)
or (lowerText:find("không có quyền", 1, true) ~= nil)
local isError769Modal = isUnauthorizedModal
or (lowerText:find("769", 1, true) ~= nil)
or (lowerText:find("766", 1, true) ~= nil)
or (lowerText:find("767", 1, true) ~= nil)
or (lowerText:find("768", 1, true) ~= nil)
or (lowerText:find("770", 1, true) ~= nil)
or (lowerText:find("774", 1, true) ~= nil)
or (lowerText:find("775", 1, true) ~= nil)
or (lowerText:find("unknown exception", 1, true) ~= nil)
or (lowerText:find("http error", 1, true) ~= nil)
local isTeleportModalError = isError769Modal or isFullModal
or (lowerText:find("524", 1, true) ~= nil)
or (lowerText:find("771", 1, true) ~= nil)
or (lowerText:find("772", 1, true) ~= nil)
or (lowerText:find("773", 1, true) ~= nil)
or (lowerText:find("teleport", 1, true) ~= nil)
or (lowerText:find("dịch chuyển", 1, true) ~= nil)
local isFloodedModal = (lowerText:find("flood", 1, true) ~= nil)
or (lowerText:find("too fast", 1, true) ~= nil)
or (lowerText:find("rate limit", 1, true) ~= nil)
local isDeadServerModal = isTeleportModalError and (not isDisconnectError) and (not isFullModal) and (not isFloodedModal) and (
(lowerText:find("524", 1, true) ~= nil)
or (lowerText:find("771", 1, true) ~= nil)
or (lowerText:find("772", 1, true) ~= nil)
or (lowerText:find("773", 1, true) ~= nil)
or (lowerText:find("gameended", 1, true) ~= nil)
or (lowerText:find("ended", 1, true) ~= nil)
or (lowerText:find("kết thúc", 1, true) ~= nil)
or (lowerText:find("not found", 1, true) ~= nil)
or (lowerText:find("không tìm thấy", 1, true) ~= nil)
or (lowerText:find("shut", 1, true) ~= nil)
or (lowerText:find("closed", 1, true) ~= nil)
or (lowerText:find("đã đóng", 1, true) ~= nil)
or (lowerText:find("no longer", 1, true) ~= nil)
)
warn(string.format("[TestHub ErrorRecovery] 🚨 Phát hiện ErrorPrompt (Disconnect=%s, TP=%s, E769=%s, Full=%s, InProg=%s): %s",
tostring(isDisconnectError), tostring(isTeleportModalError), tostring(isError769Modal), tostring(isFullModal), tostring(isInProgressModal), promptText:sub(1, 140)))
local badJobPreM = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(getgenv()._LastAttemptedJobId) or tostring(getgenv()._LastAttemptedJobId or ""):lower()
local isSniperFullModal = (isFullModal or isFloodedModal) and badJobPreM ~= "" and type(getgenv()._FullSniperState) == "table" and getgenv()._FullSniperState.active == true and getgenv()._FullSniperState.jobId == badJobPreM and getgenv()._FullSniperState.bootGen == _myBootGen
local skipReconnectBtn = isDisconnectError or isDeadServerModal or isError769Modal or isSniperFullModal
pcall(function()
local btnArea = child:FindFirstChild("MessageArea")
and child.MessageArea:FindFirstChild("ErrorFrame")
and child.MessageArea.ErrorFrame:FindFirstChild("ButtonArea")
local targetButtons = {}
if btnArea then
local reconnectBtn = btnArea:FindFirstChild("ReconnectButton")
local okBtn = btnArea:FindFirstChild("OkButton")
local leaveBtn = btnArea:FindFirstChild("LeaveButton")
if not skipReconnectBtn and reconnectBtn then table.insert(targetButtons, reconnectBtn) end
if okBtn then table.insert(targetButtons, okBtn) end
if #targetButtons == 0 and not skipReconnectBtn and leaveBtn then table.insert(targetButtons, leaveBtn) end
if #targetButtons == 0 and not skipReconnectBtn then
local anyBtn = btnArea:FindFirstChildWhichIsA("GuiButton")
if anyBtn then table.insert(targetButtons, anyBtn) end
end
end
for _, b in ipairs(targetButtons) do
firePromptButton(b)
end
end)
task.wait(0.15)
pcall(function()
game:GetService("GuiService"):ClearError()
end)
if isInProgressModal then
local nowExtM = tick()
getgenv()._IsTeleportingExtendStartTick = getgenv()._IsTeleportingExtendStartTick or (getgenv()._LastTeleportTick or nowExtM)
if (nowExtM - getgenv()._IsTeleportingExtendStartTick) >= 36.0 then
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
else
getgenv()._LastTeleportTick = nowExtM
end
getgenv()._TeleportInvokeLockTick = nowExtM
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, nowExtM + 16)
return
end
local isErr771Modal = (lowerText:find("771", 1, true) ~= nil)
local isErr256Modal = (lowerText:find("256", 1, true) ~= nil)
if badJobPreM ~= "" and (isErr771Modal or isErr256Modal) then
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[badJobPreM] = math.max(getgenv()._FailedServersCooldown[badJobPreM] or 0, tick() + 1800)
saveTeleportedServers(badJobPreM, true)
if ApiClient and type(ApiClient.PurgeDeadServerAsync) == "function" then
ApiClient:PurgeDeadServerAsync(badJobPreM, isErr256Modal and 256 or 771)
end
end
if badJobPreM ~= "" and type(getgenv()._HandleFullSniperResult) == "function" then
if isFullModal and getgenv()._HandleFullSniperResult(badJobPreM, "GameFull") then
return
elseif isFloodedModal and getgenv()._HandleFullSniperResult(badJobPreM, "Flooded") then
return
elseif isDeadServerModal or isError769Modal or isUnauthorizedModal then
getgenv()._HandleFullSniperResult(badJobPreM, "Abort")
end
end
local handledByTpFailed = ((tick() - (getgenv()._LastTpErrorTick or 0)) < 3.0)
getgenv()._TeleportAttemptSeq = (getgenv()._TeleportAttemptSeq or 0) + 1
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._QueuedTeleportJobId = nil
getgenv()._TestHubQueuedForJobId = nil
if isTeleportModalError and not handledByTpFailed then
if (isError769Modal or isUnauthorizedModal) and (not isFullModal) and (not isFloodedModal) and (not isDeadServerModal) then
getgenv()._ConsecutiveTpErrors = (getgenv()._ConsecutiveTpErrors or 0) + 1
end
getgenv()._LastTpErrorTick = tick()
getgenv()._CachedPriorityBossResult = nil
getgenv()._LocalRobloxApiPool = nil
if isFullModal then
getgenv()._ConsecutiveFullErrors = (getgenv()._ConsecutiveFullErrors or 0) + 1
getgenv()._HopSlotOffset = (getgenv()._HopSlotOffset or 0) + 1
local uidFullM = (game.Players.LocalPlayer and tonumber(game.Players.LocalPlayer.UserId)) or 0
local fullRetryM = 0.5 + ((uidFullM % 5) * 0.05)
local backShift = math.max(0, GLOBAL_MIN_HOP_INTERVAL - fullRetryM)
getgenv()._TeleportInvokeLockTick = tick() - backShift
getgenv()._LastGlobalHopTick = tick() - backShift
getgenv()._NextAllowedTeleportTick = tick() + fullRetryM
local backEpochM = ApiClient:GetNowEpoch() - math.floor(backShift)
getgenv()._LastGlobalHopEpoch = backEpochM
task.spawn(function()
pcall(function() safeWriteFile(getLastHopStampFile(), tostring(backEpochM)) end)
end)
end
local badJob = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(getgenv()._LastAttemptedJobId) or tostring(getgenv()._LastAttemptedJobId or ""):lower()
if badJob ~= "" then
if type(getgenv()._PruneFailedServersCooldown) == "function" then
getgenv()._PruneFailedServersCooldown(false)
end
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
if not isFloodedModal then
local gfJitterM = (tonumber(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId) or 0) % 7
local lockCd = ((isErr771Modal or isErr256Modal) and 1800)
or (isFullModal and (35 + gfJitterM))
or 25
getgenv()._FailedServersCooldown[badJob] = math.max(getgenv()._FailedServersCooldown[badJob] or 0, tick() + lockCd)
if isErr771Modal or isErr256Modal then
saveTeleportedServers(badJob, true)
end
end
if ApiClient then
if isErr771Modal or isErr256Modal then
if type(ApiClient._DeleteLocalBossTimersForJob) == "function" then
ApiClient:_DeleteLocalBossTimersForJob(badJob)
elseif type(ApiClient._DeleteLocalBossTimerAsync) == "function" then
ApiClient:_DeleteLocalBossTimerAsync(badJob, "Hydra")
ApiClient:_DeleteLocalBossTimerAsync(badJob, "Sea King")
end
end
if isFullModal and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" then
task.spawn(function()
pcall(function()
local lpRepM = game.Players.LocalPlayer
ApiClient:Post("/api/boss/report", {
action = "capacity_update",
status = "full",
jobId = badJob,
playerCount = 12,
reason = "GameFull",
user = (lpRepM and lpRepM.Name) or "Unknown"
})
end)
end)
end
if type(ApiClient.ReleaseClaimedJob) == "function" then
ApiClient:ReleaseClaimedJob(badJob, true)
end
end
if type(getgenv()._RankedPriorityBossPool) == "table" then
for i = #getgenv()._RankedPriorityBossPool, 1, -1 do
local item = getgenv()._RankedPriorityBossPool[i]
if item and ApiClient:NormalizeJobId(item.jobId) == badJob then
table.remove(getgenv()._RankedPriorityBossPool, i)
end
end
end
end
end
pcall(safeQueueOnTeleport, nil, true)
local lp = game.Players.LocalPlayer
local originJobId = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(game.JobId) or tostring(game.JobId or ""):lower()
local charReady = (lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") ~= nil)
local targetPlaceId = sea(4) and game.PlaceId or 6381829480
if isDisconnectError then
local badDiscJob = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(getgenv()._LastAttemptedJobId) or tostring(getgenv()._LastAttemptedJobId or ""):lower()
local isSevereDisc = (lowerText:find("kicked", 1, true) ~= nil)
or (lowerText:find("bị đuổi", 1, true) ~= nil)
or (lowerText:find("shutdown", 1, true) ~= nil)
or (lowerText:find("shut down", 1, true) ~= nil)
or (lowerText:find("267", 1, true) ~= nil)
or (lowerText:find("274", 1, true) ~= nil)
or (lowerText:find("288", 1, true) ~= nil)
local discTtl = (isErr771Modal or isErr256Modal) and 1800 or 25
if badDiscJob ~= "" and (tick() - (getgenv()._LastTeleportTick or 0)) < 30 then
if not isSameAccount273 then
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[badDiscJob] = math.max(getgenv()._FailedServersCooldown[badDiscJob] or 0, tick() + discTtl)
end
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" then
pcall(function() ApiClient:ReleaseClaimedJob(badDiscJob, true) end)
end
end
if (not isSameAccount273) and #originJobId >= 32 and (badDiscJob == "" or badDiscJob == originJobId or isSevereDisc) then
local origTtl = (isErr771Modal or isErr256Modal) and 1800 or 25
getgenv()._FailedServersCooldown = getgenv()._FailedServersCooldown or {}
getgenv()._FailedServersCooldown[originJobId] = math.max(getgenv()._FailedServersCooldown[originJobId] or 0, tick() + origTtl)
if isErr771Modal or isErr256Modal then
pcall(function() saveTeleportedServers(originJobId, true) end)
end
end
end
if isDisconnectError or (not charReady and not isTeleportModalError and not isFullModal and not isFloodedModal and getgenv()._UserHopPaused ~= true) then
local discJit = (tonumber(lp and lp.UserId) or 0) % 10
getgenv()._DisconnectRetryActive = true
getgenv()._DisconnectRetryTick = tick()
getgenv()._TeleportInvokeLockTick = 0
getgenv()._NextAllowedTeleportTick = 0
task.wait(0.8 + (discJit * 0.6))
if getgenv()._TestHubBootGen ~= _myBootGen or getgenv()._HandlingErrorPromptSeq ~= myPromptSeq then return end
for discAttempt = 1, 20 do
if getgenv()._TestHubBootGen ~= _myBootGen or getgenv()._HandlingErrorPromptSeq ~= myPromptSeq then return end
if ApiClient:NormalizeJobId(game.JobId) ~= originJobId and game.JobId ~= "" then return end
local nowDisc = tick()
getgenv()._HandlingErrorPromptTick = nowDisc
getgenv()._DisconnectRetryTick = nowDisc
pcall(function() game:GetService("GuiService"):ClearError() end)
pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(true) end)
local joinedDiscSmart = false
if discAttempt <= 3 then
local prevHandlingEP = getgenv()._HandlingErrorPrompt
local prevHandlingSeq = getgenv()._HandlingErrorPromptSeq
pcall(function()
local pickedDisc = findValidServer(targetPlaceId, true)
if pickedDisc and pickedDisc.JobId then
getgenv()._HandlingErrorPrompt = false
local okJ, resJ = pcall(safeJoinServer, pickedDisc.PlaceId or targetPlaceId, pickedDisc.JobId, "DisconnectRecovery", pickedDisc.IsBossPriority == true, nil, pickedDisc.IsSkHdBoss == true)
joinedDiscSmart = (okJ and resJ == true)
end
end)
if getgenv()._HandlingErrorPromptSeq == prevHandlingSeq then
getgenv()._HandlingErrorPrompt = prevHandlingEP
end
end
if not joinedDiscSmart then
getgenv()._LastAttemptedJobId = ""
pcall(safeQueueOnTeleport, nil, true)
pcall(markCrossServerHopNow)
pcall(function()
game:GetService("TeleportService"):Teleport(targetPlaceId, lp)
end)
end
if discAttempt < 20 then
task.wait(12.0 + (discJit % 6))
if getgenv()._TestHubBootGen ~= _myBootGen or getgenv()._HandlingErrorPromptSeq ~= myPromptSeq then return end
local stillPrompt = false
pcall(function()
local cg = game:GetService("CoreGui")
local po = cg:FindFirstChild("RobloxPromptGui") and cg.RobloxPromptGui:FindFirstChild("promptOverlay")
local ep = po and po:FindFirstChild("ErrorPrompt")
stillPrompt = (ep ~= nil and (not ep:IsA("GuiObject") or ep.Visible))
end)
local curCharReady = (lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") ~= nil)
if not stillPrompt and curCharReady and not isDisconnectError then
break
end
end
end
elseif not handledByTpFailed and not isFullModal then
local modalBackoff = isFullModal and 2.5 or (isError769Modal and 6 or 5)
getgenv()._TeleportInvokeLockTick = tick()
getgenv()._NextAllowedTeleportTick = math.max(getgenv()._NextAllowedTeleportTick or 0, tick() + modalBackoff)
end
end)
if not okModal then
warn("[TestHub ErrorRecovery] Exception in handlePrompt: " .. tostring(modalErr))
end
if getgenv()._HandlingErrorPromptSeq == myPromptSeq then
getgenv()._HandlingErrorPrompt = false
getgenv()._DisconnectRetryActive = false
end
end)
end
local function watchPrompt(child)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if not child or child.Name ~= "ErrorPrompt" then return end
if child:IsA("GuiObject") then
trackConnection("ErrorPromptVisible", child:GetPropertyChangedSignal("Visible"):Connect(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if child.Visible then
handlePrompt(child)
end
end))
end
handlePrompt(child)
end
for _, child in ipairs(promptOverlay:GetChildren()) do
watchPrompt(child)
end
trackConnection("AutoDismissErrorPrompt", promptOverlay.ChildAdded:Connect(watchPrompt))
end)
end)
local Section = Tab:AddSection({
Name = "Boost FPS Và Effect"
})
do
local renderSettings = nil
pcall(function() renderSettings = settings().Rendering end)
local terrain = workspace:FindFirstChildOfClass("Terrain") or workspace.Terrain
local lighting = game:GetService("Lighting")
local materialService = nil
pcall(function() materialService = game:GetService("MaterialService") end)
local originalLightStates = setmetatable({}, { __mode = "k" })
local gfxPassGen = 0
local function clearMeshTexture(obj)
if obj.TextureID ~= "" then
obj.TextureID = ""
end
end
local function zeroParticleRate(obj)
if obj.Rate ~= 0 then
obj.Rate = 0
end
end
local function applyBoostFPS(state, forceStripParts)
gfxPassGen = gfxPassGen + 1
local myPass = gfxPassGen
if state then
pcall(function()
local lp = game.Players.LocalPlayer
local ps = lp and lp:FindFirstChild("PlayerStats")
local hdFx = ps and ps:FindFirstChild("HDEffects")
if hdFx and hdFx:IsA("BoolValue") and hdFx.Value ~= false then
hdFx.Value = false
end
end)
pcall(function()
workspace.ClientAnimatorThrottling = Enum.ClientAnimatorThrottlingMode.Enabled
workspace.InterpolationThrottling = Enum.InterpolationThrottlingMode.Enabled
if renderSettings then
renderSettings.QualityLevel = Enum.QualityLevel.Level01
pcall(function() renderSettings.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01 end)
end
pcall(function()
UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
end)
if materialService then
pcall(function() materialService.Use2022Materials = false end)
end
end)
pcall(function()
if terrain then
if terrain.WaterWaveSize ~= 0 then terrain.WaterWaveSize = 0 end
if terrain.WaterWaveSpeed ~= 0 then terrain.WaterWaveSpeed = 0 end
if terrain.WaterReflectance ~= 0 then terrain.WaterReflectance = 0 end
if terrain.WaterTransparency ~= 1 then terrain.WaterTransparency = 1 end
if type(sethiddenproperty) == "function" then
pcall(sethiddenproperty, terrain, "Decoration", false)
else
pcall(function() terrain.Decoration = false end)
end
for _, child in ipairs(terrain:GetChildren()) do
if child:IsA("Clouds") then
if not originalLightStates[child] then
originalLightStates[child] = { Enabled = child.Enabled, Cover = child.Cover, Density = child.Density }
end
if child.Enabled then child.Enabled = false end
if child.Cover ~= 0 then child.Cover = 0 end
if child.Density ~= 0 then child.Density = 0 end
end
end
end
end)
pcall(function()
if lighting.GlobalShadows ~= false then lighting.GlobalShadows = false end
if lighting.FogEnd ~= 9e9 then lighting.FogEnd = 9e9 end
if lighting.Brightness ~= 1 then lighting.Brightness = 1 end
pcall(function() if lighting.EnvironmentDiffuseScale ~= 0 then lighting.EnvironmentDiffuseScale = 0 end end)
pcall(function() if lighting.EnvironmentSpecularScale ~= 0 then lighting.EnvironmentSpecularScale = 0 end end)
pcall(function() if lighting.ShadowSoftness ~= 0 then lighting.ShadowSoftness = 0 end end)
if forceStripParts == true and type(sethiddenproperty) == "function" then
local curTech = nil
pcall(function() curTech = lighting.Technology end)
if curTech ~= Enum.Technology.Compatibility then
pcall(sethiddenproperty, lighting, "Technology", Enum.Technology.Compatibility)
end
end
for _, fx in ipairs(lighting:GetChildren()) do
if fx:IsA("PostEffect") then
if not originalLightStates[fx] then
originalLightStates[fx] = { Enabled = fx.Enabled }
end
if fx.Enabled then fx.Enabled = false end
elseif fx:IsA("Atmosphere") then
if not originalLightStates[fx] then
originalLightStates[fx] = { Density = fx.Density, Haze = fx.Haze, Glare = fx.Glare }
end
if fx.Density ~= 0 then fx.Density = 0 end
if fx.Haze ~= 0 then fx.Haze = 0 end
if fx.Glare ~= 0 then fx.Glare = 0 end
elseif fx:IsA("Sky") then
pcall(function()
if fx.CelestialBodiesShown ~= false then fx.CelestialBodiesShown = false end
if fx.StarCount ~= 0 then fx.StarCount = 0 end
end)
end
end
end)
if not forceStripParts then
getgenv()._BoostFpsPartsStripped = false
return
end
getgenv()._BoostFpsPartsStripped = true
task.spawn(function()
local tGfxStart = os.clock()
local plrs = game:GetService("Players")
local charSet = {}
for _, p in ipairs(plrs:GetPlayers()) do
if p.Character then charSet[p.Character] = true end
end
local skipRootNames = {
SeaMonster = true,
GhostMonster = true,
Monster = true,
PlayerCharacters = true,
AllNPC = true,
NPC = true,
Effects = true,
Chests = true,
Drops = true,
Loot = true,
Rewards = true
}
local stack = workspace:GetChildren()
local sp = #stack
local processed = 0
local aborted = false
local sliceStart = os.clock()
while sp > 0 do
if Settings.fpsbut == false or gfxPassGen ~= myPass or getgenv()._TestHubBootGen ~= _myBootGen then
aborted = true
break
end
local v = stack[sp]
stack[sp] = nil
sp = sp - 1
if v and v.Parent and not charSet[v] and not skipRootNames[v.Name] then
local skipSubtree = false
if v:IsA("Model") then
local nm = v.Name
if nm:find("Chest", 1, true) or nm:find("chest", 1, true) then
skipSubtree = true
end
elseif v:IsA("ScreenGui") or v:IsA("SurfaceGui") or v:IsA("BillboardGui") then
skipSubtree = true
end
if not skipSubtree then
if v:IsA("BasePart") and not v:IsA("Terrain") then
if v.Material ~= Enum.Material.SmoothPlastic then
v.Material = Enum.Material.SmoothPlastic
end
if v.Reflectance ~= 0 then
v.Reflectance = 0
end
if v.CastShadow ~= false then
v.CastShadow = false
end
if v:IsA("MeshPart") then
pcall(clearMeshTexture, v)
end
elseif v:IsA("Decal") or v:IsA("Texture") then
if v.Name ~= "face" and v.Transparency ~= 1 then
v.Transparency = 1
end
elseif v:IsA("ParticleEmitter") then
if v.Enabled then v.Enabled = false end
pcall(zeroParticleRate, v)
elseif v:IsA("Trail") or v:IsA("Beam") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") or v:IsA("Highlight") then
if v.Enabled then v.Enabled = false end
elseif v:IsA("Explosion") then
if v.Visible then v.Visible = false end
end
local kids = v:GetChildren()
for i = 1, #kids do
sp = sp + 1
stack[sp] = kids[i]
end
processed = processed + 1
if processed % 64 == 0 and (os.clock() - sliceStart) >= 0.0025 then
task.wait()
sliceStart = os.clock()
end
end
end
end
if not aborted then
print(string.format("[TestHub] ⚡ [Giảm Đồ Họa Siêu Tốc] Xong %d object trong %.2fs (budget 2.5ms, giữ Character/Boss/Rương)", processed, os.clock() - tGfxStart))
end
end)
else
pcall(function()
for v, s in pairs(originalLightStates) do
if v and v.Parent then
if v:IsA("PostEffect") and s.Enabled ~= nil then
v.Enabled = s.Enabled
elseif v:IsA("Atmosphere") and s.Density ~= nil then
v.Density = s.Density
v.Haze = s.Haze or 0
v.Glare = s.Glare or 0
elseif v:IsA("Clouds") and s.Enabled ~= nil then
v.Enabled = s.Enabled
if s.Cover then v.Cover = s.Cover end
if s.Density then v.Density = s.Density end
end
end
end
originalLightStates = setmetatable({}, { __mode = "k" })
workspace.ClientAnimatorThrottling = Enum.ClientAnimatorThrottlingMode.Disabled
workspace.InterpolationThrottling = Enum.InterpolationThrottlingMode.Disabled
if renderSettings then
renderSettings.QualityLevel = Enum.QualityLevel.Automatic
pcall(function() renderSettings.MeshPartDetailLevel = Enum.MeshPartDetailLevel.DistanceBased end)
end
if terrain then
terrain.WaterWaveSize = 0.05
terrain.WaterWaveSpeed = 10
terrain.WaterReflectance = 0.3
terrain.WaterTransparency = 0.5
end
lighting.GlobalShadows = true
lighting.FogEnd = 100000
lighting.Brightness = 2
end)
print("[TestHub] 🔄 [Giảm Đồ Họa] Đã khôi phục đồ họa mặc định")
end
end
getgenv()._ApplyBoostFPS = applyBoostFPS
local fpsToggleBooting = true
Tab:AddToggle({
Name = "Giảm Đồ Họa Nhẹ (Zero-Stutter)",
Default = Settings.fpsbut,
Callback = function(value)
if fpsToggleBooting then return end
Settings.fpsbut = value
SaveSettings()
applyBoostFPS(value, value == true)
end
})
fpsToggleBooting = false
local function muteSoundInstance(inst)
if not inst then return end
if inst:IsA("Sound") then
pcall(function()
inst.Volume = 0
if inst.Looped then
inst:Stop()
end
end)
elseif inst:IsA("SoundGroup") then
pcall(function()
inst.Volume = 0
end)
end
end
local function applyAutoMuteAudio()
pcall(function()
UserSettings():GetService("UserGameSettings").MasterVolume = 0
end)
local soundSvc = game:GetService("SoundService")
local wsSvc = game:GetService("Workspace")
pcall(function()
local muteIdx = 0
for _, inst in ipairs(soundSvc:GetDescendants()) do
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if inst:IsA("Sound") or inst:IsA("SoundGroup") then
muteSoundInstance(inst)
end
muteIdx = muteIdx + 1
if muteIdx % 80 == 0 then task.wait() end
end
end)
pcall(function()
local sfxIs = wsSvc:FindFirstChild("sfx_is")
if sfxIs then
local sfxIdx = 0
for _, inst in ipairs(sfxIs:GetDescendants()) do
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if inst:IsA("Sound") or inst:IsA("SoundGroup") then
muteSoundInstance(inst)
end
sfxIdx = sfxIdx + 1
if sfxIdx % 80 == 0 then task.wait() end
end
end
end)
trackConnection("AutoMute_SoundService", soundSvc.DescendantAdded:Connect(function(inst)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if inst:IsA("Sound") or inst:IsA("SoundGroup") then
muteSoundInstance(inst)
end
end))
getgenv()._AutoMuteActive = true
end
task.spawn(applyAutoMuteAudio)
local function applyKingLegacyGameSettings()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local lp = game:GetService("Players").LocalPlayer
if not lp then return end
local gameEnvG = (type(getrenv) == "function") and select(2, pcall(function() return getrenv()._G end)) or nil
local t0 = tick()
local settingRemote = nil
local playerStats = nil
while getgenv()._TestHubBootGen == _myBootGen and (tick() - t0) < 15 do
playerStats = lp:FindFirstChild("PlayerStats")
local pg = lp:FindFirstChildOfClass("PlayerGui")
local mg = pg and pg:FindFirstChild("MainGui")
local sf = mg and mg:FindFirstChild("StarterFrame")
local stf = sf and sf:FindFirstChild("Setting_Frame")
local ls = stf and stf:FindFirstChild("LocalScript")
local rem = ls and ls:FindFirstChild("Remote")
if rem and rem:IsA("RemoteFunction") and playerStats and playerStats:FindFirstChild("Settings") then
settingRemote = rem
break
end
task.wait(0.35)
end
if not settingRemote then
getgenv()._KLSettingsApplied = false
return
end
local curMap = {}
pcall(function()
local raw = playerStats.Settings.Value
if type(raw) == "string" and raw ~= "" then
local dec = HttpService:JSONDecode(raw)
if type(dec) == "table" then
curMap = dec
end
end
end)
local function isSettingOn(key)
local okG, valG = pcall(function()
if type(gameEnvG) == "table" and type(gameEnvG.CheckSettingClient) == "function" then
return gameEnvG.CheckSettingClient(lp, key) == true
end
if type(_G.CheckSettingClient) == "function" then
return _G.CheckSettingClient(lp, key) == true
end
return nil
end)
if okG and type(valG) == "boolean" then
return valG
end
return curMap[key] == true
end
local desiredRules = {
{ key = "AutoPvpOff", want = true, forceWhenNil = true, onCmd = "AutoPvpOff_On", offCmd = "AutoPvpOff_Off" },
{ key = "DamageText", want = false, onCmd = "DamageTextOn", offCmd = "DamageTextOff" },
{ key = "Setting_ComboText", want = false, onCmd = "Setting_ComboText_On", offCmd = "Setting_ComboText_Off" },
{ key = "Setting_DodgeText", want = false, onCmd = "Setting_DodgeText_On", offCmd = "Setting_DodgeText_Off" },
{ key = "Setting_JumpText", want = false, onCmd = "Setting_JumpText_On", offCmd = "Setting_JumpText_Off" },
{ key = "Setting_AllyEffects", want = false, onCmd = "Setting_AllyEffects_On", offCmd = "Setting_AllyEffects_Off" },
{ key = "Setting_HideAllEffects", want = false, onCmd = "Setting_HideAllEffects_On", offCmd = "Setting_HideAllEffects_Off" },
{ key = "Setting_RetroUI", want = false, onCmd = "Setting_RetroUI_On", offCmd = "Setting_RetroUI_Off" },
{ key = "Setting_HideAcc", want = false, onCmd = "Setting_HideAcc_On", offCmd = "Setting_HideAcc_Off" },
{ key = "Setting_HideHair", want = false, onCmd = "Setting_HideHair_On", offCmd = "Setting_HideHair_Off" },
{ key = "Setting_HideRaceAppearance", want = false, onCmd = "Setting_HideRaceAppearance_On", offCmd = "Setting_HideRaceAppearance_Off" },
{ key = "Setting_HideAllyNotify", want = false, onCmd = "Setting_HideAllyNotify_On", offCmd = "Setting_HideAllyNotify_Off" },
{ key = "Setting_HideTradeNotify", want = false, onCmd = "Setting_HideTradeNotify_On", offCmd = "Setting_HideTradeNotify_Off" },
{ key = "Setting_CameraShake", want = false, onCmd = "Setting_CameraShake_On", offCmd = "Setting_CameraShake_Off" },
{ key = "Setting_AutoSetSpawn", want = false, onCmd = "Setting_AutoSetSpawn_On", offCmd = "Setting_AutoSetSpawn_Off" },
{ key = "Setting_SkillButtonStyle", want = false, onCmd = "Setting_SkillButtonStyle_On", offCmd = "Setting_SkillButtonStyle_Off" },
{ key = "Setting_SkillControl", want = false, onCmd = "Setting_SkillControl_On", offCmd = "Setting_SkillControl_Off" }
}
local appliedCount = 0
pcall(function()
local mv = playerStats:FindFirstChild("MusicVolume")
if mv and mv:IsA("ValueBase") and tonumber(mv.Value) ~= 0 then
settingRemote:InvokeServer("Music Volume", { Volume = 0 })
appliedCount = appliedCount + 1
task.wait(0.32)
end
end)
pcall(function()
if type(gameEnvG) == "table" then
gameEnvG.RenderDist1 = 750
end
pcall(function() game:GetService("Lighting").GlobalShadows = false end)
local sfxNow = workspace:FindFirstChild("sfx_is")
if sfxNow then
local ma = sfxNow:FindFirstChild("Music_Area")
if ma and ma:IsA("Sound") then ma.Volume = 0 end
local fm = sfxNow:FindFirstChild("FastMode")
if fm and fm:IsA("BoolValue") then fm.Value = true end
else
task.spawn(function()
pcall(function()
local sfx = workspace:WaitForChild("sfx_is", 5)
if sfx and getgenv()._TestHubBootGen == _myBootGen then
local ma = sfx:FindFirstChild("Music_Area")
if ma and ma:IsA("Sound") then ma.Volume = 0 end
local fm = sfx:FindFirstChild("FastMode")
if fm and fm:IsA("BoolValue") then fm.Value = true end
end
end)
end)
end
end)
for _, rule in ipairs(desiredRules) do
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local cur = isSettingOn(rule.key)
if cur ~= rule.want or (rule.forceWhenNil and curMap[rule.key] == nil) then
local cmd = rule.want and rule.onCmd or rule.offCmd
pcall(function()
settingRemote:InvokeServer(cmd)
end)
appliedCount = appliedCount + 1
task.wait(0.32)
end
end
getgenv()._KLSettingsApplied = true
getgenv()._KLSettingsAppliedCount = appliedCount
print(string.format("[TestHub] ⚙️ Đã đồng bộ King Legacy Settings (BẬT AutoPvpOff + FastMode, TẮT toàn bộ 16 mục khác | %d thay đổi)", appliedCount))
end
getgenv().ApplyKLSettings = applyKingLegacyGameSettings
task.spawn(applyKingLegacyGameSettings)
task.spawn(function()
pcall(function()
local rs = game:GetService("ReplicatedStorage")
local chestF = rs:FindFirstChild("Chest")
local guiF = chestF and chestF:FindFirstChild("Gui")
if guiF then
for _, tmplName in ipairs({ "NewDrop", "SwordDrop", "ItemDrop", "Beli", "Gem", "Candy", "Exp", "PassiveText" }) do
local tmpl = guiF:FindFirstChild(tmplName)
if tmpl and tmpl:IsA("GuiObject") then
tmpl.Visible = false
end
end
end
end)
task.spawn(function()
pcall(function()
local ef = workspace:FindFirstChild("Effects") or workspace:WaitForChild("Effects", 15)
if not ef or getgenv()._TestHubBootGen ~= _myBootGen then return end
for _, ch in ipairs(ef:GetChildren()) do
if ch:IsA("Sound") and ch.Name == "ItemDrop" then
ch.Volume = 0
pcall(function() ch:Stop() end)
end
end
trackConnection("SuppressItemDropSound", ef.ChildAdded:Connect(function(ch)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if ch and ch:IsA("Sound") and ch.Name == "ItemDrop" then
ch.Volume = 0
pcall(function() ch:Stop() end)
end
end))
end)
end)
local lp = game:GetService("Players").LocalPlayer
local pg = lp and lp:WaitForChild("PlayerGui", 15)
if not pg or getgenv()._TestHubBootGen ~= _myBootGen then return end
local strictItemNames = {
newdrop = true, sworddrop = true, itemdrop = true,
beli = true, gem = true, candy = true, exp = true,
passivetext = true, popuplabel = true
}
local function isItemPopupText(t)
return t:find("obtained", 1, true) ~= nil
or t:find("check your inventory", 1, true) ~= nil
or t:find("check your backpack", 1, true) ~= nil
or t:find("already own", 1, true) ~= nil
or t:find("fruit storage", 1, true) ~= nil
or t:find("earned", 1, true) ~= nil
or t:find("you got", 1, true) ~= nil
or t:find("most damage", 1, true) ~= nil
or t:find("fruit reward", 1, true) ~= nil
or t:find("max slot fruit", 1, true) ~= nil
or t:find("received", 1, true) ~= nil
or t:find("collected", 1, true) ~= nil
or t:find("unlocked", 1, true) ~= nil
or t:find("new title", 1, true) ~= nil
or t:find("material", 1, true) ~= nil
or t:find("collectible", 1, true) ~= nil
or t:find("accessory", 1, true) ~= nil
or t:find("pass exp", 1, true) ~= nil
or t:find("candy", 1, true) ~= nil
or t:find("beli", 1, true) ~= nil
or t:find("gem", 1, true) ~= nil
or t:find("stored", 1, true) ~= nil
or t:find("quest completed", 1, true) ~= nil
or t:find("bounty", 1, true) ~= nil
or t:find("ได้รับ", 1, true) ~= nil
end
local function isNonItemAllowlistedText(t)
if t:find("shutdown", 1, true) ~= nil then
return true
end
if isItemPopupText(t) then
return false
end
return t:find("sea king", 1, true) ~= nil
or t:find("hydra", 1, true) ~= nil
or t:find("ghost ship", 1, true) ~= nil
or t:find("dungeon", 1, true) ~= nil
or t:find("puzzle quest", 1, true) ~= nil
end
local function isStrictItemPopupName(obj)
if not (obj and obj:IsA("GuiObject")) then return false end
local n = (obj.Name or ""):lower()
return strictItemNames[n]
or n:find("drop", 1, true) ~= nil or n:find("item", 1, true) ~= nil
or n:find("reward", 1, true) ~= nil or n:find("loot", 1, true) ~= nil
or n:find("obtain", 1, true) ~= nil
end
local function shouldHidePopupChild(obj, cachedLabels)
if not (obj and obj:IsA("GuiObject")) then return false end
if isStrictItemPopupName(obj) then
return true
end
local hasShutdown = false
local matchedItem = false
local function inspectText(txt)
local t = (tostring(txt or "")):lower()
if t == "" then return end
if t:find("shutdown", 1, true) ~= nil then
hasShutdown = true
return
end
if isItemPopupText(t) then
matchedItem = true
end
end
if obj:IsA("TextLabel") or obj:IsA("TextButton") then
inspectText(obj.Text)
end
local labels = cachedLabels
if not labels then
labels = {}
for _, d in ipairs(obj:GetDescendants()) do
if d:IsA("TextLabel") or d:IsA("TextButton") then
labels[#labels + 1] = d
end
end
end
for i = 1, #labels do
local d = labels[i]
if d and d.Parent then
inspectText(d.Text)
if hasShutdown then return false end
end
end
if hasShutdown then return false end
if matchedItem then return true end
return false
end
local function hideIfItemPopup(child, cachedLabels)
pcall(function()
if child and child:IsA("GuiObject") and child.Visible and shouldHidePopupChild(child, cachedLabels) then
child.Visible = false
end
end)
end
local watchedChildren = setmetatable({}, { __mode = "k" })
local popupConnSeq = 0
local function trackPopupConn(connsList, conn)
if not conn then return nil end
popupConnSeq = popupConnSeq + 1
local k = "PopupChild_" .. tostring(popupConnSeq)
trackConnection(k, conn)
table.insert(connsList, { key = k, conn = conn })
return conn
end
local function cleanupPopupConns(connsList)
local reg = getgenv()._TestHubConnections
for i = 1, #connsList do
local item = connsList[i]
if item then
pcall(function() item.conn:Disconnect() end)
if type(reg) == "table" and item.key and reg[item.key] == item.conn then
reg[item.key] = nil
end
end
end
table.clear(connsList)
end
local function watchPopupChild(child)
if not (child and child:IsA("GuiObject")) then return end
local strictMatch = isStrictItemPopupName(child)
if strictMatch then
if child.Visible then
pcall(function() child.Visible = false end)
end
if watchedChildren[child] then return end
watchedChildren[child] = true
local conns = {}
local function cleanup()
cleanupPopupConns(conns)
end
pcall(function()
trackPopupConn(conns, child:GetPropertyChangedSignal("Visible"):Connect(function()
if getgenv()._TestHubBootGen ~= _myBootGen or not child.Parent then
cleanup()
return
end
if child.Visible then
pcall(function() child.Visible = false end)
end
end))
trackPopupConn(conns, child.AncestryChanged:Connect(function(_, parent)
if not parent or getgenv()._TestHubBootGen ~= _myBootGen then
cleanup()
end
end))
end)
return
end
local cachedLabels = {}
pcall(function()
for _, d in ipairs(child:GetDescendants()) do
if d:IsA("TextLabel") or d:IsA("TextButton") then
cachedLabels[#cachedLabels + 1] = d
end
end
end)
hideIfItemPopup(child, cachedLabels)
if watchedChildren[child] then return end
watchedChildren[child] = true
local conns = {}
local dirty = false
local function cleanup()
cleanupPopupConns(conns)
end
local function scheduleCheck()
if dirty then return end
dirty = true
task.defer(function()
dirty = false
if getgenv()._TestHubBootGen ~= _myBootGen or not child.Parent then
cleanup()
return
end
hideIfItemPopup(child, cachedLabels)
end)
end
pcall(function()
trackPopupConn(conns, child:GetPropertyChangedSignal("Visible"):Connect(scheduleCheck))
if child:IsA("TextLabel") or child:IsA("TextButton") then
trackPopupConn(conns, child:GetPropertyChangedSignal("Text"):Connect(scheduleCheck))
end
for i = 1, #cachedLabels do
trackPopupConn(conns, cachedLabels[i]:GetPropertyChangedSignal("Text"):Connect(scheduleCheck))
end
trackPopupConn(conns, child.DescendantAdded:Connect(function(desc)
if getgenv()._TestHubBootGen ~= _myBootGen or not child.Parent then
cleanup()
return
end
if desc and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
cachedLabels[#cachedLabels + 1] = desc
pcall(function()
trackPopupConn(conns, desc:GetPropertyChangedSignal("Text"):Connect(scheduleCheck))
end)
scheduleCheck()
end
end))
trackPopupConn(conns, child.AncestryChanged:Connect(function(_, parent)
if not parent or getgenv()._TestHubBootGen ~= _myBootGen then
cleanup()
end
end))
end)
scheduleCheck()
end
local function bindPopupContainer(container, connKey)
if not container or getgenv()._TestHubBootGen ~= _myBootGen then return end
for _, ch in ipairs(container:GetChildren()) do
watchPopupChild(ch)
end
trackConnection(connKey, container.ChildAdded:Connect(function(ch)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
watchPopupChild(ch)
end))
end
local function bindPopupGui(popupGui)
if not popupGui or getgenv()._TestHubBootGen ~= _myBootGen then return end
local frame = popupGui:FindFirstChild("Frame")
if frame then bindPopupContainer(frame, "SuppressNativeItemPopups_Frame") end
local bin = popupGui:FindFirstChild("Bin")
if bin then bindPopupContainer(bin, "SuppressNativeItemPopups_Bin") end
trackConnection("SuppressNativeItemPopups_GuiChild", popupGui.ChildAdded:Connect(function(ch)
if getgenv()._TestHubBootGen ~= _myBootGen or not ch then return end
if ch.Name == "Frame" then
bindPopupContainer(ch, "SuppressNativeItemPopups_Frame")
elseif ch.Name == "Bin" then
bindPopupContainer(ch, "SuppressNativeItemPopups_Bin")
end
end))
end
local existingPopup = pg:FindFirstChild("Popup")
if existingPopup then
bindPopupGui(existingPopup)
end
trackConnection("SuppressNativeItemPopupsRoot", pg.ChildAdded:Connect(function(ch)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if ch and ch.Name == "Popup" then
task.spawn(bindPopupGui, ch)
end
end))
end)
do
local function destroyOldWhiteScreenGuis()
local containers = {}
pcall(function()
local p = (type(getSafeHUI) == "function" and getSafeHUI()) or (type(gethui) == "function" and gethui())
if p then table.insert(containers, p) end
end)
pcall(function()
local cg = game:GetService("CoreGui")
if cg then table.insert(containers, cg) end
end)
pcall(function()
local lp = game:GetService("Players").LocalPlayer
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
if pg then table.insert(containers, pg) end
end)
for _, cont in ipairs(containers) do
for _, child in ipairs(cont:GetChildren()) do
if child.Name == "TestHubWhiteScreen" and child:IsA("ScreenGui") then
pcall(function() child:Destroy() end)
end
end
end
end
getgenv().SetWhiteScreen = function()
Settings.whiteScreen = false
Settings.disable3DRender = false
getgenv()._WhiteScreenEnabled = false
destroyOldWhiteScreenGuis()
pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(true) end)
end
getgenv()._DestroyOldWhiteScreenGuis = destroyOldWhiteScreenGuis
getgenv()._GameFullyLoadedForRender = true
Settings.whiteScreen = false
Settings.disable3DRender = false
getgenv()._WhiteScreenEnabled = false
destroyOldWhiteScreenGuis()
pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(true) end)
getgenv()._OptimizeSkillEffects = function()
if getgenv()._SkillVfxStrippedGen == _myBootGen then return end
getgenv()._SkillVfxStrippedGen = _myBootGen
pcall(function()
local lighting = game:GetService("Lighting")
lighting.GlobalShadows = false
for _, fx in ipairs(lighting:GetChildren()) do
if fx:IsA("BloomEffect") or fx:IsA("BlurEffect") or fx:IsA("ColorCorrectionEffect")
or fx:IsA("DepthOfFieldEffect") or fx:IsA("SunRaysEffect") then
fx.Enabled = false
end
end
end)
local function isProtectedBossOrChest(obj)
local sm = workspace:FindFirstChild("SeaMonster")
if sm and (obj == sm or obj:IsDescendantOf(sm)) then return true end
local isl = workspace:FindFirstChild("Island")
if isl and (obj == isl or obj:IsDescendantOf(isl)) then return true end
local cur = obj
for _ = 1, 5 do
if not cur or cur == workspace then break end
local nLow = string.lower(cur.Name or "")
if nLow:find("chest", 1, true) ~= nil or nLow:find("hydra", 1, true) ~= nil or nLow:find("seaking", 1, true) ~= nil then
return true
end
cur = cur.Parent
end
return false
end
local function stripVfxObj(obj)
if not (obj and obj.Parent) then return end
if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
if isProtectedBossOrChest(obj) then return end
if obj.Enabled then obj.Enabled = false end
if obj:IsA("ParticleEmitter") then
pcall(function() obj.Rate = 0 end)
end
elseif obj:IsA("Explosion") then
pcall(function() obj.Visible = false end)
elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
if isProtectedBossOrChest(obj) then return end
if obj.Enabled then obj.Enabled = false end
end
end
task.spawn(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local descs = workspace:GetDescendants()
for i = 1, #descs do
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(stripVfxObj, descs[i])
if i % 400 == 0 then
task.wait()
end
end
end)
trackConnection("SkillVfxStrip", workspace.DescendantAdded:Connect(function(desc)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(stripVfxObj, desc)
end))
end
task.delay(0.35, function()
if getgenv()._TestHubBootGen == _myBootGen and Settings.fpsbut ~= false then
applyBoostFPS(true, false)
end
if getgenv()._TestHubBootGen == _myBootGen and type(getgenv()._OptimizeSkillEffects) == "function" then
getgenv()._OptimizeSkillEffects()
end
end)
end
local deleteEffectConnection = nil
local effectCleanupGen = 0
local RED_COLOR = Color3.fromRGB(255, 0, 0)
local function stripEffectObject(desc)
if not (desc and desc.Parent) then return end
if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or desc:IsA("Smoke") or desc:IsA("Fire") or desc:IsA("Sparkles") or desc:IsA("Light") then
if desc.Enabled then desc.Enabled = false end
elseif desc:IsA("Sound") and desc.Name == "ItemDrop" then
if desc.Volume ~= 0 then desc.Volume = 0 end
pcall(function() desc:Stop() end)
elseif getgenv()._WhiteScreenEnabled ~= true and desc:IsA("BasePart") and desc.Transparency < 1 and desc.Color ~= RED_COLOR then
desc.Transparency = 1
end
end
local function bindEventDrivenEffectsCleanup(enabled)
effectCleanupGen = effectCleanupGen + 1
local myGen = effectCleanupGen
if deleteEffectConnection then
pcall(function() deleteEffectConnection:Disconnect() end)
deleteEffectConnection = nil
end
if not enabled then return end
task.spawn(function()
pcall(function()
local ef = game.Workspace:FindFirstChild("Effects") or game.Workspace:WaitForChild("Effects", 15)
if not ef or effectCleanupGen ~= myGen or getgenv()._TestHubBootGen ~= _myBootGen or not getgenv().autoDeleteEffects then
return
end
if Settings.whiteScreen ~= true then
local initSlice = os.clock()
local initCount = 0
for _, desc in ipairs(ef:GetDescendants()) do
if effectCleanupGen ~= myGen or getgenv()._TestHubBootGen ~= _myBootGen or not getgenv().autoDeleteEffects then
return
end
stripEffectObject(desc)
initCount = initCount + 1
if initCount % 32 == 0 and (os.clock() - initSlice) >= 0.002 then
task.wait()
initSlice = os.clock()
end
end
end
if effectCleanupGen ~= myGen or getgenv()._TestHubBootGen ~= _myBootGen or not getgenv().autoDeleteEffects then
return
end
local fxQueue = {}
local fxDrainRunning = false
local function drainFxQueue()
if fxDrainRunning then return end
fxDrainRunning = true
task.spawn(function()
pcall(function()
local slice = os.clock()
while #fxQueue > 0 do
if effectCleanupGen ~= myGen or getgenv()._TestHubBootGen ~= _myBootGen or not getgenv().autoDeleteEffects then
break
end
local item = table.remove(fxQueue)
if item and item.Parent then
if getgenv()._WhiteScreenEnabled == true then
if item:IsA("Sound") and item.Name == "ItemDrop" then
stripEffectObject(item)
end
else
stripEffectObject(item)
local kids = item:GetChildren()
if #kids > 0 then
local descs = item:GetDescendants()
for i = 1, #descs do
stripEffectObject(descs[i])
if i % 32 == 0 and (os.clock() - slice) >= 0.002 then
task.wait()
slice = os.clock()
end
end
end
end
end
if (os.clock() - slice) >= 0.002 then
task.wait()
slice = os.clock()
end
end
end)
fxDrainRunning = false
end)
end
deleteEffectConnection = trackConnection("EffectsChildCleanup", ef.ChildAdded:Connect(function(child)
if getgenv()._TestHubBootGen ~= _myBootGen or not getgenv().autoDeleteEffects or effectCleanupGen ~= myGen then return end
if not child then return end
if getgenv()._WhiteScreenEnabled == true then
if child:IsA("Sound") and child.Name == "ItemDrop" then
stripEffectObject(child)
end
return
end
if #fxQueue < 128 then
fxQueue[#fxQueue + 1] = child
drainFxQueue()
end
end))
end)
end)
end
if Settings.autoDeleteEffects == nil then
Settings.autoDeleteEffects = true
end
getgenv().autoDeleteEffects = (Settings.autoDeleteEffects ~= false)
if getgenv().autoDeleteEffects then
bindEventDrivenEffectsCleanup(true)
end
local effToggleBooting = true
Tab:AddToggle({
Name = "Auto Giảm Effect",
Default = (Settings.autoDeleteEffects ~= false),
Callback = function(value)
if effToggleBooting then return end
Settings.autoDeleteEffects = value
SaveSettings()
getgenv().autoDeleteEffects = value
bindEventDrivenEffectsCleanup(value == true)
end
})
effToggleBooting = false
end
do
local effDelBooting = true
Tab:AddToggle({
Name = "Xóa Effect",
Default = Settings.eff,
Callback = function(state)
if effDelBooting then return end
Settings.eff = state
SaveSettings()
if state then
task.spawn(function()
pcall(function()
local ef = game.Workspace:FindFirstChild("Effects")
if ef then
local slice = os.clock()
local n = 0
for _, desc in ipairs(ef:GetDescendants()) do
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or desc:IsA("Smoke") or desc:IsA("Fire") or desc:IsA("Sparkles") then
if desc.Enabled then desc.Enabled = false end
end
n = n + 1
if n % 32 == 0 and (os.clock() - slice) >= 0.002 then
task.wait()
slice = os.clock()
end
end
end
end)
end)
end
end
})
effDelBooting = false
end
do
local startToggleBooting = true
Tab:AddToggle({
Name = "Auto Start, Skip, Haki",
Default = (Settings.start ~= false),
Callback = function(value)
if startToggleBooting then
value = (Settings.start ~= false)
else
Settings.start = value
SaveSettings()
end
getgenv().start = value
getgenv()._AutoHakiActive = value
if value then
pcall(ensureHakiState)
end
getgenv()._AutoStartLoopGen = (getgenv()._AutoStartLoopGen or 0) + 1
local myStartGen = getgenv()._AutoStartLoopGen
if not value or not sea(4) then return end
task.spawn(function()
while getgenv().start and getgenv()._AutoStartLoopGen == myStartGen and getgenv()._TestHubBootGen == _myBootGen do
pcall(function()
task.wait(1.5)
pcall(ensureHakiState)
if sea(4) then
pcall(function()
local gGui = game.Players.LocalPlayer.PlayerGui:FindFirstChild("GoldenArena GUI")
local gEvents = game:GetService("ReplicatedStorage"):FindFirstChild("GoldenArenaEvents")
if gGui and gGui:FindFirstChild("StartButton") and gEvents and gEvents:FindFirstChild("StartEvent") then
gEvents.StartEvent:FireServer()
end
local skipBusy = getgenv()._Sea4SkipInFlight and ((tick() - (getgenv()._Sea4SkipInFlightTick or 0)) < 15.0)
if gEvents and gEvents:FindFirstChild("SkipFunc") and not skipBusy then
getgenv()._Sea4SkipInFlight = true
getgenv()._Sea4SkipInFlightTick = tick()
local skipRf = gEvents.SkipFunc
task.spawn(function()
pcall(function() skipRf:InvokeServer() end)
getgenv()._Sea4SkipInFlight = false
getgenv()._Sea4SkipInFlightTick = 0
end)
end
end)
end
end)
end
end)
end
})
startToggleBooting = false
end
local MiscTab = Window:MakeTab({
Name = "❕Misc",
Icon = "rbxassetid://4483345998",
PremiumOnly = false
})
MiscTab:AddButton({
Name = "Fast Mode",
Callback = function()
Settings.fpsbut = true
if type(getgenv()._ApplyBoostFPS) == "function" then
getgenv()._ApplyBoostFPS(true)
end
end
})
local var17 = nil
task.spawn(function()
local startWait = tick()
while tick() - startWait < 5 and getgenv()._TestHubBootGen == _myBootGen do
local chest = game:GetService("ReplicatedStorage"):FindFirstChild("Chest")
if chest and chest:FindFirstChild("Remotes") and chest.Remotes:FindFirstChild("Bindables") and chest.Remotes.Bindables:FindFirstChild("ClientBeckUI") then
var17 = chest.Remotes.Bindables.ClientBeckUI
break
end
task.wait(0.2)
end
end)
getgenv().AutoUpdateUI = true
local function getSeaPose()
if sea(2) then
return "SecondSea"
elseif sea(3) then
return "ThirdSea"
end
return ""
end
local function AutoUpdate()
getgenv()._AutoUpdateLoopGen = (getgenv()._AutoUpdateLoopGen or 0) + 1
getgenv()._AutoUpdateLoopBootGen = _myBootGen
local myAutoGen = getgenv()._AutoUpdateLoopGen
task.spawn(function()
local firedPoseForSea = nil
while getgenv().AutoUpdateUI and getgenv()._AutoUpdateLoopGen == myAutoGen and getgenv()._TestHubBootGen == _myBootGen do
if not var17 then
local chest = game:GetService("ReplicatedStorage"):FindFirstChild("Chest")
if chest and chest:FindFirstChild("Remotes") and chest.Remotes:FindFirstChild("Bindables") and chest.Remotes.Bindables:FindFirstChild("ClientBeckUI") then
var17 = chest.Remotes.Bindables.ClientBeckUI
end
end
local seaName = getSeaPose()
local pg = player and player:FindFirstChild("PlayerGui")
local starter = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("StarterFrame")
local pose = starter and starter:FindFirstChild("LegacyPoseFrame")
if var17 and (firedPoseForSea ~= seaName or pose == nil) then
firedPoseForSea = seaName
pcall(function()
var17:Fire("LegacyPoseFrame", {
Sea = seaName,
VisibleType = true
})
end)
end
pcall(function()
if pose then
if pose.Visible then pose.Visible = false end
local seaFrame = pose:FindFirstChild(seaName)
if seaFrame then
if not seaFrame.Visible then seaFrame.Visible = true end
if seaName == "ThirdSea" then
local tsm = ReplicatedStorage:GetAttribute("ThirdSeaMonsterSpawnText")
local tLabel = seaFrame:FindFirstChild("TextLabel")
if tLabel and type(tsm) == "string" and tsm ~= "" and not (type(isUnleashedTimerText) == "function" and isUnleashedTimerText(tsm)) and tLabel.Text ~= tsm then
tLabel.Text = tsm
end
end
end
end
end)
task.wait(2.0)
end
end)
end
task.spawn(function()
task.wait(1)
if getgenv()._TestHubBootGen == _myBootGen and getgenv().AutoUpdateUI ~= false and getgenv()._AutoUpdateLoopBootGen ~= _myBootGen then
AutoUpdate()
end
end)
getgenv()._SetJoinStatusPill = function(msg)
local s = (type(msg) == "string") and msg or ""
getgenv()._JoinStatusPillText = s
getgenv()._JoinStatusPillTick = (s ~= "") and tick() or 0
getgenv()._JoinStatusPillJobId = (s ~= "") and tostring(game.JobId or "") or ""
if s == "" then
getgenv()._ActiveHopTargetLabel = nil
getgenv()._ActiveHopStateLabel = nil
end
if type(getgenv()._UpdateUnifiedStatusLine) == "function" then
pcall(getgenv()._UpdateUnifiedStatusLine)
end
end
MiscTab:AddToggle({
Name = "Free Pose",
Default = true,
Callback = function(Value)
getgenv().AutoUpdateUI = Value
if Value then
AutoUpdate()
else
pcall(function()
local pg = player:FindFirstChild("PlayerGui")
local starter = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("StarterFrame")
local pose = starter and starter:FindFirstChild("LegacyPoseFrame")
if pose then
pose.Visible = false
local seaName = getSeaPose()
local seaFrame = pose:FindFirstChild(seaName)
if seaFrame then seaFrame.Visible = false end
end
end)
if var17 then
pcall(function() var17:Fire("LegacyPoseFrame", { Sea = getSeaPose(), VisibleType = false }) end)
end
end
end
})
MiscTab:AddButton({
Name = "Infinite Yield",
Callback = function()
pcall(function()
local fn = loadstring(game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source'))
if type(fn) == "function" then fn() end
end)
end
})
MiscTab:AddButton({
Name = "Anti AFK",
Callback = function()
pcall(function()
local fn = loadstring(game:HttpGet("https://raw.githubusercontent.com/ginchao/Anti-AFK/main/NO%20KICK", true))
if type(fn) == "function" then fn() end
end)
end
})
MiscTab:AddButton({
Name = "Keyboard",
Callback = function()
pcall(function()
local fn = loadstring(game:HttpGet("https://raw.githubusercontent.com/advxzivhsjjdhxhsidifvsh/mobkeyboard/main/main.txt", true))
if type(fn) == "function" then fn() end
end)
end
})
MiscTab:AddButton({
Name = "FlyV3",
Callback = function()
pcall(function()
local fn = loadstring(game:HttpGet("https://raw.githubusercontent.com/XNEOFF/FlyGuiV3/main/FlyGuiV3.txt"))
if type(fn) == "function" then fn() end
end)
end
})
MiscTab:AddButton({
Name = "Shift Lock",
Callback = function()
pcall(function()
local fn = loadstring(game:HttpGet("https://raw.githubusercontent.com/MiniNoobie/ShiftLockx/main/Shiftlock-MiniNoobie", true))
if type(fn) == "function" then fn() end
end)
end
})
task.spawn(function()
local stampedEntryJob = ""
local lastLiveStateTag = ""
local lastAnchoredSpawnJob, lastAnchoredSpawnMs = "", 0
local inFlight2s = false
local inFlight2sTick = 0
local pendingEntryResolvedForce = false
local entryStampTick = 0
local phantomPurgedCount = 0
local lastLiveSec = 9999
local lastCapJob, lastCapP, lastCapTick = "", -1, 0
local lastSlotBoundaryTick = 0
local function stampSyncStatsOk(jobIdSt, stateSt, codeSt)
local st5 = getgenv()._Boss5sSyncStats
if type(st5) ~= "table" then
st5 = { count = 0, okCount = 0, failCount = 0, lastTick = 0, prevOkTick = 0, lastIntervalMs = 0, avgIntervalMs = 0, lastCode = 0, lastBoss = "", lastSec = -1, lastState = "", lastJob = "" }
getgenv()._Boss5sSyncStats = st5
end
local nowSt = tick()
st5.count = (tonumber(st5.count) or 0) + 1
st5.okCount = (tonumber(st5.okCount) or 0) + 1
st5.lastTick = nowSt
st5.lastCode = tonumber(codeSt) or 200
st5.lastState = tostring(stateSt or st5.lastState or "online")
st5.lastJob = tostring(jobIdSt or ""):sub(1, 8)
end
local function pushCapacityUpdateAsync(curJobCap, pCntCap, reasonCap, forceCap)
local nowCapT = tick()
if (not forceCap) and ApiClient:_IsRateLimitedForHeartbeat() then
return
end
if (not forceCap) and lastCapJob == curJobCap and lastCapP == pCntCap and (nowCapT - lastCapTick) < 10.0 then
return
end
lastCapJob = curJobCap
lastCapP = pCntCap
lastCapTick = nowCapT
local myCapGen = _myBootGen
local lpCap = game.Players.LocalPlayer
local lpNameCap = (lpCap and lpCap.Name) or "Unknown"
local seaCap = sea(2) and 2 or (sea(3) and 3 or (sea(1) and 1 or 4))
local srvCodeCap = ApiClient:NormalizeJobId(curJobCap):gsub("%-", ""):sub(1, 6)
local liveStatusCap = (reasonCap == "cleared_refresh" and "cleared")
or (reasonCap == "hydra_floating_refresh" and "chest_available")
or "online"
local capPayload = {
action = "capacity_update",
jobId = curJobCap,
placeId = game.PlaceId,
sea = seaCap,
serverCode = srvCodeCap,
liveStatus = liveStatusCap,
playerCount = pCntCap,
maxPlayers = 12,
reason = reasonCap or "on_entry_refresh",
user = lpNameCap,
account = lpNameCap,
build = TESTHUB_BUILD_VERSION
}
task.spawn(function()
if getgenv()._TestHubBootGen ~= myCapGen then return end
local okCapP, _, codeCapP = ApiClient:Post("/api/boss/report", capPayload, 3.0)
local cCapNum = tonumber(codeCapP) or 0
if okCapP then
stampSyncStatsOk(curJobCap, liveStatusCap, cCapNum)
elseif cCapNum == 429 then
ApiClient:_NoteRateLimit429(6.0)
elseif cCapNum == 0 or cCapNum >= 500 then
task.wait(0.4)
if getgenv()._TestHubBootGen == myCapGen then
local okRetryC, _, codeRetryC = ApiClient:Post("/api/boss/report", capPayload, 3.0)
if okRetryC then
stampSyncStatsOk(curJobCap, liveStatusCap, tonumber(codeRetryC) or 200)
elseif tonumber(codeRetryC) == 429 then
ApiClient:_NoteRateLimit429(6.0)
end
end
end
end)
end
local function handleSlotBoundaryChange(deltaOffset)
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if game.PlaceId ~= 6381829480 then return end
if not (ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "") then return end
local curJobE = tostring(game.JobId or "")
if #curJobE < 32 then return end
local nowB = tick()
if (nowB - lastSlotBoundaryTick) < 1.5 then return end
local newP = math.max(0, #game:GetService("Players"):GetPlayers() + (tonumber(deltaOffset) or 0))
if lastCapJob ~= curJobE or lastCapP < 0 then return end
local crossedFull = (lastCapP >= 12 and newP <= 11) or (lastCapP <= 11 and newP >= 12)
local crossedEarly = (lastCapP <= 8 and newP >= 9) or (lastCapP >= 9 and newP <= 8)
local largeShift = (math.abs(newP - lastCapP) >= 2)
if crossedFull or crossedEarly or largeShift then
lastSlotBoundaryTick = nowB
pushCapacityUpdateAsync(curJobE, newP, "slot_boundary", false)
end
end
pcall(function()
local plSvcLP = game:GetService("Players")
trackConnection("LivePushCapAdd", plSvcLP.PlayerAdded:Connect(function()
handleSlotBoundaryChange(0)
end))
trackConnection("LivePushCapRem", plSvcLP.PlayerRemoving:Connect(function()
handleSlotBoundaryChange(-1)
end))
end)
local function purgeStaleFloatingHydraInCache(curJobP, normJobP, pCntP, reasonTag, requireExpiredSink)
if type(ApiClient._HydraFloatingChestsCache) ~= "table" or type(ApiClient._HydraFloatingChestsCache.floating) ~= "table" then
return false
end
local nowMsP = requireExpiredSink and ApiClient:GetNowEpochMs() or 0
for _, fItem in ipairs(ApiClient._HydraFloatingChestsCache.floating) do
if type(fItem) == "table" and tostring(fItem.status or "floating"):lower() ~= "sunk" and ApiClient:NormalizeJobId(fItem.jobId) == normJobP then
if requireExpiredSink then
local sRawP = tonumber(fItem.sinkAt) or 0
local sMsP = (sRawP > 0 and sRawP < 1e11) and (sRawP * 1000) or sRawP
if not (sMsP > 0 and nowMsP >= (sMsP - 15000)) then
return false
end
end
fItem.status = "sunk"
phantomPurgedCount = phantomPurgedCount + 1
ApiClient:ReportHydraChestSink(curJobP, 0, "00:00", 0, "sunk", pCntP, true, "Hydra")
return true
end
end
return false
end
local function pushLiveBossOnce(curJob5, isForceEntry)
local pCnt5 = #game:GetService("Players"):GetPlayers()
local smTxt5 = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or tostring(game:GetService("ReplicatedStorage"):GetAttribute("SeaMonsterSpawnText") or "")
local smCleared5 = (type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer()) or false
local smP5 = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(false, true)) or nil
local normJob5 = ApiClient:NormalizeJobId(curJob5)
local curIsl5, curIslType5 = nil, nil
if type(getCurrentIsland) == "function" then
curIsl5, curIslType5 = getCurrentIsland()
end
local hdTr5 = (type(getgenv()._HydraSinkTrackByJob) == "table") and getgenv()._HydraSinkTrackByJob[normJob5] or nil
local isTrackedFloating5 = (type(hdTr5) == "table" and hdTr5.lastStatus == "floating")
if curIsl5 ~= nil and curIslType5 == "Hydra" then
if isTrackedFloating5 then hdTr5.seenHydraIsland = true end
local safePostKillIsl5 = isTrackedFloating5 or (type(smP5) ~= "table" or (smP5.hasAlive ~= true and smP5.unstreamedPos == nil))
if safePostKillIsl5 and type(getIslandInfo) == "function" then
local okUp5, upType5, _, upSinkTxt5 = pcall(getIslandInfo)
if okUp5 and upType5 == "Hydra" and type(upSinkTxt5) == "string" and upSinkTxt5 ~= "Không xác định" then
local upSec5 = (type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(upSinkTxt5) or nil
if upSec5 and upSec5 > 0 and upSec5 <= 360 then
local nowMsIsl = ApiClient:GetNowEpochMs()
local readAgeIsl = 0
local edgeIsl = getgenv()._IslandSinkTickEdge
if type(edgeIsl) == "table" and edgeIsl.jobId == normJob5 and edgeIsl.sec == math.floor(upSec5) and tonumber(edgeIsl.edgeClockMs) ~= nil then
readAgeIsl = math.clamp((os.clock() * 1000) - tonumber(edgeIsl.edgeClockMs), 0, 950)
end
local localSinkAtMs = nowMsIsl + math.floor(upSec5) * 1000 - readAgeIsl
local webEntryMatch = nil
local webNeedsCal = false
if type(ApiClient._HydraFloatingChestsCache) == "table" and type(ApiClient._HydraFloatingChestsCache.floating) == "table" then
for _, wIsl in ipairs(ApiClient._HydraFloatingChestsCache.floating) do
if type(wIsl) == "table" and tostring(wIsl.status or "floating"):lower() ~= "sunk" and ApiClient:NormalizeJobId(wIsl.jobId) == normJob5 then
webEntryMatch = wIsl
local wSinkRaw = tonumber(wIsl.sinkAt) or 0
local wSinkMs = (wSinkRaw > 0 and wSinkRaw < 1e11) and (wSinkRaw * 1000) or wSinkRaw
if wIsl.hasExactSinkClock ~= true or (wSinkMs > 0 and math.abs(wSinkMs - localSinkAtMs) >= 1000) then
webNeedsCal = true
end
break
end
end
end
local localNeedsUpgrade = isTrackedFloating5 and (hdTr5.hasExact ~= true)
local localDrifted = isTrackedFloating5 and (type(hdTr5.sinkAtMs) == "number" and math.abs(localSinkAtMs - hdTr5.sinkAtMs) >= 800)
local flHbLiveSec = (upSec5 <= 60) and 2.0 or 4.0
local pCntChangedIsl = isTrackedFloating5 and (hdTr5.lastPCount ~= nil and hdTr5.lastPCount ~= pCnt5)
local needsAdaptiveHydraSync = isTrackedFloating5 and (((tick() - (tonumber(hdTr5.lastSentTick) or 0)) >= flHbLiveSec) or pCntChangedIsl)
if localNeedsUpgrade or localDrifted or webNeedsCal or needsAdaptiveHydraSync then
if webNeedsCal and type(webEntryMatch) == "table" then
webEntryMatch.hasExactSinkClock = true
webEntryMatch.sinkAt = localSinkAtMs
end
if localDrifted or webNeedsCal then
getgenv()._AutoTimeFixCount = (tonumber(getgenv()._AutoTimeFixCount) or 0) + 1
end
local remCh5 = (type(smP5) == "table" and tonumber(smP5.hdUnopened)) or (isTrackedFloating5 and tonumber(hdTr5.lastChests) or 0)
ApiClient:ReportHydraChestSink(curJob5, remCh5, upSinkTxt5, upSec5, "floating", pCnt5, true, "Hydra")
end
end
end
end
elseif isTrackedFloating5 then
local nowEp5 = ApiClient:GetNowEpoch()
local expired5 = (tonumber(hdTr5.sinkAt) ~= nil) and (nowEp5 >= tonumber(hdTr5.sinkAt) - 10)
local noSmChests5 = (type(smP5) ~= "table" or (smP5.smUnopenedChests or 0) == 0)
local nearLastSm5 = false
pcall(function()
local lp5 = game.Players.LocalPlayer
local hrp5 = lp5 and lp5.Character and lp5.Character:FindFirstChild("HumanoidRootPart")
local lastPos5 = getgenv()._LastSmBossPos or getgenv()._LastSeaBossPos
if hrp5 and lastPos5 then
nearLastSm5 = ((hrp5.Position - lastPos5).Magnitude <= 600)
end
end)
if expired5 or (hdTr5.seenHydraIsland == true and noSmChests5 and ((not workspace.StreamingEnabled) or nearLastSm5)) then
ApiClient:ReportHydraChestSink(curJob5, 0, "00:00", 0, "sunk", pCnt5, true, "Hydra")
end
end
if type(smP5) == "table" and smP5.hasAlive == true then
local btLive5 = (smP5.aliveType == "Hydra" or smP5.aliveType == "Sea King") and smP5.aliveType or ((type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smTxt5)) and "Hydra" or "Sea King")
local stateTag = "spawned|" .. btLive5
local flipped = (lastLiveStateTag ~= "" and lastLiveStateTag ~= stateTag)
lastLiveStateTag = stateTag
lastLiveSec = 0
getgenv()._HasReportedCurrentServer = true
if curIslType5 ~= "Hydra" then
purgeStaleFloatingHydraInCache(curJob5, normJob5, pCnt5, "state1_alive", false)
end
if type(ApiClient.EvaluateJoinTimingOnLand) == "function" then
pcall(ApiClient.EvaluateJoinTimingOnLand, ApiClient, curJob5, 0, "alive")
end
ApiClient:ReportBossSpawn(curJob5, btLive5, 0, "N/A", 2, btLive5 == "Hydra", pCnt5, isForceEntry or flipped)
return "alive"
end
if type(smP5) == "table" and (smP5.smUnopenedChests or 0) > 0 then
local btCh5 = ((smP5.hdUnopened or 0) > 0 and "Hydra") or ((smP5.skUnopened or 0) > 0 and "Sea King") or smP5.bossType or "Sea King"
lastLiveStateTag = "chest|" .. btCh5
lastLiveSec = 0
getgenv()._HasReportedCurrentServer = true
if type(ApiClient.EvaluateJoinTimingOnLand) == "function" then
pcall(ApiClient.EvaluateJoinTimingOnLand, ApiClient, curJob5, 0, "chest_available")
end
ApiClient:ReportBossDefeated(curJob5, btCh5, smP5.smUnopenedChests, 2, isForceEntry)
return "chest_available"
end
local function tryPushFloatingHydra(isCountdownRollover)
if not (curIsl5 ~= nil and curIslType5 == "Hydra") then return false end
if type(smP5) == "table" and (smP5.hasAlive == true or smP5.unstreamedPos ~= nil) then
return false
end
local flBossType5 = "Hydra"
local flSinkTxt5, flSinkSec5 = nil, nil
if type(getIslandInfo) == "function" then
local okFl5, flType5, _, sTxtFl5 = pcall(getIslandInfo)
if okFl5 and flType5 == "Hydra" and type(sTxtFl5) == "string" and sTxtFl5 ~= "Không xác định" then
flSinkTxt5 = sTxtFl5
if type(parseValidCountdownSeconds) == "function" then
flSinkSec5 = parseValidCountdownSeconds(sTxtFl5)
end
end
end
local isDeadSm5 = (type(smP5) == "table" and smP5.deadType == "Hydra")
local hasAnySmChest5 = (type(smP5) == "table" and ((tonumber(smP5.hdTotal) or 0) > 0 or (tonumber(smP5.hdUnopened) or 0) > 0))
local trackedFloating5 = (type(getgenv()._HydraSinkTrackByJob) == "table" and type(getgenv()._HydraSinkTrackByJob[normJob5]) == "table" and getgenv()._HydraSinkTrackByJob[normJob5].lastStatus == "floating")
local cachedFloating5 = false
if type(ApiClient._HydraFloatingChestsCache) == "table" and type(ApiClient._HydraFloatingChestsCache.floating) == "table" then
for _, fChk5 in ipairs(ApiClient._HydraFloatingChestsCache.floating) do
if type(fChk5) == "table" and tostring(fChk5.status or "floating"):lower() ~= "sunk" and ApiClient:NormalizeJobId(fChk5.jobId) == normJob5 then
cachedFloating5 = true
break
end
end
end
local validPostKillClock = (flSinkSec5 ~= nil and flSinkSec5 > 0 and flSinkSec5 <= 360)
local isVerifiedPostKillFloating = isDeadSm5 or hasAnySmChest5 or trackedFloating5 or cachedFloating5
or (isCountdownRollover and validPostKillClock)
or (getgenv()._SmWasPresentInServer == true and validPostKillClock)
if not isVerifiedPostKillFloating then
return false
end
local ch5 = (type(smP5) == "table" and tonumber(smP5.hdUnopened)) or 0
local safeSinkSec5 = validPostKillClock and flSinkSec5 or nil
local safeSinkTxt5 = validPostKillClock and flSinkTxt5 or nil
ApiClient:ReportHydraChestSink(curJob5, ch5, safeSinkTxt5, safeSinkSec5, "floating", pCnt5, true, "Hydra")
local sinkAtSecFl = (safeSinkSec5 and safeSinkSec5 > 0) and (ApiClient:GetNowEpoch() + math.floor(safeSinkSec5)) or nil
if type(ApiClient.MarkHydraChestVisitedByAccount) == "function" then
ApiClient:MarkHydraChestVisitedByAccount(curJob5, sinkAtSecFl, false)
end
return true
end
local isUnl5 = (type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smTxt5)) or false
local smSec5 = (not isUnl5 and type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(smTxt5) or nil
if smSec5 ~= nil and smSec5 > 0 then
local isHd5 = (type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smTxt5, smSec5) == true) or false
local btCd5 = isHd5 and "Hydra" or "Sea King"
local stateTag = "countdown|" .. btCd5
local flipped = (lastLiveStateTag ~= "" and lastLiveStateTag ~= stateTag)
lastLiveStateTag = stateTag
lastLiveSec = smSec5
getgenv()._HasReportedCurrentServer = true
local pushedFlRoll5 = (smSec5 > 1800) and tryPushFloatingHydra(true) or false
if (not pushedFlRoll5) and curIslType5 ~= "Hydra" then
if smSec5 <= 3600 then
purgeStaleFloatingHydraInCache(curJob5, normJob5, pCnt5, "state3_cd_le3600", false)
elseif (tick() - (getgenv()._ServerEntryTick or tick())) >= 2.0 and (type(smP5) ~= "table" or (smP5.hdUnopened or 0) == 0) then
purgeStaleFloatingHydraInCache(curJob5, normJob5, pCnt5, "state3_cd_expired_sink", true)
end
end
local evalAutoCorrected5 = false
if type(ApiClient.EvaluateJoinTimingOnLand) == "function" then
local okEv5, evalStat5
if pushedFlRoll5 then
okEv5, evalStat5 = pcall(ApiClient.EvaluateJoinTimingOnLand, ApiClient, curJob5, 0, "hydra_floating", isHd5)
else
okEv5, evalStat5 = pcall(ApiClient.EvaluateJoinTimingOnLand, ApiClient, curJob5, smSec5, "countdown", isHd5)
end
if okEv5 and type(evalStat5) == "table" and evalStat5.autoCorrected == true then
evalAutoCorrected5 = true
end
end
local nowMs5 = ApiClient:GetNowEpochMs()
local readAge5 = 0
if getgenv()._SmTickEdgeJob == normJob5 and smSec5 == getgenv()._SmTickEdgeSec and tonumber(getgenv()._SmTickEdgeClockMs) ~= nil then
readAge5 = math.clamp((os.clock() * 1000) - tonumber(getgenv()._SmTickEdgeClockMs), 0, 950)
end
local curSpawnMs5 = nowMs5 + smSec5 * 1000 - readAge5
local liveDriftThresh5 = (getgenv()._SmTickEdgeVerified == true and getgenv()._SmTickEdgeJob == normJob5 and ApiClient._ApiClockCalibrated == true) and 650 or 1000
local midStayDrift = false
if lastAnchoredSpawnJob == normJob5 and lastAnchoredSpawnMs > 0 then
if math.abs(curSpawnMs5 - lastAnchoredSpawnMs) >= liveDriftThresh5 then
midStayDrift = true
lastAnchoredSpawnMs = curSpawnMs5
getgenv()._AutoTimeFixCount = (tonumber(getgenv()._AutoTimeFixCount) or 0) + 1
end
else
lastAnchoredSpawnJob = normJob5
lastAnchoredSpawnMs = curSpawnMs5
end
local webCacheDrift5 = false
local webWrongAliveOrChest5 = false
if type(ApiClient._CachedBossQueue) == "table" and type(ApiClient._CachedBossQueue.bosses) == "table" then
for _, qIt5 in ipairs(ApiClient._CachedBossQueue.bosses) do
if type(qIt5) == "table" and ApiClient:NormalizeJobId(qIt5.jobId) == normJob5 then
local qSt5 = tostring(qIt5.state or qIt5.status or ""):lower()
if qSt5 == "alive" or qSt5 == "spawned" or qSt5 == "unleashed" or qSt5 == "chest_available" then
webCacheDrift5 = true
webWrongAliveOrChest5 = true
end
local qSp5 = tonumber(qIt5.spawnAtMs or qIt5.spawnTimestamp or qIt5.spawnAtEpoch) or 0
if qSp5 > 0 then
local qSpMs5 = (qSp5 > 1e11) and qSp5 or (qSp5 * 1000)
if math.abs(curSpawnMs5 - qSpMs5) >= liveDriftThresh5 then
webCacheDrift5 = true
end
end
local qBt5 = getgenv()._NormalizeSeaBossName(qIt5.bossType)
if qBt5 and qBt5 ~= btCd5 then
webCacheDrift5 = true
end
break
end
end
end
if webWrongAliveOrChest5 and type(ApiClient._PatchLocalQueueCache) == "function" then
if smSec5 <= (isHd5 and 240 or 190) and pCnt5 >= 1 and pCnt5 <= 9 then
ApiClient:_PatchLocalQueueCache(curJob5, "upsert", {
jobId = curJob5,
bossType = btCd5,
secondsLeft = smSec5,
spawnAtEpoch = math.floor(curSpawnMs5 / 1000 + 0.5),
spawnAtMs = curSpawnMs5,
playerCount = pCnt5,
maxPlayers = 12,
lastUpdated = math.floor(nowMs5 / 1000),
state = (smSec5 <= (isHd5 and 210 or 150)) and "imminent" or "scheduled",
dispatchedCount = 0,
isConfirmedHydra = isHd5 or nil
})
else
ApiClient:_PatchLocalQueueCache(curJob5, "remove")
end
end
if not evalAutoCorrected5 then
ApiClient:ReportBossSpawn(curJob5, btCd5, smSec5, "N/A", 2, isHd5, pCnt5, isForceEntry or flipped or midStayDrift or webCacheDrift5)
end
return "countdown"
end
if tryPushFloatingHydra(false) then
lastLiveStateTag = "hydra_floating"
getgenv()._HasReportedCurrentServer = true
if type(ApiClient.EvaluateJoinTimingOnLand) == "function" then
pcall(ApiClient.EvaluateJoinTimingOnLand, ApiClient, curJob5, 0, "hydra_floating")
end
pushCapacityUpdateAsync(curJob5, pCnt5, "hydra_floating_refresh", isForceEntry)
return "hydra_floating"
end
if smCleared5 then
lastLiveStateTag = "cleared"
if type(ApiClient.EvaluateJoinTimingOnLand) == "function" then
pcall(ApiClient.EvaluateJoinTimingOnLand, ApiClient, curJob5, nil, "cleared")
end
if getgenv()._SmLootedCycle ~= true then
local clearedBt5 = (type(smP5) == "table" and (smP5.deadType or smP5.bossType))
or ((type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smTxt5)) and "Hydra" or "Sea King")
pcall(function() ApiClient:ReportBossKilled(curJob5, clearedBt5, 2, 0) end)
end
if curIslType5 ~= "Hydra" then
purgeStaleFloatingHydraInCache(curJob5, normJob5, pCnt5, "state5_cleared", false)
end
pushCapacityUpdateAsync(curJob5, pCnt5, "cleared_refresh", isForceEntry)
return "cleared"
end
return nil
end
while getgenv()._TestHubBootGen == _myBootGen do
getgenv()._LivePushHeartbeatTick = tick()
local okLive2s, errLive2s = pcall(function()
if game.PlaceId ~= 6381829480 then return end
if not (ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "") then return end
local curJob5 = tostring(game.JobId or "")
if #curJob5 < 32 then return end
if stampedEntryJob ~= curJob5 then
lastLiveStateTag = ""
lastLiveSec = 9999
inFlight2s = false
inFlight2sTick = 0
pendingEntryResolvedForce = false
local normEntry5 = ApiClient:NormalizeJobId(curJob5)
getgenv()._WebApiSweepJobId = normEntry5
getgenv()._WebApiSweepRounds = 0
getgenv()._WebApiLastSweepTick = 0
getgenv()._LandedTooEarlyDrift = false
getgenv()._SmTickEdgeSec = nil
getgenv()._SmTickEdgeVerified = false
if getgenv()._NeedPostBossEvacJob ~= nil and getgenv()._NeedPostBossEvacJob ~= normEntry5 then
getgenv()._NeedPostBossEvacJob = nil
end
if type(ApiClient.PromotePendingHydraChestIfLanded) == "function" then
pcall(function() ApiClient:PromotePendingHydraChestIfLanded(curJob5) end)
end
if type(ApiClient._HydraFloatingChestsCache) == "table" and type(ApiClient._HydraFloatingChestsCache.floating) == "table" then
for _, fEnt5 in ipairs(ApiClient._HydraFloatingChestsCache.floating) do
if type(fEnt5) == "table" and tostring(fEnt5.status or "floating"):lower() ~= "sunk" and ApiClient:NormalizeJobId(fEnt5.jobId) == normEntry5 then
local eSinkRaw = tonumber(fEnt5.sinkAt) or 0
local eSinkSec = (eSinkRaw > 1e11) and math.floor(eSinkRaw / 1000) or eSinkRaw
if type(ApiClient.MarkHydraChestVisitedByAccount) == "function" then
ApiClient:MarkHydraChestVisitedByAccount(curJob5, eSinkSec, true)
end
break
end
end
end
local nowWipe = tick()
if type(ApiClient._LastReportSpawnByKey) == "table" then
for _, kSuffix in ipairs({"|Hydra", "|Sea King"}) do
local recW = ApiClient._LastReportSpawnByKey[curJob5 .. kSuffix]
if type(recW) == "table" and recW.code ~= 429 and not (recW.ok == true and (nowWipe - (tonumber(recW.t) or 0)) < 1.6) then
ApiClient._LastReportSpawnByKey[curJob5 .. kSuffix] = nil
end
end
end
for _, dSuffix in ipairs({"_Hydra", "_Sea King"}) do
local dKey = curJob5 .. dSuffix
local recD = reportedDefeatedMap[dKey]
if type(recD) == "table" and recD.code ~= 429 and not (recD.ok == true and (nowWipe - (tonumber(recD.t) or 0)) < 1.6) then
reportedDefeatedMap[dKey] = nil
end
local recK = reportedKilledMap[dKey]
if type(recK) == "table" and recK.code ~= 429 and not (recK.ok == true and (nowWipe - (tonumber(recK.t) or 0)) < 1.6) then
reportedKilledMap[dKey] = nil
end
end
pcall(function() ApiClient:SaveVisitedServer(curJob5, false) end)
if type(ApiClient.GetPostLootEvac) == "function" then
local evLand = ApiClient:GetPostLootEvac()
if type(evLand) == "table" and evLand.fromJob ~= ApiClient:NormalizeJobId(curJob5) then
ApiClient:ClearPostLootEvac()
end
end
local burstStart = tick()
entryStampTick = burstStart
phantomPurgedCount = 0
local resolvedState = nil
while getgenv()._TestHubBootGen == _myBootGen and (tick() - burstStart) <= 1.2 do
resolvedState = pushLiveBossOnce(curJob5, true)
if resolvedState ~= nil then
break
end
task.wait(0.05)
end
local pCntEnd5 = #game:GetService("Players"):GetPlayers()
lastCapJob = curJob5
lastCapP = pCntEnd5
lastCapTick = tick()
if resolvedState == nil then
pushCapacityUpdateAsync(curJob5, pCntEnd5, "on_entry_refresh", true)
pendingEntryResolvedForce = true
else
stampSyncStatsOk(curJob5, resolvedState, 200)
end
local prevEntTel = getgenv()._OnEntryStatusRefresh
local prevCntTel = (type(prevEntTel) == "table" and tonumber(prevEntTel.count)) or 0
getgenv()._OnEntryStatusRefresh = {
jobId = curJob5,
tick = tick(),
state = resolvedState or "capacity_only",
playerCount = pCntEnd5,
elapsedMs = math.floor((tick() - burstStart) * 1000),
calibrated = (ApiClient._ApiClockCalibrated == true and ApiClient._ApiClockWasCoarse ~= true),
exactEdge = (getgenv()._SmTickEdgeVerified == true and getgenv()._SmTickEdgeJob == normEntry5),
phantomPurged = phantomPurgedCount,
count = prevCntTel + 1
}
stampedEntryJob = curJob5
return
end
local now2s = tick()
if inFlight2s and (now2s - inFlight2sTick) < 3.5 then
return
end
inFlight2s = true
inFlight2sTick = now2s
local myRunTick = now2s
local useForce2s = pendingEntryResolvedForce
task.spawn(function()
local okP2, resState2 = pcall(pushLiveBossOnce, curJob5, useForce2s)
if okP2 and resState2 ~= nil then
stampSyncStatsOk(curJob5, resState2, 200)
if useForce2s then
pendingEntryResolvedForce = false
local tel2 = getgenv()._OnEntryStatusRefresh
if type(tel2) == "table" and tel2.jobId == curJob5 then
if tel2.state == "capacity_only" then
tel2.state = resState2
end
tel2.calibrated = (ApiClient._ApiClockCalibrated == true and ApiClient._ApiClockWasCoarse ~= true)
tel2.exactEdge = (getgenv()._SmTickEdgeVerified == true and getgenv()._SmTickEdgeJob == ApiClient:NormalizeJobId(curJob5))
tel2.phantomPurged = phantomPurgedCount
end
end
end
if inFlight2sTick == myRunTick then
inFlight2s = false
end
end)
end)
if not okLive2s then
warn("[TestHub LivePush] ⚠️ Lỗi vòng lặp 1s: " .. tostring(errLive2s))
getgenv()._LastLoopError = { loop = "LivePush", err = tostring(errLive2s), t = tick() }
end
local loopSleep2s
if pendingEntryResolvedForce and entryStampTick > 0 and (tick() - entryStampTick) <= 5.0 then
loopSleep2s = 0.20
elseif lastLiveStateTag:sub(1, 8) == "spawned|" or getgenv()._IsLootingChests == true then
loopSleep2s = 0.50
elseif lastLiveStateTag == "hydra_floating" or lastLiveStateTag:sub(1, 6) == "chest|" or lastLiveSec <= 60 then
loopSleep2s = 0.75
else
loopSleep2s = 1.00
end
getgenv()._Live1to1SyncStats = {
jobId = tostring(game.JobId or ""),
state = lastLiveStateTag,
cadenceSec = loopSleep2s,
dedupedTotal = tonumber(ApiClient._LiveDedupedCount) or 0,
rateLimits = tonumber(ApiClient._LiveRateLimitCount) or 0,
driftFixes = tonumber(getgenv()._AutoTimeFixCount) or 0,
lastTick = tick()
}
task.wait(loopSleep2s)
end
end)
task.spawn(function()
task.wait(1.0)
local stayResetTick = getgenv()._ServerEntryTick or tick()
local lastBossReportTicks = {}
local lastScoutTimerScanTick = 0
local lastScoutImminentBoss = false
local isFirstScan = true
while getgenv()._TestHubBootGen == _myBootGen do
if not isFirstScan then
task.wait(0.25)
else
isFirstScan = false
end
getgenv()._HunterHeartbeatTick = tick()
local okHuntIter, errHuntIter = pcall(function()
if getgenv()._UserHopPaused == true then return end
local serverStayTime = tick() - stayResetTick
if ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" then
local leadTime = math.clamp(tonumber(Settings and Settings.hdJoinLeadTime) or 240, 150, 240)
local hopThresholdSec = math.clamp(tonumber(Settings.HopThreshold) or 150, 15, 150)
local rep = game:GetService("ReplicatedStorage")
local localSmAttr = nil
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
localSmAttr = getgenv()._ReadSafeSeaMonsterTimerText()
else
localSmAttr = rep:GetAttribute("SeaMonsterSpawnText")
end
local smClearedScout = (type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer()) or false
local localBossRoot = (type(getBossRoot) == "function" and getBossRoot()) or nil
local currentServerUnleashed = (not smClearedScout and isUnleashedTimerText(localSmAttr))
or (localBossRoot ~= nil)
or isBossFightOrTransitionActive()
or (not localBossRoot and not getgenv()._ChestReadyTimedOut and (type(getSeaBossChests) == "function" and #getSeaBossChests() > 0) or false)
local isSeaMonsterAliveOrUnleashed = (not smClearedScout) and isUnleashedTimerText(localSmAttr)
local smSec = parseValidCountdownSeconds(localSmAttr)
local isAnyBossAlive = ((type(getBossRoot) == "function" and getBossRoot() ~= nil) or false) or isBossFightOrTransitionActive()
local isLooting = getgenv()._IsLootingChests or (not isAnyBossAlive and not getgenv()._ChestReadyTimedOut and (type(getSeaBossChests) == "function" and #getSeaBossChests() > 0) or false)
local isLocalHydraH = (smSec ~= nil and smSec > 0 and detectIsHydraInServer(localSmAttr, smSec) == true) or false
local effHoldH = (type(getgenv()._GetEffectiveBossHoldSeconds) == "function" and getgenv()._GetEffectiveBossHoldSeconds(isLocalHydraH)) or (isLocalHydraH and 210 or 150)
local effEarlyH = (type(getgenv()._GetEffectiveEarlySeatSeconds) == "function" and getgenv()._GetEffectiveEarlySeatSeconds(isLocalHydraH)) or (isLocalHydraH and 240 or 190)
local skShortLockH = effHoldH
local isLocalHydraLocked = isLocalHydraH and (smSec ~= nil and smSec > 0 and smSec <= effHoldH)
local isLocalSkShortLocked = (not isLocalHydraH) and (smSec ~= nil and smSec > 0 and smSec <= skShortLockH)
local nowHunt = tick()
local entryDwellNow = nowHunt - (getgenv()._ServerEntryTick or nowHunt)
local hasBossIslH = hasActiveSeaBossIsland()
local islStreamLimH = (smSec ~= nil and smSec > 300 and not isSeaMonsterAliveOrUnleashed and not isLooting and not isAnyBossAlive) and 1.5 or 5.0
local streamingChestIslandH = hasBossIslH and (not getgenv()._HasLootedPostKillChest) and (not smClearedScout) and getgenv()._BossIslandFirstSeenTick ~= nil and ((nowHunt - getgenv()._BossIslandFirstSeenTick) < islStreamLimH)
local isTimerUnloadedH = (smSec == nil and not isSeaMonsterAliveOrUnleashed and not smClearedScout)
local scanWindowH = hasBossIslH and 3.75 or 3.75
local isScanningBossH = isTimerUnloadedH and (entryDwellNow < scanWindowH)
local maxLocalBossTabsH = math.max(1, tonumber(Settings and Settings.maxLocalTabsPerBoss) or 1)
local isIdleCountdownH = (not isSeaMonsterAliveOrUnleashed) and (smSec ~= nil and smSec > 45 and smSec <= math.max(effHoldH, effEarlyH))
local maxLocalCapSc = (smSec ~= nil and smSec > 0 and smSec <= effHoldH) and maxLocalBossTabsH or 1
local myRankSc = (ApiClient and type(ApiClient.GetMySeatedServerRank) == "function" and ApiClient:GetMySeatedServerRank(game.JobId, false)) or 1
local bootOrDupBypassSc = isIdleCountdownH
and (not isScanningBossH)
and (entryDwellNow >= 2.5)
and (not isAnyBossAlive)
and (not isLooting)
and (getgenv()._PostLootMultiChestGraceUntil == nil or nowHunt >= getgenv()._PostLootMultiChestGraceUntil)
and ((getgenv()._BootLandedBlacklisted == true) or (getgenv()._LandedTooEarlyDrift == true) or (myRankSc > maxLocalCapSc))
local upgradeToHydraOnly = (not bootOrDupBypassSc)
and (not isLocalHydraH) and smSec ~= nil and smSec > skShortLockH and smSec <= effHoldH
local isEarlySeatHold = (not bootOrDupBypassSc)
and (not isLocalHydraLocked) and (not isLocalSkShortLocked)
and (not isSeaMonsterAliveOrUnleashed)
and (not isAnyBossAlive) and (not isLooting)
and (myRankSc <= maxLocalBossTabsH)
and (smSec ~= nil and smSec > effHoldH and smSec <= effEarlyH)
local isImminentSpawnLock = (isLocalHydraH and smSec ~= nil and smSec > 0 and smSec <= 40) or ((not isLocalHydraH) and smSec ~= nil and smSec > 0 and smSec <= 30)
local inCountdownYieldPreempt = (not bootOrDupBypassSc) and (not isImminentSpawnLock) and (isLocalHydraLocked or isLocalSkShortLocked)
local scanOrSpawnHoldH = (type(getgenv()._IsBossScanOrSpawnHoldActive) == "function" and getgenv()._IsBossScanOrSpawnHoldActive(bootOrDupBypassSc, inCountdownYieldPreempt)) or false
local postKillVerifyHoldH = (getgenv()._PostKillVerifyUntil ~= nil and nowHunt < getgenv()._PostKillVerifyUntil)
local postLootDoneH = (getgenv()._HasLootedPostKillChest == true or getgenv()._SmLootedCycle == true)
local postLootReadyH = postLootDoneH
and (not isAnyBossAlive)
and (type(getSeaBossChests) ~= "function" or #getSeaBossChests() == 0)
and (not postKillVerifyHoldH)
and (nowHunt >= (tonumber(getgenv()._PostBossKillHopReadyTick) or 0))
and (nowHunt >= (tonumber(getgenv()._PostLootMultiChestGraceUntil) or 0))
if postLootReadyH then
if getgenv()._IsLootingChests and (nowHunt - (tonumber(getgenv()._IsLootingChestsTick) or 0)) >= 4.0 then
getgenv()._IsLootingChests = false
getgenv()._IsLootingChestsTick = nil
isLooting = false
end
if getgenv()._SpamTeleportRunning and (nowHunt - (tonumber(getgenv()._SpamTeleportStartedTick) or 0)) >= 10.0 then
getgenv()._SpamTeleportRunning = false
end
getgenv()._LastImminentBossTick = nil
if isSeaMonsterAliveOrUnleashed and not isLooting then
isSeaMonsterAliveOrUnleashed = false
smClearedScout = true
end
if not isLooting then
scanOrSpawnHoldH = false
isScanningBossH = false
streamingChestIslandH = false
end
end
local hardLockServer = scanOrSpawnHoldH or postKillVerifyHoldH or isSeaMonsterAliveOrUnleashed or isScanningBossH or (isImminentSpawnLock and not bootOrDupBypassSc) or isAnyBossAlive or isLooting or streamingChestIslandH or (getgenv()._PostLootMultiChestGraceUntil ~= nil and nowHunt < getgenv()._PostLootMultiChestGraceUntil)
local targetFound = false
local postKillReady = tick() >= (getgenv()._PostBossKillHopReadyTick or 0)
if (not hardLockServer) and Settings.hunterMode ~= false and entryDwellNow >= 0.5 and postKillReady and getCrossServerHopRemaining() <= 0 and not isTeleportLocked() and tick() >= (getgenv()._NextAllowedTeleportTick or 0) then
local okHInner, errHInner = pcall(function()
local curJidNormH = ApiClient:NormalizeJobId(game.JobId)
local evH = type(ApiClient.GetPostLootEvac) == "function" and ApiClient:GetPostLootEvac() or nil
local needMemEvH = (getgenv()._NeedPostBossEvacJob == curJidNormH)
if (type(evH) == "table" and evH.fromJob == curJidNormH) or needMemEvH or (postLootReadyH and getgenv()._PostLootEvacExhaustedJob ~= curJidNormH and type(ApiClient.SetPostLootEvac) == "function") then
if not (type(evH) == "table" and evH.fromJob == curJidNormH) and (needMemEvH or postLootReadyH) and type(ApiClient.SetPostLootEvac) == "function" then
ApiClient:SetPostLootEvac(curJidNormH)
end
local okEvH, resEvH = pcall(Teleport, { forcePostBossEvac = true })
if not okEvH then
getgenv()._LastLoopError = { loop = "HunterEvacTp", err = tostring(resEvH), t = tick() }
elseif resEvH == true then
targetFound = true
end
return
end
local onlyAliveH = (not upgradeToHydraOnly) and (smSec == nil and not isSeaMonsterAliveOrUnleashed and not smClearedScout and entryDwellNow < 4.0)
if getgenv()._WebApiSweepJobId ~= curJidNormH then
getgenv()._WebApiSweepJobId = curJidNormH
getgenv()._WebApiSweepRounds = 0
getgenv()._WebApiLastSweepTick = 0
end
local triedH = {}
local anyCandSeenH = false
local allowEarlyH = true
for _hTry = 1, 12 do
local prioTarget = findPriorityBossServer(leadTime, (_hTry == 1), onlyAliveH, true, triedH, allowEarlyH)
if prioTarget then anyCandSeenH = true end
if upgradeToHydraOnly and not (type(prioTarget) == "table" and (prioTarget.isIslandChestTier1 == true or prioTarget.isHydraChestTier0 == true or (prioTarget.tier == 1 and prioTarget.isChestHarvest == true))) then
local curP = (type(prioTarget) == "table" and tonumber(prioTarget.playerCount)) or 99
local curSec = (type(prioTarget) == "table" and ((tonumber(prioTarget.secLeft) or 999) - math.max(0, tick() - (tonumber(prioTarget.scoredAt) or tick())))) or 999
local curOkHydra = (type(prioTarget) == "table")
and prioTarget.bossType == "Hydra"
and (not prioTarget.isChestHarvest)
and curP <= 7
and ((prioTarget.isFreshAlive and curSec >= -45) or (curSec > 0 and curSec <= leadTime))
if not curOkHydra and type(getgenv()._RankedPriorityBossPool) == "table" then
local occUp = (type(ApiClient.GetLocalServerOccupancy) == "function" and ApiClient:GetLocalServerOccupancy(false)) or { counts = {}, pendingClaimCounts = {} }
local claimedUp = occUp.pendingClaimCounts or {}
local failedUp = getgenv()._FailedServersCooldown or {}
local sharedUp = (type(ApiClient.GetSharedFailedServers) == "function" and ApiClient:GetSharedFailedServers(false)) or {}
local nowUp = tick()
local hydraPoolUp = {}
for _, cUp in ipairs(getgenv()._RankedPriorityBossPool) do
if type(cUp) == "table" and cUp.bossType == "Hydra" and (not cUp.isChestHarvest) then
local nJid = ApiClient:NormalizeJobId(cUp.jobId)
local localOccUp = (occUp.counts and tonumber(occUp.counts[nJid])) or 0
local allowRevUp = (cUp.wave == 1 and (tonumber(cUp.repAge) or 9999) <= 180)
local isRemoteBotUp = (type(ApiClient._LastActiveBotsByJob) == "table" and (ApiClient._LastActiveBotsByJob[nJid] or 0) > 0)
if nJid ~= "" and nJid ~= curJidNormH and not triedH[nJid]
and localOccUp < maxLocalBossTabsH
and not isRemoteBotUp
and not ApiClient:IsServerVisited(nJid, 3600, true, allowRevUp)
and not (failedUp[nJid] and nowUp < failedUp[nJid])
and not sharedUp[nJid] then
local effPUp = (tonumber(cUp.playerCount) or 99) + (tonumber(claimedUp[nJid]) or 0)
local cSecUp = (tonumber(cUp.secLeft) or 999) - math.max(0, nowUp - (tonumber(cUp.scoredAt) or nowUp))
if effPUp <= 7 and ((cUp.isFreshAlive and cSecUp >= -45) or (cSecUp > 0 and cSecUp <= leadTime)) then
hydraPoolUp[#hydraPoolUp + 1] = cUp
end
end
end
end
if #hydraPoolUp > 0 then
local hopRngUp = getgenv()._HopRng
if not hopRngUp then hopRngUp = Random.new(); getgenv()._HopRng = hopRngUp end
local slotUp = hopRngUp:NextInteger(1, #hydraPoolUp)
prioTarget = hydraPoolUp[slotUp]
else
prioTarget = nil
end
end
end
local prioJidNorm = (type(prioTarget) == "table" and ApiClient:NormalizeJobId(prioTarget.jobId)) or ""
if not (prioTarget and prioJidNorm ~= "" and prioJidNorm ~= curJidNormH and not triedH[prioJidNorm]) then
break
end
triedH[prioJidNorm] = true
local isSkHdTarget = (prioTarget.bossType == "Hydra" or prioTarget.bossType == "Sea King")
local isTier0Target = (prioTarget.isIslandChestTier1 == true or prioTarget.isHydraChestTier0 == true or (prioTarget.tier == 1 and prioTarget.isChestHarvest == true))
local candTierH = tonumber(prioTarget.tier) or 5
local candElapsed = math.max(0, tick() - (tonumber(prioTarget.scoredAt) or tick()))
local candSec = (tonumber(prioTarget.secLeft) or 999) - candElapsed
local candP = tonumber(prioTarget.playerCount) or 99
local fastEligible = isTier0Target or (isSkHdTarget and (prioTarget.isChestHarvest == true or prioTarget.isActiveBoss or prioTarget.is5mWindow or prioTarget.isWithinLead))
if inCountdownYieldPreempt then
local nowMsPreH = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local remSinkPreH = ((tonumber(prioTarget.sinkAtMs) or 0) > 0) and (((tonumber(prioTarget.sinkAtMs) or 0) - nowMsPreH) / 1000) or ((tonumber(prioTarget.sinkSec) or 0) - candElapsed)
if not isLocalHydraH then
local okSkPreT1 = (isTier0Target and candP <= 11 and remSinkPreH >= 30)
local okSkPreT2 = (prioTarget.bossType == "Hydra" and (not prioTarget.isChestHarvest) and candP < 12 and (prioTarget.isActiveBoss or (candSec > 0 and candSec <= 25)))
fastEligible = (okSkPreT1 or okSkPreT2)
else
local okHdPreT1 = (isTier0Target and candP <= 11 and remSinkPreH >= 35)
local okHdPreT2 = (prioTarget.bossType == "Hydra" and (not prioTarget.isChestHarvest) and prioTarget.isActiveBoss and candP <= 10 and (prioTarget.bossHpPct == nil or prioTarget.bossHpPct >= 40))
fastEligible = (okHdPreT1 or okHdPreT2)
end
elseif isEarlySeatHold then
if isLocalHydraH then
if candTierH > 2 then
break
end
fastEligible = (not onlyAliveH) or prioTarget.isFreshAlive
else
local canSnipeHdT3 = (candTierH == 3) and (prioTarget.bossType == "Hydra") and (candP < 12)
if candTierH > 2 and not canSnipeHdT3 then
if candTierH >= 4 then
break
end
fastEligible = false
else
fastEligible = (not onlyAliveH) or prioTarget.isFreshAlive
end
end
elseif isTier0Target then
if onlyAliveH then
fastEligible = false
end
elseif fastEligible and prioTarget.isChestHarvest == true then
if onlyAliveH or upgradeToHydraOnly or (smSec ~= nil and smSec > 0 and smSec <= effHoldH) then
fastEligible = false
end
elseif fastEligible and upgradeToHydraOnly then
local isOpenHydraUp = (prioTarget.bossType == "Hydra") and (not prioTarget.isChestHarvest) and (candP <= 7) and ((prioTarget.isFreshAlive and candSec >= -45) or (candSec > 0 and candSec <= leadTime))
if not isOpenHydraUp then
fastEligible = false
end
elseif fastEligible and (not onlyAliveH) and candSec > 0 and (not (prioTarget.bossType == "Hydra" and not isLocalHydraH)) and smSec ~= nil and smSec <= effHoldH and candSec > (smSec - 30) then
fastEligible = false
end
if not (fastEligible and entryDwellNow >= 0.5) then
continue
end
if (not isTier0Target) and (not prioTarget.isChestHarvest) and (not prioTarget.isActiveBoss) then
local hasInstantInPoolH = false
if type(getgenv()._RankedPriorityBossPool) == "table" then
for _, pcH in ipairs(getgenv()._RankedPriorityBossPool) do
if type(pcH) == "table" and pcH.jobId and ApiClient:NormalizeJobId(pcH.jobId) ~= curJidNormH then
local ptH = tonumber(pcH.tier) or 5
if ptH == 1 or (ptH == 2 and pcH.isActiveBoss == true) then
hasInstantInPoolH = true
break
end
end
end
end
local avgTpHm = (type(ApiClient.GetAvgTeleportLoadSec) == "function" and ApiClient:GetAvgTeleportLoadSec()) or 5.0
local lbHm = tonumber(prioTarget.liveBotCount) or 0
local dcHm = tonumber(prioTarget.dispatchedCount) or 0
if (not hasInstantInPoolH) and candSec > (avgTpHm + 10.5) and candSec <= 45 and candP <= 8 and lbHm <= 1 and dcHm <= 1 then
local hopAtHm = math.floor(avgTpHm + 10.0 + 0.5)
local codeHm = prioJidNorm:gsub("%-", ""):sub(1, 6)
local holdMsgHm = string.format("Chờ Sweet-Spot %s #%s (%ds -> hop ~%ds)", tostring(prioTarget.bossType or "Boss"), codeHm, math.floor(candSec + 0.5), hopAtHm)
getgenv()._ActiveHopTargetLabel = string.format("%s #%s", tostring(prioTarget.bossType or "Boss"), codeHm)
getgenv()._ActiveHopStateLabel = holdMsgHm
if type(getgenv()._SetJoinStatusPill) == "function" then
pcall(getgenv()._SetJoinStatusPill, holdMsgHm)
end
getgenv()._LastHopDebugReason = "sweet_spot_hold_" .. tostring(math.floor(candSec)) .. "s"
targetFound = true
break
end
end
targetFound = true
if _hTry == 1 then
if not getgenv()._HasReportedCurrentServer then
local detectedPre = ScanAllBossTimers()
if #detectedPre > 0 then
local hasSmPre = false
for _, bChk in ipairs(detectedPre) do
if bChk.bossType == "Sea King" or bChk.bossType == "Hydra" then
hasSmPre = true
break
end
end
if hasSmPre then
getgenv()._HasReportedCurrentServer = true
end
local curJid = game.JobId
for _, b in ipairs(detectedPre) do
if b.bossType == "Sea King" or b.bossType == "Hydra" then
ApiClient:PushServerAndBossParallel(curJid, b, {
reportVisited = false,
placeId = game.PlaceId,
forceEntry = true
})
end
end
elseif ApiClient and type(ApiClient.PushDepartureSnapshotAsync) == "function" then
ApiClient:PushDepartureSnapshotAsync(game.JobId)
end
end
end
local entryDwellAfter = tick() - (getgenv()._ServerEntryTick or tick())
local holdBlockAfter = false
if inCountdownYieldPreempt then
local smTxtPreY = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
local smUnlPreY = (type(smTxtPreY) == "string" and type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smTxtPreY) and (not isSeaMonsterClearedInServer())) or false
local smSecPreY = parseValidCountdownSeconds(smTxtPreY)
local isHdPreY = (smSecPreY ~= nil and smSecPreY > 0 and type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smTxtPreY, smSecPreY) == true) or false
local immNowY = (isHdPreY and smSecPreY ~= nil and smSecPreY > 0 and smSecPreY <= 40) or ((not isHdPreY) and smSecPreY ~= nil and smSecPreY > 0 and smSecPreY <= 30)
holdBlockAfter = smUnlPreY or immNowY or (type(getBossRoot) == "function" and getBossRoot() ~= nil)
elseif upgradeToHydraOnly then
local smTxtAfter = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
local smUnlAfter = (type(smTxtAfter) == "string" and type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smTxtAfter) and (not isSeaMonsterClearedInServer())) or false
local smSecAfter = parseValidCountdownSeconds(smTxtAfter)
local isHdAfter = (smSecAfter ~= nil and smSecAfter > 0 and type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smTxtAfter, smSecAfter) == true) or false
holdBlockAfter = smUnlAfter
or (isHdAfter and smSecAfter <= getgenv()._GetEffectiveBossHoldSeconds(true))
or (smSecAfter ~= nil and smSecAfter > 0 and smSecAfter <= skShortLockH)
elseif not bootOrDupBypassSc then
holdBlockAfter = (type(getgenv()._IsSeaMonsterHoldActive) == "function" and getgenv()._IsSeaMonsterHoldActive())
else
local smTxtByp = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
local smUnlByp = (type(smTxtByp) == "string" and type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smTxtByp) and (not isSeaMonsterClearedInServer())) or false
holdBlockAfter = smUnlByp
or (type(getBossRoot) == "function" and getBossRoot() ~= nil)
end
if type(getgenv()._IsBossScanOrSpawnHoldActive) == "function" and getgenv()._IsBossScanOrSpawnHoldActive(bootOrDupBypassSc, inCountdownYieldPreempt) then
targetFound = false
break
end
if not isBossFightOrTransitionActive() and not holdBlockAfter and (getgenv()._ChestReadyTimedOut == true or type(getSeaBossChests) ~= "function" or #getSeaBossChests(true) == 0) and tick() >= (getgenv()._PostLootMultiChestGraceUntil or 0) and not isTeleportLocked() and entryDwellAfter >= 0.5 and tick() >= (getgenv()._PostBossKillHopReadyTick or 0) and tick() >= (getgenv()._NextAllowedTeleportTick or 0) and getCrossServerHopRemaining() <= 0 then
local reason = isTier0Target and "Tier0HydraChest"
or (prioTarget.isChestHarvest and "HunterBossChest" or (prioTarget.isActiveBoss and "HunterLiveBoss" or (prioTarget.isImminent90 and "HunterImminent90" or "HunterPriority120s")))
local metaInfoH
if isTier0Target then
local nowMsH0 = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local remSinkH0 = math.max(0, math.floor(((tonumber(prioTarget.sinkAtMs) or 0) > 0 and (((tonumber(prioTarget.sinkAtMs) or 0) - nowMsH0) / 1000) or (tonumber(prioTarget.sinkSec) or 0))))
metaInfoH = string.format("%dp | %s %02d:%02d | T1", candP, tostring(prioTarget.bossType or "Hydra"), math.floor(remSinkH0 / 60), remSinkH0 % 60)
elseif prioTarget.isChestHarvest then
metaInfoH = string.format("%dp | %s %dc | T%d", candP, tostring(prioTarget.bossType or "Boss"), math.max(1, tonumber(prioTarget.chestsRemaining) or 1), tonumber(prioTarget.tier) or 4)
else
metaInfoH = string.format("%dp | %s %ds | T%d", candP, tostring(prioTarget.bossType or "Boss"), math.floor(candSec), tonumber(prioTarget.tier) or 3)
end
if safeJoinServer(prioTarget.placeId or 6381829480, prioTarget.jobId, reason, true, metaInfoH, true) then
getgenv()._WebApiSweepRounds = 0
break
end
targetFound = false
local skipDbg = tostring(getgenv()._LastHopDebugReason or "")
local isSkipH = (skipDbg == "shared_failed_cooldown" or skipDbg == "visited_2700s" or skipDbg == "visited_post_wait" or skipDbg == "failed_cooldown" or skipDbg == "blacklisted" or skipDbg == "claim_collision" or skipDbg == "occupied_or_claimed_local" or skipDbg == "hydra_chest_account_done" or skipDbg == "hydra_sink_under_30s")
if isSkipH then
local badNorm = ApiClient:NormalizeJobId(prioTarget.jobId)
if type(getgenv()._RankedPriorityBossPool) == "table" then
for ri = #getgenv()._RankedPriorityBossPool, 1, -1 do
local rItem = getgenv()._RankedPriorityBossPool[ri]
if rItem and ApiClient:NormalizeJobId(rItem.jobId) == badNorm then
table.remove(getgenv()._RankedPriorityBossPool, ri)
end
end
end
if type(getgenv()._CachedPriorityBossResult) == "table" and ApiClient:NormalizeJobId(getgenv()._CachedPriorityBossResult.jobId) == badNorm then
getgenv()._CachedPriorityBossResult = nil
getgenv()._CachedPriorityBossResultTick = 0
end
if isTeleportLocked() or tick() < (getgenv()._NextAllowedTeleportTick or 0) or getCrossServerHopRemaining() > 0 or getgenv()._HandlingErrorPrompt == true or getgenv()._SafeJoinMutex == true then
break
end
else
break
end
else
targetFound = false
break
end
end
end)
if not okHInner then
warn("[TestHub Hunter] ⚠️ Lỗi nội bộ Hunter: " .. tostring(errHInner))
getgenv()._LastLoopError = { loop = "HunterInner", err = tostring(errHInner), t = tick() }
end
end
if targetFound then
task.wait(0.8)
else
local effHoldScSk = (type(getgenv()._GetEffectiveBossHoldSeconds) == "function" and getgenv()._GetEffectiveBossHoldSeconds(false)) or 120
local effHoldScHd = (type(getgenv()._GetEffectiveBossHoldSeconds) == "function" and getgenv()._GetEffectiveBossHoldSeconds(true)) or 120
local hopHoldThreshold = isLocalHydraH and effHoldScHd or effHoldScSk
if smClearedScout or (smSec ~= nil and smSec > hopHoldThreshold) then
lastScoutImminentBoss = false
end
local hasImminentBoss = lastScoutImminentBoss
local nowScoutScan = tick()
if (nowScoutScan - lastScoutTimerScanTick) >= 5.0 then
hasImminentBoss = false
local gotTimers = false
pcall(function()
local detectedBosses = ScanAllBossTimers()
gotTimers = (#detectedBosses > 0)
if gotTimers then
local curJidSc = game.JobId
for _, boss in ipairs(detectedBosses) do
if boss.bossType == "Sea King" or boss.bossType == "Hydra" then
local reportKey = tostring(curJidSc) .. "_" .. tostring(boss.bossType)
local lastReport = lastBossReportTicks[reportKey]
local nowTick = tick()
local bSecSc = tonumber(boss.secondsRemaining) or 0
local bConfSc = (boss.isConfirmedHydra == true)
local elapsedSc = lastReport and math.max(0, nowTick - lastReport.time) or 9999
local expectedSc = lastReport and math.max(0, (lastReport.seconds or 0) - elapsedSc) or bSecSc
local driftSc = lastReport and math.abs(bSecSc - expectedSc) or 0
local urgentScoutBypass = (lastReport ~= nil) and (
((lastReport.seconds or 0) > 0 and bSecSc <= 0)
or (bConfSc and not lastReport.confirmed)
or ((lastReport.seconds or 0) > 120 and bSecSc > 0 and bSecSc <= 120)
or ((lastReport.seconds or 0) > 90 and bSecSc > 0 and bSecSc <= 90)
or (driftSc >= 3)
)
local livePushHealthySc = (game.PlaceId == 6381829480) and ((nowTick - (tonumber(getgenv()._LivePushHeartbeatTick) or 0)) < 5.0)
local periodicPushSec = 4.8
if (not livePushHealthySc) and (not lastReport or urgentScoutBypass or (elapsedSc >= periodicPushSec) or (driftSc >= 3)) then
lastBossReportTicks[reportKey] = { time = nowTick, seconds = bSecSc, confirmed = bConfSc }
getgenv()._HasReportedCurrentServer = true
ApiClient:PushServerAndBossParallel(curJidSc, boss, {
reportVisited = false,
placeId = game.PlaceId
})
end
local bHoldSc = (boss.bossType == "Hydra") and effHoldScHd or effHoldScSk
if boss.secondsRemaining <= bHoldSc and (boss.secondsRemaining > 0 or not smClearedScout) then
hasImminentBoss = true
end
end
end
end
end)
lastScoutTimerScanTick = gotTimers and nowScoutScan or (nowScoutScan - 2.5)
lastScoutImminentBoss = hasImminentBoss
end
if not bootOrDupBypassSc and (smSec ~= nil and smSec > 0 and smSec <= hopHoldThreshold) then
hasImminentBoss = true
elseif bootOrDupBypassSc then
hasImminentBoss = false
end
local hasUpcomingBoss = hasImminentBoss
local hasActiveBoss = false
pcall(function()
if type(getgenv()._ProbeSeaMonsterState) == "function" then
local smProbeSc = getgenv()._ProbeSeaMonsterState()
if smProbeSc.hasAlive then
hasActiveBoss = true
local nowLiveHb = tick()
if (nowLiveHb - (tonumber(getgenv()._LastAliveBossApiHbTick) or 0)) >= 4.8 then
getgenv()._LastAliveBossApiHbTick = nowLiveHb
local aliveBtHb = smProbeSc.aliveType or smProbeSc.bossType or "Sea King"
local curJidHb = game.JobId
task.spawn(function()
if getgenv()._TestHubBootGen == _myBootGen then
pcall(function()
ApiClient:ReportBossSpawn(curJidHb, aliveBtHb, 0, "N/A", 2, aliveBtHb == "Hydra")
end)
end
end)
end
elseif smProbeSc.hasDead and (smProbeSc.smUnopenedChests or 0) == 0 then
local bTypeSc = smProbeSc.deadType or smProbeSc.bossType or "Sea King"
local isHdSc = (bTypeSc == "Hydra")
local canReportSmSc = false
if isHdSc then
getgenv()._LastHydraZeroHpTick = getgenv()._LastHydraZeroHpTick or tick()
local hdElSc = tick() - getgenv()._LastHydraZeroHpTick
local hdLimSc = (getgenv()._SmWasPresentInServer == true) and 15.0 or ((smProbeSc.deadSunk or smProbeSc.hasAnySmChest) and 0 or 5.0)
canReportSmSc = (not isBossFightOrTransitionActive(true)) and (hdElSc >= hdLimSc)
else
local skElSc = getgenv()._LastSmKilledTick and (tick() - getgenv()._LastSmKilledTick) or 0
local skLateReadySc = false
if not getgenv()._SmWasPresentInServer then
getgenv()._LastSkCorpseTick = getgenv()._LastSkCorpseTick or tick()
skLateReadySc = smProbeSc.hasAnySmChest or ((tick() - getgenv()._LastSkCorpseTick) >= 5.0)
end
canReportSmSc = (not isBossFightOrTransitionActive(true))
and (skLateReadySc or (getgenv()._LastSmKilledTick ~= nil and skElSc >= 2.5))
end
if canReportSmSc then
task.spawn(function() pcall(function() ApiClient:ReportBossKilled(game.JobId, bTypeSc, nil, 0) end) end)
end
end
end
end)
local liveBossNow = (type(getBossRoot) == "function" and getBossRoot()) or nil
local activeChests = (not hasActiveBoss and not liveBossNow and not getgenv()._ChestReadyTimedOut and type(getSeaBossChests) == "function" and getSeaBossChests()) or {}
local hasRemainingChests = #activeChests > 0
local rep = game:GetService("ReplicatedStorage")
local smTextAttr = nil
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smTextAttr = getgenv()._ReadSafeSeaMonsterTimerText()
else
smTextAttr = rep:GetAttribute("SeaMonsterSpawnText")
end
local isUnleashedLive = currentServerUnleashed or (not smClearedScout and isUnleashedTimerText(smTextAttr))
if not isUnleashedLive and ((liveBossNow ~= nil) or isBossFightOrTransitionActive()) then
isUnleashedLive = true
end
local smSecSc = (type(smTextAttr) == "string" and type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(smTextAttr) or smSec
local isSmTimerLoadedSc = (smSecSc ~= nil and smSecSc > 0) or isUnleashedLive or hasImminentBoss or hasActiveBoss or smClearedScout
local timeSinceKillScout = tick() - (getgenv()._LastBossKilledTick or 0)
local lastKilledTypeSc = getgenv()._LastKilledBossType
local waitChestLimitSc = (lastKilledTypeSc == "Hydra" or getgenv()._SmKilledType == "Hydra") and 15 or 10
local lastBossClearedSc = (getgenv()._SmUnleashedCleared == true)
local waitingPostKillScout = isBossFightOrTransitionActive()
or (getgenv()._PostBossKillHopReadyTick ~= nil and tick() < getgenv()._PostBossKillHopReadyTick)
or (getgenv()._PostLootMultiChestGraceUntil ~= nil and tick() < getgenv()._PostLootMultiChestGraceUntil)
or (getgenv()._LastBossKilledTick ~= nil and not getgenv()._HasLootedPostKillChest and not getgenv()._ChestReadyTimedOut and not lastBossClearedSc and (timeSinceKillScout < waitChestLimitSc or #activeChests > 0 or getgenv()._IsLootingChests))
local adaptiveDwell = bootOrDupBypassSc and 1.0 or math.max(getAdaptiveSafeDwell(), 1.0)
local dwellFromEntry = tick() - (getgenv()._ServerEntryTick or tick())
if not isSmTimerLoadedSc and dwellFromEntry < 7.5 then
adaptiveDwell = math.max(adaptiveDwell, 7.5)
end
if (Settings.scoutMode ~= false)
and not hardLockServer
and not isEarlySeatHold
and not hasActiveBoss
and not hasImminentBoss
and not hasRemainingChests
and (#activeChests == 0)
and not isUnleashedLive
and not isBossFightOrTransitionActive()
and not getgenv()._IsLootingChests
and not waitingPostKillScout
and not getgenv()._SpamTeleportRunning
and not getgenv()._TeleportEnteringMutex
and not isTeleportLocked()
and tick() >= (getgenv()._PostBossKillHopReadyTick or 0)
and tick() >= (getgenv()._NextAllowedTeleportTick or 0)
and serverStayTime >= adaptiveDwell
and dwellFromEntry >= adaptiveDwell then
local isGameReady = (not game.IsLoaded or game:IsLoaded())
local canScoutHop = isGameReady
if canScoutHop then
local pendingScoutPre = 0
if ApiClient and ApiClient.BaseUrl and ApiClient.BaseUrl ~= "" and not getgenv()._HasReportedCurrentServer then
local detectedScPre = ScanAllBossTimers()
if #detectedScPre > 0 then
local hasSmScPre = false
for _, bChk in ipairs(detectedScPre) do
if bChk.bossType == "Sea King" or bChk.bossType == "Hydra" then
hasSmScPre = true
break
end
end
if hasSmScPre then
getgenv()._HasReportedCurrentServer = true
end
local curJidScPre = game.JobId
local smScPre = {}
for _, b in ipairs(detectedScPre) do
if b.bossType == "Sea King" or b.bossType == "Hydra" then
table.insert(smScPre, b)
end
end
pendingScoutPre = #smScPre
for _, b in ipairs(smScPre) do
local bCopy = b
task.spawn(function()
if getgenv()._TestHubBootGen == _myBootGen then
pcall(function()
ApiClient:ReportBossSpawn(curJidScPre, bCopy.bossType, bCopy.secondsRemaining, bCopy.gateNumber, bCopy.sea, bCopy.isConfirmedHydra, nil, true)
end)
end
pendingScoutPre = math.max(0, pendingScoutPre - 1)
end)
end
elseif ApiClient and type(ApiClient.PushDepartureSnapshotAsync) == "function" then
ApiClient:PushDepartureSnapshotAsync(game.JobId)
end
end
safeQueueOnTeleport()
local shouldWaitScPre = (pendingScoutPre > 0) and (getgenv()._PreHopReportAttempted ~= true)
if pendingScoutPre > 0 then
getgenv()._PreHopReportAttempted = true
end
if shouldWaitScPre then
local staggerDelay = getMultiBotStagger(0.10, 0.05, 0.25)
local tScPre = tick()
task.wait(staggerDelay)
while pendingScoutPre > 0 and (tick() - tScPre) < 0.35 do
task.wait(0.05)
end
end
local dwellCheckAfter = tick() - (getgenv()._ServerEntryTick or tick())
local holdBlockScAfter = false
if not bootOrDupBypassSc then
holdBlockScAfter = (type(getgenv()._IsSeaMonsterHoldActive) == "function" and getgenv()._IsSeaMonsterHoldActive())
else
local smTxtScByp = (type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" and getgenv()._ReadSafeSeaMonsterTimerText()) or nil
local smUnlScByp = (type(smTxtScByp) == "string" and type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smTxtScByp) and (not isSeaMonsterClearedInServer())) or false
holdBlockScAfter = smUnlScByp
or (type(getBossRoot) == "function" and getBossRoot() ~= nil)
end
local scoutTpOk = false
if not isBossFightOrTransitionActive() and not holdBlockScAfter and not getgenv()._IsLootingChests and not getgenv()._InBossCombat and (type(getBossRoot) ~= "function" or getBossRoot() == nil) and (getgenv()._ChestReadyTimedOut == true or type(getSeaBossChests) ~= "function" or #getSeaBossChests(true) == 0) and tick() >= (getgenv()._PostLootMultiChestGraceUntil or 0) and not isTeleportLocked() and dwellCheckAfter >= 0.5 and tick() >= (getgenv()._PostBossKillHopReadyTick or 0) and tick() >= (getgenv()._NextAllowedTeleportTick or 0) and getCrossServerHopRemaining() <= 0 then
local okScTp, scTpRes = pcall(Teleport)
if okScTp and scTpRes == true then
scoutTpOk = true
stayResetTick = tick()
end
end
task.wait(scoutTpOk and 2.0 or 0.4)
end
end
end
end
end)
if not okHuntIter then
warn("[TestHub Hunter] ⚠️ Lỗi vòng lặp tự phục hồi: " .. tostring(errHuntIter))
getgenv()._LastLoopError = { loop = "HunterOuter", err = tostring(errHuntIter), t = tick() }
end
end
end)
local hubTab = Window:MakeTab({
Name = "Hub",
Icon = "rbxassetid://4483345998",
PremiumOnly = false
})
local function toggleOrionWindow(forceState)
local lazySt = getgenv()._OrionLazyState
local function collectOrionGuis()
local containers = {}
pcall(function()
if type(getSafeHUI) == "function" then
local h = getSafeHUI()
if h then table.insert(containers, h) end
elseif type(gethui) == "function" then
local h = gethui()
if h then table.insert(containers, h) end
end
end)
pcall(function()
local cg = game:GetService("CoreGui")
if cg then table.insert(containers, cg) end
end)
local list = {}
local anyOn = false
for _, cont in ipairs(containers) do
for _, v in ipairs(cont:GetChildren()) do
if v.Name == "Orion" and v:IsA("ScreenGui") then
table.insert(list, v)
if v.Enabled then
anyOn = true
end
end
end
end
return list, anyOn
end
local orionGuis, anyCurrentlyEnabled = collectOrionGuis()
local newVisible
if forceState ~= nil then
newVisible = (forceState == true)
elseif type(lazySt) == "table" and not lazySt.loaded then
newVisible = true
else
newVisible = not anyCurrentlyEnabled
end
if newVisible and type(lazySt) == "table" and not lazySt.loaded and type(getgenv()._MaterializeOrionUI) == "function" then
getgenv()._MaterializeOrionUI()
orionGuis, anyCurrentlyEnabled = collectOrionGuis()
end
for _, v in ipairs(orionGuis) do
if v.DisplayOrder < 50 then
v.DisplayOrder = 50
end
v.Enabled = newVisible
end
getgenv()._HubUIVisible = newVisible
if type(getgenv().SetWhiteScreen) == "function" then
getgenv().SetWhiteScreen((not newVisible) and (Settings.whiteScreen ~= false), true)
end
return #orionGuis > 0, newVisible
end
getgenv().ToggleHubUI = toggleOrionWindow
hubTab:AddButton({
Name = "Xoá Toàn Bộ Giao Diện",
Callback = function()
if type(ngungstop) == "function" then
pcall(ngungstop)
end
if type(getgenv().SetWhiteScreen) == "function" then
getgenv().SetWhiteScreen(false)
end
if type(getgenv()._DestroyOldWhiteScreenGuis) == "function" then
getgenv()._DestroyOldWhiteScreenGuis()
end
OrionLib:Destroy()
local lp = game.Players.LocalPlayer
local pg = lp and lp:FindFirstChild("PlayerGui")
if pg then
for _, uiName in ipairs({"ToggleUi", "TestHubMiniHud", "NotificationGui", "TestHubUnifiedHud"}) do
local u = pg:FindFirstChild(uiName)
if u then pcall(function() u:Destroy() end) end
end
end
pcall(function()
local conns = getgenv()._TestHubConnections
if type(conns) == "table" then
for _, ck in ipairs({"BerusItemLockEnabled", "BerusItemLockVisible", "BerusItemLockParent", "BerusItemMatChanged", "PixelToggleDragMove", "PixelToggleDragEnd", "HudCardViewportScale", "HudCardDragMove", "HudCardDragEnd", "LivePushCapAdd", "LivePushCapRem", "IslandFolderAdded", "IslandFolderRemoved", "IslandFolderWatch", "BossDeathDied_Hydra", "BossDeathHp_Hydra", "BossDeathAnc_Hydra", "BossDeathSub_Hydra", "BossDeathDied_Sea King", "BossDeathHp_Sea King", "BossDeathAnc_Sea King", "BossDeathSub_Sea King"}) do
if conns[ck] then
pcall(function() conns[ck]:Disconnect() end)
conns[ck] = nil
end
end
end
local hui = (type(getSafeHUI) == "function" and getSafeHUI()) or nil
if hui then
for _, uiName in ipairs({"TestHubMiniHud", "TestHubLabelV2", "TestHubBossTimerHud", "TestHubNotifHud", "BerusItemPanel", "TestHubUnifiedHud"}) do
local u = hui:FindFirstChild(uiName)
if u then u:Destroy() end
end
end
end)
pcall(function()
local cg = game:GetService("CoreGui")
for _, uiName in ipairs({"TestHubMiniHud", "TestHubLabelV2", "TestHubUnifiedHud"}) do
local u = cg:FindFirstChild(uiName)
if u then u:Destroy() end
end
end)
end
})
local function getBerusSamaAsset()
if type(getgenv()._GetBerusSamaAsset) == "function" then
local okD, resD = pcall(getgenv()._GetBerusSamaAsset)
if okD and type(resD) == "string" then
return resD
end
end
if getgenv()._BerusSamaAssetCache ~= nil then
return getgenv()._BerusSamaAssetCache
end
local resolved = ""
local assetFn = (type(getcustomasset) == "function" and getcustomasset)
or (type(getsynasset) == "function" and getsynasset)
if assetFn then
for _, p in ipairs({"TestHubSaveKingLegacy/berus_sama.png", "TestHubSaveKingLegacy/berus_sama.jpg", "berus_sama.png"}) do
if safeIsFile(p) then
local ok, uri = pcall(assetFn, p)
if ok and type(uri) == "string" and uri ~= "" then
resolved = uri
break
end
end
end
end
getgenv()._BerusSamaAssetCache = resolved
return resolved
end
local function getBerusItemBgAsset()
if type(getgenv()._GetBerusItemBgAsset) == "function" then
local okD, resD = pcall(getgenv()._GetBerusItemBgAsset)
if okD and type(resD) == "string" then
return resD
end
end
if getgenv()._BerusItemBgAssetCache ~= nil then
return getgenv()._BerusItemBgAssetCache
end
local resolved = ""
local assetFn = (type(getcustomasset) == "function" and getcustomasset)
or (type(getsynasset) == "function" and getsynasset)
if assetFn then
for _, p in ipairs({
"TestHubSaveKingLegacy/berus_item_bg.png",
"TestHubSaveKingLegacy/berus_item_bg.jpg",
"berus_item_bg.png",
"TestHubSaveKingLegacy/berus_sama.png"
}) do
if safeIsFile(p) then
local ok, uri = pcall(assetFn, p)
if ok and type(uri) == "string" and uri ~= "" then
resolved = uri
break
end
end
end
end
if resolved == "" then
resolved = getBerusSamaAsset()
end
getgenv()._BerusItemBgAssetCache = resolved
return resolved
end
local function formatBerusCompactNum(num)
local n = tonumber(num) or 0
local s = tostring(math.floor(n))
return s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end
local function getHopCountdownState()
local now = tick()
if getgenv()._UserHopPaused == true and (not getgenv()._InBossCombat) and (not getgenv()._IsLootingChests) and not (getgenv()._ActiveM1Boss ~= nil and getgenv()._ActiveM1BossAlive == true) then
return "⏸ Đã tạm dừng Hop • Boss/Rương/Web vẫn chạy", Color3.fromRGB(248, 113, 113)
end
local snpHud = getgenv()._FullSniperState
if type(snpHud) == "table" and snpHud.active == true and ((tonumber(snpHud.fullFails) or 0) > 0 or (tonumber(snpHud.attempt) or 1) > 1 or snpHud.lastResult == "GameFull" or snpHud.lastResult == "Flooded") then
local spLbl = (snpHud.lastResult == "Flooded") and "3.5s" or "0.5s"
local tryIdx = math.min(3, math.max(1, tonumber(snpHud.fullFails) or tonumber(snpHud.attempt) or 1))
local sKindH
if snpHud.mode == "hydra_island" then
sKindH = "Đảo Hydra Chìm"
elseif snpHud.mode == "alive_unleashed" then
sKindH = snpHud.isHydra and "Boss Hydra Đang Sống" or "Boss Sea King Đang Sống"
elseif tonumber(snpHud.tier) == 5 then
sKindH = snpHud.isHydra and "Đặt Ghế Đón Sớm Hydra" or "Đặt Ghế Đón Sớm Sea King"
else
sKindH = snpHud.isHydra and "Boss Hydra Sắp Ra Gần" or "Boss Sea King Sắp Ra Gần"
end
local sCodeH = tostring(snpHud.jobId or ""):gsub("%-", ""):sub(1, 6)
return string.format("Hop: %s #%s | Thử #%d/3 (Đầy • %s)", sKindH, sCodeH, tryIdx, spLbl), Color3.fromRGB(250, 204, 21)
end
if ApiClient and type(ApiClient.GetPostLootEvac) == "function" then
local curNormHudE = ApiClient:NormalizeJobId(game.JobId)
local evacHud = ApiClient:GetPostLootEvac()
if (type(evacHud) == "table" and evacHud.fromJob == curNormHudE) or (getgenv()._NeedPostBossEvacJob == curNormHudE) then
return "Hop: Server Bất Kỳ Không Full | Thoát phòng Boss", Color3.fromRGB(251, 146, 60)
end
end
if (type(isTeleportLocked) == "function" and isTeleportLocked()) or getgenv()._SafeJoinMutex then
local aTgt = tostring(getgenv()._ActiveHopTargetLabel or "")
local aSt = tostring(getgenv()._ActiveHopStateLabel or "Đang nối")
if aTgt ~= "" then
return string.format("Hop: %s | %s", aTgt, aSt), Color3.fromRGB(251, 146, 60)
end
return "Hop: Đang chuyển server mục tiêu...", Color3.fromRGB(251, 146, 60)
end
if getgenv()._IsLootingChests and not getgenv()._InBossCombat then
local sumHud = (type(getgenv()._GetSeaBossChestSummary) == "function" and getgenv()._GetSeaBossChestSummary(false)) or nil
if sumHud and (sumHud.total or 0) > 0 then
local actB = getgenv()._CurrentLootingChestBossType
if not actB then
if (sumHud.hdUnopened or 0) > 0 then actB = "Hydra"
elseif (sumHud.skUnopened or 0) > 0 then actB = "Sea King"
else actB = getgenv()._LastLootedChestBossType end
end
local dispFnHud = getgenv()._GetBossChestDisplayCounts
if actB == "Hydra" and ((sumHud.hdTotal or 0) > 0 or (type(dispFnHud) == "function" and select(2, dispFnHud("Hydra", sumHud)) > 0)) then
local dl, dt
if type(dispFnHud) == "function" then dl, dt = dispFnHud("Hydra", sumHud) else dl, dt = sumHud.hdLooted or 0, sumHud.hdTotal or 0 end
return string.format("🎁 Rương HD: %d/%d", dl, dt), Color3.fromRGB(253, 224, 71)
elseif actB == "Sea King" and ((sumHud.skTotal or 0) > 0 or (type(dispFnHud) == "function" and select(2, dispFnHud("Sea King", sumHud)) > 0)) then
local dl, dt
if type(dispFnHud) == "function" then dl, dt = dispFnHud("Sea King", sumHud) else dl, dt = sumHud.skLooted or 0, sumHud.skTotal or 0 end
return string.format("🎁 Rương SK: %d/%d", dl, dt), Color3.fromRGB(253, 224, 71)
end
local dl, dt
if type(dispFnHud) == "function" then dl, dt = dispFnHud(nil, sumHud) else dl, dt = sumHud.looted or 0, sumHud.total or 0 end
return string.format("🎁 Rương: %d/%d", dl, dt), Color3.fromRGB(253, 224, 71)
end
return "🎁 Đang nhặt rương", Color3.fromRGB(253, 224, 71)
end
local hasLiveBoss = (getgenv()._ActiveM1Boss ~= nil and getgenv()._ActiveM1BossAlive == true)
local liveBossTagHud = nil
if hasLiveBoss and type(getgenv()._ClassifySeaBossModel) == "function" then
local btAct = select(1, getgenv()._ClassifySeaBossModel(getgenv()._ActiveM1Boss))
liveBossTagHud = (btAct == "Hydra" and "HD") or (btAct == "Sea King" and "SK") or nil
end
if not hasLiveBoss then
local cachedHudBoss = getgenv()._HudBossCheckCache
if type(cachedHudBoss) == "table" and (now - (cachedHudBoss.t or 0)) < 0.5 then
hasLiveBoss = (cachedHudBoss.alive == true)
liveBossTagHud = cachedHudBoss.tag
else
local brHud, _, _, btHud = nil, 0, nil, nil
if type(getBossRoot) == "function" then
brHud, _, _, btHud = getBossRoot()
end
hasLiveBoss = (brHud ~= nil)
liveBossTagHud = (btHud == "Hydra" and "HD") or (btHud == "Sea King" and "SK") or nil
getgenv()._HudBossCheckCache = { t = now, alive = hasLiveBoss, tag = liveBossTagHud }
end
end
if getgenv()._InBossCombat or getgenv()._IsEmergencyHealing or hasLiveBoss then
if not liveBossTagHud then
local lkH = getgenv()._LastKilledBossType
liveBossTagHud = (lkH == "Hydra" and "HD") or (lkH == "Sea King" and "SK") or "Boss"
end
return "⚔️ Khóa " .. liveBossTagHud, Color3.fromRGB(252, 165, 165)
end
local chestTimedOutHud = (getgenv()._ChestReadyTimedOut == true)
local lastKilledTypeHud = getgenv()._LastKilledBossType
local hudPostKillCap = (lastKilledTypeHud == "Hydra" or getgenv()._SmKilledType == "Hydra") and 15.0 or 10.0
local lastBossClearedHud = (getgenv()._SmUnleashedCleared == true)
local waitStartRem = (not chestTimedOutHud and not lastBossClearedHud and getgenv()._PostBossKillWaitStart and not getgenv()._HasLootedPostKillChest)
and math.max(0, hudPostKillCap - (now - getgenv()._PostBossKillWaitStart)) or 0
local lastKillRem = (not chestTimedOutHud and not lastBossClearedHud and getgenv()._LastBossKilledTick and not getgenv()._HasLootedPostKillChest)
and math.max(0, hudPostKillCap - (now - getgenv()._LastBossKilledTick)) or 0
local multiGraceRem = getgenv()._PostLootMultiChestGraceUntil
and math.max(0, getgenv()._PostLootMultiChestGraceUntil - now) or 0
local postKillCdRem = getgenv()._PostBossKillHopReadyTick
and math.max(0, getgenv()._PostBossKillHopReadyTick - now) or 0
local chestWaitRem = math.max(waitStartRem, multiGraceRem)
local postKillRem = math.max(lastKillRem, postKillCdRem)
if chestWaitRem > 0 then
return string.format("🎁 Chờ rương: %ds", math.ceil(chestWaitRem)), Color3.fromRGB(253, 224, 71)
end
if postKillRem > 0 then
return string.format("⏱️ Sau kill: %ds", math.ceil(postKillRem)), Color3.fromRGB(253, 224, 71)
end
if type(isBossFightOrTransitionActive) == "function" and isBossFightOrTransitionActive() then
local recentlyRespHud = (now - (getgenv()._LastRespawnTick or 0)) < 35.0
local maxWin = recentlyRespHud and 35.0 or (((type(hasActiveSeaBossIsland) == "function" and hasActiveSeaBossIsland()) and 22.0) or 15.0)
local remTrans = math.max(0, maxWin - (now - (getgenv()._LastBossSeenTick or now)))
local transTagHud = (lastKilledTypeHud == "Hydra" and "HD") or (lastKilledTypeHud == "Sea King" and "SK") or "Boss"
if remTrans > 0 and remTrans <= 35 then
return string.format("⚔️ Khóa %s: %ds", transTagHud, math.ceil(remTrans)), Color3.fromRGB(252, 165, 165)
end
return "⚔️ Khóa " .. transTagHud, Color3.fromRGB(252, 165, 165)
end
local smAttr = nil
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smAttr = getgenv()._ReadSafeSeaMonsterTimerText()
else
pcall(function()
smAttr = game:GetService("ReplicatedStorage"):GetAttribute("SeaMonsterSpawnText")
end)
end
local isSmUnleashed = (type(isUnleashedTimerText) == "function" and isUnleashedTimerText(smAttr)) or false
if isSmUnleashed then
local smPHud = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState()) or { hasAlive = false, hasDead = false, smTotalChests = 0, smLootedChests = 0, smUnopenedChests = 0 }
local smClearedHud = (type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer()) or false
if smPHud.hasAlive then
local smLiveTag = (smPHud.aliveType == "Hydra") and "HD" or "SK"
return "⚔️ Khóa " .. smLiveTag, Color3.fromRGB(252, 165, 165)
elseif not chestTimedOutHud and (smPHud.smUnopenedChests or 0) > 0 then
local dispFnHud2 = getgenv()._GetBossChestDisplayCounts
if (smPHud.hdUnopened or 0) > 0 then
local dl, dt
if type(dispFnHud2) == "function" then dl, dt = dispFnHud2("Hydra", smPHud) else dl, dt = smPHud.hdLooted or 0, smPHud.hdTotal or 0 end
return string.format("🎁 Rương HD: %d/%d", dl, dt), Color3.fromRGB(253, 224, 71)
elseif (smPHud.skUnopened or 0) > 0 then
local dl, dt
if type(dispFnHud2) == "function" then dl, dt = dispFnHud2("Sea King", smPHud) else dl, dt = smPHud.skLooted or 0, smPHud.skTotal or 0 end
return string.format("🎁 Rương SK: %d/%d", dl, dt), Color3.fromRGB(253, 224, 71)
end
local dl, dt
if type(dispFnHud2) == "function" then dl, dt = dispFnHud2(nil, smPHud) else dl, dt = smPHud.smLootedChests or 0, smPHud.smTotalChests or 0 end
return string.format("🎁 Rương: %d/%d", dl, dt), Color3.fromRGB(253, 224, 71)
elseif not smClearedHud then
local smDeadTag = (smPHud.deadType == "Hydra" and "HD") or (smPHud.deadType == "Sea King" and "SK") or (smPHud.bossType == "Hydra" and "HD") or (smPHud.bossType == "Sea King" and "SK") or "Boss"
if smPHud.hasDead then
return string.format("💀 %s đã hạ", smDeadTag), Color3.fromRGB(148, 163, 184)
end
local isPostKillHud = (getgenv()._SmWasPresentInServer == true) and (getgenv()._LastSmKilledTick ~= nil or getgenv()._LastSmModelRemovedTick ~= nil)
local hasIslHud = (type(hasActiveSeaBossIsland) == "function" and hasActiveSeaBossIsland()) or false
local limHud = isPostKillHud and (hasIslHud and 18 or 8) or (hasIslHud and 22 or ((workspace.StreamingEnabled == false) and 7 or 13))
local startHud = isPostKillHud and (getgenv()._LastSmKilledTick or getgenv()._LastSmModelRemovedTick) or (getgenv()._UnleashedAmbushStartTick or getgenv()._ServerEntryTick or now)
local remHud = math.max(1, math.ceil(limHud - (now - startHud)))
return string.format("🔍 Quét %s: %ds", smDeadTag, remHud), Color3.fromRGB(253, 224, 71)
end
end
local skSpawnTime = (type(parseValidCountdownSeconds) == "function" and parseValidCountdownSeconds(smAttr)) or nil
local isHdWaitHud = (skSpawnTime and skSpawnTime > 0 and type(detectIsHydraInServer) == "function" and detectIsHydraInServer(smAttr, skSpawnTime) == true) or false
local effHoldHud = (type(getgenv()._GetEffectiveBossHoldSeconds) == "function" and getgenv()._GetEffectiveBossHoldSeconds(isHdWaitHud)) or (isHdWaitHud and 210 or 150)
local effEarlyHud = (type(getgenv()._GetEffectiveEarlySeatSeconds) == "function" and getgenv()._GetEffectiveEarlySeatSeconds(isHdWaitHud)) or (isHdWaitHud and 240 or 190)
if skSpawnTime and skSpawnTime > 0 and skSpawnTime <= effHoldHud then
local waitTagHud = isHdWaitHud and "HD" or "SK"
return string.format("⏳ Giữ %s: %ds", waitTagHud, math.ceil(skSpawnTime)), Color3.fromRGB(196, 181, 253)
elseif skSpawnTime and skSpawnTime > 0 and skSpawnTime <= effEarlyHud then
local waitTagHud = isHdWaitHud and "HD" or "SK"
return string.format("🪑 Đón %s: %ds", waitTagHud, math.ceil(skSpawnTime)), Color3.fromRGB(125, 211, 252)
end
local reqDwell = math.max(0.5, (type(getAdaptiveSafeDwell) == "function" and getAdaptiveSafeDwell()) or 0.5)
local dwellRem = math.max(0, reqDwell - (now - (getgenv()._ServerEntryTick or now)))
local nextTpRem = math.max(0, (getgenv()._NextAllowedTeleportTick or 0) - now)
local crossRem = math.max(0, (type(getCrossServerHopRemaining) == "function" and getCrossServerHopRemaining()) or 0)
local invokeRem = getgenv()._TeleportInvokeLockTick and math.max(0, 0.5 - (now - getgenv()._TeleportInvokeLockTick)) or 0
local hopRem = math.max(dwellRem, nextTpRem, crossRem, invokeRem)
if hopRem > 0 then
return string.format("⏱️ Hop: %.1fs", hopRem), Color3.fromRGB(233, 213, 255)
end
local swRoundsHud = tonumber(getgenv()._WebApiSweepRounds) or 0
if swRoundsHud > 0 and swRoundsHud < 2 then
return string.format("Trạng thái: Quét API %d/2 (Đảo Hydra -> ALIVE -> Gần -> Đón)", swRoundsHud), Color3.fromRGB(125, 211, 252)
end
local nextAttemptRem = math.max(0, (getgenv()._NextHopAttemptTick or 0) - now)
if nextAttemptRem > 0 then
return string.format("Trạng thái: Quét API %.1fs (Đảo Hydra -> ALIVE -> Gần -> Đón)", nextAttemptRem), Color3.fromRGB(167, 243, 208)
end
return "Trạng thái: Quét API 0.5s (Đảo Hydra -> ALIVE -> Gần -> Đón)", Color3.fromRGB(167, 243, 208)
end
getgenv()._GetHopCountdownState = getHopCountdownState
pcall(function()
local lp = game.Players.LocalPlayer
local uiParent = (type(getSafeHUI) == "function" and getSafeHUI()) or game:GetService("CoreGui") or (lp and lp:FindFirstChild("PlayerGui"))
if not uiParent then return end
for _, oldName in ipairs({"TestHubUnifiedHud", "TestHubMiniHud", "ToggleUi", "TestHubLabelV2", "TestHubBossTimerHud", "BerusItemPanel", "TestHubNotifHud"}) do
local old = uiParent:FindFirstChild(oldName)
if old then pcall(function() old:Destroy() end) end
end
getgenv().ToggleBerusItemPanel = nil
getgenv()._HubUIToggleButton = nil
pcall(function()
getgenv()._HubUIVisible = false
for _, child in ipairs(uiParent:GetChildren()) do
if child:IsA("ScreenGui") and child.Name == "Orion" then
child.Enabled = false
end
end
end)
local unifiedGui = Instance.new("ScreenGui")
unifiedGui.Name = "TestHubUnifiedHud"
unifiedGui.ResetOnSpawn = false
unifiedGui.IgnoreGuiInset = false
unifiedGui.DisplayOrder = 140
unifiedGui.Enabled = true
unifiedGui.Parent = uiParent
getgenv()._HubUnifiedHud = unifiedGui
getgenv()._HubMiniHud = unifiedGui
getgenv()._HubBossTimerHud = unifiedGui
getgenv()._BossTimerHud = unifiedGui
local card = Instance.new("Frame")
card.Name = "CardRoot"
card.Size = UDim2.new(0, 396, 0, 304)
card.Position = UDim2.new(0, 12, 0, 12)
card.BackgroundTransparency = 1
card.BorderSizePixel = 0
card.Active = true
card.Parent = unifiedGui
getgenv()._BossTimerFrame = card
local cardUiScale = Instance.new("UIScale")
cardUiScale.Name = "HudResponsiveScale"
cardUiScale.Scale = 1.0
cardUiScale.Parent = card
local function clampCardToViewport(posX, posY)
local camV = workspace.CurrentCamera
local vp = (camV and camV.ViewportSize) or Vector2.new(1280, 720)
local sc = cardUiScale.Scale
local maxX = math.max(4, math.floor(vp.X - (396 * sc) - 4))
local maxY = math.max(4, math.floor(vp.Y - (304 * sc) - 62))
return math.clamp(math.floor(posX + 0.5), 4, maxX), math.clamp(math.floor(posY + 0.5), 4, maxY)
end
local function updateCardResponsiveScale()
local camV = workspace.CurrentCamera
local vp = (camV and camV.ViewportSize) or Vector2.new(1280, 720)
local sc = math.clamp(math.min((vp.X - 20) / 408, (vp.Y - 72) / 316), 0.72, 1.0)
cardUiScale.Scale = sc
local cx, cy = clampCardToViewport(card.Position.X.Offset, card.Position.Y.Offset)
card.Position = UDim2.new(0, cx, 0, cy)
end
pcall(updateCardResponsiveScale)
if workspace.CurrentCamera then
trackConnection("HudCardViewportScale", workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(updateCardResponsiveScale)
end))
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
local skText = Instance.new("TextLabel")
skText.Name = "SKTimerText"
skText.Position = UDim2.new(0, 8, 0, 37)
skText.Size = UDim2.new(0, 212, 0, 24)
skText.BackgroundTransparency = 1
skText.Font = BOLD_FONT
skText.TextSize = 15
skText.TextColor3 = Color3.fromRGB(250, 204, 21)
skText.TextXAlignment = Enum.TextXAlignment.Left
skText.TextYAlignment = Enum.TextYAlignment.Center
skText.TextTruncate = Enum.TextTruncate.AtEnd
skText.ZIndex = 4
skText.Text = "[BOSS] --:--"
skText.Parent = inner
local metaText = Instance.new("TextLabel")
metaText.Name = "ServerMetaText"
metaText.AnchorPoint = Vector2.new(1, 0)
metaText.Position = UDim2.new(1, -8, 0, 37)
metaText.Size = UDim2.new(0, 162, 0, 24)
metaText.BackgroundTransparency = 1
metaText.Font = BOLD_FONT
metaText.TextSize = 13
metaText.TextColor3 = Color3.fromRGB(229, 231, 235)
metaText.TextXAlignment = Enum.TextXAlignment.Right
metaText.TextYAlignment = Enum.TextYAlignment.Center
metaText.TextTruncate = Enum.TextTruncate.AtEnd
metaText.ZIndex = 4
metaText.Text = "#------ • 0/12 • 1:1"
metaText.Parent = inner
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
hpLbl.Text = "HP HD/SK: CHỜ BOSS • SYNC 1:1"
hpLbl.Parent = hpBg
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
statusLbl.TextSize = 13
statusLbl.TextColor3 = Color3.fromRGB(254, 240, 138)
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextYAlignment = Enum.TextYAlignment.Center
statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
statusLbl.ZIndex = 4
statusLbl.Text = "Trạng thái: Quét API 0.5s (Đảo Hydra -> ALIVE -> Gần -> Đón)"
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
accLbl.Text = (lp and lp.Name) or ""
accLbl.Parent = inner
local trackedDefs = {
{ id = "Fin", display = "SK Fin", keys = {"Sea King's Fin"}, accent = Color3.fromRGB(250, 204, 21), col = 0, row = 0 },
{ id = "Tail", display = "Hydra Tail", keys = {"Hydra's Tail"}, accent = Color3.fromRGB(52, 211, 153), col = 1, row = 0 },
{ id = "Wraith", display = "Sea Wraith", keys = {"Sea's Wraith", "Sea's Waith"}, accent = Color3.fromRGB(251, 146, 60), col = 0, row = 1 },
{ id = "Blood", display = "SK Blood", keys = {"Sea King's Blood"}, accent = Color3.fromRGB(248, 113, 113), col = 1, row = 1 },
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
countLabels[def.id] = vLbl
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
local chestTileDefs = {
{
id = "HD",
bossType = "Hydra",
name = "ChestCell_HD",
label = "RƯƠNG HD",
col = 0,
borderCol = Color3.fromRGB(52, 211, 153),
notchCol = Color3.fromRGB(250, 204, 21),
bgCol = Color3.fromRGB(15, 24, 21),
lidCol = Color3.fromRGB(52, 211, 153),
bodyCol = Color3.fromRGB(15, 118, 110),
valCol = Color3.fromRGB(52, 211, 153)
},
{
id = "SK",
bossType = "Sea King",
name = "ChestCell_SK",
label = "RƯƠNG SK",
col = 1,
borderCol = Color3.fromRGB(251, 146, 60),
notchCol = Color3.fromRGB(250, 204, 21),
bgCol = Color3.fromRGB(28, 18, 13),
lidCol = Color3.fromRGB(250, 204, 21),
bodyCol = Color3.fromRGB(194, 65, 12),
valCol = Color3.fromRGB(250, 204, 21)
}
}
local chestCountLabels = {}
local chestTileMeta = {}
for _, cDef in ipairs(chestTileDefs) do
local tile = Instance.new("Frame")
tile.Name = cDef.name
tile.Position = UDim2.new(0, 7 + cDef.col * 191, 0, 221)
tile.Size = UDim2.new(0, 185, 0, 36)
tile.BackgroundTransparency = 1
tile.BorderSizePixel = 0
tile.ZIndex = 3
tile.Parent = inner
local edgeFrames = {}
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
edgeFrames[1] = addTilePx("PxTop", UDim2.new(1, -8, 0, 2), UDim2.new(0, 4, 0, 0), cDef.borderCol, 6)
edgeFrames[2] = addTilePx("PxBottom", UDim2.new(1, -8, 0, 2), UDim2.new(0, 4, 1, -2), cDef.borderCol, 6)
edgeFrames[3] = addTilePx("PxLeft", UDim2.new(0, 2, 1, -8), UDim2.new(0, 0, 0, 4), cDef.borderCol, 6)
edgeFrames[4] = addTilePx("PxRight", UDim2.new(0, 2, 1, -8), UDim2.new(1, -2, 0, 4), cDef.borderCol, 6)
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
chestCountLabels[cDef.id] = cValLbl
chestTileMeta[cDef.bossType] = {
edgeFrames = edgeFrames,
borderCol = cDef.borderCol,
pulsing = false
}
end
local dividerHopCtrl = Instance.new("Frame")
dividerHopCtrl.Name = "DividerHopCtrl"
dividerHopCtrl.Position = UDim2.new(0, 7, 0, 262)
dividerHopCtrl.Size = UDim2.new(1, -14, 0, 1)
dividerHopCtrl.BackgroundColor3 = Color3.fromRGB(98, 76, 62)
dividerHopCtrl.BackgroundTransparency = 0.25
dividerHopCtrl.BorderSizePixel = 0
dividerHopCtrl.ZIndex = 3
dividerHopCtrl.Parent = inner
local hopCtrlRow = Instance.new("Frame")
hopCtrlRow.Name = "HopControlRow"
hopCtrlRow.Position = UDim2.new(0, 7, 0, 267)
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
local function applyHopToggleVisual(isOn)
if isOn then
hopLed.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
hopCtrlLbl.Text = "AUTO HOP • Đang bật (nhấn để dừng)"
hopCtrlLbl.TextColor3 = Color3.fromRGB(229, 231, 235)
hopToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 78, 56)
hopToggleBtn.Text = "● ĐANG BẬT"
for _, ef in ipairs(hopBtnEdges) do
ef.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
end
else
hopLed.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
hopCtrlLbl.Text = "AUTO HOP • ĐÃ TẮT (Farm/Web vẫn chạy)"
hopCtrlLbl.TextColor3 = Color3.fromRGB(252, 165, 165)
hopToggleBtn.BackgroundColor3 = Color3.fromRGB(110, 24, 24)
hopToggleBtn.Text = "■ ĐÃ TẮT"
for _, ef in ipairs(hopBtnEdges) do
ef.BackgroundColor3 = Color3.fromRGB(248, 113, 113)
end
end
end
local function setHopEnabled(enabled)
local isOn = (enabled == true)
getgenv()._UserHopPaused = (not isOn)
if not isOn then
local snpCur = getgenv()._FullSniperState
if type(snpCur) == "table" then
snpCur.lastResult = "Abort"
if ApiClient and type(ApiClient.ReleaseClaimedJob) == "function" and snpCur.jobId then
local relJid = snpCur.jobId
pcall(function() ApiClient:ReleaseClaimedJob(relJid, true) end)
end
end
getgenv()._IsTeleporting = false
getgenv()._IsTeleportingExtendStartTick = nil
getgenv()._JoinStatusPillText = ""
getgenv()._JoinStatusPillTick = 0
getgenv()._JoinStatusPillJobId = ""
getgenv()._ActiveHopTargetLabel = nil
getgenv()._ActiveHopStateLabel = nil
end
pcall(applyHopToggleVisual, isOn)
if type(getgenv()._UpdateUnifiedStatusLine) == "function" then
pcall(getgenv()._UpdateUnifiedStatusLine)
end
return isOn
end
getgenv().SetHopEnabled = setHopEnabled
getgenv().ToggleHopEnabled = function()
return setHopEnabled(getgenv()._UserHopPaused == true)
end
applyHopToggleVisual(getgenv()._UserHopPaused ~= true)
hopToggleBtn.Activated:Connect(function()
setHopEnabled(getgenv()._UserHopPaused == true)
end)
do
local uisCard = game:GetService("UserInputService")
local draggingCard = false
local dragCardInput = nil
local dragCardStart = nil
local dragCardOriginX, dragCardOriginY = 12, 12
card.InputBegan:Connect(function(inp)
if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then
return
end
if hopToggleBtn and hopToggleBtn.Parent then
local bp = hopToggleBtn.AbsolutePosition
local bs = hopToggleBtn.AbsoluteSize
if inp.Position.X >= bp.X and inp.Position.X <= (bp.X + bs.X) and inp.Position.Y >= bp.Y and inp.Position.Y <= (bp.Y + bs.Y) then
return
end
end
draggingCard = true
dragCardInput = inp
dragCardStart = inp.Position
dragCardOriginX = card.Position.X.Offset
dragCardOriginY = card.Position.Y.Offset
end)
trackConnection("HudCardDragMove", uisCard.InputChanged:Connect(function(inp)
if not draggingCard then return end
if inp.UserInputType ~= Enum.UserInputType.MouseMovement and inp ~= dragCardInput then return end
local delta = inp.Position - dragCardStart
local nx, ny = clampCardToViewport(dragCardOriginX + delta.X, dragCardOriginY + delta.Y)
card.Position = UDim2.new(0, nx, 0, ny)
end))
trackConnection("HudCardDragEnd", uisCard.InputEnded:Connect(function(inp)
if not draggingCard then return end
if inp == dragCardInput or inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
draggingCard = false
dragCardInput = nil
end
end))
end
local function refreshChestLootCounters(forceDisk)
local hdVal, skVal = 0, 0
if ApiClient and type(ApiClient.GetLootedChestTotals) == "function" then
hdVal, skVal = ApiClient:GetLootedChestTotals(forceDisk == true)
elseif type(getgenv()._LootedChestTotals) == "table" then
hdVal = tonumber(getgenv()._LootedChestTotals.hd) or 0
skVal = tonumber(getgenv()._LootedChestTotals.sk) or 0
end
local hdLbl = chestCountLabels.HD
if hdLbl and hdLbl.Parent then
local nextHdTxt = "x" .. formatBerusCompactNum(hdVal)
if hdLbl.Text ~= nextHdTxt then hdLbl.Text = nextHdTxt end
end
local skLbl = chestCountLabels.SK
if skLbl and skLbl.Parent then
local nextSkTxt = "x" .. formatBerusCompactNum(skVal)
if skLbl.Text ~= nextSkTxt then skLbl.Text = nextSkTxt end
end
end
getgenv().RefreshChestLootCounters = refreshChestLootCounters
pcall(refreshChestLootCounters, true)
local function formatHpShortHud(n)
n = tonumber(n) or 0
if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
if n >= 1e3 then return string.format("%.0fK", n / 1e3) end
return tostring(math.floor(n))
end
local lastStatusTxt = nil
local lastStatusCol = nil
local function updateUnifiedStatusLine()
if not (statusLbl and statusLbl.Parent) then return end
local nowU = tick()
local curJobU = tostring(game.JobId or "")
local isSniperLiveU = (type(getgenv()._FullSniperState) == "table" and getgenv()._FullSniperState.active == true)
local isTpLockedU = (type(isTeleportLocked) == "function" and isTeleportLocked()) or (getgenv()._SafeJoinMutex == true)
local lastChestFloorU = math.max(tonumber(getgenv()._LastChestRewardTick) or 0, tonumber(getgenv()._LastChestConfirmedTick) or 0)
local inPostLootSettleU = (lastChestFloorU > 0 and (nowU - lastChestFloorU) < 2.0)
local inActiveCombatOrLootU = (getgenv()._InBossCombat == true)
or (getgenv()._IsLootingChests == true)
or (getgenv()._ActiveM1Boss ~= nil and getgenv()._ActiveM1BossAlive == true)
or inPostLootSettleU
local pillJobU = tostring(getgenv()._JoinStatusPillJobId or "")
local pillAgeU = nowU - (tonumber(getgenv()._JoinStatusPillTick) or 0)
if (pillJobU ~= "" and pillJobU ~= curJobU)
or inActiveCombatOrLootU
or (pillAgeU > 5.0 and (not isTpLockedU) and (not isSniperLiveU)) then
if getgenv()._JoinStatusPillText and getgenv()._JoinStatusPillText ~= "" then
getgenv()._JoinStatusPillText = ""
getgenv()._JoinStatusPillTick = 0
getgenv()._JoinStatusPillJobId = ""
end
if not isTpLockedU and not isSniperLiveU then
getgenv()._ActiveHopTargetLabel = nil
getgenv()._ActiveHopStateLabel = nil
end
end
local nextTxt, nextCol
local toastTxt = tostring(getgenv()._UnifiedToastText or "")
local toastUntil = tonumber(getgenv()._UnifiedToastUntil) or 0
if toastTxt ~= "" and nowU < toastUntil and (toastUntil - nowU) <= 3.5 then
nextTxt = toastTxt
nextCol = getgenv()._UnifiedToastColor or Color3.fromRGB(250, 204, 21)
elseif inActiveCombatOrLootU then
if inPostLootSettleU and not getgenv()._IsLootingChests and not getgenv()._InBossCombat then
nextTxt = string.format("🎁 Item đã nhận • Đợi lưu %.1fs", math.max(0.1, 2.0 - (nowU - lastChestFloorU)))
nextCol = Color3.fromRGB(253, 224, 71)
else
nextTxt, nextCol = getHopCountdownState()
end
else
local pillTxt = tostring(getgenv()._JoinStatusPillText or "")
if pillTxt ~= "" and (pillAgeU <= 5.0 or isTpLockedU or isSniperLiveU) then
nextTxt = pillTxt
nextCol = Color3.fromRGB(254, 240, 138)
else
nextTxt, nextCol = getHopCountdownState()
end
end
if nextTxt and nextTxt ~= lastStatusTxt then
lastStatusTxt = nextTxt
statusLbl.Text = nextTxt
end
if nextCol and nextCol ~= lastStatusCol then
lastStatusCol = nextCol
statusLbl.TextColor3 = nextCol
end
end
getgenv()._UpdateUnifiedStatusLine = updateUnifiedStatusLine
local lastMatRaw = nil
local lastMatDecodeTick = 0
local matDebouncePending = false
local function readMaterialsTable(force)
local playerObj = game.Players.LocalPlayer
local ps = playerObj and playerObj:FindFirstChild("PlayerStats")
local matObj = (ps and ps:FindFirstChild("Material")) or (ps and ps:FindFirstChild("Materials")) or (playerObj and playerObj:FindFirstChild("Materials"))
if not matObj then return nil, false end
if matObj:IsA("StringValue") then
local raw = matObj.Value or ""
if not force and raw == lastMatRaw then return nil, false end
local nowMat = tick()
if not force and (nowMat - lastMatDecodeTick) < 2.0 then return nil, false end
lastMatRaw = raw
lastMatDecodeTick = nowMat
local mats = {}
if raw ~= "" then
pcall(function()
local decoded = HttpService:JSONDecode(raw)
if type(decoded) == "table" then mats = decoded end
end)
end
return mats, true
elseif matObj:IsA("Folder") or matObj:IsA("Configuration") then
local mats = {}
for _, ch in ipairs(matObj:GetChildren()) do
mats[ch.Name] = tonumber(ch.Value) or 0
end
return mats, true
end
return nil, false
end
local function refreshBerusItemPanel(force)
pcall(refreshChestLootCounters, false)
local mats, changed = readMaterialsTable(force)
if not changed or not mats then return end
for _, def in ipairs(trackedDefs) do
local total = 0
for _, k in ipairs(def.keys) do
local v = tonumber(mats[k]) or 0
if v > total then total = v end
end
local lbl = countLabels[def.id]
if lbl then
local nextTxt = "x" .. formatBerusCompactNum(total)
if lbl.Text ~= nextTxt then lbl.Text = nextTxt end
end
end
end
getgenv().RefreshBerusItemPanel = refreshBerusItemPanel
pcall(refreshBerusItemPanel, true)
local uisToggle = game:GetService("UserInputService")
local safeAccToggle = "unknown"
if ApiClient and type(ApiClient._GetHydraAccountInfo) == "function" then
local okSnT, snT = pcall(ApiClient._GetHydraAccountInfo, ApiClient)
if okSnT and type(snT) == "string" and snT ~= "" then
safeAccToggle = snT
end
elseif lp and type(lp.Name) == "string" and lp.Name ~= "" then
local sanT = lp.Name:lower():gsub("[^a-z0-9_%-]", "_")
if sanT ~= "" then safeAccToggle = sanT end
end
local toggleStatePath = "TestHubSaveKingLegacy/HudToggleState_" .. safeAccToggle .. ".json"
local initHidden, initToggleX, initToggleY = false, nil, nil
if safeIsFile(toggleStatePath) then
local okRT, rawT = pcall(safeReadFile, toggleStatePath)
if okRT and type(rawT) == "string" and #rawT >= 2 then
local okDT, decT = pcall(HttpService.JSONDecode, HttpService, rawT)
if okDT and type(decT) == "table" then
initHidden = (decT.hidden == true)
if tonumber(decT.x) ~= nil and tonumber(decT.y) ~= nil then
initToggleX = math.floor(tonumber(decT.x))
initToggleY = math.floor(tonumber(decT.y))
end
end
end
end
local function saveHudToggleState(isHidden, posX, posY)
pcall(function()
safeMakeFolder("TestHubSaveKingLegacy")
safeWriteFile(toggleStatePath, HttpService:JSONEncode({
hidden = (isHidden == true),
x = tonumber(posX),
y = tonumber(posY)
}))
end)
end
local function clampTogglePos(px, py)
local camT = workspace.CurrentCamera
local vpT = camT and camT.ViewportSize
local vpX = (vpT and vpT.X and vpT.X > 100) and vpT.X or 1280
local vpY = (vpT and vpT.Y and vpT.Y > 100) and vpT.Y or 720
return math.clamp(math.floor(px + 0.5), 4, math.max(4, math.floor(vpX) - 48)),
math.clamp(math.floor(py + 0.5), 4, math.max(4, math.floor(vpY) - 48))
end
local startToggleX, startToggleY = 414, 12
if initToggleX ~= nil and initToggleY ~= nil then
startToggleX, startToggleY = clampTogglePos(initToggleX, initToggleY)
end
local toggleBtn = Instance.new("Frame")
toggleBtn.Name = "PixelToggleBtn"
toggleBtn.Size = UDim2.new(0, 44, 0, 44)
toggleBtn.Position = UDim2.new(0, startToggleX, 0, startToggleY)
toggleBtn.BackgroundTransparency = 1
toggleBtn.BorderSizePixel = 0
toggleBtn.Active = true
toggleBtn.ZIndex = 10
toggleBtn.Parent = unifiedGui
getgenv()._HubToggleButton = toggleBtn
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
local function setHudCardVisible(visible, persist)
local isVis = (visible == true)
card.Visible = isVis
getgenv()._HudCardHidden = not isVis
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
if not isVis then
for _, metaT in pairs(chestTileMeta) do
if metaT.pulsing then
metaT.pulsing = false
for ei = 1, #metaT.edgeFrames do
local ef = metaT.edgeFrames[ei]
if ef and ef.Parent then ef.BackgroundColor3 = metaT.borderCol end
end
end
end
end
if persist == true then
saveHudToggleState(not isVis, toggleBtn.Position.X.Offset, toggleBtn.Position.Y.Offset)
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
local draggingToggle = false
local dragMovedToggle = false
local dragInputToggle = nil
local dragStartToggle = nil
local startPosToggle = nil
local hoveringToggle = false
hitBtn.MouseEnter:Connect(function()
hoveringToggle = true
if not draggingToggle then
btnBg.BackgroundColor3 = BTN_BG_HOVER
end
end)
hitBtn.MouseLeave:Connect(function()
hoveringToggle = false
if not draggingToggle then
btnBg.BackgroundColor3 = BTN_BG_IDLE
end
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
trackConnection("PixelToggleDragMove", uisToggle.InputChanged:Connect(function(input)
if not draggingToggle then return end
if not (unifiedGui and unifiedGui.Parent) then
draggingToggle = false
dragInputToggle = nil
return
end
if input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInputToggle then
local delta = input.Position - dragStartToggle
if delta.Magnitude >= 6 then
dragMovedToggle = true
local nx, ny = clampTogglePos(startPosToggle.X.Offset + delta.X, startPosToggle.Y.Offset + delta.Y)
toggleBtn.Position = UDim2.new(0, nx, 0, ny)
end
end
end))
trackConnection("PixelToggleDragEnd", uisToggle.InputEnded:Connect(function(input)
if not draggingToggle then return end
if not (unifiedGui and unifiedGui.Parent) then
draggingToggle = false
dragInputToggle = nil
return
end
if input == dragInputToggle or (dragInputToggle and dragInputToggle.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then
draggingToggle = false
dragInputToggle = nil
btnBg.BackgroundColor3 = hoveringToggle and BTN_BG_HOVER or BTN_BG_IDLE
if not dragMovedToggle then
setHudCardVisible(not card.Visible, true)
else
saveHudToggleState(not card.Visible, toggleBtn.Position.X.Offset, toggleBtn.Position.Y.Offset)
end
end
end))
setHudCardVisible(not initHidden, false)
getgenv().ToggleUnifiedHud = function(forceVisible)
local nextV = (type(forceVisible) == "boolean") and forceVisible or (not card.Visible)
setHudCardVisible(nextV, true)
return card.Visible
end
task.spawn(function()
local phase = 0
local pulseTickIdx = 0
local PULSE_WHITE = Color3.fromRGB(255, 255, 255)
local PULSE_GOLD = Color3.fromRGB(250, 204, 21)
while getgenv()._TestHubBootGen == _myBootGen and unifiedGui and unifiedGui.Parent do
if unifiedGui.Enabled and card.Visible then
phase = (phase + 0.08) % 1.0
pulseTickIdx = pulseTickIdx + 1
local offX = (phase * 2.0) - 1.0
for i = 1, #borderGrads do
local bgItem = borderGrads[i]
if bgItem and bgItem.grad and bgItem.grad.Parent then
bgItem.grad.Offset = Vector2.new(offX, 0)
end
end
for bi = 1, #btnBorderPieces do
local bpItem = btnBorderPieces[bi]
if bpItem and bpItem.grad and bpItem.grad.Parent and bpItem.grad.Enabled then
bpItem.grad.Offset = Vector2.new(offX, 0)
end
end
local pulseInfo = getgenv()._LastChestTilePulse
local nowPulseT = tick()
local activePulseBoss = (type(pulseInfo) == "table" and (nowPulseT - (tonumber(pulseInfo.t) or 0)) <= 0.85) and pulseInfo.bossType or nil
local flashCol = ((pulseTickIdx % 2) == 0) and PULSE_WHITE or PULSE_GOLD
for bKeyT, metaT in pairs(chestTileMeta) do
if activePulseBoss == bKeyT then
metaT.pulsing = true
for ei = 1, #metaT.edgeFrames do
local ef = metaT.edgeFrames[ei]
if ef and ef.Parent then ef.BackgroundColor3 = flashCol end
end
elseif metaT.pulsing then
metaT.pulsing = false
for ei = 1, #metaT.edgeFrames do
local ef = metaT.edgeFrames[ei]
if ef and ef.Parent then ef.BackgroundColor3 = metaT.borderCol end
end
end
end
end
task.wait(0.10)
end
end)
task.spawn(function()
local rep = ReplicatedStorage
local COLOR_HYDRA = Color3.fromRGB(52, 211, 153)
local COLOR_SK = Color3.fromRGB(250, 204, 21)
local COLOR_BOSS_LIVE = Color3.fromRGB(74, 222, 128)
local COLOR_BOSS_CHECK = Color3.fromRGB(251, 146, 60)
local COLOR_BOSS_GONE = Color3.fromRGB(168, 162, 158)
local boundMatObj = nil
local lastMatPollTick = 0
local function tryBindMaterial()
local playerObj = game.Players.LocalPlayer
local ps = playerObj and playerObj:FindFirstChild("PlayerStats")
local matObj = (ps and ps:FindFirstChild("Material")) or (ps and ps:FindFirstChild("Materials"))
if matObj and matObj ~= boundMatObj and matObj:IsA("StringValue") then
boundMatObj = matObj
trackConnection("BerusItemMatChanged", matObj:GetPropertyChangedSignal("Value"):Connect(function()
if matDebouncePending then return end
local elapsedM = tick() - lastMatDecodeTick
if elapsedM >= 2.0 then
pcall(refreshBerusItemPanel, false)
else
matDebouncePending = true
task.delay(2.0 - elapsedM + 0.05, function()
matDebouncePending = false
if getgenv()._TestHubBootGen == _myBootGen then
pcall(refreshBerusItemPanel, false)
end
end)
end
end))
end
end
while getgenv()._TestHubBootGen == _myBootGen and unifiedGui and unifiedGui.Parent do
pcall(function()
local showBar = (getgenv().AutoUpdateUI ~= false)
if unifiedGui.Enabled ~= showBar then unifiedGui.Enabled = showBar end
if unifiedGui.DisplayOrder < 140 then unifiedGui.DisplayOrder = 140 end
if not showBar then return end
local pg = player and player:FindFirstChild("PlayerGui")
local starter = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("StarterFrame")
local pose = starter and starter:FindFirstChild("LegacyPoseFrame")
local seaName = getSeaPose()
if pose and pose.Visible then pose.Visible = false end
if seaName == "SecondSea" then
local attrSm = rep:GetAttribute("SeaMonsterSpawnText")
local rawSm = ""
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
rawSm = getgenv()._ReadSafeSeaMonsterTimerText() or ""
elseif type(attrSm) == "string" and attrSm ~= "" then
rawSm = attrSm
end
local cleanSm = tostring(rawSm):gsub("^%[.-%]%s*", "")
local smSecBar = (type(parseValidCountdownSeconds) == "function" and parseValidCountdownSeconds(cleanSm)) or nil
local isHydra = detectIsHydraInServer(rawSm, smSecBar)
local tagSm = isHydra and "[HYDRA] " or "[SK] "
local isSmUnlBar = (type(isUnleashedTimerText) == "function" and isUnleashedTimerText(cleanSm)) or false
local needSmChestBar = isSmUnlBar or (getgenv()._IsLootingChests == true)
local smPBar = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(not needSmChestBar, true)) or {
hasAlive = false, hasDead = false, hasAnySmChest = false, smTotalChests = 0, smLootedChests = 0, smUnopenedChests = 0
}
if smPBar.hasAlive and type(smPBar.aliveType) == "string" then
tagSm = (smPBar.aliveType == "Hydra") and "[HYDRA] " or "[SK] "
elseif smPBar.hasDead and type(smPBar.deadType) == "string" then
tagSm = (smPBar.deadType == "Hydra") and "[HYDRA] " or "[SK] "
end
local smClearedBar = isSmUnlBar and ((type(isSeaMonsterClearedInServer) == "function" and isSeaMonsterClearedInServer()) or false) or false
local nextSkText, nextSkColor
if smPBar.hasAlive then
nextSkText = tagSm .. "ALIVE"
nextSkColor = COLOR_BOSS_LIVE
elseif needSmChestBar and (smPBar.smUnopenedChests or 0) > 0 then
local dispFnBar = getgenv()._GetBossChestDisplayCounts
if (smPBar.hdUnopened or 0) > 0 then
local dl, dt
if type(dispFnBar) == "function" then dl, dt = dispFnBar("Hydra", smPBar) else dl, dt = smPBar.hdLooted or 0, smPBar.hdTotal or 0 end
nextSkText = string.format("[HYDRA] Rương %d/%d", dl, dt)
elseif (smPBar.skUnopened or 0) > 0 then
local dl, dt
if type(dispFnBar) == "function" then dl, dt = dispFnBar("Sea King", smPBar) else dl, dt = smPBar.skLooted or 0, smPBar.skTotal or 0 end
nextSkText = string.format("[SK] Rương %d/%d", dl, dt)
else
local dl, dt
if type(dispFnBar) == "function" then dl, dt = dispFnBar(nil, smPBar) else dl, dt = smPBar.smLootedChests or 0, smPBar.smTotalChests or 0 end
nextSkText = string.format("%sRương %d/%d", tagSm, dl, dt)
end
nextSkColor = COLOR_BOSS_CHECK
elseif isSmUnlBar and (smPBar.hasDead or (smClearedBar and (smPBar.hasAnySmChest or getgenv()._SmWasPresentInServer == true or getgenv()._SmLootedCycle == true))) then
nextSkText = (getgenv()._SmLootedCycle == true) and (tagSm .. "Đã hạ (+65p)") or (tagSm .. "Đã hạ")
nextSkColor = COLOR_BOSS_GONE
elseif isSmUnlBar and smClearedBar then
nextSkText = tagSm .. "Trống"
nextSkColor = COLOR_BOSS_GONE
elseif isSmUnlBar then
local isImminentWaitBar = (getgenv()._LastImminentBossTick ~= nil and (tick() - getgenv()._LastImminentBossTick) < 10.0)
if isImminentWaitBar then
nextSkText = tagSm .. "Chờ Boss..."
else
local isPostKillBar = (getgenv()._SmWasPresentInServer == true) and (getgenv()._LastSmKilledTick ~= nil or getgenv()._LastSmModelRemovedTick ~= nil)
local hasIslBar = hasActiveSeaBossIsland()
local limBar = isPostKillBar and (hasIslBar and 5 or 3) or 5
local startBar = isPostKillBar and (getgenv()._LastSmKilledTick or getgenv()._LastSmModelRemovedTick) or (getgenv()._UnleashedAmbushStartTick or getgenv()._ServerEntryTick or tick())
local remBar = math.max(1, math.min(limBar, math.ceil(limBar - (tick() - startBar))))
nextSkText = string.format("%sQuét %ds", tagSm, remBar)
end
nextSkColor = COLOR_BOSS_CHECK
elseif cleanSm == "" then
nextSkText = "[BOSS] Quét..."
nextSkColor = COLOR_BOSS_GONE
else
if smSecBar ~= nil and smSecBar > 0 then
local sIntB = math.floor(smSecBar)
local hB = math.floor(sIntB / 3600)
local mB = math.floor((sIntB % 3600) / 60)
local scB = sIntB % 60
nextSkText = (hB > 0) and string.format("%s%02d:%02d:%02d", tagSm, hB, mB, scB) or string.format("%s%02d:%02d", tagSm, mB, scB)
else
nextSkText = tagSm .. cleanSm
end
nextSkColor = isHydra and COLOR_HYDRA or COLOR_SK
end
if skText.Text ~= nextSkText then skText.Text = nextSkText end
if skText.TextColor3 ~= nextSkColor then skText.TextColor3 = nextSkColor end
local nextHpTxt, nextHpCol, nextHpFrac
if smPBar.hasAlive then
local bLabelHp = (smPBar.aliveType == "Hydra") and "HYDRA" or "SEA KING"
local pctHp = tonumber(smPBar.aliveHpPct)
local curHpV = tonumber(smPBar.aliveHp)
local maxHpV = tonumber(smPBar.aliveMaxHp)
if pctHp ~= nil then
nextHpFrac = math.clamp(pctHp / 100, 0.02, 1.0)
if curHpV and maxHpV and maxHpV > 0 then
nextHpTxt = string.format("HP %s: %d%% (%s / %s)", bLabelHp, pctHp, formatHpShortHud(curHpV), formatHpShortHud(maxHpV))
else
nextHpTxt = string.format("HP %s: %d%% (ĐANG ĐÁNH)", bLabelHp, pctHp)
end
nextHpCol = (pctHp > 50 and Color3.fromRGB(34, 197, 94)) or (pctHp > 20 and Color3.fromRGB(250, 204, 21)) or Color3.fromRGB(239, 68, 68)
else
nextHpFrac = 1.0
nextHpTxt = string.format("HP %s: ĐANG SỐNG (LIVE)", bLabelHp)
nextHpCol = Color3.fromRGB(34, 197, 94)
end
elseif getgenv()._IsLootingChests == true then
nextHpFrac = 1.0
nextHpTxt = "RƯƠNG BOSS: ĐANG NHẶT RƯƠNG"
nextHpCol = Color3.fromRGB(251, 146, 60)
elseif needSmChestBar and (smPBar.smUnopenedChests or 0) > 0 then
local cBossHp = ((smPBar.hdUnopened or 0) > 0 and "HYDRA") or "SEA KING"
nextHpFrac = 1.0
nextHpTxt = string.format("RƯƠNG %s: CÒN %d RƯƠNG (NHẶT)", cBossHp, smPBar.smUnopenedChests)
nextHpCol = Color3.fromRGB(251, 146, 60)
else
local lastChestFloorHp = math.max(tonumber(getgenv()._LastChestRewardTick) or 0, tonumber(getgenv()._LastChestConfirmedTick) or 0)
local postLootSettleRem = (lastChestFloorHp > 0) and (2.0 - (tick() - lastChestFloorHp)) or 0
local curNormJobHp = (ApiClient and type(ApiClient.NormalizeJobId) == "function") and ApiClient:NormalizeJobId(game.JobId) or tostring(game.JobId or ""):lower()
if postLootSettleRem > 0 then
nextHpFrac = math.clamp(postLootSettleRem / 2.0, 0.05, 1.0)
nextHpTxt = string.format("ITEM ĐÃ NHẬN • ĐỢI LƯU %.1fs", postLootSettleRem)
nextHpCol = Color3.fromRGB(250, 204, 21)
elseif getgenv()._NeedPostBossEvacJob == curNormJobHp then
nextHpFrac = 0.0
nextHpTxt = "HP HD/SK: ĐÃ HẠ 0% • EVAC"
nextHpCol = Color3.fromRGB(251, 146, 60)
elseif isSmUnlBar and (smPBar.hasDead or smClearedBar) then
nextHpFrac = 0.0
nextHpTxt = "HP HD/SK: ĐÃ HẠ 0% • CHUẨN BỊ HOP"
nextHpCol = Color3.fromRGB(168, 162, 158)
else
nextHpFrac = 0.0
nextHpTxt = "HP HD/SK: CHỜ BOSS • SYNC 1:1"
nextHpCol = Color3.fromRGB(120, 113, 108)
end
end
if hpLbl.Text ~= nextHpTxt then hpLbl.Text = nextHpTxt end
if hpFill.BackgroundColor3 ~= nextHpCol then hpFill.BackgroundColor3 = nextHpCol end
local targetHpSz = UDim2.new(nextHpFrac, 0, 1, 0)
if hpFill.Size ~= targetHpSz then hpFill.Size = targetHpSz end
elseif seaName == "ThirdSea" then
local tsm = rep:GetAttribute("ThirdSeaMonsterSpawnText")
local rawT = (type(tsm) == "string" and tsm ~= "") and tsm or "Quét..."
rawT = tostring(rawT):gsub("^%[.-%]%s*", ""):gsub("^%s*(.-)%s*$", "%1")
local nextSea3Text = "[SEA3] " .. rawT
if skText.Text ~= nextSea3Text then skText.Text = nextSea3Text end
if skText.TextColor3 ~= COLOR_SK then skText.TextColor3 = COLOR_SK end
end
local rawJobBar = tostring(game.JobId or ""):gsub("%-", "")
local job6Bar = (#rawJobBar >= 6) and rawJobBar:sub(1, 6) or "------"
local pCntBar = #Players:GetPlayers()
local st5Bar = getgenv()._Boss5sSyncStats
local sync2Ok = (type(st5Bar) == "table" and (tonumber(st5Bar.lastTick) or 0) > 0 and (tick() - st5Bar.lastTick) <= 10)
local utcBadge = sync2Ok and "1:1✓" or ((ApiClient and ApiClient._ApiClockCalibrated == true) and "1:1✓" or "SYNC~")
local nextMetaText = string.format("#%s • %d/12 • %s", job6Bar, pCntBar, utcBadge)
if metaText.Text ~= nextMetaText then metaText.Text = nextMetaText end
local islSinkTag = " • ĐẢO: Chưa nổi"
if seaName == "SecondSea" then
local islSinkSecBar = nil
local islKindBar = nil
if type(getIslandInfo) == "function" then
local okIB, iTypeB, _, sTxtB = pcall(getIslandInfo)
if okIB and (iTypeB == "Hydra" or iTypeB == "Sea King") then
islKindBar = (iTypeB == "Hydra") and "HD" or "SK"
if type(sTxtB) == "string" and sTxtB ~= "Không xác định" then
local pSB = (type(parseValidCountdownSeconds) == "function") and parseValidCountdownSeconds(sTxtB) or nil
if pSB and pSB > 0 then islSinkSecBar = math.floor(pSB) end
end
end
end
if islSinkSecBar == nil and type(getgenv()._IslandSinkTickEdge) == "table" and ApiClient then
local edB = getgenv()._IslandSinkTickEdge
if edB.jobId == ApiClient:NormalizeJobId(game.JobId) and tonumber(edB.sec) and tonumber(edB.edgeClockMs) then
local elEd = math.max(0, (os.clock() * 1000 - tonumber(edB.edgeClockMs)) / 1000)
local estEd = math.floor(tonumber(edB.sec) - elEd + 0.5)
if estEd > 0 and estEd <= 600 then
islSinkSecBar = estEd
end
end
end
if islSinkSecBar == nil and type(getgenv()._HydraSinkTrackByJob) == "table" and ApiClient then
local hdTrBar = getgenv()._HydraSinkTrackByJob[ApiClient:NormalizeJobId(game.JobId)]
if type(hdTrBar) == "table" and hdTrBar.lastStatus == "floating" then
local nowMsBar = (type(ApiClient.GetNowEpochMs) == "function") and ApiClient:GetNowEpochMs() or math.floor(workspace:GetServerTimeNow() * 1000)
local sAtMsBar = tonumber(hdTrBar.sinkAtMs) or ((tonumber(hdTrBar.sinkAt) or 0) * 1000)
local remMsBar = sAtMsBar - nowMsBar
if remMsBar > 500 then
islSinkSecBar = math.floor(remMsBar / 1000 + 0.5)
islKindBar = islKindBar or "HD"
end
end
end
if islSinkSecBar ~= nil and islSinkSecBar > 0 then
islSinkTag = string.format(" • ĐẢO %s: %02d:%02d", islKindBar or "HD", math.floor(islSinkSecBar / 60), islSinkSecBar % 60)
elseif islKindBar ~= nil then
islSinkTag = string.format(" • ĐẢO %s: Đang nổi", islKindBar)
elseif type(hasActiveSeaBossIsland) == "function" and hasActiveSeaBossIsland() then
islSinkTag = " • ĐẢO: Đang nổi"
end
end
local nextSubLeft = "ITEMS" .. islSinkTag
if subLeft.Text ~= nextSubLeft then subLeft.Text = nextSubLeft end
updateUnifiedStatusLine()
pcall(refreshChestLootCounters, false)
local nowPoll = tick()
if (nowPoll - lastMatPollTick) >= ((boundMatObj and boundMatObj.Parent) and 15.0 or 3.0) then
lastMatPollTick = nowPoll
tryBindMaterial()
refreshBerusItemPanel(false)
end
end)
task.wait(0.5)
end
end)
end)
do
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local hubColorFile = "HubColor.json"
local textAndBorderColorFile = "TextAndBorderColor.json"
local savedHubColor = nil
local savedTextAndBorderColor = nil
local function saveColor(color, path)
local colorData = { r = color.R, g = color.G, b = color.B }
local jsonData = HttpService:JSONEncode(colorData)
safeWriteFile(path, jsonData)
end
local function loadColor(path, defaultColor)
if safeIsFile(path) then
local jsonData = safeReadFile(path)
if jsonData and jsonData ~= "" then
local ok, colorData = pcall(HttpService.JSONDecode, HttpService, jsonData)
if ok and type(colorData) == "table" and tonumber(colorData.r) and tonumber(colorData.g) and tonumber(colorData.b) then
return Color3.new(colorData.r, colorData.g, colorData.b)
end
end
end
return defaultColor
end
local function getSafeThemeHui()
if type(getSafeHUI) == "function" then
local ok, h = pcall(getSafeHUI)
if ok and h then return h end
end
if type(gethui) == "function" then
local ok, h = pcall(gethui)
if ok and h then return h end
end
return nil
end
local function applyHubColor(hubColor)
local hui = getSafeThemeHui()
if hui and hui:FindFirstChild("Orion") then
for _, i in pairs(hui:GetChildren()) do
if i.Name == "Orion" then
for _, v in pairs(i:GetDescendants()) do
if v.ClassName == "Frame" and v.BackgroundTransparency < 0.99 then
v.BackgroundColor3 = hubColor
end
end
end
end
end
end
local function applyTextAndBorderColor(color)
local hui = getSafeThemeHui()
if hui and hui:FindFirstChild("Orion") then
for _, i in pairs(hui:GetChildren()) do
if i.Name == "Orion" then
for _, v in pairs(i:GetDescendants()) do
if v.ClassName == "Frame" then
v.BorderColor3 = color
end
if v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("TextBox") then
v.TextColor3 = color
end
end
end
end
end
end
savedHubColor = loadColor(hubColorFile, Color3.fromRGB(5, 9, 7))
savedTextAndBorderColor = loadColor(textAndBorderColorFile, Color3.fromRGB(209, 250, 229))
local Anh_Gai_Alimi = {
"18273888587", "18275995451", "18277860491", "72316572273088"
}
local previousBackgroundId = nil
local function getRandomImageId()
local randomIndex = math.random(1, #Anh_Gai_Alimi)
return Anh_Gai_Alimi[randomIndex]
end
local function applyHubBackground(imageInput)
pcall(function()
local imgStr = tostring(imageInput or "")
if imgStr == "" then
imgStr = getBerusSamaAsset()
end
if imgStr == "" then return end
local resolvedUri = (imgStr:find("://") ~= nil) and imgStr or ("rbxassetid://" .. imgStr)
local containers = {}
if type(getSafeHUI) == "function" then
local h = getSafeHUI()
if h then table.insert(containers, h) end
elseif type(gethui) == "function" then
local h = gethui()
if h then table.insert(containers, h) end
end
local cg = game:GetService("CoreGui")
if cg then table.insert(containers, cg) end
for _, cont in ipairs(containers) do
for _, gui in ipairs(cont:GetChildren()) do
if gui.Name == "Orion" and gui:IsA("ScreenGui") then
local largestFrame = nil
local maxSize = 0
for _, frame in ipairs(gui:GetChildren()) do
if frame:IsA("Frame") and frame.Size.Y.Scale == 0 and (frame.AbsoluteSize.X >= 400 or frame.Size.X.Offset >= 400) then
local frameSize = frame.AbsoluteSize.X * frame.AbsoluteSize.Y
if frameSize >= maxSize then
maxSize = frameSize
largestFrame = frame
end
end
end
if not largestFrame then
for _, frame in ipairs(gui:GetDescendants()) do
if frame:IsA("Frame") and frame.BackgroundTransparency < 1 then
local frameSize = frame.AbsoluteSize.X * frame.AbsoluteSize.Y
if frameSize > maxSize then
maxSize = frameSize
largestFrame = frame
end
end
end
end
if largestFrame then
local existingBg = largestFrame:FindFirstChild("HubBackground")
if existingBg and existingBg:IsA("ImageLabel") and existingBg.Image == resolvedUri then
local targetTr = Settings.alime or 0.62
if existingBg.ImageTransparency ~= targetTr then
existingBg.ImageTransparency = targetTr
end
else
if existingBg then
previousBackgroundId = existingBg.Image
existingBg:Destroy()
end
local background = Instance.new("ImageLabel")
background.Name = "HubBackground"
background.Size = UDim2.new(1, 0, 1, 0)
background.Position = UDim2.new(0, 0, 0, 0)
background.Image = resolvedUri
background.BackgroundTransparency = 1
background.ImageTransparency = Settings.alime or 0.62
background.ScaleType = Enum.ScaleType.Crop
background.ZIndex = 0
background.Parent = largestFrame
local bgCorner = Instance.new("UICorner")
bgCorner.CornerRadius = UDim.new(0, 8)
bgCorner.Parent = background
end
end
end
end
end
end)
end
getgenv()._ApplyHubBackground = applyHubBackground
local function resetBackground()
local hui = getSafeThemeHui()
if hui and hui:FindFirstChild("Orion") then
for _, gui in pairs(hui:GetChildren()) do
if gui.Name == "Orion" then
for _, frame in pairs(gui:GetDescendants()) do
if frame:IsA("Frame") then
if frame:FindFirstChild("HubBackground") then
frame:FindFirstChild("HubBackground"):Destroy()
end
end
end
end
end
end
end
local function toggleBackground(isOn)
if isOn then
local berusUri = getBerusSamaAsset()
if berusUri ~= "" then
applyHubBackground(berusUri)
else
applyHubBackground(getRandomImageId())
end
else
resetBackground()
end
end
local themeBooting = true
hubTab:AddToggle({
Name = "Bật/Tắt Hình Nền",
Default = Settings.giaodien,
Callback = function(isOn)
if themeBooting then return end
Settings.giaodien = isOn
toggleBackground(isOn)
SaveSettings()
end
})
local function applyHubTransparency(transparency)
local hui = getSafeThemeHui()
if hui and hui:FindFirstChild("Orion") then
for _, gui in pairs(hui:GetChildren()) do
if gui.Name == "Orion" then
for _, frame in pairs(gui:GetDescendants()) do
if frame:IsA("Frame") and frame.BackgroundTransparency < 0.99 then
if frame.BackgroundTransparency ~= transparency then
frame.BackgroundTransparency = transparency
end
end
end
end
end
end
end
local function applyBackgroundTransparency(transparency)
local hui = getSafeThemeHui()
if hui and hui:FindFirstChild("Orion") then
for _, gui in pairs(hui:GetChildren()) do
if gui.Name == "Orion" then
for _, frame in pairs(gui:GetDescendants()) do
if frame:IsA("Frame") then
if frame:FindFirstChild("HubBackground") then
local hubBackground = frame.HubBackground
if hubBackground.ImageTransparency ~= transparency then
hubBackground.ImageTransparency = transparency
end
end
end
end
end
end
end
end
hubTab:AddSlider({
Name = "Độ Trong Suốt Hub",
Min = 0.0,
Max = 0.98,
Default = Settings.hub,
Increment = 0.1,
Callback = function(value)
if themeBooting then return end
Settings.hub = value
SaveSettings()
applyHubTransparency(value)
end
})
hubTab:AddSlider({
Name = "Độ Rõ Hình Nền",
Min = 0.1,
Max = 0.98,
Default = Settings.alime,
Increment = 0.1,
Callback = function(value)
if themeBooting then return end
Settings.alime = value
SaveSettings()
applyBackgroundTransparency(value)
end
})
hubTab:AddColorpicker({
Name = "Đổi Màu Hub",
Default = savedHubColor,
Callback = function(Value)
if themeBooting then return end
savedHubColor = Value
saveColor(Value, hubColorFile)
applyHubColor(savedHubColor)
end
})
hubTab:AddColorpicker({
Name = "Đổi Màu Chữ",
Default = savedTextAndBorderColor,
Callback = function(Value)
if themeBooting then return end
savedTextAndBorderColor = Value
saveColor(Value, textAndBorderColorFile)
applyTextAndBorderColor(savedTextAndBorderColor)
end
})
themeBooting = false
getgenv()._ApplyOrionThemeOnce = function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
pcall(function()
if Settings.giaodien then
toggleBackground(true)
end
applyBackgroundTransparency(Settings.alime)
applyHubTransparency(Settings.hub)
end)
end
if game.CoreGui:FindFirstChild("TestHubLabelV2") then
game.CoreGui.TestHubLabelV2:Destroy()
end
hubTab:AddSection({
Name = "Cre: Potato"
})
hubTab:AddSection({
Name = "berus sama | King Legacy"
})
end
do
local HttpService = game:GetService("HttpService")
local serverName = game.JobId == "" and "Private Server" or tostring(game.JobId)
local Webhook_HydraChest = ""
local Webhook_URLshop = {}
if Settings.Webhook_URL2 and Settings.Webhook_URL2 ~= "" then
table.insert(Webhook_URLshop, Settings.Webhook_URL2)
end
local function checkChests()
local foundChests = {}
local chestEntries = {}
local primaryBoss = nil
pcall(function()
local rawList = (type(getSeaBossChests) == "function" and getSeaBossChests(false)) or {}
if #rawList == 0 then return end
if #rawList > 1 and type(getgenv()._SortSeaBossChests) == "function" then
getgenv()._SortSeaBossChests(rawList, nil)
end
for _, chest in ipairs(rawList) do
if type(getgenv()._IsChestAlreadyLooted) == "function" and getgenv()._IsChestAlreadyLooted(chest, true) then
continue
end
if type(getgenv()._IsChestVisuallyOpened) == "function" and getgenv()._IsChestVisuallyOpened(chest) then
continue
end
local bTypeWh = (type(getgenv()._IdentifyChestBossType) == "function" and getgenv()._IdentifyChestBossType(chest, nil, nil)) or "Sea King"
local bPrioWh = (bTypeWh == "Hydra" and 1) or (bTypeWh == "Sea King" and 2) or 3
local tierNumWh, tierTagWh, tierNameWh = 0, "", tostring(chest.Name or "")
if type(getgenv()._IdentifyChestTier) == "function" then
tierNumWh, tierTagWh, tierNameWh = getgenv()._IdentifyChestTier(chest)
end
if type(tierNumWh) ~= "number" or tierNumWh ~= tierNumWh then tierNumWh = 0 end
local labelWh = (tierTagWh ~= "") and string.format("[%s] %s (%s)", bTypeWh, tierTagWh, tierNameWh) or string.format("[%s] %s", bTypeWh, tierNameWh)
chestEntries[#chestEntries + 1] = { prio = bPrioWh, tier = tierNumWh, text = labelWh, boss = bTypeWh }
end
end)
if #chestEntries > 1 then
table.sort(chestEntries, function(a, b)
if a.prio ~= b.prio then return a.prio < b.prio end
if a.tier ~= b.tier then return a.tier > b.tier end
return a.text < b.text
end)
end
for i = 1, #chestEntries do
if i == 1 then primaryBoss = chestEntries[1].boss end
foundChests[i] = chestEntries[i].text
end
getgenv()._LastWebhookChestBoss = primaryBoss
return foundChests
end
local function getPlayerData()
local targetItems, targetFruits = {}, {}
pcall(function()
local materialData = game:GetService("Players").LocalPlayer.PlayerStats.Material.Value
if type(materialData) == "string" then
materialData = HttpService:JSONDecode(materialData)
end
for item, amount in pairs(materialData) do
if (item == "Sea King's Fin" or item == "Hydra's Tail" or item == "Sea's Wraith" or item == "Sea King's Blood" or item == "Fortune Tales" or item == "Copper Key") and tonumber(amount) and tonumber(amount) > 0 then
table.insert(targetItems, "- " .. item .. " x" .. amount)
end
end
end)
pcall(function()
local fruitData = game:GetService("Players").LocalPlayer.PlayerStats.FruitStore.Value
if type(fruitData) == "string" then
fruitData = HttpService:JSONDecode(fruitData)
end
for fruit, amount in pairs(fruitData) do
if (fruit == "DoughFruit" or fruit == "DragonFruit" or fruit == "PhoenixFruit" or fruit == "ToyFruit" or fruit == "GateFruit") and tonumber(amount) and tonumber(amount) > 0 then
table.insert(targetFruits, "- " .. fruit .. " x" .. amount)
end
end
end)
return targetItems, targetFruits
end
local function getSafePlayerStats()
local ps = game.Players.LocalPlayer:FindFirstChild("PlayerStats")
local b = (ps and ps:FindFirstChild("beli") and ps.beli.Value) or 0
local g = (ps and ps:FindFirstChild("Gem") and ps.Gem.Value) or 0
local l = (ps and ps:FindFirstChild("lvl") and ps.lvl.Value) or 0
return b, g, l
end
local initialBeli1, initialGem1, lv = getSafePlayerStats()
local function sendChestAlertWebhook(webhookURL, includeItemsAndFruits, preScannedChests)
local chests = preScannedChests or checkChests()
if #chests == 0 or type(webhookURL) ~= "string" or not webhookURL:match("^https?://") then return end
local islandType, gateNumber, sinkTime = getIslandInfo()
if islandType == "Không xác định" and type(getgenv()._LastWebhookChestBoss) == "string" and getgenv()._LastWebhookChestBoss ~= "" then
islandType = getgenv()._LastWebhookChestBoss
end
local execName = executor or "Unknown"
local chestBody = table.concat(chests, "\n")
local maxInnerLen = 1004
if #chestBody > maxInnerLen then
chestBody = chestBody:sub(1, maxInnerLen - 3) .. "..."
end
local formattedChests = "```" .. chestBody .. "```"
local playerCount1 = game.Players.NumPlayers
local maxPlayer = game.Players.MaxPlayers or "??"
local currentServerName = (game.JobId == "" and "Private Server" or tostring(game.JobId))
local fields = {
{
["name"] = "```Đảo : "..islandType.." | Chìm Sau : "..sinkTime.." | "..playerCount1.."/"..maxPlayer.." | "..currentServerName.."```",
["value"] = formattedChests,
["inline"] = false
}
}
if islandType == "Sea King" and gateNumber ~= "Không xác định" then
table.insert(fields, 2, {
["name"] = "Cổng",
["value"] = "```" .. tostring(gateNumber) .. "```",
["inline"] = true
})
end
if includeItemsAndFruits then
local items, fruits = getPlayerData()
local valParts = {}
if #items > 0 then
valParts[#valParts + 1] = "🛠️ **Items:**\n" .. table.concat(items, "\n")
end
if #fruits > 0 then
valParts[#valParts + 1] = "🍏 **Fruits:**\n" .. table.concat(fruits, "\n")
end
local invValue = (#valParts > 0) and table.concat(valParts, "\n\n") or "—"
if #invValue > 1010 then
invValue = invValue:sub(1, 1007) .. "..."
end
local curBeli, curGem, curLv = getSafePlayerStats()
table.insert(fields, {
["name"] = "```Beli: "..formatNumber(curBeli).." | Gem: "..formatNumber(curGem).." | Lvl: "..formatNumber(curLv).."```",
["value"] = invValue,
["inline"] = false
})
end
local okEnc, payload = pcall(HttpService.JSONEncode, HttpService, {
["content"] = "",
["embeds"] = {{
["author"] = {
["name"] = game.Players.LocalPlayer.Name .. " | Executor: " .. execName,
["icon"] = ""
},
["type"] = "rich",
["color"] = tonumber(0xff0000),
["fields"] = fields,
["footer"] = {
["text"] = "TestHub | Thông báo tự động",
["icon_url"] = "https://i.imgur.com/gtePhRZ.jpeg"
},
["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S.000Z", ApiClient:GetNowEpoch())
}}
})
if not okEnc then return end
if httprequest then
pcall(function()
httprequest({
Url = webhookURL,
Method = 'POST',
Headers = { ['Content-Type'] = 'application/json' },
Body = payload
})
end)
end
end
local lastSent = false
if Settings.enableChestWebhook == true and #Webhook_URLshop > 0 then
task.spawn(function()
local emptyTicksWh = 0
local lastJidWh = tostring(game.JobId or "")
while getgenv()._TestHubBootGen == _myBootGen do
task.wait(6.0)
local curJidWh = tostring(game.JobId or "")
if curJidWh ~= lastJidWh then
lastJidWh = curJidWh
lastSent = false
emptyTicksWh = 0
end
if getgenv()._InBossCombat then
continue
end
local chests = checkChests()
if #chests > 0 then
emptyTicksWh = 0
local chestSigWh = curJidWh .. "|" .. table.concat(chests, ",")
if not lastSent and getgenv()._WebhookChestSentSig ~= chestSigWh then
local islandType = getIslandInfo()
for _, url in ipairs(Webhook_URLshop) do
local targetUrl = url
task.spawn(function() pcall(sendChestAlertWebhook, targetUrl, true, chests) end)
end
if islandType == "Hydra" and Webhook_HydraChest ~= "" then
task.spawn(function() pcall(sendChestAlertWebhook, Webhook_HydraChest, false, chests) end)
end
lastSent = true
getgenv()._WebhookChestSentSig = chestSigWh
end
else
emptyTicksWh = emptyTicksWh + 1
if emptyTicksWh >= 2 then
lastSent = false
getgenv()._WebhookChestSentSig = nil
end
end
end
end)
end
end
task.spawn(function()
if Settings.enableChestWebhook ~= true then return end
local Webhook_SpawnInfo = (Settings.Webhook_URL2 and Settings.Webhook_URL2 ~= "") and Settings.Webhook_URL2 or ""
if type(Webhook_SpawnInfo) ~= "string" or not Webhook_SpawnInfo:match("^https?://") then return end
local tWhStart = tick()
local smTxtWh = nil
while getgenv()._TestHubBootGen == _myBootGen and (tick() - tWhStart) < 6.0 do
if type(getgenv()._ReadSafeSeaMonsterTimerText) == "function" then
smTxtWh = getgenv()._ReadSafeSeaMonsterTimerText()
end
if smTxtWh ~= nil and smTxtWh ~= "" then
break
end
task.wait(0.2)
end
if getgenv()._TestHubBootGen ~= _myBootGen then return end
local cleanSmWh = (type(smTxtWh) == "string" and smTxtWh ~= "") and smTxtWh:gsub("^%[.-%]%s*", ""):gsub("^%s*(.-)%s*$", "%1") or ""
local smSecWh = (cleanSmWh ~= "" and type(parseValidCountdownSeconds) == "function" and parseValidCountdownSeconds(cleanSmWh)) or nil
local hasHydra = detectIsHydraInServer(smTxtWh, smSecWh)
local skTime = nil
local smPWh = (type(getgenv()._ProbeSeaMonsterState) == "function" and getgenv()._ProbeSeaMonsterState(true, true)) or nil
if smPWh and smPWh.hasAlive == true and smPWh.aliveType == "Hydra" then
hasHydra = true
skTime = "ALIVE"
elseif cleanSmWh ~= "" and cleanSmWh ~= "00:00:00" and cleanSmWh ~= "00:00" and (not isUnleashedTimerText(cleanSmWh)) and hasHydra and smSecWh ~= nil then
skTime = cleanSmWh
end
local currentServerName = (game.JobId == "" and "Private Server" or tostring(game.JobId))
if not skTime then return end
local skStateWh = (skTime == "ALIVE") and "ALIVE" or "CD"
local spawnWhKey = currentServerName .. "|" .. skStateWh
if getgenv()._WebhookSpawnSentKey == spawnWhKey then return end
getgenv()._WebhookSpawnSentKey = spawnWhKey
local fields = {}
local playerCount2 = game.Players.NumPlayers
table.insert(fields, {
["name"] = "🌊 Hydra Spawn",
["value"] = "```Sau: "..skTime.." | Server: "..currentServerName.." | "..playerCount2.."/12```",
["inline"] = false
})
local okEnc2, payload = pcall(HttpService.JSONEncode, HttpService, {
["content"] = "",
["embeds"] = {{
["title"] = game.Players.LocalPlayer.Name .. " | Executor: " .. (executor or "Unknown"),
["color"] = tonumber(0xFFC0CB),
["fields"] = fields,
["footer"] = {
["text"] = "TestHub | Thông báo tự động",
["icon_url"] = "https://i.imgur.com/gtePhRZ.jpeg"
},
["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S.000Z", ApiClient:GetNowEpoch())
}}
})
if not okEnc2 then return end
if httprequest then
pcall(function()
httprequest({
Url = Webhook_SpawnInfo,
Method = 'POST',
Headers = { ['Content-Type'] = 'application/json' },
Body = payload
})
end)
end
end)
scanPlayerInventorySnapshot = function()
local player = game.Players.LocalPlayer
if not player then return nil end
local username = player.Name
local displayName = player.DisplayName or username
local userId = player.UserId or 0
local accountAge = player.AccountAge or 0
local ps = player:FindFirstChild("PlayerStats")
if not ps then
pcall(function() ps = player:WaitForChild("PlayerStats", 2) end)
end
local leaderstats = player:FindFirstChild("leaderstats")
local psHasCoreStats = (ps ~= nil) and ((ps:FindFirstChild("lvl") ~= nil or ps:FindFirstChild("Level") ~= nil) and (ps:FindFirstChild("beli") ~= nil))
if not leaderstats and not psHasCoreStats then
pcall(function() leaderstats = player:WaitForChild("leaderstats", 1) end)
end
local level = (ps and ps:FindFirstChild("lvl") and ps.lvl.Value)
or (ps and ps:FindFirstChild("Level") and ps.Level.Value)
or (leaderstats and leaderstats:FindFirstChild("Level") and leaderstats.Level.Value)
or 0
local beli = (ps and ps:FindFirstChild("beli") and ps.beli.Value)
or (leaderstats and leaderstats:FindFirstChild("Beli") and leaderstats.Beli.Value)
or 0
local gem = (ps and ps:FindFirstChild("Gem") and ps.Gem.Value)
or (leaderstats and leaderstats:FindFirstChild("Gem") and leaderstats.Gem.Value)
or 0
local melee = "None"
local allContainers = {player.Character, player:FindFirstChild("Backpack")}
for _, container in ipairs(allContainers) do
if container then
for _, tool in ipairs(container:GetChildren()) do
if tool:IsA("Tool") then
local tt = tostring(tool.ToolTip or "")
local tn = tostring(tool.Name or "")
if tt == "Combat" or tt == "Melee" or tt == "Fighting Style" or tt == "FightingStyle" then
melee = tn
break
elseif (not tn:lower():find("fruit", 1, true)) and (tn:find("Leg") or tn:find("Claw") or tn:find("Karate") or tn:find("Kung Fu") or tn:find("Cyborg") or tn:find("Electro") or tn:find("Style") or tn:find("Fist") or tn:find("Combat") or tn:find("Water") or tn:find("Dragon")) then
if tt ~= "Fruit Power" and tt ~= "DF" and tt ~= "Sword" and not tool:FindFirstChild("SwordClient") then
melee = tn
break
end
end
end
end
end
if melee ~= "None" then break end
end
if melee == "None" and ps then
local fsVal = ps:FindFirstChild("FightingStyle") or ps:FindFirstChild("Melee") or ps:FindFirstChild("Combat")
if fsVal and type(fsVal.Value) == "string" and fsVal.Value ~= "" and fsVal.Value ~= "None" then
melee = fsVal.Value
end
end
local fruitUsing = "None"
for _, container in ipairs(allContainers) do
if container then
for _, tool in ipairs(container:GetChildren()) do
if tool:IsA("Tool") and (tool.ToolTip == "Fruit Power" or tool.ToolTip == "DF") then
fruitUsing = tool.Name
break
end
end
end
if fruitUsing ~= "None" then break end
end
if fruitUsing == "None" and ps then
local dfVal = ps:FindFirstChild("DFName")
if dfVal and type(dfVal.Value) == "string" and dfVal.Value ~= "" and dfVal.Value ~= "None" then
fruitUsing = dfVal.Value
end
end
local swordUsing = "None"
local accessoryUsing = "None"
local raceName = "Unknown"
local statSword, statDefense, statDF, statMelee = 0, 0, 0, 0
if ps then
local swVal = ps:FindFirstChild("SwordName")
if swVal and type(swVal.Value) == "string" and swVal.Value ~= "" and swVal.Value ~= "None" then
swordUsing = swVal.Value
end
local acVal = ps:FindFirstChild("Accessory")
if acVal and type(acVal.Value) == "string" and acVal.Value ~= "" and acVal.Value ~= "None" then
accessoryUsing = acVal.Value
end
local raceObj = ps:FindFirstChild("RaceTbl")
if raceObj and raceObj:IsA("StringValue") and raceObj.Value ~= "" then
pcall(function()
local decodedRace = game:GetService("HttpService"):JSONDecode(raceObj.Value)
if type(decodedRace) == "table" and type(decodedRace.Race) == "string" and decodedRace.Race ~= "" then
raceName = decodedRace.Race
end
end)
end
if ps:FindFirstChild("sword") then statSword = tonumber(ps.sword.Value) or 0 end
if ps:FindFirstChild("Defense") then statDefense = tonumber(ps.Defense.Value) or 0 end
if ps:FindFirstChild("DF") then statDF = tonumber(ps.DF.Value) or 0 end
if ps:FindFirstChild("Melee") then statMelee = tonumber(ps.Melee.Value) or 0 end
end
local accessories = {}
local seenAcc = {}
local accFolder = player:FindFirstChild("Accessories") or player:FindFirstChild("Accessory")
if accFolder then
for _, acc in ipairs(accFolder:GetChildren()) do
local owned = true
if (acc:IsA("IntValue") or acc:IsA("NumberValue")) and acc.Value <= 0 then
owned = false
end
if owned and not seenAcc[acc.Name] then
seenAcc[acc.Name] = true
table.insert(accessories, acc.Name)
end
end
end
if accessoryUsing ~= "None" and not seenAcc[accessoryUsing] then
seenAcc[accessoryUsing] = true
table.insert(accessories, accessoryUsing)
end
if not accFolder and player.Character then
for _, child in ipairs(player.Character:GetChildren()) do
if child:IsA("Accessory") and not seenAcc[child.Name] then
seenAcc[child.Name] = true
table.insert(accessories, child.Name)
end
end
end
local swords = {}
local seenSwords = {}
local function addSwordName(rawName)
if type(rawName) ~= "string" or rawName == "" or rawName == "None" then return end
if not seenSwords[rawName] then
seenSwords[rawName] = true
table.insert(swords, rawName)
end
end
local invFolder = player:FindFirstChild("Inventory")
if invFolder then
for _, item in ipairs(invFolder:GetChildren()) do
local owned = true
if (item:IsA("IntValue") or item:IsA("NumberValue")) and item.Value <= 0 then
owned = false
end
if owned then
addSwordName(item.Name)
end
end
end
local swordFolder = player:FindFirstChild("Swords") or player:FindFirstChild("Sword")
if swordFolder then
for _, s in ipairs(swordFolder:GetChildren()) do
addSwordName(s.Name)
end
end
addSwordName(swordUsing)
for _, container in ipairs(allContainers) do
if container then
for _, tool in ipairs(container:GetChildren()) do
if tool:IsA("Tool") then
local isSw = (tool.ToolTip == "Sword" or tool:FindFirstChild("SwordClient") or tool:FindFirstChild("SwordServer") or tool:GetAttribute("IsWeapon") == true)
if not isSw and type(getgenv()._GetToolCategory) == "function" then
pcall(function()
if getgenv()._GetToolCategory(tool) == "SW" then isSw = true end
end)
end
if isSw then
addSwordName(tool.Name)
if swordUsing == "None" then
swordUsing = tool.Name
end
end
end
end
end
end
local storedFruits = {}
local fs = (ps and ps:FindFirstChild("FruitStore")) or (ps and ps:FindFirstChild("FruitStorage"))
if fs then
if fs:IsA("StringValue") and fs.Value ~= "" then
pcall(function()
local decoded = game:GetService("HttpService"):JSONDecode(fs.Value)
if type(decoded) == "table" then
for fName, fVal in pairs(decoded) do
local cnt = tonumber(fVal) or (fVal == true and 1 or 0)
if cnt > 0 then
storedFruits[tostring(fName)] = cnt
end
end
end
end)
elseif fs:IsA("Folder") or fs:IsA("Configuration") then
for _, fChild in ipairs(fs:GetChildren()) do
local cnt = (fChild:IsA("ValueBase") and tonumber(fChild.Value)) or 1
if cnt > 0 then
storedFruits[fChild.Name] = cnt
end
end
end
end
for _, fFolderName in ipairs({"Fruits", "fruitsbought"}) do
local fFolder = player:FindFirstChild(fFolderName)
if fFolder then
for _, fChild in ipairs(fFolder:GetChildren()) do
local cnt = 1
if fChild:IsA("BoolValue") then
cnt = fChild.Value and 1 or 0
elseif fChild:IsA("IntValue") or fChild:IsA("NumberValue") then
cnt = tonumber(fChild.Value) or 0
end
if cnt > 0 and not storedFruits[fChild.Name] then
storedFruits[fChild.Name] = cnt
end
end
end
end
for _, container in ipairs(allContainers) do
if container then
for _, tool in ipairs(container:GetChildren()) do
if tool:IsA("Tool") and tool.ToolTip ~= "Fruit Power" and tool.ToolTip ~= "DF" and tool.Name:lower():find("fruit", 1, true) then
storedFruits[tool.Name] = (tonumber(storedFruits[tool.Name]) or 0) + 1
end
end
end
end
local materials = {}
local matObj = (ps and ps:FindFirstChild("Material")) or (ps and ps:FindFirstChild("Materials")) or player:FindFirstChild("Materials")
if matObj then
if matObj:IsA("StringValue") and matObj.Value ~= "" then
pcall(function()
local decoded = game:GetService("HttpService"):JSONDecode(matObj.Value)
if type(decoded) == "table" then
for mName, mVal in pairs(decoded) do
local cnt = tonumber(mVal) or 0
if cnt > 0 then
materials[tostring(mName)] = cnt
end
end
end
end)
elseif matObj:IsA("Folder") or matObj:IsA("Configuration") then
for _, mChild in ipairs(matObj:GetChildren()) do
local cnt = (mChild:IsA("ValueBase") and tonumber(mChild.Value)) or 0
if cnt > 0 then
materials[mChild.Name] = cnt
end
end
end
end
return {
account = username,
displayName = displayName,
userId = userId,
accountAge = accountAge,
level = level,
melee = melee,
beli = beli,
gem = gem,
fruitUsing = fruitUsing,
swordUsing = swordUsing,
accessoryUsing = accessoryUsing,
race = raceName,
statSword = statSword,
statDefense = statDefense,
statDF = statDF,
statMelee = statMelee,
accessories = accessories,
swords = swords,
fruits = storedFruits,
material = materials,
jobId = game.JobId or "N/A"
}
end
local _LastKnownMaterials = nil
checkAndReportInventoryChanges = function()
return
end
getgenv()._ScheduleInventorySync = function(delaySec)
return
end
OrionLib:Init()
local function applyCompactOrionUI(autoCollapse)
pcall(function()
local containers = {}
if type(getSafeHUI) == "function" then
local h = getSafeHUI()
if h then table.insert(containers, h) end
elseif type(gethui) == "function" then
local h = gethui()
if h then table.insert(containers, h) end
end
local cg = game:GetService("CoreGui")
if cg then table.insert(containers, cg) end
local cam = workspace.CurrentCamera
local vpX = (cam and cam.ViewportSize and cam.ViewportSize.X) or 1280
local scaleVal = (vpX < 720) and 0.84 or 1.0
local function isBlueColor(c)
local r255, g255, b255 = c.R * 255, c.G * 255, c.B * 255
return (b255 > r255 + 40 and b255 > g255 + 20)
end
local function styleOrionObj(obj)
pcall(function()
if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
obj.Font = Enum.Font.Code
end
if obj:IsA("TextLabel") and obj.Name == "Content" and obj.Size.X.Scale == 1 and obj.Size.X.Offset == -12 and obj.Size.Y.Scale == 1 and obj.Size.Y.Offset == 0 then
obj.TextTruncate = Enum.TextTruncate.AtEnd
if obj.TextSize > 13 then obj.TextSize = 13 end
local par = obj.Parent
if par then
for _, sib in ipairs(par:GetChildren()) do
if sib:IsA("Frame") and sib.Size.X.Offset == 24 and sib.Size.Y.Offset == 24 then
obj.Size = UDim2.new(1, -48, 1, 0)
break
end
end
end
end
if obj:IsA("UIStroke") and obj.Name ~= "TestHubHackerBorder" then
if isBlueColor(obj.Color) then
obj.Color = Color3.fromRGB(0, 255, 102)
else
obj.Color = Color3.fromRGB(18, 110, 58)
end
local parS = obj.Parent
if parS and parS:IsA("Frame") and parS.Size.X.Offset == 24 and parS.Size.Y.Offset == 24 and obj:GetAttribute("_THGreenHook") ~= true then
obj:SetAttribute("_THGreenHook", true)
getgenv()._THGreenHookSeq = (tonumber(getgenv()._THGreenHookSeq) or 0) + 1
local sKey = "THGreenStk_" .. tostring(getgenv()._THGreenHookSeq)
trackConnection(sKey, obj:GetPropertyChangedSignal("Color"):Connect(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if isBlueColor(obj.Color) then
obj.Color = Color3.fromRGB(0, 255, 102)
end
end))
end
end
if obj:IsA("Frame") and obj.Size.X.Offset == 24 and obj.Size.Y.Offset == 24 then
if isBlueColor(obj.BackgroundColor3) then
obj.BackgroundColor3 = Color3.fromRGB(0, 195, 85)
end
for _, chS in ipairs(obj:GetChildren()) do
if chS:IsA("UIStroke") and isBlueColor(chS.Color) then
chS.Color = Color3.fromRGB(0, 255, 102)
end
end
if obj:GetAttribute("_THGreenHook") ~= true then
obj:SetAttribute("_THGreenHook", true)
getgenv()._THGreenHookSeq = (tonumber(getgenv()._THGreenHookSeq) or 0) + 1
local bKey = "THGreenBg_" .. tostring(getgenv()._THGreenHookSeq)
trackConnection(bKey, obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
if getgenv()._TestHubBootGen ~= _myBootGen then return end
if isBlueColor(obj.BackgroundColor3) then
obj.BackgroundColor3 = Color3.fromRGB(0, 195, 85)
end
end))
end
elseif (obj:IsA("Frame") or obj:IsA("TextButton")) and obj.BackgroundTransparency < 0.99 then
local c = obj.BackgroundColor3
local isBlueOrPurple = isBlueColor(c) or (c.B > c.G + 0.12) or (c.R > 0.35 and c.B > 0.45 and c.G < 0.35)
if isBlueOrPurple then
if (c.R + c.G + c.B) > 0.95 then
obj.BackgroundColor3 = Color3.fromRGB(0, 195, 85)
else
obj.BackgroundColor3 = Color3.fromRGB(12, 42, 24)
end
end
end
end)
end
for _, cont in ipairs(containers) do
for _, gui in ipairs(cont:GetChildren()) do
if gui.Name == "Orion" and gui:IsA("ScreenGui") then
if gui.DisplayOrder < 50 then
gui.DisplayOrder = 50
end
for _, child in ipairs(gui:GetChildren()) do
if child:IsA("Frame") and child.Size.Y.Scale == 0 and (child.AbsoluteSize.X >= 400 or child.Size.X.Offset >= 400) and (child.AbsoluteSize.Y >= 240 or child.Size.Y.Offset >= 240) then
child.Size = UDim2.new(0, 470, 0, 290)
if child:GetAttribute("_HackerCentered") ~= true then
child.AnchorPoint = Vector2.new(0.5, 0.5)
child.Position = UDim2.new(0.5, 0, 0.5, 0)
child:SetAttribute("_HackerCentered", true)
end
child.BackgroundColor3 = Color3.fromRGB(5, 9, 7)
child.BackgroundTransparency = 0.08
task.delay(0.35, function()
if getgenv()._TestHubBootGen == _myBootGen and child and child.Parent then
child.Size = UDim2.new(0, 470, 0, 290)
child.BackgroundColor3 = Color3.fromRGB(5, 9, 7)
child.BackgroundTransparency = 0.08
end
end)
local cCorn = child:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
cCorn.CornerRadius = UDim.new(0, 6)
cCorn.Parent = child
local cStk = child:FindFirstChild("TestHubHackerBorder") or Instance.new("UIStroke")
cStk.Name = "TestHubHackerBorder"
cStk.Color = Color3.fromRGB(0, 235, 96)
cStk.Thickness = 1.2
cStk.Transparency = 0.12
cStk.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
cStk.Parent = child
local sc = child:FindFirstChild("TestHubCompactScale") or Instance.new("UIScale")
sc.Name = "TestHubCompactScale"
sc.Scale = scaleVal
sc.Parent = child
end
end
for _, desc in ipairs(gui:GetDescendants()) do
styleOrionObj(desc)
end
if gui:GetAttribute("_HackerStyled") ~= true then
gui:SetAttribute("_HackerStyled", true)
trackConnection("OrionHackerStyle", gui.DescendantAdded:Connect(function(desc)
if getgenv()._TestHubBootGen == _myBootGen then
styleOrionObj(desc)
end
end))
end
if autoCollapse and getgenv()._HubUIVisible ~= true then
gui.Enabled = false
getgenv()._HubUIVisible = false
end
end
end
end
end)
end
getgenv()._ApplyCompactOrionUI = applyCompactOrionUI
getgenv()._HubUIVisible = false
if type(getgenv()._OrionLazyState) == "table" and getgenv()._OrionLazyState.loaded == true then
applyCompactOrionUI(true)
pcall(function()
local berusUri = getBerusSamaAsset()
if berusUri ~= "" and type(getgenv()._ApplyHubBackground) == "function" then
getgenv()._ApplyHubBackground(berusUri)
end
end)
end
print("[TestHubV2] Nạp script thành công! (Build " .. tostring(TESTHUB_BUILD_VERSION) .. ")")
task.spawn(function()
task.wait(1.5)
if getgenv()._TestHubBootGen ~= _myBootGen then
return
end
local settingsChanged = (Settings.manualDisableFarm ~= false)
or (Settings.autoskhd ~= true)
or (Settings.autoskillsea ~= true)
or (Settings.autoskhdhop ~= true)
or (Settings.manualDisableAutocat ~= true and Settings.autocat ~= true)
Settings.manualDisableFarm = false
Settings.autoskhd = true
Settings.autoskillsea = true
Settings.autoskhdhop = true
if type(combinedData) == "table" and type(combinedData.Settings) == "table" then
combinedData.Settings.manualDisableFarm = false
combinedData.Settings.autoskhd = true
combinedData.Settings.autoskillsea = true
combinedData.Settings.autoskhdhop = true
end
if Settings.manualDisableAutocat ~= true then
Settings.autocat = true
end
if settingsChanged then
SaveSettings()
end
for _, tog in ipairs(_lockedOnToggles) do
if tog and tog.Value ~= true and type(tog.Set) == "function" then
pcall(function() tog:Set(true) end)
end
end
getgenv().AutoSeaKing = true
if sea(2) and type(startAutoSeaKingLoop) == "function" then
startAutoSeaKingLoop()
end
getgenv().AutoS = true
if sea(2) and type(startAutoAimSkillLoop) == "function" then
startAutoAimSkillLoop()
end
getgenv().SeaKinghop = true
if sea(2) and type(startSeaKingHopLoop) == "function" then
startSeaKingHopLoop()
end
if Settings.autocat ~= false then
getgenv().AutoStoreFruit = true
if sea(2) and type(startAutoStoreFruitLoop) == "function" then
startAutoStoreFruitLoop()
end
end
if sea(2) and type(getgenv()._EnsureSwordEquippedForBoss) == "function" then
pcall(function()
getgenv()._EnsureSwordEquippedForBoss(game.Players.LocalPlayer)
end)
end
task.delay(2.0, function()
if getgenv()._TestHubBootGen == _myBootGen then
Settings.manualDisableFarm = false
Settings.autoskhd = true
Settings.autoskillsea = true
Settings.autoskhdhop = true
getgenv().AutoSeaKing = true
getgenv().AutoS = true
getgenv().SeaKinghop = true
for _, tog in ipairs(_lockedOnToggles) do
if tog and tog.Value ~= true and type(tog.Set) == "function" then
pcall(function() tog:Set(true) end)
end
end
if sea(2) and type(getgenv()._EnsureSwordEquippedForBoss) == "function" then
pcall(function() getgenv()._EnsureSwordEquippedForBoss(game.Players.LocalPlayer) end)
end
end
end)
getgenv()._BootCompleted = true
if _bootJobId ~= "" then
getgenv()._TestHubLoadedJobId = _bootJobId
getgenv()._TestHubBootingJobId = nil
end
print(string.format("[TestHub Engine] ⚡ Autonomous Bot Mesh Active (SK/HD: %s, Skill: %s, Hop: %s, AutoCat: %s, Sea2: %s)",
tostring(getgenv().AutoSeaKing), tostring(getgenv().AutoS), tostring(getgenv().SeaKinghop), tostring(getgenv().AutoStoreFruit), tostring(sea(2))))
end)
