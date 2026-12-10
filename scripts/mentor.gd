extends Control

enum State { IDLE, TALKING, QUEST, REWARD }
var state: State = State.IDLE
var dialogue_lines := [
	"Greetings, cultivator.",
	"The path of cultivation is long.",
	"Prove your strength.",
]
var dialogue_index := 0
var quest_target := 100.0

@onready var bg: TextureRect = $BG
@onready var label: Label = $VBox/Label
@onready var action_button: Button = $VBox/ActionButton
@onready var back_button: Button = $VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/mentor_bg.jpg")
	back_button.pressed.connect(func(): ScreenStack.pop())
	UIHelper.apply_safe_area(self, $VBox)
	_style_button(back_button)
	_style_button(action_button)
	action_button.pressed.connect(_on_action)
	_enter_state(State.IDLE)
	action_button.grab_focus()

func _enter_state(new_state: State) -> void:
	state = new_state
	_duck_music(state == State.TALKING)
	match state:
		State.IDLE:
			label.text = "Mentor: Welcome."
			action_button.text = "Talk"
		State.TALKING:
			if dialogue_index < dialogue_lines.size():
				label.text = "Mentor: " + dialogue_lines[dialogue_index]
				action_button.text = "Next"
			else:
				dialogue_index = 0
				_enter_state(State.QUEST)
		State.QUEST:
			label.text = "Quest: Reach " + str(int(quest_target)) + " Qi. Current: " + str(snapped(GameManager.qi, 0.01))
			action_button.text = "Claim" if GameManager.qi >= quest_target else "Check"
		State.REWARD:
			GameManager.add_qi(50.0)
			label.text = "Reward: +50 Qi. Well done."
			action_button.text = "Back to Idle"
			action_button.pressed.disconnect(_on_action)
			action_button.pressed.connect(func(): _enter_state(State.IDLE))

func _duck_music(active: bool) -> void:
	var idx := AudioServer.get_bus_index("MusicDuck")
	if idx == -1:
		return
	var from := AudioServer.get_bus_volume_db(idx)
	var to := -12.0 if active else 0.0
	create_tween().tween_method(func(db: float): AudioServer.set_bus_volume_db(idx, db), from, to, 0.25)

func _on_action() -> void:
	match state:
		State.IDLE:
			_enter_state(State.TALKING)
		State.TALKING:
			dialogue_index += 1
			_enter_state(State.TALKING)
		State.QUEST:
			if GameManager.qi >= quest_target:
				_enter_state(State.REWARD)
			else:
				_enter_state(State.QUEST)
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
