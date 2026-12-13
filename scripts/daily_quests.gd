extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	title_lbl.text = "Daily Quests"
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
	for q in GameManager.quest_defs():
		var id := String(q["id"])
		var prog := GameManager.quest_progress_value(id)
		var tgt := int(q["target"])
		var done := GameManager.quest_is_complete(id)
		var claimed := GameManager.quest_claimed.has(id)
		var row := VBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s: %d/%d" % [String(q["type"]), prog, tgt]
		row.add_child(lbl)
		var btn := Button.new()
		if claimed:
			btn.text = "Claimed"
			btn.disabled = true
		elif done:
			btn.text = "Claim"
			btn.pressed.connect(func():
				AudioManager.play_click()
				if GameManager.quest_claim(id):
					AudioManager.play_success()
				_refresh())
		else:
			btn.text = "In progress"
			btn.disabled = true
		UIHelper.style_button(btn)
		row.add_child(btn)
		list_container.add_child(row)
	UIHelper.focus_first_button(list_container)