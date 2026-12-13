extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	title_lbl.text = tr("SCREEN_STATS")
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
	var rows := [
		[tr("STAT_TOTAL_CLICKS"), str(GameManager.total_clicks)],
		[tr("STAT_TOTAL_QI"), String.num_scientific(GameManager.total_qi_earned) if GameManager.total_qi_earned >= 1000000.0 else str(snapped(GameManager.total_qi_earned, 0.01))],
		[tr("STAT_MAX_REALM"), str(GameManager.max_realm_reached + 1) + " / " + str(GameManager.REALMS.size())],
		[tr("STAT_PRESTIGE"), str(GameManager.prestige_count)],
		[tr("STAT_ACHIEVEMENTS"), str(GameManager.unlocked_achievements.size()) + " / " + str(GameManager.ACHIEVEMENTS.size())],
		[tr("STAT_STONES"), str(GameManager.spiritual_stones)],
		[tr("STAT_BEST_QI"), String.num_scientific(GameManager.best_qi) if GameManager.best_qi >= 1000000.0 else str(snapped(GameManager.best_qi, 0.01))],
	]
	for pair in rows:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var lbl := Label.new()
		lbl.text = pair[0]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var val := Label.new()
		val.text = pair[1]
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(val)
		list_container.add_child(row)