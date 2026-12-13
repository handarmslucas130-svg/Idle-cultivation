# Delegação

Quem executa cada tarefa, por qual caminho, e o que não pode ser delegado.

## Alvos que existem de fato

| Alvo | Existe? | O que faz | Limite |
|---|---|---|---|
| Este chat | sim | Escreve código, teste, doc, CI, roda Godot | Uma tarefa por vez, só enquanto a mensagem está ativa |
| Outro chat | sim, mas isolado | Trabalha no próprio diretório e na própria branch | Não controlo outro chat. Ele não vê este diretório. Não delego, só preparo o texto |
| OmniRoute | sim, CLI 3.8.55 | `~/.bun/bin/omniroute`, instalado em 2026-12-13 | Sem servidor ligado. `keytar` não carrega (B-007) |
| OpenRouter | sim | Modelo de texto por tarefa, com fallback | Devolve texto. Não lê nem edita o repositório |
| Humano | sim | Abre PR, instala APK, autoriza remoção, salva segredo | Precisa ser acionado com pedido curto e claro |

## Regra de escolha

1. Tarefa que mexe em arquivo → este chat.
2. Tarefa que só precisa de texto (rascunho de README, revisão, ideia de teste) → OpenRouter, e o
   resultado é conferido aqui antes de entrar no repositório.
3. Tarefa que só o humano faz (PR, aparelho, keystore, remoção) → pedido escrito, uma vez.
4. Tarefa que outro chat faria → escrevo um briefing pronto para colar. Não executo no lugar dele.

## Distribuição atual

| Tarefa | Alvo | Por quê |
|---|---|---|
| T-001 README | este chat + OpenRouter para rascunho | Documento, mas precisa de fato verificado |
| T-002 CI roda testes | este chat | Mexe em `.github/workflows/build.yml` |
| T-003 rebind, slot, prestígio, conquista, mentor | este chat | Teste puro em `scripts/tests.gd` |
| T-004 tradução | este chat | Mexe em cena e script |
| T-005 resultado de torneio e ruínas | este chat | Mexe em cena e script |
| T-006 ganho offline | este chat | Mexe em save, exige teste antes |
| T-007 documento da API | OpenRouter para rascunho, este chat confere | Texto longo, contrato conferido no código |
| T-008 revisão de segredo | este chat | Só leitura e relatório |
| T-009 release assinado | humano | Keystore |
| T-010 dividir `game_manager.gd` | este chat, depois de T-003 | Risco alto. `tasks.md` exige teste antes |
| T-011 teste em aparelho | humano | Aparelho físico |
| T-012 arte duplicada | humano autoriza, este chat executa | Remoção de arquivo |
| T-013 medir quadro | este chat | Godot instalado |
| T-014 criar `develop` | humano | Push e criação de branch pedem autorização |

## Como usar o OpenRouter como apoio

- Uma tarefa por chamada. Modelo primário e um fallback.
- Resultado de código passa pelo Godot: grava em `/tmp`, compila e roda com dado de teste.
  HTTP 200 não é aprovação. `--check-only` também não serve: saiu 0 com código errado.
- Resultado de texto é conferido contra o código. Modelo inventa nome de arquivo.
- Nada do que o modelo devolve entra no repositório sem revisão aqui.

## Briefing para outro chat

Outro chat não vê este diretório. Para passar uma tarefa, cole o texto abaixo, preenchido.

```
Repo: handarmslucas130-svg/Idle-cultivation
Branch base: develop (ou main, se develop ainda não existir)
Tarefa: T-0NN — <título>
Papel: <01 a 09>
Arquivos: <caminhos>
Não toque em: <arquivos de outro dono>
Aceitação: <critérios de communication/tasks.md>
Checagem: godot --headless --path . res://scenes/tests.tscn
Entrega: branch feature/T-0NN-<slug> e push. Não abrir PR em main.
```

Regra: dois chats nunca trabalham no mesmo arquivo ao mesmo tempo. O dono do arquivo é quem tem a
tarefa aberta em `communication/tasks.md`.

## O que não vou prometer

- Não abro Issue nem PR. Não há `gh` nem token.
- Não monitoro outro chat nem o CI.
- Não declaro tarefa concluída sem a checagem ter rodado e o resultado aparecer.
