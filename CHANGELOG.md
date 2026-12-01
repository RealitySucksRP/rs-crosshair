# Changelog

## 1.0.4 - Open-source release

- Releases the readable source under the MIT license.
- Excludes live player settings from distribution and ignores generated settings in Git.
- Corrects documentation for default targeting and optional SQL persistence.
- No gameplay or persistence logic changes.

## 1.0.3 - Managed-host player-key hotfix

- Restores the local `GetPlayerKey` helper accidentally omitted during the v1.0.2 persistence refactor.
- Fixes fatal errors on settings request/save while keeping SQL managed-host persistence unchanged.
- Adds a regression check that requires the helper to be defined before every event handler uses it.

## 1.0.2 - Managed-host persistence

- Adds optional oxmysql persistence with automatic table creation and migration from the existing JSON save.
- Keeps one canonical standalone build for Qbox, QBCore, ESX, and vanilla FiveM.
- Detects read-only managed hosts and stops the old 5-second JSON retry/log-spam loop.
- Falls back safely to memory + client KVP if both SQL and resource-file writes are unavailable, while periodically retrying SQL.
- Keeps a JSON mirror on writable hosts for portability.

## 1.0.1 - Durable player settings

- Preserves an existing client-side crosshair when migrating an older or stale
  server settings record, then makes that migrated record authoritative.
- Flushes explicit profile/style saves immediately so they survive a server or
  resource restart.
- Checks and reports JSON encoding or resource-file write failures while
  retaining unsaved changes for retry.
- Flushes queued favorites and weapon bindings when a player disconnects.
