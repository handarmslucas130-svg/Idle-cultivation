#!/usr/bin/env python3
"""Image agent: turn raw art into 128x128 RGBA icons and audit them.

Run:
    python3 tools/studio/image_agent.py audit assets/images/icon_dao_harmony.png
    python3 tools/studio/image_agent.py audit --all
    python3 tools/studio/image_agent.py briefs
    python3 tools/studio/image_agent.py optimize raw.png --name icon_new
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

from PIL import Image

from mechanics_agent import proposals

ROOT = Path(__file__).resolve().parents[2]
ICON_DIR = ROOT / "assets/images"


def audit(path: Path, expected: tuple[int, int] = (128, 128)) -> dict:
    result = {"path": str(path.relative_to(ROOT)), "ok": True, "errors": []}
    if not path.exists():
        result["ok"] = False
        result["errors"].append("arquivo ausente")
        return result
    with Image.open(path) as im:
        result["size"] = list(im.size)
        result["mode"] = im.mode
        if im.size != expected:
            result["ok"] = False
            result["errors"].append(f"tamanho {im.size} != {expected}")
        if im.mode != "RGBA":
            result["ok"] = False
            result["errors"].append(f"modo {im.mode} != RGBA")
            return result
        alpha = im.getchannel("A")
        histogram = alpha.histogram()
        transparent = histogram[0]
        opaque = histogram[255]
        result["transparent_pixels"] = transparent
        result["opaque_pixels"] = opaque
        if transparent == 0:
            result["ok"] = False
            result["errors"].append("sem transparencia real")
        if opaque == 0:
            result["ok"] = False
            result["errors"].append("imagem totalmente transparente")
    return result


def optimize(source: Path, name: str) -> Path:
    """Remove near-white pixels, resize to 128x128 and save as RGBA PNG."""
    target = ICON_DIR / f"icon_{name}.png"
    with Image.open(source) as raw:
        im = raw.convert("RGBA")
        pixels = im.load()
        for y in range(im.height):
            for x in range(im.width):
                r, g, b, _ = pixels[x, y]
                if r > 230 and g > 230 and b > 230:
                    pixels[x, y] = (255, 255, 255, 0)
                else:
                    pixels[x, y] = (r, g, b, 255)
        im = im.resize((128, 128), Image.LANCZOS)
        im.save(target, "PNG")
    return target


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit and optimize game icons")
    sub = parser.add_subparsers(dest="command", required=True)

    audit_cmd = sub.add_parser("audit", help="audit icon files")
    audit_cmd.add_argument("paths", nargs="*")
    audit_cmd.add_argument("--all", action="store_true", help="audit every icon_*.png")
    audit_cmd.add_argument("--strict", action="store_true", help="exit 1 on any failure")
    audit_cmd.add_argument("--json", action="store_true")

    sub.add_parser("briefs", help="print image briefs for new mechanics")

    opt = sub.add_parser("optimize", help="convert raw image to audited 128x128 RGBA")
    opt.add_argument("source")
    opt.add_argument("--name", required=True)

    args = parser.parse_args()

    if args.command == "briefs":
        accepted, _ = proposals()
        print(f"IMAGE_AGENT briefs={len(accepted)}")
        for item in accepted:
            print(f"- {item['name']}: {item['image']}")
            print(f"  prompt: {item['brief']}")
            print(f"  auditoria: {item['audit']}")
        return 0

    if args.command == "optimize":
        target = optimize(Path(args.source), args.name)
        result = audit(target)
        print(json.dumps(result, ensure_ascii=False))
        return 0 if result["ok"] else 1

    if args.all:
        paths = sorted(ICON_DIR.glob("icon_*.png"))
    else:
        paths = [Path(p).resolve() if Path(p).is_absolute() else ROOT / p for p in args.paths]
    if not paths:
        print("IMAGE_AGENT erro: informe caminhos ou use --all")
        return 2

    results = [audit(path) for path in paths]
    failures = [r for r in results if not r["ok"]]
    if args.json:
        print(json.dumps(results, ensure_ascii=False, indent=2))
    else:
        for r in results:
            status = "APROVADA" if r["ok"] else "REPROVADA"
            detail = f"{r.get('size')} {r.get('mode')} transparentes={r.get('transparent_pixels', 0)}"
            print(f"{status} {r['path']} {detail}")
            for error in r["errors"]:
                print(f"  erro: {error}")
        print(f"IMAGE_AGENT auditadas={len(results)} aprovadas={len(results) - len(failures)} reprovadas={len(failures)}")
    return 1 if args.strict and failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
