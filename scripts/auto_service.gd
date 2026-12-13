extends RefCounted

var gm: Node

func _init(game_manager: Node) -> void:
	gm = game_manager

func process(delta: float) -> void:
	gm.tournament_cooldown = max(0.0, gm.tournament_cooldown - delta)
	if gm.event_timer > 0.0:
		gm.event_timer = max(0.0, gm.event_timer - delta)
		if gm.event_timer <= 0.0 and gm.event_name != "" and gm.event_name != "spirit_stone":
			gm.event_name = ""
			gm.event_multiplier = 1.0
	gm._event_cooldown = max(0.0, gm._event_cooldown - delta)
	if gm._event_cooldown <= 0.0:
		gm.trigger_random_event()
		gm._event_cooldown = gm.event_interval
	if gm.combo_timer > 0.0:
		gm.combo_timer -= delta
		if gm.combo_timer <= 0.0:
			gm.combo_count = 0
	gm._passive_timer += delta
	var ticks := int(gm._passive_timer)
	if ticks > 0:
		gm._passive_timer -= ticks
		gm.add_qi(gm.passive_per_second() * ticks)

	if OS.has_feature("headless") or not gm.auto_mode_enabled:
		return
	gm._auto_click_timer += delta
	if gm.auto_click_enabled and gm._auto_click_timer >= 1.0:
		gm._auto_click_timer = 0.0
		gm.cultivate_click()
	gm._auto_timer += delta
	if gm._auto_timer >= 0.5:
		gm._auto_timer = 0.0
		auto_step()
	gm._dungeon_timer += delta
	if gm.auto_dungeon_enabled and gm._dungeon_timer >= 5.0:
		gm._dungeon_timer = 0.0
		gm.run_dungeon()
	gm._ruins_timer += delta
	if gm._ruins_timer >= 10.0:
		gm._ruins_timer = 0.0
		if gm.qi >= 100.0:
			gm.explore_ruins()
	gm._capture_timer += delta
	if gm._capture_timer >= 15.0:
		gm._capture_timer = 0.0
		gm.capture_monster()

func auto_step() -> void:
	if not gm.auto_upgrade_enabled:
		return
	var guard := 0
	while gm.can_level_up() and guard < 10:
		gm.level_up()
		guard += 1
	if gm.auto_breakthrough_enabled and gm.can_breakthrough():
		gm.breakthrough()
	for uid in gm.UPGRADES.keys():
		var g := 0
		while gm.can_upgrade(uid) and g < 5:
			gm.purchase_upgrade(uid)
			g += 1
	var hd := 0
	while hd < 3 and gm.qi >= 50.0 * pow(1.4, gm.disciples):
		gm.hire_disciple()
		hd += 1
	if gm.can_join_guild():
		gm.join_guild()
	var gg := 0
	while gm.can_upgrade_guild() and gg < 3:
		gm.upgrade_guild()
		gg += 1
	for tid in gm.TECHNIQUES.keys():
		if not gm.learned_techniques.has(tid):
			gm.learn_technique(tid)
	for sid in gm.SHOP_ITEMS.keys():
		var sc := 0
		while sc < 3 and gm.qi >= float(gm.SHOP_ITEMS[sid]["cost"]):
			gm.buy_shop_item(sid)
			sc += 1
	for pid in gm.PILL_RECIPES.keys():
		var pc := 0
		while pc < 3 and gm.craft_pill(pid):
			pc += 1
	while gm.pills.get("qi_pill", 0) > 0:
		gm.use_pill("qi_pill")
	var bc := 0
	while bc < 2 and gm.can_capture_beast():
		gm.capture_beast()
		bc += 1
	if gm.auto_prestige_enabled and gm.can_prestige():
		gm.prestige()