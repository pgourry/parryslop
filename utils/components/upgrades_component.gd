class_name UpgradesComponent extends Node2D

@export var upgrades: Dictionary[Upgrade, int] = {}


func add_upgrade(new_upgrade: Upgrade) -> void:
	if new_upgrade in upgrades:
		return
	
	new_upgrade.apply(owner, 1)
	upgrades[new_upgrade] = 1


func level_up_upgrade(upgrade: Upgrade) -> void:
	if not upgrade in upgrades:
		return
	
	upgrades[upgrade] += 1
	upgrade.apply(owner, upgrades[upgrade])


func get_non_maxed_upgrades() -> Array[Upgrade]:
	var filter: Callable = (func(upgrade: Upgrade) -> bool:
		return upgrade.max_level > 0 and upgrades[upgrade] < upgrade.max_level
	)
	
	return upgrades.keys().filter(filter)


func has_upgrade(upgrade_name: String) -> bool:
	for upgrade in upgrades:
		if upgrade.upgrade_name == upgrade_name:
			return true
	
	return false


func get_upgrade_level(upgrade: Upgrade) -> int:
	if upgrade in upgrades:
		return upgrades[upgrade]
	
	return -1
