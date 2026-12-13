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
	UIHelper.style_button(run_button)
	UIHelper.style_button(back_button)
	run_button.grab_focus()

func _run() -> void:
	var loot := GameManager.run_dungeon()
	result_lbl.text = "Loot: herb %d, stone %d, essence %d, qi %.0f" % [loot["herb"], loot["stone"], loot["essence"], loot["qi"]]
	AudioManager.play_success()
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(50)
	UIHelper.style_button(run_button)

