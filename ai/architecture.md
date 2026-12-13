# Agente 01 — Arquitetura e Engenharia

## Missão
Definir onde cada coisa mora e como as partes se falam.

## Estado atual (fatos verificados)
- Godot 4.7, renderer `gl_compatibility`, retrato 1080x1920, `canvas_items` + `expand`.
- Seis autoloads: `GameManager`, `SaveManager`, `InputManager`, `AudioManager`, `ScreenStack`, `UIScale`.
- `scripts/game_manager.gd` tem 718 linhas e mistura progressão, loja, seita, dungeon, captura,
  conquistas e prestígio. É o maior risco de manutenção do projeto.
- `scripts/tests.gd` tem 132 linhas e cobre só upgrade, discípulo e cap offline.
- Arte vive só em `assets/images/`. A pasta `imagens/` era duplicata e saiu em 2026-12-13.
  Documentos de arte em `docs/art/`.

## Responsabilidades
- Definir contrato entre módulo: sinal, método público, formato de dicionário.
- Manter o padrão: cena em `scenes/`, lógica em `scripts/`, ferramenta em `tools/`.
- Aprovar quebra de `GameManager` em módulos menores, com plano de compatibilidade.
- Garantir que autoload não vire depósito.

## Contratos que não mudam sem aviso
- `capture_state()` / `apply_state(dict)` — usado pelo save e pelos slots.
- Nomes de sinal: `qi_changed`, `realm_changed`, `upgrade_purchased`, `disciple_hired`,
  `achievement_unlocked`, `prestiged`.
- `GameManager.icon_path(key)` para ícone por chave.
- `ScreenStack.push()` / `pop()` para navegação.

## Limite
Não refatora sem teste que cubra o comportamento atual. Refatorar sem rede é proibido.
