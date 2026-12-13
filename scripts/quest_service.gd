extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func _day() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

func _ensure_today() -> void:
	if gm.quest_day != _day():
		gm.quest_day = _day()
		gm.quest_progress = {}
		gm.quest_claimed = []

func quest_defs() -> Array:
	_ensure_today()
	var defs: Array = []
	var types: Array = ["earn_qi", "clicks", "disciples"]
	for i in 3:
		var t: String = types[i % types.size()]
		var target: int = 0
		match t:
			"earn_qi":
				target = 500 + i * 250
			"clicks":
				target = 20 + i * 10
			"disciples":
				target = 1 + i
		defs.append({
			"id": "q%d_%s" % [i, t],
			"type": t,
			"target": target,
			"reward_qi": 200.0 + i * 100.0,
			"reward_stones": 1 + i,
		})
	return defs

func progress(id: String) -> int:
	_ensure_today()
	return int(gm.quest_progress.get(id, 0))

func add_progress(type: String, amount: int) -> void:
	_ensure_today()
	for q in quest_defs():
		if String(q["type"]) == type and not gm.quest_claimed.has(q["id"]):
			var cur := int(gm.quest_progress.get(q["id"], 0)) + amount
			var tgt := int(q["target"])
			if cur > tgt:
				cur = tgt
			gm.quest_progress[q["id"]] = cur

func is_complete(id: String) -> bool:
	_ensure_today()
	for q in quest_defs():
		if String(q["id"]) == id:
			return int(gm.quest_progress.get(id, 0)) >= int(q["target"])
	return false

func claim(id: String) -> bool:
	_ensure_today()
	if gm.quest_claimed.has(id):
		return false
	if not is_complete(id):
		return false
	for q in quest_defs():
		if String(q["id"]) == id:
			gm.add_qi(float(q["reward_qi"]))
			gm.add_spiritual_stones(int(q["reward_stones"]))
			gm.quest_claimed.append(id)
			return true
	return false

func all_claimed() -> bool:
	_ensure_today()
	return gm.quest_claimed.size() >= quest_defs().size()