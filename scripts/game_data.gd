extends RefCounted

const STAGES_3 := ["Initial", "Intermediate", "Final"]

const REALMS := [
	{"name": "Qi Condensation", "max_level": 13, "breakthrough_cost": 100.0, "multiplier": 2.0, "stages": []},
	{"name": "Foundation Establishment", "max_level": 3, "breakthrough_cost": 1000.0, "multiplier": 3.0, "stages": STAGES_3},
	{"name": "Core Formation", "max_level": 3, "breakthrough_cost": 10000.0, "multiplier": 5.0, "stages": STAGES_3},
	{"name": "Nascent Soul", "max_level": 3, "breakthrough_cost": 100000.0, "multiplier": 8.0, "stages": STAGES_3},
	{"name": "Divine Transformation", "max_level": 3, "breakthrough_cost": 1000000.0, "multiplier": 12.0, "stages": STAGES_3},
	{"name": "Void Refinement", "max_level": 3, "breakthrough_cost": 10000000.0, "multiplier": 20.0, "stages": STAGES_3},
	{"name": "Body Integration", "max_level": 3, "breakthrough_cost": 100000000.0, "multiplier": 35.0, "stages": STAGES_3},
	{"name": "Grand Ascension", "max_level": 3, "breakthrough_cost": 1000000000.0, "multiplier": 50.0, "stages": STAGES_3},
	{"name": "Tribulation Transcendence", "max_level": 1, "breakthrough_cost": 10000000000.0, "multiplier": 80.0, "stages": []},
	{"name": "True Immortal", "max_level": 4, "breakthrough_cost": 100000000000.0, "multiplier": 120.0, "stages": ["Initial", "Intermediate", "Final", "Peak"]},
	{"name": "Golden Immortal", "max_level": 3, "breakthrough_cost": 1000000000000.0, "multiplier": 180.0, "stages": STAGES_3},
	{"name": "Taiyi Jade Immortal", "max_level": 3, "breakthrough_cost": 10000000000000.0, "multiplier": 250.0, "stages": STAGES_3},
	{"name": "Great Luo", "max_level": 3, "breakthrough_cost": 100000000000000.0, "multiplier": 350.0, "stages": STAGES_3},
	{"name": "Dao Ancestor", "max_level": 1, "breakthrough_cost": 1000000000000000.0, "multiplier": 500.0, "stages": []},
]

const UPGRADES := {
	"click_power": {"name": "Click Power", "base_cost": 10.0, "cost_scale": 1.5, "max_level": 50},
	"passive_rate": {"name": "Passive Rate", "base_cost": 25.0, "cost_scale": 1.6, "max_level": 50},
	"sect_bonus": {"name": "Sect Bonus", "base_cost": 100.0, "cost_scale": 1.8, "max_level": 20},
	"auto_clicker": {"name": "Auto Clicker", "base_cost": 50.0, "cost_scale": 1.5, "max_level": 50},
	"offline_cap": {"name": "Offline Cap", "base_cost": 200.0, "cost_scale": 2.0, "max_level": 10},
	"tech_fireball": {"name": "Fireball Art", "base_cost": 150.0, "cost_scale": 1.7, "max_level": 20},
	"tech_sword_art": {"name": "Sword Art", "base_cost": 300.0, "cost_scale": 1.9, "max_level": 20},
}

const SHOP_ITEMS := {
	"sword": {"name": "Iron Sword", "cost": 50.0, "effect": "click", "value": 2.0},
	"armor": {"name": "Spirit Armor", "cost": 100.0, "effect": "passive", "value": 1.5},
	"ring": {"name": "Qi Ring", "cost": 200.0, "effect": "multiplier", "value": 1.2},
}

const TECHNIQUES := {
	"fireball": {"name": "Fireball", "cost": 100.0, "click_bonus": 1.0, "passive_bonus": 0.0},
	"sword_art": {"name": "Sword Art", "cost": 200.0, "click_bonus": 0.0, "passive_bonus": 1.0},
	"meditation": {"name": "Meditation", "cost": 300.0, "click_bonus": 0.5, "passive_bonus": 0.5},
}

const PILL_RECIPES := {
	"qi_pill": {"name": "Qi Pill", "materials": {"herb": 2, "essence": 1}, "effect": "qi", "value": 50.0},
	"breakthrough_pill": {"name": "Breakthrough Pill", "materials": {"stone": 3, "essence": 2}, "effect": "breakthrough", "value": 1.0},
}

const MONSTER_RARITIES := ["common", "uncommon", "rare", "epic", "legendary"]

const ICON_PATHS := {
	"cultivate": "res://assets/images/icon_cultivate.png",
	"level_up": "res://assets/images/icon_level_up.png",
	"breakthrough": "res://assets/images/icon_breakthrough.png",
	"prestige": "res://assets/images/icon_prestige.png",
	"tournament": "res://assets/images/icon_tournament.png",
	"ruins": "res://assets/images/icon_ruins.png",
	"shop": "res://assets/images/icon_shop.png",
	"pill": "res://assets/images/icon_pill.png",
	"library": "res://assets/images/icon_library.png",
	"dungeon": "res://assets/images/icon_dungeon.png",
	"capture": "res://assets/images/icon_capture.png",
	"settings": "res://assets/images/icon_settings.png",
	"realm_path": "res://assets/images/icon_realm_path.png",
	"sword": "res://assets/images/item_sword.png",
	"armor": "res://assets/images/item_armor.png",
	"ring": "res://assets/images/item_ring.png",
	"qi_pill": "res://assets/images/pill_qi.png",
	"breakthrough_pill": "res://assets/images/pill_breakthrough.png",
	"herb": "res://assets/images/mat_herb.png",
	"stone": "res://assets/images/mat_stone.png",
	"essence": "res://assets/images/mat_essence.png",
	"fireball": "res://assets/images/tech_fireball.jpg",
	"sword_art": "res://assets/images/tech_sword_art.png",
	"meditation": "res://assets/images/tech_meditation.png",
	"click": "res://assets/images/up_click.png",
	"click_power": "res://assets/images/up_click.png",
	"passive": "res://assets/images/up_passive.png",
	"passive_rate": "res://assets/images/up_passive.png",
	"sect": "res://assets/images/up_sect.png",
	"sect_bonus": "res://assets/images/up_sect.png",
	"auto_clicker": "res://assets/images/up_auto.png",
	"offline_cap": "res://assets/images/up_offline.png",
	"tech_fireball": "res://assets/images/tech_fireball.jpg",
	"tech_sword_art": "res://assets/images/tech_sword_art.png",
	"beast_icon": "res://assets/images/beast_icon.jpg",
	"common": "res://assets/images/monster_common.png",
	"uncommon": "res://assets/images/monster_uncommon.png",
	"rare": "res://assets/images/monster_rare.png",
	"epic": "res://assets/images/monster_epic.png",
	"legendary": "res://assets/images/monster_legendary.png",
	"first_click": "res://assets/images/ach_first_click.png",
	"qi_100": "res://assets/images/ach_qi_100.png",
	"qi_1000": "res://assets/images/ach_qi_1000.png",
	"first_disciple": "res://assets/images/ach_disciple.png",
	"first_upgrade": "res://assets/images/ach_upgrade.png",
	"ach_breakthrough": "res://assets/images/ach_breakthrough.png",
	"panel_frame": "res://assets/images/panel_frame.png",
	"progress_bar_fill": "res://assets/images/progress_bar_fill.png",
	"slot_icon": "res://assets/images/slot_icon.png",
	"daily_reward": "res://assets/images/icon_daily_reward.png",
	"critical_hit": "res://assets/images/icon_critical_hit.png",
	"spiritual_stone": "res://assets/images/icon_spiritual_stone.png",
	"random_event": "res://assets/images/icon_random_event.png",
	"stats": "res://assets/images/icon_stats.png",
	"daily_quest": "res://assets/images/icon_daily_quest.png",
	"equipment": "res://assets/images/icon_equipment.png",
	"achievement": "res://assets/images/icon_achievement.png",
	"reincarnation": "res://assets/images/icon_reincarnation.png",
	"meditate": "res://assets/images/icon_meditation.png",
	"spirit_root": "res://assets/images/icon_spirit_root.png",
	"tribulation": "res://assets/images/icon_tribulation.png",
	"karma": "res://assets/images/icon_karma.png",
	"comprehension": "res://assets/images/icon_comprehension.png",
	"spirit_vein": "res://assets/images/icon_spirit_vein.png",
	"destiny": "res://assets/images/icon_destiny.png",
	"meridian": "res://assets/images/icon_meridian.png",
	"talisman": "res://assets/images/icon_talisman.png",
	"formation": "res://assets/images/icon_formation.png",
	"aura": "res://assets/images/icon_aura.png",
	"memory": "res://assets/images/icon_memory.png",
	"body": "res://assets/images/icon_body.png",
	"war": "res://assets/images/icon_war.png",
	"beast_evolution": "res://assets/images/icon_beast_evolution.png",
	"soul_resonance": "res://assets/images/icon_soul_resonance.png",
	"dao_insight": "res://assets/images/icon_dao_insight.png",
	"sect_contribution": "res://assets/images/icon_sect_contribution.png",
	"beast_fusion": "res://assets/images/icon_beast_fusion.png",
	"alchemy_furnace": "res://assets/images/icon_alchemy_furnace.png",
	"root_evolution": "res://assets/images/icon_root_evolution.png",
	"soul_contract": "res://assets/images/icon_soul_contract.png",
	"sect_treasury": "res://assets/images/icon_sect_treasury.png",
	"sect_mission": "res://assets/images/icon_sect_mission.png",
	"dungeon_raid": "res://assets/images/icon_dungeon_raid.png",
	"artifact_reforge": "res://assets/images/icon_artifact_reforge.png",
	"root_ascension": "res://assets/images/icon_root_ascension.png",
	"heavenly_dao": "res://assets/images/icon_heavenly_dao.png",
	"soul_ascension": "res://assets/images/icon_soul_ascension.png",
	"sect_fund": "res://assets/images/icon_sect_fund.png",
	"beast_bond": "res://assets/images/icon_beast_bond.png",
	"karma_purification": "res://assets/images/icon_karma_purification.png",
	"destiny_reading": "res://assets/images/icon_destiny_reading.png",
	"meditation_deepening": "res://assets/images/icon_meditation_deepening.png",
	"tribulation_endurance": "res://assets/images/icon_tribulation_endurance.png",
}

const PRESTIGE_TIERS := {
	"tier_passive": {"name": "Tier Passive", "cost": 1, "effect": "passive", "value": 0.5},
	"tier_click": {"name": "Tier Click", "cost": 1, "effect": "click", "value": 1.0},
	"tier_crit": {"name": "Tier Crit", "cost": 2, "effect": "crit", "value": 0.05},
}

const ACHIEVEMENTS := {
	"first_click": {"qi": 1.0},
	"qi_100": {"qi": 100.0},
	"qi_1000": {"qi": 1000.0},
	"first_disciple": {"disciples": 1},
	"first_upgrade": {"upgrades": 1},
	"ach_breakthrough": {"realm": 1},
	"equipment_2": {"equipment": 2, "reward_qi": 100.0, "reward_stones": 2},
	"beasts_5": {"beasts": 5, "reward_qi": 300.0},
	"quests_3": {"quests": 3, "reward_qi": 200.0, "reward_mult": 0.1},
	"stones_25": {"stones": 25, "reward_qi": 150.0},
	"realm_12": {"realm": 12, "reward_qi": 500.0, "reward_mult": 0.2},
}

const SKILL_TREE := {
	"sk_click": {"name": "Skill Click", "cost_qi": 100.0, "effect": "click", "value": 2.0},
	"sk_passive": {"name": "Skill Passive", "cost_qi": 100.0, "effect": "passive", "value": 2.0},
	"sk_crit": {"name": "Skill Crit", "cost_stones": 5, "effect": "crit", "value": 0.05},
		"sk_combo": {"name": "Skill Combo", "cost_stones": 5, "effect": "combo", "value": 2},
}

const EQUIPMENT := {
	"jade_sword": {"name": "Jade Sword", "slot": "weapon", "cost_qi": 200.0, "cost_stones": 2, "effect": "click", "value": 2.0},
	"spirit_armor": {"name": "Spirit Armor", "slot": "armor", "cost_qi": 300.0, "cost_stones": 3, "effect": "passive", "value": 1.0},
	"qi_ring": {"name": "Qi Ring", "slot": "ring", "cost_qi": 150.0, "cost_stones": 1, "effect": "multiplier", "value": 1.1},
	"disciple_amulet": {"name": "Disciple Amulet", "slot": "amulet", "cost_qi": 400.0, "cost_stones": 5, "effect": "disciple", "value": 0.5},
}
