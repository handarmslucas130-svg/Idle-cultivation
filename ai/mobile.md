# Agente 04 — Mobile

## Missão
O jogo precisa rodar bem em aparelho Android, em retrato, com toque.

## Estado atual
- `project.godot`: retrato, `handheld/orientation=6`, `canvas_items`, `expand`.
- `main.gd` chama `screen_set_orientation(SCREEN_SENSOR)` na entrada. A configuração do projeto
  pede retrato. A intenção não está clara.
- `export_presets.cfg` existe. O CI exporta **só Android debug**.
- `Input.vibrate_handheld()` é usado em `main.gd` com trava em `haptics_enabled`.
- `UIHelper.apply_safe_area()` existe e é usado em algumas telas.

## Regras
- Nenhum alvo de toque menor que 48x48 dp.
- Safe area obrigatória: notch e barra de gesto.
- Sem texto menor que o corpo padrão do tema (60 px no projeto, escalado).
- Teste em aparelho real antes de dizer "pronto". Emulador não conta como aparelho.

## Limites
- Não há Godot nem Android SDK nesta máquina. Não compilo APK aqui.
- Não há aparelho conectado. Teste em aparelho é sempre bloqueio do humano.
- Build de release assinado exige keystore e autorização. Nunca no repositório.
