extends Control

@onready var bg: TextureRect = $BG
@onready var list_container: VBoxContainer = $VBox/List
@onready var back_button: Button = $VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/upgrades_bg.jpg")
	back_button.pressed.connect(func(): ScreenStack.pop())
	UIHelper.apply_safe_area(self, $VBox)
	_style_button(back_button)
	back_button.grab_focus()
	GameManager.qi_changed.connect(func(_q): _refresh())
	_refresh()
	if list_container.get_child_count() > 0:
		var first := list_container.get_child(0)
		if first is Control:
			(first as Control).grab_focus()

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	for id in GameManager.UPGRADES:
		var u = GameManager.UPGRADES[id]
		var lvl = GameManager.upgrades[id]
		var cost = GameManager.upgrade_cost(id)
		var hb := HBoxContainer.new()
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(48, 48)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_name := ""
		match id:
			"click": icon_name = "up_click.png"
			"passive": icon_name = "up_passive.png"
			"sect": icon_name = "up_sect.png"
			"auto_clicker": icon_name = "up_auto.png"
			"offline_cap": icon_name = "up_offline.png"
			"tech_fireball": icon_name = "tech_fireball.jpg"
			"tech_sword_art": icon_name = "tech_sword_art.png"
		if icon_name != "":
			icon.texture = GameManager.load_image_texture("res://assets/images/" + icon_name)
		hb.add_child(icon)
		var name_lbl := Label.new()
		name_lbl.text = u["name"] + " Lv." + str(lvl) + "/" + str(u["max_level"])
		name_lbl.custom_minimum_size.x = 260
		hb.add_child(name_lbl)
		var cost_lbl := Label.new()
		cost_lbl.text = "Cost: " + str(snapped(cost, 0.01))
		cost_lbl.custom_minimum_size.x = 160
		hb.add_child(cost_lbl)
		var btn := Button.new()
		btn.text = "Buy"
		btn.disabled = not GameManager.can_upgrade(id)
		btn.pressed.connect(func(): _buy(id))
		_style_button(btn)
		hb.add_child(btn)
		list_container.add_child(hb)

func _buy(id: String) -> void:
	if GameManager.purchase_upgrade(id):
		AudioManager.play_success()
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40)
	else:
		AudioManager.play_error()
	_refresh()
func _style_button(b: Button) -> void:
	var tex := GameManager.load_image_texture("res://assets/images/button_base.jpg")
	if tex == null:
		return
	var normal := StyleBoxTexture.new()
	normal.texture = tex
	var hover := StyleBoxTexture.new()
	hover.texture = tex
	hover.modulate_color = Color(1.1, 1.1, 1.1)
	var pressed := StyleBoxTexture.new()
	pressed.texture = tex
	pressed.modulate_color = Color(0.8, 0.8, 0.8)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_constant_override("icon_max_width", 24)
