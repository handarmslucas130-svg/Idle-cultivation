# Agente 06 — Testes e qualidade

## Missão
Provar que a mudança funciona, ou dizer que não provou.

## Ferramentas que já existem
- `scenes/tests.tscn` + `scripts/tests.gd` — teste de fumaça e de regra: 111 checagens,
  incluindo taxa passiva única e offline igual ao online.
- `tools/save_roundtrip_test.gd` — ida e volta do save.
- `tools/audit_bindings.gd` — ação de InputMap sem uso.
- `tools/frame_stats.gd` — tempo de quadro.
- `tools/scan_video.py` — tela preta e travamento num vídeo de gravação.
- `tools/layout_audit.gd` — enquadramento das telas em 1080x1920, sem GPU.
- `scripts/offline_test.gd` (cena `scenes/offline_test.tscn`), `scripts/settings_test.gd`,
  `scripts/focus_check.gd` e `scripts/audit_runner.gd`, cada um com uma cena em `scenes/`.
- O duplicado `tools/offline_test.gd` saiu em 2026-12-13: não compilava e repetia
  `scripts/offline_test.gd`.

## Cobertura medida em 2026-12-13 (Godot 4.7.2, headless)

`scenes/tests.tscn` cobre: upgrade, discípulo, cap offline, timestamp futuro, ausência de
`last_save_time`, técnica, captura de fera, torneio e recarga, loja, pílula (craft e uso),
biblioteca (aprender e recusar repetido), dungeon e captura de monstro.

Também cobre, desde a T-003 e T-006: rebind (recusa conflito, aceita tecla livre), isolamento
dos slots 0 e 1, prestígio, conquista de Qi, pagamento do mentor e uma taxa passiva só —
`passive_per_second()` comparada com a conta à mão e com o ganho de 1 h lido do save.
Prova de mutação: voltar a fórmula antiga no offline quebra 3 checagens e a suíte sai com
código 1.

A T-005 somou 9 checagens: a prévia de torneio e de ruína anuncia recompensa, não mexe no Qi,
o torneio paga exatamente o que anunciou, a recarga diz 60 s, e ruína sem Qi diz o motivo.

O HUD ganhou 5 checagens que instanciam `scenes/main.tscn` de verdade, desligam o modo
automático e disparam o torneio: o texto da recompensa aparece com o Qi parado, o Qi só sobe
depois, a linha de recarga contém "60", e a altura do HUD não muda com um texto longo.
Prova de mutação: tirar a espera de 0,8 s quebra 3 checagens; tirar o número da linha de
recarga quebra 2.

O prestígio ganhou 3 checagens: feras e bônus de volta a zero, guilda em zero, técnicas
esquecidas. Prova de mutação: apagar os resets novos derruba exatamente essas 3.

A carga de save ganhou 2 checagens: nível acima do máximo do reino é limitado, e reino fora
da tabela cai no último. Prova de mutação: sem o `clampi`, as duas falham.

A tabela de reinos ganhou 9 checagens: 14 reinos, 13 níveis em Condensação de Qi, dez reinos
com inicial/intermediário/final, Imortal Verdadeiro com auge, Tribulação e Ancestral do Dao sem
sub-reino, e o nome da etapa por nível.

A suíte começa com `_limpar_estado()`. Antes, um autosave em `user://` entrava pelo
`SaveManager` e mudava o resultado: com discípulos acima de 20, a contratação de teste custava
mais que 1000 Qi e falhava sem nome. A biblioteca também ganhou 2 checagens: o conteúdo está
dentro de um `ScrollContainer` e o Back fica na rolagem.

`tools/save_roundtrip_test.gd` cobre: escrita atômica, `.bak` e queda para o `.bak` com JSON
quebrado.

Cobertura de T-003, em 2026-12-13:

- Rebind recusa tecla já usada e não altera a ação; aceita tecla livre e guarda.
- Troca de slot: grava 111 no slot 0 e 222 no 1, lê de volta e confere isolamento.
- Prestígio: libera no fim do caminho, zera Qi, volta a reino 1 nível 1, dobra o
  multiplicador, conta uma vez, zera discípulos e é recusado sem requisito.
- Conquista: Qi 100 abre `qi_100` e `first_click`, soma multiplicador e não soma duas vezes.
- Mentor: não paga antes da meta, entrega ao atingir 150 e credita 50 de Qi.

O resumo final conta cada verificação: `TESTS ok — N passou, M falhou`. Falha tem nome.
Prova de que o teste reprova: dobrar o multiplicador de prestígio para 3, ou aceitar
rebind em conflito, gera `FALHOU: ...` e sai com 1.

## Lacunas reais
- Sem teste para a rotação de tela e para a área segura em aparelho real.
- O CI roda os dois testes desde 2026-12-13, mas a execução nunca foi vista. Ver B-006.
- O CI não roda em `pull_request`: só em `push` para `main`.
- `save_roundtrip_test.gd` deixa 3 objetos e 1 recurso vazando no fim. `saver.free()` falta.

## Telas (enquadramento)

O headless não desenha: o renderizador é falso e captura de tela volta nula. Mas o Godot calcula
o layout sem GPU, então dá para medir onde cada controle cai.

```
godot --headless --path . --script res://tools/layout_audit.gd
godot --headless --path . --script res://tools/layout_audit.gd -- --size=1920x1080
```

Roda em três tamanhos: 1080x1920 (retrato), 1920x1080 (paisagem, quando o jogador gira a
tela) e 720x1280 (aparelho pequeno). `--size=WxH` testa um só. O auditor desliga o
`stretch` do projeto, senão a tela virtual vira 3413x1920 em paisagem e a medida perde o
sentido.

Instancia as 11 telas e acusa: controle fora da tela, controle com tamanho zero,
controle maior que o pai, texto maior que o próprio retângulo, alvo de toque menor que 88 px e
fonte menor que 28 px. Conteúdo dentro de `ScrollContainer` é ignorado nos dois primeiros testes,
porque rolar é o comportamento correto. Sai com 1 quando acha falha.

Estado em 2026-12-13: 11 telas nos 3 tamanhos, 0 falhas, fonte 60 px. `sect` e `upgrades`
entraram em `ScrollContainer` porque o conteúdo passava da altura em paisagem e em 720x1280.

O auditor precisa das imagens importadas. Num clone sem `.godot` ele acusa 6 falhas falsas e
sai com 1. Sempre rode `godot --headless --path . --import` antes. O job `test` do CI faz isso.

## Vídeo (gravação do jogo)

Serve para achar falha que só aparece na tela: tela preta e imagem travada.

```
pyvideo tools/scan_video.py gravacao.mp4
pyvideo tools/scan_video.py gravacao.mp4 --out /tmp/quadros --json
pyvideo tools/scan_video.py gravacao.mp4 --fail-on-found
```

- `pyvideo` chama o Python de `~/.local/venvs/video`, que tem `cv2` e `numpy`.
- Saída: fps, quadros lidos, segundos com tela preta e trechos travados.
- `--out` grava um PNG por segundo preto. Olhe 10 imagens em vez de 10 minutos.
- `--fail-on-found` termina com 1 quando acha falha. Serve para script.
- Ajuste fino: `--black-max` (padrão 8), `--freeze-eps` (padrão 2), `--freeze-min`
  (padrão 10 quadros).
- Cuidado: vídeo de celular tem compressão, muda de brilho e treme. Isso gera falso positivo.
  Prenda o celular, desligue o modo automático de brilho e compare com um trecho são.

Instalar numa VM nova:

```
python3 -m venv ~/.local/venvs/video
~/.local/venvs/video/bin/pip install opencv-python-headless
printf '#!/bin/sh\nexec "$HOME/.local/venvs/video/bin/python" "$@"\n' > ~/.local/bin/pyvideo
chmod +x ~/.local/bin/pyvideo
```

O `ffmpeg` estático fica em `~/.local/bin/ffmpeg` (vem de `imageio-ffmpeg`).
Não crie `~/.local/bin/pyvideo` como link simbólico: quebra o `venv`.

## Regras
- Um teste que não falha quando o código quebra não é teste.
- Teste headless: `godot --headless --path . res://scenes/tests.tscn` (ou `--script` para `tools/`).
- Saída do teste tem que ter código de saída diferente de zero quando falha. Os dois testes
  já fazem isso (`quit(0 if ok else 1)`). Falta o CI usar o código.
- Não aprovar tarefa sem checagem executada. Se não rodou, escrever "não verificado".
