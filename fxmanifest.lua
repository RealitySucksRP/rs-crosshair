fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'rs-crosshair'
author 'Reality Sucks RP'
description 'Standalone crosshair builder: 52 pure-CSS reticles, color wheel, size/opacity sliders, 5 profiles, weapon binding, red on-target flash'
version '1.0.4'

ui_page 'html/index.html'

-- Explicit list only. Never add player_crosshair_settings.json here:
-- files{} entries are downloaded by every client, and the settings file
-- contains player license identifiers. The server reads/writes it via
-- LoadResourceFile/SaveResourceFile, which need no manifest entry.
files {
  'html/index.html',
    'html/rs-uiscale.js',
  'html/style.css',
  'html/app.js',
  'html/assets/menu-background.png',
  'html/assets/menu-bg-eye.jpg'
}

shared_script 'config.lua'
client_scripts { 'client.lua' }
server_scripts { 'server.lua' }
