extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var stones_lbl: Label = $Scroll/VBox/Stones
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	title_lbl.text = tr("SCREEN_SPIRITUAL_STONES")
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
	stones_lbl.text = tr("LABEL_SPIRITUAL_STONES") % GameManager.spiritual_stones
	for c in list_container.get_children():
		c.queue_free()
	var row_data := UIHelper.build_row(
		GameManager.load_image_texture(GameManager.icon_path("spiritual_stone")),
		tr("BTN_CONVERT_QI"),
		tr("COST_STONE_GAIN_QI"),
		tr("BTN_SPEND"),
		func(): _spend(),
		GameManager.spiritual_stones < 1
	)
	var btn: Button = row_data[1]
	btn.pressed.connect(func(): AudioManager.play_click())
	UIHelper.style_button(btn)
	list_container.add_child(row_data[0])
	UIHelper.focus_first_button(list_container)

func _spend() -> void:
	if GameManager.spend_spiritual_stones(1):
		GameManager.add_qi(100.0)
		AudioManager.play_success()
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40)
	else:
		AudioManager.play_error()
	_refresh()