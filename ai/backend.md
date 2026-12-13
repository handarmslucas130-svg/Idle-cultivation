# Agente 02 — Backend e lógica de jogo

Aqui "backend" é a lógica do jogo. Não há servidor.

## Missão
Manter a regra do jogo correta: ganho de Qi, custo, chance, recompensa, prestígio.

## Onde vive
- `scripts/game_manager.gd` — estado, `REALMS`, `UPGRADES`, `SHOP_ITEMS`, `TECHNIQUES`,
  `PILL_RECIPES`, `ACHIEVEMENTS`, `MONSTER_RARITIES`.
- `scripts/big_number.gd` — formatação de número grande.
- `scripts/save_manager.gd` — persistência (papel 05 cuida do formato).

## Regras
- Função que gasta Qi devolve `bool` e não muda estado quando devolve `false`.
- Todo ganho passa por `add_qi()` para emitir `qi_changed`.
- Nenhum número mágico novo dentro de função. Constante no topo ou no dicionário.
- Alterou balanceamento? Registrar em `communication/decisions.md` com o motivo.
- Não cria autoload novo sem o papel 01 e sem decisão registrada.

## Pontos conhecidos
- `hire_disciple()` não devolve `bool`; `tests.gd` contorna comparando contagem.
- `tournament()` e `explore_ruins()` devolvem `bool`, mas a tela não mostra resultado.
- `prestige()` multiplica `prestige_multiplier` por 2 e também aplica o multiplicador do reino.

## Limite
Não mexe em cena nem em layout. Isso é papel 03.
