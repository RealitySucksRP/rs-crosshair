Config = Config or {}

-- Main behavior
Config.RayDistance = 250.0

-- Red-on-body target detection
-- Tiny capsule radius catches arms/legs/body edges better than a zero-width ray.
Config.TargetRayRadius = 0.12
-- Keeps the red state stable while the asynchronous ray finishes its next frame.
Config.TargetHoldMs = 80
Config.RequireAliveTarget = true
-- Keep this true for players, normal NPCs, and custom zombie ped models.
Config.TargetAnyPed = true
-- Legacy stricter option. Only used when TargetAnyPed is false.
Config.HumanPedsOnly = false
-- When aiming at an occupied car, truck, boat, helicopter, plane, or any vehicle,
-- turn red if there is a live NPC/player inside. Empty vehicles stay normal color.
Config.DetectVehicleOccupants = true
Config.ShowOnlyWhileAiming = true
Config.EnabledByDefault = true
Config.DefaultStyle = 'dot' -- Little sphere/dot shown for new players until they choose another style.
Config.IdleWait = 250


-- Player settings persistence
-- auto   = use oxmysql when it is present and ready; otherwise use JSON.
-- sql    = prefer oxmysql and keep retrying if the database is temporarily unavailable.
-- json   = force player_crosshair_settings.json (best for writable local/self-hosted servers).
-- memory = no server-side persistence; client KVP still preserves each player's local settings.
-- No manual SQL import is required: the table is created automatically.
Config.Persistence = {
  mode = 'auto',
  table = 'rs_crosshair_settings',
  flushIntervalMs = 5000,
  sqlRecoveryMs = 30000,
  mirrorJson = true, -- keeps a portable JSON copy when the resource folder is writable
}

-- Keep this false so direct aim on a ped seated inside a vehicle/aircraft can still trigger red.
-- Vehicle shells are handled separately by Config.DetectVehicleOccupants above.
Config.IgnorePedsInVehicles = false

-- PLAYER SIZE + OPACITY (adjustable live from the menu sliders)
-- These are just the starting values. Each player's own choice is saved.
Config.DefaultScale = 1.00      -- 1.00 = normal, 1.50 = 50% bigger, 0.75 = 25% smaller
Config.DefaultOpacity = 1.00    -- 1.00 = solid, 0.50 = half see-through

-- Starting crosshair color (hex). Players pick their own from the color wheel.
-- Red stays reserved for the automatic on-target flash, so avoid pure red here.
Config.DefaultColor = '#ffffff'

-- Slider limits so nobody can make it invisible or fill the screen.
Config.MinScale = 0.50
Config.MaxScale = 2.00
Config.MinOpacity = 0.20
Config.MaxOpacity = 1.00

-- Optional master size on top of everything (leave at 1.00 normally).
Config.GlobalScale = 1.00

-- EASY SIZE TUNING
-- 1.00 = default size, 0.50 = 50% smaller, 1.25 = 25% bigger.
-- Change only these numbers if a reticle feels too big or too small.
-- These values control the real weapon reticle and the menu previews.
Config.ReticleScale = {
  gravity = 1.00,
  dot = 1.00,
  minidot = 1.00,
  microplus = 1.00,
  focusdot = 1.00,
  quadgap = 1.00,
  dotburst = 1.00,
  centerpoint = 1.00,
  opencircle = 1.00,
  dotcross = 1.00,
  doubletap = 1.00,
  shotgun = 1.00,
  thinx = 1.00,
  diamond = 1.00,
  boxdot = 1.00,
  duckhunt = 1.00,
  classic = 1.00,
  tcross = 1.00,
  chevron = 1.00,
  sniper = 1.00,
  arc = 1.00,
  pixelbracket = 1.00,
  railcross = 1.00,
  hollowdot = 1.00,
  location = 1.00,
  xring = 1.00,
  gravityring = 1.00,
  targetring = 1.00,
  triprong = 1.00,
  hex = 1.00,
  tacticalbox = 1.00,
  compass = 1.00,
  bullseye = 1.00,
  combat = 1.00,
  circlecross = 1.00,
  objective = 1.00,
  anglelock = 1.00,
  bracketring = 1.00,
  depthfocus = 1.00,
  neonv = 1.00,
  animated = 0.50,
  accuracy = 1.00,
  segmented = 1.00,
  radar = 1.00,
  pulse = 1.00,
  scanner = 1.00,
  pulsecross = 1.00,
  orbit = 1.00,
  chroma = 1.00,
  bloomring = 1.00,
  scanline = 1.00,
  glitchlock = 1.00,
}


-- Theme colors / menu framing. These feed CSS variables so owners can reskin without editing NUI CSS.
Config.Theme = {
  -- Menu branding: put your own server/community name here.
  menuKicker = 'REALITY SUCKS RP',
  menuTitle = 'Crosshair Builder',

  accentRed = '#ff2424',
  accentOrange = '#ff8b16',
  accentCyan = '#23e7ff',
  -- Neon-blue phone bezel around the menu (matches the phone-frame reference).
  panelBorder = 'rgba(56, 202, 255, 0.85)',
  panelWidth = '560px',
  -- Menu wallpaper fade. 0.45 keeps the picture visible but clearly faded.
  backgroundOpacity = '0.45',
  backgroundBrightness = '1.08'
}

-- Optional player weapon profiles. When true, a player can bind their current weapon
-- to Profile 1-5 from the menu. Unbound weapons keep the normal active profile.
Config.EnableWeaponProfiles = true

-- Starter hitmarker / killmarker API. Disabled automatic detection by design;
-- other combat resources can trigger: TriggerEvent('rs-crosshair:client:hitmarker', false)
Config.Hitmarker = {
  Enabled = true,
  ShowKillText = true
}
