class_name HealthComponent extends Node

@export var max_health := 100: set = _set_max_health

signal was_hurt
signal died

var health := max_health: set = _set_health


func _set_max_health(value: int) -> void:
	max_health = value


func _set_health(value: int) -> void:
	health = clampi(value, 0, max_health)


func take_damage(amount: int, display_damage: bool = false) -> void:
	if amount <= 0:
		return
	
	health -= amount
	
	if display_damage:
		var damage_indicator: DamageIndicator = preload("uid://2i0x1nj6lcx8").instantiate()
		add_child(damage_indicator)
		damage_indicator.display(amount)
	
	if health > 0:
		was_hurt.emit()
	else:
		died.emit()
