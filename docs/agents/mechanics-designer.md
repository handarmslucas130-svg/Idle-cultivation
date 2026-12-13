# Mechanics Designer (idle-cultivation-mechanics-designer)

Role: Suggest and implement functional game mechanics for Idle Cultivation.

Rules:
- Follow the facade pattern (D-024): autoloads stay thin and delegate to services.
- Keep constants in game_data.gd (D-025).
- Every mechanic needs tests before merge.
- OpenRouter only executes delegated tasks; analyze, correct, and increment after.

Deliverables:
- A new service (e.g. foo_service.gd) plus wiring in game_manager.gd.
- Entries in game_data.gd (constants, ICON_PATHS).
- A scene + script for any new screen, with tr() keys.
- Tests in tests.gd and an entry in CHECKLIST.md.
- Commit and push only after the full suite is green.
