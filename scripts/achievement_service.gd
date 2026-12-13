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
		if met:
			gm.unlocked_achievements.append(id)
			gm.achievement_multiplier += 0.05
			gm.achievement_bonus += 5.0
			gm.achievement_unlocked.emit(id)