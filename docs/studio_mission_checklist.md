# Studio Mission — Checklist (Idle Cultivation)

Data: 2026-12-13. Missão: gerar agentes de estúdio, implementar novas mecânicas funcionais, gerar e auditar imagens, buscar skills, testar e subir.

## Regra
Marcar [x] a cada etapa concluída. Revisar sempre que houver novas ideias. Testar antes de subir para o GitHub.

## Fase A — Agentes do estúdio

- [x] A1: Criar agente Designer de Mecânicas (idle-cultivation-mechanics-designer)
- [x] A2: Criar agente Artista (idle-cultivation-artist)
- [x] A3: Criar agente Scout de Skills (idle-cultivation-skill-scout)
- [x] A4: Criar agente Game Designer (idle-cultivation-game-designer)
- [x] A5: Criar agente Revisor de Código (idle-cultivation-code-reviewer)
- [ ] A6: Criar agente QA (idle-cultivation-qa) — pendente (limite de 5 skills por execução; criar em próxima rodada)
- [ ] A7: Criar agente Designer de Áudio (idle-cultivation-audio-designer) — pendente
- [ ] A8: Criar agente Localização (idle-cultivation-localization) — pendente
- [ ] A9: Criar agente Performance (idle-cultivation-performance) — pendente
- [ ] A10: Criar agente Build/Release (idle-cultivation-build) — pendente
- [ ] A11: Criar agente UX (idle-cultivation-ux) — pendente
- [ ] A12: Criar agente Economia (idle-cultivation-economy) — pendente

## Fase B — Skills relevantes

- [x] B1: Listar skills disponíveis
- [x] B2: Identificar lacunas
- [x] B3: Recomendar skills
- [ ] B4: Instalar skills aprovadas

## Fase C — Novas mecânicas (OpenRouter planeja, implementa, testa)

- [x] C1: Mecânica 1 — Recompensa diária (streak de login)
- [x] C2: Mecânica 2 — Golpe crítico na cultivação
- [x] C3: Mecânica 3 — Sistema de combo (cliques consecutivos)
- [ ] C4: Mecânica 4 — Recompensas de conquista (bônus permanente)
- [ ] C5: Mecânica 5 — Pedras espirituais (moeda secundária)
- [ ] C6: Mecânica 6 — Eventos aleatórios (bônus temporário)

## Fase D — Imagens (gerar + auditar)

- [x] D1: Gerar ícones para mecânicas novas
- [ ] D2: Gerar backgrounds para mecânicas novas
- [x] D3: Auditar todas as imagens geradas
- [x] D4: Registrar auditoria em docs/art_audit.md
- [x] D5: Atualizar ICON_PATHS em game_data.gd

## Fase E — Testes e qualidade

- [x] E1: Adicionar testes para cada mecânica
- [x] E2: Rodar suíte completa (0 falhas)
- [x] E3: Rodar layout_audit (0 falhas)
- [ ] E4: Rodar focus_check
- [ ] E5: Rodar offline_test
- [ ] E6: Rodar settings_test

## Fase F — Documentação

- [ ] F1: Atualizar docs/menu_options.md
- [ ] F2: Atualizar docs/coordinator_checklist.md
- [ ] F3: Atualizar docs/done_script.md
- [ ] F4: Atualizar docs/remaining_script.md
- [ ] F5: Atualizar docs/api-documentation.md

## Fase G — Commit e push

- [ ] G1: Commit com escopo separado
- [ ] G2: Push via cloud_git
- [ ] G3: Verificar push

## Ideias adicionais (revisar sempre)

- [ ] I1: Árvore de habilidades (skill tree)
- [ ] I2: Zonas de cultivo (áreas com bônus)
- [ ] I3: Prestígio em tiers (cascata de moedas)
- [ ] I4: Treinamento de feras (evolução)
- [ ] I5: Tema escuro/claro
- [ ] I6: Onboarding/tutorial
- [ ] I7: Estatísticas do jogador
- [ ] I8: Gráfico de progresso ao longo do tempo