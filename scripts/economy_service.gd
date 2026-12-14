extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func upgrade_cost(upgrade_id: String) -> float:
	var u = gm.UPGRADES[upgrade_id]
	var lvl = gm.upgrades[upgrade_id]
	var base := float(u["base_cost"]) * pow(float(u["cost_scale"]), float(lvl))
	# Prestige mastery: each prestige reduces upgrade cost by 1% (max 50%).
	var discount := clampf(0.01 * float(gm.prestige_count), 0.0, 0.5)
	var bell: float = 1.0 - float(gm.serenity_bell_discount())
	return base * (1.0 - discount) * bell

func can_upgrade(upgrade_id: String) -> bool:
	var u = gm.UPGRADES[upgrade_id]
	if gm.upgrades[upgrade_id] >= u["max_level"]:
		return false
	return gm.qi >= upgrade_cost(upgrade_id)

func purchase_upgrade(upgrade_id: String) -> bool:
	if not can_upgrade(upgrade_id):
		return false
	gm.qi -= upgrade_cost(upgrade_id)
	gm.upgrades[upgrade_id] += 1
	_apply_upgrade(upgrade_id)
	gm._check_achievements()
	gm.upgrade_purchased.emit(upgrade_id)
	gm.qi_changed.emit(gm.qi)
	return true

func _apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"click_power":
			gm.click_power = 1.0 + gm.upgrades["click_power"] * 0.5
		"passive_rate":
			gm.passive_rate = gm.upgrades["passive_rate"] * 0.5
		"sect_bonus":
			gm.sect_multiplier = 1.0 + gm.upgrades["sect_bonus"] * 0.2
		"auto_clicker":
			gm.auto_click_rate = gm.upgrades["auto_clicker"] * 1.0
		"offline_cap":
			gm.max_offline_hours = 8.0 + gm.upgrades["offline_cap"] * 2.0
		"tech_fireball":
			gm.technique_click_bonus = gm.upgrades["tech_fireball"] * 0.3
		"tech_sword_art":
			gm.technique_passive_bonus = gm.upgrades["tech_sword_art"] * 0.2

func capture_beast() -> bool:
	var cost := 200.0 * pow(1.5, gm.beasts.size())
	if gm.qi < cost:
		return false
	gm.qi -= cost
	gm.beasts.append("beast")
	gm.beast_bonus *= 1.1
	gm.qi_changed.emit(gm.qi)
	return true

func can_capture_beast() -> bool:
	var cost := 200.0 * pow(1.5, gm.beasts.size())
	return gm.qi >= cost

func join_guild() -> bool:
	if gm.guild_level > 0:
		return false
	if gm.qi < 500.0:
		return false
	gm.qi -= 500.0
	gm.guild_level = 1
	gm.guild_bonus = 1.1
	gm.qi_changed.emit(gm.qi)
	return true

func can_join_guild() -> bool:
	return gm.guild_level == 0 and gm.qi >= 500.0

func upgrade_guild() -> bool:
	if gm.guild_level <= 0:
		return false
	var cost: float = 1000.0 * pow(1.5, gm.guild_level)
	if gm.qi < cost:
		return false
	gm.qi -= cost
	gm.guild_level += 1
	gm.guild_bonus += 0.1
	gm.qi_changed.emit(gm.qi)
	return true

func can_upgrade_guild() -> bool:
	if gm.guild_level <= 0:
		return false
	var cost: float = 1000.0 * pow(1.5, gm.guild_level)
	return gm.qi >= cost

func buy_shop_item(id: String) -> bool:
	if not gm.SHOP_ITEMS.has(id):
		return false
	var item: Dictionary = gm.SHOP_ITEMS[id]
	if gm.qi < float(item["cost"]):
		return false
	gm.qi -= float(item["cost"])
	match str(item["effect"]):
		"click":
			gm.click_power += float(item["value"])
		"passive":
			gm.passive_rate += float(item["value"])
		"multiplier":
			gm.sect_multiplier *= float(item["value"])
		"breakthrough_chance":
			gm.breakthrough_chance = min(1.0, gm.breakthrough_chance + float(item["value"]))
	gm.qi_changed.emit(gm.qi)
	return true

func craft_pill(id: String) -> bool:
	if not gm.PILL_RECIPES.has(id):
		return false
	var recipe: Dictionary = gm.PILL_RECIPES[id]
	var mats: Dictionary = recipe["materials"]
	for m in mats:
		if gm.materials.get(m, 0) < int(mats[m]):
			return false
	for m in mats:
		gm.materials[m] -= int(mats[m])
	var yield_amount: int = 1 + gm.elixir_forge_level
	gm.pills[id] = gm.pills.get(id, 0) + yield_amount
	return true

func use_pill(id: String) -> bool:
	if gm.pills.get(id, 0) <= 0:
		return false
	gm.pills[id] -= 1
	var recipe: Dictionary = gm.PILL_RECIPES[id]
	match str(recipe["effect"]):
		"qi":
			gm.add_qi(float(recipe["value"]))
		"breakthrough":
			gm.breakthrough_chance = min(1.0, gm.breakthrough_chance + 0.2)
	gm.qi_changed.emit(gm.qi)
	return true

func use_item_for_breakthrough(item: String) -> bool:
	match item:
		"stone":
			if gm.materials.get("stone", 0) <= 0:
				return false
			gm.materials["stone"] -= 1
			gm.breakthrough_chance = min(1.0, gm.breakthrough_chance + 0.08)
		"essence":
			if gm.materials.get("essence", 0) <= 0:
				return false
			gm.materials["essence"] -= 1
			gm.breakthrough_chance = min(1.0, gm.breakthrough_chance + 0.12)
		"herb":
			if gm.materials.get("herb", 0) <= 0:
				return false
			gm.materials["herb"] -= 1
			gm.breakthrough_chance = min(1.0, gm.breakthrough_chance + 0.04)
		_:
			return false
	gm.qi_changed.emit(gm.qi)
	return true

func learn_technique(id: String) -> bool:
	if not gm.TECHNIQUES.has(id):
		return false
	if gm.learned_techniques.has(id):
		return false
	var tech: Dictionary = gm.TECHNIQUES[id]
	if gm.qi < float(tech["cost"]):
		return false
	gm.qi -= float(tech["cost"])
	gm.learned_techniques.append(id)
	gm.technique_click_bonus += float(tech["click_bonus"])
	gm.technique_passive_bonus += float(tech["passive_bonus"])
	gm.qi_changed.emit(gm.qi)
	return true