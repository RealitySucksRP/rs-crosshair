# RS Crosshair Builder

![RS Crosshair Builder — Miami edition](docs/images/rs-release-cover.webp)

**FREE | FULL SOURCE | NO ESCROW | GTA V LEGACY AND ENHANCED**

[Download ZIP](https://github.com/RealitySucksRP/rs-crosshair/releases/latest/download/rs-crosshair.zip) | [CFX Forum](https://forum.cfx.re/t/free-rs-crosshair-52-aiming-gun-dots-weapon-profiles-live-target-reticle-ads/5417785) | [Tebex store](https://reality-sucks-rp-webstore.tebex.io/) | [Website](https://realitysucksrp.github.io/) | [Discord](https://discord.gg/e9V3rPHySx) | [YouTube](https://www.youtube.com/@RealitySucks_Scripts) | [Free scripts](https://reality-sucks-rp-webstore.tebex.io/category/free-scripts) | [GitHub](https://github.com/RealitySucksRP/rs-crosshair)

Release: 1.0.4

## Framework compatibility

`rs-crosshair` is one canonical standalone resource for **GTAV Legacy and Enhanced**. It does not depend on Qbox, QBCore, ESX, or an inventory framework, so the same folder can be used on any of them.

Server-side persistence is also portable: `Config.Persistence.mode = 'auto'` uses oxmysql when it is present and ready, otherwise it falls back to the resource JSON file. On managed/read-only hosts, SQL avoids resource-folder write failures. Client KVP remains an additional local fallback.

Standalone FiveM crosshair builder. Players open an in-game menu, pick from **52 pure-CSS reticles**, tune size, opacity, and color with a color wheel, save up to **5 profiles**, and optionally bind profiles to specific weapons. The crosshair is white (or the player's chosen color) normally and **flashes red automatically when aiming at a live NPC or player body** ; by default, occupied vehicles and seated living peds can also trigger the red state. Empty vehicles and props do not.

**Free and full source — MIT license, no escrow.** See [LICENSE.md](LICENSE.md).

## Features

- 52 reticle styles across 4 categories (Simple / Classic / Tactical / Animated), all pure CSS — no image assets, nothing can ever render as a broken icon
- Live preview, search, category filters, and per-player favorites
- Color wheel + swatches with hex readout (red stays reserved for the on-target flash)
- Size and opacity sliders with min/max limits set in config
- 5 saved profiles per player + optional per-weapon profile binding
- Red-on-body targeting via camera raycast with free-aim fallback; ignores dead peds by default and supports occupied vehicle/aircraft detection (configurable)
- Hitmarker / killmarker API for your combat resources (no automatic detection — you trigger it)
- Dual persistence: instant client KVP plus server-side SQL when oxmysql is available, with JSON fallback on writable hosts
- Server-side validation and clamping of every value a client sends, per-player event rate limiting, debounced disk writes
- Fully rebrandable menu (name, title, colors, panel width, background fade) from `config.lua` — no HTML/CSS editing needed
- Standalone: no framework dependencies (works with ESX, QBCore, QBox, or vanilla)

## Installation

1. Drop the `rs-crosshair` folder into your server's `resources` directory.
2. Add to your `server.cfg`:
   ```
   ensure rs-crosshair
   ```
3. Restart the server (or `refresh` + `ensure rs-crosshair`).

No required framework dependencies and no manual SQL import. oxmysql is optional; when available, `auto` mode creates/uses `rs_crosshair_settings` automatically.

## Commands

| Command | What it does |
|---|---|
| `/crosshairmenu` (or `/crosshairui`, `/crosshair menu`) | Opens the Crosshair Builder |
| `/crosshair` | Toggles the crosshair on/off |
| `/crosshair on` / `/crosshair off` | Explicit enable/disable |
| `/crosshair <style>` | Quick-applies a style (e.g. `/crosshair classic`, `/crosshair radar`) |
| `/crosshairprofile 1-5` | Switches to a saved profile |

## Configuration (`config.lua`)

| Option | Default | Notes |
|---|---|---|
| `Config.DefaultStyle` | `'dot'` | Style new players see first |
| `Config.DefaultScale` / `DefaultOpacity` / `DefaultColor` | `1.0` / `1.0` / `'#ffffff'` | Starting look |
| `Config.MinScale` / `MaxScale` / `MinOpacity` / `MaxOpacity` | `0.5–2.0` / `0.2–1.0` | Slider limits |
| `Config.ShowOnlyWhileAiming` | `true` | Hide the reticle unless free-aiming |
| `Config.IgnorePedsInVehicles` | `false` | Controls direct targeting of seated peds |
| `Config.DetectVehicleOccupants` | `true` | Occupied vehicles can trigger red |
| `Config.TargetAnyPed` | `true` | Allows custom zombie ped models | 
| `Config.HumanPedsOnly` / `RequireAliveTarget` | `false` / `true` | Human-only filter (when TargetAnyPed is false) and living-target requirement |
| `Config.RayDistance` | `250.0` | Targeting raycast length |
| `Config.ReticleScale` | all `1.00` | Per-style base size multiplier |
| `Config.GlobalScale` | `1.00` | Master size multiplier |
| `Config.EnableWeaponProfiles` | `true` | Allow binding weapons to profiles |
| `Config.Hitmarker` | enabled | Starter hitmarker/killmarker API |
| `Config.Persistence.mode` | `'auto'` | SQL via oxmysql when ready, otherwise JSON/memory fallback |

### Branding / theme

Everything visual about the menu frame is in `Config.Theme`:

```lua
Config.Theme = {
  menuKicker = 'YOUR SERVER NAME',   -- small red line above the title
  menuTitle  = 'Crosshair Builder',  -- big title
  panelBorder = 'rgba(56, 202, 255, 0.85)',  -- neon phone-bezel color
  panelWidth = '560px',
  backgroundOpacity = '0.45',        -- menu wallpaper fade
  backgroundBrightness = '1.08',
  -- accent colors...
}
```

To change the menu wallpaper, replace `html/assets/menu-bg-eye.jpg`.

## Hitmarker API (for your combat/damage resources)

The resource ships a hitmarker/killmarker overlay but deliberately does **not** auto-detect hits — trigger it from your own damage logic:

```lua
-- export
exports['rs-crosshair']:ShowHitmarker(false)          -- hit
exports['rs-crosshair']:ShowHitmarker(true, 'KILL')   -- kill + text

-- or client event
TriggerEvent('rs-crosshair:client:hitmarker', true, 'HEADSHOT')
```

## Data storage

Player settings are keyed by player identifier. In the default `auto` mode, the resource uses the SQL table `rs_crosshair_settings` whenever oxmysql is present and ready. The table is created automatically; no manual SQL import is required.

Existing `player_crosshair_settings.json` data is still read and automatically migrated into SQL. On writable hosts the JSON file is also kept as a portable mirror. If SQL is unavailable, JSON remains the server-side fallback. If both SQL and resource-file writes are unavailable, the resource keeps changes in memory without log spam while client KVP continues to preserve the player's local profile.

## Adding your own reticle styles

1. Add an entry to `STYLE_DEFS` in `html/app.js` (key, name, description, category, layer markup).
2. Add the matching CSS layer block + size variable in `html/style.css`.
3. Add the key to `validStyles` in **both** `client.lua` and `server.lua`.
4. Add a `Config.ReticleScale` entry.

## Performance

- Idle (not aiming): one check every 250 ms (`Config.IdleWait`)
- While aiming: per-frame raycast for the red-on-target flash (standard for this class of resource)
- Server: writes are debounced (5 seconds by default); SQL recovery is rate-limited and read-only JSON failures do not retry every frame/flush

## Support

Report reproducible issues through the Reality Sucks RP community or the public repository issue tracker when available. Do not include player identifiers or private settings files.

## License

MIT. Retain the copyright and license notice when redistributing the software.

## Upgrading and contributing

Preserve your existing server-side settings JSON and SQL table when updating. Never commit or distribute live player settings. The release ZIP intentionally omits generated player data.

Run the included static regression checks with `node --test tests/persistence-regressions.test.js`.


[Original package README](PACKAGE-README.md)
