extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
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
	GameManager.resource_changed.connect(func(): _refresh()) if GameManager.has_signal("resource_changed") else Callable()
	_refresh()

func _refresh() -> void:
	title_lbl.text = tr("SCREEN_SKILL_TREE")
	for c in list_container.get_children():
		c.queue_free()
	for id in GameData.SKILL_TREE.keys():
		var data: Dictionary = GameData.SKILL_TREE[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_lbl := Label.new()
		name_lbl.text = tr("SKILL_" + id.to_upper())
		info.add_child(name_lbl)
		var desc_lbl := Label.new()
		var cost := ""
		if data.has("cost_qi"):
			cost = "Qi: %d" % int(data["cost_qi"])
		elif data.has("cost_stones"):
			cost = "Stones: %d" % int(data["cost_stones"])
		desc_lbl.text = cost
		info.add_child(desc_lbl)
		row.add_child(info)
		var btn := Button.new()
		if GameManager.has_skill(id):
			btn.text = tr("LABEL_LEARNED")
			btn.disabled = true
		else:
			btn.text = tr("BTN_UNLOCK")
			btn.pressed.connect(func(): _unlock(id))
		UIHelper.style_button(btn)
		row.add_child(btn)
		list_container.add_child(row)
	UIHelper.focus_first_button(list_container)

func _unlock(id: String) -> void:
	if GameManager.unlock_skill(id):
		AudioManager.play_success()
	else:
		AudioManager.play_error()
	_refresh()