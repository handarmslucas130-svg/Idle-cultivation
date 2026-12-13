extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func check_achievements() -> void:
	for id in gm.ACHIEVEMENTS:
		if id in gm.unlocked_achievements:
			continue
		var a = gm.ACHIEVEMENTS[id]
		var met := false
		if a.has("qi") and gm.qi >= a["qi"]:
			met = true
		if a.has("disciples") and gm.disciples >= a["disciples"]:
			met = true
		if a.has("upgrades"):
			var total := 0
			for k in gm.upgrades:
				total += gm.upgrades[k]
			if total >= a["upgrades"]:
				met = true
		if a.has("realm") and gm.realm_index >= a["realm"]:
			met = true
		if a.has("equipment"):
			var total_eq := 0
			for k in gm.crafted_equipment:
				total_eq += int(gm.crafted_equipment[k])
			for k in gm.equipped:
				if String(gm.equipped[k]) != "":
					total_eq += 1
			if total_eq >= int(a["equipment"]):
				met = true
		if a.has("beasts") and gm.beasts.size() >= int(a["beasts"]):
			met = true
		if a.has("quests") and gm.quest_claimed.size() >= int(a["quests"]):
			met = true
		if a.has("stones") and gm.spiritual_stones >= int(a["stones"]):
			met = true
		if met:
			gm.unlocked_achievements.append(id)
			gm.achievement_multiplier += 0.05
			gm.achievement_bonus += 5.0
			if a.has("reward_qi"):
				gm.add_qi(float(a["reward_qi"]))
			if a.has("reward_stones"):
				gm.add_spiritual_stones(int(a["reward_stones"]))
			if a.has("reward_mult"):
				gm.achievement_multiplier += float(a["reward_mult"])
			if a.has("reward_bonus"):
				gm.achievement_bonus += float(a["reward_bonus"])
			gm.achievement_unlocked.emit(id)

func achievement_progress(id: String) -> float:
	if not gm.ACHIEVEMENTS.has(id):
		return 0.0
	if id in gm.unlocked_achievements:
		return 1.0
	var a = gm.ACHIEVEMENTS[id]
	if a.has("qi"):
		return clampf(gm.qi / float(a["qi"]), 0.0, 1.0)
	if a.has("disciples"):
		return clampf(float(gm.disciples) / float(a["disciples"]), 0.0, 1.0)
	if a.has("upgrades"):
		var total := 0
		for k in gm.upgrades:
			total += gm.upgrades[k]
		return clampf(float(total) / float(a["upgrades"]), 0.0, 1.0)
	if a.has("realm"):
		return clampf(float(gm.realm_index) / float(a["realm"]), 0.0, 1.0)
	if a.has("equipment"):
		var total_eq := 0
		for k in gm.crafted_equipment:
			total_eq += int(gm.crafted_equipment[k])
		for k in gm.equipped:
			if String(gm.equipped[k]) != "":
				total_eq += 1
		return clampf(float(total_eq) / float(a["equipment"]), 0.0, 1.0)
	if a.has("beasts"):
		return clampf(float(gm.beasts.size()) / float(a["beasts"]), 0.0, 1.0)
	if a.has("quests"):
		return clampf(float(gm.quest_claimed.size()) / float(a["quests"]), 0.0, 1.0)
	if a.has("stones"):
		return clampf(float(gm.spiritual_stones) / float(a["stones"]), 0.0, 1.0)
	return 0.0