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
	UIHelper.style_button(back_button)
	UIHelper.style_button(action_button)
	action_button.pressed.connect(_on_action)
	_enter_state(State.IDLE)
	action_button.grab_focus()

func _enter_state(new_state: State) -> void:
	state = new_state
	_duck_music(state == State.TALKING)
	match state:
		State.IDLE:
			label.text = tr("MENTOR_WELCOME")
			action_button.text = tr("MENTOR_TALK")
		State.TALKING:
			if dialogue_index < dialogue_lines.size():
				label.text = "Mentor: " + dialogue_lines[dialogue_index]
				action_button.text = tr("MENTOR_NEXT")
			else:
				dialogue_index = 0
				_enter_state(State.QUEST)
		State.QUEST:
			label.text = "Quest: Reach " + str(int(quest_target)) + " Qi. Current: " + str(snapped(GameManager.qi, 0.01))
			action_button.text = tr("MENTOR_CLAIM") if GameManager.qi >= quest_target else tr("MENTOR_CHECK")
		State.REWARD:
			GameManager.add_qi(50.0)
			label.text = tr("MENTOR_REWARD")
			action_button.text = tr("MENTOR_BACK_IDLE")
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
