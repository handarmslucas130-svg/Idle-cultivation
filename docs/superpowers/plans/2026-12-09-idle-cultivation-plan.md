# Idle Cultivation — Implementation Plan

## Phase 1: Project scaffold
1. Create Godot 4 project (`project.godot`) with display settings.
2. Create folder structure: scenes/, scripts/, assets/, tools/, docs/.
3. Add autoloads: GameManager, SaveManager, InputManager, AudioManager.

## Phase 2: Core data
4. Implement BigNumber helper (or use float with formatting).
5. Define Realm data (name, max level, breakthrough cost, multiplier).
6. Define Upgrade data (id, cost, effect, level).

## Phase 3: Cultivation loop
7. Main scene: Qi label, cultivate button, realm/level label, breakthrough button.
8. Click gain: add Qi on button press (with input action).
9. Passive gain: timer adds Qi per second based on disciples/upgrades.
10. Level up: spend Qi to increase level (cost scaling).
11. Breakthrough: at max level, pay cost, advance realm, apply multiplier.

## Phase 4: Upgrades and sect
12. Upgrades scene: list upgrades, purchase with Qi, apply effects.
13. Sect scene: hire disciples (passive gain), sect bonuses.

## Phase 5: Save system
14. Implement capture_state/apply_state.
15. Atomic save with version and .bak.
16. Autosave timer (60s).
17. Load on startup with migration.
18. Save round-trip test script.

## Phase 6: UI and input
19. Settings scene: audio sliders, rebind, reset.
20. Rebind screen with conflict detection.
21. Screen stack (push/pop) for overlays.
22. Safe area inset for mobile.
23. Gamepad focus on all screens.

## Phase 7: Performance and polish
24. Object pooling for floating numbers.
25. Frame stats tool script.
26. Binding audit tool script.
27. Audio buses and SFX.

## Phase 8: Testing
28. Headless save round-trip test.
29. Headless binding audit.
30. Headless frame stats.
31. User device test (gamepad, mobile, crash recovery).