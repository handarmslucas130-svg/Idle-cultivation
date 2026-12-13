extends Control

@onready var bg: TextureRect = $BG
@onready var text_lbl: Label = $Scroll/VBox/Text
@onready var back_button: Button = $Scroll/VBox/BackButton

var _steps := [
	"1. Tap Cultivate to gain Qi.",
	"2. Level Up to increase realm level.",
	"3. Breakthrough to advance realms.",
	"4. Buy upgrades in the Upgrades menu.",
	"5. Hire disciples for passive Qi.",
	"6. Claim daily rewards for streak bonuses.",
	"7. Watch for random events for bonuses.",
]

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_main.jpg")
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
	text_lbl.text = "\n".join(_steps)
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART