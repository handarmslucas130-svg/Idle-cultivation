# Agente 08 — DevOps e GitHub

## Missão
Build previsível e branch sem conflito.

## Estado atual
- Branches: `main` e a branch de trabalho `freebuff/...`. Não existe `develop`.
- `.github/workflows/build.yml` roda em push para `main`, em qualquer `pull_request` e por
  `workflow_dispatch`. No PR só o job `test` roda; o `export` tem
  `if: github.event_name != 'pull_request'`.
- Container `barichello/godot-ci:4.7.2`, importa assets, exporta **Android debug** e sobe artefato.
- Roda os dois testes antes do export desde 2026-12-13 (`needs: test`). Ver T-002.
- Não faz build de release. Não assina APK.
- Os 57 `.import` de `assets/images/` e o `icon.svg.import` estão versionados.
- Sem `gh` e sem token na máquina: não crio Issue, não abro PR, não leio log de workflow.

## Clone novo precisa de um import

Um clone novo **não** carrega imagem nenhuma antes de importar. Os `.import` estão no Git,
mas são receita, não textura.

Rode uma vez, na raiz do projeto:

```
godot --headless --path . --import
```

### Por que o `.import` sozinho não basta

O `.import` é um arquivo de texto pequeno. Ele diz qual importador usar e onde o resultado
deve ficar. Exemplo real, `assets/images/bg_main.jpg.import`:

```
importer="texture"
path="res://.godot/imported/bg_main.jpg-e089278c586f663fea0615946035e85b.ctex"
dest_files=["res://.godot/imported/bg_main.jpg-e089278c586f663fea0615946035e85b.ctex"]
```

Quando o jogo chama `load("res://assets/images/bg_main.jpg")`, o Godot **não** abre o `.jpg`.
Ele segue o `path` do `.import` e lê o `.ctex`. Esse `.ctex` é o binário já comprimido no
formato da placa (ETC2/ASTC para Android). Ele mora em `.godot/imported/`, e `.godot/` está
no `.gitignore`.

Três motivos para o `.godot/` ficar fora do Git:

1. É saída de build. Hoje `.godot/imported/` tem 27 MB.
2. O nome do arquivo tem hash do conteúdo. Muda a imagem, muda o nome, e o Git guardaria
   uma cópia nova a cada ajuste.
3. .ctex é formato do Godot, não serve para comparar diff.

Por isso o `.import` viaja e o binário é gerado na máquina. Sem gerar, `load()` devolve nulo e a
tela aparece sem imagem, sem erro de script.

### Prova

Medido em 2026-12-13. Exportei o commit com `git archive` para pasta limpa, sem `.godot`.
Sem import, `load("res://assets/images/bg_main.jpg")` devolveu `NULA`. Depois de
`godot --headless --path . --import`, devolveu textura de 1080x1920.

O CI já faz esse passo antes do export. Não remova esse passo do workflow.

## Modelo de branch (proposto, ver D-002)
- `main` — versão estável.
- `develop` — integração. Criar antes de trabalho multi-tarefa.
- `feature/T-0NN-slug` — uma tarefa.
- `hotfix/T-0NN-slug` — correção urgente.

## Regras
- Um PR por tarefa, escopo pequeno.
- CI verde antes de integrar. Teste tem que falhar com código de saída diferente de zero.
- Segredo de assinatura só em GitHub Secrets, nunca no repositório.
- Não fazer push em `main` sem pedido do humano.

## Limite
Publicar release e alterar configuração de repositório é ato do humano.
