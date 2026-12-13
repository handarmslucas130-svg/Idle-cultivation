extends Control


@onready var bg: TextureRect = $BG
@onready var result_lbl: Label = $VBox/Result
@onready var capture_button: Button = $VBox/CaptureButton
@onready var back_button: Button = $VBox/BackButton

var _monster_icon: TextureRect

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/monster_capture_bg.jpg")
	UIHelper.apply_safe_area(self, $VBox)
	var monster_row := HBoxContainer.new()
	monster_row.alignment = BoxContainer.ALIGNMENT_CENTER
	monster_row.add_theme_constant_override("separation", 8)
	for r in ["common","uncommon","rare","epic","legendary"]:
		var ic := TextureRect.new()
		ic.custom_minimum_size = Vector2(32, 32)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture = GameManager.load_image_texture(GameManager.icon_path(r))
		monster_row.add_child(ic)
	$VBox.add_child(monster_row)
	var beast_icon := TextureRect.new()
	beast_icon.custom_minimum_size = Vector2(48, 48)
	beast_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	beast_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	beast_icon.texture = GameManager.load_image_texture(GameManager.icon_path("beast_icon"))
	$VBox.add_child(beast_icon)
	_monster_icon = TextureRect.new()
	_monster_icon.custom_minimum_size = Vector2(32, 32)
	_monster_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_monster_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	$VBox.add_child(_monster_icon)
	$VBox.move_child(_monster_icon, 1)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	capture_button.pressed.connect(_capture)
	back_button.pressed.connect(func(): ScreenStack.pop())
	capture_button.pressed.connect(func(): AudioManager.play_click())
	back_button.pressed.connect(func(): AudioManager.play_click())
	UIHelper.style_button(capture_button)
	UIHelper.style_button(back_button)
	capture_button.grab_focus()

func _capture() -> void:
	var rarity := GameManager.capture_monster()
	result_lbl.text = tr("MONSTER_CAPTURED") % rarity
	if _monster_icon:
		_monster_icon.texture = GameManager.load_image_texture(GameManager.icon_path(rarity))
	AudioManager.play_success()
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(60)

