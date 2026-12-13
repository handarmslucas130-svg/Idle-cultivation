extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var info_lbl: Label = $Scroll/VBox/Info
@onready var train_button: Button = $Scroll/VBox/TrainButton
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	UIHelper.apply_safe_area(self, $Scroll)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	train_button.pressed.connect(func():
		if GameManager.train_beast():
			AudioManager.play_success()
		else:
			AudioManager.play_error()
		_refresh())
	back_button.pressed.connect(func():
		AudioManager.play_click()
		ScreenStack.pop())
	UIHelper.style_button(train_button)
	UIHelper.style_button(back_button)
	back_button.grab_focus()
	GameManager.qi_changed.connect(func(_q): _refresh())
	_refresh()

func _refresh() -> void:
	title_lbl.text = tr("SCREEN_BEAST_TRAINING")
	info_lbl.text = tr("LABEL_BEAST_TRAINING") % [GameManager.beast_training, snapped(GameManager.beast_bonus, 0.01)]
	train_button.text = tr("BTN_TRAIN") + " (100 Qi)"