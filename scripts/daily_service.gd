extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func _current_day() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

func can_claim_daily() -> bool:
	return gm.last_login_day != _current_day()

func daily_reward_amount() -> float:
	var next: int = gm.daily_streak + 1
	if next > 7:
		next = 1
	return float(next * 100 + 500)

func claim_daily_reward() -> float:
	if not can_claim_daily():
		return 0.0
	var today := _current_day()
	if gm.last_login_day == today - 1:
		gm.daily_streak += 1
	else:
		gm.daily_streak = 1
	if gm.daily_streak > 7:
		gm.daily_streak = 1
	var reward := float(gm.daily_streak * 100 + 500)
	gm.last_login_day = today
	gm.add_qi(reward)
	return reward