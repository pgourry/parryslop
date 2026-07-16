extends Node

enum UPGRADE_TYPE {
	WEAPON,
	ITEM,
	STAT,
	LEFTOVER
}

enum WEAPON_UPGRADE {
	
}

enum ITEM_UPGRADE {
	
}

enum STAT_UPGRADE {
	ATTACKUP,
	SPEEDUP
}

enum LEFTOVER_UPGRADE {
	MONEY,
	HEALTH
}

var weapon_upgrades: Dictionary[WEAPON_UPGRADE, Upgrade] = {}

var item_upgrades: Dictionary[ITEM_UPGRADE, Upgrade] = {}

var stat_upgrades: Dictionary[STAT_UPGRADE, Upgrade] = {
	STAT_UPGRADE.ATTACKUP: preload("uid://b3hsih611s2lu")
}

var leftover_upgrades: Dictionary[LEFTOVER_UPGRADE, Upgrade] = {}


func get_available_upgrades_by_type(upgrade_type: UPGRADE_TYPE) -> Array[Upgrade]:
	var filter: Callable = func(upgrade: Upgrade) -> bool:
		return upgrade.unlocked
	
	match upgrade_type:
		UPGRADE_TYPE.WEAPON:
			return weapon_upgrades.values().filter(filter)
		UPGRADE_TYPE.ITEM:
			return item_upgrades.values().filter(filter)
		UPGRADE_TYPE.STAT:
			return stat_upgrades.values().filter(filter)
		UPGRADE_TYPE.LEFTOVER:
			return leftover_upgrades.values().filter(filter)
		_:
			return []


func get_all_available_upgrades() -> Dictionary[UPGRADE_TYPE, Array]:
	var available_upgrades: Dictionary[UPGRADE_TYPE, Array] = {}
	for upgrade_type in UPGRADE_TYPE:
		var type_upgrades := get_available_upgrades_by_type(UPGRADE_TYPE[upgrade_type])
		if not type_upgrades.is_empty():
			available_upgrades[UPGRADE_TYPE[upgrade_type]] = type_upgrades
	
	return available_upgrades


func pop_random_upgrade(type_probabilities: Dictionary[UPGRADE_TYPE, float], type_upgrades: Dictionary[UPGRADE_TYPE, Array]) -> Upgrade:
	var total_probability := 0.0
	for upgrade_type in type_probabilities:
		if upgrade_type in type_upgrades:
			total_probability += type_probabilities[upgrade_type]
	
	var random_type_result := randf() * total_probability
	var probability_sum := 0.0
	for upgrade_type in type_upgrades:
		probability_sum += type_probabilities[upgrade_type]
		if random_type_result <= probability_sum and type_upgrades[upgrade_type].size() > 0:
			return type_upgrades[upgrade_type].pop_at(randi() % type_upgrades[upgrade_type].size())
	
	return get_available_upgrades_by_type(UPGRADE_TYPE.LEFTOVER).pick_random()
