extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	title_lbl.text = tr("SCREEN_MASTERY")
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
	var realm_m := 1.0 + 0.05 * float(GameManager.max_realm_reached)
	var row1 := Label.new()
	row1.text = tr("LABEL_REALM_MASTERY") % [GameManager.max_realm_reached, realm_m]
	list_container.add_child(row1)
	var bt_m := 1.0 + 0.05 * float(GameManager.breakthrough_mastery)
	var row2 := Label.new()
	row2.text = tr("LABEL_BREAKTHROUGH_MASTERY") % [GameManager.breakthrough_mastery, bt_m]
	list_container.add_child(row2)
	var pr_m := 1.0 + 0.05 * float(GameManager.prestige_count)
	var row3 := Label.new()
	row3.text = tr("LABEL_PRESTIGE_MASTERY") % [GameManager.prestige_count, pr_m]
	list_container.add_child(row3)