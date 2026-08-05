extends Node

enum UPGRADE_TYPE {
	SKILL,
	ITEM,
	STAT,
	LEFTOVER
}

const SKILL_AURA = preload("uid://c7dgmro8h6o1")
const SKILL_RAGE_OF_THE_DEITIES = preload("uid://d1h3lm46j62vw")
const STAT_ATTACK = preload("uid://b3hsih611s2lu")
const STAT_HEALTH = preload("uid://tgug7m8ed2ts")
const LEFTOVER_MONEY = preload("uid://bsyvomom366vh")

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
