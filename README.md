# Idle Cultivation

Jogo idle de cultivação. Você clica para juntar Qi, compra upgrades e sobe de reino até o
prestígio. São 14 reinos, de Condensação de Qi a Ancestral do Dao, cada um com sub-reinos. A tela
principal é um menu radial em retrato 1080x1920. Persistência é local, em JSON, sem servidor.

## Como abrir

1. Instale o Godot 4.7 (a versão usada é 4.7.2).
2. Abra o arquivo `project.godot` pelo editor.
3. Aperte F5. A cena principal é `scenes/main.tscn`.

Num clone novo, rode uma vez antes de abrir, para importar as imagens:

```
godot --headless --path . --import
```

O projeto usa fonte global de 60 px em `assets/theme.tres`, sem fonte externa.

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Cultivar | Espaço | A |
| Navegar | Setas | Direcional |
| Confirmar | Enter | A |
| Voltar | Esc | B |

Toque e clique funcionam nos botões das telas. Em `settings` dá para trocar tecla e botão de
cada ação, trocar de slot de save e mudar idioma, áudio e opções.

## Telas

Menu radial em `scenes/main.tscn`. As demais abrem pelo menu:

`scenes/sect.tscn`, `scenes/upgrades.tscn`, `scenes/shop.tscn`, `scenes/dungeon.tscn`,
`scenes/library.tscn`, `scenes/mentor.tscn`, `scenes/monster_capture.tscn`,
`scenes/pill_craft.tscn`, `scenes/realm_path.tscn`, `scenes/settings.tscn`.

## Rodar os testes

Tudo headless, sem GPU:

```
godot --headless --path . --import
godot --headless --path . res://scenes/tests.tscn
godot --headless --path . --script res://tools/save_roundtrip_test.gd
godot --headless --path . --script res://tools/layout_audit.gd
```

| Comando | O que verifica | Saída boa |
|---|---|---|
| `scenes/tests.tscn` | 111 checagens: regras, save, offline, torneio, ruínas, HUD, barra por nível, rebind, slot, prestígio, biblioteca, mentor, voltar, reinos, custo de nível por reino, audio (20 arquivos + 12 telas) | `TESTS ok — 111 passou, 0 falhou` |
| `tools/save_roundtrip_test.gd` | ida e volta do save, `.bak` e recuperação | `SAVE_ROUNDTRIP ok` |
| `tools/layout_audit.gd` | enquadramento das telas em 1080x1920, 1920x1080 e 720x1280 | `TOTAL_FALHAS=0` |

O `--import` é obrigatório antes: sem ele o auditor de layout acusa falha falsa. Cada comando
sai com código 0 quando passa e 1 quando falha, então serve para CI.

## Build Android

O CI faz isso em `.github/workflows/build.yml`, no job `export`, e sobe o APK como artefato.
O preset se chama `Android` e está em `export_presets.cfg`; o pacote é
`com.idlecultivation.game` e o arquivo sai em `build/android/IdleCultivation.apk`.

Para buildar na sua máquina:

1. Instale os templates de exportação 4.7.2 pelo editor: Editor → Gerenciar Templates de Exportação.
2. Instale o Android SDK e configure o caminho em Editor → Configurações do Editor → Export.
3. Rode:

```
mkdir -p build/android
godot --headless --export-debug "Android" build/android/IdleCultivation.apk
```

O build é debug, sem assinatura de release. Release assinado ainda não existe no repositório.

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `project.godot` | configuração, resolução, autoloads |
| `scenes/` | cenas |
| `scripts/` | lógica e telas |
| `assets/images/` | arte usada pelo jogo |
| `assets/theme.tres` | tema com a fonte de 60 px |
| `tools/` | testes e auditor de layout |
| `docs/art/` | mapa e lista de arte |
| `ai/`, `communication/`, `planning/` | coordenação do time, tarefas e decisões |
