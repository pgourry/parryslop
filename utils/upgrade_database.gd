extends Node

enum UPGRADE_TYPE {
	SKILL,
	ITEM,
	STAT,
	LEFTOVER
}

var SKILL_AURA: Upgrade = load("uid://c7dgmro8h6o1")
var SKILL_RAGE_OF_THE_DEITIES: Upgrade = load("uid://d1h3lm46j62vw")
var STAT_ATTACK: Upgrade = load("uid://b3hsih611s2lu")
var STAT_HEALTH: Upgrade = load("uid://tgug7m8ed2ts")
var LEFTOVER_MONEY: Upgrade = load("uid://bsyvomom366vh")

var upgrade_type_probabilities: Dictionary[UPGRADE_TYPE, float] = {
	UPGRADE_TYPE.SKILL: 0.45,
	UPGRADE_TYPE.ITEM: 0.45,
	UPGRADE_TYPE.STAT: 0.1
}

var upgrades: Array[Upgrade] = [
	SKILL_AURA,
	SKILL_RAGE_OF_THE_DEITIES,
	STAT_ATTACK,
	STAT_HEALTH,
	LEFTOVER_MONEY
]


func get_available_upgrades() -> Array[Upgrade]:
	var filter: Callable = func(upgrade: Upgrade) -> bool:
		return upgrade.unlocked
	
	return upgrades.filter(filter)
