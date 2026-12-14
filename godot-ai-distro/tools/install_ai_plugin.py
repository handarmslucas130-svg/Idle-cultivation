#!/usr/bin/env python3
"""Instala o plugin AI Assistant em um projeto Godot (ou globalmente).

Uso:
    python3 install_ai_plugin.py --project /caminho/do/projeto
    python3 install_ai_plugin.py --global
"""
import argparse
import os
import platform
import shutil
import sys

PLUGIN_SRC = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "plugins", "ai_assistant")
PLUGIN_NAME = "ai_assistant"


def install_into_project(project_path):
    project_path = os.path.abspath(project_path)
    if not os.path.isfile(os.path.join(project_path, "project.godot")):
        print("ERRO: project.godot nao encontrado em", project_path)
        return False
    addons_dir = os.path.join(project_path, "addons")
    target = os.path.join(addons_dir, PLUGIN_NAME)
    os.makedirs(addons_dir, exist_ok=True)
    if os.path.exists(target):
        shutil.rmtree(target)
    shutil.copytree(PLUGIN_SRC, target)
    # Habilita o plugin no project.godot
    pg = os.path.join(project_path, "project.godot")
    text = open(pg, encoding="utf-8").read()
    entry = 'enabled=PackedStringArray("res://addons/ai_assistant/plugin.cfg")'
    if "enabled=PackedStringArray" not in text:
        if "[editor_plugins]" not in text:
            text = text.rstrip() + "\n\n[editor_plugins]\n\n" + entry + "\n"
        else:
            text = text.replace("[editor_plugins]", "[editor_plugins]\n\n" + entry, 1)
    else:
        if "res://addons/ai_assistant/plugin.cfg" not in text:
            text = text.replace("enabled=PackedStringArray(",
                                'enabled=PackedStringArray("res://addons/ai_assistant/plugin.cfg", ', 1)
    open(pg, "w", encoding="utf-8").write(text)
    print("Plugin instalado em", target)
    print("Plugin habilitado em", pg)
    return True


def global_dir():
    system = platform.system()
    if system == "Windows":
        base = os.environ.get("APPDATA", "")
        return os.path.join(base, "Godot", "editor_plugins")
    if system == "Darwin":
        return os.path.expanduser("~/Library/Application Support/Godot/editor_plugins")
    return os.path.expanduser("~/.local/share/godot/editor_plugins")


def install_global():
    gd = global_dir()
    target = os.path.join(gd, PLUGIN_NAME)
    os.makedirs(gd, exist_ok=True)
    if os.path.exists(target):
        shutil.rmtree(target)
    shutil.copytree(PLUGIN_SRC, target)
    print("Plugin instalado globalmente em", target)
    print("Abra o Godot e ative em Editor -> Configuracoes do Editor -> Plugins.")
    return True


def main():
    parser = argparse.ArgumentParser(description="Instala o plugin AI Assistant")
    parser.add_argument("--project", help="Caminho do projeto Godot")
    parser.add_argument("--global", dest="glob", action="store_true", help="Instala globalmente")
    args = parser.parse_args()
    if args.glob:
        ok = install_global()
    elif args.project:
        ok = install_into_project(args.project)
    else:
        parser.print_help()
        sys.exit(1)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
EOF
echo "written"