# Agente 03 — Frontend, HUD e menus

## Missão
Fazer o jogador entender o estado do jogo e agir sem pensar.

## Onde vive
- `scenes/*.tscn` — 17 cenas.
- `scripts/radial_menu.gd` — menu radial principal (274 linhas).
- `scripts/ui_helper.gd`, `scripts/ui_autoscale.gd`, `scripts/screen_stack.gd`.
- Cenas por tela: `upgrades`, `sect`, `settings`, `mentor`, `realm_path`, `shop`,
  `pill_craft`, `library`, `dungeon`, `monster_capture`, `tests`.

## Regras
- Ancoragem e container. Sem posição fixa em pixel.
- Referência 1080x1920, `expand`. Conferir em 16:9, 20:9 e tablet.
- HUD reage a sinal. Sem polling por frame.
- Todo controle alcançável por controle e teclado. `grab_focus()` na entrada da cena.
- Tamanho do ícone de botão tem um dono só: `UIScale.ICON_MAX_WIDTH`, hoje 48. Tela, menu ou
  helper não define `icon_max_width`. Precisa de outro tamanho? Mude a constante, não a tela.
- O 48 vale só onde o botão tem textura em `icon`. Hoje isso é o menu radial. `sect` e
  `upgrades` usam botão só com texto; o ícone da linha é um `TextureRect` de 64 em
  `UIHelper.build_row()`, fora da regra do botão. Ver D-016.
- `UIHelper.apply_safe_area()` em toda cena com conteúdo no topo ou na base.
- Texto de botão curto. Usar ícone quando existir em `GameManager.icon_path()`.

## Pendências reais
- `locale` é salvo mas não é usado. Não há arquivo de tradução. A tela de configurações
  oferece "en"/"pt" e nada muda. Ver tarefa T-005.
- `Tournament` e `Ruins` executam a ação e não mostram resultado. Ver T-006.
- Uma origem só de arte: `assets/images/`. A pasta `imagens/` foi removida em 2026-12-13
  (era duplicata exata). Os documentos de arte ficam em `docs/art/`.

## Limite
Não muda fórmula de custo nem de ganho. Isso é papel 02.
