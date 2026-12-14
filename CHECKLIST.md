# Mission Checklist — Idle Cultivation (Studio)

Data: 2026-12-13. Missão: gerar agentes de estúdio, implementar mecânicas funcionais, gerar e auditar imagens, buscar skills, testar antes de subir.

## Regra
Marcar [x] a cada etapa concluída. Revisar sempre que houver novas ideias. Testar antes de subir para o GitHub.

## Agentes do estúdio (skills)
- [x] A1: Designer de Mecânicas (idle-cultivation-mechanics-designer)
- [x] A2: Artista (idle-cultivation-artist)
- [x] A3: Scout de Skills (idle-cultivation-skill-scout)
- [x] A4: Game Designer (idle-cultivation-game-designer)
- [x] A5: Revisor de Código (idle-cultivation-code-reviewer)
- [x] A6: QA (idle-cultivation-qa)
- [x] A7: Designer de Áudio (idle-cultivation-audio-designer)
- [x] A8: Localização (idle-cultivation-localization)
- [x] A9: Performance (idle-cultivation-performance)
- [x] A10: Build/Release (idle-cultivation-build)
- [x] A11: UX (idle-cultivation-ux)
- [x] A12: Economia (idle-cultivation-economy)
- [x] A13: Narrativa (idle-cultivation-narrative-designer)
- [x] A14: Analytics (idle-cultivation-analytics-engineer)
- [x] A15: Monetização (idle-cultivation-monetization-designer)
- [x] A16: Backend (idle-cultivation-backend-engineer)
- [x] A17: Acessibilidade (idle-cultivation-accessibility-specialist)
- [x] A18: Mecânicas (idle-cultivation-mechanics-designer)
- [x] A19: Otimizador de Imagens (idle-cultivation-image-optimizer)
- [x] A20: Scout de Skills (idle-cultivation-skill-scout)
- [x] A21: Programador de Gameplay (idle-cultivation-gameplay-programmer)
- [x] A22: Designer de Sistemas (idle-cultivation-systems-designer)
- [x] A23: QA Tester (idle-cultivation-qa-tester)
- [x] A24: Audio Designer (idle-cultivation-audio-designer)
- [x] A25: Narrative Designer (idle-cultivation-narrative-designer)
- [x] A26: Analytics Engineer (idle-cultivation-analytics-engineer)
- [x] A27: Monetization Designer (idle-cultivation-monetization-designer)
- [x] A28: Backend Engineer (idle-cultivation-backend-engineer)
- [x] A29: Gameplay Programmer (idle-cultivation-gameplay-programmer)
- [x] A30: Systems Designer (idle-cultivation-systems-designer)

## Skills relevantes
- [x] B1: Listar skills disponíveis
- [x] B2: Identificar lacunas
- [x] B3: Recomendar skills
- [x] B4: Instalar skills aprovadas (godot-gdscript, godot-ui-control, godot-nodes-scenes, godot-resources, godot-animation)

## Mecânicas funcionais
- [x] C1: Recompensa diária (streak de login)
- [x] C2: Acerto crítico na cultivação
- [x] C3: Sistema de combo (cliques consecutivos)
- [x] C4: Recompensas de conquista (bônus permanente)
- [x] C5: Pedras espirituais (moeda secundária)
- [x] C6: Eventos aleatórios (bônus temporário)
- [x] C7: Estatísticas do jogador (I7)
- [x] C8: Tutorial/onboarding (I6)
- [x] C9: Localização + split radial_menu.gd (tr/CSV, RadialLayout/RadialHud)
- [x] C10: Zonas de cultivo (áreas com bônus) (I2)
- [x] C11: Árvore de habilidades (skill tree) (I1)
- [x] C12: Prestígio em tiers (cascata de moedas) (I3)
- [x] C13: Treinamento de feras (evolução) (I4)
- [x] C14: Tema escuro/claro (I5)
- [x] C15: Gráfico de progresso ao longo do tempo (I8)
- [x] C16: Missões diárias (daily quests)
- [x] C17: Sistema de equipamentos/artefatos (equipment)
- [x] C18: Sistema de conquistas (achievements)
- [x] C19: Maestria de reino (bônus passivo por reino máximo)
- [x] C20: Maestria de avanço (bônus de clique por avanço de reino)
- [x] C21: Maestria de prestígio (bônus por prestígio realizado)
- [x] C22: Persistência de maestria/prestígio em save (v3 + migração)
- [x] C23: Tela de Maestrias (mastery.tscn)
- [x] C24: Desconto de upgrade por prestígio (economia)
- [x] C25: Maestria de feras (bônus passivo por treino)
- [x] C26: Onboarding guiado (bloqueio de ações por etapa)
- [x] C27: Feedback visual de maestria (animação ao desbloquear)
- [x] C28: Reencarnação (reset com multiplicador permanente)
- [x] C29: Meditação (gasto de Qi para bônus passivo)
- [x] C30: Raiz espiritual (escolha de elemento)
- [x] C31: Tribulação (desafio com multiplicador)
- [x] C32: Cena jogável de Reencarnação (reincarnation.tscn) + entrada no menu radial
- [x] C33: Cena jogável de Meditação (meditation.tscn) + entrada no menu radial
- [x] C34: Cena jogável de Raiz Espiritual (spirit_root.tscn) + entrada no menu radial
- [x] C35: Cena jogável de Tribulação (tribulation.tscn) + entrada no menu radial
- [x] C36: Consolidação das migrações de save (save_manager.gd) + capture_state v5
- [x] C37: Karma (boa ação com multiplicador permanente)
- [x] C38: Compreensão (gasto de Qi para bônus passivo/clique)
- [x] C39: Veia espiritual (escolha de elemento com bônus)
- [x] C40: Destino (desafio aleatório com multiplicador)
- [x] C41: Cenas jogáveis (karma, comprehension, spirit_vein, destiny) + entradas no menu radial
- [x] C42: Meridiano (abertura de meridianos com multiplicador)
- [x] C43: Talismã (criação de talismã com poder)
- [x] C44: Formação (implantação de formação com multiplicador)
- [x] C45: Aura (cultivo de aura com multiplicador)
- [x] C46: Cenas jogáveis (meridian, talisman, formation, aura) + entradas no menu radial
- [x] C47: Palácio da Memória (gasto de Qi para bônus passivo/clique)
- [x] C48: Tempero Corporal (gasto de Qi para bônus passivo/clique)
- [x] C49: Guerra de Seita (gasto de Qi para recompensa e multiplicador)
- [x] C50: Evolução de Fera (gasto de Qi para multiplicador de feras)
- [x] C51: Cenas jogáveis (memory, body, war, beast_evolution) + entradas no menu radial
- [x] C52: Ressonância da Alma (gasto de Qi para multiplicador)
- [x] C53: Compreensão do Dao (gasto de pedras para multiplicador)
- [x] C54: Contribuição de Seita (gasto de Qi para multiplicador)
- [x] C55: Fusão de Feras (gasto de Qi para multiplicador)
- [x] C56: Cenas jogáveis (soul_resonance, dao_insight, sect_contribution, beast_fusion) + entradas no menu radial
- [x] C57: Fornalha de Alquimia (gasto de Qi para multiplicador)
- [x] C58: Evolução da Raiz (gasto de Qi para multiplicador)
- [x] C59: Contrato da Alma (gasto de Qi para multiplicador)
- [x] C60: Tesouro da Seita (gasto de Qi e recompensa de pedras)
- [x] C61: Cenas jogáveis (alchemy_furnace, root_evolution, soul_contract, sect_treasury) + entradas no menu radial
- [x] C62: Missão de Seita (gasto de Qi e recompensa de pedras/Qi)
- [x] C63: Incursão em Masmorra (gasto de Qi e recompensa de pedras/Qi)
- [x] C64: Reforga de Artefato (gasto de Qi para multiplicador)
- [x] C65: Ascensão da Raiz (gasto de Qi para multiplicador)
- [x] C66: Cenas jogáveis (sect_mission, dungeon_raid, artifact_reforge, root_ascension) + entradas no menu radial
- [x] C67: Dao Celestial (gasto de pedras para multiplicador)
- [x] C68: Ascensão da Alma (gasto de Qi para multiplicador)
- [x] C69: Fundo de Seita (gasto de Qi para multiplicador)
- [x] C70: Vínculo de Fera (gasto de Qi para multiplicador)
- [x] C71: Cenas jogáveis (heavenly_dao, soul_ascension, sect_fund, beast_bond) + entradas no menu radial
- [x] C72: Purificação do Karma (gasto de Qi para multiplicador)
- [x] C73: Leitura do Destino (gasto de pedras para multiplicador)
- [x] C74: Aprofundamento da Meditação (gasto de Qi para multiplicador)
- [x] C75: Resistência à Tribulação (gasto de Qi para multiplicador)
- [x] C76: Cenas jogáveis (karma_purification, destiny_reading, meditation_deepening, tribulation_endurance) + entradas no menu radial
- [x] C77: Compreensão Celestial (gasto de Qi para multiplicador)
- [x] C78: Refino da Veia Espiritual (gasto de pedras para multiplicador)
- [x] C79: Forja de Elixir (gasto de Qi para bônus de poção)
- [x] C80: Cenas jogáveis (celestial_comprehension, spirit_vein_refinement, elixir_forge) + entradas no menu radial
- [x] C81: Meditação Transcendente (gasto de Qi para multiplicador)
- [x] C82: Forja de Talismã (gasto de Qi para bônus de talismã)
- [x] C83: Cenas jogáveis (meditation_transcendente, talisman_forge) + entradas no menu radial
- [x] C84: Ascensão do Dao (gasto de Qi para multiplicador)
- [x] C85: Refino de Armadura (gasto de Qi para bônus de armadura)
- [x] C86: Cenas jogáveis (dao_ascension, armor_refinement) + entradas no menu radial
- [x] C87: Refino de Arma (gasto de Qi para bônus de arma)
- [x] C88: Meditação Suprema (gasto de Qi para multiplicador)
- [x] C89: Forja de Runa (gasto de pedras para multiplicador)
- [x] C90: Ascensão do Espírito (gasto de Qi para multiplicador)
- [x] C91: Cenas jogáveis (weapon_refinement, supreme_meditation, rune_forge, spirit_ascension) + entradas no menu radial
- [x] C92: Absorção de Essência (gasto de Qi para multiplicador)
- [x] C93: Refino de Joia (gasto de Qi para bônus de anel)
- [x] C94: Forja de Escudo (gasto de Qi para multiplicador)
- [x] C95: Ascensão do Reino (gasto de pedras para multiplicador)
- [x] C96: Cenas jogáveis (essence_absorption, jewel_refinement, shield_forge, realm_ascension) + entradas no menu radial
- [x] C97: Harmonia do Dao (gasto de Qi para multiplicador)
- [x] C98: Refino de Elmo (gasto de Qi para bônus de armadura)
- [x] C99: Cenas jogáveis (dao_harmony, helmet_refinement) + entradas no menu radial

## Imagens (gerar + auditar)
- [x] D1: Gerar ícones para mecânicas novas
- [x] D2: Gerar backgrounds para mecânicas novas
- [x] D3: Auditar todas as imagens geradas
- [x] D4: Registrar auditoria em docs/art_audit.md
- [x] D5: Atualizar ICON_PATHS em game_data.gd

## Testes e qualidade
- [x] E1: Adicionar testes para cada mecânica
- [x] E2: Rodar suíte completa (0 falhas)
- [x] E3: Rodar layout_audit (0 falhas)
- [x] E4: Rodar focus_check
- [x] E5: Rodar offline_test
- [x] E6: Rodar settings_test
- [x] E7: Suíte completa re-executada (245 passou, 0 falhou) após cenas/migração
- [x] E8: Suíte completa re-executada (262 passou, 0 falhou) após novas mecânicas
- [x] E9: Suíte completa re-executada (278 passou, 0 falhou) após novas mecânicas
- [x] E10: Suíte completa re-executada (296 passou, 0 falhou) após novas mecânicas
- [x] E11: Suíte completa re-executada (313 passou, 0 falhou) após novas mecânicas
- [x] E12: Suíte completa re-executada (330 passou, 0 falhou) após novas mecânicas
- [x] E13: Suíte completa re-executada (348 passou, 0 falhou) após novas mecânicas
- [x] E14: Suíte completa re-executada (365 passou, 0 falhou) após novas mecânicas
- [x] E15: Suíte completa re-executada (382 passou, 0 falhou) após novas mecânicas
- [x] E16: Suíte completa re-executada (397 passou, 0 falhou) após novas mecânicas
- [x] E17: Suíte completa re-executada (405 passou, 0 falhou) após novas mecânicas
- [x] E18: Suíte completa re-executada (413 passou, 0 falhou) após novas mecânicas
- [x] E19: Suíte completa re-executada (430 passou, 0 falhou) após novas mecânicas
- [x] E20: Suíte completa re-executada (447 passou, 0 falhou) após novas mecânicas
- [x] E21: Suíte completa re-executada (455 passou, 0 falhou) após novas mecânicas
- [x] E22: Refino de Arma e Meditação Suprema comprovados end-to-end (persistência + migração + ícone auditado); suíte 459 passou, 0 falhou

## Documentação
- [x] F1: Atualizar docs/menu_options.md
- [x] F2: Atualizar docs/coordinator_checklist.md
- [x] F3: Atualizar docs/done_script.md
- [x] F4: Atualizar docs/remaining_script.md
- [x] F5: Atualizar docs/api-documentation.md

## Commit e push
- [x] G1: Commit com escopo separado
- [x] G2: Push via cloud_git
- [x] G3: Verificar push
## Ideas
- [x] Compreensão Celestial (gasto de Qi para multiplicador)
- [x] Refino da Veia Espiritual (gasto de pedras para multiplicador)
- [x] Forja de Elixir (gasto de Qi para bônus de poção)
- [x] Meditação Transcendente (gasto de Qi para multiplicador)
- [x] Forja de Talismã (gasto de Qi para bônus de talismã)
- [x] Ascensão do Dao (gasto de Qi para multiplicador)
- [x] Refino de Armadura (gasto de Qi para bônus de armadura)
- [x] Refino de Arma (gasto de Qi para bônus de arma)
- [x] Meditação Suprema (gasto de Qi para multiplicador)
- [x] Forja de Runa (gasto de pedras para multiplicador)
- [x] Ascensão do Espírito (gasto de Qi para multiplicador)
- [x] Absorção de Essência (gasto de Qi para multiplicador)
- [x] Refino de Joia (gasto de Qi para bônus de anel)
- [x] Forja de Escudo (gasto de Qi para multiplicador)
- [x] Ascensão do Reino (gasto de pedras para multiplicador)
- [x] Harmonia do Dao (gasto de Qi para multiplicador)
- [x] Refino de Elmo (gasto de Qi para bônus de armadura)

## Ideias / revisão — Studio

Backlog do próximo passo. Itens com caixa vazia não foram implementados.

Última execução: 2026-12-14 03:18 UTC
Como atualizar: `python3 tools/studio/run_studio.py --update-checklist`
Cada item novo inclui brief de imagem e requisito de auditoria.
- [ ] S1: Jardim de Ervas — gasta Qi para plantar ervas e colher recursos com o tempo; custo 180 Qi; +2% de ervas por nível.
  - Imagem: `assets/images/icon_herb_garden.png`. Brief: Ícone de um pequeno jardim de ervas com três brotos luminosos e uma folha ao centro; fundo branco; sem texto.
  - Auditoria: 128x128 RGBA, transparência real, sem texto; registrar em docs/art_audit.md.
- [ ] S2: Sino da Serenidade — gasta Qi para tocar o sino e baratear a próxima compra; custo 220 Qi; -1% no custo de upgrades por nível (limite de 20%).
  - Imagem: `assets/images/icon_serenity_bell.png`. Brief: Ícone de um sino de bronze com ondas de som suaves e um brilho azul; fundo branco; sem texto.
  - Auditoria: 128x128 RGBA, transparência real, sem texto; registrar em docs/art_audit.md.
- [ ] S3: Cálice da Lua — gasta pedras para manter o combo ativo por mais tempo; custo 5 pedras espirituais; +0,5 s na janela de combo por nível.
  - Imagem: `assets/images/icon_moon_chalice.png`. Brief: Ícone de um cálice prateado com uma lua crescente flutuando acima; fundo branco; sem texto.
  - Auditoria: 128x128 RGBA, transparência real, sem texto; registrar em docs/art_audit.md.
- [ ] S4: Relicário de Qi — gasta Qi para guardar uma parte e sacar depois com bônus; custo 160 Qi; guarda 10% do Qi por 60 s e devolve com +5%.
  - Imagem: `assets/images/icon_qi_reliquary.png`. Brief: Ícone de um relicário de jade com Qi azul girando dentro; fundo branco; sem texto.
  - Auditoria: 128x128 RGBA, transparência real, sem texto; registrar em docs/art_audit.md.
