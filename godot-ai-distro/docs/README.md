# Godot AI Distro

Distribuição personalizada do **Godot 4.7.2** com ferramentas de IA gratuita integradas.

## Conteúdo

- `Godot_v4.7.2-stable_win64.exe` — editor Godot 4.7.2 (Windows x86_64)
- `Godot_v4.7.2-stable_win64_console.exe` — versão com console
- `plugins/ai_assistant/` — plugin de editor com assistente de IA
- `tools/` — scripts Python para gerar assets e testar chaves
- `templates/` — templates de projeto (2D, idle game)
- `presets/` — presets de exportação (Windows, Linux, Web, Android)
- `docs/` — documentação e guias

## Como usar

1. Extraia o ZIP em uma pasta (ex: `C:\GodotAI\`).
2. Execute `Godot_v4.7.2-stable_win64.exe`.
3. Para usar o assistente de IA no editor: copie `plugins/ai_assistant/` para `addons/` do seu projeto e ative em Projeto → Configurações → Plugins.
4. Configure chaves de IA via variáveis de ambiente (veja `docs/SETUP_AI.md`).

## Provedores de IA gratuitos suportados

Groq, Google Gemini, OpenRouter (:free), NVIDIA NIM, Cerebras, Mistral, Together AI, Hugging Face, Cohere, Kilo Code, LLM7.io, OVHcloud.

## Licença

Godot Engine é distribuído sob licença MIT. As ferramentas de IA incluídas são de código aberto.
