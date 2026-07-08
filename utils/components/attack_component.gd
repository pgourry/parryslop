class_name AttackComponent extends Node2D

@export var target: Node2D = null
@export var attacker_sprite: AnimatedSprite2D = null
@export var health_damage := 10
@export var stamina_damage := 10

@onready var attack_timer: Timer = %AttackTimer


func attack(cooldown: float = 0.0) -> void:
	assert(target != null, "Attack was initiated without a target")
	if target == null:
		return
	
	if attacker_sprite != null:
		var direction := global_position.direction_to(target.global_position)
		attacker_sprite.flip_h = direction.x < 0.0
	
	if cooldown > 0.0:
		attack_timer.start(cooldown)
