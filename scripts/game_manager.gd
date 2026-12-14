extends Node

const EconomyService = preload("res://scripts/economy_service.gd")
const StateService = preload("res://scripts/state_service.gd")
const ProgressionService = preload("res://scripts/progression_service.gd")
const CombatService = preload("res://scripts/combat_service.gd")
const AutoService = preload("res://scripts/auto_service.gd")
const AchievementService = preload("res://scripts/achievement_service.gd")
const HelperService = preload("res://scripts/helper_service.gd")
const DailyService = preload("res://scripts/daily_service.gd")
const QuestService = preload("res://scripts/quest_service.gd")
const EquipmentService = preload("res://scripts/equipment_service.gd")
const GameData = preload("res://scripts/game_data.gd")

signal qi_changed(qi: float)
signal mastery_changed()
signal realm_changed(realm_index: int, level: int)
signal upgrade_purchased(upgrade_id: String)
signal disciple_hired(disciple_id: String)
signal achievement_unlocked(achievement_id: String)
signal prestiged

const STAGES_3 = GameData.STAGES_3
const REALMS = GameData.REALMS
const UPGRADES = GameData.UPGRADES
const SHOP_ITEMS = GameData.SHOP_ITEMS
const TECHNIQUES = GameData.TECHNIQUES
const PILL_RECIPES = GameData.PILL_RECIPES
const MONSTER_RARITIES = GameData.MONSTER_RARITIES
const ICON_PATHS = GameData.ICON_PATHS
const ACHIEVEMENTS = GameData.ACHIEVEMENTS
const EQUIPMENT = GameData.EQUIPMENT

var qi: float = 0.0
var realm_index: int = 0
var level: int = 1
var click_power: float = 1.0
var passive_rate: float = 0.0
var upgrades: Dictionary = {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}
var disciples: int = 0
var prestige_multiplier: float = 1.0
var sect_multiplier: float = 1.0
var auto_click_rate: float = 0.0
var max_offline_hours: float = 8.0
var prestige_count: int = 0
var achievement_multiplier: float = 1.0
var achievement_bonus: float = 0.0
var unlocked_achievements: Array = []
# Estatisticas do jogador
var total_clicks: int = 0
var total_qi_earned: float = 0.0
var max_realm_reached: int = 0
var tutorial_seen: bool = false
var current_zone: String = "none"
var learned_skills: Array = []
var ascension_points: int = 0
var prestige_tiers: Dictionary = {}
var beast_training: int = 0
var theme_mode: String = "dark"
# Acessibilidade
var high_contrast: bool = false
var text_scale: float = 1.0
var colorblind_mode: String = "none"
var breakthrough_mastery: int = 0
var reincarnation_count: int = 0
var reincarnation_multiplier: float = 1.0
var meditation_level: int = 0
var meditation_points: float = 0.0
var spirit_root: String = "none"
var tribulation_count: int = 0
var tribulation_multiplier: float = 1.0
var karma: int = 0
var comprehension_points: float = 0.0
var comprehension_level: int = 0
var spirit_vein: String = "none"
var destiny_multiplier: float = 1.0
var meridian_level: int = 0
var talisman_power: float = 0.0
var formation_level: int = 0
var aura_level: int = 0
var memory_level: int = 0
var body_level: int = 0
var war_level: int = 0
var beast_evolution_level: int = 0
var soul_resonance_level: int = 0
var dao_insight_level: int = 0
var sect_contribution_level: int = 0
var beast_fusion_level: int = 0
var alchemy_furnace_level: int = 0
var root_evolution_level: int = 0
var soul_contract_level: int = 0
var sect_treasury_level: int = 0
var sect_mission_level: int = 0
var dungeon_raid_level: int = 0
var artifact_reforge_level: int = 0
var root_ascension_level: int = 0
var heavenly_dao_level: int = 0
var soul_ascension_level: int = 0
var sect_fund_level: int = 0
var beast_bond_level: int = 0
var karma_purification_level: int = 0
var destiny_reading_level: int = 0
var meditation_deepening_level: int = 0
var tribulation_endurance_level: int = 0
var celestial_comprehension_level: int = 0
var spirit_vein_refinement_level: int = 0
var elixir_forge_level: int = 0
var meditation_transcendente_level: int = 0
var talisman_forge_level: int = 0
var dao_ascension_level: int = 0
var armor_refinement_level: int = 0
var weapon_refinement_level: int = 0
var supreme_meditation_level: int = 0
var rune_forge_level: int = 0
var spirit_ascension_level: int = 0
var essence_absorption_level: int = 0
var jewel_refinement_level: int = 0
var shield_forge_level: int = 0
var realm_ascension_level: int = 0
var dao_harmony_level: int = 0
var helmet_refinement_level: int = 0
var herb_garden_level: int = 0
var serenity_bell_level: int = 0
var moon_chalice_level: int = 0
var reliquary_stored: float = 0.0
var reliquary_ready_at: float = 0.0
var onboarding_step: int = 0
var onboarding_done: bool = false
var qi_history: Array = []
var best_qi: float = 0.0
var best_realm: int = 0
var beasts: Array = []
var beast_bonus: float = 1.0
var guild_level: int = 0
var guild_bonus: float = 1.0
var memory_multiplier: float = 1.0
var cycle: int = 0
var technique_click_bonus: float = 0.0
var technique_passive_bonus: float = 0.0
var tournament_cooldown: float = 0.0
var last_offline_gain: float = 0.0
var locale: String = "en"
var current_slot: int = 0
var screen_shake_enabled: bool = true
var haptics_enabled: bool = true
var floating_text_enabled: bool = true
var reduce_motion: bool = false
var show_offline_gain: bool = true
var auto_save_enabled: bool = true
var auto_mode_enabled: bool = true
var auto_click_enabled: bool = true
var auto_upgrade_enabled: bool = true
var auto_breakthrough_enabled: bool = true
var auto_prestige_enabled: bool = false
var auto_dungeon_enabled: bool = true
var breakthrough_chance: float = 0.3

var _auto_timer: float = 0.0
var _auto_click_timer: float = 0.0
var _dungeon_timer: float = 0.0
var _ruins_timer: float = 0.0
var _capture_timer: float = 0.0

# New systems
var materials: Dictionary = {"herb": 0, "stone": 0, "essence": 0}
var pills: Dictionary = {"qi_pill": 0, "breakthrough_pill": 0}
var learned_techniques: Array = []
var captured_monsters: Array = []
var dungeon_loot: Array = []

var daily_streak: int = 0
var last_login_day: int = 0
var critical_chance: float = 0.05
var critical_multiplier: float = 2.0
var critical_hits: int = 0
var combo_count: int = 0
var combo_timer: float = 0.0
var combo_window: float = 2.0
var combo_cap: int = 10
var spiritual_stones: int = 0
var event_name: String = ""
var event_timer: float = 0.0
var event_multiplier: float = 1.0
var event_interval: float = 120.0
var _event_cooldown: float = 60.0

# Daily quests
var quest_day: int = 0
var quest_progress: Dictionary = {}
var quest_claimed: Array = []

# Equipment / artifacts
var crafted_equipment: Dictionary = {}
var equipped: Dictionary = {"weapon": "", "armor": "", "ring": "", "amulet": ""}

var _passive_timer: float = 0.0

var _economy: EconomyService
var _state: StateService
var _progression: ProgressionService
var _combat: CombatService
var _auto: AutoService
var _achievements: AchievementService
var _helper: HelperService
var _daily: DailyService
var _quest: QuestService
var _equipment: EquipmentService

var _texture_cache: Dictionary = {}

func _ready() -> void:
	_economy = EconomyService.new(self)
	_state = StateService.new(self)
	_progression = ProgressionService.new(self)
	_combat = CombatService.new(self)
	_auto = AutoService.new(self)
	_achievements = AchievementService.new(self)
	_helper = HelperService.new(self)
	_daily = DailyService.new(self)
	_quest = QuestService.new(self)
	_equipment = EquipmentService.new(self)
	apply_locale()

func icon_path(key: String) -> String:
	return _helper.icon_path(key)

func load_image_texture(path: String) -> Texture2D:
	return _helper.load_image_texture(path)

func passive_per_second() -> float:
	return _helper.passive_per_second()

func _process(delta: float) -> void:
	_auto.process(delta)

func add_qi(amount: float) -> void:
	_helper.add_qi(amount)

func cultivate_click() -> void:
	_helper.cultivate_click()
	if not onboarding_done and onboarding_step == 0:
		onboarding_step = 1

func onboarding_advance_to(step: int) -> void:
	if onboarding_done:
		return
	onboarding_step = step
	if onboarding_step >= 5:
		onboarding_done = true
		onboarding_step = 5

func onboarding_expected_action() -> String:
	if onboarding_done:
		return ""
	match onboarding_step:
		0: return "cultivate"
		1: return "level_up"
		2: return "breakthrough"
		3: return "upgrades"
		4: return "settings"
		_: return ""

func realm_stage_name() -> String:
	return _progression.realm_stage_name()

func level_up_cost() -> float:
	return _progression.level_up_cost()

func can_level_up() -> bool:
	return _progression.can_level_up()

func level_up() -> bool:
	var ok := _progression.level_up()
	if ok and not onboarding_done and onboarding_step == 1:
		onboarding_step = 2
		if onboarding_step >= 5:
			onboarding_done = true
			onboarding_step = 5
	return ok

func can_breakthrough() -> bool:
	return _progression.can_breakthrough()

func breakthrough() -> bool:
	var ok := _progression.breakthrough()
	if ok and not onboarding_done and onboarding_step == 2:
		onboarding_step = 3
		if onboarding_step >= 5:
			onboarding_done = true
			onboarding_step = 5
	return ok

func upgrade_cost(upgrade_id: String) -> float:
	return _economy.upgrade_cost(upgrade_id)

func can_upgrade(upgrade_id: String) -> bool:
	return _economy.can_upgrade(upgrade_id)

func purchase_upgrade(upgrade_id: String) -> bool:
	var ok := _economy.purchase_upgrade(upgrade_id)
	if ok and not onboarding_done and onboarding_step == 3:
		onboarding_step = 4
		if onboarding_step >= 5:
			onboarding_done = true
			onboarding_step = 5
	return ok

func _apply_upgrade(upgrade_id: String) -> void:
	_economy._apply_upgrade(upgrade_id)

func capture_beast() -> bool:
	return _economy.capture_beast()

func can_capture_beast() -> bool:
	return _economy.can_capture_beast()

func tournament_preview() -> Dictionary:
	return _combat.tournament_preview()

func tournament() -> bool:
	return _combat.tournament()

func join_guild() -> bool:
	return _economy.join_guild()

func can_join_guild() -> bool:
	return _economy.can_join_guild()

func upgrade_guild() -> bool:
	return _economy.upgrade_guild()

func can_upgrade_guild() -> bool:
	return _economy.can_upgrade_guild()

func ruins_preview(roll: float) -> Dictionary:
	return _combat.ruins_preview(roll)

func explore_ruins(roll: float = -1.0) -> bool:
	return _combat.explore_ruins(roll)

func hire_disciple() -> void:
	_helper.hire_disciple()

func _check_achievements() -> void:
	_achievements.check_achievements()

func achievement_progress(id: String) -> float:
	return _achievements.achievement_progress(id)

func can_prestige() -> bool:
	return _progression.can_prestige()

func prestige() -> bool:
	return _progression.prestige()

func apply_locale() -> void:
	TranslationServer.set_locale(locale)

func capture_state() -> Dictionary:
	return _state.capture_state()

func apply_state(data: Dictionary) -> void:
	_state.apply_state(data)

func buy_shop_item(id: String) -> bool:
	return _economy.buy_shop_item(id)

func craft_pill(id: String) -> bool:
	return _economy.craft_pill(id)

func use_pill(id: String) -> bool:
	return _economy.use_pill(id)

func use_item_for_breakthrough(item: String) -> bool:
	return _economy.use_item_for_breakthrough(item)

func learn_technique(id: String) -> bool:
	return _economy.learn_technique(id)

func run_dungeon() -> Dictionary:
	return _combat.run_dungeon()

func capture_monster() -> String:
	return _combat.capture_monster()

func add_spiritual_stones(amount: int) -> void:
	_helper.add_spiritual_stones(amount)

func spend_spiritual_stones(amount: int) -> bool:
	return _helper.spend_spiritual_stones(amount)

func trigger_random_event() -> String:
	var events := ["double_qi", "passive_boost", "spirit_stone"]
	var pick: String = events[randi() % events.size()]
	event_name = pick
	match pick:
		"double_qi":
			event_multiplier = 2.0
			event_timer = 30.0
		"passive_boost":
			event_multiplier = 1.5
			event_timer = 60.0
		"spirit_stone":
			event_multiplier = 1.0
			event_timer = 0.0
			add_spiritual_stones(1)
	return pick

func daily_reward_amount() -> float:
	return _daily.daily_reward_amount()

func can_claim_daily() -> bool:
	return _daily.can_claim_daily()

func claim_daily_reward() -> float:
	return _daily.claim_daily_reward()

func quest_defs() -> Array:
	return _quest.quest_defs()

func quest_progress_value(id: String) -> int:
	return _quest.progress(id)

func quest_is_complete(id: String) -> bool:
	return _quest.is_complete(id)

func quest_claim(id: String) -> bool:
	return _quest.claim(id)

func quest_add_progress(type: String, amount: int) -> void:
	_quest.add_progress(type, amount)

func equipment_craft(id: String) -> bool:
	return _equipment.craft(id)

func equipment_can_craft(id: String) -> bool:
	return _equipment.can_craft(id)

func equipment_equip(id: String) -> bool:
	return _equipment.equip(id)

func equipment_unequip(slot: String) -> bool:
	return _equipment.unequip(slot)

func equipment_equipped_in(slot: String) -> String:
	return _equipment.equipped_in(slot)

func equipment_crafted_count(id: String) -> int:
	return _equipment.crafted_count(id)

func unlock_skill(id: String) -> bool:
	if learned_skills.has(id):
		return false
	var data: Dictionary = GameData.SKILL_TREE.get(id, {})
	if data.is_empty():
		return false
	if data.has("cost_qi"):
		if qi < float(data["cost_qi"]):
			return false
		qi -= float(data["cost_qi"])
	if data.has("cost_stones"):
		if spiritual_stones < int(data["cost_stones"]):
			return false
		spiritual_stones -= int(data["cost_stones"])
	learned_skills.append(id)
	_apply_skill(id)
	return true

func _apply_skill(id: String) -> void:
	var data: Dictionary = GameData.SKILL_TREE.get(id, {})
	match String(data.get("effect", "")):
		"click":
			click_power += float(data.get("value", 0.0))
		"passive":
			passive_rate += float(data.get("value", 0.0))
		"crit":
			critical_chance += float(data.get("value", 0.0))
		"combo":
			combo_cap += int(data.get("value", 0))

func has_skill(id: String) -> bool:
	return learned_skills.has(id)

func apply_learned_skills() -> void:
	for id in learned_skills:
		# re-apply is avoided by resetting base; instead apply only if not already
		pass

func buy_prestige_tier(id: String) -> bool:
	var def: Dictionary = GameData.PRESTIGE_TIERS.get(id, {})
	if def.is_empty():
		return false
	var cost: int = int(def.get("cost", 1))
	if ascension_points < cost:
		return false
	ascension_points -= cost
	var count: int = int(prestige_tiers.get(id, 0)) + 1
	prestige_tiers[id] = count
	match String(def.get("effect", "")):
		"passive":
			passive_rate += float(def.get("value", 0.0))
		"click":
			click_power += float(def.get("value", 0.0))
		"crit":
			critical_chance += float(def.get("value", 0.0))
	return true

func has_prestige_tier(id: String) -> int:
	return int(prestige_tiers.get(id, 0))

func train_beast() -> bool:
	var cost := 100.0
	if qi < cost:
		return false
	qi -= cost
	beast_training += 1
	beast_bonus += 0.1
	return true

func can_reincarnate() -> bool:
	if reincarnation_count >= 5:
		return false
	if prestige_count < 1:
		return false
	if realm_index != REALMS.size() - 1:
		return false
	return level >= int(REALMS[realm_index]["max_level"])

func reincarnate() -> bool:
	if not can_reincarnate():
		return false
	reincarnation_count += 1
	reincarnation_multiplier += 0.5
	# reset progress
	qi = 0.0
	realm_index = 0
	level = 1
	click_power = 1.0
	passive_rate = 0.0
	auto_click_rate = 0.0
	disciples = 0
	prestige_multiplier = 1.0
	sect_multiplier = 1.0
	achievement_multiplier = 1.0
	achievement_bonus = 0.0
	upgrades = {"click_power": 0, "passive_rate": 0, "sect_bonus": 0, "auto_clicker": 0, "offline_cap": 0, "tech_fireball": 0, "tech_sword_art": 0}
	learned_skills = []
	ascension_points = 0
	prestige_tiers = {}
	prestige_count = 0
	beast_training = 0
	beast_bonus = 1.0
	guild_level = 0
	guild_bonus = 1.0
	max_realm_reached = 0
	breakthrough_mastery = 0
	technique_click_bonus = 0.0
	technique_passive_bonus = 0.0
	captured_monsters = []
	dungeon_loot = []
	materials = {"herb": 0, "stone": 0, "essence": 0}
	pills = {"qi_pill": 0, "breakthrough_pill": 0}
	learned_techniques = []
	max_offline_hours = 8.0
	mastery_changed.emit()
	_check_achievements()
	qi_changed.emit(qi)
	realm_changed.emit(realm_index, level)
	return true

func can_meditate() -> bool:
	return qi >= 50.0

func meditate() -> bool:
	if not can_meditate():
		return false
	qi -= 50.0
	meditation_points += 1.0
	meditation_level = int(meditation_points / 5.0)
	_check_achievements()
	qi_changed.emit(qi)
	return true

func choose_spirit_root(root_id: String) -> bool:
	if spirit_root != "none":
		return false
	var roots := ["wood", "fire", "water", "earth", "metal"]
	if not roots.has(root_id):
		return false
	spirit_root = root_id
	match root_id:
		"wood":
			passive_rate += 1.0
		"fire":
			critical_chance += 0.05
		"water":
			combo_cap += 2
		"earth":
			click_power += 1.0
		"metal":
			prestige_multiplier += 0.1
	mastery_changed.emit()
	return true

func can_tribulation() -> bool:
	return qi >= 500.0 * pow(2.0, tribulation_count)

func tribulation() -> bool:
	if not can_tribulation():
		return false
	var cost := 500.0 * pow(2.0, tribulation_count)
	qi -= cost
	tribulation_count += 1
	if randf() < 0.7:
		tribulation_multiplier += 0.25
		_check_achievements()
		qi_changed.emit(qi)
		return true
	_check_achievements()
	qi_changed.emit(qi)
	return false

func can_do_karma() -> bool:
	return qi >= 100.0

func do_karma() -> bool:
	if not can_do_karma():
		return false
	qi -= 100.0
	karma += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_comprehend() -> bool:
	return qi >= 75.0

func comprehend() -> bool:
	if not can_comprehend():
		return false
	qi -= 75.0
	comprehension_points += 1.0
	comprehension_level = int(comprehension_points / 5.0)
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func choose_spirit_vein(vein_id: String) -> bool:
	if spirit_vein != "none":
		return false
	var veins := ["spring", "peak", "valley"]
	if not veins.has(vein_id):
		return false
	spirit_vein = vein_id
	mastery_changed.emit()
	return true

func can_destiny() -> bool:
	return qi >= 200.0

func destiny() -> bool:
	if not can_destiny():
		return false
	qi -= 200.0
	var roll := randf()
	if roll < 0.33:
		destiny_multiplier += 0.2
	elif roll < 0.66:
		destiny_multiplier += 0.35
	else:
		destiny_multiplier += 0.5
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_open_meridian() -> bool:
	return qi >= 150.0

func open_meridian() -> bool:
	if not can_open_meridian():
		return false
	qi -= 150.0
	meridian_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_craft_talisman() -> bool:
	return qi >= 120.0

func craft_talisman() -> bool:
	if not can_craft_talisman():
		return false
	qi -= 120.0
	talisman_power += 0.1 + 0.05 * float(talisman_forge_level)
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_deploy_formation() -> bool:
	return qi >= 250.0

func deploy_formation() -> bool:
	if not can_deploy_formation():
		return false
	qi -= 250.0
	formation_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_cultivate_aura() -> bool:
	return qi >= 100.0

func cultivate_aura() -> bool:
	if not can_cultivate_aura():
		return false
	qi -= 100.0
	aura_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_cultivate_memory() -> bool:
	return qi >= 120.0

func cultivate_memory() -> bool:
	if not can_cultivate_memory():
		return false
	qi -= 120.0
	memory_level += 1
	memory_multiplier = 1.0 + 0.1 * float(memory_level)
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_temper_body() -> bool:
	return qi >= 180.0

func temper_body() -> bool:
	if not can_temper_body():
		return false
	qi -= 180.0
	body_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_sect_war() -> bool:
	return qi >= 300.0

func sect_war() -> bool:
	if not can_sect_war():
		return false
	qi -= 300.0
	war_level += 1
	add_spiritual_stones(5)
	add_qi(100.0)
	_check_achievements()
	mastery_changed.emit()
	return true

func can_evolve_beast() -> bool:
	return qi >= 250.0

func 	evolve_beast() -> bool:
	if not can_evolve_beast():
		return false
	qi -= 250.0
	beast_evolution_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_cultivate_soul_resonance() -> bool:
	return qi >= 140.0

func cultivate_soul_resonance() -> bool:
	if not can_cultivate_soul_resonance():
		return false
	qi -= 140.0
	soul_resonance_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_gain_dao_insight() -> bool:
	return spiritual_stones >= 3

func gain_dao_insight() -> bool:
	if not can_gain_dao_insight():
		return false
	spend_spiritual_stones(3)
	dao_insight_level += 1
	_check_achievements()
	mastery_changed.emit()
	return true

func can_contribute_sect() -> bool:
	return qi >= 220.0

func contribute_sect() -> bool:
	if not can_contribute_sect():
		return false
	qi -= 220.0
	sect_contribution_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_fuse_beast() -> bool:
	return qi >= 260.0

func fuse_beast() -> bool:
	if not can_fuse_beast():
		return false
	qi -= 260.0
	beast_fusion_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_upgrade_furnace() -> bool:
	return qi >= 170.0

func upgrade_furnace() -> bool:
	if not can_upgrade_furnace():
		return false
	qi -= 170.0
	alchemy_furnace_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_evolve_root() -> bool:
	return qi >= 190.0

func evolve_root() -> bool:
	if not can_evolve_root():
		return false
	qi -= 190.0
	root_evolution_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_sign_soul_contract() -> bool:
	return qi >= 230.0

func sign_soul_contract() -> bool:
	if not can_sign_soul_contract():
		return false
	qi -= 230.0
	soul_contract_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_donate_treasury() -> bool:
	return qi >= 250.0

func 	donate_treasury() -> bool:
	if not can_donate_treasury():
		return false
	qi -= 250.0
	sect_treasury_level += 1
	add_spiritual_stones(5)
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_do_sect_mission() -> bool:
	return qi >= 160.0

func do_sect_mission() -> bool:
	if not can_do_sect_mission():
		return false
	qi -= 160.0
	sect_mission_level += 1
	add_spiritual_stones(4)
	add_qi(80.0)
	_check_achievements()
	mastery_changed.emit()
	return true

func can_raid_dungeon() -> bool:
	return qi >= 220.0

func raid_dungeon() -> bool:
	if not can_raid_dungeon():
		return false
	qi -= 220.0
	dungeon_raid_level += 1
	add_spiritual_stones(6)
	add_qi(120.0)
	_check_achievements()
	mastery_changed.emit()
	return true

func can_reforge_artifact() -> bool:
	return qi >= 260.0

func reforge_artifact() -> bool:
	if not can_reforge_artifact():
		return false
	qi -= 260.0
	artifact_reforge_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_ascend_root() -> bool:
	return qi >= 240.0

func 	ascend_root() -> bool:
	if not can_ascend_root():
		return false
	qi -= 240.0
	root_ascension_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_gain_heavenly_dao() -> bool:
	return spiritual_stones >= 4

func gain_heavenly_dao() -> bool:
	if not can_gain_heavenly_dao():
		return false
	spend_spiritual_stones(4)
	heavenly_dao_level += 1
	_check_achievements()
	mastery_changed.emit()
	return true

func can_ascend_soul() -> bool:
	return qi >= 240.0

func ascend_soul() -> bool:
	if not can_ascend_soul():
		return false
	qi -= 240.0
	soul_ascension_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_invest_sect_fund() -> bool:
	return qi >= 200.0

func invest_sect_fund() -> bool:
	if not can_invest_sect_fund():
		return false
	qi -= 200.0
	sect_fund_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_bond_beast() -> bool:
	return qi >= 220.0

func bond_beast() -> bool:
	if not can_bond_beast():
		return false
	qi -= 220.0
	beast_bond_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_purify_karma() -> bool:
	return qi >= 180.0

func purify_karma() -> bool:
	if not can_purify_karma():
		return false
	qi -= 180.0
	karma_purification_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_read_destiny() -> bool:
	return spiritual_stones >= 4

func read_destiny() -> bool:
	if not can_read_destiny():
		return false
	spend_spiritual_stones(4)
	destiny_reading_level += 1
	_check_achievements()
	mastery_changed.emit()
	return true

func can_deepen_meditation() -> bool:
	return qi >= 200.0

func deepen_meditation() -> bool:
	if not can_deepen_meditation():
		return false
	qi -= 200.0
	meditation_deepening_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_endure_tribulation() -> bool:
	return qi >= 220.0

func endure_tribulation() -> bool:
	if not can_endure_tribulation():
		return false
	qi -= 220.0
	tribulation_endurance_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_gain_celestial_comprehension() -> bool:
	return qi >= 240.0

func gain_celestial_comprehension() -> bool:
	if not can_gain_celestial_comprehension():
		return false
	qi -= 240.0
	celestial_comprehension_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_refine_spirit_vein() -> bool:
	return spiritual_stones >= 4

func refine_spirit_vein() -> bool:
	if not can_refine_spirit_vein():
		return false
	spend_spiritual_stones(4)
	spirit_vein_refinement_level += 1
	_check_achievements()
	mastery_changed.emit()
	return true

func can_forge_elixir() -> bool:
	return qi >= 200.0

func forge_elixir() -> bool:
	if not can_forge_elixir():
		return false
	qi -= 200.0
	elixir_forge_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_transcend_meditation() -> bool:
	return qi >= 220.0

func transcend_meditation() -> bool:
	if not can_transcend_meditation():
		return false
	qi -= 220.0
	meditation_transcendente_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_forge_talisman() -> bool:
	return qi >= 200.0

func forge_talisman() -> bool:
	if not can_forge_talisman():
		return false
	qi -= 200.0
	talisman_forge_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_ascend_dao() -> bool:
	return qi >= 240.0

func ascend_dao() -> bool:
	if not can_ascend_dao():
		return false
	qi -= 240.0
	dao_ascension_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_refine_armor() -> bool:
	return qi >= 200.0

func refine_armor() -> bool:
	if not can_refine_armor():
		return false
	qi -= 200.0
	armor_refinement_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_refine_weapon() -> bool:
	return qi >= 200.0

func refine_weapon() -> bool:
	if not can_refine_weapon():
		return false
	qi -= 200.0
	weapon_refinement_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_supreme_meditate() -> bool:
	return qi >= 240.0

func supreme_meditate() -> bool:
	if not can_supreme_meditate():
		return false
	qi -= 240.0
	supreme_meditation_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_forge_rune() -> bool:
	return spiritual_stones >= 4

func forge_rune() -> bool:
	if not can_forge_rune():
		return false
	spend_spiritual_stones(4)
	rune_forge_level += 1
	_check_achievements()
	mastery_changed.emit()
	return true

func can_ascend_spirit() -> bool:
	return qi >= 240.0

func ascend_spirit() -> bool:
	if not can_ascend_spirit():
		return false
	qi -= 240.0
	spirit_ascension_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_absorb_essence() -> bool:
	return qi >= 240.0

func absorb_essence() -> bool:
	if not can_absorb_essence():
		return false
	qi -= 240.0
	essence_absorption_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_refine_jewel() -> bool:
	return qi >= 200.0

func refine_jewel() -> bool:
	if not can_refine_jewel():
		return false
	qi -= 200.0
	jewel_refinement_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_forge_shield() -> bool:
	return qi >= 220.0

func forge_shield() -> bool:
	if not can_forge_shield():
		return false
	qi -= 220.0
	shield_forge_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_ascend_realm() -> bool:
	return spiritual_stones >= 4

func ascend_realm() -> bool:
	if not can_ascend_realm():
		return false
	spend_spiritual_stones(4)
	realm_ascension_level += 1
	_check_achievements()
	mastery_changed.emit()
	return true

func can_harmonize_dao() -> bool:
	return qi >= 260.0

func harmonize_dao() -> bool:
	if not can_harmonize_dao():
		return false
	qi -= 260.0
	dao_harmony_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_refine_helmet() -> bool:
	return qi >= 210.0

func refine_helmet() -> bool:
	if not can_refine_helmet():
		return false
	qi -= 210.0
	helmet_refinement_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_plant_herb_garden() -> bool:
	return qi >= 180.0

func herb_garden_yield() -> int:
	return 1 + herb_garden_level

func herb_gain_multiplier() -> float:
	return _helper.herb_gain_multiplier()

func plant_herb_garden() -> bool:
	if not can_plant_herb_garden():
		return false
	qi -= 180.0
	herb_garden_level += 1
	materials["herb"] = int(materials.get("herb", 0)) + herb_garden_yield()
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_toll_serenity_bell() -> bool:
	return qi >= 220.0

func serenity_bell_discount() -> float:
	return min(0.2, 0.01 * float(serenity_bell_level))

func toll_serenity_bell() -> bool:
	if not can_toll_serenity_bell():
		return false
	qi -= 220.0
	serenity_bell_level += 1
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func can_fill_moon_chalice() -> bool:
	return spiritual_stones >= 5

func moon_chalice_bonus() -> float:
	return 0.5 * float(moon_chalice_level)

func effective_combo_window() -> float:
	return combo_window + moon_chalice_bonus()

func fill_moon_chalice() -> bool:
	if not can_fill_moon_chalice():
		return false
	spend_spiritual_stones(5)
	moon_chalice_level += 1
	_check_achievements()
	mastery_changed.emit()
	return true

func can_store_reliquary_qi() -> bool:
	return qi >= 160.0 and reliquary_stored <= 0.0

func reliquary_payout() -> float:
	return reliquary_stored * 1.05

func store_reliquary_qi() -> bool:
	if not can_store_reliquary_qi():
		return false
	# Deposito fixo: o saldo nao muda o valor guardado nem o lucro.
	qi -= 160.0
	reliquary_stored = 160.0
	reliquary_ready_at = Time.get_unix_time_from_system() + 60.0
	_check_achievements()
	qi_changed.emit(qi)
	mastery_changed.emit()
	return true

func reliquary_seconds_left() -> int:
	return maxi(0, int(ceil(reliquary_ready_at - Time.get_unix_time_from_system())))

func can_withdraw_reliquary() -> bool:
	return reliquary_stored > 0.0 and reliquary_ready_at <= Time.get_unix_time_from_system()

func withdraw_reliquary() -> bool:
	if not can_withdraw_reliquary():
		return false
	var payout := reliquary_payout()
	reliquary_stored = 0.0
	reliquary_ready_at = 0.0
	add_qi(payout)
	mastery_changed.emit()
	return true

func toggle_theme() -> void:
	theme_mode = "light" if theme_mode == "dark" else "dark"
	apply_theme()

func apply_theme() -> void:
	if not is_inside_tree():
		return
	apply_accessibility()

func _accessibility_modulate() -> Color:
	var mod := Color(0.92, 0.92, 0.95, 1.0) if theme_mode != "light" else Color(1.0, 1.0, 1.0, 1.0)
	if high_contrast:
		mod = mod * Color(1.15, 1.15, 1.15, 1.0)
	match colorblind_mode:
		"protanopia":
			mod = mod * Color(1.0, 0.85, 0.85, 1.0)
		"deuteranopia":
			mod = mod * Color(0.85, 1.0, 0.85, 1.0)
		"tritanopia":
			mod = mod * Color(0.85, 0.85, 1.0, 1.0)
		_:
			pass
	return mod

func apply_accessibility() -> void:
	if not is_inside_tree():
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	if scene is CanvasItem:
		(scene as CanvasItem).modulate = _accessibility_modulate()
	var tela := scene as Control
	if tela == null:
		return
	var labels := tela.find_children("*", "Label", true, false)
	if labels.is_empty():
		return
	for node in labels:
		var label := node as Label
		if label == null:
			continue
		if not label.has_meta("_base_font_size"):
			label.set_meta("_base_font_size", label.get_theme_font_size("font_size"))
		var base := float(label.get_meta("_base_font_size"))
		label.add_theme_font_size_override("font_size", int(round(base * text_scale)))

func record_qi_history() -> void:
	qi_history.append(qi)
	if qi_history.size() > 20:
		qi_history.pop_front()
