class_name StatUpgrade extends Upgrade

enum STATS {
	ATTACK,
	SPEED,
	HEALTH
}

@export var stat: STATS = STATS.ATTACK
@export var increase_amount := 0.1


func apply(entity: Node2D, _level: int) -> void:
	match stat:
		STATS.ATTACK:
			var entity_attack_component: AttackComponent = Components.get_component(entity, "AttackComponent")
			if entity_attack_component != null:
				entity_attack_component.health_damage_multiplier += increase_amount
		STATS.HEALTH:
			var entity_health_component: HealthComponent = Components.get_component(entity, "HealthComponent")
			if entity_health_component != null:
				entity_health_component.max_health += int(increase_amount)
				entity_health_component.health += int(increase_amount)


func get_level_text(_level: int) -> String:
	return ""
