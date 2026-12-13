# Tarefas

Fonte única do trabalho. Base: estado real do repositório em 2026-12-13.

## Legenda

- `aberta` — pode começar.
- `aguarda T-0NN` — sem impedimento externo, mas precisa da tarefa citada primeiro.
- `em andamento` — alguém pegou.
- `bloqueada` — falta decisão ou ferramenta. Ver `blockers.md`.
- `aguarda CI` — mudança feita e verificada localmente, falta ver o workflow rodar.
- `aguarda olho` — medido e aprovado por ferramenta, falta conferir na tela de verdade.
- `concluída` — feito e verificado. Precisa de prova.

## Quadro

| ID | Tarefa | Papel | Status |
|---|---|---|---|
| T-001 | README de instalação, controle e build | 09 | concluída |
| T-002 | CI roda testes antes do export | 08 | aguarda CI |
| T-003 | Cobrir rebind, slot, prestígio, conquista e mentor | 06 | concluída |
| T-004 | Tradução en/pt de verdade | 03 | aberta |
| T-005 | Resultado visível para Tournament e Ruins | 03 | concluída |
| T-006 | Corrigir ganho offline inconsistente | 05 | concluída |
| T-007 | Documentar contrato do `GameManager` | 09 | aberta |
| T-008 | Revisar segredo no repositório e no APK | 07 | aberta |
| T-009 | Build de release Android assinado | 08 | bloqueada |
| T-010 | Quebrar `game_manager.gd` em módulos | 01 | bloqueada |
| T-011 | Teste em aparelho Android real | 04 | bloqueada |
| T-012 | Resolver duplicação `imagens/` x `assets/images/` | 01 | concluída |
| T-013 | Medir orçamento de quadro | 06 | aberta |
| T-014 | Criar branch `develop` como integração | 08 | aberta |
| T-015 | Enquadramento e fonte das telas | 03 | aguarda olho |

---

## T-015 — Enquadramento e fonte das telas

- **Papel:** 03
- **Arquivos:** `assets/theme.tres`, `project.godot`, `scenes/settings.tscn`,
  `scenes/pill_craft.tscn`, `scenes/realm_path.tscn`, `scripts/pill_craft.gd`,
  `scripts/realm_path.gd`, `scripts/settings.gd`, `scripts/game_manager.gd`,
  `scripts/ui_helper.gd`, `tools/layout_audit.gd`
- **Problema:** a fonte de 60 px estava em chave que o Godot ignora; todo texto saía a 16 px.
  Ao ligar a fonte, `pill_craft`, `realm_path` e `settings` estouraram a tela.
- **Aceitação:**
  1. Fonte global aplicada por tema.
  2. Nenhuma tela com controle fora da área em 1080x1920.
  3. Alvo de toque com pelo menos 88 px.
  4. Conteúdo maior que a tela dentro de `ScrollContainer`.
- **Feito em 2026-12-13:** tema criado; três cenas reorganizadas; botões de locale e slot com
  96x96; dois ícones de upgrade que faltavam no mapa; `load_image_texture` recusa caminho vazio.
- **Prova:** `tools/layout_audit.gd` deu `TOTAL_FALHAS=0` em 1080x1920, 1920x1080 e 720x1280.
- **Feito depois:** o auditor passou a testar paisagem e aparelho pequeno. `sect` e `upgrades`
  estouravam a altura e ganharam `ScrollContainer`.
  `tests.tscn` = `TESTS ok`; `save_roundtrip` = `SAVE_ROUNDTRIP ok`.
- **Não verificado:** não vi as telas desenhadas. Sem GPU e sem X nesta VM a captura volta nula.
  Falta abrir no editor e olhar.

## T-001 — README de instalação, controle e build

- **Papel:** 09
- **Arquivos:** `README.md`
- **Problema:** o README tem uma linha. Não explica como abrir nem como jogar.
- **Aceitação:**
  1. Seção "O que é" em três frases.
  2. Como abrir: Godot 4.7, abrir `project.godot`, F5.
  3. Tabela de controle: teclado e controle (cultivar = Espaço / A, voltar = Esc / B).
  4. Como rodar teste headless e como buildar Android.
  5. Caminho real de cada arquivo citado.
- **Depende de:** nada.
- **Feito em 2026-12-13:** README reescrito com o que é o jogo, como abrir, tabela de controle
  (ação definida em `scripts/input_manager.gd`), os três comandos de teste com o resultado
  esperado, build Android com o preset `Android` de `export_presets.cfg` e a tabela de estrutura.
- **Prova:** conferi a existência de cada um dos 23 caminhos citados; nenhum faltando. Nome do
  preset e pasta de saída do APK saíram de `export_presets.cfg`, não de memória.

## T-002 — CI roda testes antes do export

- **Papel:** 08
- **Arquivos:** `.github/workflows/build.yml`
- **Problema:** o workflow importa e exporta. Não roda teste. Build quebrado passa.
- **Aceitação:**
  1. Job separado `test` que roda `godot --headless --path . res://scenes/tests.tscn`.
  2. Job `export` depende de `test`.
  3. Falha de teste falha o workflow.
  4. Log mostra qual asserção falhou.
- **Depende de:** nada. Os dois testes já devolvem código de saída.
- **Feito em 2026-12-13:** job `test` criado. Roda `--import`, `tests.tscn`,
  `save_roundtrip_test.gd` e `tools/layout_audit.gd`. `export` tem `needs: test`.
- **Nota:** o `--import` voltou porque `layout_audit.gd` precisa das texturas importadas.
  Sem ele, o auditor acusa 6 falhas falsas. Os dois testes de jogo passam sem o import.
- **Não verificado:** execução no GitHub Actions. Ver B-006.

## T-003 — Cobrir rebind, slot, prestígio, conquista e mentor

- **Papel:** 06
- **Arquivos:** `scripts/tests.gd`
- **Estado em 2026-12-13:** `tests.tscn` roda headless e sai com 0. Já cobre upgrade, discípulo,
  cap offline, timestamp futuro, técnica, fera, torneio, loja, pílula, biblioteca, dungeon e
  captura de monstro. Já devolve código de saída.
- **Problema:** faltam rebind com conflito, troca de slot, prestígio, conquista e mentor.
- **Aceitação:**
  1. Caso para rebind: duas ações na mesma tecla é recusado; tecla livre é aceita.
  2. Caso para troca de slot: grava no slot 0, troca para 1, volta e confere o estado.
  3. Caso para prestígio: contador sobe, Qi volta ao início, multiplicador dobra.
  4. Caso para conquista: limiar de Qi desbloqueia e aumenta o multiplicador.
  5. Cada caso isola o estado (salvar e restaurar ou resetar `GameManager`).
  6. Resumo final com contagem de passou e falhou.
- **Depende de:** nada.
- **Feito em 2026-12-13:** os 5 casos entraram em `scripts/tests.gd`, com `checar()` que
  conta e nomeia a falha. A suíte antiga virou a verificação "suite anterior".
- **Prova:** `TESTS ok — 22 passou, 0 falhou`, exit 0.
- **Prova de que reprova:** multiplicador de prestígio trocado para 3 →
  `FALHOU: prestigio dobra o multiplicador`, exit 1. Rebind aceitando conflito →
  `FALHOU: rebind recusa tecla ja usada`, exit 1. Feito em cópia em `/tmp`, já removida.

## T-004 — Tradução en/pt de verdade

- **Papel:** 03
- **Arquivos:** `scripts/settings.gd`, telas com texto fixo, `project.godot`, novo arquivo de tradução
- **Problema:** `GameManager.locale` é salvo e nunca lido. A tela oferece "en"/"pt" e nada muda.
  Nenhum arquivo `.translation` existe. Nenhuma chamada `tr()` existe.
- **Aceitação:**
  1. Arquivo de tradução com as chaves das telas e do menu radial.
  2. `locale` aplicado na inicialização e ao trocar na tela.
  3. Trocar locale muda o texto na hora, sem reiniciar.
  4. Nenhum texto fixo em inglês nas telas traduzidas.
- **Depende de:** nada.
- **Risco:** toca quase toda cena. Fazer em duas etapas: infraestrutura, depois telas.

## T-005 — Resultado visível para Tournament e Ruins

- **Papel:** 03
- **Arquivos:** `scripts/radial_menu.gd`, `scripts/game_manager.gd` (só leitura), nova cena de aviso
- **Problema:** `tournament()` e `explore_ruins()` devolvem `bool`. A tela chama e não mostra nada.
  `tournament_cooldown` de 60 s não aparece em lugar nenhum.
- **Aceitação:**
  1. Vitória, derrota e "em recarga" mostram mensagem clara.
  2. Recarga restante visível antes do clique.
  3. Recompensa aparece antes de o Qi mudar na tela.
  4. Bloqueado por gameplay, não por ausência de tela.
- **Depende de:** nada.
- **Feito em 2026-12-13:** `tournament_preview()` e `ruins_preview(roll)` devolvem um dicionário
  com ok, motivo, recompensa e texto. O menu radial mostra a linha, espera 0,8 s e só então
  chama `tournament()` ou `explore_ruins(roll)`. O HUD ganhou a linha "Tournament: wait N s".
- **Prova, lida em execução:** com Qi 2000, a tela escreve "Tournament win: +500 Qi" e o Qi
  continua 2000; 1,2 s depois o Qi vira 2500 e a recarga 59,6 s. Segundo clique em recarga
  mostra "wait 60 s before the next bout". Ruins mostra "ruin beast, passive x1.05" antes do
  Qi sair de 1000 para 900.
- **Limite:** o headless não desenha. A cor e o lugar da linha só se confirmam na tela.
- **Teste permanente (2026-12-13):** `_teste_hud_torneio()` instancia `scenes/main.tscn`, desliga
  o modo automático, zera a taxa passiva e dispara `_run_tournament()`. Ele exige o texto
  "+500" com o Qi parado, Qi +500 depois de 1,2 s, "60" na linha de recarga e altura do HUD
  igual com texto longo. Mutação: sem a espera de 0,8 s, 3 falhas; sem o número, 2 falhas.

## T-006 — Corrigir ganho offline inconsistente

- **Papel:** 05
- **Arquivos:** `scripts/save_manager.gd`, `scripts/game_manager.gd` (só leitura)
- **Problema:** os dois cálculos de ganho passivo divergem. Em `_process`:
  `(passive_rate*disciples + auto_click_rate + technique_passive_bonus) * prestige * sect * achievement * beast * guild * memory`.
  No ganho offline: `(passive_rate*disciples + auto_click_rate) * prestige * sect * achievement`.
  O offline não inclui `technique_passive_bonus`, `beast_bonus`, `guild_bonus` e `memory_multiplier`.
- **Aceitação:**
  1. Uma única função de taxa passiva usada pelos dois caminhos.
  2. Teste que compara ganho online e offline na mesma condição.
  3. Save antigo continua abrindo.
- **Depende de:** T-003 (teste para provar).
- **Nota:** mudar fórmula muda economia. Registrar decisão com o número antes e depois.
- **Feito em 2026-12-13:** `GameManager.passive_per_second()` é a única conta. O `_process`,
  o `save_manager.gd` e o rótulo de `sect` chamam essa função.
- **Números:** no estado do teste (3 discípulos, taxa 2, auto 1, técnica 0,5, prestígio 1,5,
  seita 1,2, conquistas 1,1, fera 1,3, guilda 1,4, memória 1,25) a taxa ia de 13,86 para
  33,78 Qi/s. No teto de 8 h, de 399.168 para 972.864 Qi.
- **Prova:** `TESTS ok — 25 passou, 0 falhou`. Voltando a fórmula antiga no offline, 3
  checagens falham com o nome e a suíte sai com código 1. Save antigo abre: `SAVE_ROUNDTRIP ok`.

## T-007 — Documentar contrato do `GameManager`

- **Papel:** 09
- **Arquivos:** novo `docs/api-documentation.md`
- **Problema:** 718 linhas sem documento. 40+ variáveis e 30+ métodos públicos só no código.
- **Aceitação:**
  1. Lista de sinais, com quando cada um dispara.
  2. Lista de método público: assinatura, efeito, o que retorna.
  3. Lista de campos do save e o tipo de cada um.
  4. Lista de constante de balanceamento (`REALMS`, `UPGRADES`, `SHOP_ITEMS` etc.).
- **Depende de:** nada.

## T-008 — Revisar segredo no repositório e no APK

- **Papel:** 07
- **Arquivos:** todos (somente leitura), `export_presets.cfg`, `.gitignore`
- **Problema:** revisão de segurança nunca foi registrada. Não se sabe se algum arquivo versionado
  tem chave, caminho de máquina ou dado pessoal.
- **Aceitação:**
  1. Varredura de padrão de chave em arquivo versionado. Resultado escrito aqui.
  2. Conferir se `build/` e `.godot/` estão ignorados.
  3. Conferir o que `export_presets.cfg` leva para dentro do APK.
  4. Ações de terceiro do CI conferidas por versão fixa.
- **Depende de:** nada.
- **Limite:** não é teste de invasão. Não há servidor.

## T-009 — Build de release Android assinado (bloqueada)

- **Papel:** 08
- **Arquivos:** `.github/workflows/build.yml`, `export_presets.cfg`
- **Problema:** o CI exporta só debug. Não há APK de release nem assinatura.
- **Aceitação:**
  1. Job de release com keystore vindo de GitHub Secrets.
  2. APK assinado sobe como artefato.
  3. Nenhum arquivo de chave no repositório.
- **Bloqueio:** keystore e senha são ato do humano. Ver `blockers.md` B-003.

## T-010 — Quebrar `game_manager.gd` em módulos (bloqueada)

- **Papel:** 01
- **Arquivos:** `scripts/game_manager.gd` e novos módulos
- **Problema:** 718 linhas misturam progressão, loja, seita, dungeon, captura, conquista, prestígio.
  Toda mudança tem risco alto de efeito colateral.
- **Aceitação:**
  1. Cada módulo com responsabilidade única.
  2. `GameManager` mantém a API pública atual (`capture_state`, `apply_state`, sinais, campos).
  3. Toda a suíte de teste passa antes e depois.
  4. Sem mudança de balanceamento no mesmo passo.
- **Bloqueio:** refatorar sem teste que cubra o comportamento atual é proibido. Depende de T-003.

## T-011 — Teste em aparelho Android real (bloqueada)

- **Papel:** 04
- **Arquivos:** nenhum. É verificação.
- **Aceitação:**
  1. Instalar o APK do CI em aparelho real.
  2. Conferir retrato, safe area, haptics, toque e foco.
  3. Conferir save após matar o app.
  4. Registrar modelo, versão do Android e resultado.
- **Bloqueio:** não há aparelho nem emulador nesta máquina. Ver B-004.

## T-012 — Resolver duplicação `imagens/` x `assets/images/`

- **Papel:** 01
- **Arquivos:** `imagens/` (removida) e `assets/images/` (4,0 MB)
- **Problema:** 56 arquivos duplicados. O jogo usa só `assets/images/`. O repositório carregava
  duas cópias e podia exportar arquivo sem uso.
- **Aceitação:**
  1. Uma origem só para arte usada pelo jogo.
  2. `ASSET_MAP.md` e `README.md` de arte apontam para o caminho real.
  3. Nenhuma referência quebrada em `scenes/` e `scripts/`.
- **Feito em 2026-12-13:** 53 imagens idênticas por SHA-256 foram removidas do Git e do disco.
  Nenhuma era exclusiva. Nada no código citava `imagens/`. Os três documentos de arte foram
  para `docs/art/` e o caminho citado passou a ser `assets/images/`.
- **Prova:** `grep` por `imagens/` só acha histórico em `communication/`. Textura carrega com
  1080x1920. `TESTS ok` e auditor com 0 falhas.
- **Não versionado:** os 53 `.import` de `imagens/` foram apagados junto; não faziam sentido sem
  as imagens.

## T-013 — Medir orçamento de quadro

- **Papel:** 06
- **Arquivos:** `tools/frame_stats.gd`
- **Meta do design doc:** menos de 16,67 ms por quadro a 60 FPS no desktop.
- **Aceitação:**
  1. Rodar `tools/frame_stats.gd` e registrar média, p95 e pior quadro.
  2. Registrar a máquina usada.
  3. Se passar do orçamento, abrir tarefa de otimização com o número.
- **Depende de:** nada. Godot 4.7.2 foi instalado em 2026-12-13.

## T-014 — Criar branch `develop` como integração

- **Papel:** 08
- **Problema:** só existem `main` e branches de trabalho. Não há branch de integração.
- **Aceitação:**
  1. `develop` criada a partir de `main`.
  2. Modelo de branch escrito no README e aqui.
- **Depende de:** nada.
- **Nota:** criar branch e fazer push precisa de pedido do humano.
