extends Node

var passou := 0
var falhou := 0

func checar(nome: String, condicao: bool) -> bool:
	if condicao:
		passou += 1
	else:
		falhou += 1
		print("  FALHOU: ", nome)
	return condicao

func _limpar_estado() -> void:
	# O SaveManager carrega `user://` no boot. Sem isto, um autosave antigo muda o teste.
	GameManager.qi = 0.0
	GameManager.best_qi = 0.0
	GameManager.realm_index = 0
	GameManager.level = 1
	GameManager.click_power = 1.0
	GameManager.passive_rate = 0.0
	GameManager.auto_click_rate = 0.0
	GameManager.disciples = 0
	GameManager.upgrades = {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}
	GameManager.beasts = []
	GameManager.beast_bonus = 1.0
	GameManager.guild_level = 0
	GameManager.guild_bonus = 1.0
	GameManager.learned_techniques = []
	GameManager.technique_click_bonus = 0.0
	GameManager.technique_passive_bonus = 0.0
	GameManager.sect_multiplier = 1.0
	GameManager.tournament_cooldown = 0.0
	GameManager.materials = {"herb": 0, "stone": 0, "essence": 0}
	GameManager.pills = {"qi_pill": 0, "breakthrough_pill": 0}
	GameManager.auto_mode_enabled = false

func _ready() -> void:
	var ok := true
	_limpar_estado()
	# Upgrade purchase
	GameManager.qi = 1000.0
	GameManager.qi_changed.emit(GameManager.qi)
	var before_click := GameManager.click_power
	ok = ok and GameManager.purchase_upgrade("click_power")
	ok = ok and GameManager.click_power > before_click
	ok = ok and GameManager.qi < 1000.0

	# Disciple hiring
	GameManager.qi = 1000.0
	GameManager.qi_changed.emit(GameManager.qi)
	var before_disciples := GameManager.disciples
	GameManager.hire_disciple()
	# hire_disciple doesn't return bool; check count
	var hired := GameManager.disciples > before_disciples
	ok = ok and hired

	# Offline edge: cap at 8 hours
	var now := Time.get_unix_time_from_system()
	var data := {
		"version": 1,
		"qi": 0.0,
		"realm_index": 0,
		"level": 1,
		"click_power": 1.0,
		"passive_rate": 2.0,
		"upgrades": {"click_power": 0, "passive_rate": 0, "sect_bonus": 0},
		"disciples": 3,
		"karma": 0.0,
		"prestige_multiplier": 1.0,
		"sect_multiplier": 1.0,
		"last_save_time": now - (10.0 * 3600.0),  # 10 hours, should cap to 8
	}
	SaveManager.save_atomic(SaveManager.SAVE_PATH, data)
	SaveManager._ready()
	var expected_cap := 2.0 * 3.0 * 1.0 * 1.0 * (8.0 * 3600.0)
	var got_cap := GameManager.qi
	ok = ok and absf(got_cap - expected_cap) < 1000.0

	# Offline edge: negative elapsed (future timestamp) grants nothing
	data["last_save_time"] = now + 100.0
	data["qi"] = 0.0
	SaveManager.save_atomic(SaveManager.SAVE_PATH, data)
	SaveManager._ready()
	ok = ok and GameManager.qi == 0.0

	# Offline edge: no last_save_time grants nothing
	var data2 := data.duplicate()
	data2.erase("last_save_time")
	data2["qi"] = 0.0
	SaveManager.save_atomic(SaveManager.SAVE_PATH, data2)
	SaveManager._ready()
	ok = ok and GameManager.qi == 0.0

	# Technique upgrade test
	GameManager.qi = 1000.0
	GameManager.qi_changed.emit(GameManager.qi)
	GameManager.upgrades = {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}
	var before_tc := GameManager.technique_click_bonus
	ok = ok and GameManager.purchase_upgrade("tech_fireball")
	ok = ok and GameManager.technique_click_bonus > before_tc

	# Beast capture test
	GameManager.qi = 1000.0
	GameManager.qi_changed.emit(GameManager.qi)
	var before_beasts := GameManager.beasts.size()
	ok = ok and GameManager.capture_beast()
	ok = ok and GameManager.beasts.size() > before_beasts

	# Tournament cooldown test
	GameManager.qi = 2000.0
	GameManager.tournament_cooldown = 0.0
	GameManager.qi_changed.emit(GameManager.qi)
	var before_qi := GameManager.qi
	ok = ok and GameManager.tournament()
	ok = ok and GameManager.tournament_cooldown > 0.0
	ok = ok and GameManager.qi > before_qi
	ok = ok and not GameManager.tournament()

	# Shop test
	GameManager.qi = 1000.0
	GameManager.qi_changed.emit(GameManager.qi)
	var before_shop_qi := GameManager.qi
	var before_click2 := GameManager.click_power
	ok = ok and GameManager.buy_shop_item("sword")
	ok = ok and GameManager.qi < before_shop_qi
	ok = ok and GameManager.click_power > before_click2

	# Pill crafting test
	GameManager.materials = {"herb": 5, "stone": 0, "essence": 2}
	var before_pill := int(GameManager.pills.get("qi_pill", 0))
	ok = ok and GameManager.craft_pill("qi_pill")
	ok = ok and GameManager.pills.get("qi_pill", 0) == before_pill + 1
	ok = ok and GameManager.materials.get("herb", 0) < 5
	var before_qi_pill := GameManager.qi
	ok = ok and GameManager.use_pill("qi_pill")
	ok = ok and GameManager.qi > before_qi_pill
	ok = ok and GameManager.pills.get("qi_pill", 0) == before_pill

	# Library test
	GameManager.qi = 1000.0
	GameManager.qi_changed.emit(GameManager.qi)
	var before_lib_qi := GameManager.qi
	var before_tc2 := GameManager.technique_click_bonus
	ok = ok and GameManager.learn_technique("fireball")
	ok = ok and GameManager.learned_techniques.has("fireball")
	ok = ok and GameManager.qi < before_lib_qi
	ok = ok and GameManager.technique_click_bonus > before_tc2
	# cannot learn again
	ok = ok and not GameManager.learn_technique("fireball")

	# Dungeon test
	var before_loot := GameManager.dungeon_loot.size()
	var loot := GameManager.run_dungeon()
	ok = ok and loot.has("herb")
	ok = ok and GameManager.dungeon_loot.size() == before_loot + 1

	# Monster capture test
	var before_monsters := GameManager.captured_monsters.size()
	var rarity := GameManager.capture_monster()
	ok = ok and GameManager.MONSTER_RARITIES.has(rarity)
	ok = ok and GameManager.captured_monsters.size() == before_monsters + 1

	# T-003
	ok = await _teste_rebind() and ok
	ok = _teste_slots() and ok
	ok = _teste_reinos() and ok
	ok = _teste_prestigio() and ok
	ok = _teste_conquista() and ok
	ok = _teste_ganho_passivo() and ok
	ok = _teste_resultado_visivel() and ok
	ok = await _teste_hud_torneio() and ok
	ok = await _teste_mentor() and ok
	ok = await _teste_biblioteca_rola() and ok

	# cleanup
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH + ".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH + ".tmp"))

	checar("suite anterior", ok)
	print("TESTS ", "ok" if (ok and falhou == 0) else "FAIL", " — ", passou, " passou, ", falhou, " falhou")
	get_tree().quit(0 if (ok and falhou == 0) else 1)

func _teste_rebind() -> bool:
	var ok := true
	InputManager._define_actions()

	var antes := InputMap.action_get_events(&"cultivate")
	var em_uso := InputEventKey.new()
	em_uso.pressed = true
	em_uso.physical_keycode = KEY_UP
	ok = checar("rebind recusa tecla ja usada", not InputManager.rebind(&"cultivate", em_uso)) and ok
	ok = checar("rebind recusado nao mexe na acao", InputMap.action_get_events(&"cultivate") == antes) and ok

	var livre := InputEventKey.new()
	livre.pressed = true
	livre.physical_keycode = KEY_J
	ok = checar("rebind aceita tecla livre", InputManager.rebind(&"cultivate", livre)) and ok
	var tem_j := false
	for ev in InputMap.action_get_events(&"cultivate"):
		if ev is InputEventKey and ev.physical_keycode == KEY_J:
			tem_j = true
	ok = checar("acao guarda a tecla nova", tem_j) and ok

	var voltar := InputEventKey.new()
	voltar.pressed = true
	voltar.physical_keycode = KEY_SPACE
	InputManager.rebind(&"cultivate", voltar)
	return ok

func _teste_slots() -> bool:
	var ok := true
	var slot_original := GameManager.current_slot

	GameManager.qi = 111.0
	SaveManager.save_atomic(SaveManager.slot_path(0), GameManager.capture_state())
	GameManager.qi = 222.0
	SaveManager.save_atomic(SaveManager.slot_path(1), GameManager.capture_state())
	GameManager.qi = 0.0

	GameManager.apply_state(SaveManager.load_save(SaveManager.slot_path(1)))
	ok = checar("slot 1 devolve o qi dele", is_equal_approx(GameManager.qi, 222.0)) and ok

	GameManager.apply_state(SaveManager.load_save(SaveManager.slot_path(0)))
	ok = checar("slot 0 continua com o qi dele", is_equal_approx(GameManager.qi, 111.0)) and ok

	GameManager.current_slot = slot_original
	for i in 2:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.slot_path(i)))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.slot_path(i) + ".bak"))
	return ok

func _teste_reinos() -> bool:
	var ok := true
	ok = checar("14 reinos", GameManager.REALMS.size() == 14) and ok
	ok = checar("condensacao de qi tem 13 niveis sem sub-reino", GameManager.REALMS[0]["name"] == "Qi Condensation" and int(GameManager.REALMS[0]["max_level"]) == 13 and GameManager.REALMS[0]["stages"].is_empty()) and ok

	var com_tres := [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]
	var tres_ok := true
	for i in com_tres:
		var stages: Array = GameManager.REALMS[i]["stages"]
		if int(GameManager.REALMS[i]["max_level"]) != 3 or stages.size() != 3:
			tres_ok = false
	ok = checar("dez reinos com inicial, intermediario e final", tres_ok) and ok

	ok = checar("imortal verdadeiro tem auge", int(GameManager.REALMS[9]["max_level"]) == 4 and GameManager.REALMS[9]["stages"].size() == 4) and ok
	ok = checar("tribulacao e ancestral do dao sem sub-reino", int(GameManager.REALMS[8]["max_level"]) == 1 and GameManager.REALMS[8]["stages"].is_empty() and int(GameManager.REALMS[13]["max_level"]) == 1 and GameManager.REALMS[13]["stages"].is_empty()) and ok
	ok = checar("ultimo reino e ancestral do dao", GameManager.REALMS[13]["name"] == "Dao Ancestor") and ok

	var velho := GameManager.capture_state()
	velho["realm_index"] = 6
	velho["level"] = 10
	GameManager.apply_state(velho)
	ok = checar("save antigo com nivel alto e limitado ao reino", GameManager.level == 3 and GameManager.realm_index == 6) and ok
	velho["realm_index"] = 99
	GameManager.apply_state(velho)
	ok = checar("reino fora da tabela cai no ultimo", GameManager.realm_index == 13) and ok

	var antes_indice := GameManager.realm_index
	var antes_nivel := GameManager.level
	GameManager.realm_index = 1
	GameManager.level = 1
	ok = checar("nivel 1 da fundacao e inicial", GameManager.realm_stage_name() == "Initial") and ok
	GameManager.level = 3
	ok = checar("nivel 3 da fundacao e final", GameManager.realm_stage_name() == "Final") and ok
	GameManager.realm_index = 0
	GameManager.level = 7
	ok = checar("reino sem sub-reino nao mostra etapa", GameManager.realm_stage_name() == "") and ok
	GameManager.realm_index = antes_indice
	GameManager.level = antes_nivel
	return ok

func _teste_prestigio() -> bool:
	var ok := true
	var ultimo := GameManager.REALMS.size() - 1
	GameManager.realm_index = ultimo
	GameManager.level = int(GameManager.REALMS[ultimo]["max_level"])
	GameManager.qi = 500.0
	GameManager.prestige_multiplier = 1.0
	GameManager.prestige_count = 0
	GameManager.disciples = 3
	GameManager.beasts = ["ruin_beast", "beast_a"]
	GameManager.beast_bonus = 1.1
	GameManager.guild_level = 2
	GameManager.guild_bonus = 1.2
	GameManager.learned_techniques = ["meditation"]
	GameManager.technique_click_bonus = 0.3
	GameManager.technique_passive_bonus = 0.2

	ok = checar("prestigio liberado no fim do caminho", GameManager.can_prestige()) and ok
	ok = checar("prestigio roda", GameManager.prestige()) and ok
	ok = checar("prestigio zera o qi", GameManager.qi == 0.0) and ok
	ok = checar("prestigio volta ao reino 1 nivel 1", GameManager.realm_index == 0 and GameManager.level == 1) and ok
	ok = checar("prestigio dobra o multiplicador", is_equal_approx(GameManager.prestige_multiplier, 2.0)) and ok
	ok = checar("prestigio conta uma vez", GameManager.prestige_count == 1) and ok
	ok = checar("prestigio zera os discipulos", GameManager.disciples == 0) and ok
	ok = checar("prestigio zera as feras", GameManager.beasts.is_empty() and is_equal_approx(GameManager.beast_bonus, 1.0)) and ok
	ok = checar("prestigio sai da guilda", GameManager.guild_level == 0 and is_equal_approx(GameManager.guild_bonus, 1.0)) and ok
	ok = checar("prestigio esquece as tecnicas", GameManager.learned_techniques.is_empty() and GameManager.technique_click_bonus == 0.0 and GameManager.technique_passive_bonus == 0.0) and ok
	ok = checar("prestigio recusado sem requisito", not GameManager.prestige()) and ok
	return ok

func _teste_conquista() -> bool:
	var ok := true
	GameManager.unlocked_achievements.clear()
	GameManager.achievement_multiplier = 1.0
	GameManager.qi = 0.0

	GameManager.add_qi(100.0)
	ok = checar("conquista de 100 qi abre", GameManager.unlocked_achievements.has("qi_100")) and ok
	ok = checar("conquista de primeiro clique abre", GameManager.unlocked_achievements.has("first_click")) and ok
	ok = checar("conquista soma multiplicador", GameManager.achievement_multiplier > 1.0) and ok

	var antes := GameManager.achievement_multiplier
	GameManager.add_qi(1.0)
	ok = checar("conquista nao soma duas vezes", is_equal_approx(GameManager.achievement_multiplier, antes)) and ok
	return ok

func _teste_ganho_passivo() -> bool:
	var ok := true
	GameManager.disciples = 3
	GameManager.passive_rate = 2.0
	GameManager.auto_click_rate = 1.0
	GameManager.technique_passive_bonus = 0.5
	GameManager.prestige_multiplier = 1.5
	GameManager.sect_multiplier = 1.2
	GameManager.achievement_multiplier = 1.1
	GameManager.beast_bonus = 1.3
	GameManager.guild_bonus = 1.4
	GameManager.memory_multiplier = 1.25

	var base := 2.0 * 3.0 + 1.0 + 0.5
	var fatores := 1.5 * 1.2 * 1.1 * 1.3 * 1.4 * 1.25
	var taxa := GameManager.passive_per_second()
	ok = checar("taxa passiva soma tecnica, fera, guilda e memoria", is_equal_approx(taxa, base * fatores)) and ok

	# Mesma condicao: 1 hora de ausencia, lida pelo mesmo save.
	var hora := 3600.0
	var data := GameManager.capture_state()
	data["qi"] = 0.0
	data["last_save_time"] = Time.get_unix_time_from_system() - hora
	SaveManager.save_atomic(SaveManager.SAVE_PATH, data)
	SaveManager._ready()
	ok = checar("offline de 1 h rende a taxa vezes o tempo", absf(GameManager.qi - taxa * hora) < 1.0) and ok
	ok = checar("offline guarda o ganho mostrado", absf(GameManager.last_offline_gain - taxa * hora) < 1.0) and ok
	return ok

func _teste_resultado_visivel() -> bool:
	var ok := true
	GameManager.qi = 2000.0
	GameManager.tournament_cooldown = 0.0

	var previa := GameManager.tournament_preview()
	ok = checar("torneio anuncia a recompensa", previa["ok"] and is_equal_approx(float(previa["reward"]), 500.0)) and ok
	ok = checar("previa do torneio nao mexe no Qi", is_equal_approx(GameManager.qi, 2000.0)) and ok
	ok = checar("torneio paga o que anunciou", GameManager.tournament() and is_equal_approx(GameManager.qi, 2500.0)) and ok

	var recarga := GameManager.tournament_preview()
	ok = checar("recarga do torneio mostra 60 s", not recarga["ok"] and String(recarga["reason"]) == "cooldown" and is_equal_approx(float(recarga["seconds"]), 60.0)) and ok

	GameManager.qi = 1000.0
	var ruina := GameManager.ruins_preview(0.1)
	ok = checar("ruina de Qi anuncia o achado", ruina["ok"] and String(ruina["outcome"]) == "qi" and String(ruina["text"]).contains("300")) and ok
	ok = checar("previa da ruina nao mexe no Qi", is_equal_approx(GameManager.qi, 1000.0)) and ok
	ok = checar("ruina paga o que anunciou", GameManager.explore_ruins(0.1) and is_equal_approx(GameManager.qi, 1200.0)) and ok
	ok = checar("ruina de fera anuncia o bonus", String(GameManager.ruins_preview(0.5)["outcome"]) == "beast") and ok

	GameManager.qi = 50.0
	var sem_qi := GameManager.ruins_preview(0.1)
	ok = checar("ruina sem Qi mostra o custo", not sem_qi["ok"] and String(sem_qi["reason"]) == "qi") and ok
	return ok

func _teste_hud_torneio() -> bool:
	var ok := true
	var cena: PackedScene = load("res://scenes/main.tscn")
	if cena == null:
		return checar("cena principal carrega", false)
	var tela: Control = cena.instantiate()
	add_child(tela)
	await get_tree().process_frame
	await get_tree().process_frame

	GameManager.auto_mode_enabled = false
	GameManager.passive_rate = 0.0
	GameManager.disciples = 0
	GameManager.auto_click_rate = 0.0
	GameManager.technique_passive_bonus = 0.0
	GameManager.qi = 2000.0
	GameManager.tournament_cooldown = 0.0
	GameManager.qi_changed.emit(GameManager.qi)
	await get_tree().process_frame

	var menu: Control = tela.radial_menu
	ok = checar("menu principal monta com HUD", menu != null and menu._result_label != null and menu._cooldown_label != null) and ok
	if menu == null or menu._result_label == null:
		tela.queue_free()
		return ok

	var antes := GameManager.qi
	menu._run_tournament()
	await get_tree().process_frame
	ok = checar("HUD mostra a recompensa antes de pagar", menu._result_label.text.contains("+500") and is_equal_approx(GameManager.qi, antes)) and ok

	await get_tree().create_timer(1.2).timeout
	ok = checar("Qi sobe depois do texto", absf(GameManager.qi - (antes + 500.0)) < 2.0) and ok
	ok = checar("linha de recarga diz 60 s", menu._cooldown_label.text.contains("60")) and ok

	var altura: float = menu._hud.size.y
	menu._result_label.text = "Ruins: ruin beast, passive x1.05 com texto bem comprido para testar a largura"
	menu._layout()
	await get_tree().process_frame
	ok = checar("HUD nao muda de altura com texto longo", is_equal_approx(menu._hud.size.y, altura)) and ok

	tela.queue_free()
	await get_tree().process_frame
	return ok

func _teste_biblioteca_rola() -> bool:
	var cena: PackedScene = load("res://scenes/library.tscn")
	if cena == null:
		return checar("cena da biblioteca carrega", false)
	var antes: Array = GameManager.learned_techniques.duplicate()
	GameManager.learned_techniques = GameManager.TECHNIQUES.keys()
	var tela: Control = cena.instantiate()
	add_child(tela)
	await get_tree().process_frame
	var scroll: Node = tela.get_node_or_null("Scroll")
	var ok := checar("biblioteca rola o conteudo", scroll is ScrollContainer)
	ok = checar("botao voltar fica dentro da rolagem", scroll != null and tela.get_node_or_null("Scroll/VBox/BackButton") != null) and ok
	tela.queue_free()
	GameManager.learned_techniques = antes
	await get_tree().process_frame
	return ok

func _teste_mentor() -> bool:
	var ok := true
	var cena: PackedScene = load("res://scenes/mentor.tscn")
	if cena == null:
		return checar("cena do mentor carrega", false)
	var mentor := cena.instantiate()
	add_child(mentor)
	await get_tree().process_frame

	mentor._enter_state(mentor.State.QUEST)
	GameManager.qi = 10.0
	mentor._on_action()
	ok = checar("mentor nao paga antes da meta", mentor.state == mentor.State.QUEST) and ok

	GameManager.qi = 150.0
	mentor._on_action()
	ok = checar("mentor entrega na meta", mentor.state == mentor.State.REWARD) and ok
	ok = checar("mentor credita 50 de qi", is_equal_approx(GameManager.qi, 200.0)) and ok

	mentor.queue_free()
	await get_tree().process_frame
	return ok