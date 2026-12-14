#!/usr/bin/env python3
"""Skill scout: recommend skills for the next studio step.

The scout reads the local project state. It does not install anything. A
human or the main agent installs the approved skills.

Run:
    python3 tools/studio/skill_scout.py
    python3 tools/studio/skill_scout.py --json
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

CATALOG = [
    {
        "name": "create-game-assets",
        "reason": "novos itens do backlog exigem ícones auditados",
        "trigger": "empty_mechanics",
    },
    {
        "name": "save-systems",
        "reason": "cada mecânica nova precisa de estado e migração de save",
        "trigger": "empty_mechanics",
    },
    {
        "name": "game-ui-ux",
        "reason": "cada mecânica nova precisa de cena e entrada no menu radial",
        "trigger": "empty_mechanics",
    },
    {
        "name": "performance-optimization",
        "reason": "medir _process e pools depois de novas telas",
        "trigger": "many_scripts",
    },
    {
        "name": "audio-design",
        "reason": "telas novas precisam de feedback sonoro consistente",
        "trigger": "many_screens",
    },
]


def empty_mechanics() -> int:
    text = (ROOT / "CHECKLIST.md").read_text(encoding="utf-8")
    return sum(1 for line in text.splitlines() if line.startswith("- [ ] "))


def main() -> int:
    parser = argparse.ArgumentParser(description="Recommend skills from project gaps")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    scripts = len(list((ROOT / "scripts").glob("*.gd")))
    scenes = len(list((ROOT / "scenes").glob("*.tscn")))
    empty = empty_mechanics()

    recommendations = []
    seen = set()
    for item in CATALOG:
        needed = False
        if item["trigger"] == "empty_mechanics" and empty > 0:
            needed = True
        if item["trigger"] == "many_scripts" and scripts >= 80:
            needed = True
        if item["trigger"] == "many_screens" and scenes >= 80:
            needed = True
        if needed and item["name"] not in seen:
            seen.add(item["name"])
            recommendations.append({"name": item["name"], "reason": item["reason"]})

    payload = {
        "empty_mechanics": empty,
        "scripts": scripts,
        "scenes": scenes,
        "recommendations": recommendations,
        "installed": False,
    }
    if args.json:
        print(json.dumps(payload, ensure_ascii=False, indent=2))
        return 0

    print(f"SKILL_SCOUT mecanicas_pendentes={empty} scripts={scripts} telas={scenes}")
    for i, item in enumerate(recommendations, 1):
        print(f"{i}. {item['name']}: {item['reason']}")
    if not recommendations:
        print("Nenhuma skill nova necessaria nesta rodada.")
    print("Nada instalado nesta rodada. A instalacao precisa de aprovacao.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
