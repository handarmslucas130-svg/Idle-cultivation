#!/usr/bin/env python3
"""Find visual failures in a game recording: black frames and frozen frames.

Reads a video with OpenCV, measures each frame and reports the timestamps where
the picture goes black or stops moving. Saves a PNG of each suspect moment.

Requires: python3 -m venv ~/.local/venvs/video
          ~/.local/venvs/video/bin/pip install opencv-python-headless

Usage:
    pyvideo tools/scan_video.py grabacao.mp4
    pyvideo tools/scan_video.py grabacao.mp4 --out /tmp/quadros --fail-on-found
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import cv2


def scan(path: Path, black_max: float, freeze_eps: float, freeze_min: int) -> dict:
    cap = cv2.VideoCapture(str(path))
    if not cap.isOpened():
        raise SystemExit(f"nao abriu o video: {path}")

    fps = cap.get(cv2.CAP_PROP_FPS) or 0.0
    total = int(cap.get(cv2.CAP_PROP_FRAME_COUNT) or 0)

    black: list[float] = []
    runs: list[dict] = []
    run_start = 0
    run_len = 0
    previous = None
    index = 0

    while True:
        ok, frame = cap.read()
        if not ok:
            break
        gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
        mean = float(gray.mean())

        if mean < black_max:
            black.append(round(index / fps, 2) if fps else index)

        if previous is not None and float(cv2.absdiff(gray, previous).max()) < freeze_eps:
            if run_len == 0:
                run_start = index
            run_len += 1
        else:
            if run_len >= freeze_min:
                runs.append({"start": round(run_start / fps, 2) if fps else run_start,
                             "frames": run_len})
            run_len = 0

        previous = gray
        index += 1

    if run_len >= freeze_min:
        runs.append({"start": round(run_start / fps, 2) if fps else run_start,
                     "frames": run_len})

    cap.release()
    return {
        "video": str(path),
        "fps": round(fps, 3),
        "frames": index,
        "frames_expected": total,
        "duration_s": round(index / fps, 2) if fps else None,
        "black_frames": len(black),
        "black_seconds": black[:20],
        "frozen_runs": runs,
    }


def save_frames(path: Path, seconds: list[float], out: Path) -> list[str]:
    out.mkdir(parents=True, exist_ok=True)
    cap = cv2.VideoCapture(str(path))
    saved = []
    for second in seconds:
        cap.set(cv2.CAP_PROP_POS_MSEC, second * 1000.0)
        ok, frame = cap.read()
        if not ok:
            continue
        name = out / f"black_{second:07.2f}s.png"
        cv2.imwrite(str(name), frame)
        saved.append(str(name))
    cap.release()
    return saved


def main() -> int:
    parser = argparse.ArgumentParser(description="Acha tela preta e travamento num video.")
    parser.add_argument("video", type=Path)
    parser.add_argument("--black-max", type=float, default=8.0,
                        help="media de brilho abaixo disso conta como preto (padrao 8)")
    parser.add_argument("--freeze-eps", type=float, default=2.0,
                        help="diferenca maxima entre quadros para contar como parado (padrao 2)")
    parser.add_argument("--freeze-min", type=int, default=10,
                        help="quadros parados seguidos para virar falha (padrao 10)")
    parser.add_argument("--out", type=Path, default=None,
                        help="pasta para salvar PNG dos quadros pretos")
    parser.add_argument("--json", action="store_true", help="imprime so o JSON")
    parser.add_argument("--fail-on-found", action="store_true",
                        help="termina com codigo 1 se achar falha")
    args = parser.parse_args()

    result = scan(args.video, args.black_max, args.freeze_eps, args.freeze_min)

    if args.out is not None:
        result["saved"] = save_frames(args.video, result["black_seconds"], args.out)

    if args.json:
        print(json.dumps(result, indent=2))
    else:
        print(f"video: {result['video']}")
        print(f"quadros: {result['frames']} / esperados {result['frames_expected']} "
              f"a {result['fps']} fps ({result['duration_s']} s)")
        print(f"quadros pretos: {result['black_frames']}")
        if result["black_seconds"]:
            print(f"  primeiros segundos: {result['black_seconds'][:5]}")
        print(f"trechos travados: {len(result['frozen_runs'])}")
        for run in result["frozen_runs"][:5]:
            print(f"  {run['start']} s por {run['frames']} quadros")
        for name in result.get("saved", []):
            print(f"  quadro salvo: {name}")

    found = result["black_frames"] > 0 or result["frozen_runs"]
    return 1 if (args.fail_on_found and found) else 0


if __name__ == "__main__":
    sys.exit(main())
