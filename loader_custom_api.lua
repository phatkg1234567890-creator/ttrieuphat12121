local REMOTE_BUILD = 2026122291
local CUSTOM_API_BASE = "https://api.ttrieuphat201008.dpdns.org"
local CUSTOM_API_KEY = ""
-- Thay URL ben duoi bang link raw chua file source_custom_api.lua cua ban (hoac dat san file vao TestHubSaveKingLegacy/local_hub.lua)
local URLS = {
  CUSTOM_API_BASE .. "/api/hub/source",
}
local DIR = "TestHubSaveKingLegacy"
local FILES = {DIR .. "/local_hub.lua", DIR .. "/cached_hub.lua"}

local function httpGet(u)
  local ok, res = pcall(function() return game:HttpGet(u, true) end)
  if ok and type(res) == "string" and #res > 0 then return res end
  ok, res = pcall(function() return game:HttpGet(u) end)
  if ok and type(res) == "string" and #res > 0 then return res end
  if type(HttpGet) == "function" then
    ok, res = pcall(HttpGet, u)
    if ok and type(res) == "string" and #res > 0 then return res end
  end
  local req = request or http_request or (http and http.request) or (syn and syn.request) or (fluxus and fluxus.request)
  if type(req) == "function" then
    ok, res = pcall(req, { Url = u, Method = "GET" })
    if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 and (not res.StatusCode or (res.StatusCode >= 200 and res.StatusCode < 300)) then return res.Body end
  end
  return nil
end

local function parseVer(s)
  return type(s) == "string" and (tonumber(s:match("TESTHUB_BUILD_VERSION=(%d+)")) or 0) or 0
end

local envTbl = (type(getgenv) == "function" and getgenv()) or _G
envTbl.TESTHUB_API_URL = CUSTOM_API_BASE
if CUSTOM_API_KEY ~= "" then
  envTbl.TESTHUB_API_KEY = CUSTOM_API_KEY
end

-- Dam bao ApiConfig.json luon tro ve API cua ban
pcall(function()
  if type(makefolder) == "function" and (type(isfolder) ~= "function" or not isfolder(DIR)) then pcall(makefolder, DIR) end
  if type(writefile) == "function" then
    local cfg = DIR .. "/ApiConfig.json"
    pcall(writefile, cfg, string.format([[{"BaseUrl":"%s","ApiKey":"%s","SyncServers":true}]], CUSTOM_API_BASE, CUSTOM_API_KEY))
  end
end)

local fallbackFn = nil
if type(isfile) == "function" and type(readfile) == "function" then
  for _, p in ipairs(FILES) do
    local okEx, ex = pcall(isfile, p)
    if okEx and ex then
      local okRd, loc = pcall(readfile, p)
      if okRd and type(loc) == "string" and #loc > 50000 then
        local fn = loadstring(loc)
        if type(fn) == "function" then
          if REMOTE_BUILD > 0 and parseVer(loc) >= REMOTE_BUILD then
            envTbl._TestHubRemoteHubUrl = CUSTOM_API_BASE .. "/api/hub/loader"
            return fn()
          end
          if not fallbackFn then fallbackFn = fn end
        end
      end
    end
  end
end

local src, fn, loadErr = nil, nil, nil
for _, u in ipairs(URLS) do
  local body = httpGet(u)
  if type(body) == "string" and #body > 50000 then
    local cfn, err = loadstring(body)
    if type(cfn) == "function" then src, fn = body, cfn break else loadErr = err end
  end
end

if fn and src then
  pcall(function()
    if type(makefolder) == "function" and (type(isfolder) ~= "function" or not isfolder(DIR)) then pcall(makefolder, DIR) end
    if type(writefile) == "function" then
      pcall(writefile, FILES[1], src)
      pcall(writefile, FILES[2], src)
    end
  end)
  envTbl._TestHubRemoteHubUrl = CUSTOM_API_BASE .. "/api/hub/loader"
  return fn()
end

if fallbackFn then
  envTbl._TestHubRemoteHubUrl = CUSTOM_API_BASE .. "/api/hub/loader"
  return fallbackFn()
end

error("TestHub loader failed: " .. tostring(loadErr or "download_failed (hay copy source_custom_api.lua vao workspace/TestHubSaveKingLegacy/local_hub.lua)"))
