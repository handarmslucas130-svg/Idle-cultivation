# Coordenador — Checklist Mestre (Idle Cultivation)

Data: 2026-12-13. Base: commit 5625476a4 (main).

## Regra
O coordenador só para quando todos os itens não bloqueados estiverem concluídos e testados, ou bloqueados com justificativa.

## Fase 1 — Alicerce verificável

### T-002: CI roda testes antes do export
- Status: aguarda verificação no GitHub Actions.
- Bloqueio: B-006 (sem leitura de log).
- Ação: verificar se o job `test` roda e se `export` depende de `test`.
- Verificação: ler log do GitHub Actions (humano).

### T-007: Documentar contrato do GameManager
- Status: aberta.
- Arquivo: docs/api-documentation.md (não existe).
- Aceitação: sinais, métodos públicos, campos do save, constantes de balanceamento.
- Esforço: médio.
- Prioridade: alta (facilita T-010 que já foi feita, e T-004).

### T-008: Revisar segredo no repositório e no APK
- Status: aberta.
- Aceitação: varredura de padrão de chave, conferir .gitignore, conferir export do APK.
- Esforço: baixo.

### T-013: Medir orçamento de quadro
- Status: aberta.
- Arquivo: tools/frame_stats.gd (não existe).
- Meta: < 16,67 ms por quadro a 60 FPS.
- Esforço: baixo.

### T-014: Criar branch develop
- Status: aberta.
- Aceitação: branch develop criada a partir de main.
- Bloqueio: autorização humana.

## Fase 2 — Correção de comportamento (concluída)

- [x] T-003: Ganho offline confere com online
- [x] Reino não cortado no HUD
- [x] Toda ação do menu tem retorno visível
- [x] Barra de progresso aponta para próximo passo
- [x] Botões arredondados
- [x] T-010: Dividir game_manager.gd (776 → 220 linhas, 8 módulos)

## Fase 3 — Alcance (bloqueado por humano)

### T-009: Build de release Android assinado
- Status: bloqueada (B-003: sem keystore).
- Ação humana: criar keystore e salvar como Secret.

### T-011: Teste em aparelho Android real
- Status: bloqueada (B-004: sem aparelho).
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
- [ ] Converter músicas de WAV para Ogg Vorbis — pendente (assets).
- [x] Controle de mudo global — set_bus_mute no settings.

### Testes
- Cobertura de rebind com conflito (parcial).
- Troca de slot (parcial).
- Performance.
- Integração audio-visual.
- Teste de regressão de balanceamento.
- Teste de save com versão futura.

### UI/UX
- Safe area em desktop.
- Suporte a gamepad completo.
- Modo paisagem otimizado.
- Acessibilidade (contraste, tamanho de texto, leitor de tela).
- Localização completa.

### Performance
- Medição de quadro (T-013).
- Otimização de _process (agora em auto_service).
- Lazy loading de texturas.
- Pool de objetos.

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