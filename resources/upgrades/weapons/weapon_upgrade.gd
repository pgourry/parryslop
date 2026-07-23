class_name WeaponUpgrade extends Upgrade

@export var weapon_scene: PackedScene = null


func apply(entity: Node2D, level: int) -> void:
	var upgrades_component: UpgradesComponent = Components.get_component(entity, "UpgradesComponent")
	if upgrades_component == null:
		return
	
	var weapon = weapon_scene.instantiate()
	if not upgrades_component.has_upgrade(upgrade_name):
		entity.add_child(weapon)
	else:
		var script: Script = weapon.get_script()
		if script != null:
			for child in entity.get_children():
				if is_instance_of(child, script):
					var level_component: LevelComponent = Components.get_component(child, "LevelComponent")
					if level_component != null:
						level_component.level = level
		
		weapon.free()
