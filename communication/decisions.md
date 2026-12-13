# Decisões

Uma linha de cabeçalho por decisão. Mudou de ideia? Não apague: escreva uma decisão nova que
substitui a antiga.

## Formato

`D-0NN — título — data — estado`

Estado: `vigente`, `substituída por D-0NN`, `proposta`, `recusada`.

---

## D-001 — O repositório é a memória da equipe

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** tarefa, decisão, bloqueio e roteiro vivem em `communication/` e `planning/`.
  Nenhum agente depende só do histórico de conversa.
- **Motivo:** a conversa se perde. O repositório fica.

## D-002 — Nove papéis, um agente

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** os agentes 00 a 09 são papéis descritos em `ai/*.md`, não nove modelos separados.
  O mesmo agente veste um papel por tarefa.
- **Motivo:** não há nove IAs disponíveis com acesso ao repositório. Fingir que há criaria tarefa
  sem dono e revisão falsa.
- **Consequência:** não existe revisão cruzada real entre modelos. A revisão é do papel contra
  a regra escrita e contra o teste.

## D-003 — Modelo de branch

- **Data:** 2026-12-13
- **Estado:** proposta
- **Decisão:** `main` estável, `develop` integração, `feature/T-0NN-slug` por tarefa,
  `hotfix/T-0NN-slug` para urgência. Push em `main` só com pedido do humano.
- **Pendência:** `develop` ainda não existe. Ver T-014.
- **Observação:** hoje só existem `main` e a branch de trabalho.

## D-004 — Ordem de prioridade

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** 1) save e dado do jogador, 2) teste que prova, 3) correção de defeito visível,
  4) recurso novo, 5) estética. Recurso novo não passa na frente de save quebrado.
- **Motivo:** jogo idle perde valor se o progresso se perde.

## D-005 — Teste antes do export no CI

- **Data:** 2026-12-13
- **Estado:** proposta
- **Decisão:** o job `export` depende de um job `test`. Teste falhou, não exporta.
- **Pendência:** depende de T-003. Hoje o teste não devolve código de saída.

## D-006 — Nada de chave no repositório

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** chave de API e keystore vivem em Secret. Nunca em arquivo, commit, log ou mensagem.
- **Consequência:** build de release assinado é bloqueio do humano. Ver B-003.

## D-007 — Mudança de save exige versão e migração

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** campo novo no save aumenta `SAVE_VERSION` e ganha bloco de migração. Save de versão
  futura não pode destruir o save atual.
- **Motivo:** `save_manager.gd` já recusa versão futura devolvendo vazio. Manter esse contrato.

## D-008 — Ganho passivo em uma função só

- **Data:** 2026-12-13
- **Estado:** vigente desde a T-006
- **Decisão:** cálculo online, offline e o rótulo de `sect` usam `GameManager.passive_per_second()`.
  Não existe segunda fórmula.
- **Antes:** offline = `(passive_rate*disciples + auto_click_rate) * prestígio * seita * conquista`,
  sem técnica, fera, guilda e memória.
- **Depois, no estado do teste:** 13,86 Qi/s viram 33,78 Qi/s; no teto de 8 h, 399.168 Qi viram
  972.864 Qi. Ganho offline sobe 2,44x, mas só quando aqueles bônus existem; sem eles, nada muda.
- **Prova:** `TESTS ok — 25 passou, 0 falhou`; com a fórmula antiga, 3 falhas e código 1.

## D-009 — Não apagar arte sem autorização

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** `imagens/` não é removida até o humano decidir. Ver B-005 e T-012.
- **Motivo:** apagar arquivo é ação difícil de desfazer sem o histórico do Git.
- **Atualização 2026-12-13:** o humano pediu a decisão. Removida, com prova de duplicata. Ver D-014.

## D-010 — Sem banco de dados

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** persistência é JSON local em `user://`. Jogo single-player. Não propor servidor,
  SQL ou conta de usuário sem pedido.
- **Motivo:** o design doc define single-player como escopo.

## D-018 — Catorze reinos, com sub-reino por nível

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** `REALMS` tem 14 entradas. Condensação de Qi tem 13 níveis sem nome de etapa.
  Dois reinos têm 1 nível sem etapa: Transcendência da Tribulação e Ancestral do Dao. Imortal
  Verdadeiro tem 4 níveis, com auge no último. Os outros nove têm 3 níveis.
- **Como se lê a etapa:** `GameManager.realm_stage_name()` devolve o nome do nível atual
  (Initial, Intermediate, Final, Peak) ou vazio. O HUD mostra reino e etapa; `realm_path`
  mostra a lista de etapas de cada reino.
- **Custo:** segue a escala de antes, 100 Qi vezes 10 a cada reino, até 10^15 no Ancestral do
  Dao. O multiplicador do salto sobe de 2 ate 500.
- **Compatibilidade:** o save guarda `realm_index` e `level`. Um save antigo abre, mas o índice
  6 agora é Grande Ascensão, não Ascensão Imortal. Não há migração; o jogador continua no
  reino de mesmo índice.
- **Limite na carga:** `apply_state()` faz `clampi` no reino (0 a 13) e no nível (1 até o
  `max_level` do reino). Sem isso, um save com nível 10 no índice 6 mostrava "Level: 10 / 3" e
  um índice 99 quebrava a leitura da tabela.
- **Prova:** 9 checagens em `scripts/tests.gd` e `TOTAL_FALHAS=0` em `realm_path` nos três
  tamanhos.

## D-017 — Prestígio zera tudo que o Qi comprou

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** `prestige()` zera Qi, reino, nível, discípulos, upgrades, feras e o bônus de
  fera, guilda e o bônus de guilda, técnicas aprendidas e os dois bônus de técnica. Só crescem
  os multiplicadores de prestígio e de memória, e as conquistas ficam.
- **Motivo:** antes, feras, guilda e técnicas sobreviviam ao prestígio. O jogador perdia
  discípulos e upgrades comprados com Qi, mas ficava com bônus comprados com o mesmo Qi.
- **Prova:** 3 checagens em `scripts/tests.gd`. Apagar os resets novos derruba as 3 e a suíte
  sai com código 1.

## D-016 — Ícone de botão só onde o botão tem ícone

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** `UIScale.ICON_MAX_WIDTH = 48` vale para botão que recebe textura em `icon`. Hoje
  isso acontece só no menu radial. `sect` e `upgrades` ficam com botões só de texto. O ícone da
  linha dessas telas é um `TextureRect` de 64 em `UIHelper.build_row()`, governado ali.
- **Motivo:** em `upgrades`, cada linha já mostra o ícone do upgrade. Botar o mesmo ícone no
  Buy repete a imagem e come largura. Em `sect`, os botões são largos e de texto; dar ícone
  exigiria arte nova (Back, Join, Upgrade Guild) que não existe em `assets/images/`.
- **Prova da medição:** em `sect`, 6 botões e 0 com textura; em `upgrades`, 9 botões e 0 com
  textura; o `TextureRect` de cada linha mede 64. No menu radial, `Option_cultivate` responde 48.
- **Consequência:** nenhum código muda. A regra do 48 continua num dono só, e o teste visual
  dela se faz no menu radial. `sect` e `upgrades` se aprovam pelo ícone da linha, não do botão.

## D-015 — Resultado primeiro, cobrança depois

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** ação com resultado mostra o texto antes de mudar o Qi. `tournament_preview()` e
  `ruins_preview(roll)` calculam sem efeito colateral. O menu mostra, espera 0,8 s e aplica com
  `tournament()` ou `explore_ruins(roll)`.
- **Motivo:** sem isso o jogador vê o número mudar sem saber por quê, e perde a noção do custo.
- **Consequência:** a ação tem dois passos. Quem chamar só `tournament()` continua funcionando;
  a prévia não muda Qi, recarga, fera nem técnica, e o teste prova isso.

## D-014 — Uma origem só de arte

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** arte do jogo fica em `assets/images/`. Documentos de arte ficam em `docs/art/`.
  `imagens/` não volta.
- **Prova da remoção:** as 53 imagens tinham SHA-256 igual às de `assets/images/`; nenhuma era
  exclusiva e nenhum `.gd` ou `.tscn` citava `imagens/`.
- **Consequência:** 3,6 MB e 56 arquivos a menos no repositório. T-012 fechada.

## D-023 — Custo de nível cresce com o reino

- **Data:** 2026-12-13
- **Estado:** vigente
- **Fato:** `level_up_cost()` devolvia `10.0 * pow(1.3, level - 1)`, sem levar o reino em
  conta. No reino 13 (Ancestral do Dao) o primeiro nível ainda custava 10 Qi, desproporcional
  ao custo de avanço (10^15 Qi).
- **Decisão:** `level_up_cost()` passa a usar `REALMS[realm_index]["breakthrough_cost"] / 10.0`
  como base, multiplicado por `pow(10.0, cycle)` no último reino, e por `pow(1.3, level - 1)`.
  Assim o custo do primeiro nível do reino 0 é 10 e cresce com o reino. Teste
  `_teste_custo_nivel_cresce_com_reino` cobre os 14 reinos, o efeito do nível e do ciclo.
- **Consequência:** suíte sobe para 79 checagens, 0 falhas.

## D-022 — Áudio gerado por síntese, planejado via OpenRouter

- **Data:** 2026-12-13
- **Estado:** vigente
- **Fato:** o jogo usava tons sintéticos curtos no `AudioManager` e um tom contínuo no `main.gd`.
  Não havia música por tela nem SFX dedicados.
- **Decisão:** usar OpenRouter (`OPENROUTER_API_KEY`) para planejar 20 assets (12 músicas + 8 SFX)
  em estilo xianxia, salvos em `docs/audio_plan_raw.txt` e `docs/audio_plan.json`. Os arquivos
  `.wav` (22050 Hz, 16 bits, mono) são sintetizados em Python (`tools/gen_audio.py`) com escalas
  pentatônicas e timbres de guzheng, dizi e erhu. O `AudioManager` carrega os arquivos sob demanda
  e expõe `play_music(id)` e `play_sfx(id)`. O `ScreenStack` toca a música da tela ao trocar de
  cena; o menu principal toca `main_music`. Os métodos antigos (`play_click`, `play_success`,
  `play_error`) permanecem com fallback para tom sintético se o arquivo faltar.
- **Consequência:** 20 arquivos em `assets/audio/` (~29 MB). `main.gd` deixou de ter o próprio
  `music_player`. Testes e auditoria seguem em 0 falhas.

## D-021 — Tela de reinos sem rolagem e com cor por estado

- **Data:** 2026-12-13
- **Estado:** vigente
- **Fato:** `realm_path.tscn` usava `ScrollContainer` e cada reino era um bloco de duas linhas com
  fonte 60 e 48. O conteúdo passava de 5.600 px em 720x1280, então o jogador rolava para ver 14
  reinos. Todas as fontes usavam a cor padrão do tema.
- **Decisão:** remover a rolagem. A tela calcula a fonte que faz as 14 linhas caberem na altura
  livre, entre 28 e 52. Em tela baixa (< 1400 px), margem 8, título 28 e separação 2. Em paisagem,
  cada reino vira uma linha só. Cores: reino atual em ciano, nome em branco azulado, detalhe em
  cinza azul.
- **Consequência:** 0 controles fora da tela em 1080x1920, 1920x1080 e 720x1280. Fonte 44 em
  1080x1920, 28 em 720x1280 e 46 em 1920x1080. O teste confere 14 reinos, ausência de
  `ScrollContainer` e conteúdo dentro da altura.

## D-020 — Barra de progresso aponta para o próximo passo

- **Data:** 2026-12-13
- **Estado:** vigente
- **Fato:** o HUD mostrava Qi, nível, reino e chance, mas nenhuma barra de progresso. Só a barra
  de chance existia. Não dava para ver quanto faltava para subir de nível.
- **Decisão:** `RadialMenu.progress_target()` devolve o custo do próximo nível. No teto do reino,
  devolve o custo do avanço, com o multiplicador de ciclo no último reino. A barra enche de 0 a
  100% com `qi / alvo`, e o rótulo mostra `qi / alvo`.
- **Consequência:** a barra zera a cada nível e a etapa muda junto. Teste percorre os 14 reinos,
  nível por nível, e confere barra em 50%, etapa, contador e subida. Suíte em 59.

## D-019 — Botão arredondado e menu em grade na tela estreita

- **Data:** 2026-12-13
- **Estado:** vigente
- **Fato:** `UIHelper.style_button()` usava `StyleBoxTexture`, que não arredonda canto. Os botões do
  menu radial não chamavam essa função: raio 3 contra 20. Com 18 botões em dois anéis, havia 11
  pares sobrepostos em 1080x1920. Em 720x1280, 18 botões de 88 px com fonte 28 não cabem em anel.
- **Decisão:** `style_button()` passa a usar `StyleBoxFlat` com raio 20, borda 2 px e estilo de foco.
  O menu radial usa a mesma função. Os anéis reservam vão de 1,7 altura e largura + 32, e o texto
  encolhe até 28 px. Abaixo de 880 px de lado útil, o menu troca para grade rolável de 2 a 4
  colunas, com botão de 88 px.
- **Consequência:** 0 botões sobrepostos e 0 fora da tela nas 11 telas em 1080x1920, 1920x1080 e
  720x1280. Auditoria com `TOTAL_FALHAS=0`; suíte segue 55. `CheckBox` de `settings.tscn` mantém o
  tema nativo e não é arredondado por `style_button()`.

## D-013 — Fonte global vem de tema, não de chave inválida

- **Data:** 2026-12-13
- **Estado:** vigente
- **Fato:** `project.godot` tinha `[gui] theme/default_font_size=60`. O Godot 4 ignora essa chave.
  Prova: `ThemeDB.fallback_font_size` valia 16 e um `Label` media 23 px de altura.
- **Decisão:** criar `assets/theme.tres` com `default_font_size = 60` e apontar
  `gui/theme/custom` para ele. Remover as três chaves mortas de `[gui]`.
- **Consequência:** todo texto passou a 60 px. Três telas estouraram e foram reorganizadas com
  `ScrollContainer` e rótulo que encolhe. Ver T-015.

## D-012 — Delegação só para alvo que existe

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** tarefa vai para este chat, para o OpenRouter como apoio de texto, ou para o humano.
  Outro chat recebe briefing escrito, nunca comando. OmniRoute não existe nesta VM, então não é alvo.
- **Motivo:** chat é isolado por diretório e branch. Fingir controle sobre outro chat cria tarefa sem dono.
- **Consequência:** o plano de delegação está em `planning/delegation.md`.

## D-011 — Documento cita caminho real

- **Data:** 2026-12-13
- **Estado:** vigente
- **Decisão:** todo documento aponta caminho de arquivo que existe. Recurso planejado aparece
  marcado como planejado.
- **Motivo:** documento que mente custa mais que documento ausente.
