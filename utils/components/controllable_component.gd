class_name ControllableComponent extends Node

@export var velocity_component: VelocityComponent = null
@export var character_sprite: AnimatedSprite2D = null


func _ready() -> void:
	assert(velocity_component != null, "ControllableComponent needs a VelocityComponent")


func process_movement(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var is_moving := direction.length() > 0.0
	if is_moving:
		velocity_component.accelerate(direction, delta)
	else:
		velocity_component.decelerate(delta)
	
	if character_sprite == null:
		return
	
	if is_moving:
		character_sprite.play("walk")
		if direction.x != 0.0:
			character_sprite.flip_h = direction.x < 0.0
	else:
		character_sprite.play("idle")
