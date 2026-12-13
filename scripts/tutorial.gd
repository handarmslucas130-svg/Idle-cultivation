extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var text_lbl: Label = $Scroll/VBox/Text
@onready var back_button: Button = $Scroll/VBox/BackButton

var _step_keys := [
	"TUT_STEP_1",
	"TUT_STEP_2",
	"TUT_STEP_3",
	"TUT_STEP_4",
	"TUT_STEP_5",
	"TUT_STEP_6",
	"TUT_STEP_7",
]

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	title_lbl.text = tr("SCREEN_TUTORIAL")
	UIHelper.apply_safe_area(self, $Scroll)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	back_button.pressed.connect(func():
		AudioManager.play_click()
		GameManager.tutorial_seen = true
		ScreenStack.pop())
	UIHelper.style_button(back_button)
	back_button.grab_focus()
	var linhas := []
	for k in _step_keys:
		linhas.append(tr(k))
	text_lbl.text = "\n".join(linhas)
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART