# Idle Cultivation — Design Doc

Date: 2026-12-09
Updated: 2026-12-13 (14 realms, see Progression)
Engine: Godot 4.7
Scope: Full project (single-player idle game)

## Intent
Create an idle cultivation game where the player generates Qi, breaks through cultivation realms, and unlocks systems (disciples, alchemy, sect) with prestige.

## Goals
- Idle loop: click gain + passive gain.
- Realm progression with breakthrough costs and permanent multipliers.
- Save/load with versioned JSON, atomic writes, autosave.
- Responsive UI for desktop and mobile.
- Rebindable input with conflict detection.

## Non-goals
- Multiplayer, real-money purchases, 3D graphics, external asset packs.

## Core loop
1. Player taps/clicks to gain Qi.
2. Passive gain from disciples and upgrades.
3. Spend Qi to level up current realm.
4. At max level, pay breakthrough cost to advance realm (permanent multiplier).
5. Unlock new systems at specific realms.
6. Prestige (rebirth) resets progress for Karma multipliers.

## Screens
- Main: Qi bar, cultivate button, realm/level, breakthrough button.
- Upgrades: click and passive upgrades list.
- Sect: disciples, sect bonuses.
- Settings: audio, save, reset, rebind.

## Progression (realms)

Fourteen realms, in order. Each realm has a level cap, breakthrough cost and permanent
multiplier. Costs start at 100 Qi and multiply by 10 per realm; the last costs 10^15.

| # | Realm | Levels | Sub-realms | Cost | Multiplier |
|---|---|---|---|---|---|
| 1 | Qi Condensation | 13 | none | 100 | 2 |
| 2 | Foundation Establishment | 3 | Initial, Intermediate, Final | 10^3 | 3 |
| 3 | Core Formation | 3 | Initial, Intermediate, Final | 10^4 | 5 |
| 4 | Nascent Soul | 3 | Initial, Intermediate, Final | 10^5 | 8 |
| 5 | Divine Transformation | 3 | Initial, Intermediate, Final | 10^6 | 12 |
| 6 | Void Refinement | 3 | Initial, Intermediate, Final | 10^7 | 20 |
| 7 | Body Integration | 3 | Initial, Intermediate, Final | 10^8 | 35 |
| 8 | Grand Ascension | 3 | Initial, Intermediate, Final | 10^9 | 50 |
| 9 | Tribulation Transcendence | 1 | none | 10^10 | 80 |
| 10 | True Immortal | 4 | Initial, Intermediate, Final, Peak | 10^11 | 120 |
| 11 | Golden Immortal | 3 | Initial, Intermediate, Final | 10^12 | 180 |
| 12 | Taiyi Jade Immortal | 3 | Initial, Intermediate, Final | 10^13 | 250 |
| 13 | Great Luo | 3 | Initial, Intermediate, Final | 10^14 | 350 |
| 14 | Dao Ancestor | 1 | none | 10^15 | 500 |

Rules:
- Prestige unlocks after the last realm is at max level. It resets Qi, realm, level, disciples,
  upgrades, beasts, guild and techniques. Only prestige and memory multipliers grow.
- A save stores `realm_index` and `level`. On load both are clamped to the table, so an old save
  with level 10 at index 6 shows level 3, and an index above 13 falls to Dao Ancestor.
- The UI shows the realm and its sub-realm, for example `Foundation Establishment - Intermediate`.
- Source of truth: `scripts/game_manager.gd`, `REALMS` and `realm_stage_name()`.

## Save system
- JSON with `version` int.
- Atomic write: temp → .bak → rename.
- Autosave every 60s in dedicated slot.
- Migrations per version.

## UI rules
- Anchors and containers; no hard-coded positions.
- Stretch: canvas_items, aspect expand, 1080x1920 portrait reference.
- Event-driven HUD via signals.
- Gamepad focus on every screen.
- Safe area inset on mobile.

## Input
- Named actions in InputMap (cultivate, navigate_up/down/left/right, confirm, back).
- Physical keycodes for AZERTY/Dvorak.
- Rebind with conflict detection and persistence.
- Press buffer for rapid clicks.

## Performance
- Budget: 16.67 ms/frame @60 FPS.
- Avoid per-frame allocations; pool floating numbers.
- Batch UI with atlas.
- Profile before optimizing.

## Success criteria
- Game runs at 60 FPS on desktop with uncapped frame time < 16.67 ms.
- Save survives crash and version migration.
- All menus navigable by gamepad.
- Rebind persists across restart.