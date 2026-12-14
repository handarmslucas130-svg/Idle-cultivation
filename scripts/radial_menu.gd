extends Control
class_name RadialMenu

signal option_pressed(id: StringName)

@export var character_scale := 0.36
@export var button_size := Vector2(220, 120)
@export var ring_gap := 28.0
@export var start_angle := -PI * 0.5
@export var label_font_size := 30

var _entries: Array[Dictionary] = []
var _buttons: Array[Button] = []
var _rings: Array[Array] = []
var _grade: ScrollContainer
var _grade_box: GridContainer
var _background: TextureRect
var _character: TextureRect
var _hud: PanelContainer
var _qi_label: Label
var _realm_label: Label
var _level_label: Label
var _achievements_label: Label
var _chance_label: Label
var _chance_bar: ProgressBar
var _progress_bar: ProgressBar
var _progress_label: Label
var _cooldown_label: Label
var _stones_label: Label
var _event_banner_label: Label
var _result_label: Label
var _result_serial := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	resized.connect(_layout)
	_ensure_nodes()
	GameManager.qi_changed.connect(func(_q): RadialHud.refresh_hud(self))
	GameManager.realm_changed.connect(func(_ri, _lvl): RadialHud.refresh_hud(self))
	GameManager.achievement_unlocked.connect(func(_id): RadialHud.refresh_hud(self))
	RadialHud.refresh_hud(self)
	_layout()

func setup(entries: Array, background: Texture2D = null, character: Texture2D = null) -> void:
	_ensure_nodes()
	if background != null:
		_background.texture = background
	if character != null:
		_character.texture = character
	_entries.clear()
	for item in entries:
		if typeof(item) != TYPE_DICTIONARY:
			push_warning("RadialMenu: entry is not a Dictionary and was ignored.")
			continue
		var label := str(item.get("label", "")).strip_edges()
		if label.is_empty():
			push_warning("RadialMenu: entry has no label and was ignored.")
			continue
		var callback = item.get("callback", Callable())
		if typeof(callback) == TYPE_CALLABLE and not callback.is_valid():
			push_warning("RadialMenu: entry '%s' has an invalid callback." % label)
			callback = Callable()
		_entries.append({
			"id": StringName(item.get("id", label.to_snake_case())),
			"label": label,
			"tooltip": str(item.get("tooltip", label)),
			"icon": item.get("icon", null),
			"callback": callback,
		})
	_rebuild()

func setup_main_menu(background: Texture2D = null, character: Texture2D = null) -> void:
	if background == null:
		background = GameManager.load_image_texture("res://assets/images/bg_main.jpg")
	if character == null:
		character = GameManager.load_image_texture("res://assets/images/character_cultivating.png")
	var entries := [
		{"id": "cultivate", "label": tr("MENU_CULTIVATE"), "icon": _icon("cultivate"), "callback": Callable(GameManager, "cultivate_click")},
		{"id": "level_up", "label": tr("MENU_LEVEL_UP"), "icon": _icon("level_up"), "callback": Callable(GameManager, "level_up")},
		{"id": "breakthrough", "label": tr("MENU_BREAKTHROUGH"), "icon": _icon("breakthrough"), "callback": Callable(GameManager, "breakthrough")},
		{"id": "use_pill", "label": tr("BTN_USE"), "tooltip": "Use a breakthrough pill", "icon": _icon("pill"), "callback": func(): GameManager.use_pill("breakthrough_pill")},
		{"id": "use_item", "label": tr("BTN_USE"), "tooltip": "Use an item to increase breakthrough chance", "icon": _icon("essence"), "callback": _use_breakthrough_item},
		{"id": "upgrades", "label": tr("LABEL_UPGRADES"), "icon": _icon("click"), "callback": func(): ScreenStack.push("res://scenes/upgrades.tscn")},
		{"id": "sect", "label": tr("LABEL_GUILD"), "icon": _icon("sect"), "callback": func(): ScreenStack.push("res://scenes/sect.tscn")},
		{"id": "mentor", "label": tr("SCREEN_MENTOR"), "icon": _icon("meditation"), "callback": func(): ScreenStack.push("res://scenes/mentor.tscn")},
		{"id": "realm_path", "label": tr("MENU_REALM_PATH"), "icon": _icon("realm_path"), "callback": func(): ScreenStack.push("res://scenes/realm_path.tscn")},
		{"id": "tournament", "label": tr("MENU_TOURNAMENT"), "icon": _icon("tournament"), "callback": _run_tournament},
		{"id": "ruins", "label": tr("MENU_RUINS"), "tooltip": "Explore ruins", "icon": _icon("ruins"), "callback": _run_ruins},
		{"id": "shop", "label": tr("MENU_SHOP"), "icon": _icon("shop"), "callback": func(): ScreenStack.push("res://scenes/shop.tscn")},
		{"id": "spiritual_stones", "label": "Stones", "icon": _icon("spiritual_stone"), "callback": func(): ScreenStack.push("res://scenes/spiritual_stones.tscn")},
		{"id": "stats", "label": "Stats", "icon": _icon("stats"), "callback": func(): ScreenStack.push("res://scenes/stats.tscn")},
		{"id": "tutorial", "label": "Tutorial", "icon": _icon("meditation"), "callback": func(): ScreenStack.push("res://scenes/tutorial.tscn")},
		{"id": "zones", "label": "Zones", "icon": _icon("realm_path"), "callback": func(): ScreenStack.push("res://scenes/zones.tscn")},
		{"id": "skill_tree", "label": "Skills", "icon": _icon("library"), "callback": func(): ScreenStack.push("res://scenes/skill_tree.tscn")},
		{"id": "prestige_tiers", "label": "Prestige Tiers", "icon": _icon("prestige"), "callback": func(): ScreenStack.push("res://scenes/prestige_tiers.tscn")},
		{"id": "beast_training", "label": "Beast Training", "icon": _icon("common"), "callback": func(): ScreenStack.push("res://scenes/beast_training.tscn")},
		{"id": "progress_chart", "label": "Progress", "icon": _icon("stats"), "callback": func(): ScreenStack.push("res://scenes/progress_chart.tscn")},
		{"id": "daily_quests", "label": "Daily Quests", "icon": _icon("daily_quest"), "callback": func(): ScreenStack.push("res://scenes/daily_quests.tscn")},
		{"id": "equipment", "label": "Equipment", "icon": _icon("equipment"), "callback": func(): ScreenStack.push("res://scenes/equipment.tscn")},
		{"id": "achievements", "label": "Achievements", "icon": _icon("achievement"), "callback": func(): ScreenStack.push("res://scenes/achievements.tscn")},
		{"id": "mastery", "label": "Mastery", "icon": _icon("stats"), "callback": func(): ScreenStack.push("res://scenes/mastery.tscn")},
		{"id": "reincarnation", "label": "Reincarnation", "icon": _icon("reincarnation"), "callback": func(): ScreenStack.push("res://scenes/reincarnation.tscn")},
		{"id": "meditation", "label": "Meditation", "icon": _icon("meditation"), "callback": func(): ScreenStack.push("res://scenes/meditation.tscn")},
		{"id": "spirit_root", "label": "Spirit Root", "icon": _icon("spirit_root"), "callback": func(): ScreenStack.push("res://scenes/spirit_root.tscn")},
		{"id": "tribulation", "label": "Tribulation", "icon": _icon("tribulation"), "callback": func(): ScreenStack.push("res://scenes/tribulation.tscn")},
		{"id": "karma", "label": "Karma", "icon": _icon("karma"), "callback": func(): ScreenStack.push("res://scenes/karma.tscn")},
		{"id": "comprehension", "label": "Comprehension", "icon": _icon("comprehension"), "callback": func(): ScreenStack.push("res://scenes/comprehension.tscn")},
		{"id": "spirit_vein", "label": "Spirit Vein", "icon": _icon("spirit_vein"), "callback": func(): ScreenStack.push("res://scenes/spirit_vein.tscn")},
		{"id": "destiny", "label": "Destiny", "icon": _icon("destiny"), "callback": func(): ScreenStack.push("res://scenes/destiny.tscn")},
		{"id": "meridian", "label": "Meridian", "icon": _icon("meridian"), "callback": func(): ScreenStack.push("res://scenes/meridian.tscn")},
		{"id": "talisman", "label": "Talisman", "icon": _icon("talisman"), "callback": func(): ScreenStack.push("res://scenes/talisman.tscn")},
		{"id": "formation", "label": "Formation", "icon": _icon("formation"), "callback": func(): ScreenStack.push("res://scenes/formation.tscn")},
		{"id": "aura", "label": "Aura", "icon": _icon("aura"), "callback": func(): ScreenStack.push("res://scenes/aura.tscn")},
		{"id": "memory", "label": "Memory", "icon": _icon("memory"), "callback": func(): ScreenStack.push("res://scenes/memory.tscn")},
		{"id": "body", "label": "Body", "icon": _icon("body"), "callback": func(): ScreenStack.push("res://scenes/body.tscn")},
		{"id": "war", "label": "War", "icon": _icon("war"), "callback": func(): ScreenStack.push("res://scenes/war.tscn")},
		{"id": "beast_evolution", "label": "BeastEvolution", "icon": _icon("beast_evolution"), "callback": func(): ScreenStack.push("res://scenes/beast_evolution.tscn")},
		{"id": "soul_resonance", "label": "SoulResonance", "icon": _icon("soul_resonance"), "callback": func(): ScreenStack.push("res://scenes/soul_resonance.tscn")},
		{"id": "dao_insight", "label": "DaoInsight", "icon": _icon("dao_insight"), "callback": func(): ScreenStack.push("res://scenes/dao_insight.tscn")},
		{"id": "sect_contribution", "label": "SectContribution", "icon": _icon("sect_contribution"), "callback": func(): ScreenStack.push("res://scenes/sect_contribution.tscn")},
		{"id": "beast_fusion", "label": "BeastFusion", "icon": _icon("beast_fusion"), "callback": func(): ScreenStack.push("res://scenes/beast_fusion.tscn")},
		{"id": "alchemy_furnace", "label": "AlchemyFurnace", "icon": _icon("alchemy_furnace"), "callback": func(): ScreenStack.push("res://scenes/alchemy_furnace.tscn")},
		{"id": "root_evolution", "label": "RootEvolution", "icon": _icon("root_evolution"), "callback": func(): ScreenStack.push("res://scenes/root_evolution.tscn")},
		{"id": "soul_contract", "label": "SoulContract", "icon": _icon("soul_contract"), "callback": func(): ScreenStack.push("res://scenes/soul_contract.tscn")},
		{"id": "sect_treasury", "label": "SectTreasury", "icon": _icon("sect_treasury"), "callback": func(): ScreenStack.push("res://scenes/sect_treasury.tscn")},
		{"id": "sect_mission", "label": "SectMission", "icon": _icon("sect_mission"), "callback": func(): ScreenStack.push("res://scenes/sect_mission.tscn")},
		{"id": "dungeon_raid", "label": "DungeonRaid", "icon": _icon("dungeon_raid"), "callback": func(): ScreenStack.push("res://scenes/dungeon_raid.tscn")},
		{"id": "artifact_reforge", "label": "ArtifactReforge", "icon": _icon("artifact_reforge"), "callback": func(): ScreenStack.push("res://scenes/artifact_reforge.tscn")},
		{"id": "root_ascension", "label": "RootAscension", "icon": _icon("root_ascension"), "callback": func(): ScreenStack.push("res://scenes/root_ascension.tscn")},
		{"id": "heavenly_dao", "label": "HeavenlyDao", "icon": _icon("heavenly_dao"), "callback": func(): ScreenStack.push("res://scenes/heavenly_dao.tscn")},
		{"id": "soul_ascension", "label": "SoulAscension", "icon": _icon("soul_ascension"), "callback": func(): ScreenStack.push("res://scenes/soul_ascension.tscn")},
		{"id": "sect_fund", "label": "SectFund", "icon": _icon("sect_fund"), "callback": func(): ScreenStack.push("res://scenes/sect_fund.tscn")},
		{"id": "beast_bond", "label": "BeastBond", "icon": _icon("beast_bond"), "callback": func(): ScreenStack.push("res://scenes/beast_bond.tscn")},
		{"id": "karma_purification", "label": "KarmaPurification", "icon": _icon("karma_purification"), "callback": func(): ScreenStack.push("res://scenes/karma_purification.tscn")},
		{"id": "destiny_reading", "label": "DestinyReading", "icon": _icon("destiny_reading"), "callback": func(): ScreenStack.push("res://scenes/destiny_reading.tscn")},
		{"id": "meditation_deepening", "label": "MeditationDeepening", "icon": _icon("meditation_deepening"), "callback": func(): ScreenStack.push("res://scenes/meditation_deepening.tscn")},
		{"id": "tribulation_endurance", "label": "TribulationEndurance", "icon": _icon("tribulation_endurance"), "callback": func(): ScreenStack.push("res://scenes/tribulation_endurance.tscn")},
		{"id": "celestial_comprehension", "label": "CelestialComprehension", "icon": _icon("celestial_comprehension"), "callback": func(): ScreenStack.push("res://scenes/celestial_comprehension.tscn")},
		{"id": "spirit_vein_refinement", "label": "SpiritVeinRefinement", "icon": _icon("spirit_vein_refinement"), "callback": func(): ScreenStack.push("res://scenes/spirit_vein_refinement.tscn")},
		{"id": "elixir_forge", "label": "ElixirForge", "icon": _icon("elixir_forge"), "callback": func(): ScreenStack.push("res://scenes/elixir_forge.tscn")},
		{"id": "meditation_transcendente", "label": "MeditationTranscendente", "icon": _icon("meditation_transcendente"), "callback": func(): ScreenStack.push("res://scenes/meditation_transcendente.tscn")},
		{"id": "talisman_forge", "label": "TalismanForge", "icon": _icon("talisman_forge"), "callback": func(): ScreenStack.push("res://scenes/talisman_forge.tscn")},
		{"id": "dao_ascension", "label": "DaoAscension", "icon": _icon("dao_ascension"), "callback": func(): ScreenStack.push("res://scenes/dao_ascension.tscn")},
		{"id": "armor_refinement", "label": "ArmorRefinement", "icon": _icon("armor_refinement"), "callback": func(): ScreenStack.push("res://scenes/armor_refinement.tscn")},
		{"id": "weapon_refinement", "label": "WeaponRefinement", "icon": _icon("weapon_refinement"), "callback": func(): ScreenStack.push("res://scenes/weapon_refinement.tscn")},
		{"id": "supreme_meditation", "label": "SupremeMeditation", "icon": _icon("supreme_meditation"), "callback": func(): ScreenStack.push("res://scenes/supreme_meditation.tscn")},
		{"id": "rune_forge", "label": "RuneForge", "icon": _icon("rune_forge"), "callback": func(): ScreenStack.push("res://scenes/rune_forge.tscn")},
		{"id": "spirit_ascension", "label": "SpiritAscension", "icon": _icon("spirit_ascension"), "callback": func(): ScreenStack.push("res://scenes/spirit_ascension.tscn")},
		{"id": "essence_absorption", "label": "EssenceAbsorption", "icon": _icon("essence_absorption"), "callback": func(): ScreenStack.push("res://scenes/essence_absorption.tscn")},
		{"id": "jewel_refinement", "label": "JewelRefinement", "icon": _icon("jewel_refinement"), "callback": func(): ScreenStack.push("res://scenes/jewel_refinement.tscn")},
		{"id": "shield_forge", "label": "ShieldForge", "icon": _icon("shield_forge"), "callback": func(): ScreenStack.push("res://scenes/shield_forge.tscn")},
		{"id": "realm_ascension", "label": "RealmAscension", "icon": _icon("realm_ascension"), "callback": func(): ScreenStack.push("res://scenes/realm_ascension.tscn")},
		{"id": "dao_harmony", "label": "DaoHarmony", "icon": _icon("dao_harmony"), "callback": func(): ScreenStack.push("res://scenes/dao_harmony.tscn")},
		{"id": "helmet_refinement", "label": "HelmetRefinement", "icon": _icon("helmet_refinement"), "callback": func(): ScreenStack.push("res://scenes/helmet_refinement.tscn")},
		{"id": "herb_garden", "label": "HerbGarden", "icon": _icon("herb_garden"), "callback": func(): ScreenStack.push("res://scenes/herb_garden.tscn")},
		{"id": "serenity_bell", "label": "SerenityBell", "icon": _icon("serenity_bell"), "callback": func(): ScreenStack.push("res://scenes/serenity_bell.tscn")},
		{"id": "moon_chalice", "label": "MoonChalice", "icon": _icon("moon_chalice"), "callback": func(): ScreenStack.push("res://scenes/moon_chalice.tscn")},
		{"id": "qi_reliquary", "label": "QiReliquary", "icon": _icon("qi_reliquary"), "callback": func(): ScreenStack.push("res://scenes/qi_reliquary.tscn")},
		{"id": "pill_craft", "label": tr("MENU_PILL"), "icon": _icon("pill"), "callback": func(): ScreenStack.push("res://scenes/pill_craft.tscn")},
		{"id": "library", "label": tr("MENU_LIBRARY"), "icon": _icon("library"), "callback": func(): ScreenStack.push("res://scenes/library.tscn")},
		{"id": "dungeon", "label": tr("MENU_DUNGEON"), "icon": _icon("dungeon"), "callback": func(): ScreenStack.push("res://scenes/dungeon.tscn")},
		{"id": "monster", "label": tr("MENU_CAPTURE"), "tooltip": "Capture a monster", "icon": _icon("common"), "callback": func(): ScreenStack.push("res://scenes/monster_capture.tscn")},
		{"id": "prestige", "label": tr("MENU_PRESTIGE"), "icon": _icon("prestige"), "callback": Callable(GameManager, "prestige")},
		{"id": "settings", "label": tr("MENU_SETTINGS"), "icon": _icon("settings"), "callback": func(): ScreenStack.push("res://scenes/settings.tscn")},
	]
	setup(entries, background, character)

func focus_first() -> void:
	if not _buttons.is_empty():
		_buttons[0].grab_focus()

func save_snapshot(path: String) -> void:
	if path.is_empty():
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(path)
	if error != OK:
		push_error("RadialMenu: could not save snapshot to %s." % path)

func _ensure_nodes() -> void:
	if _background == null:
		_background = TextureRect.new()
		_background.name = "Background"
		_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_background)
	if _character == null:
		_character = TextureRect.new()
		_character.name = "Character"
		_character.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_character.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_character.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_character)
	if _hud == null:
		RadialHud.build_hud(self)

func _rebuild() -> void:
	for button in _buttons:
		button.queue_free()
	_buttons.clear()
	_rings.clear()
	for item in _entries:
		var button := Button.new()
		button.name = "Option_" + String(item["id"])
		button.text = String(item["label"])
		button.tooltip_text = String(item["tooltip"])
		button.icon = item["icon"]
		button.expand_icon = true
		button.clip_text = true
		button.autowrap_mode = TextServer.AUTOWRAP_OFF
		button.focus_mode = Control.FOCUS_ALL
		button.add_theme_font_size_override("font_size", label_font_size)
		UIHelper.style_button(button)
		button.pressed.connect(_activate.bind(item))
		add_child(button)
		_buttons.append(button)
	RadialLayout.split_rings(self)
	for ring in _rings:
		for i in ring.size():
			var button: Button = ring[i]
			var next: Button = ring[(i + 1) % ring.size()]
			var prev: Button = ring[(i - 1 + ring.size()) % ring.size()]
			button.focus_neighbor_right = next.get_path()
			button.focus_neighbor_left = prev.get_path()
	_layout()

func _layout() -> void:
	RadialLayout.layout(self)

func _process(_delta: float) -> void:
	if _cooldown_label == null:
		return
	var texto := "Tournament: ready"
	if GameManager.tournament_cooldown > 0.0:
		texto = "Tournament: wait %d s" % int(ceil(GameManager.tournament_cooldown))
	if _cooldown_label.text != texto:
		_cooldown_label.text = texto
		_layout()
	_stones_label.text = "Stones: %d" % GameManager.spiritual_stones
	var banner := ""
	if GameManager.event_name != "":
		var nome := GameManager.event_name
		if GameManager.event_timer > 0.0:
			banner = "Event: %s (%d s)" % [nome, int(ceil(GameManager.event_timer))]
		else:
			banner = "Event: %s" % nome
	if _event_banner_label.text != banner:
		_event_banner_label.text = banner
		_layout()

func _show_result(texto: String, cor: Color) -> void:
	if _result_label == null:
		return
	_result_serial += 1
	var serial := _result_serial
	_result_label.text = texto
	_result_label.add_theme_color_override("font_color", cor)
	await get_tree().create_timer(4.0).timeout
	if serial == _result_serial and _result_label != null:
		_result_label.text = ""

func _run_tournament() -> void:
	var preview := GameManager.tournament_preview()
	if not preview["ok"]:
		if preview["reason"] == "cooldown":
			_show_result("Tournament: wait %d s before the next bout" % int(ceil(float(preview["seconds"]))), Color(1.0, 0.8, 0.3))
		else:
			_show_result("Tournament: needs %d Qi" % int(preview["cost"]), Color(1.0, 0.5, 0.5))
		return
	_show_result("Tournament win: +%d Qi" % int(preview["reward"]), Color(0.5, 1.0, 0.6))
	await get_tree().create_timer(0.8).timeout
	if GameManager.tournament():
		AudioManager.play_success()
	else:
		AudioManager.play_error()
	RadialHud.refresh_hud(self)

func _run_ruins() -> void:
	var roll := randf()
	var preview := GameManager.ruins_preview(roll)
	if not preview["ok"]:
		_show_result("Ruins: needs %d Qi" % int(preview["cost"]), Color(1.0, 0.5, 0.5))
		return
	_show_result(String(preview["text"]), Color(0.8, 0.95, 1.0))
	await get_tree().create_timer(0.8).timeout
	if GameManager.explore_ruins(roll):
		AudioManager.play_success()
	else:
		AudioManager.play_error()
	RadialHud.refresh_hud(self)

func _activate(item: Dictionary) -> void:
	var callback = item.get("callback", Callable())
	if typeof(callback) == TYPE_CALLABLE and callback.is_valid():
		callback.call()
	option_pressed.emit(StringName(item["id"]))

func _use_breakthrough_item() -> void:
	if GameManager.use_item_for_breakthrough("essence"):
		return
	if GameManager.use_item_for_breakthrough("stone"):
		return
	GameManager.use_item_for_breakthrough("herb")

func _icon(key: String) -> Texture2D:
	return GameManager.load_image_texture(GameManager.icon_path(key))

func progress_target() -> float:
	var reino: Dictionary = GameManager.REALMS[GameManager.realm_index]
	if GameManager.level < int(reino["max_level"]):
		return GameManager.level_up_cost()
	var custo: float = reino["breakthrough_cost"]
	if GameManager.realm_index == GameManager.REALMS.size() - 1:
		custo *= pow(10.0, GameManager.cycle)
	return custo

func _fmt_num(valor: float) -> String:
	if valor >= 1000000.0:
		return String.num_scientific(valor)
	if valor >= 1000.0:
		return "%.0f" % valor
	return str(snapped(valor, 0.01))