#!/usr/bin/env python3
"""Testa uma chave de API de provedor de IA gratuito (OpenAI-compatível).

Uso:
    python3 test_ai_key.py --provider groq --key sk-xxx
    python3 test_ai_key.py --url https://api.groq.com/openai/v1 --model llama-3.3-70b-versatile --key sk-xxx
    python3 test_ai_key.py --list
"""
import argparse
import json
import urllib.request
import urllib.error

PROVIDERS = {
    "groq": ("https://api.groq.com/openai/v1", "llama-3.3-70b-versatile"),
    "gemini": ("https://generativelanguage.googleapis.com/v1beta/openai/", "gemini-2.0-flash"),
    "openrouter": ("https://openrouter.ai/api/v1", "meta-llama/llama-3.3-70b-instruct:free"),
    "nvidia": ("https://integrate.api.nvidia.com/v1", "meta/llama-3.3-70b-instruct"),
    "cerebras": ("https://api.cerebras.ai/v1", "llama-3.3-70b"),
    "mistral": ("https://api.mistral.ai/v1", "mistral-small-latest"),
    "together": ("https://api.together.xyz/v1", "meta-llama/Llama-3.3-70B-Instruct-Turbo"),
    "kilo": ("https://api.kilocode.ai/v1", "gpt-4o-mini"),
    "llm7": ("https://api.llm7.io/v1", "gpt-4o-mini"),
    "freebuff": ("https://api.freebuff.page/v1", "deepseek/deepseek-v4-flash"),
}

def test(url, model, key):
    body = json.dumps({
        "model": model,
        "messages": [{"role": "user", "content": "Diga olá em uma frase."}],
        "max_tokens": 30
    }).encode()
    req = urllib.request.Request(url.rstrip("/") + "/chat/completions", data=body, headers={
        "Content-Type": "application/json",
        "User-Agent": "godot-ai-distro/0.1",
        "Authorization": "Bearer " + (key if key else "none")
    })
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            data = json.loads(resp.read())
            print("OK:", data["choices"][0]["message"]["content"])
            return True
    except urllib.error.HTTPError as e:
        print("ERRO HTTP", e.code, ":", e.read().decode()[:200])
    except Exception as e:
        print("ERRO:", e)
    return False

def main():
    parser = argparse.ArgumentParser(description="Testa chave de IA gratuita")
    parser.add_argument("--provider", choices=list(PROVIDERS.keys()))
    parser.add_argument("--url")
    parser.add_argument("--model")
    parser.add_argument("--key", default="")
    parser.add_argument("--list", action="store_true")
    args = parser.parse_args()

    if args.list:
        for name, (url, model) in PROVIDERS.items():
            print(f"  {name}: {url}  [{model}]")
        return

    if args.provider:
        url, model = PROVIDERS[args.provider]
    elif args.url and args.model:
        url, model = args.url, args.model
    else:
        print("Use --provider ou --url + --model")
        return

    print(f"Testando {url} / {model} ...")
    ok = test(url, model, args.key)
    print("Resultado:", "SUCESSO" if ok else "FALHA")

if __name__ == "__main__":
    main()
