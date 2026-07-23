class_name UpgradesComponent extends Node2D

@export var upgrades: Dictionary[Upgrade, int] = {}


func apply_upgrade(new_upgrade: Upgrade) -> void:
	if not new_upgrade in upgrades:
		new_upgrade.apply(owner, 1)
		upgrades[new_upgrade] = 1
		if owner is Player:
			InGameUI.add_upgrade(new_upgrade)
	else:
		upgrades[new_upgrade] += 1
		new_upgrade.apply(owner, upgrades[new_upgrade])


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
