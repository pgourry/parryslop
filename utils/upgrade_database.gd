extends Node

enum UPGRADE_TYPE {
	WEAPON,
	ITEM,
	STAT,
	LEFTOVER
}

var upgrade_type_probabilities: Dictionary[UPGRADE_TYPE, float] = {
	UPGRADE_TYPE.WEAPON: 0.45,
	UPGRADE_TYPE.ITEM: 0.45,
	UPGRADE_TYPE.STAT: 0.1
}

var upgrades: Array[Upgrade] = [
	preload("uid://b3hsih611s2lu")
]


func get_available_upgrades() -> Array[Upgrade]:
	var filter: Callable = func(upgrade: Upgrade) -> bool:
		return upgrade.unlocked
	
	return upgrades.filter(filter)
