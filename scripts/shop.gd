extends Control

@onready var bg: TextureRect = $BG
@onready var list_container: VBoxContainer = $VBox/List
@onready var back_button: Button = $VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/shop_bg.jpg")
	UIHelper.apply_safe_area(self, $VBox)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	back_button.pressed.connect(func(): ScreenStack.pop())
	_style_button(back_button)
	back_button.pressed.connect(func(): AudioManager.play_click())
	back_button.grab_focus()
	GameManager.qi_changed.connect(func(_q): _refresh())
	_refresh()

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	for id in GameManager.SHOP_ITEMS:
		var item = GameManager.SHOP_ITEMS[id]
		var hb := HBoxContainer.new()
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(48, 48)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_path: String = "res://assets/images/item_" + id + ".png"
		if id == "ring":
			icon_path = "res://assets/images/item_ring.png"
		icon.texture = GameManager.load_image_texture(icon_path)
		hb.add_child(icon)
		var name_lbl := Label.new()
		name_lbl.text = item["name"]
		name_lbl.custom_minimum_size.x = 200
		hb.add_child(name_lbl)
		var cost_lbl := Label.new()
		cost_lbl.text = "Cost: " + str(item["cost"])
		cost_lbl.custom_minimum_size.x = 120
		hb.add_child(cost_lbl)
		var btn := Button.new()
		btn.text = "Buy"
		btn.disabled = GameManager.qi < float(item["cost"])
		btn.pressed.connect(func(): _buy(id))
		_style_button(btn)
		btn.pressed.connect(func(): AudioManager.play_click())
		hb.add_child(btn)
		list_container.add_child(hb)
	if list_container.get_child_count() > 0:
		var first := list_container.get_child(0)
		if first is Control:
			(first as Control).grab_focus()

func _buy(id: String) -> void:
	if GameManager.buy_shop_item(id):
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