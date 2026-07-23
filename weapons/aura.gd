class_name Aura extends Area2D

@export var radius := 80.0: set = _set_radius
@export var alpha := 0.3
@export var base_damage := 1
@export var activation_time := 1.0: set = _set_activation_time

@onready var _collision_shape_2d: CollisionShape2D = %CollisionShape2D
@onready var _activation_timer: Timer = %ActivationTimer
@onready var level_component: LevelComponent = %LevelComponent

var _circle_shape: CircleShape2D = null


func _ready() -> void:
	_circle_shape = _collision_shape_2d.shape
	
	_set_radius(radius)
	_set_activation_time(activation_time)
	
	_activation_timer.timeout.connect(_activate)


func _draw() -> void:
	if _circle_shape == null:
		return
	
	var center = Vector2.ZERO
	var circle_drawing_radius = _circle_shape.radius
	var color = Color(Color.RED, alpha)
	
	draw_circle(center, circle_drawing_radius, color)


func _set_radius(value: float) -> void:
	radius = value
	_circle_shape.radius = radius
	queue_redraw()


func _set_activation_time(value: float) -> void:
	activation_time = value
	_activation_timer.wait_time = activation_time


func _activate() -> void:
	for body in get_overlapping_bodies():
		var health_component: HealthComponent = Components.get_component(body, "HealthComponent")
		if health_component != null:
			health_component.take_damage(_calculate_damage(), false)


func _calculate_damage() -> int:
	return base_damage * level_component.level
