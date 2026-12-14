# Configuração de IA Gratuita

## Variáveis de ambiente

Configure uma ou mais destas variáveis no seu sistema (Windows: Painel de Controle → Variáveis de Ambiente):

| Variável | Provedor | Onde obter |
|---|---|---|
| `GROQ_API_KEY` | Groq | https://console.groq.com |
| `GEMINI_API_KEY` | Google Gemini | https://aistudio.google.com |
| `OPENROUTER_API_KEY` | OpenRouter | https://openrouter.ai |
| `NVIDIA_API_KEY` | NVIDIA NIM | https://build.nvidia.com |
| `MISTRAL_API_KEY` | Mistral | https://console.mistral.ai |
| `FREEBUFF_API_KEY` | Freebuff | https://freebuff.com/account/api |

Provedores sem chave (Kilo Code, LLM7.io, OVHcloud) funcionam sem configuração.

## Testar a chave

```bash
python tools/test_ai_key.py --provider groq --key SUA_CHAVE
python tools/test_ai_key.py --list
```

## Usar no editor Godot

1. Copie `plugins/ai_assistant/` para a pasta `addons/` do seu projeto.
2. Abra o projeto no Godot.
3. Vá em Projeto → Configurações do Projeto → Plugins e ative "AI Assistant".
4. O painel aparece no lado direito do editor.

## Gerar assets com IA

```bash
# Gerar descrição de ícone
python tools/gen_textures.py --prompt "espada de jade" --provider groq --output icon_sword.png

# Gerar áudio SFX
python tools/gen_audio.py --id click --type sfx --output assets/audio/sfx_click.wav

# Gerar música
python tools/gen_audio.py --id main_music --type music --output assets/audio/main_music.wav
```
