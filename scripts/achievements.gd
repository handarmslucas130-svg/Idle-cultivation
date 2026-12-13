extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	title_lbl.text = "Achievements"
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
	GameManager.achievement_unlocked.connect(func(_id): _refresh())
	_refresh()

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	for id in GameManager.ACHIEVEMENTS:
		var unlocked := GameManager.unlocked_achievements.has(id)
		var prog := GameManager.achievement_progress(id)
		var row := VBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s — %s" % [id, "Unlocked" if unlocked else "Locked"]
		row.add_child(lbl)
		var bar := ProgressBar.new()
		bar.max_value = 1.0
		bar.value = prog
		row.add_child(bar)
		list_container.add_child(row)
	UIHelper.focus_first_button(list_container)