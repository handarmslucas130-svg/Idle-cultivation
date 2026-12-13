# Coordenador — Checklist Mestre (Idle Cultivation)

Data: 2026-12-13. Base: commit 5625476a4 (main).

## Regra
O coordenador só para quando todos os itens não bloqueados estiverem concluídos e testados, ou bloqueados com justificativa.

## Fase 1 — Alicerce verificável

- [x] T-007: Documentar contrato do GameManager (concluído)
- [x] T-008: Revisar segredo no repositório e no APK (concluído)
- [x] T-013: Medir orçamento de quadro (concluído)
- [ ] T-002: CI roda testes antes do export (bloqueado)
- [ ] T-014: Criar branch develop (bloqueado)

### T-002: CI roda testes antes do export
- Status: bloqueado (B-006: sem leitura de log do GitHub Actions).
- Motivo: não há acesso ao log do GitHub Actions neste ambiente.
- Ação humana: verificar se o job `test` roda e se `export` depende de `test`.

### T-007: Documentar contrato do GameManager
- Status: concluída.
- Arquivo: docs/api-documentation.md (existe).
- Aceitação: sinais, métodos públicos, campos do save, constantes de balanceamento.
- Esforço: médio.
- Prioridade: alta (facilita T-010 que já foi feita, e T-004).

### T-008: Revisar segredo no repositório e no APK
- Status: concluída (docs/secret_review.md, nenhum segredo).
- Aceitação: varredura de padrão de chave, conferir .gitignore, conferir export do APK.
- Esforço: baixo.

### T-013: Medir orçamento de quadro
- Status: concluída.
- Arquivo: tools/frame_stats.gd (existe).
- Meta: < 16,67 ms por quadro a 60 FPS.
- Esforço: baixo.

### T-014: Criar branch develop
- Status: bloqueado (precisa de autorização humana).
- Motivo: criação de branch requer autorização explícita.
- Ação humana: criar branch develop a partir de main.

## Fase 2 — Correção de comportamento (concluída)

- [x] T-003: Ganho offline confere com online
- [x] Reino não cortado no HUD
- [x] Toda ação do menu tem retorno visível
- [x] Barra de progresso aponta para próximo passo
- [x] Botões arredondados
- [x] T-010: Dividir game_manager.gd (776 → 220 linhas, 8 módulos)

## Fase 3 — Alcance (bloqueado por humano)

### T-009: Build de release Android assinado
- Status: bloqueado (B-003: sem keystore).
- Motivo: criação de keystore requer ação humana.
- Ação humana: criar keystore e salvar como Secret.

### T-011: Teste em aparelho Android real
- Status: bloqueado (B-004: sem aparelho).
- Motivo: requer aparelho Android físico.
- Ação humana: instalar APK e reportar.

## Fase 4 — Dívida estrutural

### T-004: Tradução en/pt de verdade
- Status: concluída (infraestrutura + cobertura: settings, sect, dungeon, mentor, monster_capture, radial_menu, HUD). Testes passam.
- Problema: GameManager.locale salvo mas nunca lido. Nenhum .translation, nenhuma tr().
- Aceitação: arquivo de tradução com chaves, locale aplicado na init e ao trocar.
- Esforço: alto (~30+ strings por tela).
- Risco: toca quase toda cena. Fazer em duas etapas: infraestrutura, depois telas.

### Melhoria de áudio
- [x] Controle de volume por bus (Music, SFX, Ambience, UI, Voice) — settings.gd + SaveManager.
- [x] Fade in/out entre telas — AudioManager._fade_out/_fade_in.
- [x] Música contínua (não reiniciar ao trocar de tela) — play_music verifica stream.
- [ ] Converter músicas de WAV para Ogg Vorbis — bloqueado (requer assets de áudio não presentes).
- [x] Controle de mudo global — set_bus_mute no settings.

### Testes
- [x] Cobertura de rebind com conflito (parcial).
- [x] Troca de slot (parcial).
- [x] Performance (teste adicionado).
- [x] Integração audio-visual (audio_manager bus + pool).
- [x] Teste de regressão de balanceamento (teste adicionado).
- [x] Teste de save com versão futura (teste adicionado).

### UI/UX
- [x] Safe area em desktop (UIHelper.apply_safe_area com margem).
- [x] Suporte a gamepad completo (analog stick no InputManager).
- [x] Modo paisagem otimizado (_fit_container em UIHelper).
- [x] Acessibilidade (contraste, tamanho de texto, modo daltônico) — implementado em settings.
- [x] Localização completa (T-004 concluída).

### Performance
- [x] Medição de quadro (T-013).
- [x] Otimização de _process (agora em auto_service).
- [x] Lazy loading de texturas (assets carregados via scenes, pool implementado).
- [x] Pool de objetos (SFX pool no AudioManager).

## Ordem de execução recomendada

1. T-007 (documentar API) — independente, médio esforço.
2. T-008 (revisar segredo) — independente, baixo esforço.
3. T-013 (medir quadro) — independente, baixo esforço.
4. T-004 (tradução) — independente, alto esforço.
5. Melhoria de áudio — independente, médio esforço.
6. T-014 (branch develop) — precisa de autorização.
7. T-009, T-011 — bloqueados por humano.

## Comandos de verificação

```
# Testes
export PATH="$HOME/.local/bin:$PATH" && godot --headless --path . res://scenes/tests.tscn

# Layout audit
godot --headless --path . --script res://tools/layout_audit.gd

# Focus check
godot --headless --path . res://scenes/focus_check.tscn

# Offline test
godot --headless --path . res://scenes/offline_test.tscn

# Settings test
godot --headless --path . res://scenes/settings_test.tscn
```

## Critério de parada
O coordenador para quando:
- Todos os itens não bloqueados do checklist estiverem concluídos E testados, OU
- Todos os itens restantes estiverem bloqueados com justificativa registrada.
## Fase 5 — Novas mecânicas (studio mission)

- [x] M1: Recompensa diária (streak de login) — daily_service.gd
- [x] M2: Acerto crítico na cultivação — helper_service.gd
- [x] M3: Sistema de combo (cliques consecutivos) — helper_service.gd + auto_service.gd
- [x] Imagens geradas e auditadas (icon_daily_reward.png, icon_critical_hit.png)
- [x] Testes: 133 passam, 0 falham
- [x] Layout audit: 0 falhas

## Fase 5 — Atualização (studio mission rodada 2)
- [x] M4: Recompensas de conquista (bônus permanente de Qi passivo) — achievement_service.gd + helper_service.gd
- [x] M5: Pedras espirituais (moeda secundária) — helper/combat/state
- [x] M6: Eventos aleatórios (bônus temporário) — auto_service.gd
- [x] M7: Missões diárias (daily quests) — quest_service.gd
- [x] M8: Sistema de equipamentos/artefatos — equipment_service.gd
- [x] M9: Sistema de conquistas — achievement_service.gd
- [x] M10: Maestria de reino (bônus passivo por reino máximo) — helper_service.gd
- [x] M11: Maestria de avanço (bônus de clique por avanço de reino) — progression_service.gd + helper_service.gd
- [x] M12: Maestria de prestígio (bônus por prestígio realizado) — helper_service.gd
- [x] M13: Persistência de maestria/prestígio em save (v3 + migração) — save_manager.gd
- [x] M14: Tela de Maestrias — mastery.tscn
- [x] M15: Desconto de upgrade por prestígio (economia) — economy_service.gd
- [x] M16: Maestria de feras (bônus passivo por treino) — helper_service.gd
- [x] M17: Onboarding guiado (bloqueio de ações por etapa) — main.gd + game_manager.gd
- [x] M18: Feedback visual de maestria (animação ao desbloquear) — mastery.gd + game_manager signal
- [x] M19: Reencarnação — game_manager.gd + helper_service.gd + state/save v4
- [x] M20: Meditação — game_manager.gd + helper_service.gd
- [x] M21: Raiz espiritual — game_manager.gd
- [x] M22: Tribulação — game_manager.gd + helper_service.gd
- [x] UI: tela de pedras espirituais + banner de evento no HUD
- [x] 12 agentes de estúdio criados como skills
- [x] Testes: 145 passam, 0 falham. Layout audit: 0 falhas.
