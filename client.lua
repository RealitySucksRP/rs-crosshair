Config = Config or {}
Config.RayDistance = Config.RayDistance or 250.0
Config.TargetRayRadius = Config.TargetRayRadius or 0.12
Config.TargetHoldMs = Config.TargetHoldMs or 80
Config.RequireAliveTarget = Config.RequireAliveTarget ~= false
Config.TargetAnyPed = Config.TargetAnyPed ~= false
Config.HumanPedsOnly = Config.HumanPedsOnly == true
Config.DetectVehicleOccupants = Config.DetectVehicleOccupants ~= false
Config.ShowOnlyWhileAiming = Config.ShowOnlyWhileAiming ~= false
Config.EnabledByDefault = Config.EnabledByDefault ~= false
Config.IgnorePedsInVehicles = Config.IgnorePedsInVehicles == true
Config.DefaultStyle = Config.DefaultStyle or 'dot'
Config.IdleWait = Config.IdleWait or 250
Config.ReticleScale = Config.ReticleScale or {}
Config.DefaultScale = Config.DefaultScale or 1.00
Config.DefaultOpacity = Config.DefaultOpacity or 1.00
Config.MinScale = Config.MinScale or 0.50
Config.MaxScale = Config.MaxScale or 2.00
Config.MinOpacity = Config.MinOpacity or 0.20
Config.MaxOpacity = Config.MaxOpacity or 1.00
Config.GlobalScale = Config.GlobalScale or 1.00
Config.DefaultColor = Config.DefaultColor or '#ffffff'
Config.Theme = Config.Theme or {}
Config.EnableWeaponProfiles = Config.EnableWeaponProfiles ~= false
Config.Hitmarker = Config.Hitmarker or { Enabled = true, ShowKillText = true }

local show = Config.EnabledByDefault
local savedStyle = Config.DefaultStyle
local currentStyle = Config.DefaultStyle
local savedScale = Config.DefaultScale
local savedOpacity = Config.DefaultOpacity
local savedColor = Config.DefaultColor
local menuOpen = false
local activeProfile = 1
local profiles = {}
local favorites = {}
local weaponProfiles = {}
local currentWeaponKey = 'unarmed'
local lastWeaponKey = nil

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

local function ClampNumber(value, min, max, fallback)
  local number = tonumber(value)
  if not number then return fallback end
  if number < min then return min end
  if number > max then return max end
  return number
end
local function NormalizeScale(value) return ClampNumber(value, Config.MinScale, Config.MaxScale, Config.DefaultScale) end
local function NormalizeOpacity(value) return ClampNumber(value, Config.MinOpacity, Config.MaxOpacity, Config.DefaultOpacity) end
local function NormalizeColor(value)
  local color = tostring(value or ''):lower()
  if color:match('^#%x%x%x%x%x%x$') then return color end
  return Config.DefaultColor
end
local function NormalizeStyle(style)
  style = tostring(style or ''):lower()
  style = styleAliases[style] or style
  if validStyles[style] then return style end
  return Config.DefaultStyle
end
local function NormalizeProfile(slot, entry)
  entry = type(entry) == 'table' and entry or {}
  return {
    style = NormalizeStyle(entry.style or Config.DefaultStyle),
    scale = NormalizeScale(entry.scale or Config.DefaultScale),
    opacity = NormalizeOpacity(entry.opacity or Config.DefaultOpacity),
    color = NormalizeColor(entry.color or Config.DefaultColor),
    name = tostring(entry.name or ('Profile ' .. tostring(slot))):sub(1, 24)
  }
end
local function EnsureProfiles()
  for i = 1, 5 do
    if type(profiles[i]) ~= 'table' then profiles[i] = NormalizeProfile(i, { name = 'Profile ' .. i }) end
  end
end
EnsureProfiles()

local lastVisible = nil
local lastTarget = nil
local lastStyle = nil
local lastScale = nil
local lastOpacity = nil
local lastColor = nil
local sentConfig = false

local function SaveLocalStyle(style) SetResourceKvp('rs_crosshair_style', NormalizeStyle(style)) end
local function LoadLocalStyle() return NormalizeStyle(GetResourceKvpString('rs_crosshair_style') or Config.DefaultStyle) end
local function SaveLocalEnabled(enabled) SetResourceKvp('rs_crosshair_enabled', enabled and '1' or '0') end
local function LoadLocalEnabled()
  local value = GetResourceKvpString('rs_crosshair_enabled')
  if value == '0' then return false end
  if value == '1' then return true end
  return Config.EnabledByDefault
end
local function SaveLocalScale(scale) SetResourceKvp('rs_crosshair_scale', tostring(NormalizeScale(scale))) end
local function LoadLocalScale() local value = GetResourceKvpString('rs_crosshair_scale'); if not value or value == '' then return Config.DefaultScale end return NormalizeScale(value) end
local function SaveLocalOpacity(opacity) SetResourceKvp('rs_crosshair_opacity', tostring(NormalizeOpacity(opacity))) end
local function LoadLocalOpacity() local value = GetResourceKvpString('rs_crosshair_opacity'); if not value or value == '' then return Config.DefaultOpacity end return NormalizeOpacity(value) end
local function SaveLocalColor(color) SetResourceKvp('rs_crosshair_color', NormalizeColor(color)) end
local function LoadLocalColor() local value = GetResourceKvpString('rs_crosshair_color'); if not value or value == '' then return Config.DefaultColor end return NormalizeColor(value) end

local function HasLocalProfile()
  return GetResourceKvpString('rs_crosshair_style') ~= nil
    or GetResourceKvpString('rs_crosshair_scale') ~= nil
    or GetResourceKvpString('rs_crosshair_opacity') ~= nil
    or GetResourceKvpString('rs_crosshair_color') ~= nil
end

local function GetWeaponKey()
  local ped = PlayerPedId()
  if not ped or ped == 0 then return 'unarmed' end
  return tostring(GetSelectedPedWeapon(ped) or `WEAPON_UNARMED`)
end

local function ActiveProfileData()
  EnsureProfiles()
  return profiles[activeProfile] or profiles[1]
end

local function SendNuiConfig(force)
  if sentConfig and not force then return end
  sentConfig = true
  SendNUIMessage({
    action = 'setConfig',
    scales = Config.ReticleScale or {},
    globalScale = Config.GlobalScale,
    userScale = savedScale,
    userOpacity = savedOpacity,
    userColor = savedColor,
    theme = Config.Theme or {},
    weaponProfilesEnabled = Config.EnableWeaponProfiles,
    limits = { minScale = Config.MinScale, maxScale = Config.MaxScale, minOpacity = Config.MinOpacity, maxOpacity = Config.MaxOpacity }
  })
end

local function SetCrosshairState(visible, target, force)
  target = target and true or false
  visible = visible and true or false
  local normalizedColor = NormalizeColor(savedColor)
  local normalizedScale = NormalizeScale(savedScale)
  local normalizedOpacity = NormalizeOpacity(savedOpacity)

  if not force
    and visible == lastVisible
    and target == lastTarget
    and currentStyle == lastStyle
    and normalizedScale == lastScale
    and normalizedOpacity == lastOpacity
    and normalizedColor == lastColor then
    return
  end

  lastVisible = visible
  lastTarget = target
  lastStyle = currentStyle
  lastScale = normalizedScale
  lastOpacity = normalizedOpacity
  lastColor = normalizedColor

  SendNuiConfig(false)
  SendNUIMessage({
    action = 'setCrosshair',
    visible = visible,
    target = target,
    style = currentStyle,
    scale = normalizedScale,
    opacity = normalizedOpacity,
    color = normalizedColor
  })
end

local function ApplyProfile(slot, force)
  slot = math.floor(ClampNumber(slot, 1, 5, activeProfile))
  EnsureProfiles()
  local profile = profiles[slot] or profiles[1]
  activeProfile = slot
  savedStyle = NormalizeStyle(profile.style)
  currentStyle = savedStyle
  savedScale = NormalizeScale(profile.scale)
  savedOpacity = NormalizeOpacity(profile.opacity)
  savedColor = NormalizeColor(profile.color)
  SaveLocalStyle(savedStyle); SaveLocalScale(savedScale); SaveLocalOpacity(savedOpacity); SaveLocalColor(savedColor)
  SendNuiConfig(true)
  SetCrosshairState(lastVisible or false, lastTarget or false, force or true)
end

local function FavoritesArray()
  local list = {}
  for style, enabled in pairs(favorites) do if enabled and validStyles[style] then list[#list+1] = style end end
  table.sort(list)
  return list
end

local function SetMenuState(state)
  menuOpen = state and true or false
  SetNuiFocus(menuOpen, menuOpen)
  currentWeaponKey = GetWeaponKey()
  SendNuiConfig(true)
  SendNUIMessage({
    action = 'setMenu',
    visible = menuOpen,
    style = savedStyle,
    scale = savedScale,
    opacity = savedOpacity,
    color = savedColor,
    activeProfile = activeProfile,
    profiles = profiles,
    favorites = FavoritesArray(),
    weaponProfiles = weaponProfiles,
    currentWeapon = currentWeaponKey
  })
  SetCrosshairState(lastVisible or false, lastTarget or false, true)
end

RegisterCommand('crosshair', function(_, args)
  local arg = tostring(args[1] or ''):lower()
  arg = styleAliases[arg] or arg
  if arg == 'on' then
    show = true; SaveLocalEnabled(true)
  elseif arg == 'off' then
    show = false; SaveLocalEnabled(false)
  elseif arg == 'menu' or arg == 'ui' or arg == 'settings' then
    SetMenuState(true); return
  elseif validStyles[arg] then
    EnsureProfiles()
    profiles[activeProfile] = NormalizeProfile(activeProfile, { style = arg, scale = savedScale, opacity = savedOpacity, color = savedColor })
    savedStyle = NormalizeStyle(arg); currentStyle = savedStyle; show = true
    SaveLocalEnabled(true); SaveLocalStyle(savedStyle)
    TriggerServerEvent('rs-crosshair:server:saveStyle', savedStyle, savedScale, savedOpacity, savedColor, activeProfile)
    SetCrosshairState(lastVisible or false, lastTarget or false, true)
    print(('[crosshair] style saved and enabled: %s'):format(savedStyle)); return
  else
    show = not show; SaveLocalEnabled(show)
  end
  if not show then SetCrosshairState(false, false, true) end
  print('[crosshair] ' .. (show and 'ON' or 'OFF'))
end, false)

RegisterCommand('crosshairmenu', function() SetMenuState(true) end, false)
RegisterCommand('crosshairui', function() SetMenuState(true) end, false)
RegisterCommand('crosshairprofile', function(_, args)
  local slot = tonumber(args[1])
  if slot and slot >= 1 and slot <= 5 then
    ApplyProfile(slot, true)
    TriggerServerEvent('rs-crosshair:server:saveStyle', savedStyle, savedScale, savedOpacity, savedColor, activeProfile)
    print(('[crosshair] applied Profile %d'):format(slot))
  else
    print('[crosshair] usage: /crosshairprofile 1-5')
  end
end, false)

RegisterNUICallback('previewStyle', function(data, cb)
  currentStyle = NormalizeStyle(data and data.style)
  if data and data.scale ~= nil then savedScale = NormalizeScale(data.scale) end
  if data and data.opacity ~= nil then savedOpacity = NormalizeOpacity(data.opacity) end
  if data and data.color ~= nil then savedColor = NormalizeColor(data.color) end
  SendNuiConfig(true)
  SetCrosshairState(lastVisible or false, lastTarget or false, true)
  cb({ ok = true })
end)

RegisterNUICallback('saveStyle', function(data, cb)
  activeProfile = math.floor(ClampNumber(data and data.profile, 1, 5, activeProfile))
  savedStyle = NormalizeStyle(data and data.style)
  currentStyle = savedStyle
  savedScale = NormalizeScale(data and data.scale)
  savedOpacity = NormalizeOpacity(data and data.opacity)
  savedColor = NormalizeColor(data and data.color)
  profiles[activeProfile] = NormalizeProfile(activeProfile, { style = savedStyle, scale = savedScale, opacity = savedOpacity, color = savedColor })
  show = true
  SaveLocalEnabled(true); SaveLocalStyle(savedStyle); SaveLocalScale(savedScale); SaveLocalOpacity(savedOpacity); SaveLocalColor(savedColor)
  TriggerServerEvent('rs-crosshair:server:saveStyle', savedStyle, savedScale, savedOpacity, savedColor, activeProfile)
  SendNuiConfig(true)
  SetMenuState(false)
  SetCrosshairState(lastVisible or false, lastTarget or false, true)
  cb({ ok = true, style = savedStyle, scale = savedScale, opacity = savedOpacity, color = savedColor, profile = activeProfile })
end)

RegisterNUICallback('toggleFavorite', function(data, cb)
  local style = NormalizeStyle(data and data.style)
  favorites[style] = data and data.favorite and true or nil
  TriggerServerEvent('rs-crosshair:server:setFavorite', style, favorites[style] == true)
  cb({ ok = true })
end)

RegisterNUICallback('bindWeaponProfile', function(data, cb)
  local slot = math.floor(ClampNumber(data and data.profile, 1, 5, activeProfile))
  currentWeaponKey = GetWeaponKey()
  weaponProfiles[currentWeaponKey] = slot
  TriggerServerEvent('rs-crosshair:server:saveWeaponProfile', currentWeaponKey, slot)
  cb({ ok = true, weapon = currentWeaponKey, profile = slot })
end)

RegisterNUICallback('unbindWeaponProfile', function(_, cb)
  currentWeaponKey = GetWeaponKey()
  weaponProfiles[currentWeaponKey] = nil
  TriggerServerEvent('rs-crosshair:server:clearWeaponProfile', currentWeaponKey)
  cb({ ok = true, weapon = currentWeaponKey })
end)

RegisterNUICallback('closeMenu', function(_, cb)
  ApplyProfile(activeProfile, true)
  SetMenuState(false)
  cb({ ok = true })
end)

RegisterNetEvent('rs-crosshair:client:loadStyle', function(style, scale, opacity, color)
  profiles[1] = NormalizeProfile(1, { style = style, scale = scale, opacity = opacity, color = color })
  ApplyProfile(1, true)
end)

RegisterNetEvent('rs-crosshair:client:loadSettings', function(entry)
  entry = type(entry) == 'table' and entry or {}
  activeProfile = math.floor(ClampNumber(entry.activeProfile, 1, 5, 1))
  profiles = {}
  for i = 1, 5 do profiles[i] = NormalizeProfile(i, entry.profiles and (entry.profiles[i] or entry.profiles[tostring(i)]) or {}) end
  favorites = {}
  if type(entry.favorites) == 'table' then
    for _, style in pairs(entry.favorites) do favorites[NormalizeStyle(style)] = true end
  end
  weaponProfiles = {}
  if type(entry.weaponProfiles) == 'table' then
    for weapon, slot in pairs(entry.weaponProfiles) do
      local s = tonumber(slot)
      if s and s >= 1 and s <= 5 then weaponProfiles[tostring(weapon)] = math.floor(s) end
    end
  end
  ApplyProfile(activeProfile, true)
end)

local function RotationToDirection(rot)
  local z = math.rad(rot.z); local x = math.rad(rot.x); local num = math.abs(math.cos(x))
  return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

local function IsValidPedTarget(entity, allowVehicleSeat)
  if not entity or entity == 0 then return false end
  if not DoesEntityExist(entity) then return false end
  if entity == PlayerPedId() then return false end
  if not IsEntityAPed(entity) then return false end

  -- TargetAnyPed is enabled by default so custom zombie ped models are accepted
  -- even when FiveM/GTA does not classify the model as a normal human ped.
  if not Config.TargetAnyPed and Config.HumanPedsOnly and not IsPedHuman(entity) then return false end

  if Config.RequireAliveTarget then
    if IsEntityDead(entity) or IsPedFatallyInjured(entity) or GetEntityHealth(entity) <= 0 then return false end
  end

  if Config.IgnorePedsInVehicles and not allowVehicleSeat and IsPedInAnyVehicle(entity, false) then return false end
  return true
end

local function VehicleHasValidOccupant(vehicle)
  if not Config.DetectVehicleOccupants then return false end
  if not vehicle or vehicle == 0 then return false end
  if not DoesEntityExist(vehicle) then return false end
  if GetEntityType(vehicle) ~= 2 then return false end

  -- Driver seat is -1. Passenger seats are 0 through maxPassengers - 1.
  -- Works for cars, trucks, boats, helicopters, planes and other vehicle classes.
  local maxPassengers = GetVehicleMaxNumberOfPassengers(vehicle) or 0
  for seat = -1, maxPassengers - 1 do
    local ped = GetPedInVehicleSeat(vehicle, seat)
    if ped and ped ~= 0 and IsValidPedTarget(ped, true) then
      return true
    end
  end

  return false
end

local function IsValidTargetEntity(entity)
  if IsValidPedTarget(entity, true) then return true end
  if VehicleHasValidOccupant(entity) then return true end
  return false
end

-- Shape tests are asynchronous. The old build created a ray and immediately read it
-- in the same frame, which can return a pending result and miss the ped. Keep one
-- capsule probe alive across frames, poll it until complete, and use Rockstar's direct
-- free-aim target native as an immediate first check.
local targetProbeHandle = 0
local targetProbeResult = false
local targetProbeHitAt = 0

local function ResetTargetProbe()
  targetProbeHandle = 0
  targetProbeResult = false
  targetProbeHitAt = 0
end

local function StartTargetProbe()
  local camCoord = GetGameplayCamCoord()
  local camRot = GetGameplayCamRot(2)
  local dir = RotationToDirection(camRot)
  local dst = vector3(
    camCoord.x + (dir.x * Config.RayDistance),
    camCoord.y + (dir.y * Config.RayDistance),
    camCoord.z + (dir.z * Config.RayDistance)
  )

  -- A tiny capsule is more forgiving around arms, legs and thin zombie silhouettes
  -- than a zero-width ray, while world/vehicle collisions still block the check.
  if StartShapeTestCapsule then
    targetProbeHandle = StartShapeTestCapsule(
      camCoord.x, camCoord.y, camCoord.z,
      dst.x, dst.y, dst.z,
      Config.TargetRayRadius,
      511,
      PlayerPedId(),
      7
    )
  else
    targetProbeHandle = StartShapeTestRay(
      camCoord.x, camCoord.y, camCoord.z,
      dst.x, dst.y, dst.z,
      511,
      PlayerPedId(),
      7
    )
  end
end

local function PollTargetProbe()
  if targetProbeHandle ~= 0 then
    local status, hit, _, _, entityHit = GetShapeTestResult(targetProbeHandle)

    -- 2 = complete, 1 = pending, 0 = invalid/finished handle.
    if status == 2 then
      targetProbeHandle = 0
      targetProbeResult = (hit == true or hit == 1) and IsValidTargetEntity(entityHit)
      if targetProbeResult then targetProbeHitAt = GetGameTimer() end
    elseif status == 0 then
      targetProbeHandle = 0
      targetProbeResult = false
      targetProbeHitAt = 0
    end
  end

  if targetProbeHandle == 0 then StartTargetProbe() end

  if targetProbeResult then
    return (GetGameTimer() - targetProbeHitAt) <= Config.TargetHoldMs
  end
  return false
end

local function IsAimingAtPedBody()
  local playerId = PlayerId()
  if Config.ShowOnlyWhileAiming and not IsPlayerFreeAiming(playerId) then
    ResetTargetProbe()
    return false
  end

  -- Fast path: Rockstar already knows the exact entity under the weapon aim.
  local hasTarget, aimedEntity = GetEntityPlayerIsFreeAimingAt(playerId)
  if hasTarget and IsValidTargetEntity(aimedEntity) then
    targetProbeResult = true
    targetProbeHitAt = GetGameTimer()
    return true
  end

  -- Reliable body-edge fallback: asynchronous camera capsule raycast.
  return PollTargetProbe()
end

local function ShowHitmarker(kill, text)
  if Config.Hitmarker and Config.Hitmarker.Enabled == false then return end
  SendNUIMessage({ action = 'hitmarker', kill = kill and true or false, text = text or (kill and 'KILL' or 'HIT') })
end
exports('ShowHitmarker', ShowHitmarker)
RegisterNetEvent('rs-crosshair:client:hitmarker', function(kill, text) ShowHitmarker(kill, text) end)

CreateThread(function()
  Wait(500)
  local hasLocalProfile = HasLocalProfile()
  show = LoadLocalEnabled()
  savedStyle = LoadLocalStyle(); savedScale = LoadLocalScale(); savedOpacity = LoadLocalOpacity(); savedColor = LoadLocalColor()
  profiles[1] = NormalizeProfile(1, { style = savedStyle, scale = savedScale, opacity = savedOpacity, color = savedColor })
  currentStyle = savedStyle
  SendNuiConfig(true)
  SetCrosshairState(false, false, true)
  -- Pass the durable client KVP values as a one-time migration fallback. Older
  -- server saves had no revision marker, and a failed/stale default record must
  -- not replace the crosshair the player already saved on this machine.
  TriggerServerEvent('rs-crosshair:server:requestStyle', hasLocalProfile and {
    style = savedStyle,
    scale = savedScale,
    opacity = savedOpacity,
    color = savedColor
  } or nil)

  while true do
    local wait = Config.IdleWait
    local playerId = PlayerId()
    local aiming = IsPlayerFreeAiming(playerId)
    local shouldShow = show and (not Config.ShowOnlyWhileAiming or aiming)

    if Config.EnableWeaponProfiles then
      local weaponKey = GetWeaponKey()
      if weaponKey ~= lastWeaponKey then
        lastWeaponKey = weaponKey
        currentWeaponKey = weaponKey
        SendNUIMessage({ action = 'setWeapon', weapon = currentWeaponKey })
        local boundProfile = weaponProfiles[currentWeaponKey]
        if boundProfile and not menuOpen then ApplyProfile(boundProfile, true) end
      end
    end

    if shouldShow and not menuOpen then
      wait = 0
      SetCrosshairState(true, IsAimingAtPedBody(), false)
    else
      ResetTargetProbe()
      SetCrosshairState(false, false, false)
    end
    Wait(wait)
  end
end)
