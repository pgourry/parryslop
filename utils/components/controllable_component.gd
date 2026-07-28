class_name ControllableComponent extends Node

@export var velocity_component: VelocityComponent = null
@export var animation_component: AnimationComponent = null
@export var sprite_position: Node2D = null


func _ready() -> void:
	assert(velocity_component != null, "ControllableComponent needs a VelocityComponent")


func process_movement(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var is_moving := direction.length() > 0.0
	if is_moving:
		velocity_component.accelerate(direction, delta)
	else:
		velocity_component.decelerate(delta)
	
	if animation_component == null:
		return
	
	if is_moving:
		animation_component.play("walk")
		if sprite_position != null and direction.x != 0.0:
			sprite_position.scale.x = sign(direction.x)
	else:
		animation_component.play("idle")
