#!/usr/bin/env python3
"""Gera ícones de textura para projetos Godot usando IA gratuita ou fallback simples.

Uso:
    python3 gen_textures.py --prompt "ícone de espada" --output icon_sword.png --provider groq
    python3 gen_textures.py --list-providers

Provedores suportados (OpenAI-compatíveis, gratuitos):
    groq, gemini, openrouter, kilo, llm7
"""
import argparse
import base64
import json
import os
import sys
import urllib.request
import urllib.error

PROVIDERS = {
    "groq": {"url": "https://api.groq.com/openai/v1", "model": "llama-3.3-70b-versatile", "env": "GROQ_API_KEY"},
    "gemini": {"url": "https://generativelanguage.googleapis.com/v1beta/openai/", "model": "gemini-2.0-flash", "env": "GEMINI_API_KEY"},
    "openrouter": {"url": "https://openrouter.ai/api/v1", "model": "meta-llama/llama-3.3-70b-instruct:free", "env": "OPENROUTER_API_KEY"},
    "kilo": {"url": "https://api.kilocode.ai/v1", "model": "gpt-4o-mini", "env": None},
    "llm7": {"url": "https://api.llm7.io/v1", "model": "gpt-4o-mini", "env": None},
    "freebuff": {"url": "https://api.freebuff.page/v1", "model": "deepseek/deepseek-v4-flash", "env": "FREEBUFF_API_KEY", "default_key": "fb-free-0000000000000000"},
}

def chat(provider, prompt, max_tokens=512):
    info = PROVIDERS[provider]
    key = ""
    if info.get("env"):
        key = os.environ.get(info["env"], "")
        if not key and info.get("default_key"):
            key = info["default_key"]
        if not key and info["env"]:
            raise RuntimeError(f"Variável {info['env']} não definida")
    url = info["url"].rstrip("/") + "/chat/completions"
    body = json.dumps({
        "model": info["model"],
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": max_tokens,
        "temperature": 0.7
    }).encode()
    req = urllib.request.Request(url, data=body, headers={
        "Content-Type": "application/json",
        "User-Agent": "godot-ai-distro/0.1",
        "Authorization": "Bearer " + (key if key else "none")
    })
    with urllib.request.urlopen(req, timeout=60) as resp:
        data = json.loads(resp.read())
    return data["choices"][0]["message"]["content"]

def generate_icon_description(provider, prompt):
    full_prompt = (
        "Você é um artista de pixel art. Descreva em 3-5 frases curtas como seria um ícone 128x128 "
        "para: " + prompt + ". Inclua cores, forma e estilo. Sem texto na imagem."
    )
    return chat(provider, full_prompt)

def main():
    parser = argparse.ArgumentParser(description="Gera descrição de ícone via IA gratuita")
    parser.add_argument("--prompt", help="Descrição do ícone")
    parser.add_argument("--provider", default="kilo", choices=list(PROVIDERS.keys()))
    parser.add_argument("--output", default="icon.png", help="Arquivo de saída (descrição .txt)")
    parser.add_argument("--list-providers", action="store_true")
    args = parser.parse_args()

    if args.list_providers:
        for name, info in PROVIDERS.items():
            env = info["env"] or "(sem chave)"
            print(f"  {name}: {info['model']}  [{env}]")
        return

    if not args.prompt:
        parser.error("--prompt é obrigatório (ou use --list-providers)")

    print(f"Gerando descrição com {args.provider}...")
    desc = generate_icon_description(args.provider, args.prompt)
    out_path = args.output.rsplit(".", 1)[0] + ".txt"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(desc)
    print(f"Descrição salva em {out_path}")
    print(desc)

if __name__ == "__main__":
    main()
