# Bloqueios

O que impede o trabalho agora. Um bloqueio tem dono e tem o que precisa acontecer para sumir.

| ID | Bloqueio | Dono | Tarefas afetadas |
|---|---|---|---|
| B-002 | Sem `gh` e sem token do GitHub | humano / 08 | T-002, T-014, todo PR |
| B-003 | Sem keystore de release | humano | T-009 |
| B-004 | Sem aparelho Android e sem SDK | humano / 04 | T-011 |
| B-005 | Apagar `imagens/` exige autorização | humano | T-012 |
| B-006 | Sem leitura de log do GitHub Actions | humano / 08 | T-002, T-009 |
| B-007 | `keytar` não carrega: sem libsecret e sem D-Bus | humano / 09 | nenhuma aberta; afeta cofre do OmniRoute |

---

## B-002 — Sem `gh` e sem token do GitHub

- **Fato:** `which gh` vazio. Nenhuma variável de token do GitHub no ambiente.
- **Efeito:** não crio Issue, não abro Pull Request, não atribuo tarefa, não leio comentário.
  Consigo só `fetch`, `pull` e `push` pelo clone.
- **Para resolver:** o humano abre o PR, ou instala e configura `gh` com permissão de repositório.
- **Consequência:** o quadro de tarefas em `communication/tasks.md` substitui a Issue.

## B-003 — Sem keystore de release

- **Fato:** `export_presets.cfg` só gera debug no CI. Não há keystore.
- **Efeito:** não há APK de release assinado.
- **Para resolver:** humano cria a keystore e salva como GitHub Secret.
- **Regra:** nunca colocar a keystore no repositório. Ver D-006.

## B-004 — Sem aparelho Android e sem SDK

- **Fato:** não há Android SDK nem aparelho ou emulador ligado à máquina.
- **Efeito:** não testo toque, safe area, haptics nem save após matar o app.
- **Para resolver:** instalar o APK do CI em aparelho real e colar o resultado aqui.

## B-005 — Apagar `imagens/` exige autorização

- **Fato:** `imagens/` tem 3,6 MB e 56 arquivos que duplicam `assets/images/` (4,0 MB).
- **Efeito:** T-012 parada.
- **Para resolver:** humano autoriza remover `imagens/`, ou decide manter como acervo de origem.
- **Nota:** o Git guarda o histórico, mas a remoção ainda precisa de pedido explícito.

## B-006 — Sem leitura de log do GitHub Actions

- **Fato:** não vejo execução de workflow. Não há acesso a API de checks.
- **Efeito:** não sei se o build passou. Toda tarefa de CI termina em "não verificado".
- **Para resolver:** humano cola o log ou o resultado do job.

## B-007 — `keytar` não carrega nesta VM

- **Fato:** `libsecret-1.so.0`, `libgio-2.0.so.0` e `libgobject-2.0.so.0` não existem no sistema.
  `sudo` está bloqueado pelo flag "no new privileges". Não há serviço de segredo D-Bus.
- **Efeito:** `require('keytar')` falha. O OmniRoute não guarda chave no cofre do sistema;
  usa `~/.omniroute/.env` com `STORAGE_ENCRYPTION_KEY` local.
- **Para resolver:** só com root, ou com imagem que já traga `libsecret-1-0` e `gnome-keyring`.
  Extrair `.deb` à mão não basta: sem D-Bus o cofre não abre.
- **Consequência:** nenhuma tarefa do jogo depende disso. Os outros módulos nativos carregam.

---

## Bloqueio resolvido

Mova para cá quando sumir, com a data e a prova.

### B-001 — Godot não instalado (resolvido em 2026-12-13)

- **Fato:** instalado Godot 4.7.2 em `~/.local/godot/`, link em `~/.local/bin/godot`.
- **Prova:** `godot --version` devolve `4.7.2.stable.official.ed1daf0bf`. Os testes rodam.
- **Limite:** instalação só do usuário, fora do `PATH` padrão. Não sobrevive a novo arquivamento
  da VM; precisa reinstalar.
