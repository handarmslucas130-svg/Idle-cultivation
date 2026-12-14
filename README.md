# Godot AI Distro

Distribuicao personalizada do **Godot 4.7.2** (Windows x86_64) empacotando o editor
com ferramentas de **IA gratuita** (plugin de editor, geradores de assets, templates,
presets de exportacao e documentacao). Tudo roda com provedores OpenAI-compatíveis
e gratuitos — Groq, Gemini, OpenRouter, Freebuff, Kilo, LLM7 e outros.

[![Godot](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Platform](https://img.shields.io/badge/Platform-Windows%20x86__64-0078D6?logo=windows)](https://github.com/handarmslucas130-svg/Idle-cultivation)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

## Sumario

- [O que esta incluso](#o-que-esta-incluso)
- [Inicio rapido](#inicio-rapido)
- [Estrutura](#estrutura)
- [Plugin de IA no editor](#plugin-de-ia-no-editor)
- [Ferramentas Python](#ferramentas-python)
- [Provedores de IA suportados](#provedores-de-ia-suportados)
- [Template 2D](#template-2d)
- [Presets de exportacao](#presets-de-exportacao)
- [Build da distro](#build-da-distro)
- [Verificacao do binario](#verificacao-do-binario)

## O que esta incluso

- `Godot_v4.7.2-stable_win64.exe` — editor Godot 4.7.2 (Windows x86_64)
- `Godot_v4.7.2-stable_win64_console.exe` — versao console (logs)
- `plugins/ai_assistant/` — plugin de editor com chat de IA e teste de chave
- `tools/` — scripts Python (geracao de audio, descricoes de icones, teste de chave, build)
- `templates/2d_basic/` — template de projeto 2D com IA integrada
- `presets/export_presets.cfg` — presets de exportacao (Windows, Linux, Web, Android)
- `docs/` — documentacao de configuracao e provedores

> Binarios (`.exe`) e o zip de distribuicao nao sao versionados no git (veja
> `.gitignore`). Baixe o Godot oficial ou use o script de build para regenerar.

## Inicio rapido

1. Baixe/clonde o repositorio e execute `godot-ai-distro/Godot_v4.7.2-stable_win64.exe`.
2. Crie um projeto novo ou abra um template em `godot-ai-distro/templates/`.
3. Para IA no editor: copie `plugins/ai_assistant/` para a pasta `addons/` do projeto
   e ative em **Projeto -> Plugins**.
4. Configure as variaveis de ambiente (veja `docs/SETUP_AI.md`).
5. O painel de IA aparece no lado direito do editor.

## Estrutura

```
godot-ai-distro/
├── Godot_v4.7.2-stable_win64.exe          # editor
├── Godot_v4.7.2-stable_win64_console.exe  # console
├── README.md
├── plugins/
│   └── ai_assistant/                      # plugin de IA para o editor
├── tools/
│   ├── gen_audio.py                       # gera WAV (SFX/musica)
│   ├── gen_textures.py                    # gera descricao de icone via IA
│   ├── test_ai_key.py                     # testa chave de API
│   └── build_distro.py                    # empacota a distro em ZIP
├── templates/
│   └── 2d_basic/                          # template 2D com IA integrada
├── presets/
│   └── export_presets.cfg                 # presets Windows/Linux/Web/Android
└── docs/
    ├── SETUP_AI.md
    ├── PROVIDERS.md
    └── README.md
```

## Plugin de IA no editor

O plugin `ai_assistant` adiciona um dock lateral com:

- Dropdown de provedor (Groq, Gemini, OpenRouter, Freebuff, Kilo, LLM7, ...)
- Campos de URL, modelo e chave (preenchidos automaticamente pela variavel de ambiente)
- Chat com o modelo selecionado
- Botao "Testar chave"
- User-Agent proprio para evitar bloqueio Cloudflare

## Ferramentas Python

Todas as ferramentas usam apenas a biblioteca padrao do Python 3.

```bash
# Listar provedores
python tools/test_ai_key.py --list
python tools/gen_textures.py --list-providers

# Testar uma chave
python tools/test_ai_key.py --provider groq --key SUA_CHAVE

# Gerar descricao de icone
python tools/gen_textures.py --prompt "espada de jade" --provider freebuff --output icon_sword.png

# Gerar audio SFX
python tools/gen_audio.py --id click --type sfx --output assets/audio/sfx_click.wav

# Gerar musica
python tools/gen_audio.py --id main_music --type music --output assets/audio/main_music.wav
```

## Provedores de IA suportados

Todos os endpoints sao compativeis com a API OpenAI (chat/completions).

| Provedor | URL base | Modelo padrao | Chave necessaria |
|---|---|---|---|
| Groq | api.groq.com/openai/v1 | llama-3.3-70b-versatile | Sim |
| Google Gemini | generativelanguage.googleapis.com | gemini-2.0-flash | Sim |
| OpenRouter | openrouter.ai/api/v1 | llama-3.3-70b-instruct:free | Sim |
| NVIDIA NIM | integrate.api.nvidia.com/v1 | meta/llama-3.3-70b-instruct | Sim |
| Mistral | api.mistral.ai/v1 | mistral-small-latest | Sim |
| Freebuff | api.freebuff.page/v1 | deepseek/deepseek-v4-flash | Sim (chave publica inclusa) |
| Kilo Code | api.kilocode.ai/v1 | gpt-4o-mini | Nao |
| LLM7.io | api.llm7.io/v1 | gpt-4o-mini | Nao |
| OVHcloud | oai.endpoints.kepler.ai.cloud.ovh.net/v1 | Llama-3.3-70B | Nao |

Lista completa em `docs/PROVIDERS.md`.

## Template 2D

O template `templates/2d_basic/` inclui:

- `project.godot` configurado
- Cena principal e script de exemplo
- Autoload `AIHelper` para chamadas de IA em runtime
- Plugin `ai_assistant` copiado em `addons/`

## Presets de exportacao

`presets/export_presets.cfg` traz presets prontos para:

- Windows Desktop
- Linux/X11
- Web (HTML5)
- Android

## Build da distro

Para gerar o ZIP distribuivel (exclui o zip de origem e arquivos temporarios):

```bash
python tools/build_distro.py
python tools/build_distro.py --version 0.2
python tools/build_distro.py --output meu-nome.zip
```

Saida padrao: `godot-ai-distro-v0.1-windows.zip` ao lado da pasta da distro.

## Verificacao do binario

SHA-256 do `Godot_v4.7.2-stable_win64.exe`:

```
731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953
```

Confira com:

```bash
sha256sum Godot_v4.7.2-stable_win64.exe
```

## Licenca

Godot Engine e licenciado sob MIT. As ferramentas e plugins deste repositorio
tambem sao distribuidos sob MIT. Provedores de IA gratuitos possuem seus proprios
termos de uso.
