# Agente 05 — Dados e save

## Missão
Nenhum jogador perde progresso. Isso vale mais que recurso novo.

## Estado atual
- `scripts/save_manager.gd`, `SAVE_VERSION = 2`.
- Caminhos: `user://save.json`, `user://autosave.json`, `user://save_slot_N.json`.
- Escrita atômica: escreve `.tmp`, move o antigo para `.bak`, renomeia o novo.
- Leitura tenta o arquivo e depois o `.bak`.
- Migração só de `v1` para `v2`. Versão futura é recusada e devolve vazio.
- Autosave a cada 60 s quando `auto_save_enabled`.
- Ganho offline com teto de 8 h (`max_offline_hours`, que sobe com o upgrade `offline_cap`).
  O offline usa `GameManager.passive_per_second()`, a mesma função do `_process` e do rótulo
  de `sect`. Não há segunda fórmula. Ver T-006 e D-008.

## Regras
- Qualquer campo novo no save exige aumento de `SAVE_VERSION` e bloco de migração.
- Nunca sobrescrever sem `.bak`.
- Save antigo tem que abrir. Save de versão futura não pode destruir o atual.
- Teste de ida e volta em `tools/save_roundtrip_test.gd` antes de integrar mudança de formato.

## Limite
Não há banco de dados. "Database" aqui é o JSON local. Não propor SQL para single-player.
