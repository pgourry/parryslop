class_name Aura extends Area2D

@export var base_radius := 80.0
@export var alpha := 0.3
@export var base_damage := 5
@export var base_activation_time := 1.0

@onready var _collision_shape_2d: CollisionShape2D = %CollisionShape2D
@onready var _activation_timer: Timer = %ActivationTimer
@onready var level_component: LevelComponent = %LevelComponent

var _circle_shape: CircleShape2D = null
var _radius_multiplier := 1.0: set = _set_radius_multiplier
var _damage_multiplier := 1.0
var _activation_time_multiplier := 1.0: set = _set_activation_time_multiplier


func _ready() -> void:
	_circle_shape = _collision_shape_2d.shape
	
	_set_activation_time_multiplier(_activation_time_multiplier)
	
	_activation_timer.timeout.connect(_activate)
	
	_set_radius_multiplier(_radius_multiplier)
	
	level_component.level_changed.connect(_set_level_parameters)


func _draw() -> void:
	if _circle_shape == null:
		return
	
	var center = Vector2.ZERO
	var circle_drawing_radius = _circle_shape.radius
	var color = Color(Color.RED, alpha)
	
	draw_circle(center, circle_drawing_radius, color)


func _set_radius_multiplier(value: float) -> void:
	_radius_multiplier = value
	
	_circle_shape.radius = _calculate_radius()
	queue_redraw()


func _set_activation_time_multiplier(value: float) -> void:
	_activation_time_multiplier = value
	_activation_timer.wait_time = base_activation_time * _activation_time_multiplier


func _activate() -> void:
	for body in get_overlapping_bodies():
		var health_component: HealthComponent = Components.get_component(body, "HealthComponent")
		if health_component != null:
			health_component.take_damage(_calculate_damage(), false)


func _set_level_parameters() -> void:
	var new_damage_multiplier := 1.0
	var new_radius_multiplier := 1.0
	var new_activation_time_multiplier := 1.0
	
	if level_component.level >= 2:
		new_damage_multiplier += 0.2
	
	if level_component.level >= 3:
		new_radius_multiplier += 0.15
	
	if level_component.level >= 4:
		new_damage_multiplier += 0.2
	
	if level_component.level >= 5:
		new_activation_time_multiplier -= 0.2
	
	if level_component.level >= 6:
		new_radius_multiplier += 0.25
	
	_damage_multiplier = new_damage_multiplier
	_radius_multiplier = new_radius_multiplier
	_activation_time_multiplier = new_activation_time_multiplier


func _calculate_damage() -> int:
	return ceili(base_damage * _damage_multiplier)


func _calculate_radius() -> float:
	return base_radius * _radius_multiplier
