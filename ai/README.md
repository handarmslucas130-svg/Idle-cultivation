# Equipe multi-IA — índice

Este diretório guarda os papéis dos agentes. O repositório é a memória da equipe.

## Aviso sobre o modelo de equipe

Este projeto **não tem nove IAs separadas**. Existe um agente de software (a IA que edita o
código) e um agente auxiliar de pesquisa. Os nove papéis abaixo são **chapéus** que o mesmo
agente veste, um por tarefa, seguindo regras escritas. Isso evita a ilusão de paralelismo que
não existe.

Regra prática: um papel por tarefa. A tarefa diz qual papel responde.

## Papéis

| Agente | Arquivo | Responde por |
|---|---|---|
| 00 Orquestrador | [orchestrator.md](orchestrator.md) | Plano, prioridade, dependência, integração |
| 01 Arquitetura | [architecture.md](architecture.md) | Estrutura, contratos, padrões |
| 02 Backend | [backend.md](backend.md) | Lógica em `scripts/game_manager.gd` e afins |
| 03 Frontend | [frontend.md](frontend.md) | Cenas, HUD, menus, foco |
| 04 Mobile | [mobile.md](mobile.md) | Android, orientação, safe area, haptics |
| 05 Dados | [database.md](database.md) | Save JSON, versão, migração |
| 06 Testes | [testing.md](testing.md) | Testes headless e regressão |
| 07 Segurança | [security.md](security.md) | Credenciais, permissões, dependências |
| 08 DevOps | [devops.md](devops.md) | Branches, CI, build, release |
| 09 Documentação | [documentation.md](documentation.md) | README, specs, changelog |

## Estado compartilhado

- Tarefas: [../communication/tasks.md](../communication/tasks.md)
- Decisões: [../communication/decisions.md](../communication/decisions.md)
- Bloqueios: [../communication/blockers.md](../communication/blockers.md)
- Roteiro: [../planning/roadmap.md](../planning/roadmap.md)

## Ciclo de trabalho

1. Ler `tasks.md`, `decisions.md` e `blockers.md`.
2. Pegar uma tarefa aberta sem bloqueio.
3. Fazer a mudança na branch da tarefa.
4. Rodar a checagem mínima que cobre a mudança.
5. Atualizar `tasks.md` com status e resultado da checagem.
6. Registrar decisão nova em `decisions.md`, se houver.
