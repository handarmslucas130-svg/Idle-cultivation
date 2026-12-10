extends Control

@onready var bg: TextureRect = $BG
@onready var result_lbl: Label = $VBox/Result
@onready var run_button: Button = $VBox/RunButton
@onready var back_button: Button = $VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/dungeon_bg.jpg")
	UIHelper.apply_safe_area(self, $VBox)
	result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_lbl.custom_minimum_size = Vector2(0, 120)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	run_button.pressed.connect(_run)
	back_button.pressed.connect(func(): ScreenStack.pop())
	run_button.pressed.connect(func(): AudioManager.play_click())
	back_button.pressed.connect(func(): AudioManager.play_click())
	_style_button(run_button)
	_style_button(back_button)
	run_button.grab_focus()

func _run() -> void:
	var loot := GameManager.run_dungeon()
	result_lbl.text = "Loot: herb %d, stone %d, essence %d, qi %.0f" % [loot["herb"], loot["stone"], loot["essence"], loot["qi"]]
	AudioManager.play_success()
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(50)
	_style_button(run_button)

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