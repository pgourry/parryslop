class_name FollowComponent extends Node2D

@export var velocity_component: VelocityComponent
@export var target: Node2D
@export var sprite: AnimatedSprite2D
@export var min_radius := 70.0


func _ready() -> void:
	assert(velocity_component != null, "FollowComponent needs a VelocityComponent")


func follow(delta: float) -> void:
	if target == null:
		return
	
	var direction := global_position.direction_to(target.global_position)
	
	if sprite != null:
		sprite.flip_h = direction.x < 0.0
	
	var distance := global_position.distance_to(target.global_position)
	if distance < min_radius:
		direction = -direction
	
	velocity_component.accelerate(direction, delta)
