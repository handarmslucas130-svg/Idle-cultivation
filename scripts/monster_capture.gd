extends Control

@onready var bg: TextureRect = $BG
@onready var result_lbl: Label = $VBox/Result
@onready var capture_button: Button = $VBox/CaptureButton
@onready var back_button: Button = $VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/monster_capture_bg.jpg")
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	capture_button.pressed.connect(_capture)
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	capture_button.pressed.connect(func(): AudioManager.play_click())
	back_button.pressed.connect(func(): AudioManager.play_click())
	_style_button(capture_button)
	_style_button(back_button)
	capture_button.grab_focus()

func _capture() -> void:
	var rarity := GameManager.capture_monster()
	result_lbl.text = "Captured: " + rarity
	AudioManager.play_success()
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(60)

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