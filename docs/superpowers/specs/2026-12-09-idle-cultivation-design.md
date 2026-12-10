# Idle Cultivation — Design Doc

Date: 2026-12-09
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
Qi Condensation -> Foundation Establishment -> Core Formation -> Nascent Soul -> Spirit Severing -> (prestige unlocks)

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