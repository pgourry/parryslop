class_name RageOfTheDeities extends Area2D

@export var base_radius := 150.0
@export var base_push_strength := 1000.0
@export_range(0.0, 1.0, 0.05) var base_activation_chance := 0.2

@onready var _collision_shape_2d: CollisionShape2D = %CollisionShape2D

var _circle_shape: CircleShape2D = null
var _radius_multiplier := 1.0: set = _set_radius_multiplier
var _push_strength_multiplier := 1.0
var _activation_chance_modifier := 0.0


func _ready() -> void:
	_circle_shape = _collision_shape_2d.shape
	_set_radius_multiplier(_radius_multiplier)
	
	var parry_component: ParryComponent = Components.get_component(get_parent(), "ParryComponent")
	if parry_component != null:
		parry_component.parried.connect(roll_activation)


func _set_radius_multiplier(value: float) -> void:
	_radius_multiplier = value
	
	_circle_shape.radius = _calculate_radius()


func _calculate_radius() -> float:
	return base_radius * _radius_multiplier


func _calculate_push_strength(distance: float) -> float:
	var distance_factor := 1.0 - distance / _calculate_radius()
	var push_strength = lerpf(0.0, base_push_strength * _push_strength_multiplier, distance_factor)
	print(str(distance_factor) + " " + str(push_strength))
	return push_strength


func _calculate_activation_chance() -> float:
	return base_activation_chance + _activation_chance_modifier


func roll_activation(parried_target: Node2D) -> void:
	print("Rolled")
	var random_chance = randf()
	if random_chance <= _calculate_activation_chance():
		activate(parried_target)


func activate(parried_target: Node2D) -> void:
	print("Activated")
	for body in get_overlapping_bodies():
		var velocity_component: VelocityComponent = Components.get_component(body, "VelocityComponent")
		if body != parried_target and velocity_component != null:
			var distance := global_position.distance_to(body.global_position)
			var push_vector := global_position.direction_to(body.global_position) * _calculate_push_strength(distance)
			velocity_component.override_velocity(push_vector)
