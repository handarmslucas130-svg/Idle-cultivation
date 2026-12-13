# Roteiro

Base: estado real do repositório em 2026-12-13. Ordem segue a decisão D-004:
save e dado do jogador, teste que prova, defeito visível, recurso novo, estética.

## Onde o projeto está

O jogo já tem o laço principal: clicar, ganho passivo, subir de nível, breakthrough, prestígio.
Tem 17 cenas, 30 scripts, save versionado com `.bak`, menu radial, foco por controle, áudio gerado
por código e 46 imagens. O CI exporta Android debug.

O que falta não é quantidade de recurso. É prova e acabamento: o teste não falha o build, o CI não
roda teste, metade do menu não dá retorno visível, a tradução não existe e o README não explica nada.

## Fase 1 — Alicerce verificável

Meta: qualquer mudança futura tem rede de segurança.

| Tarefa | Entrega |
|---|---|
| T-002 | CI roda teste antes do export |
| T-003 | Cobrir rebind, slot, prestígio, conquista e mentor |
| T-001 | README que ensina a abrir, jogar, testar e buildar |
| T-007 | Contrato do `GameManager` documentado |

**Estado em 2026-12-13:** T-001 e T-007 abertas. Os dois testes rodam headless e passam.

**Critério de saída:** o CI falha quando um teste falha. O README permite que outra pessoa rode
o projeto sem perguntar nada.

## Fase 2 — Correção de comportamento

Meta: o jogo não engana o jogador nem perde progresso.

| Tarefa | Entrega |
|---|---|
| T-006 | Ganho online e offline com a mesma fórmula |
| T-005 | Tournament e Ruins mostram resultado e recarga |
| T-008 | Revisão de segredo registrada |

**Critério de saída:** ganho offline confere com o online em teste. Toda ação do menu radial
tem retorno visível.

## Fase 3 — Alcance

Meta: o jogo fala a língua do jogador e chega ao aparelho.

| Tarefa | Entrega |
|---|---|
| T-004 | Tradução en/pt funcionando de verdade |
| T-009 | APK de release assinado |
| T-011 | Teste em aparelho real registrado |
| T-014 | Branch `develop` como integração |

**Critério de saída:** APK instalado em aparelho real, com retrato, safe area, haptics e save
testados. Troca de idioma muda a tela na hora.

## Fase 4 — Dívida estrutural

Meta: o código aceita mudança sem medo.

| Tarefa | Entrega |
|---|---|
| T-010 | `game_manager.gd` (718 linhas) dividido em módulos com API pública mantida |
| T-012 | Uma origem só para arte |
| T-013 | Medição de quadro contra a meta de 16,67 ms |

**Critério de saída:** nenhum arquivo de lógica acima de 300 linhas. Suíte passa antes e depois
da divisão, sem mudança de balanceamento.

## Sequência recomendada

```
T-003 → T-002 ─┬─→ T-006 → T-010 → T-013
               └─→ T-012
T-001 · T-007 · T-008          (paralelo, sem dependência)
T-005 · T-004                  (paralelo, sem dependência)
T-009 · T-011                  (bloqueados pelo humano)
```

## Fora de escopo por decisão

- Servidor, conta de usuário, banco de dados (D-010).
- Loja integrada e compra real (design doc).
- Multijogador (design doc).
- Arte 3D (design doc).

## Próxima rodada

1. Abrir T-003: dar código de saída ao teste e cobrir os sistemas sem teste.
2. Abrir T-001 e T-007 em paralelo: são só documento e não têm dependência.
3. Pedir ao humano o log do primeiro build do CI para fechar B-006.
