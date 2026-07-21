class_name AttackComponent extends Node

@export var base_health_damage := 10
@export var health_damage_multiplier := 1.0
@export var base_stamina_damage := 10.0
@export var stamina_damage_multiplier := 1.0
@export var push_strength := 300.0

signal attacked(target: Node2D)


func deal_health_damage(target: Node2D) -> void:
	var target_health_component: HealthComponent = Components.get_component(target, "HealthComponent")
	if target_health_component != null:
		target_health_component.take_damage(ceili(base_health_damage * health_damage_multiplier))
		attacked.emit(target)


func deal_stamina_damage(target: Node2D) -> void:
	var target_stamina_component: StaminaComponent = Components.get_component(target, "StaminaComponent")
	if target_stamina_component != null:
		target_stamina_component.take_damage(ceili(base_stamina_damage * stamina_damage_multiplier))


func push(target: Node2D, direction: Vector2) -> void:
	var target_velocity: VelocityComponent = Components.get_component(target, "VelocityComponent")
	if target_velocity != null:
		target_velocity.add_velocity(push_strength * direction)
