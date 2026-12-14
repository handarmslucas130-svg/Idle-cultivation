#!/usr/bin/env python3
"""Suggest cultivation mechanics that are not already in the project.

This agent only proposes backlog items. It never edits game code. The
checklist agent consumes its JSON output and appends empty checkboxes.

Run:
    python3 tools/studio/mechanics_agent.py
    python3 tools/studio/mechanics_agent.py --json
"""
from __future__ import annotations

import argparse
import json
import re
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

CATALOG = [
    {
        "id": "herb_garden",
        "name": "Jardim de Ervas",
        "cost": "180 Qi",
        "effect": "+2% de ervas por nível",
        "summary": "gasta Qi para plantar ervas e colher recursos com o tempo",
        "image": "assets/images/icon_herb_garden.png",
        "brief": "Ícone de um pequeno jardim de ervas com três brotos luminosos e uma folha ao centro; fundo branco; sem texto.",
        "audit": "128x128 RGBA, transparência real, sem texto; registrar em docs/art_audit.md.",
        "aliases": ["jardim de ervas", "herb garden", "herb_garden"],
    },
    {
        "id": "serenity_bell",
        "name": "Sino da Serenidade",
        "cost": "220 Qi",
        "effect": "-1% no custo de upgrades por nível (limite de 20%)",
        "summary": "gasta Qi para tocar o sino e baratear a próxima compra",
        "image": "assets/images/icon_serenity_bell.png",
        "brief": "Ícone de um sino de bronze com ondas de som suaves e um brilho azul; fundo branco; sem texto.",
        "audit": "128x128 RGBA, transparência real, sem texto; registrar em docs/art_audit.md.",
        "aliases": ["sino da serenidade", "serenity bell", "serenity_bell"],
    },
    {
        "id": "moon_chalice",
        "name": "Cálice da Lua",
        "cost": "5 pedras espirituais",
        "effect": "+0,5 s na janela de combo por nível",
        "summary": "gasta pedras para manter o combo ativo por mais tempo",
        "image": "assets/images/icon_moon_chalice.png",
        "brief": "Ícone de um cálice prateado com uma lua crescente flutuando acima; fundo branco; sem texto.",
        "audit": "128x128 RGBA, transparência real, sem texto; registrar em docs/art_audit.md.",
        "aliases": ["calice da lua", "moon chalice", "moon_chalice"],
    },
    {
        "id": "qi_reliquary",
        "name": "Relicário de Qi",
        "cost": "160 Qi",
        "effect": "guarda 10% do Qi por 60 s e devolve com +5%",
        "summary": "gasta Qi para guardar uma parte e sacar depois com bônus",
        "image": "assets/images/icon_qi_reliquary.png",
        "brief": "Ícone de um relicário de jade com Qi azul girando dentro; fundo branco; sem texto.",
        "audit": "128x128 RGBA, transparência real, sem texto; registrar em docs/art_audit.md.",
        "aliases": ["relicario de qi", "qi reliquary", "qi_reliquary", "relicario"],
    },
]


def normalize(text: str) -> str:
    text = unicodedata.normalize("NFKD", text)
    text = "".join(ch for ch in text if not unicodedata.combining(ch))
    return re.sub(r"[^a-z0-9]+", " ", text.lower()).strip()


def corpus() -> str:
    parts = [
        (ROOT / "CHECKLIST.md").read_text(encoding="utf-8"),
        (ROOT / "scripts/game_manager.gd").read_text(encoding="utf-8"),
        (ROOT / "scripts/helper_service.gd").read_text(encoding="utf-8"),
    ]
    parts.extend(path.stem for path in (ROOT / "scripts").glob("*.gd"))
    return normalize("\n".join(parts))


def is_duplicate(item: dict, text: str) -> bool:
    for key in item["aliases"]:
        pattern = r"\b" + re.escape(normalize(key)) + r"\b"
        if re.search(pattern, text):
            return True
    return False


def proposals() -> tuple[list[dict], list[dict]]:
    text = corpus()
    accepted: list[dict] = []
    rejected: list[dict] = []
    for item in CATALOG:
        if is_duplicate(item, text):
            rejected.append(item)
        else:
            accepted.append(item)
    return accepted, rejected


def main() -> int:
    parser = argparse.ArgumentParser(description="Suggest new mechanics without duplicates")
    parser.add_argument("--json", action="store_true", help="print machine-readable JSON")
    parser.add_argument("--all", action="store_true", help="also list rejected duplicates")
    parser.add_argument("--limit", type=int, default=4, help="max accepted proposals")
    args = parser.parse_args()

    accepted, rejected = proposals()
    accepted = accepted[: args.limit]
    if args.json:
        print(json.dumps({"accepted": accepted, "rejected": rejected}, ensure_ascii=False, indent=2))
        return 0

    print(f"MECHANICS_AGENT propostas={len(accepted)} duplicadas={len(rejected)}")
    for i, item in enumerate(accepted, 1):
        print(f"{i}. {item['name']} ({item['id']})")
        print(f"   Custo: {item['cost']}")
        print(f"   Efeito: {item['effect']}")
        print(f"   Brief: {item['brief']}")
        print(f"   Auditoria: {item['audit']}")
    if args.all:
        for item in rejected:
            print(f"SKIP {item['name']} ({item['id']}): nome ou id ja existe")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
