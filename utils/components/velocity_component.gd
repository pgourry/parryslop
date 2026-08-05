class_name VelocityComponent extends Node

@export var moving_entity: Node2D = null
@export_subgroup("Parameters")
@export var max_speed := 70.0
@export var acceleration := 700.0
@export var deceleration := 900.0

var velocity := Vector2.ZERO
var speed_modifier := 1.0


func _ready() -> void:
	assert(moving_entity != null, "Velocity component needs a Node2D entity to manage")


func _set_speed_modifier(value: float) -> void:
	speed_modifier = maxf(0.0, value)


func accelerate(direction: Vector2, delta: float) -> void:
	var desired_velocity = max_speed * speed_modifier * direction
	velocity = velocity.move_toward(desired_velocity, acceleration * delta)


func decelerate(delta: float) -> void:
	if velocity == Vector2.ZERO:
		return
	
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)


func add_velocity(added_velocity: Vector2) -> void:
	velocity += added_velocity


func add_velocity_restricted(added_velocity: Vector2) -> void:
	velocity += added_velocity.limit_length(max_speed * speed_modifier)


func override_velocity(new_velocity: Vector2) -> void:
	velocity = new_velocity


func move() -> void:
	if moving_entity is CharacterBody2D:
		moving_entity.velocity = velocity
		moving_entity.move_and_slide()
