class_name HealthComponent extends Node

@export var health_ui: ProgressBar = null
@export var max_health := 100: set = _set_max_health
@export var invincibility_time := 0.0
@export var shows_damage_numbers := true

signal was_hurt
signal died

var health := max_health: set = _set_health
var invincibility_timer := Timer.new()


func _ready() -> void:
	await owner.ready
	
	_setup_timer()
	_set_max_health(max_health)
	_set_health(health)


func _set_max_health(value: int) -> void:
	max_health = value
	
	if health_ui != null:
		health_ui.max_value = max_health
	
	if owner is Player:
		InGameUI.max_health = max_health


func _set_health(value: int) -> void:
	health = clampi(value, 0, max_health)
	
	if health <= 0:
		died.emit()
	
	if health_ui != null:
		health_ui.value = health
	
	if owner is Player:
		InGameUI.health = health


func _setup_timer() -> void:
	invincibility_timer.one_shot = true
	add_child(invincibility_timer)


func take_damage(amount: int) -> void:
	if amount <= 0 or not invincibility_timer.is_stopped():
		return
	
	health -= amount
	
	if invincibility_time > 0.0:
		invincibility_timer.start(invincibility_time)
	
	if shows_damage_numbers:
		var damage_indicator: DamageIndicator = preload("uid://2i0x1nj6lcx8").instantiate()
		owner.add_child(damage_indicator)
		damage_indicator.display(amount)
	
	if health > 0:
		was_hurt.emit()
