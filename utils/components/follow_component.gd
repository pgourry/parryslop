class_name FollowComponent extends Node2D

@export var velocity_component: VelocityComponent
@export var target: Node2D
@export var sprite: AnimatedSprite2D


func _ready() -> void:
	assert(velocity_component != null)


func follow(delta: float) -> void:
	var direction := global_position.direction_to(target.global_position)
	velocity_component.accelerate(direction, delta)
	if sprite != null:
		sprite.flip_h = direction.x < 0.0
