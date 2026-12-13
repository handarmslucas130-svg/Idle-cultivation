extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	title_lbl.text = "Equipment"
	UIHelper.apply_safe_area(self, $Scroll)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	back_button.pressed.connect(func():
		AudioManager.play_click()
		ScreenStack.pop())
	UIHelper.style_button(back_button)
	back_button.grab_focus()
	GameManager.qi_changed.connect(func(_q): _refresh())
	_refresh()

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	for id in GameManager.EQUIPMENT:
		var def: Dictionary = GameManager.EQUIPMENT[id]
		var row := VBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s (slot: %s)" % [String(def["name"]), String(def["slot"])]
		row.add_child(lbl)
		var info := Label.new()
		info.text = "Cost: %d Qi + %d stones | owned: %d" % [int(def["cost_qi"]), int(def["cost_stones"]), GameManager.equipment_crafted_count(id)]
		row.add_child(info)
		var btn_row := HBoxContainer.new()
		var craft_btn := Button.new()
		craft_btn.text = "Craft"
		craft_btn.disabled = not GameManager.equipment_can_craft(id)
		craft_btn.pressed.connect(func():
			AudioManager.play_click()
			if GameManager.equipment_craft(id):
				AudioManager.play_success()
			else:
				AudioManager.play_error()
			_refresh())
		UIHelper.style_button(craft_btn)
		btn_row.add_child(craft_btn)
		var equip_btn := Button.new()
		equip_btn.text = "Equip"
		equip_btn.disabled = GameManager.equipment_crafted_count(id) <= 0
		equip_btn.pressed.connect(func():
			AudioManager.play_click()
			if GameManager.equipment_equip(id):
				AudioManager.play_success()
			else:
				AudioManager.play_error()
			_refresh())
		UIHelper.style_button(equip_btn)
		btn_row.add_child(equip_btn)
		row.add_child(btn_row)
		list_container.add_child(row)
	# equipped summary
	var eq_lbl := Label.new()
	var parts: Array = []
	for slot in ["weapon", "armor", "ring", "amulet"]:
		var eid: String = GameManager.equipment_equipped_in(slot)
		parts.append("%s: %s" % [slot, eid if eid != "" else "empty"])
	eq_lbl.text = "Equipped — " + ", ".join(parts)
	list_container.add_child(eq_lbl)
	# unequip buttons
	for slot in ["weapon", "armor", "ring", "amulet"]:
		if GameManager.equipment_equipped_in(slot) != "":
			var ub := Button.new()
			ub.text = "Unequip " + slot
			ub.pressed.connect(func(s = slot):
				AudioManager.play_click()
				if GameManager.equipment_unequip(s):
					AudioManager.play_success()
				_refresh())
			UIHelper.style_button(ub)
			list_container.add_child(ub)
	UIHelper.focus_first_button(list_container)