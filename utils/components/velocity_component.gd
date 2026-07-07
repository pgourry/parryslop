class_name VelocityComponent extends Node

@export var max_speed := 70.0
@export var acceleration := 700.0
@export var deceleration := 900.0

signal stopped

var velocity := Vector2.ZERO


func accelerate(direction: Vector2, delta: float) -> void:
	var desired_velocity = max_speed * direction
	velocity = velocity.move_toward(desired_velocity, acceleration * delta)


func decelerate(delta: float) -> void:
	if velocity == Vector2.ZERO:
		return
	
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	
	if velocity == Vector2.ZERO:
		stopped.emit()


func add_force(force: Vector2) -> void:
	velocity += force
