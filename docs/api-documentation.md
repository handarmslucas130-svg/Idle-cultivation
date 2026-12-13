# GameManager — Contrato da API

Autoload: `GameManager` (res://scripts/game_manager.gd). Facade que delega para 8 serviços. Permanece entre mudanças de cena.

## Sinais

| Sinal | Argumentos | Quando dispara |
|---|---|---|
| `qi_changed(qi: float)` | qi atual | Sempre que qi muda (cultivo, compra, level up, etc.) |
| `realm_changed(realm_index: int, level: int)` | reino e nível | Ao subir de nível, breakthrough ou prestígio |
| `upgrade_purchased(upgrade_id: String)` | id do upgrade | Após compra de upgrade |
| `disciple_hired(disciple_id: String)` | id do discípulo | Após contratar discípulo |
| `achievement_unlocked(achievement_id: String)` | id da conquista | Ao desbloquear conquista |
| `prestiged` | — | Após prestígio |

## Constantes

| Constante | Tipo | Descrição |
|---|---|---|
| `STAGES_3` | Array | ["Initial", "Intermediate", "Final"] |
| `REALMS` | Array[Dictionary] | 14 reinos com name, max_level, breakthrough_cost, multiplier, stages |
| `UPGRADES` | Dictionary | 7 upgrades com name, base_cost, cost_scale, max_level |
| `SHOP_ITEMS` | Dictionary | 3 itens de loja com name, cost, effect, value |
| `TECHNIQUES` | Dictionary | 3 técnicas com name, cost, click_bonus, passive_bonus |
| `PILL_RECIPES` | Dictionary | 2 receitas de pílula com name, materials, effect, value |
| `MONSTER_RARITIES` | Array | ["common", "uncommon", "rare", "epic", "legendary"] |
| `ICON_PATHS` | Dictionary | Mapa de chave → caminho de textura |
| `ACHIEVEMENTS` | Dictionary | 6 conquistas com condições (qi, disciples, upgrades, realm) |

## Campos de estado (salvos)

### Progressão
| Campo | Tipo | Padrão | Descrição |
|---|---|---|---|
| `qi` | float | 0.0 | Qi atual |
| `realm_index` | int | 0 | Índice do reino (0–13) |
| `level` | int | 1 | Nível dentro do reino |
| `click_power` | float | 1.0 | Poder de clique base |
| `passive_rate` | float | 0.0 | Taxa passiva base |
| `prestige_multiplier` | float | 1.0 | Multiplicador de prestígio |
| `sect_multiplier` | float | 1.0 | Multiplicador de seita |
| `achievement_multiplier` | float | 1.0 | Multiplicador de conquistas |
| `beast_bonus` | float | 1.0 | Bônus de feras |
| `guild_bonus` | float | 1.0 | Bônus de guilda |
| `memory_multiplier` | float | 1.0 | Multiplicador de memória |
| `cycle` | int | 0 | Ciclo de prestígio (Dao Ancestor) |
| `technique_click_bonus` | float | 0.0 | Bônus de clique de técnicas |
| `technique_passive_bonus` | float | 0.0 | Bônus passivo de técnicas |
| `breakthrough_chance` | float | 0.3 | Chance de breakthrough |

### Upgrades e discípulos
| Campo | Tipo | Padrão | Descrição |
|---|---|---|---|
| `upgrades` | Dictionary | 7 chaves a 0 | Níveis de cada upgrade |
| `disciples` | int | 0 | Número de discípulos |
| `auto_click_rate` | float | 0.0 | Taxa de auto-clique |
| `max_offline_hours` | float | 8.0 | Horas máximas de ganho offline |

### Prestígio e recordes
| Campo | Tipo | Padrão | Descrição |
|---|---|---|---|
| `prestige_count` | int | 0 | Número de prestígios |
| `unlocked_achievements` | Array | [] | IDs de conquistas desbloqueadas |
| `best_qi` | float | 0.0 | Melhor qi já alcançado |
| `best_realm` | int | 0 | Melhor reino alcançado |

### Feras e guilda
| Campo | Tipo | Padrão | Descrição |
|---|---|---|---|
| `beasts` | Array | [] | Feras capturadas |
| `guild_level` | int | 0 | Nível da guilda |
| `guild_bonus` | float | 1.0 | Bônus da guilda |

### Materiais e pílulas
| Campo | Tipo | Padrão | Descrição |
|---|---|---|---|
| `materials` | Dictionary | herb/stone/essence a 0 | Materiais coletados |
| `pills` | Dictionary | qi_pill/breakthrough_pill a 0 | Pílulas craftadas |
| `learned_techniques` | Array | [] | Técnicas aprendidas |
| `captured_monsters` | Array | [] | Monstros capturados |
| `dungeon_loot` | Array | [] | Histórico de loot de dungeon |

### Configurações
| Campo | Tipo | Padrão | Descrição |
|---|---|---|---|
| `locale` | String | "en" | Idioma (en/pt) |
| `current_slot` | int | 0 | Slot de save ativo |
| `screen_shake_enabled` | bool | true | Tremor de tela |
| `haptics_enabled` | bool | true | Vibração |
| `floating_text_enabled` | bool | true | Texto flutuante |
| `reduce_motion` | bool | false | Reduzir movimento |
| `show_offline_gain` | bool | true | Mostrar ganho offline |
| `auto_save_enabled` | bool | true | Auto-save |
| `auto_mode_enabled` | bool | true | Modo automático |
| `auto_click_enabled` | bool | true | Auto-clique |
| `auto_upgrade_enabled` | bool | true | Auto-upgrade |
| `auto_breakthrough_enabled` | bool | true | Auto-breakthrough |
| `auto_prestige_enabled` | bool | false | Auto-prestígio |
| `auto_dungeon_enabled` | bool | true | Auto-dungeon |
| `tournament_cooldown` | float | 0.0 | Cooldown de torneio |

### Campos transitórios (não salvos)
| Campo | Tipo | Descrição |
|---|---|---|
| `_passive_timer` | float | Timer para ganho passivo |
| `_auto_click_timer` | float | Timer para auto-clique |
| `_auto_timer` | float | Timer para auto-step |
| `_dungeon_timer` | float | Timer para auto-dungeon |
| `_ruins_timer` | float | Timer para auto-ruins |
| `_capture_timer` | float | Timer para auto-capture |
| `_texture_cache` | Dictionary | Cache de texturas carregadas |

## Métodos públicos

### Progressão
| Método | Retorno | Descrição |
|---|---|---|
| `realm_stage_name()` | String | Nome do estágio atual (sub-reino) |
| `level_up_cost()` | float | Custo do próximo level up |
| `can_level_up()` | bool | Se pode subir de nível |
| `level_up()` | bool | Sobe de nível (deduz qi) |
| `can_breakthrough()` | bool | Se pode fazer breakthrough |
| `breakthrough()` | bool | Tenta breakthrough (chance de falha) |
| `can_prestige()` | bool | Se pode prestigiar |
| `prestige()` | bool | Prestígio (zera progresso) |

### Economia
| Método | Retorno | Descrição |
|---|---|---|
| `upgrade_cost(id)` | float | Custo do próximo nível do upgrade |
| `can_upgrade(id)` | bool | Se pode comprar upgrade |
| `purchase_upgrade(id)` | bool | Compra upgrade |
| `capture_beast()` | bool | Captura fera (custa qi) |
| `can_capture_beast()` | bool | Se pode capturar fera |
| `join_guild()` | bool | Entra na guilda |
| `can_join_guild()` | bool | Se pode entrar na guilda |
| `upgrade_guild()` | bool | Melhora guilda |
| `can_upgrade_guild()` | bool | Se pode melhorar guilda |
| `buy_shop_item(id)` | bool | Compra item da loja |
| `craft_pill(id)` | bool | Crafta pílula |
| `use_pill(id)` | bool | Usa pílula |
| `use_item_for_breakthrough(item)` | bool | Usa item para breakthrough |
| `learn_technique(id)` | bool | Aprende técnica |

### Combate
| Método | Retorno | Descrição |
|---|---|---|
| `tournament_preview()` | Dictionary | Preview do torneio (ok, reason, reward) |
| `tournament()` | bool | Executa torneio |
| `ruins_preview(roll)` | Dictionary | Preview das ruínas |
| `explore_ruins(roll)` | bool | Explora ruínas |
| `run_dungeon()` | Dictionary | Executa dungeon (retorna loot) |
| `capture_monster()` | String | Captura monstro (retorna raridade) |

### Discípulos e conquistas
| Método | Retorno | Descrição |
|---|---|---|
| `hire_disciple()` | void | Contrata discípulo |
| `_check_achievements()` | void | Verifica conquistas (privado, chamado internamente) |

### Utilitários
| Método | Retorno | Descrição |
|---|---|---|
| `icon_path(key)` | String | Caminho da textura para uma chave |
| `load_image_texture(path)` | Texture2D | Carrega textura (com cache) |
| `passive_per_second()` | float | Taxa de qi passivo por segundo |
| `add_qi(amount)` | void | Adiciona qi (emite sinal) |
| `cultivate_click()` | void | Cultivo por clique |
| `capture_state()` | Dictionary | Serializa estado para save |
| `apply_state(data)` | void | Restaura estado do save |

## Save/Load
- `capture_state()` retorna Dictionary com todos os campos acima + `version: 2` + `last_save_time`.
- `apply_state(data)` restaura todos os campos com `clampi` para reino (0–13) e nível (1..max_level).
- Versão do save: 2. Saves da versão 1 são migrados (reino e nível limitados).

## Serviços (interno)
GameManager é uma facade. A lógica real está em:
- `game_data.gd` — constantes
- `economy_service.gd` — economia
- `state_service.gd` — save/load
- `progression_service.gd` — progressão
- `combat_service.gd` — combate
- `auto_service.gd` — automação
- `achievement_service.gd` — conquistas
- `helper_service.gd` — utilitários