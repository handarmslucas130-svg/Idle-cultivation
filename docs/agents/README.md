# Studio Agents

Every account skill has one role doc. The source is `tools/studio/roles.json`.
Run `python3 tools/studio/sync_agents.py` after a skill change.

| Role | Skill | Responsibility |
|---|---|---|
| [Coordinator](coordinator.md) | `idle-cultivation-coordinator` | Break the mission into stages, choose the next open checklist item, and keep every role unblocked. |
| [Producer](producer.md) | `idle-cultivation-producer` | Scope, schedule, and accept studio deliveries. |
| [Mechanics Designer](mechanics-designer.md) | `idle-cultivation-mechanics-designer` | Suggest and implement cultivation mechanics that add a real player decision. |
| [Image Optimizer](image-optimizer.md) | `idle-cultivation-image-optimizer` | Generate, optimize, and audit the images required by each mechanic. |
| [Artist](artist.md) | `idle-cultivation-artist` | Set art direction and produce consistent icons and backgrounds. |
| [Skill Scout](skill-scout.md) | `idle-cultivation-skill-scout` | Find capability gaps and recommend or install skills for the next step. |
| [Game Designer](game-designer.md) | `idle-cultivation-game-designer` | Define the core loop, progression, rewards, and player experience. |
| [Balance Designer](balance-designer.md) | `idle-cultivation-balance-designer` | Tune costs, multipliers, progression curves, and soft-lock risk. |
| [Systems Designer](systems-designer.md) | `idle-cultivation-systems-designer` | Design system interactions, data flow, and failure modes. |
| [Gameplay Programmer](gameplay-programmer.md) | `idle-cultivation-gameplay-programmer` | Implement mechanics and systems in GDScript. |
| [Code Reviewer](code-reviewer.md) | `idle-cultivation-code-reviewer` | Review modularity, Godot 4 patterns, performance, and security. |
| [QA Tester](qa-tester.md) | `idle-cultivation-qa-tester` | Cover new behaviour, detect regressions, and check release quality. |
| [QA](qa.md) | `idle-cultivation-qa` | Legacy QA role for old delegations; use qa-tester for new work. |
| [Audio Designer](audio-designer.md) | `idle-cultivation-audio-designer` | Manage buses, fades, music, SFX, and audio quality. |
| [Localization](localization.md) | `idle-cultivation-localization` | Manage English and Portuguese strings through CSV and tr(). |
| [Performance Engineer](performance-engineer.md) | `idle-cultivation-performance` | Measure and optimize frame budget and _process usage. |
| [Build and Release](build-release.md) | `idle-cultivation-build` | Manage CI, Android export, keystore, and artifacts. |
| [UX Designer](ux-designer.md) | `idle-cultivation-ux` | Design safe-area layout, gamepad focus, landscape, and usability. |
| [Economy Designer](economy.md) | `idle-cultivation-economy` | Model sources, sinks, rewards, and currency flow. |
| [Narrative Designer](narrative-designer.md) | `idle-cultivation-narrative-designer` | Create lore, flavor text, event copy, achievements, and dialogue. |
| [Analytics Engineer](analytics-engineer.md) | `idle-cultivation-analytics-engineer` | Define progression metrics, funnels, and retention telemetry. |
| [Monetization Designer](monetization-designer.md) | `idle-cultivation-monetization-designer` | Design IAP, ads, and premium currency without pay-to-win. |
| [Backend Engineer](backend-engineer.md) | `idle-cultivation-backend-engineer` | Plan cloud save, leaderboards, and sync. The project has no server yet. |
| [Accessibility Specialist](accessibility-specialist.md) | `idle-cultivation-accessibility-specialist` | Ensure contrast, text size, screen-reader names, and colorblind support. |
