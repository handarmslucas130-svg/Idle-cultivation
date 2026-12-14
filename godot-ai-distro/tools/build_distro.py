#!/usr/bin/env python3
"""Empacota a distro Godot AI em um ZIP distribuível.

Uso:
    python3 tools/build_distro.py
    python3 tools/build_distro.py --version 0.2
    python3 tools/build_distro.py --output meu-nome.zip

Exclui o zip de origem (Godot_v4.7.2-stable_win64.exe.zip) e arquivos temporários.
"""
import argparse
import os
import zipfile

DISTRO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTPUT_DIR = os.path.dirname(DISTRO_ROOT)

EXCLUDE_NAMES = {
    "Godot_v4.7.2-stable_win64.exe.zip",
}
EXCLUDE_SUFFIXES = (".pyc",)
EXCLUDE_DIRS = {"__pycache__", ".git", ".idea"}


def should_skip(rel_path):
    parts = rel_path.split(os.sep)
    if any(p in EXCLUDE_DIRS for p in parts):
        return True
    base = os.path.basename(rel_path)
    if base in EXCLUDE_NAMES:
        return True
    if base.endswith(EXCLUDE_SUFFIXES):
        return True
    return False


def build(version, output):
    if not output:
        output = f"godot-ai-distro-v{version}-windows.zip"
    out_path = os.path.join(OUTPUT_DIR, output)
    # remove previous build with same name
    if os.path.exists(out_path):
        os.remove(out_path)

    count = 0
    with zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for root, dirs, files in os.walk(DISTRO_ROOT):
            dirs[:] = [d for d in dirs if d not in EXCLUDE_DIRS]
            for f in files:
                full = os.path.join(root, f)
                rel = os.path.relpath(full, DISTRO_ROOT)
                if should_skip(rel):
                    continue
                if os.path.abspath(full) == os.path.abspath(out_path):
                    continue
                zf.write(full, rel)
                count += 1

    size_mb = os.path.getsize(out_path) / (1024 * 1024)
    print(f"Build concluído: {out_path}")
    print(f"  Arquivos: {count}")
    print(f"  Tamanho: {size_mb:.1f} MB")
    return out_path


def main():
    parser = argparse.ArgumentParser(description="Empacota a distro Godot AI")
    parser.add_argument("--version", default="0.1", help="Versão da distro (default: 0.1)")
    parser.add_argument("--output", help="Nome do arquivo zip de saída")
    args = parser.parse_args()
    build(args.version, args.output)


if __name__ == "__main__":
    main()
