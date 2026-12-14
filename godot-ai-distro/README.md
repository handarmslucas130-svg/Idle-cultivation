# Godot AI Distro v0.1

Distribuição personalizada do Godot 4.7.2 com ferramentas de IA gratuita.

## Início rápido

1. Execute `Godot_v4.7.2-stable_win64.exe`.
2. Crie um projeto novo ou abra um template em `templates/`.
3. Para IA no editor: copie `plugins/ai_assistant/` para `addons/` do projeto e ative em Projeto → Plugins.
4. Configure variáveis de ambiente (GROQ_API_KEY, etc.) — veja `docs/SETUP_AI.md`.

## Estrutura

- `Godot_v4.7.2-stable_win64.exe` — editor
- `plugins/` — plugin de IA para o editor
- `tools/` — scripts Python (assets, áudio, teste de chave)
- `templates/` — templates de projeto
- `presets/` — presets de exportação
- `docs/` — documentação

## Verificação do binário

SHA-256: 731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953
