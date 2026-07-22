class_name FollowComponent extends Node2D

@export var velocity_component: VelocityComponent
@export var target: Node2D
@export var sprite_position: Node2D
@export var min_radius := 70.0


func _ready() -> void:
	assert(velocity_component != null, "FollowComponent needs a VelocityComponent")


func follow(delta: float) -> void:
	if target == null:
		return
	
	var direction := global_position.direction_to(target.global_position)
	
	face_direction(direction)
	
	var distance := global_position.distance_to(target.global_position)
	if distance < min_radius:
		direction = -direction
	
	velocity_component.accelerate(direction, delta)


func face_direction(direction: Vector2) -> void:
	if sprite_position != null and direction.x != 0.0:
		sprite_position.scale.x = sign(direction.x)


func look_at_target() -> void:
	var direction := global_position.direction_to(target.global_position)
	face_direction(direction)
