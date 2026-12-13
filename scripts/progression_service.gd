extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func realm_stage_name() -> String:
	var stages: Array = gm.REALMS[gm.realm_index]["stages"]
	if stages.is_empty():
		return ""
	return str(stages[clampi(gm.level - 1, 0, stages.size() - 1)])

func level_up_cost() -> float:
	var base := float(gm.REALMS[gm.realm_index]["breakthrough_cost"]) / 10.0
	if gm.realm_index == gm.REALMS.size() - 1:
		base *= pow(10.0, gm.cycle)
	return base * pow(1.3, gm.level - 1)

func can_level_up() -> bool:
	return gm.level < gm.REALMS[gm.realm_index]["max_level"] and gm.qi >= level_up_cost()

func level_up() -> bool:
	if not can_level_up():
		return false
	gm.qi -= level_up_cost()
	gm.level += 1
	gm._check_achievements()
	gm.realm_changed.emit(gm.realm_index, gm.level)
	gm.qi_changed.emit(gm.qi)
	return true

func can_breakthrough() -> bool:
	if gm.realm_index < gm.REALMS.size() - 1:
		return gm.level >= gm.REALMS[gm.realm_index]["max_level"] and gm.qi >= gm.REALMS[gm.realm_index]["breakthrough_cost"]
	var cost: float = gm.REALMS[gm.realm_index]["breakthrough_cost"] * pow(10.0, gm.cycle)
	return gm.level >= gm.REALMS[gm.realm_index]["max_level"] and gm.qi >= cost

func breakthrough() -> bool:
	if not can_breakthrough():
		return false
	var cost: float = gm.REALMS[gm.realm_index]["breakthrough_cost"] if gm.realm_index < gm.REALMS.size() - 1 else gm.REALMS[gm.realm_index]["breakthrough_cost"] * pow(10.0, gm.cycle)
	gm.qi -= cost
	if randf() > gm.breakthrough_chance:
		gm.breakthrough_chance = min(1.0, gm.breakthrough_chance + 0.15)
		gm.qi_changed.emit(gm.qi)
		return false
	if gm.realm_index < gm.REALMS.size() - 1:
		gm.realm_index += 1
		gm.prestige_multiplier *= gm.REALMS[gm.realm_index - 1]["multiplier"]
	else:
		gm.cycle += 1
		gm.prestige_multiplier *= 1.5
	gm.level = 1
	gm.breakthrough_mastery += 1
	gm.mastery_changed.emit()
	gm.breakthrough_chance = 0.3
	gm._check_achievements()
	gm.realm_changed.emit(gm.realm_index, gm.level)
	gm.qi_changed.emit(gm.qi)
	return true

func can_prestige() -> bool:
	if gm.realm_index < gm.REALMS.size() - 1:
		return false
	return gm.level >= gm.REALMS[gm.realm_index]["max_level"]

func prestige() -> bool:
	if not can_prestige():
		return false
	gm.prestige_count += 1
	gm.mastery_changed.emit()
	gm.ascension_points += 1
	gm.prestige_multiplier *= 2.0
	gm.memory_multiplier += 0.25
	gm.qi = 0.0
	gm.realm_index = 0
	gm.level = 1
	gm.click_power = 1.0
	gm.passive_rate = 0.0
	gm.auto_click_rate = 0.0
	gm.disciples = 0
	gm.upgrades = {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}
	gm.sect_multiplier = 1.0
	gm.max_offline_hours = 8.0
	gm.beasts = []
	gm.beast_bonus = 1.0
	gm.guild_level = 0
	gm.guild_bonus = 1.0
	gm.learned_techniques = []
	gm.technique_click_bonus = 0.0
	gm.technique_passive_bonus = 0.0
	gm._passive_timer = 0.0
	for sk in gm.learned_skills:
		gm._apply_skill(sk)
	gm._check_achievements()
	gm.prestiged.emit()
	gm.qi_changed.emit(gm.qi)
	gm.realm_changed.emit(gm.realm_index, gm.level)
	return true