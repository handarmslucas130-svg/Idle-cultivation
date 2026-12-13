extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func craft(id: String) -> bool:
	if not gm.EQUIPMENT.has(id):
		return false
	var def: Dictionary = gm.EQUIPMENT[id]
	var cost_qi := float(def.get("cost_qi", 0.0))
	var cost_stones := int(def.get("cost_stones", 0))
	if gm.qi < cost_qi:
		return false
	if gm.spiritual_stones < cost_stones:
		return false
	gm.qi -= cost_qi
	gm.spiritual_stones -= cost_stones
	gm.crafted_equipment[id] = int(gm.crafted_equipment.get(id, 0)) + 1
	gm.qi_changed.emit(gm.qi)
	return true

func can_craft(id: String) -> bool:
	if not gm.EQUIPMENT.has(id):
		return false
	var def: Dictionary = gm.EQUIPMENT[id]
	return gm.qi >= float(def.get("cost_qi", 0.0)) and gm.spiritual_stones >= int(def.get("cost_stones", 0))

func equip(id: String) -> bool:
	if not gm.EQUIPMENT.has(id):
		return false
	if int(gm.crafted_equipment.get(id, 0)) <= 0:
		return false
	var def: Dictionary = gm.EQUIPMENT[id]
	var slot: String = String(def.get("slot", ""))
	# unequip current in slot
	if gm.equipped.has(slot) and String(gm.equipped[slot]) != "":
		_unequip_slot(slot)
	gm.crafted_equipment[id] = int(gm.crafted_equipment[id]) - 1
	gm.equipped[slot] = id
	_apply_effect(id, true)
	return true

func unequip(slot: String) -> bool:
	if not gm.equipped.has(slot):
		return false
	var id: String = String(gm.equipped.get(slot, ""))
	if id == "":
		return false
	_unequip_slot(slot)
	return true

func _unequip_slot(slot: String) -> void:
	var id: String = String(gm.equipped.get(slot, ""))
	if id != "":
		_apply_effect(id, false)
		gm.crafted_equipment[id] = int(gm.crafted_equipment.get(id, 0)) + 1
	gm.equipped[slot] = ""

func _apply_effect(id: String, apply: bool) -> void:
	var def: Dictionary = gm.EQUIPMENT[id]
	var effect: String = String(def.get("effect", ""))
	var value: float = float(def.get("value", 0.0))
	var sign := 1.0 if apply else -1.0
	match effect:
		"click":
			gm.click_power += sign * value
		"passive":
			gm.passive_rate += sign * value
		"multiplier":
			if apply:
				gm.sect_multiplier *= value
			else:
				if value != 0.0:
					gm.sect_multiplier /= value
		"disciple":
			gm.auto_click_rate += sign * value
	gm.qi_changed.emit(gm.qi)

func equipped_in(slot: String) -> String:
	return String(gm.equipped.get(slot, ""))

func crafted_count(id: String) -> int:
	return int(gm.crafted_equipment.get(id, 0))