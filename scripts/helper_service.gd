extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func icon_path(key: String) -> String:
	if gm.ICON_PATHS.has(key):
		return gm.ICON_PATHS[key]
	return ""

func load_image_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if gm._texture_cache.has(path):
		return gm._texture_cache[path]
	if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
		push_warning("imagem nao encontrada: " + path)
		return null
	var res := load(path)
	if res is Texture2D:
		gm._texture_cache[path] = res
		return res
	var img := Image.new()
	if img.load(path) == OK:
		var tex := ImageTexture.create_from_image(img)
		gm._texture_cache[path] = tex
		return tex
	return null

func passive_per_second() -> float:
	var zone_mult := 1.5 if gm.current_zone == "spring" else 1.0
	var realm_mastery := 1.0 + 0.05 * float(gm.max_realm_reached)
	var meditation_mult := 1.0 + 0.05 * float(gm.meditation_level)
	var karma_mult := 1.0 + 0.02 * float(gm.karma)
	var comprehension_mult := 1.0 + 0.03 * float(gm.comprehension_level)
	var vein_mult := 1.1 if gm.spirit_vein != "none" else 1.0
	var meridian_mult := 1.0 + 0.04 * float(gm.meridian_level)
	var talisman_mult: float = 1.0 + float(gm.talisman_power)
	var formation_mult := 1.0 + 0.06 * float(gm.formation_level)
	var aura_passive_mult := 1.0 + 0.02 * float(gm.aura_level)
	var body_mult := 1.0 + 0.04 * float(gm.body_level)
	var war_mult := 1.0 + 0.05 * float(gm.war_level)
	var beast_evo_mult := 1.0 + 0.06 * float(gm.beast_evolution_level)
	var soul_resonance_mult := 1.0 + 0.05 * float(gm.soul_resonance_level)
	var dao_insight_mult := 1.0 + 0.04 * float(gm.dao_insight_level)
	var sect_contribution_mult := 1.0 + 0.03 * float(gm.sect_contribution_level)
	var beast_fusion_mult := 1.0 + 0.04 * float(gm.beast_fusion_level)
	var furnace_mult := 1.0 + 0.04 * float(gm.alchemy_furnace_level)
	var root_evo_mult := 1.0 + 0.03 * float(gm.root_evolution_level)
	var soul_contract_mult := 1.0 + 0.05 * float(gm.soul_contract_level)
	var treasury_mult := 1.0 + 0.03 * float(gm.sect_treasury_level)
	var sect_mission_mult := 1.0 + 0.03 * float(gm.sect_mission_level)
	var dungeon_raid_mult := 1.0 + 0.04 * float(gm.dungeon_raid_level)
	var reforge_mult := 1.0 + 0.04 * float(gm.artifact_reforge_level)
	var root_ascension_mult := 1.0 + 0.03 * float(gm.root_ascension_level)
	var heavenly_dao_mult := 1.0 + 0.04 * float(gm.heavenly_dao_level)
	var soul_ascension_mult := 1.0 + 0.05 * float(gm.soul_ascension_level)
	var sect_fund_mult := 1.0 + 0.03 * float(gm.sect_fund_level)
	var beast_bond_mult := 1.0 + 0.04 * float(gm.beast_bond_level)
	var karma_purification_mult := 1.0 + 0.02 * float(gm.karma_purification_level)
	var destiny_reading_mult := 1.0 + 0.02 * float(gm.destiny_reading_level)
	var meditation_deepening_mult := 1.0 + 0.03 * float(gm.meditation_deepening_level)
	var tribulation_endurance_mult := 1.0 + 0.03 * float(gm.tribulation_endurance_level)
	var celestial_comprehension_mult := 1.0 + 0.04 * float(gm.celestial_comprehension_level)
	var spirit_vein_refinement_mult := 1.0 + 0.03 * float(gm.spirit_vein_refinement_level)
	var meditation_transcendente_mult := 1.0 + 0.04 * float(gm.meditation_transcendente_level)
	var dao_ascension_mult := 1.0 + 0.04 * float(gm.dao_ascension_level)
	var armor_refinement_mult := 1.0 + 0.03 * float(gm.armor_refinement_level)
	var weapon_refinement_mult := 1.0 + 0.03 * float(gm.weapon_refinement_level)
	var supreme_meditation_mult := 1.0 + 0.04 * float(gm.supreme_meditation_level)
	var rune_forge_mult := 1.0 + 0.03 * float(gm.rune_forge_level)
	var spirit_ascension_mult := 1.0 + 0.04 * float(gm.spirit_ascension_level)
	var essence_absorption_mult := 1.0 + 0.04 * float(gm.essence_absorption_level)
	var jewel_refinement_mult := 1.0 + 0.03 * float(gm.jewel_refinement_level)
	var shield_forge_mult := 1.0 + 0.03 * float(gm.shield_forge_level)
	var realm_ascension_mult := 1.0 + 0.04 * float(gm.realm_ascension_level)
	var dao_harmony_mult := 1.0 + 0.04 * float(gm.dao_harmony_level)
	var helmet_refinement_mult := 1.0 + 0.03 * float(gm.helmet_refinement_level)
	return (gm.passive_rate * gm.disciples + gm.auto_click_rate + gm.technique_passive_bonus + gm.achievement_bonus) \
		* gm.prestige_multiplier * gm.sect_multiplier * gm.achievement_multiplier \
		* gm.beast_bonus * (1.0 + 0.05 * floor(float(gm.beast_training) / 10.0)) * gm.guild_bonus * gm.memory_multiplier * gm.event_multiplier * zone_mult * realm_mastery * (1.0 + 0.05 * float(gm.prestige_count)) * gm.reincarnation_multiplier * meditation_mult * gm.tribulation_multiplier * karma_mult * comprehension_mult * vein_mult * gm.destiny_multiplier * meridian_mult * talisman_mult * formation_mult * aura_passive_mult * body_mult * war_mult * beast_evo_mult * soul_resonance_mult * dao_insight_mult * sect_contribution_mult * beast_fusion_mult * furnace_mult * root_evo_mult * soul_contract_mult * treasury_mult * sect_mission_mult * dungeon_raid_mult * reforge_mult * root_ascension_mult * heavenly_dao_mult * soul_ascension_mult * sect_fund_mult * beast_bond_mult * karma_purification_mult * destiny_reading_mult * meditation_deepening_mult * tribulation_endurance_mult * celestial_comprehension_mult * spirit_vein_refinement_mult * meditation_transcendente_mult * dao_ascension_mult * armor_refinement_mult * weapon_refinement_mult * supreme_meditation_mult * rune_forge_mult * spirit_ascension_mult * essence_absorption_mult * jewel_refinement_mult * shield_forge_mult * realm_ascension_mult * dao_harmony_mult * helmet_refinement_mult

func herb_gain_multiplier() -> float:
	return 1.0 + 0.02 * float(gm.herb_garden_level)

func add_qi(amount: float) -> void:
	gm.qi += amount
	gm.total_qi_earned += amount
	if amount > 0.0:
		gm.quest_add_progress("earn_qi", int(amount))
	gm.record_qi_history()
	if gm.qi > gm.best_qi:
		gm.best_qi = gm.qi
		gm.best_realm = gm.realm_index
	if gm.realm_index > gm.max_realm_reached:
		gm.max_realm_reached = gm.realm_index
		gm.mastery_changed.emit()
	gm._check_achievements()
	gm.qi_changed.emit(gm.qi)

func cultivate_click() -> void:
	gm.total_clicks += 1
	gm.quest_add_progress("clicks", 1)
	gm.combo_count = min(gm.combo_count + 1, gm.combo_cap)
	gm.combo_timer = gm.effective_combo_window()
	var combo_mult := 1.0 + float(gm.combo_count) * 0.1
	if combo_mult > 3.0:
		combo_mult = 3.0
	var zone_click_mult := 1.5 if gm.current_zone == "peak" else 1.0
	var meditation_mult := 1.0 + 0.05 * float(gm.meditation_level)
	var karma_mult := 1.0 + 0.02 * float(gm.karma)
	var comprehension_mult := 1.0 + 0.03 * float(gm.comprehension_level)
	var vein_mult := 1.1 if gm.spirit_vein != "none" else 1.0
	var meridian_mult := 1.0 + 0.04 * float(gm.meridian_level)
	var talisman_mult: float = 1.0 + float(gm.talisman_power)
	var aura_click_mult := 1.0 + 0.05 * float(gm.aura_level)
	var body_click_mult := 1.0 + 0.02 * float(gm.body_level)
	var war_click_mult := 1.0 + 0.02 * float(gm.war_level)
	var beast_evo_click_mult := 1.0 + 0.03 * float(gm.beast_evolution_level)
	var soul_resonance_click_mult := 1.0 + 0.03 * float(gm.soul_resonance_level)
	var dao_insight_click_mult := 1.0 + 0.02 * float(gm.dao_insight_level)
	var sect_contribution_click_mult := 1.0 + 0.02 * float(gm.sect_contribution_level)
	var beast_fusion_click_mult := 1.0 + 0.03 * float(gm.beast_fusion_level)
	var furnace_click_mult := 1.0 + 0.02 * float(gm.alchemy_furnace_level)
	var root_evo_click_mult := 1.0 + 0.02 * float(gm.root_evolution_level)
	var soul_contract_click_mult := 1.0 + 0.03 * float(gm.soul_contract_level)
	var treasury_click_mult := 1.0 + 0.02 * float(gm.sect_treasury_level)
	var sect_mission_click_mult := 1.0 + 0.02 * float(gm.sect_mission_level)
	var dungeon_raid_click_mult := 1.0 + 0.02 * float(gm.dungeon_raid_level)
	var reforge_click_mult := 1.0 + 0.03 * float(gm.artifact_reforge_level)
	var root_ascension_click_mult := 1.0 + 0.02 * float(gm.root_ascension_level)
	var heavenly_dao_click_mult := 1.0 + 0.02 * float(gm.heavenly_dao_level)
	var soul_ascension_click_mult := 1.0 + 0.03 * float(gm.soul_ascension_level)
	var sect_fund_click_mult := 1.0 + 0.02 * float(gm.sect_fund_level)
	var beast_bond_click_mult := 1.0 + 0.02 * float(gm.beast_bond_level)
	var karma_purification_click_mult := 1.0 + 0.02 * float(gm.karma_purification_level)
	var destiny_reading_click_mult := 1.0 + 0.02 * float(gm.destiny_reading_level)
	var meditation_deepening_click_mult := 1.0 + 0.02 * float(gm.meditation_deepening_level)
	var tribulation_endurance_click_mult := 1.0 + 0.02 * float(gm.tribulation_endurance_level)
	var celestial_comprehension_click_mult := 1.0 + 0.02 * float(gm.celestial_comprehension_level)
	var spirit_vein_refinement_click_mult := 1.0 + 0.02 * float(gm.spirit_vein_refinement_level)
	var meditation_transcendente_click_mult := 1.0 + 0.02 * float(gm.meditation_transcendente_level)
	var dao_ascension_click_mult := 1.0 + 0.02 * float(gm.dao_ascension_level)
	var armor_refinement_click_mult := 1.0 + 0.02 * float(gm.armor_refinement_level)
	var weapon_refinement_click_mult := 1.0 + 0.02 * float(gm.weapon_refinement_level)
	var supreme_meditation_click_mult := 1.0 + 0.02 * float(gm.supreme_meditation_level)
	var rune_forge_click_mult := 1.0 + 0.02 * float(gm.rune_forge_level)
	var spirit_ascension_click_mult := 1.0 + 0.02 * float(gm.spirit_ascension_level)
	var essence_absorption_click_mult := 1.0 + 0.02 * float(gm.essence_absorption_level)
	var jewel_refinement_click_mult := 1.0 + 0.02 * float(gm.jewel_refinement_level)
	var shield_forge_click_mult := 1.0 + 0.02 * float(gm.shield_forge_level)
	var realm_ascension_click_mult := 1.0 + 0.02 * float(gm.realm_ascension_level)
	var dao_harmony_click_mult := 1.0 + 0.02 * float(gm.dao_harmony_level)
	var helmet_refinement_click_mult := 1.0 + 0.02 * float(gm.helmet_refinement_level)
	var base: float = gm.click_power * gm.prestige_multiplier * gm.sect_multiplier * gm.achievement_multiplier * (1.0 + gm.technique_click_bonus) * gm.beast_bonus * gm.guild_bonus * gm.memory_multiplier * combo_mult * gm.event_multiplier * zone_click_mult * (1.0 + 0.05 * float(gm.breakthrough_mastery)) * (1.0 + 0.05 * float(gm.prestige_count)) * gm.reincarnation_multiplier * meditation_mult * gm.tribulation_multiplier * karma_mult * comprehension_mult * vein_mult * gm.destiny_multiplier * meridian_mult * talisman_mult * aura_click_mult * body_click_mult * war_click_mult * beast_evo_click_mult * soul_resonance_click_mult * dao_insight_click_mult * sect_contribution_click_mult * beast_fusion_click_mult * furnace_click_mult * root_evo_click_mult * soul_contract_click_mult * treasury_click_mult * sect_mission_click_mult * dungeon_raid_click_mult * reforge_click_mult * root_ascension_click_mult * heavenly_dao_click_mult * soul_ascension_click_mult * sect_fund_click_mult * beast_bond_click_mult * karma_purification_click_mult * destiny_reading_click_mult * meditation_deepening_click_mult * tribulation_endurance_click_mult * celestial_comprehension_click_mult * spirit_vein_refinement_click_mult * meditation_transcendente_click_mult * dao_ascension_click_mult * armor_refinement_click_mult * weapon_refinement_click_mult * supreme_meditation_click_mult * rune_forge_click_mult * spirit_ascension_click_mult * essence_absorption_click_mult * jewel_refinement_click_mult * shield_forge_click_mult * realm_ascension_click_mult * dao_harmony_click_mult * helmet_refinement_click_mult
	if randf() < gm.critical_chance:
		base *= gm.critical_multiplier
		gm.critical_hits += 1
	gm.add_qi(base)

func add_spiritual_stones(amount: int) -> void:
	gm.spiritual_stones += amount
	if gm.spiritual_stones < 0:
		gm.spiritual_stones = 0

func spend_spiritual_stones(amount: int) -> bool:
	if gm.spiritual_stones < amount:
		return false
	gm.spiritual_stones -= amount
	return true

func hire_disciple() -> void:
	var cost := 50.0 * pow(1.4, gm.disciples)
	if gm.qi >= cost:
		gm.qi -= cost
		gm.disciples += 1
		gm.quest_add_progress("disciples", 1)
		gm._check_achievements()
		gm.disciple_hired.emit("disciple")
		gm.qi_changed.emit(gm.qi)