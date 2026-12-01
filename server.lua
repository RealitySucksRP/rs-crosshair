Config = Config or {}

local saveFile = 'player_crosshair_settings.json'
local settings = {}

local validStyles = {
  gravity = true,
  dot = true,
  minidot = true,
  microplus = true,
  focusdot = true,
  quadgap = true,
  dotburst = true,
  centerpoint = true,
  opencircle = true,
  dotcross = true,
  doubletap = true,
  shotgun = true,
  thinx = true,
  diamond = true,
  boxdot = true,
  duckhunt = true,
  classic = true,
  tcross = true,
  chevron = true,
  sniper = true,
  arc = true,
  pixelbracket = true,
  railcross = true,
  hollowdot = true,
  location = true,
  xring = true,
  gravityring = true,
  targetring = true,
  triprong = true,
  hex = true,
  tacticalbox = true,
  compass = true,
  bullseye = true,
  combat = true,
  circlecross = true,
  objective = true,
  anglelock = true,
  bracketring = true,
  depthfocus = true,
  neonv = true,
  animated = true,
  accuracy = true,
  segmented = true,
  radar = true,
  pulse = true,
  scanner = true,
  pulsecross = true,
  orbit = true,
  chroma = true,
  bloomring = true,
  scanline = true,
  glitchlock = true,
}

local styleAliases = {
  sphere = 'dot',
  threedot = 'dot',
  ['3ddot'] = 'dot',
  gravitydot = 'gravity',
  centergravity = 'gravity',
  duck = 'duckhunt',
  nes = 'duckhunt',
  marker = 'location',
  pin = 'location',
  mylocation = 'location',
  loc = 'location',
  anim = 'animated',
  tactical = 'animated',
  hud = 'animated',
  accurate = 'accuracy',
  acc = 'accuracy',
  center = 'centerpoint',
  centre = 'centerpoint',
  centrepoint = 'centerpoint',
  x = 'xring',
  xreticle = 'xring',
  cog = 'gravityring',
  target = 'targetring',
  pixel = 'pixelbracket',
  bracket = 'pixelbracket',
  cross = 'classic',
  fps = 'classic',
  t = 'tcross',
  arrow = 'chevron',
  dots = 'dotcross',
  fine = 'sniper',
  prong = 'triprong',
  tri = 'triprong',
  segment = 'segmented',
  spin = 'segmented',
  sweep = 'radar',
  ping = 'pulse',
  hexagon = 'hex',
  mini = 'minidot',
  microdot = 'minidot',
  plus = 'microplus',
  focus = 'focusdot',
  focuspoint = 'focusdot',
  quad = 'quadgap',
  burst = 'dotburst',
  circle = 'opencircle',
  open = 'opencircle',
  double = 'doubletap',
  tap = 'doubletap',
  spread = 'shotgun',
  xthin = 'thinx',
  box = 'boxdot',
  rail = 'railcross',
  hollow = 'hollowdot',
  tbox = 'tacticalbox',
  boxframe = 'tacticalbox',
  compass = 'compass',
  bull = 'bullseye',
  bars = 'combat',
  circlecross = 'circlecross',
  objective = 'objective',
  angle = 'anglelock',
  lock = 'anglelock',
  ringbracket = 'bracketring',
  depth = 'depthfocus',
  depthring = 'depthfocus',
  neon = 'neonv',
  scanner = 'scanner',
  scan = 'scanner',
  pulsecross = 'pulsecross',
  orbit = 'orbit',
  rgb = 'chroma',
  chromatic = 'chroma',
  bloom = 'bloomring',
  glow = 'bloomring',
  linescan = 'scanline',
  glitch = 'glitchlock',
}

local function NormalizeStyle(style)
  style = tostring(style or ''):lower()
  style = styleAliases[style] or style
  if validStyles[style] then return style end
  return Config.DefaultStyle or 'dot'
end

local function ClampNumber(value, min, max, fallback)
  local number = tonumber(value)
  if not number then return fallback end
  if number < min then return min end
  if number > max then return max end
  return number
end

local function NormalizeScale(value)
  return ClampNumber(value, Config.MinScale or 0.50, Config.MaxScale or 2.00, Config.DefaultScale or 1.00)
end

local function NormalizeOpacity(value)
  return ClampNumber(value, Config.MinOpacity or 0.20, Config.MaxOpacity or 1.00, Config.DefaultOpacity or 1.00)
end

local function NormalizeColor(value)
  local color = tostring(value or ''):lower()
  if color:match('^#%x%x%x%x%x%x$') then return color end
  return Config.DefaultColor or '#ffffff'
end

local function NormalizeProfile(slot, entry)
  entry = type(entry) == 'table' and entry or {}
  return {
    style = NormalizeStyle(entry.style),
    scale = NormalizeScale(entry.scale),
    opacity = NormalizeOpacity(entry.opacity),
    color = NormalizeColor(entry.color),
    name = tostring(entry.name or ('Profile ' .. tostring(slot))):sub(1, 24)
  }
end

local function NormalizeFavorites(favorites)
  local out = {}
  if type(favorites) == 'table' then
    for k, v in pairs(favorites) do
      local style = NormalizeStyle(type(k) == 'number' and v or k)
      if validStyles[style] and v ~= false then out[style] = true end
    end
  end
  return out
end

local function FavoritesArray(favorites)
  local list = {}
  for style, enabled in pairs(favorites or {}) do
    if enabled and validStyles[style] then list[#list + 1] = style end
  end
  table.sort(list)
  return list
end

local function NormalizeWeaponProfiles(weaponProfiles)
  local out = {}
  if type(weaponProfiles) == 'table' then
    for weapon, slot in pairs(weaponProfiles) do
      local s = tonumber(slot)
      if s and s >= 1 and s <= 5 then out[tostring(weapon)] = math.floor(s) end
    end
  end
  return out
end

-- Old saves may be a string or one profile table. New save shape stores 5 profiles,
-- favorites, activeProfile, and optional weapon profile bindings.
local function ReadEntry(entry)
  local defaultProfile = {
    style = Config.DefaultStyle or 'dot',
    scale = Config.DefaultScale or 1.00,
    opacity = Config.DefaultOpacity or 1.00,
    color = Config.DefaultColor or '#ffffff',
    name = 'Profile 1'
  }

  local out = {
    activeProfile = 1,
    profiles = {},
    favorites = {},
    weaponProfiles = {},
    updatedAt = nil
  }

  for i = 1, 5 do out.profiles[i] = NormalizeProfile(i, i == 1 and defaultProfile or { name = 'Profile ' .. i }) end

  if type(entry) == 'table' and type(entry.profiles) == 'table' then
    out.activeProfile = math.floor(ClampNumber(entry.activeProfile, 1, 5, 1))
    for i = 1, 5 do out.profiles[i] = NormalizeProfile(i, entry.profiles[i] or entry.profiles[tostring(i)] or out.profiles[i]) end
    out.favorites = NormalizeFavorites(entry.favorites)
    out.weaponProfiles = NormalizeWeaponProfiles(entry.weaponProfiles)
    out.updatedAt = tonumber(entry.updatedAt)
    return out
  end

  if type(entry) == 'table' then
    out.profiles[1] = NormalizeProfile(1, entry)
    return out
  end

  if entry ~= nil then
    out.profiles[1] = NormalizeProfile(1, { style = entry })
  end
  return out
end

local persistenceConfig = type(Config.Persistence) == 'table' and Config.Persistence or {}
local persistenceMode = tostring(persistenceConfig.mode or 'auto'):lower()
local persistenceTable = tostring(persistenceConfig.table or 'rs_crosshair_settings')
local flushIntervalMs = math.max(1000, math.floor(tonumber(persistenceConfig.flushIntervalMs) or 5000))
local sqlRecoveryMs = math.max(5000, math.floor(tonumber(persistenceConfig.sqlRecoveryMs) or 30000))
local mirrorJson = persistenceConfig.mirrorJson ~= false

if persistenceMode ~= 'auto' and persistenceMode ~= 'sql' and persistenceMode ~= 'json' and persistenceMode ~= 'memory' then
  print(('[rs-crosshair] Invalid Config.Persistence.mode %q; using auto.'):format(persistenceMode))
  persistenceMode = 'auto'
end

-- Table names cannot be bound as SQL parameters. Keep the configurable name to a
-- conservative identifier alphabet before interpolating it into CREATE/SELECT/UPSERT.
if not persistenceTable:match('^[%w_]+$') then
  print(('[rs-crosshair] Invalid SQL table name %q; using rs_crosshair_settings.'):format(persistenceTable))
  persistenceTable = 'rs_crosshair_settings'
end

local backend = 'initializing'
local dirty = false
local dirtyKeys = {}
local jsonWritable = true
local backendNotice

local function NoticeBackend(message)
  if backendNotice == message then return end
  backendNotice = message
  print(('[rs-crosshair] %s'):format(message))
end

local function LoadSettings()
  local raw = LoadResourceFile(GetCurrentResourceName(), saveFile)
  if not raw or raw == '' then settings = {} return end
  local ok, decoded = pcall(json.decode, raw)
  if ok and type(decoded) == 'table' then
    settings = decoded
  else
    print('[rs-crosshair] Could not read player_crosshair_settings.json, starting fresh.')
    settings = {}
  end
end

-- Stable player key used by both JSON migration and SQL persistence. Keep this
-- local helper defined before any net-event handler calls it.
local function GetPlayerKey(src)
  local license = GetPlayerIdentifierByType(src, 'license')
  if license and license ~= '' then return license end
  local license2 = GetPlayerIdentifierByType(src, 'license2')
  if license2 and license2 ~= '' then return license2 end
  local fivem = GetPlayerIdentifierByType(src, 'fivem')
  if fivem and fivem ~= '' then return fivem end
  local identifiers = GetPlayerIdentifiers(src)
  if identifiers and identifiers[1] then return identifiers[1] end
  return ('src:%s'):format(src)
end

local function EncodeAllSettings()
  local ok, encoded = pcall(json.encode, settings, { indent = true })
  if not ok then
    return false, tostring(encoded)
  end
  return true, encoded
end

local function SaveJsonMirror(quiet)
  if not jsonWritable then return false end

  local ok, encoded = EncodeAllSettings()
  if not ok then
    if not quiet then print(('[rs-crosshair] Could not encode %s: %s'):format(saveFile, encoded)) end
    return false
  end

  local saved = SaveResourceFile(GetCurrentResourceName(), saveFile, encoded, -1)
  if not saved then
    jsonWritable = false
    if not quiet then
      print(('[rs-crosshair] %s is not writable; JSON persistence disabled for this run.'):format(saveFile))
    end
    return false
  end

  return true
end

local function OxMysqlReady()
  if GetResourceState('oxmysql') ~= 'started' then return false end
  local ok, ready = pcall(function()
    return exports.oxmysql:isReady()
  end)

  -- Older oxmysql builds may not expose isReady. If the resource itself is
  -- started, let the query call be the readiness probe instead of permanently
  -- disabling SQL on an otherwise compatible install.
  if not ok then return true end
  return ready == true
end

local function OxQuery(query, params)
  if not OxMysqlReady() then return false, 'oxmysql is not ready' end

  local deferred = promise.new()
  local invoked, invokeError = pcall(function()
    exports.oxmysql:query(query, params or {}, function(result, dbError)
      deferred:resolve({ result = result, error = dbError })
    end)
  end)

  if not invoked then return false, tostring(invokeError) end

  local awaited, response = pcall(Citizen.Await, deferred)
  if not awaited then return false, tostring(response) end
  if type(response) ~= 'table' then return false, 'oxmysql returned an invalid response' end
  if response.error then return false, tostring(response.error) end
  return true, response.result
end

local function MarkDirty(key)
  dirty = true
  dirtyKeys[key] = (dirtyKeys[key] or 0) + 1
end

local function StoreEntry(key, entry)
  entry.updatedAt = os.time()
  settings[key] = entry
  MarkDirty(key)
end

local function MergeSqlRows(rows)
  local sqlKeys = {}

  for i = 1, #(rows or {}) do
    local row = rows[i]
    local key = type(row) == 'table' and tostring(row.identifier or '') or ''
    local payload = type(row) == 'table' and row.payload or nil

    if key ~= '' and type(payload) == 'string' and payload ~= '' then
      local ok, decoded = pcall(json.decode, payload)
      if ok and type(decoded) == 'table' then
        sqlKeys[key] = true
        local diskEntry = settings[key]
        local diskUpdated = type(diskEntry) == 'table' and tonumber(diskEntry.updatedAt) or 0
        local sqlUpdated = tonumber(decoded.updatedAt) or 0

        if not diskEntry or sqlUpdated >= diskUpdated then
          settings[key] = decoded
        else
          -- The local JSON copy is newer (for example, first start after upgrading).
          -- Keep it and queue a one-time migration into SQL.
          MarkDirty(key)
        end
      end
    end
  end

  -- Existing JSON-only players are migrated automatically once SQL is available.
  for key in pairs(settings) do
    if not sqlKeys[key] then MarkDirty(key) end
  end
end

local createTableSql = ([=[
CREATE TABLE IF NOT EXISTS `%s` (
  `identifier` VARCHAR(128) NOT NULL,
  `payload` LONGTEXT NOT NULL,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
]=]):format(persistenceTable)

local upsertSql = ([=[
INSERT INTO `%s` (`identifier`, `payload`)
VALUES (?, ?)
ON DUPLICATE KEY UPDATE `payload` = VALUES(`payload`), `updated_at` = CURRENT_TIMESTAMP
]=]):format(persistenceTable)

local function TryEnableSql()
  if persistenceMode ~= 'auto' and persistenceMode ~= 'sql' then return false end
  if not OxMysqlReady() then return false end

  local created, createError = OxQuery(createTableSql)
  if not created then
    NoticeBackend(('SQL persistence unavailable (%s); keeping fallback active.'):format(tostring(createError)))
    return false
  end

  local loaded, rows = OxQuery(('SELECT `identifier`, `payload` FROM `%s`'):format(persistenceTable))
  if not loaded then
    NoticeBackend(('SQL persistence could not load settings (%s); keeping fallback active.'):format(tostring(rows)))
    return false
  end

  MergeSqlRows(rows)
  backend = 'sql'
  NoticeBackend(('persistence=sql (oxmysql, table=%s)'):format(persistenceTable))
  return true
end

local function SaveSettingsSql()
  if not OxMysqlReady() then return false, 'oxmysql is not ready' end

  local pending = {}
  for key, revision in pairs(dirtyKeys) do
    local entry = settings[key]
    local ok, encoded = pcall(json.encode, entry)
    if not ok then
      return false, ('could not encode settings for %s: %s'):format(tostring(key), tostring(encoded))
    end
    pending[#pending + 1] = { key = key, revision = revision, payload = encoded }
  end

  for i = 1, #pending do
    local row = pending[i]
    local saved, saveError = OxQuery(upsertSql, { row.key, row.payload })
    if not saved then return false, saveError end

    -- A newer edit may have landed while the query yielded. Only clear the exact
    -- revision that was actually written.
    if dirtyKeys[row.key] == row.revision then dirtyKeys[row.key] = nil end
  end

  dirty = next(dirtyKeys) ~= nil

  -- Keep the old portable JSON snapshot current on hosts that allow resource
  -- writes. Managed/read-only hosts simply disable this mirror after one failure.
  if mirrorJson and jsonWritable then
    if not SaveJsonMirror(true) then
      NoticeBackend(('persistence=sql; %s is read-only, JSON mirror disabled.'):format(saveFile))
    end
  end

  return true
end

local function FlushSettings()
  if not dirty then return true end
  if backend == 'initializing' then return false end

  if backend == 'sql' then
    local ok, saveError = SaveSettingsSql()
    if ok then return true end

    backend = 'memory'
    NoticeBackend(('SQL write failed (%s); retaining changes in memory and retrying SQL every %dms.'):format(tostring(saveError), sqlRecoveryMs))
    return false
  end

  if backend == 'json' then
    if SaveJsonMirror(false) then
      dirty = false
      dirtyKeys = {}
      return true
    end

    backend = 'memory'
    NoticeBackend('resource storage is read-only; using memory + client KVP until SQL becomes available.')
    return false
  end

  -- Memory is a deliberate no-spam fallback. dirtyKeys stay queued so a later
  -- SQL recovery can persist everything without losing the session's edits.
  return false
end

LoadSettings()

CreateThread(function()
  if persistenceMode == 'memory' then
    backend = 'memory'
    NoticeBackend('persistence=memory (client KVP remains available)')
    return
  end

  if persistenceMode == 'json' then
    backend = 'json'
    NoticeBackend(('persistence=json (%s)'):format(saveFile))
    return
  end

  -- oxmysql can be "started" before its connection pool is ready. Wait for the
  -- real readiness export instead of racing the database during server startup.
  local deadline = GetGameTimer() + 120000
  while GetGameTimer() < deadline do
    if TryEnableSql() then
      FlushSettings()
      return
    end
    Wait(1000)
  end

  if persistenceMode == 'sql' then
    backend = 'memory'
    NoticeBackend('SQL mode requested but oxmysql was not ready after 120s; using memory + client KVP and continuing recovery attempts.')
  else
    backend = 'json'
    NoticeBackend(('oxmysql unavailable after startup window; persistence=json (%s)'):format(saveFile))
  end
end)

CreateThread(function()
  while true do
    Wait(flushIntervalMs)
    FlushSettings()
  end
end)

-- Recover automatically if oxmysql starts/connects later or returns after a restart.
CreateThread(function()
  while true do
    Wait(sqlRecoveryMs)
    if backend ~= 'sql' and (persistenceMode == 'auto' or persistenceMode == 'sql') then
      if TryEnableSql() then FlushSettings() end
    end
  end
end)

AddEventHandler('onResourceStop', function(resource)
  if resource == GetCurrentResourceName() then FlushSettings() end
end)

-- Per-player cooldowns so modified clients cannot spam net events.
local rateGate = {}

local function RateLimited(src, key, ms)
  local now = GetGameTimer()
  local gate = rateGate[src]
  if not gate then
    gate = {}
    rateGate[src] = gate
  end
  if gate[key] and (now - gate[key]) < ms then return true end
  gate[key] = now
  return false
end

AddEventHandler('playerDropped', function()
  rateGate[source] = nil
  FlushSettings()
end)

RegisterNetEvent('rs-crosshair:server:requestStyle', function(localProfile)
  local src = source
  if RateLimited(src, 'request', 1000) then return end
  local key = GetPlayerKey(src)
  local stored = settings[key]
  local entry = ReadEntry(stored)

  -- Pre-fix entries have no updatedAt marker. On their first load, prefer the
  -- player's existing KVP profile so a stale/default server record cannot undo
  -- a choice that survived the restart locally. The migrated entry is then
  -- written immediately and becomes authoritative on future connections.
  if type(localProfile) == 'table' and (type(stored) ~= 'table' or not tonumber(stored.updatedAt)) then
    local slot = entry.activeProfile or 1
    entry.profiles[slot] = NormalizeProfile(slot, localProfile)
    StoreEntry(key, entry)
    FlushSettings()
  end

  local active = entry.profiles[entry.activeProfile] or entry.profiles[1]
  TriggerClientEvent('rs-crosshair:client:loadSettings', src, {
    activeProfile = entry.activeProfile,
    profiles = entry.profiles,
    favorites = FavoritesArray(entry.favorites),
    weaponProfiles = entry.weaponProfiles,
    style = active.style,
    scale = active.scale,
    opacity = active.opacity,
    color = active.color
  })
end)

-- Backward-compatible save event: old clients can still pass style/scale/opacity/color.
RegisterNetEvent('rs-crosshair:server:saveStyle', function(style, scale, opacity, color, profile)
  local src = source
  if RateLimited(src, 'save', 250) then return end
  local key = GetPlayerKey(src)
  local entry = ReadEntry(settings[key])
  local slot = math.floor(ClampNumber(profile, 1, 5, entry.activeProfile or 1))
  entry.activeProfile = slot
  entry.profiles[slot] = NormalizeProfile(slot, {
    style = style,
    scale = scale,
    opacity = opacity,
    color = color,
    name = 'Profile ' .. slot
  })
  StoreEntry(key, entry)
  -- An explicit Save button/command is expected to survive an immediate server
  -- restart. Other low-value edits remain on the debounced worker.
  FlushSettings()
end)

RegisterNetEvent('rs-crosshair:server:saveFavorites', function(favorites)
  local src = source
  if RateLimited(src, 'favorites', 250) then return end
  local key = GetPlayerKey(src)
  local entry = ReadEntry(settings[key])
  entry.favorites = NormalizeFavorites(favorites)
  StoreEntry(key, entry)
end)

RegisterNetEvent('rs-crosshair:server:setFavorite', function(style, favorite)
  local src = source
  if RateLimited(src, 'favorite', 150) then return end
  local key = GetPlayerKey(src)
  local entry = ReadEntry(settings[key])
  local normalized = NormalizeStyle(style)
  if favorite then entry.favorites[normalized] = true else entry.favorites[normalized] = nil end
  StoreEntry(key, entry)
end)

RegisterNetEvent('rs-crosshair:server:saveWeaponProfile', function(weapon, profile)
  local src = source
  if RateLimited(src, 'weapon', 250) then return end
  local key = GetPlayerKey(src)
  local entry = ReadEntry(settings[key])
  local slot = math.floor(ClampNumber(profile, 1, 5, entry.activeProfile or 1))
  entry.weaponProfiles[tostring(weapon)] = slot
  StoreEntry(key, entry)
end)

RegisterNetEvent('rs-crosshair:server:clearWeaponProfile', function(weapon)
  local src = source
  if RateLimited(src, 'weapon', 250) then return end
  local key = GetPlayerKey(src)
  local entry = ReadEntry(settings[key])
  entry.weaponProfiles[tostring(weapon)] = nil
  StoreEntry(key, entry)
end)
