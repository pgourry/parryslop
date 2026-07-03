class_name GameEntity extends CharacterBody2D

@export_subgroup("Stats")
@export var max_health := 100: set = _set_max_health
@export var speed := 70.0
@export_subgroup("Physics")
@export var acceleration := 700.0
@export var deceleration := 900.0

var health := max_health: set = _set_health


func _set_max_health(value: int) -> void:
	max_health = value


func _set_health(value: int) -> void:
	health = clampi(value, 0, max_health)


func take_damage(amount: int) -> void:
	health -= amount
