# Idle Cultivation — O que falta fazer (técnico)

Data: 2026-12-13. Base: commit 81761fb10 (main).

## 1. Tarefas abertas

### T-002 — CI roda testes antes do export
- Status: aguarda CI.
- Feito localmente: job `test` criado, `export` depende de `test`.
- Falta: ver o workflow rodar no GitHub Actions. Bloqueio B-006 (sem leitura de log).

### T-004 — Tradução en/pt de verdade
- Status: concluída (infraestrutura + cobertura principal).
- Problema: `GameManager.locale` salvo mas nunca lido. Nenhum `.translation`, nenhuma chamada `tr()`.
- Arquivos: `scripts/settings.gd`, telas com texto fixo, `project.godot`, novo arquivo de tradução.
- Aceitação: arquivo de tradução com chaves, locale aplicado na init e ao trocar, troca muda texto na hora, nenhum texto fixo em inglês.
- Risco: toca quase toda cena. Fazer em duas etapas: infraestrutura, depois telas.
- Esforço: alto. ~30+ strings por tela.

### T-007 — Documentar contrato do GameManager
- Status: concluída (docs/api-documentation.md).
- Arquivo: novo `docs/api-documentation.md`.
- Aceitação: sinais (quando disparam), métodos públicos (assinatura, efeito, retorno), campos do save (tipo), constantes de balanceamento.
- Esforço: médio. 40+ variáveis, 30+ métodos.

### T-008 — Revisar segredo no repositório e no APK
- Status: concluída (docs/secret_review.md, nenhum segredo encontrado).
- Arquivos: todos (somente leitura), `export_presets.cfg`, `.gitignore`.
- Aceitação: varredura de padrão de chave, conferir `.gitignore`, conferir o que exporta no APK, ações de CI por versão fixa.
- Esforço: baixo.

### T-009 — Build de release Android assinado
- Status: bloqueada (B-003: sem keystore).
- Aceitação: job de release com keystore de GitHub Secrets, APK assinado como artefato, nenhuma chave no repo.
- Bloqueio: humano cria keystore e salva como Secret.

### T-010 — Quebrar game_manager.gd em módulos
- Status: concluída (776 → 220 linhas, 8 módulos).
- Problema: 718 linhas misturam progressão, loja, seita, dungeon, captura, conquista, prestígio.
- Aceitação: módulos com responsabilidade única, API pública mantida, suíte passa antes e depois, sem mudança de balanceamento.
- Esforço: alto. Risco alto de efeito colateral.
- Dependência: T-003 concluída.

### T-011 — Teste em aparelho Android real
- Status: bloqueada (B-004: sem aparelho).
- Aceitação: instalar APK, conferir retrato, safe area, haptics, toque, foco, save após matar app.
- Bloqueio: humano instala e reporta.

### T-013 — Medir orçamento de quadro
- Status: concluída (tools/frame_stats.gd criado).
- Arquivo: `tools/frame_stats.gd` (não existe ainda).
- Meta: < 16,67 ms por quadro a 60 FPS.
- Aceitação: rodar e registrar média, p95, pior quadro, máquina usada.
- Esforço: baixo.

### T-014 — Criar branch develop
- Status: aberta.
- Aceitação: `develop` criada a partir de `main`, modelo de branch no README.
- Bloqueio: criar branch e push precisa de pedido do humano (já fez push antes, mas branch nova é decisão).

## 2. Bloqueios ativos

| ID | Bloqueio | Dono | Tarefas |
|---|---|---|---|
| B-002 | Sem `gh` e sem token GitHub | humano | T-002, T-014, PRs |
| B-003 | Sem keystore de release | humano | T-009 |
| B-004 | Sem aparelho Android e SDK | humano | T-011 |
| B-006 | Sem leitura de log do GitHub Actions | humano | T-002, T-009 |
| B-007 | keytar não carrega (sem libsecret/D-Bus) | humano | nenhuma do jogo |

## 0. Incrementos da pesquisa (agentes)

### 0.1 Divisão de game_manager.gd (T-010)
- Pesquisa Godot 4.7: usar padrão facade — autoload fino que delega para serviços focados via `preload()` + `.new()`. Manter API pública como métodos de encaminhamento (forwarding). Extrair uma responsabilidade por vez. Verificar cada extração com a suíte de testes.
- Padrão: `const SaveService = preload("res://game/services/save_service.gd")` → `_save = SaveService.new()` → `func save_game(): _save.save_game()`.
- Serviços sem nó: script instanciado. Serviços com ciclo de vida: nó filho.

### 0.2 Áudio
- Pesquisa Godot 4.7: buses Music, SFX, Ambience, UI, Voice roteados para Master. Volume por bus via `AudioServer.get_bus_index()` + `set_bus_volume_db()`. Crossfade com dois players + Tween. WAV para efeitos curtos (baixo CPU). Ogg Vorbis para música (compacto). Evitar carregar arquivos grandes em buffer de memória.
- Ação: implementar controle de volume por bus, fade entre telas, e converter músicas para Ogg Vorbis.

### 0.3 Progressão
- Pesquisa idle games: custo exponencial (base × growth^owned). Usar tiers para moldar tempo entre desbloqueios. Prestígio com cascata de moedas. Prevenção de soft-lock via simulação e playthroughs automatizados.
- Nota: 14 tiers não é padrão estabelecido. Validar medindo intervalos de desbloqueio.

### 0.4 Segurança
- T-008 deve incluir: varredura de padrão de chave, conferir `.gitignore`, conferir export do APK, ações de CI por versão fixa. Adicionar testes de segurança (save com versão futura deve ser recusado).

## 3. Débito técnico

### 3.1 game_manager.gd (718 linhas)
- Mistura progressão, loja, seita, dungeon, captura, conquista, prestígio.
- Toda mudança tem risco alto de efeito colateral.
- T-010 propõe divisão em módulos com API pública mantida.
- Bloqueado até T-003 (concluído, pode desbloquear).

### 3.2 Tradução inexistente
- `GameManager.locale` salvo mas nunca lido.
- Nenhum `.translation`, nenhuma chamada `tr()`.
- T-004 aberta.

### 3.3 README mínimo
- T-001 concluída, mas pode melhorar.
- Falta documentar API do GameManager (T-007).

### 3.4 Áudio
- 20 arquivos gerados por síntese (qualidade baixa).
- Música por tela funciona, mas sem controle de volume por bus (Music, SFX etc. existem mas não são usados pelos players).
- Sem fade in/out entre telas.
- Sem música de fundo contínua (cada tela reinicia a música).
- `_make_tone` e `_make_music_stream` em main.gd não usados (código morto).

### 3.5 Testes
- 111 checagens, mas não cobrem: rebind com conflito (parcial), troca de slot (parcial), performance, integração audio-visual.
- Sem teste de regressão de balanceamento.
- Sem teste de save com versão futura.

### 3.6 UI/UX
- Safe area só em mobile (desktop não aplica).
- Sem suporte a gamepad completo (foco parcial).
- Sem modo paisagem otimizado (stretch expand, mas layout pode quebrar).
- Sem acessibilidade (cor como único sinal, texto pequeno).
- Sem localização (inglês fixo).

### 3.7 Performance
- Sem medição de quadro (T-013 aberta).
- `game_manager.gd` com 718 linhas e lógica pesada em `_process`.
- `_texture_cache` pode crescer indefinidamente.
- Audio streams carregados sob demanda mas cacheados para sempre.

### 3.8 Segurança
- T-008 aberta: revisão de segredo nunca registrada.
- `export_presets.cfg` pode levar dados para o APK.
- Ações de CI não conferidas por versão fixa.

## 4. Funcionalidades ausentes (fora de escopo por decisão)

- Servidor, conta de usuário, banco de dados (D-010).
- Loja integrada e compra real (design doc).
- Multijogador (design doc).
- Arte 3D (design doc).
- Notificações push.
- Cloud save.
- Leaderboards.
- Achievements do Google Play / Game Center.

## 5. Melhorias sugeridas (não decididas)

### 5.1 Áudio
- Controle de volume por bus (Music, SFX, Ambience, UI, Voice).
- Fade in/out entre telas.
- Música contínua (não reiniciar ao trocar de tela).
- Áudio de qualidade melhor (samples reais ou síntese mais avançada).
- Controle de mudo global.

### 5.2 Progressão
- Indicador visual de progresso geral (0% a 100% nos 14 reinos).
- Notificação de level up / breakthrough.
- Animação de transição entre reinos.
- Desbloqueio de conteúdo por reino.

### 5.3 UI
- Tema escuro/claro.
- Modo paisagem otimizado.
- Acessibilidade: contraste, tamanho de texto, leitor de tela.
- Localização completa (en/pt no mínimo).
- Onboarding/tutorial.

### 5.4 Save
- Cloud save (Google Play Games / iCloud).
- Múltiplos slots com preview.
- Export/import de save.
- Backup automático periódico.

### 5.5 Gameplay
- Eventos aleatórios.
- Conquistas (achievements) do sistema operacional.
- Estatísticas do jogador.
- Gráfico de progresso ao longo do tempo.

### 5.6 Performance
- Medição de frame (T-013).
- Otimização de `_process` (atualmente faz muita coisa).
- Lazy loading de texturas.
- Pool de objetos para partículas/efeitos.

### 5.7 Código
- Divisão de `game_manager.gd` (T-010).
- Documentação de API (T-007).
- Testes de integração.
- Linting e formatação automática.

## 6. Ordem recomendada (por prioridade)

1. T-010 (dividir game_manager.gd) — desbloqueado por T-003.
2. T-007 (documentar API) — independente.
3. T-004 (tradução) — independente, alto esforço.
4. T-013 (medir quadro) — independente, baixo esforço.
5. T-008 (revisar segredo) — independente, baixo esforço.
6. T-014 (branch develop) — precisa de autorização humana.
7. T-009 (release assinado) — bloqueado por keystore.
8. T-011 (teste em aparelho) — bloqueado por aparelho.
9. T-002 (CI) — aguarda verificação no GitHub.

## 7. Critérios de saída por fase

### Fase 1 — Alicerce verificável
- CI falha quando teste falha.
- README permite rodar sem perguntar.
- Contrato do GameManager documentado.

### Fase 2 — Correção de comportamento
- Ganho offline confere com online (feito).
- Toda ação do menu tem retorno visível (feito).
- Reino não cortado no HUD (feito).

### Fase 3 — Alcance
- APK instalado em aparelho real.
- Troca de idioma muda tela na hora.
- APK de release assinado.

### Fase 4 — Dívida estrutural
- Nenhum arquivo de lógica acima de 300 linhas.
- Suíte passa antes e depois da divisão.
- Medição de quadro contra meta.