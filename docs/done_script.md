# Idle Cultivation — O que já foi feito

Data: 2026-12-13. Repositório: handarmslucas130-svg/Idle-cultivation. Branch: main (commit 81761fb10).

## 1. Estrutura do projeto

- 17 cenas em `scenes/`, 30+ scripts em `scripts/`, 46 imagens em `assets/images/`.
- 20 arquivos de áudio em `assets/audio/` (12 músicas + 8 SFX), ~29 MB.
- Engine: Godot 4.7.2, GL Compatibility, retrato 1080x1920.
- Autoloads: GameManager, SaveManager, InputManager, AudioManager, ScreenStack, UIScale.

## 2. Sistemas de jogo implementados

### 2.1 Progressão (14 reinos)

- `REALMS` com 14 entradas: Qi Condensation (13 níveis), Foundation Establishment, Core Formation, Nascent Soul, Divine Transformation, Void Refinement, Body Integration, Grand Ascension (3 níveis cada), Tribulation Transcendence (1), True Immortal (4), Golden Immortal, Taiyi Jade Immortal, Great Luo, Dao Ancestor (3 cada, último 1).
- `realm_stage_name()` devolve Initial/Intermediate/Final/Peak ou vazio.
- `level_up_cost()` = `REALMS[realm_index]["breakthrough_cost"] / 10.0 * pow(10, cycle) * pow(1.3, level - 1)`.
- `can_breakthrough()` e `breakthrough()` com chance 30%, sobe 15% a cada falha.
- `apply_state()` faz `clampi` no reino (0–13) e nível (1..max_level) — D-018.
- Prestígio zera Qi, reino, nível, discípulos, upgrades, feras, guilda, técnicas — D-017.

### 2.2 Economia

- Upgrades: click_power, passive_rate, sect_bonus, auto_clicker, offline_cap, tech_fireball, tech_sword_art.
- Loja: sword, armor, ring.
- Discípulos: contratação com custo crescente.
- Guilda: join + upgrade com bônus.
- Técnicas: fireball, sword_art, meditation.
- Pílulas: qi_pill, breakthrough_pill com craft.
- Monstros: captura com raridade (common a legendary).
- Torneio: preview + cooldown 60s, recompensa 500 Qi.
- Ruínas: preview com 3 resultados (Qi, fera, técnica).
- Mazmorra: loot (herb, stone, essence, qi).
- Materiais: herb, stone, essence.

### 2.3 Passivo

- `passive_per_second()` única fórmula: `(passive_rate * disciples + auto_click_rate + technique_passive_bonus) * prestige * sect * achievement * beast * guild * memory`.
- Auto-mode: cliques, upgrades, breakthrough, discípulos, guilda, técnicas, loja, pílulas, feras, mazmorra, ruínas, torneio, prestígio automático.

### 2.4 Save

- `SAVE_VERSION := 2`, JSON em `user://save.json` e `user://autosave.json`.
- Escrita atômica: temp + .bak + rename.
- Migração v1→v2 (materiais, pílulas, técnicas, feras, loot).
- Autosave a cada 60s + ao fechar.
- Offline: ganho calculado com `passive_per_second() * elapsed`, cap em `max_offline_hours`.
- Slots: `save_slot_N.json`.

### 2.5 HUD e UI

- Menu radial com 19 opções, anel ou grade (< 880 px).
- Botões arredondados: `StyleBoxFlat` com raio 20 — D-019.
- HUD: Qi, nível, reino + etapa, barra de progresso, conquistas, chance, recarga, resultado.
- Barra de progresso: `progress_target()` → custo do próximo nível; no teto, custo do avanço — D-020.
- Tela de reinos sem rolagem, cor por estado, fonte 28–52 — D-021.
- Biblioteca com ScrollContainer.
- Foco: `_first_button()` pula botão desabilitado.
- Toda tela de conteúdo tem BackButton ligado a `ScreenStack.pop()`.
- Safe area aplicada nas telas.

### 2.6 Áudio

- 20 arquivos WAV gerados via OpenRouter (manifest em `docs/audio_plan_raw.txt` e `docs/audio_plan.json`).
- Síntese Python (`tools/gen_audio.py`): escalas pentatônicas, timbres guzheng/dizi/erhu.
- `AudioManager`: `play_music(id)`, `play_sfx(id)`, `play_click/success/error` com fallback.
- `ScreenStack` toca música da tela ao trocar de cena.
- Música muda pitch com reino/ciclo.

## 3. Testes

- `scenes/tests.tscn` + `scripts/tests.gd`: 111 checagens, 0 falhas.
- Cobertura: upgrade, discípulo, offline cap, timestamp futuro, técnica, fera, torneio, loja, pílula, biblioteca, dungeon, captura, rebind, slot, prestígio, conquista, mentor, HUD torneio, progresso por reino (14 reinos), custo por reino, áudio (20 arquivos + 12 telas), voltar, reino sem rolagem.
- `tools/layout_audit.gd`: 0 falhas em 1080x1920, 1920x1080, 720x1280.
- `tools/save_roundtrip_test.gd`: SAVE_ROUNDTRIP ok.
- `focus_check.tscn`: FOCUS_CHECK ok.
- `offline_test.tscn`: OFFLINE_TEST ok.
- `settings_test.tscn`: SETTINGS_TEST ok.
- `audit_bindings.gd`: 0 problemas.

## 4. Decisões registradas (D-001 a D-023)

- D-014: arte só em `assets/images/`; `imagens/` removida.
- D-015: resultado antes da cobrança (tournament_preview, ruins_preview).
- D-016: ICON_MAX_WIDTH=48 só para botão com ícone (menu radial).
- D-017: prestígio zera tudo que Qi comprou.
- D-018: 14 reinos; clampi no load.
- D-019: botão arredondado StyleBoxFlat raio 20; menu em grade < 880 px.
- D-020: barra de progresso aponta para próximo passo.
- D-021: tela de reinos sem rolagem, cor por estado.
- D-022: áudio gerado por síntese, planejado via OpenRouter.
- D-023: custo de nível cresce com o reino.

## 5. CI e build

- `.github/workflows/build.yml`: job `test` roda --import, tests.tscn, save_roundtrip, layout_audit. Job `export` depende de `test`.
- Preset Android debug no CI.
- Release assinado: bloqueado (sem keystore).

## 0. Incrementos da pesquisa (agentes)

### 0.1 Validação do áudio
- Pesquisa Godot 4.7: os 20 arquivos WAV estão em formato adequado para efeitos curtos. Para música (arquivos longos), Ogg Vorbis seria mais compacto. Considerar conversão futura (T-010 ou melhoria de áudio).
- Os buses (Music, SFX, Ambience, UI, Voice) existem no SaveManager mas os players não usam a propriedade `bus`. Corrigir na melhoria de áudio.

### 0.2 Validação da progressão
- Pesquisa idle games: custo exponencial (base × growth^owned) é o padrão. O jogo usa `breakthrough_cost / 10 * pow(1.3, level - 1)`, que cresce exponencialmente com o reino e com o nível. Consistente com a pesquisa.
- 14 reinos: não é padrão estabelecido, mas válido. Validar medindo intervalos de desbloqueio.

### 0.3 Validação da divisão de código
- Pesquisa Godot 4.7: padrão facade recomendado. O autoload mantém API pública como métodos de encaminhamento. Extrair uma responsabilidade por vez. Verificar com suíte de testes.
- game_manager.gd (718 linhas) está acima do limite de 300 linhas do roadmap. T-010 deve ser priorizado.

## 6. Git

- Último commit: 81761fb10 (main).
- Push feito via cloud_git.
- Branch de trabalho: freebuff/2359f474a1ec0ec43a738fad.