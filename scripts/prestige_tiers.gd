extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var points_lbl: Label = $Scroll/VBox/Points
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
	_refresh()

func _refresh() -> void:
	title_lbl.text = tr("SCREEN_PRESTIGE_TIERS")
	points_lbl.text = tr("LABEL_ASCENSION_POINTS") % GameManager.ascension_points
	for c in list_container.get_children():
		c.queue_free()
	for id in GameData.PRESTIGE_TIERS.keys():
		var data: Dictionary = GameData.PRESTIGE_TIERS[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_lbl := Label.new()
		name_lbl.text = tr("TIER_" + id.to_upper())
		info.add_child(name_lbl)
		var desc_lbl := Label.new()
		desc_lbl.text = "Cost: %d  (owned: %d)" % [int(data["cost"]), GameManager.has_prestige_tier(id)]
		info.add_child(desc_lbl)
		row.add_child(info)
		var btn := Button.new()
		btn.text = tr("BTN_BUY")
		btn.disabled = GameManager.ascension_points < int(data["cost"])
		btn.pressed.connect(func(): _buy(id))
		UIHelper.style_button(btn)
		row.add_child(btn)
		list_container.add_child(row)
	UIHelper.focus_first_button(list_container)

func _buy(id: String) -> void:
	if GameManager.buy_prestige_tier(id):
		AudioManager.play_success()
	else:
		AudioManager.play_error()
	_refresh()