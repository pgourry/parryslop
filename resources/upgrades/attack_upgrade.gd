class_name AttackUpgrade extends Upgrade

@export var damage_increase_percentage := 0.1


func apply(entity: Node2D, _level: int) -> void:
	var entity_attack_component: AttackComponent = Components.get_component(entity, "AttackComponent")
	if entity_attack_component != null:
		entity_attack_component.health_damage_multiplier += damage_increase_percentage
