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
		var row_data := UIHelper.build_row(
			GameManager.load_image_texture(GameManager.icon_path(id)),
			item["name"],
			"Cost: " + str(item["cost"]),
			"Buy",
			func(): _buy(id),
			GameManager.qi < float(item["cost"])
		)
		var btn: Button = row_data[1]
		btn.pressed.connect(func(): AudioManager.play_click())
		_style_button(btn)
		list_container.add_child(row_data[0])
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