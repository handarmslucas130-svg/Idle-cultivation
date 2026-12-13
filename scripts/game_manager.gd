extends Node

signal qi_changed(qi: float)
signal realm_changed(realm_index: int, level: int)
signal upgrade_purchased(upgrade_id: String)
signal disciple_hired(disciple_id: String)
signal achievement_unlocked(achievement_id: String)
signal prestiged

const STAGES_3 := ["Initial", "Intermediate", "Final"]

const REALMS := [
	# 1. Qi Condensation: 13 niveis, sem sub-reino
	{"name": "Qi Condensation", "max_level": 13, "breakthrough_cost": 100.0, "multiplier": 2.0, "stages": []},
	{"name": "Foundation Establishment", "max_level": 3, "breakthrough_cost": 1000.0, "multiplier": 3.0, "stages": STAGES_3},
	{"name": "Core Formation", "max_level": 3, "breakthrough_cost": 10000.0, "multiplier": 5.0, "stages": STAGES_3},
	{"name": "Nascent Soul", "max_level": 3, "breakthrough_cost": 100000.0, "multiplier": 8.0, "stages": STAGES_3},
	{"name": "Divine Transformation", "max_level": 3, "breakthrough_cost": 1000000.0, "multiplier": 12.0, "stages": STAGES_3},
	{"name": "Void Refinement", "max_level": 3, "breakthrough_cost": 10000000.0, "multiplier": 20.0, "stages": STAGES_3},
	{"name": "Body Integration", "max_level": 3, "breakthrough_cost": 100000000.0, "multiplier": 35.0, "stages": STAGES_3},
	{"name": "Grand Ascension", "max_level": 3, "breakthrough_cost": 1000000000.0, "multiplier": 50.0, "stages": STAGES_3},
	# 9. Tribulation Transcendence: sem sub-reino
	{"name": "Tribulation Transcendence", "max_level": 1, "breakthrough_cost": 10000000000.0, "multiplier": 80.0, "stages": []},
	{"name": "True Immortal", "max_level": 4, "breakthrough_cost": 100000000000.0, "multiplier": 120.0, "stages": ["Initial", "Intermediate", "Final", "Peak"]},
	{"name": "Golden Immortal", "max_level": 3, "breakthrough_cost": 1000000000000.0, "multiplier": 180.0, "stages": STAGES_3},
	{"name": "Taiyi Jade Immortal", "max_level": 3, "breakthrough_cost": 10000000000000.0, "multiplier": 250.0, "stages": STAGES_3},
	{"name": "Great Luo", "max_level": 3, "breakthrough_cost": 100000000000000.0, "multiplier": 350.0, "stages": STAGES_3},
	# 14. Dao Ancestor: sem sub-reino
	{"name": "Dao Ancestor", "max_level": 1, "breakthrough_cost": 1000000000000000.0, "multiplier": 500.0, "stages": []},
]

const UPGRADES := {
	"click_power": {"name": "Click Power", "base_cost": 10.0, "cost_scale": 1.5, "max_level": 50},
	"passive_rate": {"name": "Passive Rate", "base_cost": 25.0, "cost_scale": 1.6, "max_level": 50},
	"sect_bonus": {"name": "Sect Bonus", "base_cost": 100.0, "cost_scale": 1.8, "max_level": 20},
	"auto_clicker": {"name": "Auto Clicker", "base_cost": 50.0, "cost_scale": 1.5, "max_level": 50},
	"offline_cap": {"name": "Offline Cap", "base_cost": 200.0, "cost_scale": 2.0, "max_level": 10},
	"tech_fireball": {"name": "Fireball Art", "base_cost": 150.0, "cost_scale": 1.7, "max_level": 20},
	"tech_sword_art": {"name": "Sword Art", "base_cost": 300.0, "cost_scale": 1.9, "max_level": 20},
}

const SHOP_ITEMS := {
	"sword": {"name": "Iron Sword", "cost": 50.0, "effect": "click", "value": 2.0},
	"armor": {"name": "Spirit Armor", "cost": 100.0, "effect": "passive", "value": 1.5},
	"ring": {"name": "Qi Ring", "cost": 200.0, "effect": "multiplier", "value": 1.2},
}

const TECHNIQUES := {
	"fireball": {"name": "Fireball", "cost": 100.0, "click_bonus": 1.0, "passive_bonus": 0.0},
	"sword_art": {"name": "Sword Art", "cost": 200.0, "click_bonus": 0.0, "passive_bonus": 1.0},
	"meditation": {"name": "Meditation", "cost": 300.0, "click_bonus": 0.5, "passive_bonus": 0.5},
}

const PILL_RECIPES := {
	"qi_pill": {"name": "Qi Pill", "materials": {"herb": 2, "essence": 1}, "effect": "qi", "value": 50.0},
	"breakthrough_pill": {"name": "Breakthrough Pill", "materials": {"stone": 3, "essence": 2}, "effect": "breakthrough", "value": 1.0},
}

const MONSTER_RARITIES := ["common", "uncommon", "rare", "epic", "legendary"]

const ICON_PATHS := {
	"cultivate": "res://assets/images/icon_cultivate.png",
	"level_up": "res://assets/images/icon_level_up.png",
	"breakthrough": "res://assets/images/icon_breakthrough.png",
	"prestige": "res://assets/images/icon_prestige.png",
	"tournament": "res://assets/images/icon_tournament.png",
	"ruins": "res://assets/images/icon_ruins.png",
	"shop": "res://assets/images/icon_shop.png",
	"pill": "res://assets/images/icon_pill.png",
	"library": "res://assets/images/icon_library.png",
	"dungeon": "res://assets/images/icon_dungeon.png",
	"capture": "res://assets/images/icon_capture.png",
	"settings": "res://assets/images/icon_settings.png",
	"realm_path": "res://assets/images/icon_realm_path.png",
	"sword": "res://assets/images/item_sword.png",
	"armor": "res://assets/images/item_armor.png",
	"ring": "res://assets/images/item_ring.png",
	"qi_pill": "res://assets/images/pill_qi.png",
	"breakthrough_pill": "res://assets/images/pill_breakthrough.png",
	"herb": "res://assets/images/mat_herb.png",
	"stone": "res://assets/images/mat_stone.png",
	"essence": "res://assets/images/mat_essence.png",
	"fireball": "res://assets/images/tech_fireball.jpg",
	"sword_art": "res://assets/images/tech_sword_art.png",
	"meditation": "res://assets/images/tech_meditation.png",
	"click": "res://assets/images/up_click.png",
	"click_power": "res://assets/images/up_click.png",
	"passive": "res://assets/images/up_passive.png",
	"passive_rate": "res://assets/images/up_passive.png",
	"sect": "res://assets/images/up_sect.png",
	"sect_bonus": "res://assets/images/up_sect.png",
	"auto_clicker": "res://assets/images/up_auto.png",
	"offline_cap": "res://assets/images/up_offline.png",
	"tech_fireball": "res://assets/images/tech_fireball.jpg",
	"tech_sword_art": "res://assets/images/tech_sword_art.png",
	"beast_icon": "res://assets/images/beast_icon.jpg",
	"common": "res://assets/images/monster_common.png",
	"uncommon": "res://assets/images/monster_uncommon.png",
	"rare": "res://assets/images/monster_rare.png",
	"epic": "res://assets/images/monster_epic.png",
	"legendary": "res://assets/images/monster_legendary.png",
	"first_click": "res://assets/images/ach_first_click.png",
	"qi_100": "res://assets/images/ach_qi_100.png",
	"qi_1000": "res://assets/images/ach_qi_1000.png",
	"first_disciple": "res://assets/images/ach_disciple.png",
	"first_upgrade": "res://assets/images/ach_upgrade.png",
	"ach_breakthrough": "res://assets/images/ach_breakthrough.png",
	"panel_frame": "res://assets/images/panel_frame.png",
	"progress_bar_fill": "res://assets/images/progress_bar_fill.png",
	"slot_icon": "res://assets/images/slot_icon.png",
}

func icon_path(key: String) -> String:
	return ICON_PATHS.get(key, "")

const ACHIEVEMENTS := {
	"first_click": {"name": "First Click", "qi": 1.0},
	"qi_100": {"name": "100 Qi", "qi": 100.0},
	"qi_1000": {"name": "1000 Qi", "qi": 1000.0},
	"first_disciple": {"name": "First Disciple", "disciples": 1},
	"first_upgrade": {"name": "First Upgrade", "upgrades": 1},
	"breakthrough": {"name": "Breakthrough", "realm": 1},
}

var qi: float = 0.0
var realm_index: int = 0
var level: int = 1
var click_power: float = 1.0
var passive_rate: float = 0.0
var upgrades: Dictionary = {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}
var disciples: int = 0
var prestige_multiplier: float = 1.0
var sect_multiplier: float = 1.0
var auto_click_rate: float = 0.0
var max_offline_hours: float = 8.0
var prestige_count: int = 0
var achievement_multiplier: float = 1.0
var unlocked_achievements: Array = []
var best_qi: float = 0.0
var best_realm: int = 0
var beasts: Array = []
var beast_bonus: float = 1.0
var guild_level: int = 0
var guild_bonus: float = 1.0
var memory_multiplier: float = 1.0
var cycle: int = 0
var technique_click_bonus: float = 0.0
var technique_passive_bonus: float = 0.0
var tournament_cooldown: float = 0.0
var last_offline_gain: float = 0.0
var locale: String = "en"
var current_slot: int = 0
var screen_shake_enabled: bool = true
var haptics_enabled: bool = true
var floating_text_enabled: bool = true
var reduce_motion: bool = false
var show_offline_gain: bool = true
var auto_save_enabled: bool = true
var auto_mode_enabled: bool = true
var auto_click_enabled: bool = true
var auto_upgrade_enabled: bool = true
var auto_breakthrough_enabled: bool = true
var auto_prestige_enabled: bool = false
var auto_dungeon_enabled: bool = true
var breakthrough_chance: float = 0.3

var _auto_timer: float = 0.0
var _auto_click_timer: float = 0.0
var _dungeon_timer: float = 0.0
var _ruins_timer: float = 0.0
var _capture_timer: float = 0.0

# New systems
var materials: Dictionary = {"herb": 0, "stone": 0, "essence": 0}
var pills: Dictionary = {"qi_pill": 0, "breakthrough_pill": 0}
var learned_techniques: Array = []
var captured_monsters: Array = []
var dungeon_loot: Array = []

var _passive_timer: float = 0.0

var _texture_cache: Dictionary = {}
func load_image_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _texture_cache.has(path):
		return _texture_cache[path]
	if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
		push_warning("imagem nao encontrada: " + path)
		return null
	var res := load(path)
	if res is Texture2D:
		_texture_cache[path] = res
		return res
	var img := Image.new()
	if img.load(path) == OK:
		var tex := ImageTexture.create_from_image(img)
		_texture_cache[path] = tex
		return tex
	return null

func passive_per_second() -> float:
	return (passive_rate * disciples + auto_click_rate + technique_passive_bonus) \
		* prestige_multiplier * sect_multiplier * achievement_multiplier \
		* beast_bonus * guild_bonus * memory_multiplier

func _process(delta: float) -> void:
	tournament_cooldown = max(0.0, tournament_cooldown - delta)
	_passive_timer += delta
	var ticks := int(_passive_timer)
	if ticks > 0:
		_passive_timer -= ticks
		add_qi(passive_per_second() * ticks)

	if OS.has_feature("headless") or not auto_mode_enabled:
		return
	_auto_click_timer += delta
	if auto_click_enabled and _auto_click_timer >= 1.0:
		_auto_click_timer = 0.0
		cultivate_click()
	_auto_timer += delta
	if _auto_timer >= 0.5:
		_auto_timer = 0.0
		_auto_step()
	_dungeon_timer += delta
	if auto_dungeon_enabled and _dungeon_timer >= 5.0:
		_dungeon_timer = 0.0
		run_dungeon()
	_ruins_timer += delta
	if _ruins_timer >= 10.0:
		_ruins_timer = 0.0
		if qi >= 100.0:
			explore_ruins()
	_capture_timer += delta
	if _capture_timer >= 15.0:
		_capture_timer = 0.0
		capture_monster()

func _auto_step() -> void:
	if auto_upgrade_enabled:
		# Level up and breakthrough
		var guard := 0
		while can_level_up() and guard < 10:
			level_up()
			guard += 1
		if auto_breakthrough_enabled and can_breakthrough():
			breakthrough()
		# Purchase upgrades
		for uid in UPGRADES.keys():
			var g := 0
			while can_upgrade(uid) and g < 5:
				purchase_upgrade(uid)
				g += 1
		# Hire disciples
		var hd := 0
		while hd < 3 and qi >= 50.0 * pow(1.4, disciples):
			hire_disciple()
			hd += 1
		# Guild
		if can_join_guild():
			join_guild()
		var gg := 0
		while can_upgrade_guild() and gg < 3:
			upgrade_guild()
			gg += 1
		# Techniques
		for tid in TECHNIQUES.keys():
			if not learned_techniques.has(tid):
				learn_technique(tid)
		# Shop
		for sid in SHOP_ITEMS.keys():
			var sc := 0
			while sc < 3 and qi >= float(SHOP_ITEMS[sid]["cost"]):
				buy_shop_item(sid)
				sc += 1
		# Pills craft
		for pid in PILL_RECIPES.keys():
			var pc := 0
			while pc < 3 and craft_pill(pid):
				pc += 1
		# Use qi pills
		while pills.get("qi_pill", 0) > 0:
			use_pill("qi_pill")
		# Beast capture
		var bc := 0
		while bc < 2 and can_capture_beast():
			capture_beast()
			bc += 1
	# Auto prestige
	if auto_prestige_enabled and can_prestige():
		prestige()

func add_qi(amount: float) -> void:
	qi += amount
	if qi > best_qi:
		best_qi = qi
		best_realm = realm_index
	_check_achievements()
	qi_changed.emit(qi)

func cultivate_click() -> void:
	add_qi(click_power * prestige_multiplier * sect_multiplier * achievement_multiplier * (1.0 + technique_click_bonus) * beast_bonus * guild_bonus * memory_multiplier)

func realm_stage_name() -> String:
	var stages: Array = REALMS[realm_index]["stages"]
	if stages.is_empty():
		return ""
	return str(stages[clampi(level - 1, 0, stages.size() - 1)])

func level_up_cost() -> float:
	var base := float(REALMS[realm_index]["breakthrough_cost"]) / 10.0
	if realm_index == REALMS.size() - 1:
		base *= pow(10.0, cycle)
	return base * pow(1.3, level - 1)

func can_level_up() -> bool:
	return level < REALMS[realm_index]["max_level"] and qi >= level_up_cost()

func level_up() -> bool:
	if not can_level_up():
		return false
	qi -= level_up_cost()
	level += 1
	_check_achievements()
	realm_changed.emit(realm_index, level)
	qi_changed.emit(qi)
	return true

func can_breakthrough() -> bool:
	if realm_index < REALMS.size() - 1:
		return level >= REALMS[realm_index]["max_level"] and qi >= REALMS[realm_index]["breakthrough_cost"]
	var cost: float = REALMS[realm_index]["breakthrough_cost"] * pow(10.0, cycle)
	return level >= REALMS[realm_index]["max_level"] and qi >= cost

func breakthrough() -> bool:
	if not can_breakthrough():
		return false
	var cost: float = REALMS[realm_index]["breakthrough_cost"] if realm_index < REALMS.size() - 1 else REALMS[realm_index]["breakthrough_cost"] * pow(10.0, cycle)
	qi -= cost
	if randf() > breakthrough_chance:
		# Fail: increase chance for next attempt
		breakthrough_chance = min(1.0, breakthrough_chance + 0.15)
		qi_changed.emit(qi)
		return false
	if realm_index < REALMS.size() - 1:
		realm_index += 1
		prestige_multiplier *= REALMS[realm_index - 1]["multiplier"]
	else:
		cycle += 1
		prestige_multiplier *= 1.5
	level = 1
	breakthrough_chance = 0.3
	_check_achievements()
	realm_changed.emit(realm_index, level)
	qi_changed.emit(qi)
	return true

func upgrade_cost(upgrade_id: String) -> float:
	var u = UPGRADES[upgrade_id]
	var lvl = upgrades[upgrade_id]
	return u["base_cost"] * pow(u["cost_scale"], lvl)

func can_upgrade(upgrade_id: String) -> bool:
	var u = UPGRADES[upgrade_id]
	if upgrades[upgrade_id] >= u["max_level"]:
		return false
	return qi >= upgrade_cost(upgrade_id)

func purchase_upgrade(upgrade_id: String) -> bool:
	if not can_upgrade(upgrade_id):
		return false
	qi -= upgrade_cost(upgrade_id)
	upgrades[upgrade_id] += 1
	_apply_upgrade(upgrade_id)
	_check_achievements()
	upgrade_purchased.emit(upgrade_id)
	qi_changed.emit(qi)
	return true

func _apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"click_power":
			click_power = 1.0 + upgrades["click_power"] * 0.5
		"passive_rate":
			passive_rate = upgrades["passive_rate"] * 0.5
		"sect_bonus":
			sect_multiplier = 1.0 + upgrades["sect_bonus"] * 0.2
		"auto_clicker":
			auto_click_rate = upgrades["auto_clicker"] * 1.0
		"offline_cap":
			max_offline_hours = 8.0 + upgrades["offline_cap"] * 2.0
		"tech_fireball":
			technique_click_bonus = upgrades["tech_fireball"] * 0.3
		"tech_sword_art":
			technique_passive_bonus = upgrades["tech_sword_art"] * 0.2

func capture_beast() -> bool:
	var cost := 200.0 * pow(1.5, beasts.size())
	if qi < cost:
		return false
	qi -= cost
	beasts.append("beast")
	beast_bonus *= 1.1
	qi_changed.emit(qi)
	return true

func can_capture_beast() -> bool:
	var cost := 200.0 * pow(1.5, beasts.size())
	return qi >= cost

func tournament_preview() -> Dictionary:
	if tournament_cooldown > 0.0:
		return {"ok": false, "reason": "cooldown", "seconds": tournament_cooldown}
	if qi < 1000.0:
		return {"ok": false, "reason": "qi", "cost": 1000.0}
	return {"ok": true, "reward": 500.0}

func tournament() -> bool:
	var preview := tournament_preview()
	if not preview["ok"]:
		return false
	qi += float(preview["reward"])
	tournament_cooldown = 60.0
	qi_changed.emit(qi)
	return true

func join_guild() -> bool:
	if guild_level > 0:
		return false
	if qi < 500.0:
		return false
	qi -= 500.0
	guild_level = 1
	guild_bonus = 1.1
	qi_changed.emit(qi)
	return true

func can_join_guild() -> bool:
	return guild_level == 0 and qi >= 500.0

func upgrade_guild() -> bool:
	if guild_level <= 0:
		return false
	var cost: float = 1000.0 * pow(1.5, guild_level)
	if qi < cost:
		return false
	qi -= cost
	guild_level += 1
	guild_bonus += 0.1
	qi_changed.emit(qi)
	return true

func can_upgrade_guild() -> bool:
	if guild_level <= 0:
		return false
	var cost: float = 1000.0 * pow(1.5, guild_level)
	return qi >= cost

func ruins_preview(roll: float) -> Dictionary:
	if qi < 100.0:
		return {"ok": false, "reason": "qi", "cost": 100.0}
	if roll < 0.4:
		return {"ok": true, "outcome": "qi", "reward": 300.0, "text": "Ruins: +300 Qi"}
	if roll < 0.7:
		return {"ok": true, "outcome": "beast", "reward": 0.0, "text": "Ruins: ruin beast, passive x1.05"}
	return {"ok": true, "outcome": "tech", "reward": 0.0, "text": "Ruins: Fireball tech +1"}

func explore_ruins(roll: float = -1.0) -> bool:
	var chance := randf() if roll < 0.0 else roll
	var preview := ruins_preview(chance)
	if not preview["ok"]:
		return false
	qi -= 100.0
	match String(preview["outcome"]):
		"qi":
			qi += 300.0
		"beast":
			beasts.append("ruin_beast")
			beast_bonus *= 1.05
		"tech":
			upgrades["tech_fireball"] += 1
			_apply_upgrade("tech_fireball")
	qi_changed.emit(qi)
	return true

func hire_disciple() -> void:
	var cost := 50.0 * pow(1.4, disciples)
	if qi >= cost:
		qi -= cost
		disciples += 1
		_check_achievements()
		disciple_hired.emit("disciple")
		qi_changed.emit(qi)

func _check_achievements() -> void:
	for id in ACHIEVEMENTS:
		if id in unlocked_achievements:
			continue
		var a = ACHIEVEMENTS[id]
		var met := false
		if a.has("qi") and qi >= a["qi"]:
			met = true
		if a.has("disciples") and disciples >= a["disciples"]:
			met = true
		if a.has("upgrades"):
			var total := 0
			for k in upgrades:
				total += upgrades[k]
			if total >= a["upgrades"]:
				met = true
		if a.has("realm") and realm_index >= a["realm"]:
			met = true
		if met:
			unlocked_achievements.append(id)
			achievement_multiplier += 0.05
			achievement_unlocked.emit(id)

func can_prestige() -> bool:
	if realm_index < REALMS.size() - 1:
		return false
	return level >= REALMS[realm_index]["max_level"]

func prestige() -> bool:
	if not can_prestige():
		return false
	prestige_count += 1
	prestige_multiplier *= 2.0
	memory_multiplier += 0.25
	qi = 0.0
	realm_index = 0
	level = 1
	click_power = 1.0
	passive_rate = 0.0
	auto_click_rate = 0.0
	disciples = 0
	upgrades = {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}
	sect_multiplier = 1.0
	max_offline_hours = 8.0
	beasts = []
	beast_bonus = 1.0
	guild_level = 0
	guild_bonus = 1.0
	learned_techniques = []
	technique_click_bonus = 0.0
	technique_passive_bonus = 0.0
	_passive_timer = 0.0
	_check_achievements()
	prestiged.emit()
	qi_changed.emit(qi)
	realm_changed.emit(realm_index, level)
	return true

func capture_state() -> Dictionary:
	return {
		"version": 2,
		"qi": qi,
		"realm_index": realm_index,
		"level": level,
		"click_power": click_power,
		"passive_rate": passive_rate,
		"upgrades": upgrades.duplicate(),
		"disciples": disciples,
		"prestige_multiplier": prestige_multiplier,
		"sect_multiplier": sect_multiplier,
		"auto_click_rate": auto_click_rate,
		"max_offline_hours": max_offline_hours,
		"prestige_count": prestige_count,
		"achievement_multiplier": achievement_multiplier,
		"unlocked_achievements": unlocked_achievements.duplicate(),
		"best_qi": best_qi,
		"best_realm": best_realm,
		"beasts": beasts.duplicate(),
		"beast_bonus": beast_bonus,
		"guild_level": guild_level,
		"guild_bonus": guild_bonus,
		"memory_multiplier": memory_multiplier,
		"cycle": cycle,
		"technique_click_bonus": technique_click_bonus,
		"technique_passive_bonus": technique_passive_bonus,
		"tournament_cooldown": tournament_cooldown,
		"locale": locale,
		"current_slot": current_slot,
		"screen_shake_enabled": screen_shake_enabled,
		"haptics_enabled": haptics_enabled,
		"floating_text_enabled": floating_text_enabled,
		"reduce_motion": reduce_motion,
		"show_offline_gain": show_offline_gain,
		"auto_save_enabled": auto_save_enabled,
		"auto_mode_enabled": auto_mode_enabled,
		"auto_click_enabled": auto_click_enabled,
		"auto_upgrade_enabled": auto_upgrade_enabled,
		"auto_breakthrough_enabled": auto_breakthrough_enabled,
		"auto_prestige_enabled": auto_prestige_enabled,
		"auto_dungeon_enabled": auto_dungeon_enabled,
		"breakthrough_chance": breakthrough_chance,
		"materials": materials.duplicate(),
		"pills": pills.duplicate(),
		"learned_techniques": learned_techniques.duplicate(),
		"captured_monsters": captured_monsters.duplicate(),
		"dungeon_loot": dungeon_loot.duplicate(),
		"last_save_time": Time.get_unix_time_from_system(),
	}

func apply_state(data: Dictionary) -> void:
	qi = float(data.get("qi", 0.0))
	# Save antigo pode ter reino ou nivel fora da tabela nova. Limita para nao quebrar a tela.
	realm_index = clampi(int(data.get("realm_index", 0)), 0, REALMS.size() - 1)
	level = clampi(int(data.get("level", 1)), 1, int(REALMS[realm_index]["max_level"]))
	click_power = float(data.get("click_power", 1.0))
	passive_rate = float(data.get("passive_rate", 0.0))
	upgrades = data.get("upgrades", {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}).duplicate()
	disciples = int(data.get("disciples", 0))
	prestige_multiplier = float(data.get("prestige_multiplier", 1.0))
	sect_multiplier = float(data.get("sect_multiplier", 1.0))
	auto_click_rate = float(data.get("auto_click_rate", 0.0))
	max_offline_hours = float(data.get("max_offline_hours", 8.0))
	prestige_count = int(data.get("prestige_count", 0))
	achievement_multiplier = float(data.get("achievement_multiplier", 1.0))
	unlocked_achievements = data.get("unlocked_achievements", []).duplicate()
	best_qi = float(data.get("best_qi", 0.0))
	best_realm = int(data.get("best_realm", 0))
	beasts = data.get("beasts", []).duplicate()
	beast_bonus = float(data.get("beast_bonus", 1.0))
	guild_level = int(data.get("guild_level", 0))
	guild_bonus = float(data.get("guild_bonus", 1.0))
	memory_multiplier = float(data.get("memory_multiplier", 1.0))
	cycle = int(data.get("cycle", 0))
	technique_click_bonus = float(data.get("technique_click_bonus", 0.0))
	technique_passive_bonus = float(data.get("technique_passive_bonus", 0.0))
	tournament_cooldown = float(data.get("tournament_cooldown", 0.0))
	locale = str(data.get("locale", "en"))
	current_slot = int(data.get("current_slot", 0))
	screen_shake_enabled = bool(data.get("screen_shake_enabled", true))
	haptics_enabled = bool(data.get("haptics_enabled", true))
	floating_text_enabled = bool(data.get("floating_text_enabled", true))
	reduce_motion = bool(data.get("reduce_motion", false))
	show_offline_gain = bool(data.get("show_offline_gain", true))
	auto_save_enabled = bool(data.get("auto_save_enabled", true))
	auto_mode_enabled = bool(data.get("auto_mode_enabled", true))
	auto_click_enabled = bool(data.get("auto_click_enabled", true))
	auto_upgrade_enabled = bool(data.get("auto_upgrade_enabled", true))
	auto_breakthrough_enabled = bool(data.get("auto_breakthrough_enabled", true))
	auto_prestige_enabled = bool(data.get("auto_prestige_enabled", false))
	auto_dungeon_enabled = bool(data.get("auto_dungeon_enabled", true))
	breakthrough_chance = float(data.get("breakthrough_chance", 0.3))
	materials = data.get("materials", {"herb": 0, "stone": 0, "essence": 0}).duplicate()
	pills = data.get("pills", {"qi_pill": 0, "breakthrough_pill": 0}).duplicate()
	learned_techniques = data.get("learned_techniques", []).duplicate()
	captured_monsters = data.get("captured_monsters", []).duplicate()
	dungeon_loot = data.get("dungeon_loot", []).duplicate()
	qi_changed.emit(qi)
	realm_changed.emit(realm_index, level)
func buy_shop_item(id: String) -> bool:
	if not SHOP_ITEMS.has(id):
		return false
	var item: Dictionary = SHOP_ITEMS[id]
	if qi < float(item["cost"]):
		return false
	qi -= float(item["cost"])
	match str(item["effect"]):
		"click":
			click_power += float(item["value"])
		"passive":
			passive_rate += float(item["value"])
		"multiplier":
			sect_multiplier *= float(item["value"])
		"breakthrough_chance":
			breakthrough_chance = min(1.0, breakthrough_chance + float(item["value"]))
	qi_changed.emit(qi)
	return true

func craft_pill(id: String) -> bool:
	if not PILL_RECIPES.has(id):
		return false
	var recipe: Dictionary = PILL_RECIPES[id]
	var mats: Dictionary = recipe["materials"]
	for m in mats:
		if materials.get(m, 0) < int(mats[m]):
			return false
	for m in mats:
		materials[m] -= int(mats[m])
	pills[id] = pills.get(id, 0) + 1
	return true

func use_pill(id: String) -> bool:
	if pills.get(id, 0) <= 0:
		return false
	pills[id] -= 1
	var recipe: Dictionary = PILL_RECIPES[id]
	match str(recipe["effect"]):
		"qi":
			add_qi(float(recipe["value"]))
		"breakthrough":
			breakthrough_chance = min(1.0, breakthrough_chance + 0.2)
	qi_changed.emit(qi)
	return true

func use_item_for_breakthrough(item: String) -> bool:
	match item:
		"stone":
			if materials.get("stone", 0) <= 0:
				return false
			materials["stone"] -= 1
			breakthrough_chance = min(1.0, breakthrough_chance + 0.08)
		"essence":
			if materials.get("essence", 0) <= 0:
				return false
			materials["essence"] -= 1
			breakthrough_chance = min(1.0, breakthrough_chance + 0.12)
		"herb":
			if materials.get("herb", 0) <= 0:
				return false
			materials["herb"] -= 1
			breakthrough_chance = min(1.0, breakthrough_chance + 0.04)
		_:
			return false
	qi_changed.emit(qi)
	return true

func learn_technique(id: String) -> bool:
	if not TECHNIQUES.has(id):
		return false
	if learned_techniques.has(id):
		return false
	var tech: Dictionary = TECHNIQUES[id]
	if qi < float(tech["cost"]):
		return false
	qi -= float(tech["cost"])
	learned_techniques.append(id)
	technique_click_bonus += float(tech["click_bonus"])
	technique_passive_bonus += float(tech["passive_bonus"])
	qi_changed.emit(qi)
	return true

func run_dungeon() -> Dictionary:
	# returns loot dict
	var loot := {"herb": 0, "stone": 0, "essence": 0, "qi": 0.0}
	var r := randf()
	if r < 0.4:
		loot["herb"] = randi_range(1, 3)
	elif r < 0.7:
		loot["stone"] = randi_range(1, 2)
	elif r < 0.9:
		loot["essence"] = 1
	else:
		loot["qi"] = 100.0
	materials["herb"] += loot["herb"]
	materials["stone"] += loot["stone"]
	materials["essence"] += loot["essence"]
	if loot["qi"] > 0.0:
		add_qi(loot["qi"])
	dungeon_loot.append(loot)
	qi_changed.emit(qi)
	return loot

func capture_monster() -> String:
	var r := randf()
	var rarity := "common"
	if r > 0.95:
		rarity = "legendary"
	elif r > 0.85:
		rarity = "epic"
	elif r > 0.65:
		rarity = "rare"
	elif r > 0.4:
		rarity = "uncommon"
	captured_monsters.append(rarity)
	# bonus based on rarity
	var bonus := 1.0
	match rarity:
		"uncommon": bonus = 1.1
		"rare": bonus = 1.25
		"epic": bonus = 1.5
		"legendary": bonus = 2.0
	sect_multiplier *= bonus
	return rarity
