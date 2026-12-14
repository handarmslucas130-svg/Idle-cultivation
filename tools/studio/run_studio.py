#!/usr/bin/env python3
"""Run the studio pipeline: mechanics, images, skills and checklist.

This is the one command for a new round. It does not implement mechanics.

Run:
    python3 tools/studio/run_studio.py --update-checklist
"""
from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
RECENT_ICONS = [
    "assets/images/icon_dao_harmony.png",
    "assets/images/icon_helmet_refinement.png",
    "assets/images/icon_weapon_refinement.png",
    "assets/images/icon_supreme_meditation.png",
]


def run(args: list[str]) -> int:
    print(f"\n$ python3 {' '.join(args)}", flush=True)
    result = subprocess.run([sys.executable, *args], cwd=HERE.parents[1])
    return result.returncode


def main() -> int:
    parser = argparse.ArgumentParser(description="Run the Idle Cultivation studio pipeline")
    parser.add_argument("--update-checklist", action="store_true")
    args = parser.parse_args()

    steps = [
        [str(HERE / "sync_agents.py")],
        [str(HERE / "mechanics_agent.py")],
        [str(HERE / "image_agent.py"), "briefs"],
        [str(HERE / "image_agent.py"), "audit", *RECENT_ICONS, "--strict"],
    ]
    if args.update_checklist:
        steps.append([str(HERE / "checklist_agent.py")])
    steps.append([str(HERE / "skill_scout.py")])

    for step in steps:
        code = run(step)
        if code != 0:
            print(f"STUDIO_PIPELINE falhou no passo {step[0]} codigo={code}")
            return code
    print("\nSTUDIO_PIPELINE ok")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
