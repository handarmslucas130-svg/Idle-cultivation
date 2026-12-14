# Auditoria de Arte (Idle Cultivation)

Data: 2026-12-13.

## Imagens geradas nesta missão

### icon_daily_reward.png
- Mecânica: Recompensa diária (streak de login).
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Tamanho: ~40 KB.
- Transparência: sim (fundo removido).
- Artefatos visíveis: não.
- Estilo consistente: sim (dourado/verde jade, tema cultivo).
- Status: APROVADA.

### icon_critical_hit.png
- Mecânica: Acerto crítico na cultivação.
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Tamanho: ~43 KB.
- Transparência: sim (fundo removido).
- Artefatos visíveis: não (regenerada após primeira tentativa com artefatos).
- Estilo consistente: sim (ciano/dourado, tema cultivo).
- Status: APROVADA.

## Checklist de auditoria aplicado
- [x] Formato correto (PNG)
- [x] Dimensões adequadas (128x128)
- [x] Tamanho de arquivo OK (< 100KB)
- [x] Transparência OK
- [x] Sem artefatos visíveis
- [x] Estilo consistente
- [x] Registrada em docs/art_audit.md

### icon_reincarnation.png
- Mecânica: Reencarnação (reset com multiplicador permanente).
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Transparência: sim (fundo removido).
- Status: APROVADA.

### icon_meditation.png
- Mecânica: Meditação (gasto de Qi para bônus passivo).
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Transparência: sim (fundo removido).
- Status: APROVADA.

### icon_spirit_root.png
- Mecânica: Raiz espiritual (escolha de elemento).
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Transparência: sim (fundo removido).
- Status: APROVADA.

### icon_tribulation.png
- Mecânica: Tribulação (desafio com multiplicador).
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Transparência: sim (fundo removido).
- Status: APROVADA.
### icon_spiritual_stone.png
- Mecânica: Pedras espirituais (moeda secundária).
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Tamanho: ~40 KB.
- Transparência: sim.
- Artefatos visíveis: não.
- Estilo consistente: sim.
- Status: APROVADA.

### icon_random_event.png
- Mecânica: Eventos aleatórios (bônus temporário).
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Tamanho: ~40 KB.
- Transparência: sim.
- Artefatos visíveis: não.
- Estilo consistente: sim.
- Status: APROVADA.

### icon_stats.png
- Mecânica: Estatísticas do jogador.
- Formato: PNG, RGBA.
- Dimensões: 128x128.
- Tamanho: ~6 KB.
- Transparência: sim.
- Artefatos visíveis: não.
- Estilo consistente: sim.
- Status: APROVADA.

## D2 — Backgrounds para mecânicas novas
- Arquivo: assets/images/bg_mechanics.png
- Formato: PNG, RGB, 1392x752, sem transparência (OK para background).
- Aplicado em: zones, skill_tree, prestige_tiers, beast_training, progress_chart, spiritual_stones, stats, tutorial.
- Auditoria: dimensões adequadas para 16:9, sem texto, sem personagens, estilo coerente.

## Daily Quests — icon_daily_quest.png
- Arquivo: assets/images/icon_daily_quest.png
- Formato: PNG, RGBA, 128x128, transparência OK (12514/16384 px transparentes).
- Auditoria: dimensões adequadas, sem texto, estilo coerente.

## Equipment — icon_equipment.png
- Arquivo: assets/images/icon_equipment.png
- Formato: PNG, RGBA, 128x128, transparência OK (13576/16384 px transparentes).
- Auditoria: dimensões adequadas, sem texto, estilo coerente.

## Achievements — icon_achievement.png
- Arquivo: assets/images/icon_achievement.png
- Formato: PNG, RGBA, 128x128, transparência OK (13242/16384 px transparentes).
- Auditoria: dimensões adequadas, sem texto, estilo coerente.

## Jardim de Ervas — icon_herb_garden.png
- Arquivo: assets/images/icon_herb_garden.png
- Formato: PNG, RGBA, 128x128.
- Transparência: 13119 pixels transparentes.
- Auditoria: image_agent.py audit --strict aprovou.
- Brief: jardim de ervas com três brotos luminosos e uma folha ao centro, sem texto.
- Status: APROVADA.

## Sino da Serenidade — icon_serenity_bell.png
- Arquivo: assets/images/icon_serenity_bell.png
- Formato: PNG, RGBA, 128x128.
- Transparência: 13133 pixels transparentes.
- Auditoria: image_agent.py audit --strict aprovou.
- Status: APROVADA.

## Cálice da Lua — icon_moon_chalice.png
- Arquivo: assets/images/icon_moon_chalice.png
- Formato: PNG, RGBA, 128x128.
- Transparência: 14429 pixels transparentes.
- Auditoria: image_agent.py audit --strict aprovou.
- Status: APROVADA.

## Relicário de Qi — icon_qi_reliquary.png
- Arquivo: assets/images/icon_qi_reliquary.png
- Formato: PNG, RGBA, 128x128.
- Transparência: 13134 pixels transparentes.
- Auditoria: image_agent.py audit --strict aprovou.
- Status: APROVADA.
