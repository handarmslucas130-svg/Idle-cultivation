extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func tournament_preview() -> Dictionary:
	if gm.tournament_cooldown > 0.0:
		return {"ok": false, "reason": "cooldown", "seconds": gm.tournament_cooldown}
	if gm.qi < 1000.0:
		return {"ok": false, "reason": "qi", "cost": 1000.0}
	return {"ok": true, "reward": 500.0}

func tournament() -> bool:
	var preview := tournament_preview()
	if not preview["ok"]:
		return false
	gm.qi += float(preview["reward"])
	gm.tournament_cooldown = 60.0
	gm.add_spiritual_stones(1)
	gm.qi_changed.emit(gm.qi)
	return true

func ruins_preview(roll: float) -> Dictionary:
	if gm.qi < 100.0:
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
	gm.qi -= 100.0
	match String(preview["outcome"]):
		"qi":
			gm.qi += 300.0
		"beast":
			gm.beasts.append("ruin_beast")
			gm.beast_bonus *= 1.05
		"tech":
			gm.upgrades["tech_fireball"] += 1
			gm._apply_upgrade("tech_fireball")
	gm.add_spiritual_stones(1)
	gm.qi_changed.emit(gm.qi)
	return true

func run_dungeon() -> Dictionary:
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
	gm.materials["herb"] += int(round(float(loot["herb"]) * gm.herb_gain_multiplier()))
	gm.materials["stone"] += loot["stone"]
	gm.materials["essence"] += loot["essence"]
	if loot["qi"] > 0.0:
		gm.add_qi(loot["qi"])
	gm.add_spiritual_stones(1)
	gm.dungeon_loot.append(loot)
	gm.qi_changed.emit(gm.qi)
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
	gm.captured_monsters.append(rarity)
	var bonus := 1.0
	match rarity:
		"uncommon": bonus = 1.1
		"rare": bonus = 1.25
		"epic": bonus = 1.5
		"legendary": bonus = 2.0
	gm.sect_multiplier *= bonus
	return rarity