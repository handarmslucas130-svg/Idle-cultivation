extends Node

func _ready() -> void:
	var ok := true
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

	# cleanup
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH + ".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH + ".tmp"))

	print("TESTS ", "ok" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)