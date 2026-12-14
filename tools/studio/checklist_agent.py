#!/usr/bin/env python3
"""Append new mechanic backlog items to CHECKLIST.md.

The script never edits checked items. It only appends empty checkboxes with an
image brief and an audit requirement. It is safe to run many times.

Run:
    python3 tools/studio/checklist_agent.py --dry-run
    python3 tools/studio/checklist_agent.py
"""
from __future__ import annotations

import argparse
import re
from datetime import datetime, timezone

from mechanics_agent import ROOT, proposals
from sync_agents import sync_checklist_roles

SECTION = "## Ideias / revisão — Studio"
RUN_PREFIX = "Última execução:"


def next_number(text: str) -> int:
    numbers = [int(n) for n in re.findall(r"^- \[[ x]\] S(\d+):", text, re.MULTILINE)]
    return max(numbers, default=0) + 1


def item_block(number: int, item: dict) -> str:
    return (
        f"- [ ] S{number}: {item['name']} — {item['summary']}; custo {item['cost']}; {item['effect']}.\n"
        f"  - Imagem: `{item['image']}`. Brief: {item['brief']}\n"
        f"  - Auditoria: {item['audit']}\n"
    )


def ensure_section(text: str, stamp: str) -> tuple[str, bool]:
    if SECTION in text:
        text = re.sub(
            rf"^{re.escape(RUN_PREFIX)} .*$",
            f"{RUN_PREFIX} {stamp}",
            text,
            count=1,
            flags=re.MULTILINE,
        )
        return text, False
    block = (
        f"\n{SECTION}\n\n"
        "Backlog do próximo passo. Itens com caixa vazia não foram implementados.\n\n"
        f"{RUN_PREFIX} {stamp}\n"
        "Como atualizar: `python3 tools/studio/run_studio.py --update-checklist`\n"
        "Cada item novo inclui brief de imagem e requisito de auditoria.\n"
    )
    return text.rstrip() + "\n" + block, True


def main() -> int:
    parser = argparse.ArgumentParser(description="Append mechanic ideas to CHECKLIST.md")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--limit", type=int, default=4)
    args = parser.parse_args()

    path = ROOT / "CHECKLIST.md"
    roles_changed = sync_checklist_roles(path, dry_run=args.dry_run)
    text = path.read_text(encoding="utf-8")
    accepted, rejected = proposals()
    accepted = accepted[: args.limit]
    stamp = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    text, created = ensure_section(text, stamp)

    start = next_number(text)
    blocks = [item_block(start + i, item) for i, item in enumerate(accepted)]
    if blocks:
        text = text.rstrip() + "\n" + "".join(blocks)
    if not args.dry_run:
        path.write_text(text, encoding="utf-8")

    print(
        f"CHECKLIST_AGENT secao={'criada' if created else 'atualizada'} "
        f"novos={len(accepted)} duplicadas={len(rejected)} "
        f"roles={'atualizados' if roles_changed else 'ok'} dry_run={args.dry_run}"
    )
    for i, item in enumerate(accepted, 1):
        print(f"+ S{start + i - 1}: {item['name']} (imagem: {item['image']})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
