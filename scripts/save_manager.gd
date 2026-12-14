extends Node

const SAVE_VERSION := 5
const SAVE_PATH := "user://save.json"
const AUTOSAVE_PATH := "user://autosave.json"

var _autosave_cooldown: float = 60.0

func _ready() -> void:
	_ensure_audio_buses()
	# Load on startup
	var data := load_save(SAVE_PATH)
	if data.is_empty():
		data = load_save(AUTOSAVE_PATH)
	if not data.is_empty():
		GameManager.apply_state(data)
		apply_settings(data.get("settings", {}))
		var last_save := float(data.get("last_save_time", 0.0))
		if last_save > 0.0:
			var now := Time.get_unix_time_from_system()
			var elapsed := now - last_save
			if elapsed > 0.0:
				var cap := GameManager.max_offline_hours * 3600.0
				if elapsed > cap:
					elapsed = cap
				var gain := GameManager.passive_per_second() * elapsed
				GameManager.last_offline_gain = gain
				GameManager.add_qi(gain)

func _process(delta: float) -> void:
	if not GameManager.auto_save_enabled:
		return
	_autosave_cooldown -= delta
	if _autosave_cooldown <= 0.0:
		_autosave_cooldown = 60.0
		save_atomic(AUTOSAVE_PATH, GameManager.capture_state())

func save_atomic(path: String, data: Dictionary) -> int:
	_ensure_audio_buses()
	data["settings"] = capture_settings()
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	if not f.store_string(JSON.stringify(data)):
		f.close()
		return ERR_FILE_CANT_WRITE
	f.close()
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(tmp, path)

func load_save(path: String) -> Dictionary:
	for p in [path, path + ".bak"]:
		if FileAccess.file_exists(p):
			var txt := FileAccess.get_file_as_string(p)
			var data = JSON.parse_string(txt)
			if data is Dictionary and data.has("version"):
				data["version"] = int(data["version"])
				if data["version"] > SAVE_VERSION:
					return {}
				# consolidated migration to current SAVE_VERSION
				var v := int(data.get("version", 1))
				if v <= 1:
					data["materials"] = data.get("materials", {"herb": 0, "stone": 0, "essence": 0})
					data["pills"] = data.get("pills", {"qi_pill": 0, "breakthrough_pill": 0})
					data["learned_techniques"] = data.get("learned_techniques", [])
					data["captured_monsters"] = data.get("captured_monsters", [])
					data["dungeon_loot"] = data.get("dungeon_loot", [])
				# ensure all newer fields exist (v2 -> v5)
				data["breakthrough_mastery"] = int(data.get("breakthrough_mastery", 0))
				data["prestige_count"] = int(data.get("prestige_count", 0))
				data["max_realm_reached"] = int(data.get("max_realm_reached", 0))
				data["reincarnation_count"] = int(data.get("reincarnation_count", 0))
				data["reincarnation_multiplier"] = float(data.get("reincarnation_multiplier", 1.0))
				data["meditation_level"] = int(data.get("meditation_level", 0))
				data["meditation_points"] = float(data.get("meditation_points", 0.0))
				data["spirit_root"] = str(data.get("spirit_root", "none"))
				data["tribulation_count"] = int(data.get("tribulation_count", 0))
				data["tribulation_multiplier"] = float(data.get("tribulation_multiplier", 1.0))
				data["karma"] = int(data.get("karma", 0))
				data["comprehension_points"] = float(data.get("comprehension_points", 0.0))
				data["comprehension_level"] = int(data.get("comprehension_level", 0))
				data["spirit_vein"] = str(data.get("spirit_vein", "none"))
				data["destiny_multiplier"] = float(data.get("destiny_multiplier", 1.0))
				data["meridian_level"] = int(data.get("meridian_level", 0))
				data["talisman_power"] = float(data.get("talisman_power", 0.0))
				data["formation_level"] = int(data.get("formation_level", 0))
				data["aura_level"] = int(data.get("aura_level", 0))
				data["memory_level"] = int(data.get("memory_level", 0))
				data["body_level"] = int(data.get("body_level", 0))
				data["war_level"] = int(data.get("war_level", 0))
				data["beast_evolution_level"] = int(data.get("beast_evolution_level", 0))
				data["soul_resonance_level"] = int(data.get("soul_resonance_level", 0))
				data["dao_insight_level"] = int(data.get("dao_insight_level", 0))
				data["sect_contribution_level"] = int(data.get("sect_contribution_level", 0))
				data["beast_fusion_level"] = int(data.get("beast_fusion_level", 0))
				data["alchemy_furnace_level"] = int(data.get("alchemy_furnace_level", 0))
				data["root_evolution_level"] = int(data.get("root_evolution_level", 0))
				data["soul_contract_level"] = int(data.get("soul_contract_level", 0))
				data["sect_treasury_level"] = int(data.get("sect_treasury_level", 0))
				data["sect_mission_level"] = int(data.get("sect_mission_level", 0))
				data["dungeon_raid_level"] = int(data.get("dungeon_raid_level", 0))
				data["artifact_reforge_level"] = int(data.get("artifact_reforge_level", 0))
				data["root_ascension_level"] = int(data.get("root_ascension_level", 0))
				data["heavenly_dao_level"] = int(data.get("heavenly_dao_level", 0))
				data["soul_ascension_level"] = int(data.get("soul_ascension_level", 0))
				data["sect_fund_level"] = int(data.get("sect_fund_level", 0))
				data["beast_bond_level"] = int(data.get("beast_bond_level", 0))
				data["karma_purification_level"] = int(data.get("karma_purification_level", 0))
				data["destiny_reading_level"] = int(data.get("destiny_reading_level", 0))
				data["meditation_deepening_level"] = int(data.get("meditation_deepening_level", 0))
				data["tribulation_endurance_level"] = int(data.get("tribulation_endurance_level", 0))
				data["celestial_comprehension_level"] = int(data.get("celestial_comprehension_level", 0))
				data["spirit_vein_refinement_level"] = int(data.get("spirit_vein_refinement_level", 0))
				data["elixir_forge_level"] = int(data.get("elixir_forge_level", 0))
				data["meditation_transcendente_level"] = int(data.get("meditation_transcendente_level", 0))
				data["talisman_forge_level"] = int(data.get("talisman_forge_level", 0))
				data["dao_ascension_level"] = int(data.get("dao_ascension_level", 0))
				data["armor_refinement_level"] = int(data.get("armor_refinement_level", 0))
				data["weapon_refinement_level"] = int(data.get("weapon_refinement_level", 0))
				data["supreme_meditation_level"] = int(data.get("supreme_meditation_level", 0))
				data["rune_forge_level"] = int(data.get("rune_forge_level", 0))
				data["spirit_ascension_level"] = int(data.get("spirit_ascension_level", 0))
				data["essence_absorption_level"] = int(data.get("essence_absorption_level", 0))
				data["jewel_refinement_level"] = int(data.get("jewel_refinement_level", 0))
				data["shield_forge_level"] = int(data.get("shield_forge_level", 0))
				data["realm_ascension_level"] = int(data.get("realm_ascension_level", 0))
				data["dao_harmony_level"] = int(data.get("dao_harmony_level", 0))
				data["helmet_refinement_level"] = int(data.get("helmet_refinement_level", 0))
				data["herb_garden_level"] = int(data.get("herb_garden_level", 0))
				data["serenity_bell_level"] = int(data.get("serenity_bell_level", 0))
				data["moon_chalice_level"] = int(data.get("moon_chalice_level", 0))
				data["reliquary_stored"] = float(data.get("reliquary_stored", 0.0))
				data["reliquary_ready_at"] = float(data.get("reliquary_ready_at", 0.0))
				data["version"] = SAVE_VERSION
				return data
	return {}

func slot_path(slot: int) -> String:
	return "user://save_slot_%d.json" % slot

func save_now() -> void:
	save_atomic(SAVE_PATH, GameManager.capture_state())

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_now()
		get_tree().quit()
func _ensure_audio_buses() -> void:
	for bus_name in ["Music", "MusicDuck", "SFX", "Ambience", "UI", "Voice"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
	# Routing: Music -> MusicDuck -> Master
	var music_idx := AudioServer.get_bus_index("Music")
	var duck_idx := AudioServer.get_bus_index("MusicDuck")
	if music_idx != -1 and duck_idx != -1:
		AudioServer.set_bus_send(music_idx, "MusicDuck")
		AudioServer.set_bus_send(duck_idx, "Master")

func capture_settings() -> Dictionary:
	var audio := {}
	for bus_name in ["Master", "Music", "MusicDuck", "SFX", "Ambience", "UI", "Voice"]:
		var idx := AudioServer.get_bus_index(bus_name)
		if idx != -1:
			audio[bus_name] = AudioServer.get_bus_volume_db(idx)
	var bindings := {}
	var app := {
		"screen_shake_enabled": GameManager.screen_shake_enabled,
		"haptics_enabled": GameManager.haptics_enabled,
		"floating_text_enabled": GameManager.floating_text_enabled,
		"reduce_motion": GameManager.reduce_motion,
		"show_offline_gain": GameManager.show_offline_gain,
		"auto_save_enabled": GameManager.auto_save_enabled,
		"auto_mode_enabled": GameManager.auto_mode_enabled,
		"auto_click_enabled": GameManager.auto_click_enabled,
		"auto_upgrade_enabled": GameManager.auto_upgrade_enabled,
		"auto_breakthrough_enabled": GameManager.auto_breakthrough_enabled,
		"auto_prestige_enabled": GameManager.auto_prestige_enabled,
		"auto_dungeon_enabled": GameManager.auto_dungeon_enabled,
	}
	for action in InputMap.get_actions():
		if String(action).begins_with("ui_"):
			continue
		var evs := []
		for e in InputMap.action_get_events(action):
			if e is InputEventKey:
				evs.append({"type": "key", "code": e.physical_keycode})
			elif e is InputEventJoypadButton:
				evs.append({"type": "pad", "code": e.button_index})
		bindings[String(action)] = evs
	return {"audio": audio, "bindings": bindings, "app": app}

func apply_settings(s: Dictionary) -> void:
	var audio: Dictionary = s.get("audio", {})
	for bus_name in audio:
		var idx := AudioServer.get_bus_index(bus_name)
		if idx != -1:
			AudioServer.set_bus_volume_db(idx, float(audio[bus_name]))
	var bindings: Dictionary = s.get("bindings", {})
	var app: Dictionary = s.get("app", {})
	GameManager.screen_shake_enabled = bool(app.get("screen_shake_enabled", GameManager.screen_shake_enabled))
	GameManager.haptics_enabled = bool(app.get("haptics_enabled", GameManager.haptics_enabled))
	GameManager.floating_text_enabled = bool(app.get("floating_text_enabled", GameManager.floating_text_enabled))
	GameManager.reduce_motion = bool(app.get("reduce_motion", GameManager.reduce_motion))
	GameManager.show_offline_gain = bool(app.get("show_offline_gain", GameManager.show_offline_gain))
	GameManager.auto_save_enabled = bool(app.get("auto_save_enabled", GameManager.auto_save_enabled))
	GameManager.theme_mode = str(app.get("theme_mode", GameManager.theme_mode))
	GameManager.auto_mode_enabled = bool(app.get("auto_mode_enabled", GameManager.auto_mode_enabled))
	GameManager.auto_click_enabled = bool(app.get("auto_click_enabled", GameManager.auto_click_enabled))
	GameManager.auto_upgrade_enabled = bool(app.get("auto_upgrade_enabled", GameManager.auto_upgrade_enabled))
	GameManager.auto_breakthrough_enabled = bool(app.get("auto_breakthrough_enabled", GameManager.auto_breakthrough_enabled))
	GameManager.auto_prestige_enabled = bool(app.get("auto_prestige_enabled", GameManager.auto_prestige_enabled))
	GameManager.auto_dungeon_enabled = bool(app.get("auto_dungeon_enabled", GameManager.auto_dungeon_enabled))
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for e in InputMap.action_get_events(action):
			InputMap.action_erase_event(action, e)
		for ev in bindings[action]:
			if ev.get("type") == "key":
				var k := InputEventKey.new()
				k.physical_keycode = int(ev.get("code", 0))
				InputMap.action_add_event(action, k)
			elif ev.get("type") == "pad":
				var p := InputEventJoypadButton.new()
				p.button_index = int(ev.get("code", 0))
				InputMap.action_add_event(action, p)
