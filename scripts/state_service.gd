extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func capture_state() -> Dictionary:
	return {
		"version": SaveManager.SAVE_VERSION,
		"qi": gm.qi,
		"realm_index": gm.realm_index,
		"level": gm.level,
		"click_power": gm.click_power,
		"passive_rate": gm.passive_rate,
		"upgrades": gm.upgrades.duplicate(),
		"disciples": gm.disciples,
		"prestige_multiplier": gm.prestige_multiplier,
		"sect_multiplier": gm.sect_multiplier,
		"auto_click_rate": gm.auto_click_rate,
		"max_offline_hours": gm.max_offline_hours,
		"prestige_count": gm.prestige_count,
		"achievement_multiplier": gm.achievement_multiplier,
		"achievement_bonus": gm.achievement_bonus,
		"total_clicks": gm.total_clicks,
		"total_qi_earned": gm.total_qi_earned,
		"max_realm_reached": gm.max_realm_reached,
		"tutorial_seen": gm.tutorial_seen,
		"current_zone": gm.current_zone,
		"learned_skills": gm.learned_skills,
		"ascension_points": gm.ascension_points,
		"prestige_tiers": gm.prestige_tiers,
		"beast_training": gm.beast_training,
		"theme_mode": gm.theme_mode,
		"breakthrough_mastery": gm.breakthrough_mastery,
		"reincarnation_count": gm.reincarnation_count,
		"reincarnation_multiplier": gm.reincarnation_multiplier,
		"meditation_level": gm.meditation_level,
		"meditation_points": gm.meditation_points,
		"spirit_root": gm.spirit_root,
		"tribulation_count": gm.tribulation_count,
		"tribulation_multiplier": gm.tribulation_multiplier,
		"karma": gm.karma,
		"comprehension_points": gm.comprehension_points,
		"comprehension_level": gm.comprehension_level,
		"spirit_vein": gm.spirit_vein,
		"destiny_multiplier": gm.destiny_multiplier,
		"meridian_level": gm.meridian_level,
		"talisman_power": gm.talisman_power,
		"formation_level": gm.formation_level,
		"aura_level": gm.aura_level,
		"memory_level": gm.memory_level,
		"body_level": gm.body_level,
		"war_level": gm.war_level,
		"beast_evolution_level": gm.beast_evolution_level,
		"soul_resonance_level": gm.soul_resonance_level,
		"dao_insight_level": gm.dao_insight_level,
		"sect_contribution_level": gm.sect_contribution_level,
		"beast_fusion_level": gm.beast_fusion_level,
		"alchemy_furnace_level": gm.alchemy_furnace_level,
		"root_evolution_level": gm.root_evolution_level,
		"soul_contract_level": gm.soul_contract_level,
		"sect_treasury_level": gm.sect_treasury_level,
		"sect_mission_level": gm.sect_mission_level,
		"dungeon_raid_level": gm.dungeon_raid_level,
		"artifact_reforge_level": gm.artifact_reforge_level,
		"root_ascension_level": gm.root_ascension_level,
		"heavenly_dao_level": gm.heavenly_dao_level,
		"soul_ascension_level": gm.soul_ascension_level,
		"sect_fund_level": gm.sect_fund_level,
		"beast_bond_level": gm.beast_bond_level,
		"karma_purification_level": gm.karma_purification_level,
		"destiny_reading_level": gm.destiny_reading_level,
		"meditation_deepening_level": gm.meditation_deepening_level,
		"tribulation_endurance_level": gm.tribulation_endurance_level,
		"celestial_comprehension_level": gm.celestial_comprehension_level,
		"spirit_vein_refinement_level": gm.spirit_vein_refinement_level,
		"elixir_forge_level": gm.elixir_forge_level,
		"meditation_transcendente_level": gm.meditation_transcendente_level,
		"talisman_forge_level": gm.talisman_forge_level,
		"dao_ascension_level": gm.dao_ascension_level,
		"armor_refinement_level": gm.armor_refinement_level,
		"weapon_refinement_level": gm.weapon_refinement_level,
		"supreme_meditation_level": gm.supreme_meditation_level,
		"rune_forge_level": gm.rune_forge_level,
		"spirit_ascension_level": gm.spirit_ascension_level,
		"essence_absorption_level": gm.essence_absorption_level,
		"jewel_refinement_level": gm.jewel_refinement_level,
		"shield_forge_level": gm.shield_forge_level,
		"realm_ascension_level": gm.realm_ascension_level,
		"dao_harmony_level": gm.dao_harmony_level,
		"helmet_refinement_level": gm.helmet_refinement_level,
		"herb_garden_level": gm.herb_garden_level,
		"serenity_bell_level": gm.serenity_bell_level,
		"moon_chalice_level": gm.moon_chalice_level,
		"reliquary_stored": gm.reliquary_stored,
		"reliquary_ready_at": gm.reliquary_ready_at,
		"high_contrast": gm.high_contrast,
		"text_scale": gm.text_scale,
		"colorblind_mode": gm.colorblind_mode,
		"onboarding_step": gm.onboarding_step,
		"onboarding_done": gm.onboarding_done,
		"qi_history": gm.qi_history,
		"unlocked_achievements": gm.unlocked_achievements.duplicate(),
		"best_qi": gm.best_qi,
		"best_realm": gm.best_realm,
		"beasts": gm.beasts.duplicate(),
		"beast_bonus": gm.beast_bonus,
		"guild_level": gm.guild_level,
		"guild_bonus": gm.guild_bonus,
		"memory_multiplier": gm.memory_multiplier,
		"cycle": gm.cycle,
		"technique_click_bonus": gm.technique_click_bonus,
		"technique_passive_bonus": gm.technique_passive_bonus,
		"tournament_cooldown": gm.tournament_cooldown,
		"locale": gm.locale,
		"current_slot": gm.current_slot,
		"screen_shake_enabled": gm.screen_shake_enabled,
		"haptics_enabled": gm.haptics_enabled,
		"floating_text_enabled": gm.floating_text_enabled,
		"reduce_motion": gm.reduce_motion,
		"show_offline_gain": gm.show_offline_gain,
		"auto_save_enabled": gm.auto_save_enabled,
		"auto_mode_enabled": gm.auto_mode_enabled,
		"auto_click_enabled": gm.auto_click_enabled,
		"auto_upgrade_enabled": gm.auto_upgrade_enabled,
		"auto_breakthrough_enabled": gm.auto_breakthrough_enabled,
		"auto_prestige_enabled": gm.auto_prestige_enabled,
		"auto_dungeon_enabled": gm.auto_dungeon_enabled,
		"breakthrough_chance": gm.breakthrough_chance,
		"materials": gm.materials.duplicate(),
		"pills": gm.pills.duplicate(),
		"learned_techniques": gm.learned_techniques.duplicate(),
		"captured_monsters": gm.captured_monsters.duplicate(),
		"dungeon_loot": gm.dungeon_loot.duplicate(),
		"daily_streak": gm.daily_streak,
		"last_login_day": gm.last_login_day,
		"critical_chance": gm.critical_chance,
		"critical_multiplier": gm.critical_multiplier,
		"critical_hits": gm.critical_hits,
		"combo_count": gm.combo_count,
		"spiritual_stones": gm.spiritual_stones,
		"quest_day": gm.quest_day,
		"quest_progress": gm.quest_progress.duplicate(),
		"quest_claimed": gm.quest_claimed.duplicate(),
		"crafted_equipment": gm.crafted_equipment.duplicate(),
		"equipped": gm.equipped.duplicate(),
		"event_name": gm.event_name,
		"event_multiplier": gm.event_multiplier,
		"last_save_time": Time.get_unix_time_from_system(),
	}

func apply_state(data: Dictionary) -> void:
	gm.qi = float(data.get("qi", 0.0))
	gm.realm_index = clampi(int(data.get("realm_index", 0)), 0, gm.REALMS.size() - 1)
	gm.level = clampi(int(data.get("level", 1)), 1, int(gm.REALMS[gm.realm_index]["max_level"]))
	gm.click_power = float(data.get("click_power", 1.0))
	gm.passive_rate = float(data.get("passive_rate", 0.0))
	gm.upgrades = data.get("upgrades", {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}).duplicate()
	gm.disciples = int(data.get("disciples", 0))
	gm.prestige_multiplier = float(data.get("prestige_multiplier", 1.0))
	gm.sect_multiplier = float(data.get("sect_multiplier", 1.0))
	gm.auto_click_rate = float(data.get("auto_click_rate", 0.0))
	gm.max_offline_hours = float(data.get("max_offline_hours", 8.0))
	gm.prestige_count = int(data.get("prestige_count", 0))
	gm.achievement_multiplier = float(data.get("achievement_multiplier", 1.0))
	gm.achievement_bonus = float(data.get("achievement_bonus", 0.0))
	gm.total_clicks = int(data.get("total_clicks", 0))
	gm.total_qi_earned = float(data.get("total_qi_earned", 0.0))
	gm.max_realm_reached = int(data.get("max_realm_reached", 0))
	gm.tutorial_seen = bool(data.get("tutorial_seen", false))
	gm.current_zone = str(data.get("current_zone", "none"))
	gm.learned_skills = data.get("learned_skills", []).duplicate()
	gm.ascension_points = int(data.get("ascension_points", 0))
	gm.prestige_tiers = data.get("prestige_tiers", {}).duplicate()
	gm.beast_training = int(data.get("beast_training", 0))
	gm.theme_mode = str(data.get("theme_mode", "dark"))
	gm.breakthrough_mastery = int(data.get("breakthrough_mastery", 0))
	gm.reincarnation_count = int(data.get("reincarnation_count", 0))
	gm.reincarnation_multiplier = float(data.get("reincarnation_multiplier", 1.0))
	gm.meditation_level = int(data.get("meditation_level", 0))
	gm.meditation_points = float(data.get("meditation_points", 0.0))
	gm.spirit_root = str(data.get("spirit_root", "none"))
	gm.tribulation_count = int(data.get("tribulation_count", 0))
	gm.tribulation_multiplier = float(data.get("tribulation_multiplier", 1.0))
	gm.karma = int(data.get("karma", 0))
	gm.comprehension_points = float(data.get("comprehension_points", 0.0))
	gm.comprehension_level = int(data.get("comprehension_level", 0))
	gm.spirit_vein = str(data.get("spirit_vein", "none"))
	gm.destiny_multiplier = float(data.get("destiny_multiplier", 1.0))
	gm.meridian_level = int(data.get("meridian_level", 0))
	gm.talisman_power = float(data.get("talisman_power", 0.0))
	gm.formation_level = int(data.get("formation_level", 0))
	gm.aura_level = int(data.get("aura_level", 0))
	gm.memory_level = int(data.get("memory_level", 0))
	gm.body_level = int(data.get("body_level", 0))
	gm.war_level = int(data.get("war_level", 0))
	gm.beast_evolution_level = int(data.get("beast_evolution_level", 0))
	gm.soul_resonance_level = int(data.get("soul_resonance_level", 0))
	gm.dao_insight_level = int(data.get("dao_insight_level", 0))
	gm.sect_contribution_level = int(data.get("sect_contribution_level", 0))
	gm.beast_fusion_level = int(data.get("beast_fusion_level", 0))
	gm.alchemy_furnace_level = int(data.get("alchemy_furnace_level", 0))
	gm.root_evolution_level = int(data.get("root_evolution_level", 0))
	gm.soul_contract_level = int(data.get("soul_contract_level", 0))
	gm.sect_treasury_level = int(data.get("sect_treasury_level", 0))
	gm.sect_mission_level = int(data.get("sect_mission_level", 0))
	gm.dungeon_raid_level = int(data.get("dungeon_raid_level", 0))
	gm.artifact_reforge_level = int(data.get("artifact_reforge_level", 0))
	gm.root_ascension_level = int(data.get("root_ascension_level", 0))
	gm.heavenly_dao_level = int(data.get("heavenly_dao_level", 0))
	gm.soul_ascension_level = int(data.get("soul_ascension_level", 0))
	gm.sect_fund_level = int(data.get("sect_fund_level", 0))
	gm.beast_bond_level = int(data.get("beast_bond_level", 0))
	gm.karma_purification_level = int(data.get("karma_purification_level", 0))
	gm.destiny_reading_level = int(data.get("destiny_reading_level", 0))
	gm.meditation_deepening_level = int(data.get("meditation_deepening_level", 0))
	gm.tribulation_endurance_level = int(data.get("tribulation_endurance_level", 0))
	gm.celestial_comprehension_level = int(data.get("celestial_comprehension_level", 0))
	gm.spirit_vein_refinement_level = int(data.get("spirit_vein_refinement_level", 0))
	gm.elixir_forge_level = int(data.get("elixir_forge_level", 0))
	gm.meditation_transcendente_level = int(data.get("meditation_transcendente_level", 0))
	gm.talisman_forge_level = int(data.get("talisman_forge_level", 0))
	gm.dao_ascension_level = int(data.get("dao_ascension_level", 0))
	gm.armor_refinement_level = int(data.get("armor_refinement_level", 0))
	gm.weapon_refinement_level = int(data.get("weapon_refinement_level", 0))
	gm.supreme_meditation_level = int(data.get("supreme_meditation_level", 0))
	gm.rune_forge_level = int(data.get("rune_forge_level", 0))
	gm.spirit_ascension_level = int(data.get("spirit_ascension_level", 0))
	gm.essence_absorption_level = int(data.get("essence_absorption_level", 0))
	gm.jewel_refinement_level = int(data.get("jewel_refinement_level", 0))
	gm.shield_forge_level = int(data.get("shield_forge_level", 0))
	gm.realm_ascension_level = int(data.get("realm_ascension_level", 0))
	gm.dao_harmony_level = int(data.get("dao_harmony_level", 0))
	gm.helmet_refinement_level = int(data.get("helmet_refinement_level", 0))
	gm.herb_garden_level = int(data.get("herb_garden_level", 0))
	gm.serenity_bell_level = int(data.get("serenity_bell_level", 0))
	gm.moon_chalice_level = int(data.get("moon_chalice_level", 0))
	gm.reliquary_stored = float(data.get("reliquary_stored", 0.0))
	gm.reliquary_ready_at = float(data.get("reliquary_ready_at", 0.0))
	gm.memory_multiplier = 1.0 + 0.1 * float(gm.memory_level)
	gm.high_contrast = bool(data.get("high_contrast", false))
	gm.text_scale = float(data.get("text_scale", 1.0))
	gm.colorblind_mode = str(data.get("colorblind_mode", "none"))
	gm.onboarding_step = int(data.get("onboarding_step", 0))
	gm.onboarding_done = bool(data.get("onboarding_done", false))
	gm.qi_history = data.get("qi_history", []).duplicate()
	gm.unlocked_achievements = data.get("unlocked_achievements", []).duplicate()
	gm.best_qi = float(data.get("best_qi", 0.0))
	gm.best_realm = int(data.get("best_realm", 0))
	gm.beasts = data.get("beasts", []).duplicate()
	gm.beast_bonus = float(data.get("beast_bonus", 1.0))
	gm.guild_level = int(data.get("guild_level", 0))
	gm.guild_bonus = float(data.get("guild_bonus", 1.0))
	gm.memory_multiplier = float(data.get("memory_multiplier", 1.0))
	gm.cycle = int(data.get("cycle", 0))
	gm.technique_click_bonus = float(data.get("technique_click_bonus", 0.0))
	gm.technique_passive_bonus = float(data.get("technique_passive_bonus", 0.0))
	gm.tournament_cooldown = float(data.get("tournament_cooldown", 0.0))
	gm.locale = str(data.get("locale", "en"))
	gm.apply_locale()
	gm.current_slot = int(data.get("current_slot", 0))
	gm.screen_shake_enabled = bool(data.get("screen_shake_enabled", true))
	gm.haptics_enabled = bool(data.get("haptics_enabled", true))
	gm.floating_text_enabled = bool(data.get("floating_text_enabled", true))
	gm.reduce_motion = bool(data.get("reduce_motion", false))
	gm.show_offline_gain = bool(data.get("show_offline_gain", true))
	gm.auto_save_enabled = bool(data.get("auto_save_enabled", true))
	gm.auto_mode_enabled = bool(data.get("auto_mode_enabled", true))
	gm.auto_click_enabled = bool(data.get("auto_click_enabled", true))
	gm.auto_upgrade_enabled = bool(data.get("auto_upgrade_enabled", true))
	gm.auto_breakthrough_enabled = bool(data.get("auto_breakthrough_enabled", true))
	gm.auto_prestige_enabled = bool(data.get("auto_prestige_enabled", false))
	gm.auto_dungeon_enabled = bool(data.get("auto_dungeon_enabled", true))
	gm.breakthrough_chance = float(data.get("breakthrough_chance", 0.3))
	gm.materials = data.get("materials", {"herb": 0, "stone": 0, "essence": 0}).duplicate()
	gm.pills = data.get("pills", {"qi_pill": 0, "breakthrough_pill": 0}).duplicate()
	gm.learned_techniques = data.get("learned_techniques", []).duplicate()
	gm.captured_monsters = data.get("captured_monsters", []).duplicate()
	gm.dungeon_loot = data.get("dungeon_loot", []).duplicate()
	gm.daily_streak = int(data.get("daily_streak", 0))
	gm.last_login_day = int(data.get("last_login_day", 0))
	gm.critical_chance = float(data.get("critical_chance", 0.05))
	gm.critical_multiplier = float(data.get("critical_multiplier", 2.0))
	gm.critical_hits = int(data.get("critical_hits", 0))
	gm.combo_count = int(data.get("combo_count", 0))
	gm.spiritual_stones = int(data.get("spiritual_stones", 0))
	gm.quest_day = int(data.get("quest_day", 0))
	gm.quest_progress = data.get("quest_progress", {}).duplicate()
	gm.quest_claimed = data.get("quest_claimed", []).duplicate()
	gm.crafted_equipment = data.get("crafted_equipment", {}).duplicate()
	gm.equipped = data.get("equipped", {"weapon": "", "armor": "", "ring": "", "amulet": ""}).duplicate()
	gm.event_name = str(data.get("event_name", ""))
	gm.event_multiplier = float(data.get("event_multiplier", 1.0))
	gm.qi_changed.emit(gm.qi)
	gm.realm_changed.emit(gm.realm_index, gm.level)