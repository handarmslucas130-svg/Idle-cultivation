# Studio Pipeline — Idle Cultivation

This pipeline turns the studio mission into commands. It does not implement
mechanics. It proposes the next backlog, prepares image briefs, audits icons,
recommends skills and appends empty checklist items.

## One command

```bash
python3 tools/studio/run_studio.py --update-checklist
```

The command runs these steps in order:

| Step | File | What it does |
|---|---|---|
| Agent sync | `tools/studio/sync_agents.py` | Writes one role doc per account skill and a checked role section in `CHECKLIST.md`. |
| Mechanics agent | `tools/studio/mechanics_agent.py` | Suggests mechanics that are not in `CHECKLIST.md`, `game_manager.gd` or `helper_service.gd`. |
| Image briefs | `tools/studio/image_agent.py briefs` | Prints the prompt and audit rule for each new mechanic icon. |
| Image audit | `tools/studio/image_agent.py audit ... --strict` | Checks recent icons: 128x128, RGBA, real transparency. |
| Checklist agent | `tools/studio/checklist_agent.py` | Appends empty `S#` items with image brief and audit requirement. |
| Skill scout | `tools/studio/skill_scout.py` | Recommends skills for the next step from the current backlog. |

## Run each part alone

```bash
python3 tools/studio/sync_agents.py
python3 tools/studio/sync_agents.py --check
python3 tools/studio/mechanics_agent.py
python3 tools/studio/mechanics_agent.py --json
python3 tools/studio/image_agent.py briefs
python3 tools/studio/image_agent.py audit assets/images/icon_dao_harmony.png --strict
python3 tools/studio/image_agent.py audit --all
python3 tools/studio/skill_scout.py
python3 tools/studio/checklist_agent.py --dry-run
python3 tools/studio/checklist_agent.py
```

## Rules

- The account-skill roles come from `tools/studio/roles.json`. `sync_agents.py` writes `docs/agents/` and the checked `## Studio roles` section.
- New items go to `CHECKLIST.md` under `## Ideias / revisão — Studio`.
- New items have an empty box. Nothing gets an `x` before it is built and tested.
- The mechanics agent checks names and ids against the checklist and game code.
  It skips a candidate when the name or id already exists.
- The checklist agent only appends. It does not edit checked items.
- Running the pipeline again does not duplicate items. It only updates the
  `Última execução` line.
- The image agent can optimize a raw image:
  `python3 tools/studio/image_agent.py optimize raw.jpg --name icon_new`.
- The skill scout only recommends. A human or the main agent approves and
  installs skills.
- OpenRouter only executes delegated tasks. This pipeline runs locally.

## Next step

Pick the first empty `S#` item in `CHECKLIST.md`. Implement it with the normal
pattern: logic, cost and multiplier, save state and migration, scene and radial
menu entry, EN/PT translations, audited 128x128 RGBA icon, effect test and
persistence test. Then run the full suite and push.
